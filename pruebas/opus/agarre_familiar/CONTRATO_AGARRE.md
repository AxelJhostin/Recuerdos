# Contrato de agarre familiar

`scripts/agarre_familiar/perfiles.gd` dice cómo poner los dedos, la palma y la segunda mano al sostener cada recuerdo. No guarda estado, no crea nodos y no modifica lo que recibe. Mueve solo dedos: el cuerpo, los brazos, las muñecas y las trayectorias son de Codex.

## Llamadas

```gdscript
const Perfiles := preload("res://scripts/agarre_familiar/perfiles.gd")

# Al recoger. Los límites van en el espacio de la raíz del objeto, sin su escala.
var datos := Perfiles.perfil(objeto, limites_locales)
var derecha := Perfiles.preparar(esqueleto, datos, false)
var izquierda := Perfiles.preparar(esqueleto, datos, true) if datos.dos_manos else {}

# Dentro del modificador, en cada fotograma, después del brazo.
var giros := Perfiles.rotaciones(derecha, cierre)
giros.merge(Perfiles.rotaciones(izquierda, cierre))
for hueso in giros:
	esqueleto.set_bone_pose_rotation(hueso, giros[hueso])
```

| Dato | Significado |
| --- | --- |
| `tipo` | `asa`, `cuello`, `barra`, `pinza`, `plano`, `canto`, `bajo`, `borde`, `redondo`, `suave` o `palma` |
| `derecha` | Contacto de la mano derecha en el espacio del objeto. Con `ContactoMano`, coincide con el marcador |
| `dos_manos`, `izquierda` | Si corresponde usar la otra mano, y su contacto en el espacio del objeto. `IDENTITY` si no se usa |
| `objeto` | Añadido al contrato. Nombre del archivo de la escena, u `osito` |
| `giro` | Añadido al contrato. Orientación del objeto respecto al personaje mientras lo sostiene |

`rotaciones()` devuelve rotaciones locales absolutas y normalizadas. `0.0` es la mano que se acerca y `1.0`, el agarre completo. Si faltan huesos, omite ese dedo; sin esqueleto o sin mano devuelve `{}`.

Con `cierre = 0.0` los dedos no están en la pose del clip, sino algo abiertos. Para no dar un salto al empezar o terminar, mezclar entre la pose animada y estas rotaciones con un peso propio.

## La palma: `apoyo_palma()`

En la base 2ea5d1c la palma mira al cuerpo y el objeto se extiende hacia fuera. El marcador coincide con la mano, pero **el objeto queda junto al dorso** y ningún cierre de dedos lo rodea. Por eso se añadieron `giro` y esta función, sin cambiar las tres acordadas:

```gdscript
var apoyo := Perfiles.apoyo_palma(esqueleto, datos, false)   # true para la izquierda
```

- `apoyo.origin`: punto de la palma que toca el contacto, en el espacio del hueso de la mano y en unidades del esqueleto.
- `apoyo.basis.inverse()`: orientación del hueso de la mano respecto al personaje.

Ejes del personaje: `+Z` frente, `+Y` arriba, `+X` su izquierda. Ejes internos de la palma: `x` hacia el índice, `y` hacia los nudillos y `z` saliendo de la palma.

## Conexión propuesta

Referida a `codex/animacion-interaccion` en `accaae5`. No se ha aplicado ni probado allí.

1. `agarre_oso.gd`, al preparar la recogida (línea 199): obtener `datos` con los límites locales y usar `contacto_local = datos.derecha.origin`. Sustituye al marcador y al cálculo `0.46 / 0.25`.
2. `agarre_oso.gd:303`: `orientacion = datos.giro` en lugar de `contacto.basis.inverse()`. Es imprescindible hacerlo junto con el paso 3.
3. `caminar.gd`, `preparar_transporte()`: `punto_agarre.position = apoyo.origin`, en lugar de `_ubicar_agarre()`. `pose_transporte.palma` ya toma ese valor.
4. `pose_transporte.gd`, `tomar_pose()`: `base_mano = marco.basis.orthonormalized() * apoyo.basis.inverse()`, con `marco = esqueleto.global_transform.affine_inverse() * marco_personaje()`. Guardar las preparaciones en lugar de `_ajustar_dedos()`.
5. `pose_transporte.gd:74`: aplicar `rotaciones(preparacion, cierre)`.
6. Si `datos.dos_manos`, resolver el brazo izquierdo después de colocar el objeto. Contacto: `objeto.global_transform * datos.izquierda.origin`. Muñeca: `contacto - base * apoyo_izquierdo.origin`, con la `base` del paso 4 calculada para la izquierda.
7. Al soltar, vaciar las preparaciones de ambas manos y bajar el peso del brazo izquierdo hasta su animación.

`banco_comun.gd` hace los pasos 1 a 6 en `sujetar()` y `_destino()`, con el mismo punto de reposo que `pose_transporte.gd`. Su brazo es solo de prueba.

Como `giro` cambia la orientación del objeto, `medir_carga()` recibirá otra caja. Hay que repetir la prueba de paredes, giros y puertas.

## Objetos

| Tipo | Objetos | Manos |
| --- | --- | --- |
| `asa` | Tazas, cafés y regadera | 1 |
| `cuello` | Florero | 1 |
| `barra` | Triciclo | 1 |
| `pinza` | Bolígrafo y gafas | 1 |
| `plano` | Carta, cartas guardadas y álbum | 1 |
| `plano` | Bandeja | 2 |
| `canto` | Portarretrato | 1 |
| `bajo` | Carrito | 1 |
| `bajo` | Libros, álbumes de los hijos y tejido | 2 |
| `borde` | Cesta y las siete macetas grandes | 2 |
| `redondo` | Pelota | 2 |
| `suave` | Osito | 1 |
| `palma` | Suculentas, y cualquier objeto desconocido | 1 |

Las posturas y los ajustes por objeto están en `recursos/agarre_familiar/posturas.gd`. `calibracion.gd` es generado: guarda dónde se detiene cada dedo de cada personaje. La mano se reconoce por la proporción entre pulgar y palma (0,726 la Abuelita y 0,842 el Abuelito), no por el nombre del modelo.

## Límites conocidos

- **Triciclo:** la mano se apoya sobre el manillar sin rodearlo por completo y la rueda cruza la pierna. Necesita más altura y separación del brazo.
- **Carrito:** la malla no tiene fondo. Solo el pulgar toca una superficie medible y la prueba lo exceptúa.
- **Osito:** se sostiene de la cabeza con una mano, porque así lo marca su contacto.
- **Suculentas:** los dedos quedan cerca del borde y rozan las hojas. El follaje no cuenta como contacto.
- **Piezas grandes:** los brazos del banco llegan justos con la bandeja. Si el reposo se aleja del cuerpo, la izquierda dejará de alcanzar.
- Por decisión de Axel no se siguió puliendo el cierre dedo por dedo.

## Pruebas

Preparar la copia aislada como indica [LEEME.md](../LEEME.md).

```
Godot --headless --path <copia> --script res://pruebas/opus/ejecutar.gd -- agarre_familiar/contrato
Godot --headless --path <copia> --script res://pruebas/opus/ejecutar.gd -- agarre_familiar/cambio
Godot --headless --path <copia> --script res://pruebas/opus/ejecutar.gd -- agarre_familiar/contacto Abuelita
Godot --headless --path <copia> --script res://pruebas/opus/ejecutar.gd -- agarre_familiar/contacto Abuelito
Godot --path <copia> --script res://pruebas/opus/ejecutar.gd -- agarre_familiar/galeria Abuelita taza_del_patio_1,pelota <lámina.png> 1
```

| Prueba | Criterio |
| --- | --- |
| `contrato` | Claves, marcador respetado, solo dedos de la mano pedida, valores finitos y repetibles, sin saltos, huesos ausentes, contacto a menos de 1 cm y objeto delante de la palma |
| `cambio` | Doce cambios de personaje sin objetos, recursos ni nodos acumulados y sin tocar reposos, poses, animaciones ni datos compartidos |
| `contacto` | En metros y con la escala real: marcador a menos de 1 cm, dos dedos apoyados por mano, piel hundida menos de 4 mm y ningún hueso dentro de la malla, también a 25, 50 y 75 % y al volver |
| `galeria` | Lámina para revisar a la vista. Añadir `base` al final muestra el agarre de 2ea5d1c |

Tras cambiar una postura, un contacto o un modelo, regenerar la calibración y repetir `contacto`:

```
Godot --headless --path <copia> --script res://pruebas/opus/ejecutar.gd -- agarre_familiar/calibrar <ruta absoluta de calibracion.gd>
```
