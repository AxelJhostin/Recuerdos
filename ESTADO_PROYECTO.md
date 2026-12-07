# Recuerdos · Estado y próximos trabajos

**Revisión del 7 de diciembre de 2026.** La prioridad de esta ronda es pulir la exploración con teclado. La cámara del pórtico ya pasó su prueba. La guía de controles ya se revisó en dos tamaños de ventana. Se unificó el objetivo de interacción y el aviso. Tab permite alternar los objetos que coinciden dentro del alcance.

## Tareas que se pueden tomar

| Trabajo | Cómo reproducirlo y dónde mirar | Cuándo darlo por resuelto |
| --- | --- | --- |
| **Aclarar el aviso cuando coinciden objetos** | Recorrer el camino hasta el banco bajo la pérgola. La enredadera y el asiento tienen áreas próximas. Comparar el texto antes y después de entrar al alcance de F. Repetir mirando dos macetas cercanas. La selección con Tab ya está integrada. Repetir el recorrido jugado tras ajustar las colisiones de las mesas. Revisar `_actualizar_indicacion` y `_objeto_cercano` en `scripts/agarre_oso.gd`. | Cuando F ya permite sentarse, su aviso se distingue del texto de la enredadera. Al pulsar E se recoge el mismo objeto que anuncia la guía. Comprobar con ambos personajes. |

Para repartir el trabajo, cada persona puede anotar su tarea en la rama o PR que abra. En la revisión conviene indicar personaje, tamaño de ventana, pasos y resultado observado. Una captura ayuda para el panel y un vídeo corto para movimientos de cámara.

## Qué se ha probado y qué repetir al tocar cada sistema

| Sistema | Resultado de las pruebas de esta versión | Recorrido breve para repetir |
| --- | --- | --- |
| Inicio en el pórtico | Ambos personajes aparecen frente a la puerta, apoyados en la plataforma. Se comprobó iniciar desde la selección, abrir con G y entrar con ↑. | Ejecutar F5 y comenzar con cada personaje. |
| Selección inicial | Se comprobó la carga del modelo elegido al iniciar con Intro y con Comenzar para ambos personajes. | Desde F5, cambiar la selección con las flechas e iniciar. Comprobar el modelo y su saludo. |
| Guía de controles | Al observar el portarretrato familiar en ventana de 720 × 450 y maximizada de 2940 × 1598, la guía quedó arriba a la izquierda y dejó visibles ambas manos y la foto. Al devolverlo, los atajos de exploración volvieron abajo. | Acercarse al portarretrato, pulsar E y devolverlo con Esc. Repetir en ambos tamaños. |
| Límites del patio | Se cerraron los huecos junto a la casa y el perímetro de la cerca con cinco cajas en la capa 5. Pasaron 28 intentos de salida combinando ambos personajes, marcha y carrera. Ambos cruzaron el paso central sala-patio. | Caminar y correr contra los dos huecos junto a la casa, ambos costados y la cerca del fondo. |
| Cámara al sentarse | Se revisaron seis asientos con ambos modelos. La cámara pasa a una diagonal frontal y recupera el seguimiento trasero al levantarse. Se redujeron ligeramente las velocidades de seguimiento y giro. | Pulsar F en banco, butaca, sofá y sillas. Levantarse con F o flechas y volver a caminar. |
| Cámara, puerta y pórtico | Con ambos personajes se probaron ocho recorridos combinando marcha o carrera y giro a izquierda o derecha. El mayor cambio de distancia por fotograma fue de unos 5 cm a 60 FPS y ambos permanecieron visibles. | Abrir con G desde la sala, salir, girar junto al marco y volver. Repetir con Shift. Si se cambia la puerta, comprobar también que el cierre espera cuando alguien ocupa su recorrido. |
| Movimiento y asientos | Ambos caminan a 1,8 m/s y corren a 3,6 m/s. Se comprobó la pose en la silla blanca y la recuperación de la colisión al levantarse. Ambos llegaron al banco del jardín desde las piedras y regresaron por la rampa. | Probar ↑, Shift + ↑ y F. Después de levantarse, caminar junto al mueble. Queda por revisar el apoyo en el sofá y la butaca desde distintos ángulos. |
| Acceso a objetos | Se probaron los 31 transportables con cada personaje desde posiciones de aproximación sin solapamientos sólidos, usando la selección con Tab y la acción de E. Se verificó la devolución del portarretrato y la colocación en superficies libres. | Recorrer la mesa de cartas, la consola y las mesas del patio. Elegir con Tab cuando haya varios objetos y confirmar con E. |
| Transporte | En 26 combinaciones se probó recoger, caminar, girar, correr, colocar y volver a recoger el oso, la pelota, el triciclo, siete macetas y tres suculentas con los dos personajes. La prueba PL1-U2 ejercitó además el receptor de clic y la colocación de los 31 transportables con cada modelo. | Recoger con E y colocar con E o Q en una superficie libre. Incluir el bolígrafo para comprobar el apoyo de los objetos finos. |
| Inspección | Se probaron ocho cuadros con ambos personajes, incluidos giro diagonal, zoom y devolución. | Con las manos libres, pulsar E, girar con las flechas, acercar o alejar con Z/X y devolver con Esc. Revisar el encuadre con la guía de controles visible. |
| Ajuste de fotografías | Se verificaron 24 combinaciones de los ocho marcos con imágenes horizontales, verticales y cuadradas. Se conserva toda la foto, centrada y sin deformación, con paspartú crema cuando las proporciones difieren. También se revisaron la inspección y la restauración del cuadro de pared y del portarretrato con ambos personajes. Se retiró el letrero «Nuestra familia» de la sala. | Elegir fotos de distintas proporciones en Configuración → Cuadros. Comprobar las cuatro esquinas de la foto, observar con E y volver a Predeterminada. Las fotos ya guardadas se ajustan al cargar la partida. |
| Paisaje TerraBrush | El panorama anterior se sustituyó por terreno editable, lago y arboleda distante. Se revisan vistas desde patio y pórtico. | Seleccionar Terreno en escenas/valle_terrabrush.tscn para esculpir o pintar. |
| Cielo Sky3D | Se revisaron la sala y el patio con el cielo atmosférico a las 16:00 y nubes. | Comparar el encuadre del patio y la luz que entra en la sala. |
| Entorno | Se revisaron la luz de tarde que entra desde el patio, el césped visto por la ventana y el paisaje exterior desde el pórtico, el patio y el banco. | Tras cambiar luces o materiales, comparar las mismas vistas y comprobar que los cuadros sigan siendo legibles dentro de la sala. |
| Configuración y música | Desde Godot 4.7.2 se comprobó que la música suena en bucle, que el deslizador cambia el bus `Musica`, que abrir la ruedita pausa el juego y cerrarla lo reanuda, y que el cambio de imagen se aplica en plena partida y «Predeterminada» recupera la original. El ajuste completo de fotos se detalla arriba. Falta probar el selector de archivos nativo en Windows. | Pulsar la ruedita, mover ambos volúmenes, elegir una imagen para un cuadro, entrar a la partida y observarlo con E. Volver a la predeterminada y reiniciar el juego para comprobar que se recuerda. |

Las pruebas de movimiento usaron 3 de las 21 acciones disponibles por personaje. Si se decide usar otra acción, revisar su clip en el modelo correspondiente y probar la transición durante la partida.

## Decisiones pendientes del equipo

La premisa relaciona los recuerdos familiares con el Alzheimer en etapa intermedia. Siguen por definir la historia, los objetivos, los diálogos, el papel de Estudiante PUCE y la relación de esa temática con las mecánicas. También queda pendiente la evaluación con usuarios. Estas decisiones corresponden a una etapa posterior al pulido actual.

Para abrir el juego, consultar el [README](README.md). Para localizar escenas, scripts y fuentes editables, consultar el [mapa técnico](MAPA_TECNICO.md). Los cuidados de Godot, Blender y Git LFS están en la [guía de trabajo](AGENTS.md).
