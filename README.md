# Recuerdos

Prototipo de videojuego 3D que representa la sala y el patio de una pareja de adultos mayores. El escenario contiene fotografías, dibujos y objetos que evocan la vida familiar. La demostración actual permite elegir a la Abuelita o al Abuelito, explorar el entorno y transportar una selección de objetos.

La familia puede preparar fotografías, textos, voces y música antes de jugar. Cada persona explora su propia historia. El prototipo está pensado para personas con Alzheimer en etapa intermedia. Queda evaluar su uso con participantes y acompañantes.

**[Guía del equipo y mensaje para un chat nuevo](GUIA_EQUIPO.md)** · [Mapa técnico](MAPA_TECNICO.md) · [Índice de Graphify](graphify-out/GRAPH_REPORT.md)

**Desarrollo cerrado para esta entrega.** Solo quedan dos [validaciones](ESTADO_PROYECTO.md) con dispositivos de audio reales y con jugadores y acompañantes.

## Explorar los recuerdos

Desde el inicio o la pausa, abre **Álbum de recuerdos** para ver los ocho cuadros y los objetos y canciones que tienen texto o voz. Pulsa **Escuchar la voz** o **R** para oír una grabación. Pasar de página deja intacto el progreso del recorrido.

En la casa, usa **E** para recoger y **E** o **Q** para colocar. Cada personaje adapta las manos al objeto. Junto a la puerta, pulsa **G** para abrir o cerrar. Si llevas la bandeja, puedes seguir usando la puerta sin soltarla.

## Abrir el proyecto

Usa **Godot 4.7.2** con soporte para Forward+. Blender solo hace falta para editar las fuentes 3D. El proyecto ya incluye Sky3D y TerraBrush.

**Para jugar con el ZIP del equipo**, extrae toda la carpeta de `Recuerdos-<versión>.zip`. El botón **Download ZIP** de GitHub entrega referencias de Git LFS en lugar de los modelos y las bibliotecas. Si descargaste esa copia, usa el ZIP preparado por el equipo o clona el repositorio.

**Para trabajar con Git**, instala Git y Git LFS. En una terminal, ejecuta estos comandos desde la carpeta donde quieras guardar el proyecto.

```bash
git lfs install
git clone https://github.com/AxelJhostin/Recuerdos.git
cd Recuerdos
git lfs pull
git lfs fsck
```

Si el proyecto ya está clonado y faltan modelos, cierra Godot y ejecuta `git lfs install --local` y `git lfs pull` dentro del repositorio. Comprueba con `git lfs ls-files` que los recursos aparezcan con un asterisco. Un guion indica que queda una referencia pendiente.

**Primer inicio.** En el gestor de Godot, selecciona **Importar**, elige `Recuerdos/project.godot` y espera a que termine la importación. Puede aparecer con el nombre **TrabajoClase**. Pulsa **F5**. Debe aparecer la selección de personajes.

**Para generar el ZIP del equipo**, ejecuta `python3 herramientas/empaquetar_juego.py` desde la raíz del repositorio con Python 3, Git y Git LFS. En Windows puedes usar `py` en lugar de `python3`. Se empaqueta el último commit local y se verifica cada recurso LFS incluido. El ZIP contiene el proyecto jugable, sin fuentes de Blender, ejemplos del complemento, cachés ni preferencias personales. Guarda el ZIP fuera del repositorio antes de compartirlo.

En la pantalla inicial, elige a la Abuelita o al Abuelito con **← / →** o haz clic en el nombre bajo el personaje. Una marca ✓ indica la selección y debajo de **Recuerdos** aparece su descripción. Pulsa **Intro** sobre el personaje o haz clic en **Comenzar** para jugar.

**Comenzar el recorrido** ofrece ocho actividades opcionales. Puedes entrar en casa, mirar una foto, escuchar o leer un recuerdo, encontrar el osito, escuchar música, visitar el jardín, acercarte a las plantas y descansar en el banco. El orden es flexible. Si todavía no hay voces ni textos, puedes terminar sin esa actividad.

Pulsa **H** o el botón de ayuda para pedir pistas. Desde **Pausa → Actividades** puedes revisar las sugerencias, omitirlas, retomarlas o cambiar de modalidad. **Explorar libremente** permite recorrer la casa sin sugerencias. Al terminar puedes seguir jugando.

Al empezar una partida nueva, el personaje aparece en el pórtico mirando hacia la puerta de la casa. Pulsa **G** para abrir y **↑** para entrar. La puerta se abre hacia el lado contrario al personaje. Si al cerrarla te quedas en su recorrido, da un paso atrás para dejarla pasar. Durante la partida, **↑ / ↓** permiten avanzar y retroceder, **← / →** giran al personaje y **Shift** permite correr. La cámara sigue al personaje desde atrás. Junto a la puerta del pórtico, pulsa **G** para abrirla o cerrarla desde cualquiera de los dos lados. Pulsa **E** o haz clic sobre un objeto cercano para recogerlo. Usa **E** o **Q** para colocarlo sobre una superficie libre. **F** permite sentarse en un asiento cercano y **F** o las flechas sirven para levantarse. Se puede llevar un objeto a la vez. Si choca con un mueble, retrocede y gira hacia un espacio libre. Para soltarlo, busca una superficie plana con espacio suficiente para la base. Un contorno dorado marca el objeto sobre el que actuará **E**. El juego da preferencia a lo que tienes delante. Cuando coinciden varios objetos al alcance, pulsa **Tab** para elegir el que anuncia la guía y **E** para actuar sobre él.

Para inspeccionar un cuadro o dibujo, acércate con las manos libres y pulsa **E**. La vista pasa a primera persona y muestra el marco entre las manos del personaje. Usa las flechas para girarlo, **Z / X** para acercar o alejar la vista y pulsa **E**, **Q** o **Esc** para devolverlo a su lugar. Si estás muy cerca de la pared, la vista y las manos se apartan lo justo para que puedas ver el marco completo al girarlo. Al devolverlo, continúas desde donde lo tomaste.

### Pausa y regreso al inicio

Durante la partida, pulsa **P**, **Esc** o el botón **Pausa**. Al observar un cuadro, **Esc** lo devuelve y **P** permite pausar sin soltarlo. Usa las flechas o Tab para elegir y pulsa Intro para confirmar.

- **Continuar** reanuda el recorrido en el mismo lugar.
- **Configuración** permite ajustar sonido, cuadros, objetos y lectura. Al cerrar los ajustes vuelves a la pausa.
- **Volver al inicio** abre la selección de personaje. **Continuar** recupera la última partida y **Nueva partida** reinicia el escenario.
- **Salir del juego** cierra la aplicación.

Las dos últimas opciones piden confirmación. **Esc** cancela la decisión. Las preferencias y los recuerdos guardados en el dispositivo se conservan.

**Guardado local del recorrido.** Al jugar desde la pantalla inicial, el nivel guarda los cambios cada cinco segundos, al colocar objetos, al pausar y al salir. Continúa con el último personaje seleccionado, la posición y orientación, la puerta y los objetos donde los dejaste. Si estabas en un asiento o llevabas algo, retomas esa postura. Una foto que estabas observando vuelve a su lugar. Las voces no se reproducen de nuevo al cargar. Empezar de nuevo conserva las fotos, textos, voces, música y preferencias. Hay un único recorrido local. Si eliges al otro personaje antes de continuar, compartirán el progreso.

### Configuración

Pulsa **Tab** o **Mayús + Tab** para recorrer los controles. El borde claro indica dónde está el foco. Usa **← / →** sobre las pestañas para elegir Sonido, Cuadros o Lectura y sobre un deslizador para ajustar el volumen. **Intro** activa el botón enfocado.

La tecla **K** o la ruedita de la esquina superior derecha abre la configuración en cualquier pantalla y pausa el juego mientras está abierta (se cierra con **Cerrar (Esc)** o **Esc**). En **Sonido** se ajustan el volumen general y el de la música, se puede silenciar todo y elegir una canción propia (MP3, OGG o WAV). En **Cuadros** se elige la imagen de cada cuadro (PNG, JPG o WEBP); la foto completa se ajusta automáticamente al espacio real del marco conservando sus proporciones, con márgenes crema cuando hace falta. Desde la selección de personaje, **Personalizar cuadros** abre directamente esa pestaña antes de entrar. Lo que no se configura usa la imagen o la música predeterminadas, y **Usar la original** recupera la opción inicial. Las elecciones se guardan en `user://configuracion.cfg` y las copias de las imágenes en `user://cuadros/`.

En **Sonido** ajusta **Radio**, **Efectos y ambiente**, música y voz por separado. El menú usa tonos breves para el foco, la confirmación, el guardado y los errores de selección de archivo. En **Lectura**, activa **Texto grande en la guía y los recuerdos** para ampliar los controles, los avisos y las descripciones. La pestaña muestra una vista previa. En Sonido, una flecha indica qué volumen ajustas con el teclado. Ambos ajustes se aplican al cambiarlos y se recuperan al volver a abrir el juego.

Cada ficha de **Cuadros** incluye un campo **Texto del recuerdo** y un botón **Guardar texto**. Escribe quién aparece o qué significa ese recuerdo. Al observar el cuadro con **E**, el texto aparece en un panel a la derecha y se oculta al devolverlo. **W / S** o **RePág / AvPág** desplazan las descripciones largas y también se puede usar la rueda sobre el texto. Al cerrar se guardan los textos pendientes. Para borrar una descripción, vacía el campo y pulsa **Guardar texto**. **Usar la original** restaura solo la imagen y **Restablecer fotos y textos** restaura las imágenes y borra las descripciones personalizadas. Estos textos se conservan entre partidas en el mismo archivo de preferencias local. Para incluir un texto inicial compartido por el equipo, utiliza la propiedad **Descripcion** del cuadro en el Inspector y guarda su escena.

### Música de la familia

En **K → Radio → Agregar canciones…** puedes elegir varios archivos MP3, OGG o WAV de al menos un segundo y hasta 100 MB cada uno. Escucha cada canción, cambia su nombre y orden y, si quieres, escribe un recuerdo o graba una voz. La música de fondo se configura por separado en **Sonido**.

Acércate a la radio de la sala. Si hay varios objetos, usa **Tab** hasta resaltarla.

| Tecla | Acción |
| --- | --- |
| E | Encender o apagar la radio |
| 1 / 2 | Canción anterior o siguiente |
| R | Repetir el recuerdo de la canción |

La música se sigue oyendo en el patio. Si la canción empieza cerca del personaje, su recuerdo se presenta una vez por visita. Las voces de cuadros y objetos tienen prioridad. Al continuar una partida, la radio comienza apagada.

El juego guarda copias locales y conserva los originales. Si quitas una canción o eliges **Usar las del juego**, puedes pulsar **Deshacer** antes de cerrar Configuración. Al cerrar se eliminan las copias retiradas y sus textos y voces. Empezar una partida nueva conserva la biblioteca.

### Objetos y voces

**Recuerdos de los objetos.** Abre **K → Objetos**, elige uno de los 30 objetos y escribe su historia, graba un mensaje o haz ambas cosas. Pulsa **Guardar texto** para conservar solo la descripción. Al recoger el objeto con **E** o un clic aparece el texto y se reproduce la voz una vez. **R** la repite. Al colocar el objeto, la lectura se cierra. Sin texto ni voz, el juego sigue sin mostrar un panel vacío. El portarretrato se configura en **Cuadros**. Restablecer los cuadros conserva los recuerdos de los objetos.

**Voz familiar.** En **Configuración → Cuadros** o **Configuración → Objetos**, pulsa **Grabar voz** en la ficha y luego **Grabar**. Permite el acceso al micrófono si el sistema lo pide. Puedes leer la descripción durante un máximo de dos minutos. Pulsa **Detener** y **Escuchar** para revisar la toma. **Guardar voz** guarda también el texto pendiente. **Volver (Esc)** pide confirmación antes de descartar la toma. Si intentas cerrar con la X durante una grabación o con una toma pendiente, el juego te permite revisarla antes de salir.

Al observar el cuadro con **E** suena la narración una vez. Se detiene al devolverlo. Pulsa **R** para repetirla. **Sonido → Voz de los recuerdos** ajusta la lectura y la vista previa por separado de la música y los efectos. Durante la narración, la música baja 18 dB y la radio y los efectos bajan 24 dB. Al terminar recuperan su nivel. Si el sonido está apagado, el cuadro indica cómo abrir los ajustes con K. Cada voz se guarda en un WAV local en `user://voces/`, fuera del repositorio. Al cambiar o restablecer fotos y textos, las voces se conservan. Para eliminar una, entra en **Escuchar o cambiar voz → Borrar voz** y confirma.

Al guardar o borrar una voz y al cambiar una foto o canción, el menú confirma la acción por escrito. Para quitar una foto o canción, borrar una voz, descartar una toma o restablecer los cuadros, espera al menos 0,6 segundos antes de confirmar. Pulsar demasiado pronto reinicia la espera. Así se evita que un doble clic borre contenido por accidente.

## Organización

- `project.godot` y `node_3d.tscn` contienen la configuración y el nivel jugable. F5 comienza en la selección de personaje.
- `modelos/` guarda los modelos y texturas utilizados por Godot.
- `objetos/` reúne escenas de muebles, cuadros, plantas, juguetes y recuerdos con sus zonas y colisiones.
- `escenas/` contiene la escena de la arquitectura y el entorno.
- `scripts/` contiene el movimiento, la cámara, el transporte de objetos y la personalización de cuadros.
- `audio/` contiene la música, la radio, los tonos de interfaz y los sonidos originales de pasos, puerta, objetos, cuadros, asientos y patio. **Radio y efectos** controla estos efectos y el ambiente. Las narraciones personales se guardan en el dispositivo.
- `creditos/` documenta fuentes y licencias de los recursos externos.
- `Fuentes_Blender/Personajes/` incluye los personajes editables, exportaciones y fuentes de conversión.
- `Fuentes_Blender/Recursos/` incluye los escenarios editables, fotos, modelos descargados y sus licencias. El archivo `.gdignore` evita que Godot importe esta carpeta como parte del juego.
- `Recuerdos_documentacion_completa.md` contiene el inventario y detalles técnicos. Algunas rutas de su inventario histórico corresponden a una copia anterior distribuida por ZIP.

Los escenarios principales de Blender son `Fuentes_Blender/Recursos/DisenioCasa/Casa_y_patio_base.blend` y `sala_recuerdos_patio_ampliada_v2.blend`. La carpeta de fuentes de este repositorio contiene copias de los originales existentes en el equipo de Axel. Para compartir modificaciones, trabajar sobre estas copias versionadas o actualizar explícitamente la copia correspondiente antes del commit.

La Abuelita y el Abuelito disponen de 21 acciones cada uno: ambos tienen los mismos tipos de movimiento, conservando sus propias versiones de las acciones que ya compartían. Están en su `AnimationPlayer` y en el editable de Blender; las nuevas aún no tienen controles asignados durante la partida.

Los objetos transportables incluyen el oso, la pelota, el triciclo, el carrito, macetas, suculentas y una selección de recuerdos pequeños. Se identifican por el grupo `objetos_transportables` en sus escenas; el oso se agrega desde el script. El objeto sigue la mano derecha durante el transporte. El marcador `ContactoMano` define el agarre de piezas como las tazas y la regadera. En las demás piezas sin marcador se calcula el apoyo a partir del modelo visible. Los dedos se adaptan a los nudillos de cada personaje. Las tazas y la regadera usan el grupo `con_asa` para cerrar más la mano. Los objetos finos tienen una flexión intermedia. Si el lugar elegido está ocupado, el personaje conserva el objeto y puedes moverte y volver a pulsar E o Q.

## Trabajar en equipo

Antes de comenzar, actualiza tu rama con `git pull`. Coordina con el equipo qué escena o archivo de Blender va a editar cada persona. Los archivos binarios como `.blend` y `.glb` no se pueden fusionar automáticamente como texto, y las escenas compartidas de Godot también pueden necesitar resolución manual si dos personas editan las mismas partes.

Trabaja en una rama, realiza commits con mensajes descriptivos, súbela a GitHub y abre una solicitud de cambios para que el equipo revise la integración. Antes de subir, abre el proyecto en Godot y comprueba la escena modificada. Conserva los archivos `.import`, `.uid` y `.gitattributes`, que ayudan a mantener las referencias y la configuración de importación.

Git LFS guarda los archivos grandes. Cada versión nueva de un binario ocupa almacenamiento adicional y las descargas consumen ancho de banda de la cuenta propietaria. Las personas que clonen el proyecto necesitan Git LFS para recibir el contenido real de esos archivos.

El cielo de la casa usa **Sky3D 2.1**, configurado como una tarde fija a las 16:00. El script `scripts/cielo_tarde.gd` alinea el disco solar con la luz del escenario.

El panorama exterior utiliza **TerraBrush**. Abre `escenas/valle_terrabrush.tscn` y selecciona Terreno para editar el relieve y el lago. La arboleda distante usa imágenes orientadas hacia la cámara, renderizadas a partir del árbol de Poly Haven ya incluido.

## Créditos

Los recursos de terceros y sus condiciones están documentados en `creditos/Fuentes_y_licencias.txt` y en las licencias incluidas con las fuentes. La bicicleta y el triciclo de Poly by Google se distribuyen bajo CC BY 3.0 y requieren conservar la atribución y el aviso de cambios.
