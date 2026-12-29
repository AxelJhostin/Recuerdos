# Registro histórico de pruebas de Opus

El [estado de la entrega](../../ESTADO_PROYECTO.md) recoge las dos validaciones vigentes. Las propuestas opcionales y las pruebas en Windows quedaron fuera del alcance. Tras la integración se corrigió la espera del asiento en `recuerdos_objetos.gd` y se repitió el recorrido completo con ambos personajes, con 16 de 16 comprobaciones por personaje.

Revisado el 29 de diciembre de 2026 en `opus/fallos-y-album`. Los nombres de los cuadros, los pictogramas de la guía y el cierre de `recorrido.gd`, anotados en rondas anteriores, ya están resueltos en `integracion/recuerdos-01`. El fallo intermitente de `sonidos_menu` era de la prueba: el tono de 0,06 s podía empezar y terminar entre dos fotogramas. Corregida, pasó 120 repeticiones.

## 1. Problemas técnicos

No se conoce ninguno de gravedad alta.

| Gravedad | Problema | Cómo reproducirlo |
| --- | --- | --- |
| Media | Un corte de corriente puede dañar lo último que se guardó. Godot no ofrece una forma de obligar al disco a terminar. `.copia` reduce el riesgo, no lo elimina | No se ha reproducido. Exigiría cortar la corriente justo después de guardar |
| Media | Forzar el cierre pierde la grabación y el texto sin guardar, porque el juego no recibe aviso | Graba una voz, no la guardes y termina el proceso desde el Administrador de tareas o con Forzar salida |
| Baja | Si se dañan a la vez `configuracion.cfg` y su `.copia`, los textos solo quedan en `configuracion.cfg.respaldo` y hay que rescatarlos a mano. Fotos, canción y voces se recuperan | En un perfil de pruebas, corta ambos archivos por la mitad y abre el juego |
| Baja | Si el equipo se congela unos 6 segundos o más mientras suena una voz corta, la voz termina en ese tiempo y la música vuelve a su nivel. Es lo correcto, pero `simultaneas menus` lo contaba como fallo. Ahora lo distingue. Pudo ser la causa del fallo visto al despertar el Mac, aunque no se puede demostrar | Detén el hilo principal 6 s durante la preescucha: la música queda en −9 dB, como en el registro original |
| Baja, en una prueba | En `codex/animacion-interaccion`, `recuerdos_objetos verificar` falla en `personaje_sentado`. Sentarse ahora lleva animación y el evento llega al terminar, pero la prueba espera 5 fotogramas. Con 300 pasa | `recuerdos_objetos preparar` y después `verificar` en esa rama |
| Baja | Si se dañan a la vez `biblioteca_musical.cfg` y su `.copia`, se recuperan las canciones con su texto y su voz, pero no sus nombres ni su orden | `musica danados` |
| Baja | El final y las sugerencias no cambian si se elige otro personaje al pulsar «Continuar»: el recorrido es uno solo para los dos | Avanza con Abuelita, vuelve al inicio, elige a Abuelito y continúa |

## 2. Validaciones con dispositivos o sistemas reales

| Prioridad | Validación | Procedimiento |
| --- | --- | --- |
| Alta | Windows: selector nativo, rutas con ñ, sustitución de archivos, Alt + F4 y X | [LEEME.md](LEEME.md), validación manual en Windows |
| Alta | Micrófono real, voz con la radio encendida y permiso denegado | [LEEME.md](LEEME.md), validación con micrófono real |
| Media | Repetir el recorrido completo cuando se integren las ramas de animación, manos y puerta | `recorrido_real.gd`, en [LEEME.md](LEEME.md). El 28 de diciembre pasó con ambos personajes en esta rama y en una copia temporal unida a `accaae5` y `d820db9` |
| Alta | Comprensión por personas del público objetivo y sus acompañantes | [VALIDACION_USUARIOS.md](VALIDACION_USUARIOS.md) |
| Alta | Elegir varias canciones a la vez en el selector nativo de Windows y de macOS | [LEEME.md](LEEME.md), paso 15 de la lista de Windows |
| Media | Volumen de la radio de oído, en la sala y en el patio, con altavoces reales | Enciende la radio, camina hasta el fondo del patio y anota si se oye sin molestar |
| Media | Selector nativo de macOS: elegir, cancelar y cerrar el juego con él abierto | Repite los pasos 2 a 11 de la lista de Windows en un Mac |
| Baja | Apagar o cerrar sesión con una grabación sin guardar | Graba, no guardes y cierra la sesión del sistema. Anota si espera la respuesta |

## 3. Mejoras opcionales

- Mostrar en Configuración que existe un `.respaldo` y ofrecer recuperarlo.
- Exportar e importar los recuerdos para pasarlos a otro equipo.
- Asociar una canción a cada foto, para el álbum. Propuesta en [ALBUM.md](ALBUM.md).
