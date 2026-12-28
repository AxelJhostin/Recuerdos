# Pendientes

Revisado el 27 de diciembre de 2026 en `opus/objetivos-acompanamiento-progreso`. Los nombres de los cuadros, los pictogramas de la guía y el cierre de `recorrido.gd`, anotados en rondas anteriores, ya están resueltos en `integracion/recuerdos-01`.

## 1. Problemas técnicos

No se conoce ninguno de gravedad alta.

| Gravedad | Problema | Cómo reproducirlo |
| --- | --- | --- |
| Media | Un corte de corriente puede dañar lo último que se guardó. Godot no ofrece una forma de obligar al disco a terminar. `.copia` reduce el riesgo, no lo elimina | No se ha reproducido. Exigiría cortar la corriente justo después de guardar |
| Media | Forzar el cierre pierde la grabación y el texto sin guardar, porque el juego no recibe aviso | Graba una voz, no la guardes y termina el proceso desde el Administrador de tareas o con Forzar salida |
| Baja | Si se dañan a la vez `configuracion.cfg` y su `.copia`, los textos solo quedan en `configuracion.cfg.respaldo` y hay que rescatarlos a mano. Fotos, canción y voces se recuperan | En un perfil de pruebas, corta ambos archivos por la mitad y abre el juego |
| Baja, sin confirmar | En `simultaneas menus`, una comprobación encontró la música sin atenuar mientras debía sonar la preescucha. Ocurrió una vez, un minuto después de despertar el Mac de una suspensión, y no reapareció en más de 25 repeticiones. No se conoce la causa | Repite `simultaneas menus`, también justo al despertar el equipo. Si falla, el detalle indica si la voz seguía sonando y cuántos milisegundos habían pasado |
| Baja, sin confirmar | En `sonidos_menu`, la prueba no detecta a veces el tono al cambiar de pestaña con las flechas. Falló en 3 de 7 ejecuciones de esta rama y en 1 de 12 de la ronda anterior, así que ya existía. Con registro por fotograma no reapareció en 36. No se sabe si falta el tono o si la prueba no lo ve: dura 0,06 s | Repite `sonidos_menu` varias veces y mira «flecha en las pestañas» |
| Baja | El final y las sugerencias no cambian si se elige otro personaje al pulsar «Continuar»: el recorrido es uno solo para los dos | Avanza con Abuelita, vuelve al inicio, elige a Abuelito y continúa |

## 2. Validaciones con dispositivos o sistemas reales

| Prioridad | Validación | Procedimiento |
| --- | --- | --- |
| Alta | Windows: selector nativo, rutas con ñ, sustitución de archivos, Alt + F4 y X | [LEEME.md](LEEME.md), validación manual en Windows |
| Alta | Micrófono real, voz con la radio encendida y permiso denegado | [LEEME.md](LEEME.md), validación con micrófono real |
| Alta | Recorrido completo con la integración definitiva de Codex | `recorrido_real.gd`, en [LEEME.md](LEEME.md). Hecho solo en una copia temporal |
| Alta | Comprensión por personas del público objetivo y sus acompañantes | [VALIDACION_USUARIOS.md](VALIDACION_USUARIOS.md) |
| Media | Selector nativo de macOS: elegir, cancelar y cerrar el juego con él abierto | Repite los pasos 2 a 11 de la lista de Windows en un Mac |
| Baja | Apagar o cerrar sesión con una grabación sin guardar | Graba, no guardes y cierra la sesión del sistema. Anota si espera la respuesta |

## 3. Mejoras opcionales

- Mostrar en Configuración que existe un `.respaldo` y ofrecer recuperarlo.
- Exportar e importar los recuerdos para pasarlos a otro equipo.
