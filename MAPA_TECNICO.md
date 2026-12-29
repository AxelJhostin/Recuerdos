# Mapa técnico de Recuerdos

Revisado el 20 de diciembre de 2026 a partir de los archivos del repositorio. Es un punto de entrada: comprueba el código y las escenas relacionados con cada tarea antes de modificarlos.

## Inicio y estructura

`project.godot` configura Godot 4.7, Forward Plus, Jolt y los autoloads `Partida`, `Configuracion` y `MenuConfiguracion`. La escena inicial es `escenas/seleccion_personaje.tscn`; `scripts/seleccion_personaje.gd` guarda la elección en `Partida` y carga `node_3d.tscn`.

La pantalla inicial combina los personajes 3D animados con una captura de la sala (`interfaz/sala_inicio.jpg`). El shader `interfaz/sala_inicio.gdshader` oscurece el lado izquierdo para facilitar la lectura. Al cambiar el tamaño de la ventana, `_encuadrar()` alinea cada modelo con su botón. Al elegir un personaje, `seleccionar()` actualiza la marca de selección, la descripción y el saludo.

El orden de arranque es `Partida → Configuracion → MenuConfiguracion → Objetivos`. Partida mantiene el personaje de la sesión y resuelve sus animaciones. Configuracion lee `user://configuracion.cfg`, conserva las claves ya presentes y aplica los volúmenes a Master, Musica y Efectos antes de que el menú construya sus controles. El guardado verifica un temporal antes de reemplazar el original. Si las preferencias faltan o están dañadas, se intenta recuperar `user://configuracion.cfg.copia`. El archivo dañado se conserva en `user://configuracion.cfg.respaldo`. MenuConfiguracion presenta esos valores y envía los cambios a Configuracion. La guía escucha la señal `guia_cambiada` y la radio 3D usa el bus independiente `Radio`. El AudioStreamPlayer de MenuConfiguracion reproduce los tonos de foco, confirmación, guardado y error de `audio/interfaz/` en `Efectos`, incluso al pausar la partida.

`node_3d.tscn` reúne a la jugadora, la cámara, el oso, la interfaz, `escenas/casa_y_patio.tscn` y las escenas de `objetos/`. Su raíz usa `scripts/agarre_oso.gd`. El nodo `Jugadora` usa `scripts/caminar.gd` y su `SoporteCamara`, `scripts/camara_seguimiento.gd`.

## Actividades y ayuda

- [Gestor de objetivos](scripts/progreso/gestor_objetivos.gd) recibe eventos de la escena y conserva el recorrido mediante [Gestor de progreso](scripts/progreso/gestor_progreso.gd). El archivo de progreso es independiente de las preferencias familiares.
- [Actividades](recursos/actividades/) define los ocho objetivos, sus pistas y sus eventos. Mantener los identificadores publicados para que funcionen los guardados anteriores.
- [Panel de objetivo](scripts/progreso/panel_objetivo.gd) gestiona H, sugerencias y cierre. [Panel de actividades](scripts/progreso/panel_actividades.gd) controla la lista en pausa. [Mensajes](scripts/progreso/mensajes.gd) contiene los textos compartidos.
- [Contrato](pruebas/opus/CONTRATO_OBJETIVOS.md) y [recorrido real](pruebas/opus/recorrido_real.gd). El recorrido real usa teclas para activar los eventos del nivel y verifica la recuperación de la partida al final.

## Guardado del nivel

[Guardado del nivel](scripts/guardado_nivel.gd) se crea desde `agarre_oso.gd` si el autoload `Objetivos` tiene un recorrido activo. [El gestor de objetivos](scripts/progreso/gestor_objetivos.gd) controla personaje, actividades, copia y recuperación. La escena usa `datos_nivel()` y `guardar_datos_nivel()` para la sección `[nivel]` de `user://progreso.cfg`. Ejecutar la escena directamente no modifica el recorrido.

La versión 1 guarda la posición de pie, giro, cámara, estado de la puerta y los identificadores del asiento y del objeto en mano. La señal `objeto_colocado` conserva las ubicaciones confirmadas. No se serializan nodos ni las poses de inspección. La cámara vuelve a calcular la distancia con las colisiones presentes. Un formato de nivel desconocido queda protegido contra sobrescritura.

[Prueba de guardado](pruebas/codex/guardado_nivel.gd) requiere una copia temporal con nombre de perfil que comience por `RecuerdosPruebasOpus`. Reinicia el recorrido y escribe un texto de prueba. Usar `--headless --max-fps 60 --script res://pruebas/codex/guardado_nivel.gd -- preparar Abuelita` y después `-- continuar Abuelita` en otra ejecución. Repetir con Abuelito.

## Voz familiar por cuadro y objeto

La [guía de equipo](GUIA_EQUIPO.md) incluye búsquedas para Graphify y pruebas por función.

1. `Configuracion.CUADROS` identifica los ocho cuadros y `Configuracion.OBJETOS` los 30 objetos por su ruta de escena. El menú pasa esa clave y el texto en edición a `Voz.abrir()` en [voz_cuadro.gd](scripts/voz_cuadro.gd).
2. `AudioStreamMicrophone` envía el sonido al bus temporal `MicrofonoCuadros`. Su salida está silenciada para evitar eco. `AudioEffectRecord` captura hasta 120 segundos. Al detenerse se retira el bus y se recupera el estado de la música.
3. `guardar_toma()` escribe un WAV temporal y lo renombra en `user://voces/`. El nombre se deriva del archivo de escena sin extensión. Mantén nombres de archivo únicos entre cuadros y objetos. El texto pendiente se guarda desde el menú en las preferencias locales.
4. [Inspección](scripts/inspeccion_cuadro.gd) y [agarre](scripts/agarre_oso.gd) llaman a `mostrar()` y `ocultar()` en [descripcion_cuadro.gd](scripts/descripcion_cuadro.gd). El reproductor y la vista previa usan el bus Voz con compresor y limitador. La tecla R repite el audio. `Configuracion._mezclar_fondo()` atenúa 18 dB la música y 24 dB los efectos y la radio durante la lectura sin cambiar los porcentajes guardados. La señal `voz_cambiada` detiene la voz previa si se reemplaza o se borra durante la pausa.

5. `Configuracion._cerrar_ventana()` pausa el árbol, detiene los reproductores y espera hasta tres mezclas de audio con un límite de 500 ms antes de salir. Las pruebas de recorrido y selección reproducen el cierre con la X si pasan.
6. `agarre_oso._nombre_visible()` consulta los dos catálogos. La guía y el menú comparten los mismos nombres. Las confirmaciones de borrado de voz y restablecimiento de fotos y textos bloquean el segundo clic durante 600 ms.

### Eventos para objetivos

El grupo `objetivos` recibe `registrar_evento` al cambiar el objeto señalado, recoger o colocar, observar o devolver un cuadro, encender o apagar la radio, sentarse o levantarse. El dato `nodo` apunta a la raíz de la escena implicada. Las áreas `EntradaSala` y `EntradaPatio` de `node_3d.tscn` detectan a la jugadora en la capa 8 y envían solo el nombre del evento. La escena también funciona sin receptor.

[Prueba aislada](pruebas/codex/recuerdos_objetos.gd) en una copia con perfil nuevo cuyo nombre empiece por `RecuerdosPruebasOpus`, sin entrada de micrófono. Ejecutar dos veces con `--headless --max-fps 60 --script res://pruebas/codex/recuerdos_objetos.gd -- preparar` y luego cambiar `preparar` por `verificar`. La primera ejecución escribe datos de prueba y restablece cuadros. La segunda usa un receptor de prueba con ambos personajes.

## Radio y narraciones

La biblioteca familiar tiene prioridad sobre las pistas del Inspector y `audio/radio/`. Si faltan canciones válidas se usa la música de la casa. La radio pausa el fondo y baja 24 dB durante la narración. El volumen inicial de Radio hereda el ajuste anterior de efectos. A menos de 6 m, la primera presentación de cada canción en la visita puede contar para `escuchar_recuerdo`. Los cambios de pista no emiten eventos de encendido ni apagado. Ver [contrato y pruebas](pruebas/opus/CONTRATO_MUSICA.md).

## Dónde trabajar

| Tarea | Archivos de partida |
| --- | --- |
| Selección y datos de personajes | `escenas/seleccion_personaje.tscn`, `scripts/seleccion_personaje.gd`, `scripts/partida.gd` |
| Pausa durante la partida | [menu_pausa.gd](scripts/menu_pausa.gd) se crea en el nivel desde `agarre_oso.gd`. Su CanvasLayer sigue activo en pausa. La configuración conserva el estado de pausa anterior. Esc devuelve primero el cuadro y P abre la pausa. |
| Movimiento, animaciones y asientos | `scripts/caminar.gd` coordina los pasos y la flexión. [Postura del asiento](scripts/postura_asiento.gd) combina el reposo y el inicio de `sit` de cada modelo. Los seis marcadores `PuntoAsiento` definen la altura de apoyo y el frente local +Z. El banco y el sofá permiten desplazamiento lateral. |
| Cámara de seguimiento | `scripts/camara_seguimiento.gd` elige una diagonal frontal al sentarse y vuelve detrás al levantarse. También regula la distancia del brazo cerca del grupo `umbrales_camara`. La fachada incluye el área `Umbral` en ese grupo. Durante el giro, cuatro rayos anticipan obstáculos en el arco de la cámara y el SpringArm3D resuelve el contacto final. |
| Recoger y colocar objetos; interacción con asientos | `scripts/agarre_oso.gd` clasifica la pieza por grupo `con_asa` y altura. `scripts/caminar.gd` sitúa el contacto y `scripts/pose_transporte.gd` calcula la flexión de los dedos en el plano de la palma. Los marcadores `ContactoMano` definen la posición y la rotación de cada pieza respecto a la mano. Pruebas en `pruebas/codex/recorrido.gd` y `pruebas/codex/seleccion.gd`. |
| Inspeccionar fotografías y dibujos | `scripts/inspeccion_cuadro.gd`, `scripts/cuadro.gd`, `objetos/cuadros/` |
| Cielo de tarde | `scripts/cielo_tarde.gd` extiende Sky3D. `CasaYPatio/Ambiente` usa el complemento de `addons/sky_3d/`, con hora fija y disco alineado con `LuzSolar`. |
| Configuración, música e imágenes de los cuadros | `scripts/configuracion.gd` guarda preferencias, copia imágenes a `user://cuadros/`, crea el bus `Musica` y reproduce `audio/musica_fondo.mp3` o la canción elegida. `scripts/menu_configuracion.gd` dibuja la ruedita y la ventana (pausa el árbol). `scripts/cuadro.gd` usa la imagen configurada según la ruta de su escena y recurre a la original si no hay ninguna. |
| Guía y lectura | `scripts/guia_controles.gd` y `scripts/descripcion_cuadro.gd` responden a `guia_cambiada`. La vista previa y la lectura usan `Configuracion.fuente_lectura()`. El aviso contextual se elige en `agarre_oso.gd`. |
| Acciones y ambiente | [sonidos.gd](scripts/sonidos.gd) reúne los clips de `audio/acciones/` y el ambiente espacial del patio. Los pasos dependen de la distancia recorrida en `caminar.gd`. La puerta usa el movimiento real de la hoja en `puerta_portico.gd`. |
| Radio de la sala | [Radio](scripts/radio.gd) controla el altavoz de `objetos/recuerdos/radio_antigua.tscn`. E enciende y apaga. [Mandos](scripts/musica/panel_radio.gd) usa `objetivo_visible` e `inspeccion.lectura` para 1, 2 y R. El alcance es de 30 m. |
| Biblioteca familiar | [Biblioteca](scripts/musica/biblioteca.gd) y [editor](scripts/musica/panel_biblioteca.gd). El orden y los nombres están en `user://biblioteca_musical.cfg`, las copias en `user://canciones/`. Si se dañan el índice y su copia, se recuperan los archivos y recuerdos, pero se pierden el orden y los nombres editados. |
| Límites del patio | `CasaYPatio/LimitesPatio` en `escenas/casa_y_patio.tscn` tiene cinco cajas invisibles en la capa 5. Cierran ambos costados, el fondo y los huecos junto a la casa. |
| Casa y patio | `escenas/casa_y_patio.tscn`, `node_3d.tscn`, `modelos/` |
| Puerta y pórtico | `escenas/fachada_portico.tscn` y `scripts/puerta_portico.gd` controlan el giro de la hoja y su colisión. El lado de apertura se decide al abrir desde la posición cerrada. [Gesto del pomo](scripts/interaccion_puerta/gesto_puerta.gd) sincroniza el contacto con la hoja. Solo se permite la aproximación automática sin carga y con espacio libre. [Prueba con cargas](pruebas/codex/puerta_agarre.gd). |
| Álbum | [Album.abrir](scripts/album/album.gd) se llama desde el inicio y la pausa. [Retrato](scripts/album/retrato_objeto.gd) muestra las mallas en un mundo separado. El álbum usa su propio motivo de pausa musical y no registra objetivos. |
| Iluminación, acceso al banco y paisaje | `escenas/casa_y_patio.tscn` contiene el sol, el entorno, la rampa `AccesoPergola` y la instancia `ValleExterior`. El panorama usa `escenas/valle_terrabrush.tscn`, con un nodo TerraBrush, lago y arboleda distante. Sus mapas editables están en `modelos/paisaje/terrabrush/`. `scripts/sombra_arbol.gd` reutiliza la malla del árbol con menos detalle para las sombras. La prueba `pruebas/codex/paisaje.gd` mide cinco vistas. |
| Postura al transportar objetos | `scripts/pose_transporte.gd` resuelve brazos y rodillas según las longitudes de cada esqueleto. Los [perfiles](scripts/agarre_familiar/perfiles.gd) definen la orientación de la palma, el cierre de los dedos y el apoyo opcional de la segunda mano. El brazo libre conserva la animación de marcha. La carga sigue la palma y mantiene la vertical. |
| Modelos originales de Blender | `Fuentes_Blender/Personajes/`, `Fuentes_Blender/Recursos/` |

`partida.gd` centraliza las rutas de los personajes y la búsqueda de sus animaciones. `agarre_oso.gd` crea el controlador de inspección, identifica objetos por el grupo `objetos_transportables` y gestiona su colocación. La inspección usa referencias al esqueleto y huesos de la jugadora; revisa esas dependencias al cambiar personajes o modelos.

`agarre_oso.gd` ordena las áreas al alcance por distancia horizontal y alineación con el personaje. Tab fija la elección mientras siga disponible. La guía y la acción de E comparten `objetivo_visible`. Al cambiar de objetivo, `_resaltar()` restaura el material superpuesto anterior y aplica `interfaz/contorno.gdshader` a las mallas elegidas. El contorno se retira al observar o transportar el objeto. F y G conservan sus propios controles.

Al recoger un objeto, `medir_carga()` guarda el volumen visible relativo a la mano. En `caminar.gd`, `_fraccion_libre()` comprueba el desplazamiento del volumen en movimiento y en reposo. `_giro_bloqueado()` comprueba la orientación prevista. Al colocar, `_buscar_apoyo()` verifica el centro y cuatro puntos de la base, y comprueba el espacio que ocupará el objeto con su orientación original. Las áreas de interacción se excluyen de la colisión física.

Al iniciar la inspección, `_separar_de_paredes()` calcula un radio desde el centro de giro hasta el extremo del marco y añade 4 cm de margen para los dedos. Para los cuadros colgados usa el plano del marco original como límite. También lanza ocho rayos horizontales en la capa 1 para detectar paredes cercanas. El ajuste desplaza la cámara y el modelo visual juntos. Al terminar, se restauran la posición local del modelo y la transformación original del cuadro.

`cuadro.gd` normaliza la región UV de la superficie fotográfica y mide sus ejes con la escala del modelo para ajustar las imágenes personalizadas al espacio real del marco. Genera una textura de hasta 2048 píxeles por lado con la foto completa y un paspartú crema, conservando los materiales del marco y el cristal. El mismo ajuste se usa desde el Inspector y desde Configuración, incluidas las fotos guardadas anteriormente.

Las descripciones de los cuadros se editan y guardan desde `menu_configuracion.gd`. `configuracion.gd` las persiste en la clave `cuadros/descripciones` y emite `descripcion_cambiada` sin regenerar las texturas. `cuadro.gd` resuelve el texto personalizado o la propiedad exportada `descripcion`. `inspeccion_cuadro.gd` muestra y oculta `descripcion_cuadro.gd`, un panel adaptable con texto plano y desplazamiento para lecturas largas. Los textos iniciales permanecen vacíos hasta que el equipo los defina.

## Recursos y documentación

- `modelos/`: modelos y texturas utilizados por Godot. `objetos/`: escenas de cuadros, juguetes, muebles, patio, plantas y recuerdos.
- `Fuentes_Blender/`: fuentes editables y recursos asociados. Su `.gdignore` evita importarlos en Godot. Los escenarios de referencia incluyen `Recursos/DisenioCasa/Casa_y_patio_base.blend` y `sala_recuerdos_patio_ampliada_v2.blend`.
- `herramientas/empaquetar_juego.py` genera el ZIP jugable desde HEAD y comprueba los recursos contra sus identificadores SHA-256 de Git LFS. `demo/.gdignore` evita importar los ejemplos de Sky3D con materiales ausentes. El complemento se carga desde `addons/`.
- `creditos/`: fuentes y licencias de recursos externos. `.gitattributes`: reglas de Git LFS para binarios grandes.
- `README.md`: apertura, controles y colaboración. `Recuerdos_documentacion_completa.md`: inventario histórico; algunas rutas corresponden a una copia anterior.

Para abrir el proyecto, importa `project.godot` desde Godot y espera la importación. El README indica Godot 4.7.2 y Blender 5.2.3 LTS. Consulta `ESTADO_PROYECTO.md` para conocer qué está probado y pendiente.

## Animación de recogida y colocación

[El controlador del nivel](scripts/agarre_oso.gd) avanza por fases en cada paso de física. Al recoger, conserva el objeto en su sitio durante `ALCANZAR`. Comprueba de nuevo la posición y la proximidad antes de llamar a `_sujetar`. Durante `ELEVAR`, el objeto gira alrededor del contacto hasta llegar a la postura de transporte.

Para colocar, `BAJAR` parte de una superficie válida. El controlador vuelve a comprobarla antes de ejecutar `_soltar`. Si el espacio se ocupó, vuelve a elevar la carga. En caso de éxito, restaura el padre y las colisiones antes de `RETIRAR`. Los eventos de objetivos y sonidos se emiten al cambiar el agarre. Al continuar una partida, se reconstruye directamente la postura de transporte.

[Jugadora](scripts/caminar.gd) bloquea el desplazamiento durante el gesto. [Pose de transporte](scripts/pose_transporte.gd) modifica la postura después del AnimationPlayer. El objetivo se expresa en metros respecto al personaje y las articulaciones se resuelven en el espacio del esqueleto. [Pruebas de física](pruebas/codex/fisica_objetos.gd) incluye una carta a ras del suelo, pausa, pulsaciones repetidas y una mesa que se ocupa durante la bajada.

## Sentarse y levantarse

La tecla F inicia la aproximación y el giro. La posición de pie se conserva hasta terminar la salida. Durante la flexión, el controlador compensa el retroceso de la cadera con el movimiento de los tobillos y orienta las palmas hacia los muslos. La cámara usa la orientación final del asiento y sigue la altura de la postura. F o las flechas inician la subida una vez sentado.

La pausa detiene el movimiento. El guardado conserva la última postura completa para evitar que el personaje reaparezca en mitad de un giro. Los eventos de objetivos se emiten al finalizar cada acción y se omiten al restaurar. [Asientos](pruebas/codex/asientos.gd) comprueba los seis muebles y [guardado del nivel](pruebas/codex/guardado_nivel.gd) comprueba las dos interrupciones.
