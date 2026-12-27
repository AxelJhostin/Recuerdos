"""Genera un ZIP importable de la última revisión local, sin datos de usuario."""
import hashlib
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile

RAIZ = Path(__file__).resolve().parents[1]
RUTAS = ("project.godot", "node_3d.tscn", "addons", "audio", "creditos",
         "escenas", "interfaz", "modelos", "objetos", "scripts")


def git(*args):
    return subprocess.check_output(["git", *args], cwd=RAIZ, text=True).strip()


def empaquetar():
    revision = git("rev-parse", "HEAD")
    destino = Path.cwd() / f"Recuerdos-{revision[:7]}.zip"
    if destino.exists():
        raise SystemExit(f"Ya existe {destino}")
    archivos = git("lfs", "ls-files", "-l", revision).splitlines()
    with TemporaryDirectory(dir=destino.parent) as temporal:
        ruta = Path(temporal) / destino.name
        git("archive", "--format=zip", "--prefix=Recuerdos/", "-o", str(ruta),
            revision, "--", *RUTAS)
        verificados = 0
        with ZipFile(ruta) as paquete:
            for linea in archivos:
                esperado, _, nombre = linea.split(" ", 2)
                if nombre.split("/")[0] not in RUTAS:
                    continue
                suma = hashlib.sha256()
                with paquete.open("Recuerdos/" + nombre) as archivo:
                    for bloque in iter(lambda: archivo.read(1024 * 1024), b""):
                        suma.update(bloque)
                if suma.hexdigest() != esperado:
                    raise SystemExit(f"Recurso incompleto: {nombre}. Ejecuta git lfs pull.")
                verificados += 1
        ruta.rename(destino)
    print(f"{destino} · {verificados} recursos LFS verificados")


if __name__ == "__main__":
    empaquetar()
