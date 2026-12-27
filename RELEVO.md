# Recuerdos · Relevo de Astra a Sol y coordinación con Opus

**Objetivo de esta etapa.** Dejar una versión estable y compartible del juego de Godot 4.7.2. Sol releva a Astra en la coordinación técnica. Opus continúa con audio y accesibilidad. La prioridad es pulir el recorrido existente. El informe, el video, la historia y las nuevas mecánicas quedan fuera de esta etapa.

## Mensaje para Sol

> Soy Axel. Retoma el rol de Astra como Sol en Recuerdos. En mi Mac abre ~/trabajo-clase y lee RELEVO.md, AGENTS.md, GUIA_EQUIPO.md, ESTADO_PROYECTO.md y MAPA_TECNICO.md. Comprueba primero las ramas y los cambios sin guardar. Usa Graphify para localizar el código y comprueba las referencias en los scripts actuales. Empieza por S1 o por la primera tarea que siga pendiente. Respeta el trabajo local y la carpeta de Opus. Si Opus sigue trabajando, avanza solo en tareas independientes. Cuando te pase su entrega, comprueba el commit exacto y sigue la fase conjunta en una copia aislada. No publiques sin mi indicación. Al terminar cada bloque, registra evidencia, pendientes y siguiente paso para quien te releve. Respóndeme en español.

## Mensaje para Opus

> Opus 5.3, sigue en ~/Recuerdos-Opus, rama opus/audio-accesibilidad. Sol releva a Astra. Lee el plan compartido en ~/trabajo-clase/RELEVO.md sin cambiar de rama. Revisa tu estado actual y continúa O1 a O3 desde el primer punto pendiente. Conserva tus cambios en curso. Usa perfiles aislados y documenta tus pruebas en pruebas/opus/LEEME.md. No edites la carpeta de Sol. Entrega el SHA final, estado de Git, resultados y pendientes con la plantilla del plan. Haz commits locales de lo tuyo y avisa cuando la rama esté lista para integrar. Sin merge, rebase ni push.

## Punto de partida verificable

Estos datos corresponden al relevo inicial. Si Git ha avanzado, manda el estado real. En otra máquina las ramas locales solo estarán disponibles tras compartirlas.

| Ubicación en este Mac | Referencia al preparar el plan | Qué contiene |
| --- | --- | --- |
| GitHub, AxelJhostin/Recuerdos | main en `bf16974`, también base común | El recorrido se bloqueó en la puerta. Los fallos posteriores pueden derivarse de ese bloqueo. |
| `~/trabajo-clase` | main hasta `4fde350`, antes de este plan | `842329b` puerta, cámara y dedos · `8ab5e64` recorrido · `f4aceca` agarre y selección · `176c59f` paisaje · `4fde350` instalación y ZIP |
| `~/Recuerdos-Opus` | opus/audio-accesibilidad hasta `3e04700` | Cinco commits sobre grabación con radio, cierre, archivos, foco y pruebas. Hay ediciones posteriores y pruebas nuevas sin confirmar. Esperar el SHA de entrega. |
| Escritorio | `Recuerdos-176c59f.zip` | Referencia jugable anterior a la integración. Pasó ambos recorridos en macOS. No contiene los cambios de Opus ni la revisión posterior de importación. |

**Preservar en main.** Ya estaban eliminadas tres fuentes en Fuentes_Blender y había un cambio de orden de la radio en node_3d.tscn. No restaurar, limpiar, guardar en stash ni incluir esos cambios en commits del equipo. Usar rutas explícitas al preparar commits. No copiar perfiles, fotos ni voces reales.

### Comprobación al empezar o cambiar de asistente

```bash
cd ~/trabajo-clase
git worktree list
git status -sb
git -C ~/Recuerdos-Opus status -sb
git ls-remote origin refs/heads/main
git log --oneline --left-right main...opus/audio-accesibilidad
git diff --name-only main...opus/audio-accesibilidad
git diff --name-only opus/audio-accesibilidad...main
```

Comprobar también archivos nuevos y cambios sin commit en cada carpeta. Los puntos de partida de Graphify son `agarre_oso._resaltar`, `camara_seguimiento.gd`, `menu_pausa._confirmar`, `voz_cuadro.guardar_toma` y `descripcion_cuadro.mostrar`. Consultar [la guía](GUIA_EQUIPO.md) si falta la herramienta. El grafo puede ir por detrás de Git.

## Trabajo en paralelo

| Responsable | Archivos que puede modificar | Coordinación necesaria |
| --- | --- | --- |
| Sol | Movimiento, puerta, cámara, agarre, pose, escenario, paisaje, pruebas/codex, empaquetado y documentación general | Si falla una indicación, aislar si el objeto elegido es incorrecto o si falla el texto. Pasar el segundo caso a Opus. |
| Opus | Configuración, menús, selección de personaje, guía visual, audio, voz, descripción y pruebas/opus | Si un cambio requiere tocar movimiento, inspección 3D o escenario, comunicar archivo, función y motivo a Sol. |

Para cambios en project.godot, node_3d.tscn, escenas compartidas, acciones de entrada, señales o métodos públicos, acordar un único editor antes de tocar el archivo. Conservar las firmas que usan las pruebas o actualizar los consumidores en la integración. Solo Sol actualiza este plan y regenera Graphify.

### Sol mientras Opus termina

- [ ] **S1 · Preparar la comparación.** Verificar el estado anterior, registrar SHA y revisar diferencias nuevas. En una copia limpia de main ejecutar recorrido y selección. Comparar con la referencia de cero fallos. Si nada cambió desde la última prueba documentada, reutilizar sus resultados indicando el SHA.
- [ ] **S2 · Revisión visual.** Con cada personaje, mirar la mano al transportar una maceta grande y un recuerdo fino, y comprobar la foto girada junto a una pared. Revisar el cruce de la puerta en ambos sentidos y la vista frontal al sentarse. Guardar evidencia solo de fallos reproducibles. No cambiar el agarre a dos manos sin acordarlo.
- [ ] **S3 · Preparar Windows.** Identificar quién puede probar en Windows y entregar la lista de comprobaciones de la fase conjunta. Distinguir la prueba preliminar del ZIP antiguo de la validación de la versión integrada.

### Opus en su rama

- [ ] **O1 · Audio y cierre.** Repetir narración con R, cambiar de cuadro, devolverlo, pausar, activar radio y grabar. Confirmar que solo suena la voz elegida, que el fondo vuelve al nivel correcto y que los volúmenes persisten. Comparar salida por menú, X y fin del guion con registro detallado. En el recorrido anterior quedaron ocho instancias y tres recursos al finalizar. Distinguir un fallo del juego de uno del guion.
- [ ] **O2 · Datos y recuperación.** Verificar los ocho cuadros, reinicio, cancelación, silencio, reemplazo, borrado y errores de lectura o escritura. Una operación fallida debe conservar los datos anteriores. Probar permiso de micrófono denegado y voz autorizada si hay dispositivo disponible. Separar los resultados simulados.
- [ ] **O3 · Accesibilidad.** Probar Tab, flechas, Intro, K, Esc y ratón en inicio, pausa, ajustes y cuadros. Revisar foco, contraste, texto grande, pictogramas y avisos sin sonido en 800 × 450, 1440 × 810 y maximizada. Comprobar una sola respuesta sonora por acción. Revisar archivos nuevos y sus UID, documentar resultados y entregar SHA.

## Integración a cargo de Sol

1. **Recibir la entrega.** Comparar el SHA informado con la punta de Opus y revisar su estado. Si faltan cambios del bloque, mantenerlo abierto. Actualizar las referencias con `git fetch origin` y comprobar si llegaron cambios de las compañeras. No sobrescribirlos.
2. **Aislar la unión.** Desde la raíz de main, crear una rama y carpeta nuevas con `git worktree add -b integracion/recuerdos-01 ../Recuerdos-Integracion-01 main`. Si ya existen, revisar si corresponden a esta tarea antes de continuar. Dentro de la carpeta nueva, ejecutar `git lfs pull` y `git lfs fsck`. Incorporar origin/main si avanzó, revisar el resultado y fusionar el SHA entregado por Opus. Resolver diferencias por función y revisar el diff resultante. Ante una duda de comportamiento, consultar al responsable.
3. **Probar sin datos personales.** Usar una copia temporal de la integración sin .git, .godot ni Fuentes_Blender. Solo en esa copia, cambiar config/name a un nombre único que incluya `RecuerdosPruebasOpus` y poner driver/enable_input=false para pruebas simuladas. Importar desde cero. En este Mac, si falta el comando godot, usar `~/Downloads/Godot.app/Contents/MacOS/Godot`.

```bash
# Desde la copia temporal con el perfil de prueba
godot --headless --import
godot --headless --max-fps 60 --script res://pruebas/codex/recorrido.gd
godot --headless --max-fps 60 --script res://pruebas/codex/seleccion.gd
godot --resolution 1440x810 --script res://pruebas/codex/paisaje.gd
```

4. **Validar el conjunto.** Ejecutar las pruebas de Opus según `pruebas/opus/LEEME.md` de la rama integrada, con perfiles nuevos donde corresponda. Exigir cero fallos de recorrido y selección con ambos personajes. Verificar en ventana que el contorno, el aviso y E coinciden al alternar con Tab. Abrir K durante una narración, cerrar con Esc, devolver el cuadro, sentarse y volver al menú. Revisar los registros de cierre por separado. La prueba de paisaje compara geometría y llamadas de dibujo, no permite calcular FPS.
5. **Preparar la entrega.** Revisar el diff contra origin/main y actualizar README, mapa, estado y este plan. Regenerar Graphify con `python3 herramientas/actualizar_indice_godot.py` con graphifyy instalado y revisar HTML, JSON e informe. Confirmar los cambios antes de ejecutar `python3 herramientas/empaquetar_juego.py`, que usa HEAD. Sacar el ZIP del repositorio. El ZIP automático de GitHub contenía punteros LFS.
6. **Repetir desde el ZIP.** Extraer en otra carpeta, usar un perfil nuevo, importar project.godot y pulsar F5. Probar ambos personajes, puerta, foto, texto, voz y reinicio. En Windows seguir la lista de Opus, incluidos archivos con ñ, cancelación del selector y nombres inválidos. Registrar sistema, SHA, resultado y cualquier prueba pendiente. El ZIP jugable excluye los guiones de prueba.
7. **Publicar cuando Axel lo indique.** Revisar el remoto de nuevo. Si avanzó, integrar y repetir las pruebas afectadas. Publicar únicamente la revisión verificada, sin forzar. Confirmar el SHA remoto, coordinar la actualización de main local sin tocar los cambios ajenos y comunicar al equipo qué ZIP corresponde a esa revisión.

## Registro para el siguiente relevo

Marcar una tarea solo con evidencia. Si una prueba depende de un equipo o persona que falta, dejarla pendiente. La comprensión de la interfaz por jugadores requiere validación humana. No darla por aprobada a partir de capturas o pruebas automáticas.

```text
Responsable y tarea
Rama y SHA probado
Cambios locales que deben conservarse
Pruebas realizadas, sistema, resolución y resultado
Fallos reproducibles y archivos relacionados
Pendiente, responsable y próximo paso concreto
```

**Último relevo de Astra.** Plan preparado. Sol empieza en S1. Opus continúa su bloque y comunica el SHA final. La integración, la publicación y el ZIP conjunto siguen pendientes.
