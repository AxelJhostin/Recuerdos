# Recuerdos · Estado de la entrega

El desarrollo de esta versión se cerró con la integración publicada en `main` (`76f8050`). El recorrido en Godot 4.7.2 para macOS pasó 16 de 16 comprobaciones por personaje. Se probaron los 31 objetos transportables con la Abuelita y el Abuelito.

## Únicas validaciones pendientes

- [ ] **Audio real.** [Probar el micrófono y los altavoces](pruebas/opus/LEEME.md#validación-con-micrófono-real-pendiente). Grabar una voz, reiniciar, repetir con R y comprobar que se entiende sobre la música y la radio. Revisar también el aviso al denegar el permiso.
- [ ] **Jugadores y acompañantes.** Seguir la [guía de validación](pruebas/opus/VALIDACION_USUARIOS.md) para observar si se entienden los controles, los pictogramas y las pistas, y si el texto se lee con comodidad.

Se conserva el comportamiento actual de los agarres, las animaciones, la cámara y las colisiones. Quedan fuera del alcance las mejoras adicionales y las pruebas en Windows. El equipo no ha validado esta versión en Windows.

## Registro técnico e histórico

Las listas de rondas anteriores y las consignas académicas que siguen se conservan como referencia. La lista de arriba define el trabajo vigente. Véase el [historial de integración](RELEVO.md).

## Agarres y puerta del pórtico

La Abuelita y el Abuelito flexionan el torso y las rodillas según la altura del objeto. Al recogerlo extienden el brazo y lo levantan. Al colocarlo comprueban el apoyo antes de retirar la mano. Se mantienen las teclas E y Q y la inspección independiente de cuadros.

En Godot 4.7.2 se probaron los 31 transportables con cada personaje, las colisiones de la bandeja y el contacto con una carta en el suelo. Los perfiles de agarre ajustan los dedos y los puntos de apoyo. La prueba de transporte mide también el contacto de la mano izquierda al girar y correr.

Con G se prueba la apertura y el cierre desde los dos lados, con las manos libres, con el osito y con la bandeja. Si no hay un camino directo hasta el pomo o las dos manos están ocupadas, la puerta conserva su movimiento y sus colisiones sin forzar el gesto. La revisión visual cubrió una selección de ángulos.

## Álbum y radio

El [álbum](pruebas/opus/ALBUM.md) permite repasar los recuerdos sin avanzar el recorrido. La radio responde al pulsar. Quitar y volver a añadir una canción conserva su texto y su voz. Borrar la última voz disponible retira la propuesta de escuchar un recuerdo.

## Asientos

La Abuelita y el Abuelito pueden sentarse y levantarse del banco, el sofá, la butaca, la silla para escribir y las dos sillas del patio. En Godot 4.7.2 pasaron las doce combinaciones de personaje y mueble, incluida la pausa y la salida con flechas. Se comprobó con ambos que guardar durante la entrada recupera la posición de pie y guardar durante la salida recupera la posición sentada. El recorrido acompañado pasó 16 comprobaciones por personaje.

## Recorrido integrado

La rama de integración incluye las rondas 4 a 7, el guardado del nivel y los recuerdos de los ocho cuadros y 30 objetos. El recorrido acompañado propone ocho actividades opcionales. También se puede explorar libremente. La familia aporta la historia con sus propios recuerdos.

En Godot 4.7.2 para macOS, [recorrido real](pruebas/opus/recorrido_real.gd) pasó 16 comprobaciones por personaje con las teclas del juego. [Guardado del nivel](pruebas/codex/guardado_nivel.gd) pasó al cerrar y reabrir el juego con ambos personajes. Pasaron también 55 comprobaciones de objetivos simulados y 25 de archivos. La prueba de tonos pasó 17 comprobaciones en esta ejecución. Opus corrigió la prueba que podía perder tonos breves entre fotogramas.

En la sexta ronda integrada pasaron las pruebas de archivos musicales (30), radio (21), recuerdos (15), partida (9), mezcla (9), tonos (17) y recorrido real (16 por personaje). Se usaron perfiles de prueba, señales sintéticas y entrada de micrófono desactivada. La biblioteca sobrevivió a los cambios de personaje y al reinicio de partida.

Queda validar el micrófono real, el selector y el cierre en Windows, la recuperación tras interrupciones del sistema y la comprensión de mensajes y pistas con jugadores y acompañantes.

## Tercera ronda y física de objetos

La rama `integracion/recuerdos-01` incorpora la entrega de Opus `8719887`. En macOS con Godot 4.7.2 pasaron 324 comprobaciones en 22 ejecuciones de protección de datos, acciones simultáneas, audio, preferencias y cierre. Se usaron perfiles aislados y datos sintéticos. Falta la validación real de Windows y micrófono. La prueba de disco lleno y los cortes forzados de Opus no se repitieron en esta integración.

En la prueba con ambos personajes, la bandeja atravesaba un muro lateral al correr y podía soltarse con media base fuera de la mesa. Ahora se comprueba el espacio que ocupa al desplazarse, frenar y girar. Para colocarla se solicita apoyo en cinco puntos y se rechaza una superficie ocupada. Los objetos pequeños pueden desplazarse hasta 12 cm hacia un lado para evitar una junta. Una caja aproxima el volumen visible, así que en macetas con hojas puede limitar el paso antes de que toque la parte sólida.

Para repetir en una copia importada con perfil de prueba, ejecutar `godot --headless --max-fps 60 --script res://pruebas/codex/fisica_objetos.gd`. También se verifican los 31 transportables por personaje en `seleccion.gd` y el recorrido continuo en `recorrido.gd`. La prueba específica de colisión contra el muro usa la bandeja.

## Integración de la segunda ronda

En la rama `integracion/recuerdos-01`, el recorrido y la selección terminaron con cero fallos con ambos personajes. Se verificaron los nombres de los ocho cuadros al observarlos. La guía en 800 × 450 usa pictogramas de unos 20 px y título de 13 px con el tamaño normal. Las pruebas de contraste y capturas pasaron con letra normal y grande en esa resolución.

El cierre normal de ambos guiones usa la notificación de cierre de ventana. Los registros detallados terminaron sin los avisos de recursos de las pruebas anteriores. Si una comprobación falla, el guion devuelve 1. Se probaron la mezcla y las tomas con datos sintéticos. Estas mediciones iniciales preceden a la tercera ronda.

## Comprobaciones de rondas anteriores

Ya pasaron 38 casos por personaje en Godot. Se probaron 31 objetos transportables y ocho cuadros. El portarretrato pertenece a ambos conjuntos. Las pruebas partieron de posiciones cercanas a cada objeto.

1. [x] **Recorrido continuo.** Ambos personajes pasaron del menú al pórtico, recogieron una carta, observaron y devolvieron un cuadro, llevaron el oso al patio, tomaron una taza, se sentaron y se levantaron del banco. Después cerraron y abrieron la puerta desde dentro, salieron, volvieron a entrar y regresaron al menú. Se comprobó la vista en 800 × 450. Repetir tras integrar cambios de interfaz.
2. [x] **Agarre visual.** Se revisaron en movimiento las siete macetas, tres suculentas, la bandeja, el álbum, el bolígrafo, la carta, las cartas guardadas y las gafas con ambos personajes. Los cinco recuerdos pequeños tienen puntos de contacto individuales. Las siete macetas grandes se sujetan por el borde con ambas manos.
3. [ ] **Audio.** Escuchar voces reales con música y radio, repetir con R, denegar el micrófono y comprobar la salida con un dispositivo real. La prueba de agarre a velocidad normal terminó sin avisos.
4. [ ] **Accesibilidad.** Validar con jugadores la lectura, el foco, los iconos y los avisos en silencio en ventana pequeña y maximizada. Probar el selector de archivos en Windows.
5. [x] **Copia limpia en macOS.** El [ZIP del equipo](README.md#abrir-el-proyecto) se importó sin caché en Godot 4.7.2. Se verificaron 162 recursos LFS. Al reiniciar se conservaron los volúmenes de voz y música, los controles grandes, la imagen, la descripción y un WAV de prueba. La prueba cubrió macOS.

Las familias pueden personalizar las descripciones de los ocho cuadros.

### Repetir el recorrido

Usar una copia importada con nombre de proyecto único que empiece por `RecuerdosPruebasOpus`. La prueba reinicia el recorrido antes de cada personaje. Ejecutar desde la raíz de esa copia.

```sh
godot --headless --max-fps 60 --script res://pruebas/codex/recorrido.gd
godot --headless --max-fps 60 --script res://pruebas/codex/seleccion.gd
```

La prueba de selección recorre con Tab los objetos de las mesas de cartas, jardinería y café. Verifica el contorno y el aviso, recoge con E y coloca con Q. En una segunda fase sitúa los transportables en una zona libre para comprobar el agarre al correr y girar, así como la orientación al soltar.

La prueba de recorrido usa las entradas de movimiento a 60 pasos físicos por segundo. Comprueba las posiciones alcanzadas, las acciones y el encuadre del torso. El límite de 30 cm por paso permite detectar saltos bruscos. La prueba visual sigue siendo necesaria para comprobar oclusiones y postura de los dedos. Al cerrar la prueba gráfica quedaron dos instancias de ObjectDB pendientes. En la prueba sin ventana a velocidad normal con audio Dummy, Godot indicó ocho instancias y tres recursos (foco y ambiente de patio) incluso tras detener los reproductores. Contrastar con la salida normal del menú antes de atribuirlo al juego.

### Rendimiento del paisaje

TerraBrush usa cuatro niveles de detalle. El árbol del patio mantiene la copa original y proyecta una sombra simplificada. Para comparar cambios, ejecutar en una copia importada con perfil de prueba y ventana gráfica.

```sh
godot --resolution 1440x810 --script res://pruebas/codex/paisaje.gd
```

Godot 4.7.2 con Metal en Apple M4 registró estas primitivas por fotograma a 1440 × 810 con cámara fija.

| Vista | Antes | Después | Reducción |
| --- | ---: | ---: | ---: |
| Sala | 1 776 676 | 944 952 | 46,8 % |
| Patio | 357 430 | 331 422 | 7,3 % |
| Pórtico | 1 457 219 | 623 343 | 57,2 % |
| Banco | 1 290 912 | 1 164 692 | 9,8 % |
| Lago | 2 669 416 | 1 555 632 | 41,7 % |

También se ejecutaron las cinco vistas a 800 × 450. El controlador no proporcionó tiempos de GPU. La reducción de geometría no permite deducir el aumento de FPS. Si se amplía la zona jugable, comprobar que el terreno sigue cubriendo el horizonte.

## Validación de TA1-U2

Se probó en Godot 4.7.2 con audio de prueba y salida simulada. Se verificaron la asociación por cuadro, la reproducción y detención, la cancelación, el rechazo del silencio y el reemplazo y borrado durante la inspección. Al salir de la prueba Godot avisó de dos instancias de ObjectDB pendientes de liberar. Falta investigar ese aviso.

1. Axel confirmó la grabación con micrófono y la recuperación al reiniciar. Revisar la nueva mezcla con voces reales, el permiso denegado y la claridad frente a la radio. Probar **R** durante la inspección y el control **Voz de los recuerdos** al escuchar una toma.
2. Repetir el recorrido completo con ambos personajes, revisar cámara, colisiones, animaciones e interfaz en dos tamaños de ventana y registrar errores reproducibles.
3. Para el video continuo con sonido y enlace público, usar material de demostración autorizado. Las voces locales se configuran en el equipo donde se graba.

El juego ya marca el objetivo de E con un contorno dorado. La guía identifica la acción disponible y Tab permite cambiar de objeto. El menú incorpora cuatro tonos y conserva los avisos visuales.

## Plan de implementación PL2-U2

El enunciado pide una interfaz completa en el lobby y durante la partida, controles con pictogramas, retroalimentación sonora, autoloads con responsabilidades y orden claros, audio de interfaz y espacial, y preferencias locales en `user://`. El informe, las capturas de entrega y el video se prepararán después de implementar y comprobar el juego.

### Estado encontrado por lectura del código

| Requisito | Base existente | Trabajo pendiente |
| --- | --- | --- |
| Lobby y HUD completos | Selección de ambos personajes, Comenzar, configuración global, guía contextual y lectura de cuadros. | Comprobar la pausa y el regreso al inicio en el equipo de entrega. |
| Pictogramas comprensibles | Engranaje con K, pestañas con iconos y guía de acciones con tecla, pictograma y texto. | Validar con jugadores si reconocen los símbolos y leen los textos con comodidad. |
| Accesibilidad de interacción | Flechas para elegir personaje o pestaña, Tab y Mayús + Tab para navegar, Intro para activar, K para configurar y Esc para regresar. | Revisar el diálogo nativo al elegir archivos en cada plataforma de entrega. |
| Audio | AudioStreamPlayer para música, narraciones y tonos de interfaz, AudioStreamPlayer3D para la radio. Los cuatro tonos originales se sintetizaron para el juego y están en `audio/interfaz/`. | Validar con jugadores que se distingan los tonos de foco, confirmación, guardado y error. |
| Persistencia | ConfigFile conserva volúmenes, silencio, música, imágenes, descripciones y texto grande. Se verificó la lectura de ajustes anteriores. | Repetir el reinicio con la copia de entrega. |
| Jerarquía global | Partida → Configuracion → MenuConfiguracion. El mapa técnico explica el orden y las dependencias. | Capturar la pestaña Globales de Godot para el informe. |

### Lista histórica de PL2-U2

1. Probar una partida continua con cada personaje desde el lobby. Revisar el selector de imágenes y canciones, la radio, los cuadros y los asientos con teclado y ratón.
2. Se revisaron la interfaz en 800×450 y la lectura de cuadros también en 1440×810. Se comprobaron el foco en los volúmenes, el ajuste de texto grande y el desplazamiento con W y S. Queda validar con jugadores la comprensión de pictogramas y la comodidad de lectura, también en silencio.
3. Repetir en Windows la importación de la revisión integrada desde una carpeta nueva, sin caché ni preferencias previas.
4. Grabar el recorrido continuo con audio y comprobar el acceso público al enlace. Preparar el PDF institucional con capturas del lobby, HUD y autoloads, fragmentos comentados, explicación técnica, enlace, conclusiones y bibliografía. Entregar el PDF fuera del ZIP.

El menú de pausa permite continuar, configurar, volver a elegir personaje y salir. Se probó con teclado y ambos personajes en Godot sin ventana, incluida la pausa durante una inspección. Se revisó el menú en 800×450 y la confirmación en 1280×720. El cierre desde Salir del juego detiene el audio antes de terminar.

## Tareas que se pueden tomar

| Trabajo | Cómo reproducirlo y dónde mirar | Cuándo darlo por resuelto |
| --- | --- | --- |
| **Verificar la selección entre objetos próximos** | Con ambos personajes se comprobó que el aviso de sentarse o levantarse tiene prioridad sobre el de cercanía a la enredadera. Se comprobó la selección con Tab entre las tres suculentas, la maceta y la regadera. Repetir después de modificar las mesas o la guía. Revisar `_actualizar_indicacion` y `_resaltar` en `scripts/agarre_oso.gd`. | Cuando F ya permite sentarse, su aviso se distingue del texto de la enredadera. Al pulsar E se recoge el mismo objeto que anuncia la guía. Comprobar con ambos personajes. |

Para repartir el trabajo, cada persona puede anotar su tarea en la rama o PR que abra. En la revisión conviene indicar personaje, tamaño de ventana, pasos y resultado observado. Una captura ayuda para el panel y un vídeo corto para movimientos de cámara.

## Qué se ha probado y qué repetir al tocar cada sistema

| Sistema | Resultado de las pruebas de esta versión | Recorrido breve para repetir |
| --- | --- | --- |
| Inicio en el pórtico | Ambos personajes aparecen frente a la puerta, apoyados en la plataforma. Se comprobó iniciar desde la selección, abrir con G y entrar con ↑. | Ejecutar F5 y comenzar con cada personaje. |
| Selección inicial | Se comprobó la carga del modelo elegido al iniciar con Intro y con Comenzar para ambos personajes. | Desde F5, alternar con ← y →. Verificar la descripción bajo el título y la marca ✓ bajo el personaje elegido. Recorrer Comenzar y Personalizar cuadros con Tab, volver con Esc y comprobar que se conserva la selección. |
| Guía de controles | Al observar el portarretrato familiar en ventana de 720 × 450 y maximizada de 2940 × 1598, la guía quedó arriba a la izquierda y dejó visibles ambas manos y la foto. Al devolverlo, los atajos de exploración volvieron abajo. | Acercarse al portarretrato, pulsar E y devolverlo con Esc. Repetir en ambos tamaños. |
| Límites del patio | Se cerraron los huecos junto a la casa y el perímetro de la cerca con cinco cajas en la capa 5. Pasaron 28 intentos de salida combinando ambos personajes, marcha y carrera. Ambos cruzaron el paso central sala-patio. | Caminar y correr contra los dos huecos junto a la casa, ambos costados y la cerca del fondo. |
| Cámara al sentarse | Se revisaron seis asientos con ambos modelos. La cámara pasa a una diagonal frontal y recupera el seguimiento trasero al levantarse. Se redujeron ligeramente las velocidades de seguimiento y giro. | Pulsar F en banco, butaca, sofá y sillas. Levantarse con F o flechas y volver a caminar. |
| Cámara, puerta y pórtico | Con ambos personajes se probaron ocho recorridos combinando marcha o carrera y giro a izquierda o derecha. El mayor cambio de distancia por fotograma fue de unos 5 cm a 60 FPS y ambos permanecieron visibles. | Abrir con G desde la sala, salir, girar junto al marco y volver. Repetir con Shift. Si se cambia la puerta, comprobar también que el cierre espera cuando alguien ocupa su recorrido. |
| Movimiento y asientos | Ambos caminan a 1,8 m/s y corren a 3,6 m/s. Se comprobó la pose en la silla blanca y la recuperación de la colisión al levantarse. Ambos llegaron al banco del jardín desde las piedras y regresaron por la rampa. | Probar ↑, Shift + ↑ y F. Después de levantarse, caminar junto al mueble. Queda por revisar el apoyo en el sofá y la butaca desde distintos ángulos. |
| Selección y sonido | Con ambos personajes se detectaron cuatro áreas al alcance en la consola. Se verificaron el objetivo de E, la retirada del contorno, el cambio con Tab y las señales de sonido al abrir, navegar y elegir un formato inválido. | Observar el portarretrato con E, devolverlo con Esc y seleccionar el florero con Tab para recogerlo desde el mismo sitio. Abrir K y recorrer el menú. |
| Acceso a objetos | Se probaron con ambos personajes los 31 transportables y la inspección y devolución de los ocho cuadros, incluido el portarretrato. Se separó la lámpara de la mesita de lectura. La puerta cerrada bloqueó la recogida de la pelota desde el otro lado. | Acercarse a los libros, alternar objetivos con Tab y recoger con E. Probar el portarretrato con E para observar y con clic para transportar. |
| Transporte | Desde posiciones de prueba se comprobó con cada personaje el agarre, la marcha, el giro, la carrera, la colocación y una segunda recogida y colocación de cada pieza. Se verificó la recuperación de las capas y máscaras de los cuerpos. | Intentar colocar dos tazas en el mismo sitio. La segunda debe seguir en la mano hasta elegir un lugar libre. Probar también las macetas junto al acceso de la pérgola. |
| Inspección | Se probaron ocho cuadros con ambos personajes, incluidos giro diagonal, zoom y devolución. | Con las manos libres, pulsar E, girar con las flechas, acercar o alejar con Z/X y devolver con Esc. Revisar el encuadre con la guía de controles visible. |
| Ajuste de fotografías | Se verificaron 24 combinaciones de los ocho marcos con imágenes horizontales, verticales y cuadradas. Se conserva toda la foto, centrada y sin deformación, con paspartú crema cuando las proporciones difieren. También se revisaron la inspección y la restauración del cuadro de pared y del portarretrato con ambos personajes. Se retiró el letrero «Nuestra familia» de la sala. | Elegir fotos de distintas proporciones en Configuración → Cuadros. Comprobar las cuatro esquinas de la foto, observar con E y volver a Usar la original. Las fotos ya guardadas se ajustan al cargar la partida. |
| Inspección junto a la pared | En Godot 4.7.2 se probaron los siete cuadros colgados con ambos personajes, tres ángulos de aproximación y cuatro inclinaciones del marco (168 combinaciones). Se comprobó que las esquinas quedaban del lado de la sala y que el cuadro y el personaje recuperaban su posición al salir. | Acercarse de frente y en diagonal al cuadro familiar 01, pulsar E, girarlo con las flechas y devolverlo con Esc. Revisar que la pared deje visibles los cuatro bordes. |
| Descripciones de cuadros | Se comprobó editar y guardar los ocho textos desde el menú, leerlos durante 16 inspecciones con ambos personajes y actualizarlos mientras se observa el cuadro. Se revisaron textos largos, desplazamiento con RePág/AvPág y devolución con E en ventanas de 720 × 450, 1152 × 720 y 2940 × 1598. Una segunda ejecución verificó la persistencia y el restablecimiento. Los textos narrativos iniciales siguen pendientes del equipo. | En Configuración → Cuadros, escribir en Descripción y pulsar Guardar. Acercarse al marco y pulsar E. Devolverlo y repetir con otro cuadro. Guardar el campo vacío oculta el panel cuando el cuadro tampoco tiene una descripción inicial en el Inspector. |
| Paisaje TerraBrush | El panorama anterior se sustituyó por terreno editable, lago y arboleda distante. Se revisan vistas desde patio y pórtico. | Seleccionar Terreno en escenas/valle_terrabrush.tscn para esculpir o pintar. |
| Cielo Sky3D | Se revisaron la sala y el patio con el cielo atmosférico a las 16:00 y nubes. | Comparar el encuadre del patio y la luz que entra en la sala. |
| Entorno | Se revisaron la luz de tarde que entra desde el patio, el césped visto por la ventana y el paisaje exterior desde el pórtico, el patio y el banco. | Tras cambiar luces o materiales, comparar las mismas vistas y comprobar que los cuadros sigan siendo legibles dentro de la sala. |
| Configuración y música | Desde Godot 4.7.2 se comprobó que la música suena en bucle, que el deslizador cambia el bus `Musica`, que abrir la ruedita pausa el juego y cerrarla lo reanuda, y que el cambio de imagen se aplica en plena partida y «Usar la original» recupera la original. El ajuste completo de fotos se detalla arriba. Falta probar el selector de archivos nativo en Windows. | Pulsar la ruedita, mover ambos volúmenes, elegir una imagen para un cuadro, entrar a la partida y observarlo con E. Volver a la predeterminada y reiniciar el juego para comprobar que se recuerda. |
| Radio y volumen | K → Radio permite preparar una biblioteca y añadir voz y texto a cada canción. E enciende y apaga, 1 y 2 cambian de pista, R repite el recuerdo. | Verificar selección múltiple nativa, grabación real, mezcla de oído y el clic en Siguiente con ventana maximizada. |

Las pruebas de movimiento usaron 3 de las 21 acciones disponibles por personaje. Si se decide usar otra acción, revisar su clip en el modelo correspondiente y probar la transición durante la partida.

## Contexto narrativo

La premisa relaciona los recuerdos familiares con el Alzheimer en etapa intermedia. Las familias preparan los recuerdos personales. Queda revisar el lenguaje de las actividades con usuarios y acompañantes.

Para abrir el juego, consultar el [README](README.md). Para localizar escenas, scripts y fuentes editables, consultar el [mapa técnico](MAPA_TECNICO.md). Los cuidados de Godot, Blender y Git LFS están en la [guía de trabajo](AGENTS.md).
