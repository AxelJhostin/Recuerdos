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
| `cierre` | `con` o `sin`, luego `menu`, `ventana`, `ventana_voz` o `ventana_radio`, y ciclos | Recursos pendientes al salir |
| `preferencias` | `escribir`, `leer`, `leer`, `cambiar`, `cambiado`, `restablecer`, en ese orden y desde un perfil vacío | Reinicios y los ocho cuadros |
| `archivos` | `fallos`, `ilegibles`, `escritura`, `antiguas`, `danado` | Archivos inválidos y errores de guardado. Los dos últimos necesitan un `configuracion.cfg` preparado, descrito en el propio guion |
| `teclado` | `800x450` y personaje | Recorrido con teclado y ratón |
| `capturas` | `800x450`, `1440x810` o `max`, personaje, carpeta, `normal` o `grande` | Solapes y capturas. Sin `--headless` y con `--disable-vsync` |

Para `antiguas`, `configuracion.cfg` debe tener `volumen_musica=0.4` y la descripción `"Texto antiguo"` del portarretrato, junto a valores de tipo equivocado (por ejemplo `silencio="no"`). Para `danado`, corta el archivo sin cerrar la llave de `descripciones`.

## Validación manual en Windows (pendiente)

Anota versión de Windows, tamaño de ventana y resultado de cada paso.

1. Prepara una carpeta `C:\Prueba niñez` con `foto ñ.png`, `foto.jpg`, `canción.mp3`, `otra.wav` y `falsa.png` (un `.txt` renombrado).
2. Abre la copia, pulsa K → Cuadros → **Elegir imagen…** en Recuerdo familiar 1. Debe abrirse el selector de Windows en Imágenes, por encima del juego.
3. Cancela con Esc y repite cerrando con la X. La foto no cambia, Configuración sigue abierta y el teclado responde.
4. Elige `foto ñ.png`. La miniatura cambia y aparece «Imagen personalizada». Los otros siete cuadros siguen igual.
5. Elige `falsa.png`. Aparece «No se pudo abrir la imagen» y se conserva la foto anterior.
6. En Sonido → **Elegir canción…** elige `canción.mp3` y después `otra.wav`. Debe oírse cada una y verse «Canción personal (WAV)».
7. Reinicia el juego dos veces: se conservan la foto y la canción.
8. Mueve los originales a otra carpeta y reinicia: el juego sigue mostrando sus copias.
9. Pulsa **Predeterminada** y **Usar la predeterminada**. Los archivos de `C:\Prueba niñez` siguen existiendo.
10. Repite los pasos 2 y 3 con la ventana maximizada.
