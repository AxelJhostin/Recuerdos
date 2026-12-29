# Pruebas de audio, preferencias y menús

Usan tonos e imágenes sintéticos. No abren el micrófono ni leen el perfil real.

## Preparar una copia

1. Copia el proyecto a otra carpeta sin `.git`, `.godot` ni `Fuentes_Blender`.
2. En el `project.godot` de la copia cambia `config/name` por un nombre que contenga `RecuerdosPruebasOpus` y pon `driver/enable_input=false`. No guardes ese archivo en Git.
3. Impórtala: `Godot --headless --path <copia> --import`.

`ejecutar.gd` se detiene si `user://` no pertenece a un perfil `RecuerdosPruebasOpus`.

```
Godot --headless --verbose --path <copia> --script res://pruebas/opus/ejecutar.gd -- <prueba> [opciones]
```

| Prueba | Opciones | Comprueba |
| --- | --- | --- |
| `voz_mezcla` | | Narración, R, devolución, atenuación y volúmenes |
| `tomas` | | Preescucha, guardar, cancelar, reemplazar, borrar y toma silenciosa |
| `cierre` | `con` o `sin`, luego `menu`, `ventana`, `ventana_voz`, `ventana_radio`, `ventana_fundido`, `ventana_grabando`, `ventana_previa`, `ventana_pausa`, `ventana_doble` o `inicio`, y ciclos | Recursos pendientes al salir |
| `preferencias` | `escribir`, `leer`, `leer`, `cambiar`, `cambiado`, `restablecer`, en ese orden y desde un perfil vacío | Reinicios y los ocho cuadros |
| `archivos` | `fallos`, `ilegibles`, `escritura`, `antiguas`, `danado` | Archivos inválidos y errores de guardado. Los dos últimos necesitan un `configuracion.cfg` preparado, descrito en el propio guion |
| `equilibrio` | `musica`, `radio` o `patio`, carpeta con `suave.wav`, `media.wav` y `fuerte.wav`, y carpeta de salida | Graba voz y fondo por separado. La sonoridad se mide después, por ejemplo con `ffmpeg -af ebur128`, sumando los decibelios impresos |
| `sonidos_menu` | | Un solo tono por acción y confirmaciones por escrito |
| `contraste` | `800x450`, `1440x810` o `max` y `normal` o `grande`. Sin `--headless` | Contraste sobre píxeles, foco y pictogramas |
| `teclado` | `800x450` y personaje | Recorrido con teclado y ratón |
| `proteccion` | `preferencias`, `fotos`, `voces`, `cancion` o `permisos`, cada una desde un perfil vacío | Archivos cortados, vacíos, falsos, eliminados o sin permiso; versiones anteriores; independencia de los cuadros |
| `simultaneas` | `menus`, `confirmaciones`, `archivos` o `textos`, cada una desde un perfil vacío. Después de `textos`, `textos_leer` en el mismo perfil | Teclas y clics en el mismo fotograma, Intro repetido o mantenido, dos selectores, textos y grabaciones sin guardar |
| `cierre_pendiente` | `preguntar` con tamaño, `guardar`, `descartar`, `en_curso`, `texto`, `texto_menu` o `externo`. Después de `guardar`, `leer 1.4 "Texto a medias"`; después de `descartar`, `leer 0.6 "Texto a medias"`, en el mismo perfil | Cerrar el juego con una grabación o un texto sin guardar. `externo` espera a que otro proceso ordene cerrar |
| `compatibilidad` | `independencia` o `respaldos`, y `varios` seguido de `varios_leer` en el mismo perfil. `version` la usa `versiones.sh` | Quitar una foto, voz o texto sin afectar al resto, restablecer, archivos que no se acumulan y ocho cambios antes de cerrar |
| `navegacion` | | Volver desde cada pantalla, foco tras desactivar un botón, selector sin respuesta y trabajo por fotograma |
| `uso_prolongado` | `menu`, `sonido`, `voces`, `contenido` o `partidas`, y número de tandas (5) | Memoria, objetos, nodos, huérfanos, recursos, señales, reproductores y foco por tandas |
| `pantallas` | Tamaños separados por comas (`800x450,1024x576,max`), `normal` o `grande` y carpeta de capturas | Encaje, recortes, solapes y desplazamiento con textos extensos. Con `--headless` solo mide y no admite `max` |
| `objetivos` | | Actividades en orden y en desorden, eventos repetidos o mal formados, omitir, retomar, ayuda y modalidades. **Eventos simulados** |
| `progreso` | `archivos` o `ciclos`; `reinicio_1`, `reinicio_2` y `reinicio_3` seguidas en el mismo perfil; `disco` con `volumen_pequeno.sh` | Guardado, respaldo, archivos dañados, nueva partida sin tocar recuerdos, final durante una narración y conexiones al entrar y salir. **Eventos simulados** |
| `recorrido_interfaz` | `800x450`, `1440x810` o `max`, `normal` o `grande`, carpeta y personaje | Bienvenida, panel, ayuda, pausa, lista, continuar, nueva partida y final. **Eventos simulados** |
| `musica` | `archivos`, `danados`, `panel`, `radio`, `recuerdos`, `mezcla`, `partida` o `migrar`; `cierre` con `muestra`, `radio`, `voz` o `grabando`; `reinicio_1`, `reinicio_2` y `reinicio_3` seguidas en el mismo perfil; `disco` con `volumen_pequeno.sh` | Biblioteca, radio, recuerdos de canciones, mezcla, reinicios y nueva partida. `cortar` agrega y quita sin parar hasta que se mate el proceso; `tras_corte` comprueba el arranque siguiente |
| `musica_interfaz` | `800x450`, `1440x810` o `max`, `normal` o `grande`, carpeta de capturas y personaje | Sección Radio y mandos con teclado y ratón, encaje y solapes. Simula la respuesta del selector de archivos |
| `album` | `contenido`, `uso`, `danados`, `partida` con personaje, `repetido` o `cierre`; `capturas` con tamaño, carpeta y `normal` o `grande` (sin `--headless`) | Álbum de recuerdos: qué muestra, teclado y ratón, sonido, archivos dañados, que no cambie el recorrido ni los archivos, memoria tras 30 visitas y encaje |
| `azar` | Semilla y minutos | Usa el juego sin parar con teclas, clics, objetos, cuadros, radio, ajustes y álbum. Tras cada paso busca errores de consola y estados imposibles, y cada minuto mide nodos y memoria. Si falla, imprime la semilla y las últimas acciones; la misma semilla repite las mismas decisiones, pero no siempre el mismo ritmo |
| `capturas` | `800x450`, `1440x810` o `max`, personaje, carpeta, `normal` o `grande` | Solapes y capturas. Sin `--headless` y con `--disable-vsync` |

`recorrido_real.gd` camina por el nivel con teclas y usa los eventos **reales**. Solo sirve en una copia con las ramas de Opus y Codex integradas:

```
Godot --headless --max-fps 60 --path <copia> --script res://pruebas/opus/recorrido_real.gd -- Abuelita
```

Los objetivos se explican en [CONTRATO_OBJETIVOS.md](CONTRATO_OBJETIVOS.md) y la música, en [CONTRATO_MUSICA.md](CONTRATO_MUSICA.md). Las decisiones del álbum están en [ALBUM.md](ALBUM.md).

Para `antiguas`, `configuracion.cfg` debe tener `volumen_musica=0.4` y la descripción `"Texto antiguo"` del portarretrato, junto a valores de tipo equivocado (por ejemplo `silencio="no"`). Para `danado`, corta el archivo sin cerrar la llave de `descripciones`.

## Disco lleno e interrupciones (macOS)

Los dos guiones usan la copia temporal ya importada y nunca el perfil real.

```
pruebas/opus/volumen_pequeno.sh <Godot> <copia>
pruebas/opus/volumen_pequeno.sh <Godot> <otra copia> progreso
pruebas/opus/volumen_pequeno.sh <Godot> <otra copia> musica
pruebas/opus/cortes.sh <Godot> <copia> 12
```

- `volumen_pequeno.sh` crea un volumen de 24 MB, coloca ahí el perfil de pruebas, ejecuta `proteccion disco` y lo desmonta. Pide un nombre de perfil sin usar y se cancela si `user://` está en un disco mayor.
- `cortes.sh` abre el juego guardando sin parar, mata solo ese proceso en momentos distintos y comprueba el arranque siguiente. Cada corte debe terminar en `5 correctas, 0 fallos`.

## Versiones anteriores

```
pruebas/opus/versiones.sh <Godot> <copia> <repositorio>
```

Saca de Git el `configuracion.gd` de diez versiones, crea con cada uno un perfil nuevo con ocho fotos, textos, canción y volúmenes, y lo abre cuatro veces con el código actual. Las líneas `INVENTARIO` de una misma versión deben ser iguales. No borra nada: los perfiles quedan en `app_userdata` con el nombre de la copia y la hora.

## Cierre del juego

La X, la orden del sistema y «Salir del juego» pasan por `Configuracion.pedir_cierre()`. Antes de cerrar consulta `permiso_cierre`, que asigna el menú:

- Con una grabación sin guardar o en curso, el editor pregunta: **Seguir aquí (Esc)**, **Guardar y cerrar** o **Cerrar sin guardar**. El foco empieza en Seguir aquí y las otras dos no responden hasta 0,6 s después de la última pulsación.
- Si un texto no se puede guardar, Configuración se abre y lo avisa. El segundo intento cierra.

## Cómo se guardan los recuerdos

- Cada archivo se escribe como `.tmp`, se comprueba y después reemplaza al anterior. Godot no avisa si el disco se llena al cerrar un archivo.
- `configuracion.cfg.copia` repite las últimas preferencias guardadas. Se usa si `configuracion.cfg` falta, está cortado o no se puede leer. El archivo dañado queda en `configuracion.cfg.respaldo`.
- Sin copia utilizable, las fotos de `user://cuadros` y la canción guardada se vuelven a enlazar. Los textos dañados solo quedan en el respaldo.

## Cómo leer las mediciones

Compara tandas sucesivas. La primera carga cachés. Es una fuga si objetos, nodos, recursos o conexiones siguen subiendo a partir de la segunda. `memoria_kb` es la memoria que cuenta Godot. `residente_mb` es la que asigna el sistema, y puede subir y bajar aunque lo anterior sea estable.

## Validación manual en Windows (pendiente)

Anota versión de Windows, tamaño de ventana y resultado de cada paso.

1. Prepara una carpeta `C:\Prueba niñez` con `foto ñ.png`, `foto.jpg`, `canción.mp3`, `otra.wav` y `falsa.png` (un `.txt` renombrado).
2. Abre la copia, pulsa K → Cuadros → **Elegir imagen…** en Recuerdo familiar 1. Debe abrirse el selector de Windows en Imágenes, por encima del juego.
3. Cancela con Esc y repite cerrando con la X. La foto no cambia, Configuración sigue abierta y el teclado responde.
4. Elige `foto ñ.png`. La miniatura cambia y aparece «Tu imagen». Los otros siete cuadros siguen igual.
5. Elige `falsa.png`. Aparece «No se pudo abrir la imagen» y se conserva la foto anterior.
6. En Sonido → **Elegir canción…** elige `canción.mp3` y después `otra.wav`. Debe oírse cada una y verse «Tu canción (WAV)».
7. Reinicia el juego dos veces: se conservan la foto y la canción.
8. Mueve los originales a otra carpeta y reinicia: el juego sigue mostrando sus copias.
9. Pulsa **Usar la original** en el cuadro y en la canción. El botón pregunta. Espera un segundo y púlsalo otra vez. Los archivos de `C:\Prueba niñez` siguen existiendo.
10. Repite los pasos 2 y 3 con la ventana maximizada.
11. Con el selector abierto, intenta pulsar otro **Elegir imagen…**. No debe abrirse un segundo selector.
12. Escribe un texto sin pulsar **Guardar texto**, cierra el juego con la X y vuelve a abrirlo. El texto sigue ahí.
13. Graba una voz de prueba y, sin guardarla, pulsa la X y luego Alt + F4. Debe verse una sola pregunta. Prueba sus tres respuestas.
14. Cambia una foto que ya habías elegido y cierra el juego desde el Administrador de tareas nada más confirmar. Al abrirlo debe verse la foto anterior o la nueva, nunca un cuadro vacío. En Windows, Godot retira el archivo anterior un instante antes de colocar el nuevo.
15. En Radio → **Agregar canciones…** elige `canción.mp3`, `otra.wav` y `falsa.png` a la vez con Ctrl. Las dos primeras quedan en la lista y el aviso nombra la tercera. Enciende la radio, cambia con 1 y 2, y reinicia: siguen ahí.

## Validación con micrófono real (pendiente)

Necesita a una persona que acepte grabarse. Usa un perfil de pruebas y activa `driver/enable_input` solo en esa copia.

1. Graba, escucha y guarda una voz. Repite con la radio encendida junto al portarretrato: la voz debe entenderse.
2. Graba otra y pulsa Esc. Debe preguntar antes de salir sin guardar, con el foco en **Seguir aquí**. Repite cerrando con la X, también a mitad de una grabación.
3. Deniega el micrófono en el sistema y graba. A los 3 segundos debe aparecer «No se oye nada. Revisa el micrófono.», y Esc debe permitir volver.

## Validación con usuarios (pendiente)

Las pruebas miden tamaños, contraste y comportamiento, no comprensión. La sesión está preparada en [VALIDACION_USUARIOS.md](VALIDACION_USUARIOS.md). Lo que falta por resolver está en [PENDIENTES.md](PENDIENTES.md).
