#!/usr/bin/env python3
"""Índice estructural de Godot con el constructor y visor reales de Graphify.

Ejecutar con el Python donde está instalado graphifyy. No usa modelos de IA.
Solo extrae declaraciones y referencias literales; no interpreta GDScript ni GLB.
"""
import collections
import datetime
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

from graphify.analyze import god_nodes, suggest_questions, surprising_connections
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.diagnostics import diagnose_extraction
from graphify.export import to_html, to_json
from graphify.report import generate

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'graphify-out'
OUT.mkdir(exist_ok=True)
files = [ROOT / 'project.godot', ROOT / 'node_3d.tscn']
for folder in ('scripts', 'escenas', 'objetos', 'modelos', 'interfaz'):
    files.extend(p for p in (ROOT / folder).rglob('*')
                 if p.suffix in ('.gd', '.tscn', '.tres', '.gdshader', '.svg'))
files.extend(ROOT.glob('*.md'))
files = sorted(set(p for p in files if p.is_file()))
nodes, edges, contents, functions = {}, {}, {}, {}


def file_id(path):
    return 'file:' + path


def node(key, label, source, line=1, kind='file'):
    nodes[key] = dict(id=key, label=label, source_file=source,
                      source_location=f'L{line}', node_kind=kind,
                      file_type=Path(source).suffix.lstrip('.'),
                      confidence='EXTRACTED', _origin='godot-structural')


def link(a, b, relation, source, line):
    if a == b:
        return
    # Graphify usa una arista por pareja. Unimos relaciones sin perder sus pruebas.
    key = (a, b)
    evidence = dict(relation=relation, source_file=source, source_location=f'L{line}')
    if key in edges:
        if evidence not in edges[key]['evidence']:
            edges[key]['evidence'].append(evidence)
        return
    edges[key] = dict(source=a, target=b, relation=relation,
                      confidence='EXTRACTED', confidence_score=1.0,
                      source_file=source, source_location=f'L{line}',
                      evidence=[evidence])


for path in files:
    name = path.relative_to(ROOT).as_posix()
    contents[name] = path.read_text(encoding='utf-8')
    node(file_id(name), name, name)
    functions[name] = {}
    if path.suffix == '.gdshader':
        for line, text in enumerate(contents[name].splitlines(), 1):
            match = re.match(r'^(?:void|float|vec[234]|int|bool)\s+(\w+)\s*\(', text)
            if match:
                key = name + '::' + match[1]
                node(key, path.stem + '.' + match[1], name, line, 'shader_function')
                link(file_id(name), key, 'declares', name, line)
    if path.suffix == '.gd':
        for line, text in enumerate(contents[name].splitlines(), 1):
            match = re.match(r'^(?:static\s+)?func\s+(\w+)\s*\(', text)
            if match:
                func = match[1]
                key = name + '::' + func
                functions[name][func] = key
                node(key, path.stem + '.' + func, name, line, 'function')
                link(file_id(name), key, 'declares', name, line)

# Recursos referenciados, incluidos modelos y sonidos, como hojas del grafo.
missing = set()
for name, source in contents.items():
    if name.endswith('.md'):
        continue  # Documentos solo como puntos de entrada; sin extracción semántica.
    for line, text in enumerate(source.splitlines(), 1):
        if text.lstrip().startswith(('#', ';')):
            continue
        for ref in re.findall(r'"\*?res://([^"\n]+)"', text):
            if any(c in ref for c in ('%', '*', '{')):
                continue
            if file_id(ref) not in nodes:
                node(file_id(ref), ref, ref)
            if not (ROOT / ref).exists():
                missing.add(ref)
            link(file_id(name), file_id(ref), 'references', name, line)

autoloads = {}
section = ''
for line, text in enumerate(contents['project.godot'].splitlines(), 1):
    if text.startswith('['):
        section = text
    if section == '[autoload]':
        match = re.match(r'(\w+)="\*res://([^"]+)"', text)
        if match:
            label, path = match.groups()
            autoloads[label] = path
            key = 'autoload:' + label
            node(key, 'Autoload ' + label, 'project.godot', line, 'autoload')
            link(file_id('project.godot'), key, 'loads_in_order', 'project.godot', line)
            link(key, file_id(path), 'runs_script', 'project.godot', line)

for name, source in contents.items():
    if name.endswith('.gd'):
        aliases = dict(re.findall(r'^const\s+(\w+)\s*:?=\s*preload\("res://([^"]+\.gd)"\)', source, re.M))
        current = file_id(name)
        for line, text in enumerate(source.splitlines(), 1):
            match = re.match(r'^(?:static\s+)?func\s+(\w+)\s*\(', text)
            if match:
                current = functions[name][match[1]]
                continue
            # Fuera de una función la referencia pertenece al archivo.
            if text and not text[0].isspace() and not text.startswith('#'):
                current = file_id(name)
            # Quita cadenas antes de buscar llamadas para no indexar ejemplos
            # dentro de mensajes como si fueran instrucciones ejecutables.
            text = re.sub(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', '', text)
            text = text.split('#', 1)[0]
            # Llamadas inequívocas al mismo script, sin receptor.
            for callee in re.findall(r'(?<![\w.\'\"])\b(\w+)\s*\(', text):
                if callee in functions[name]:
                    link(current, functions[name][callee], 'calls_local', name, line)
            for singleton, func in re.findall(r'\b(\w+)\.(\w+)\s*\(', text):
                if singleton in aliases:
                    target = functions.get(aliases[singleton], {}).get(func)
                    if target:
                        link(current, target, 'calls_preloaded', name, line)
                    continue
                target = functions.get(autoloads.get(singleton), {}).get(func)
                if target:
                    link(current, target, 'calls_autoload', name, line)
            for callback in re.findall(r'\.connect\(\s*(\w+)', text):
                if callback in functions[name]:
                    link(current, functions[name][callback], 'connects_callback', name, line)
    if name.endswith('.tscn'):
        ext = {}
        for line, text in enumerate(source.splitlines(), 1):
            if text.startswith('[ext_resource '):
                attrs = dict(re.findall(r'(\w+)="([^"]*)"', text))
                if attrs.get('path', '').startswith('res://'):
                    ext[attrs.get('id')] = attrs['path'][6:]
            if text.startswith('[node '):
                attrs = dict(re.findall(r'(\w+)="([^"]*)"', text))
                parent = attrs.get('parent', '')
                scene_path = attrs['name'] if parent in ('', '.') else parent + '/' + attrs['name']
                key = name + '#node:' + scene_path
                node(key, attrs['name'] + ' [' + attrs.get('type', 'instancia/heredado') + ']',
                     name, line, 'scene_node')
                link(file_id(name), key, 'contains_node', name, line)
                instance = re.search(r'instance=ExtResource\("([^"]+)"\)', text)
                if instance and instance[1] in ext:
                    link(key, file_id(ext[instance[1]]), 'instances', name, line)

extraction = dict(nodes=list(nodes.values()), edges=list(edges.values()),
                  hyperedges=[], input_tokens=0, output_tokens=0)
health = diagnose_extraction(extraction, directed=True, root=str(ROOT))
for field in ('dangling_endpoint_edges', 'missing_endpoint_edges', 'self_loop_edges'):
    if health.get(field):
        raise RuntimeError(f'Índice inválido: {field}={health[field]}')
graph = build_from_json(extraction, root=ROOT, directed=True, dedup=False)
communities = cluster(graph)
cohesion = score_all(graph, communities)
labels = {}
for cid, members in communities.items():
    names = collections.Counter(graph.nodes[n].get('source_file', '') for n in members)
    labels[cid] = Path(names.most_common(1)[0][0]).stem.replace('_', ' ')
gods = god_nodes(graph)
surprises = surprising_connections(graph, communities)
questions = suggest_questions(graph, communities, labels)
detection = dict(total_files=len(files), total_words=sum(len(s.split()) for s in contents.values()),
                 files={'code': [n for n in contents if not n.endswith('.md')],
                        'document': [n for n in contents if n.endswith('.md')]})
report = generate(graph, communities, cohesion, labels, gods, surprises,
                  detection, {'input': 0, 'output': 0}, str(ROOT), suggested_questions=questions)
scope = ('\n## Alcance verificado del índice Godot\n\n'
         '- Extracción estructural local de `.gd`, `.tscn`, `.tres`, `.gdshader`, `.svg` y `project.godot`.\n'
         '- Funciones, referencias literales a recursos, instancias de nodos y llamadas directas a autoloads.\n'
         '- Los documentos aparecen como archivos, sin análisis semántico de su contenido.\n'
         '- No interpreta llamadas dinámicas ni el interior de `.glb`, `.blend` o complementos.\n'
         '- Usa patrones de texto para Godot, no un parser AST; verificar el código al modificarlo.\n'
         '- Las relaciones de comunidad son agrupaciones automáticas, no pruebas de comportamiento.\n'
         '- Actualizar con este script; el extractor nativo de Graphify omite Godot.\n'
         '- Tokens de modelos externos: 0 entrada / 0 salida.\n'
         f'- Recursos referenciados ausentes: {len(missing)}.\n')
if missing:
    scope += '\n' + '\n'.join('- `' + p + '`' for p in sorted(missing)) + '\n'
backup = OUT / 'respaldo_anterior'
backup.mkdir(exist_ok=True)
for filename in ('graph.json', 'graph.html', 'GRAPH_REPORT.md'):
    if (OUT / filename).exists() and not (backup / filename).exists():
        shutil.copy2(OUT / filename, backup / filename)
commit = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
to_json(graph, communities, str(OUT / 'graph.json'), force=True,
        built_at_commit=commit, community_labels=labels)
to_html(graph, communities, str(OUT / 'graph.html'), community_labels=labels, node_limit=5000)
(OUT / 'GRAPH_REPORT.md').write_text(report + scope, encoding='utf-8')
(OUT / '.graphify_python').write_text(sys.executable)
(OUT / '.graphify_root').write_text(str(ROOT))
(OUT / '.graphify_labels.json').write_text(json.dumps(labels, ensure_ascii=False))
(OUT / 'godot_coverage.json').write_text(json.dumps(dict(
    generated=datetime.datetime.now(datetime.timezone.utc).isoformat(), commit=commit,
    scope=detection, missing=sorted(missing), health=health,
    hashes={n: hashlib.sha256(s.encode()).hexdigest() for n, s in contents.items()}), indent=2))
print(f'Godot: {len(files)} archivos leídos, {len(nodes)} nodos, {len(edges)} relaciones, '
      f'{len(communities)} comunidades, {len(missing)} recursos ausentes.')
print('Salida:', OUT)
