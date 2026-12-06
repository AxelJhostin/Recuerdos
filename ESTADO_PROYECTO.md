# Recuerdos · Estado y próximos trabajos

**Revisión del 5 de diciembre de 2026.** La prioridad de esta ronda es pulir la exploración con teclado. La cámara del pórtico ya pasó su prueba. Los siguientes trabajos de pulido son la guía de controles y los avisos de interacción. La selección de personaje tiene además una incidencia abierta que se puede revisar en paralelo.

## Tareas que se pueden tomar

| Trabajo | Cómo reproducirlo y dónde mirar | Cuándo darlo por resuelto |
| --- | --- | --- |
| **1. Hacer más discreta la guía de controles** | Con F5, acercarse a un portarretrato y pulsar E. En las capturas, el panel inferior izquierdo llega a cubrir la mano y parte del marco. Revisar `scripts/guia_controles.gd` y el panel `Interfaz/Controles` del nivel. | Probar en ventana pequeña y maximizada. Los atajos se leen en ambas, las dos manos y la fotografía quedan visibles durante la inspección y al salir vuelve la guía de exploración. |
| **2. Aclarar el aviso cuando coinciden objetos** | Recorrer el camino hasta el banco bajo la pérgola. La enredadera y el asiento tienen áreas próximas. Comparar el texto antes y después de entrar al alcance de F. Repetir mirando dos macetas cercanas. Revisar `_actualizar_indicacion` y `_objeto_cercano` en `scripts/agarre_oso.gd`. | Cuando F ya permite sentarse, su aviso se distingue del texto de la enredadera. Al pulsar E se recoge el mismo objeto que anuncia la guía. Comprobar con ambos personajes. |
| **Selección inicial con teclado** | El 2 de diciembre se reprodujo un error de `set_input_as_handled` al pulsar Intro durante el cambio de escena. También se comunicó una posible discrepancia entre personaje elegido y cargado. Repetir desde F5 con cada personaje, primero con flechas e Intro y después con el botón Comenzar. Revisar `scripts/seleccion_personaje.gd` y el autoload `Partida`. | Las cuatro combinaciones cargan el personaje elegido y el depurador termina sin errores. El botón Comenzar permitió continuar en la prueba anterior. Comprobar también el saludo inicial del Abuelito después de la recuperación de sus clips. |

Para repartir el trabajo, cada persona puede anotar su tarea en la rama o PR que abra. En la revisión conviene indicar personaje, tamaño de ventana, pasos y resultado observado. Una captura ayuda para el panel y un vídeo corto para movimientos de cámara.

## Qué se ha probado y qué repetir al tocar cada sistema

| Sistema | Resultado de las pruebas de esta versión | Recorrido breve para repetir |
| --- | --- | --- |
| Cámara, puerta y pórtico | Con ambos personajes se probaron ocho recorridos combinando marcha o carrera y giro a izquierda o derecha. El mayor cambio de distancia por fotograma fue de unos 5 cm a 60 FPS y ambos permanecieron visibles. | Abrir con G desde la sala, salir, girar junto al marco y volver. Repetir con Shift. Si se cambia la puerta, comprobar también que el cierre espera cuando alguien ocupa su recorrido. |
| Movimiento y asientos | Ambos caminan a 1,8 m/s y corren a 3,6 m/s. Se comprobó la pose en la silla blanca y la recuperación de la colisión al levantarse. Ambos llegaron al banco del jardín desde las piedras y regresaron por la rampa. | Probar ↑, Shift + ↑ y F. Después de levantarse, caminar junto al mueble. Queda por revisar el apoyo en el sofá y la butaca desde distintos ángulos. |
| Transporte | En 26 combinaciones se probó recoger, caminar, girar, correr, colocar y volver a recoger el oso, la pelota, el triciclo, siete macetas y tres suculentas con los dos personajes. | Recoger con E y colocar con E o Q en una superficie libre. Al ajustar la selección, revisar también los recuerdos pequeños que quedaron fuera de esa prueba. |
| Inspección | Se probaron ocho cuadros con ambos personajes, incluidos giro diagonal, zoom y devolución. | Con las manos libres, pulsar E, girar con las flechas, acercar o alejar con Z/X y devolver con Esc. Revisar el encuadre con la guía de controles visible. |
| Entorno | Se revisaron la luz de tarde que entra desde el patio, el césped visto por la ventana y el paisaje exterior desde el pórtico, el patio y el banco. | Tras cambiar luces o materiales, comparar las mismas vistas y comprobar que los cuadros sigan siendo legibles dentro de la sala. |

Las pruebas de movimiento usaron 3 de las 21 acciones disponibles por personaje. Si se decide usar otra acción, revisar su clip en el modelo correspondiente y probar la transición durante la partida.

## Decisiones pendientes del equipo

La premisa relaciona los recuerdos familiares con el Alzheimer en etapa intermedia. Siguen por definir la historia, los objetivos, los diálogos, el papel de Estudiante PUCE y la relación de esa temática con las mecánicas. También queda pendiente la evaluación con usuarios. Estas decisiones corresponden a una etapa posterior al pulido actual.

Para abrir el juego, consultar el [README](README.md). Para localizar escenas, scripts y fuentes editables, consultar el [mapa técnico](MAPA_TECNICO.md). Los cuidados de Godot, Blender y Git LFS están en la [guía de trabajo](AGENTS.md).
