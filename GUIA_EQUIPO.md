# Recuerdos · Cómo retomar el proyecto

[Historial de integración](RELEVO.md) · [Dos validaciones pendientes](ESTADO_PROYECTO.md)

Para probar el juego, sigue la [instalación con Godot y Git LFS](README.md#abrir-el-proyecto). El desarrollo está cerrado para esta entrega. El [mapa técnico](MAPA_TECNICO.md) permite ubicar las escenas y los scripts por función.

## Mensaje para copiar en un chat nuevo

Sustituye el texto entre corchetes por la tarea que quieres revisar.

> Estoy trabajando en Recuerdos, el juego de Godot de este repositorio. Quiero revisar [por ejemplo, la voz de los cuadros al abrir la configuración durante la partida]. Lee AGENTS.md, GUIA_EQUIPO.md, ESTADO_PROYECTO.md y MAPA_TECNICO.md. Comprueba la rama y los cambios locales con git status -sb. Usa Graphify para buscar la función, sus escenas y sus dependencias. Si no está instalado, consulta graphify-out/graph.json y graphify-out/GRAPH_REPORT.md. Confirma las conexiones en los scripts y escenas actuales. Primero dime dónde se hace el cambio, qué funciona, qué falta comprobar y cómo reproducir el problema. Espera a que te pida implementar antes de editar o subir archivos. Conserva el trabajo local del equipo y usa datos de prueba en lugar de fotos o grabaciones personales.

## Buscar con Graphify

Descarga el repositorio y abre [graph.html](graphify-out/graph.html) en un navegador desde tu copia local. Busca un nombre de la tabla y sigue sus conexiones. Desde GitHub puedes leer el [resumen del índice](graphify-out/GRAPH_REPORT.md) o abrir directamente los scripts.

| Quiero revisar | Buscar en el mapa | Dónde empezar |
| --- | --- | --- |
| Inicio y personajes | `seleccion_personaje.seleccionar` | [Selección](scripts/seleccion_personaje.gd) y [partida](scripts/partida.gd) |
| Pausa y regreso al inicio | `menu_pausa._pausar` y `menu_pausa._confirmar` | [Pausa](scripts/menu_pausa.gd) y [configuración](scripts/menu_configuracion.gd) |
| Ficha de cada foto | `menu_configuracion._abrir_voz` | [Menú](scripts/menu_configuracion.gd) y [claves de cuadros](scripts/configuracion.gd) |
| Micrófono y guardado | `voz_cuadro._alternar_grabacion` y `voz_cuadro.guardar_toma` | [Editor de voz](scripts/voz_cuadro.gd) |
| Texto y audio al pulsar E | `descripcion_cuadro.mostrar` y `descripcion_cuadro.ocultar` | [Inspección](scripts/inspeccion_cuadro.gd) y [lectura](scripts/descripcion_cuadro.gd) |
| Qué objeto se ilumina | `agarre_oso._resaltar` | [Interacciones](scripts/agarre_oso.gd) y [guía](scripts/guia_controles.gd) |
| Movimiento, asientos y cámara | `caminar.gd` y `camara_seguimiento.gd` | [Movimiento](scripts/caminar.gd) y [seguimiento](scripts/camara_seguimiento.gd) |
| Sonido de la sala | `radio.gd` | [Radio](scripts/radio.gd) y [volúmenes](scripts/configuracion.gd) |

Con Graphify instalado, prueba desde la raíz del proyecto.

```bash
graphify query "voz_cuadro.guardar_toma"
graphify query "descripcion_cuadro.mostrar"
```

El grafo muestra referencias literales. Para seguir una señal como `voz_cambiada`, busca también su emisión y su conexión en el código. El [adaptador de Godot](herramientas/actualizar_indice_godot.py) se ejecuta con `python herramientas/actualizar_indice_godot.py` en un entorno con `graphifyy`. Si cambias escenas o scripts, revisa los recursos ausentes y comparte el HTML, el JSON y el resumen regenerados.

## Revisión que podemos repartir

- **Micrófono y privacidad.** En Configuración → Cuadros escribe una frase ficticia y graba su lectura. Escucha, repite y guarda. Reinicia el juego y comprueba que sigue allí. Prueba también cancelar y denegar el permiso. La voz anterior debe conservarse. Usa un cuadro de prueba para comprobar el borrado.
- **Partida y sonido.** Graba frases distintas en dos cuadros y deja un tercero sin voz. Prueba con ambos personajes. Con E debe sonar solo la frase correspondiente y al devolver el cuadro debe detenerse. Comprueba el silencio, la radio, el volumen de efectos y la edición con el cuadro abierto.
- **Interfaz y recorrido.** Prueba el menú usando Tab, Intro, K y Esc en ventana pequeña y maximizada. Revisa los textos largos, la selección con Tab entre objetos cercanos y el paso por la puerta hasta el pórtico.

Al compartir resultados en GitHub, indica versión o commit, sistema, personaje, pasos, resultado esperado y resultado observado. Evita adjuntar voces, fotos o nombres personales. Las grabaciones de otra persona no se descargan con el repositorio.
