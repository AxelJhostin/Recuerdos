# Recuerdos · Documentación general del proyecto

> Inventario histórico. Para la versión actual, consulta la [guía del equipo](GUIA_EQUIPO.md), el [mapa técnico](MAPA_TECNICO.md) y el [estado de las pruebas](ESTADO_PROYECTO.md).

**Revisión del 30 de noviembre de 2026.** Documento de trabajo para el equipo. Reúne la descripción narrativa, la organización de archivos, los personajes, las animaciones, la escena de Godot, los scripts, las colisiones, las áreas, las fotografías, los recursos, las pruebas y las tareas por decidir.

Para el estado vigente, las pruebas posteriores y las tareas que puede tomar el equipo, consultar [Estado del proyecto](ESTADO_PROYECTO.md). El inventario siguiente documenta la versión revisada en noviembre.

## Lectura rápida

- El proyecto de Godot está en esta carpeta. Se abre importando `project.godot` y F5 abre la selección de personaje y después carga el nivel `node_3d.tscn`.
- Los editables de Blender y recursos de origen están en `/Users/hernandezaxel/Documents/Blender-Organizado/`. Los modelos de los personajes están en `Prueba-Tripo/` y los escenarios en `Recursos/DisenioCasa/`.
- La pantalla inicial permite elegir a la Abuelita o al Abuelito. Ambos pueden explorar, transportar objetos seleccionados y sentarse. El papel de Estudiante PUCE sigue pendiente de definición.
- Hay 72 escenas individuales en `objetos/`. Cada una incluye un área de detección y 29 incluyen además un cuerpo sólido. La casa y el oso se colocan por separado.
- El proyecto permite caminar, mover la cámara, detectar objetos cercanos, transportar objetos seleccionados y cambiar las imágenes de ocho marcos desde el Inspector. Con **E** se recoge el objeto cercano y con **E** se coloca de nuevo sobre una superficie libre. Puede transportarse uno a la vez.
- Hay 31 objetos transportables: el oso y 30 escenas marcadas con el grupo `objetos_transportables`. Incluyen juguetes, macetas, suculentas y objetos pequeños. El objeto transportado sigue la mano derecha; todavía no utiliza una animación de agarre.
- El usuario indicó posteriormente que preparó una animación por etapas para recoger el oso. No se ha localizado ni integrado en los archivos de Godot revisados el 30 de noviembre, por lo que su formato, ubicación y estado de integración quedan por confirmar.
- La historia completa, los objetivos, los diálogos, los recuerdos activados y la integración de la temática del Alzheimer siguen pendientes de definición y evaluación.

## Mapa de relaciones verificado en Godot

```mermaid
flowchart TD
    P[project.godot] --> N[node_3d.tscn · Recuerdos]
    N --> J[Jugadora · CharacterBody3D]
    N --> O[Osito · AreaOso]
    N --> C[CasaYPatio · arquitectura]
    N --> I[Interfaz · indicación]
    N --> X[Objetos · 72 escenas]
    J --> M[caminar.gd · flechas y animación]
    J --> S[SoporteCamara · SpringArm3D]
    S --> CS[camara_seguimiento.gd]
    J --> Z[Zona cara · Area3D]
    J --> H[Mano derecha · PuntoAgarre]
    N --> A[agarre_oso.gd]
    A --> Z
    A --> O
    A --> X
    A --> I
    X --> Q[Cuadros · cuadro.gd]
    Q --> F[Fotografía · Texture2D]
    X --> D[ZonaInteraccion · Area3D]
    X --> B[Cuerpo sólido cuando corresponde]
```

Este mapa se obtuvo revisando `node_3d.tscn`, las escenas de objetos y los cuatro scripts. Las flechas muestran relaciones de composición y uso, no una secuencia temporal completa. El detalle histórico sobre la recogida exclusiva del oso que aparece más abajo describe la versión anterior al transporte de objetos; para la versión actual, consulta la lectura rápida y el README.

## Graphify y Find Skills

- **Graphify** se instaló para este proyecto en `.codex/skills/graphify/`. El ejecutable `graphify` se instaló mediante `uv` en el entorno de herramientas del usuario.
- Su primera ejecución produjo `graphify-out/graph.json`, `graphify-out/graph.html` y `graphify-out/GRAPH_REPORT.md`.
- **Limitación de la extracción automática:** el informe indica que omitió 250 de 268 archivos, incluidos `.tscn`, `.glb` y scripts `.gd`. Sus nodos representan principalmente el contenido Markdown del manual y de la herramienta de búsqueda. El mapa anterior complementa ese resultado con relaciones comprobadas directamente en Godot.
- **Find Skills** quedó instalada localmente en `.agents/skills/find-skills/SKILL.md`, con fuente en el repositorio `vercel-labs/skills`.
- El contenido detallado que sigue se preparó inicialmente el 22 de noviembre. Se revisaron de nuevo el archivo de configuración, la escena principal, los cuatro scripts y el número de escenas y cuerpos sólidos el 30 de noviembre. Los inventarios y resultados de pruebas históricas conservan su fecha original.
- Las rutas relativas de la sección de inventario y sus enlaces fueron escritos para la copia compartida con estructura `Recuerdos/Godot`, `Recuerdos/Blender` y `Recuerdos/Evidencias`. En el proyecto local se utilizan las rutas indicadas en esta lectura rápida. La copia ZIP anterior no se ha actualizado en esta revisión.

---

# Recuerdos · Documentación completa del proyecto

**Estado del proyecto al 22 de noviembre de 2026**  
**Equipo de la práctica** · Axel Jhostin Hernández Menéndez, Paula Belén Márquez Moreira y Josselyn Leonela Sornoza Loor. Ingeniería en Software, sexto semestre A.  
**Entorno de trabajo** · Blender 5.2.3 LTS y Godot 4.7.2 estable. El juego se llama *Recuerdos* y aparece como *TrabajoClase* en el gestor de Godot.

**Cómo consultar este archivo.** Puedes leerlo por separado. Para abrir las escenas, las imágenes y las evidencias mediante los enlaces relativos, usa el ejemplar que queda en la raíz de `Recuerdos/` después de descomprimir el ZIP.

## Índice

1. [Concepto y alcance del prototipo](#concepto)
2. [Trabajo realizado y evolución](#historia)
3. [Cómo abrirlo y dónde está cada cosa](#archivos)
4. [El escenario en Blender](#escenario)
5. [Personajes, esqueletos y animaciones](#personajes)
6. [Cómo está construido el nivel en Godot](#nivel)
7. [Controles, lógica y funciones de los cuatro scripts](#scripts)
8. [Colisiones, capas y señales](#fisica)
9. [Las ocho imágenes personalizables](#fotos)
10. [Catálogo de los 72 objetos del nivel](#objetos)
11. [Recursos de arte, autorías y licencias](#fuentes)
12. [Pruebas, evidencias y alcance de la verificación](#pruebas)
13. [Cómo continuar el desarrollo](#continuar)
14. [Inventario de archivos de la copia compartida](#inventario)

<a id="concepto"></a>

## 1. Concepto y alcance del prototipo

*Recuerdos* sitúa al jugador en el hogar de una pareja de adultos mayores cuyos hijos ya se fueron de casa. La sala abre hacia un patio. Los objetos cuentan qué se hacía allí: las marcas de crecimiento recuerdan la infancia, las cartas y gafas sitúan un rincón de escritura, y el triciclo y la bicicleta conservan su sitio en el jardín. El baúl reúne recuerdos de los hijos. En la composición original el peluche formaba parte de ese rincón. En Godot empieza junto a la Abuelita para que se pueda ensayar la recogida desde el inicio.

El informe de la práctica plantea investigar cómo un espacio familiar y objetos significativos podrían propiciar la evocación y la conversación con acompañamiento para una persona que vive con Alzheimer en etapa intermedia. La evidencia producida hasta hoy es técnica: navegación, detección de cercanía, personalización visual en el editor y recogida de un objeto. La integración del Alzheimer en la experiencia, la accesibilidad y la evaluación con usuarios y profesionales siguen abiertas.

| Pregunta | Respuesta en la versión documentada |
| --- | --- |
| ¿Quién se controla? | La Abuelita en tercera persona. El Abuelito y el Estudiante PUCE tienen modelos y animaciones disponibles para desarrollo posterior. |
| ¿Qué se puede recorrer? | Una sala con salida a terraza y patio. El conjunto incluye cerramientos, pérgola, mobiliario y vegetación. El resto de la vivienda y la fachada quedan como decisiones del equipo. |
| ¿Qué puede hacer la jugadora? | Caminar, orientar la vista, acercarse a elementos detectables, recoger el oso y transportarlo en la mano. |
| ¿Qué se puede personalizar? | El equipo puede cambiar individualmente las imágenes de cinco cuadros de pared, dos dibujos y un portarretrato desde el Inspector de Godot. |
| ¿Qué pasa al acercarse a otros objetos? | La interfaz puede mostrar su nombre. La interacción específica implementada es la recogida del oso. Los cuadros y el banco ya tienen geometría de detección. |
| ¿Qué queda para el diseño narrativo? | El objetivo de una partida, cómo comienza y termina, recuerdos activables, diálogos, papel de los demás personajes y vínculo de cada objeto con la historia. |

<a id="historia"></a>

## 2. Trabajo realizado y evolución

| Etapa | Trabajo y motivo | Dónde se conserva |
| --- | --- | --- |
| Preparación de personajes | Se organizaron referencias visuales, conversiones de Tripo, modelos editables, esqueletos, materiales, acciones y exportaciones GLB. Cada personaje tiene su repertorio. | `Blender/Referencias_personajes/` y `Blender/Prueba-Tripo/`. |
| Construcción del hogar | Se compuso la sala conectada al patio con zonas reconocibles de lectura, escritura, juego y jardinería. Se distribuyeron luces, cámaras y techo ocultable para inspeccionar el interior. | Escenario ambientado en `Blender/Recursos/DisenioCasa/`. |
| Revisión artística | Se sustituyeron la bicicleta, el triciclo, árboles y plantas de prueba. Se añadieron marcos, el portarretrato, el oso y el carrito. Se afinó el baúl con vetas, juntas y remaches, y se cambió la radio anterior por el reproductor de casetes. Se corrigió la orientación de una foto. | Colecciones de recursos y detalles del interior, archivo oculto de piezas sustituidas y notas de autoría de Blender. |
| Exportación y separación | Se guardó una exportación conjunta del escenario y después una base arquitectónica. La decoración pasó a escenas independientes para colocar las piezas y definir sus colisiones en Godot. | `Recuerdos_Godot.glb`, `Casa_y_patio_base.blend`, `Godot/modelos/` y `Godot/objetos/`. |
| Práctica de interacción | Se ensamblaron protagonista, zonas de detección, marcador de la mano e interfaz. El oso tiene su propia área y responde por cercanía. Se definieron capas físicas para separar objetos detectables y obstáculos. | Escena principal, escenas de objetos y `agarre_oso.gd`. |
| Movimiento y cámara | Se conectó la animación de caminar a las flechas y se implementó una cámara orbital que sigue a la jugadora y da la referencia de dirección. | `caminar.gd` y `camara_seguimiento.gd`. |
| Evidencia y entrega | Se prepararon informe, video y capturas de la práctica. Después se importó una copia limpia, se probó el seguimiento, la recogida y los marcos, y se reunieron editables y recursos para el equipo. | `Evidencias/` y el paquete compartido. |

<a id="archivos"></a>

## 3. Cómo abrirlo y dónde está cada cosa

1. Descomprimir todo el ZIP. Entrar en **Recuerdos**. Las rutas de este documento parten de esa carpeta. En Godot, `res://` corresponde al interior de la carpeta `Godot/`.
2. En el gestor de **Godot 4.7.2**, elegir **Importar** y seleccionar `Godot/project.godot`. Esperar la primera importación de modelos y texturas. Ejecutar con **F5**. El proyecto arranca en `res://node_3d.tscn`.
3. Para trabajar la composición visual, abrir `Blender/Recursos/DisenioCasa/sala_recuerdos_patio_ampliada_v2.blend`. Para editar la base de arquitectura, abrir `Casa_y_patio_base.blend` en la misma carpeta. Para cambiar la posición jugable de un mueble, abrir la escena principal de Godot.
4. Para probar la demo, empezar junto al oso, pulsar **E** cuando aparezca el aviso y caminar con las flechas. Mantener pulsado el **botón derecho** y mover el ratón para girar la vista. **F8** detiene la ejecución desde el editor.

| Carpeta o archivo de la copia | Qué contiene o para qué sirve |
| --- | --- |
| `Godot/project.godot` y `Godot/node_3d.tscn` | Configuración y escena principal del prototipo. |
| `Godot/escenas/` | Escena de la base, ambiente, iluminación y cámaras fijas. |
| `Godot/modelos/` y `Godot/objetos/` | GLB y texturas importables por categoría. Cada escena de objeto reúne el modelo, las áreas y, cuando procede, el sólido. |
| `Godot/scripts/`, `Godot/interfaz/`, `Godot/creditos/` | Cuatro scripts y sus identificadores, icono del proyecto y tres archivos de créditos. La etiqueta de interacción vive en la escena principal. |
| `Blender/Prueba-Tripo/` | Subcarpetas de Abuelita, Abuelito, EstudiantePuce y la variante de clase. Incluye los ZIP de origen de los tres personajes. |
| `Blender/Recursos/` | Escenarios, fotografías, modelos externos, texturas, dibujos y paquetes originales de mobiliario. |
| `Blender/Movimiento-por-revisar/` y `Blender/Proyectos/` | Niño y ejercicios de Blender conservados como material adicional. |
| `Evidencias/` | Informe académico en Word y PDF, video y capturas de la práctica y de la cámara. |
| Raíz de `Recuerdos/` | Esta documentación y el resumen breve para preparar una exposición. |

En el equipo de origen, el proyecto de Godot está en `~/trabajo-clase/` y las fuentes 3D en `~/Documents/Blender-Organizado/`. La entrega anterior se conserva como referencia. En otras computadoras se utilizan las rutas relativas del ZIP. Godot regenera su directorio local `.godot/` al importar. Las opciones `.import`, los identificadores `.uid`, los GLB y las imágenes fuente sí forman parte de la copia.

<a id="escenario"></a>

## 4. El escenario en Blender

| Archivo | Contenido comprobado | Uso |
| --- | --- | --- |
| `Recursos/DisenioCasa/sala_recuerdos_patio_ampliada_v2.blend` | Composición completa editable. 79 imágenes de archivo empaquetadas. | Revisar el aspecto del hogar y editar la composición original. |
| `Recursos/DisenioCasa/Casa_y_patio_base.blend` | 161 objetos de malla, siete luces y cinco cámaras. | Mantener la arquitectura por separado antes de exportarla. |
| `Recursos/DisenioCasa/Recuerdos_Godot.glb` | Exportación conjunta anterior con 753 nodos, 641 mallas y 61 imágenes en el GLB. | Referencia del montaje completo en un solo recurso. |
| `Recursos/DisenioCasa/sala_recuerdos_patio_ampliada_v2.glb` | Exportación pequeña con una sola malla, `Sphere.254`. También aparece una exportación pequeña en `Recursos/casita/`. | Material de prueba. Para recuperar el escenario completo, abrir el editable o la exportación conjunta de la fila anterior. |
| `Godot/modelos/arquitectura/casa_y_patio.glb` | Recurso que utiliza el juego. 161 nodos de malla, 17 materiales y 96 nodos con el sufijo `-col`. | Base del nivel montado en Godot. |

Las rutas que empiezan por `Recursos/` en la tabla están dentro de `Blender/`. El inventario del escenario completo incluye objetos de archivo, curvas de detalle, textos y elementos que llegaron con los modelos externos. Esas cantidades describen la escena de autoría. El catálogo de 72 piezas de Godot cuenta las instancias manipulables que el equipo colocó en el nivel.

| Colección exacta del Outliner | Objetos directos en el escenario ambientado | Objetos directos en la base |
| --- | --- | --- |
| `01 Arquitectura` | 32 | 30 |
| `02 Sala \| muebles y textiles` | 42 | — |
| `03 Memorias \| fotos y dibujos` | 15 | — |
| `04 Memorias \| objetos cotidianos` | 105 | — |
| `05 Patio \| terraza y pergola` | 181 | 126 |
| `06 Patio \| plantas y huerto` | 210 | — |
| `07 Patio \| juguetes conservados` | 3 | — |
| `08 Iluminacion` | 7 | 7 |
| `09 Camaras` | 5 | 5 |
| `10 Techo \| ocultable` | 4 | 4 |
| `11 Entorno exterior \| apoyo visual` | 1 | 1 |
| `12 Recursos externos \| modelos gratuitos` | 127 | — |
| `13 Recuerdos \| detalles del interior` | 33 | — |
| `99 Archivo \| modelos sustituidos` | 166 | — |

La colección raíz se llama `RECUERDOS | casa familiar`. La colección `99 Archivo | modelos sustituidos` está oculta y conserva las piezas sustituidas.

En Blender, las vistas de trabajo son **Vista 01 | sala y memorias**, **Vista 02 | jardin y juguetes**, **Vista 03 | recuerdos de infancia** y **Vista 04 | cartas y dibujos**. La cuarta es la cámara guardada como activa en ambos editables. Se puede ocultar la colección del techo para mirar la distribución desde arriba. El escenario ambientado también conserva cámaras del recurso importado del carrito.

El editor de texto de Blender contiene tres documentos del propio escenario. `LEEME | Casa familiar` describe la ambientación y sus vistas, `FUENTES Y LICENCIAS | recursos externos` recoge los créditos y `Transformadas | ejemplos usados.py` registra ejemplos de dimensión del patio y orientación de cámara. El movimiento y las interacciones de la demo se programaron en Godot.

<a id="personajes"></a>

## 5. Personajes, esqueletos y animaciones

Los tres personajes de `Prueba-Tripo` tienen un objeto de armadura con 65 huesos y una malla en su editable. Sus imágenes de archivo están empaquetadas. El directorio de cada personaje contiene su `.blend`, su `.glb` y un ZIP de la conversión de origen. Las referencias de diseño de los abuelos son `Abuelita en pose T con cardigan verde.png` y `Hombre mayor en pose T.png`.

| Personaje | Archivo editable dentro de `Blender/Prueba-Tripo/` | Uso actual |
| --- | --- | --- |
| Abuelita | `Abuelita/Abuelita.blend` | Jugadora. En Godot se carga `modelos/personajes/abuelita/Abuelitaclase.glb`. Sus bytes coinciden con `Abuelita/Abuelita_animada_Godot.glb`. La carpeta `clase/` conserva otra exportación con el mismo nombre `Abuelitaclase.glb`. |
| Abuelito | `Abuelito/Abuelito.blend` | Personaje previsto del concepto. Tiene 17 acciones y un GLB disponible. Su integración jugable queda pendiente. |
| Estudiante PUCE | `EstudiantePuce/EstudiantePuceV1.blend` | Tercer modelo disponible con cinco acciones. El equipo aún debe concretar su papel. |

Las duraciones se calcularon a partir de las claves del GLB indicado para cada personaje y se redondearon a centésimas.

### Abuelita · 21 acciones

La Abuelita conserva sus ocho acciones originales y dispone además de las 13 acciones del Abuelito que le faltaban. Las acciones nuevas están disponibles en el `AnimationPlayer` y en el editable de Blender; todavía no están conectadas a controles ni a situaciones del juego. Los movimientos comunes se conservan en la versión original de cada personaje.

Las acciones añadidas, con el mismo nombre en Godot precedido por `Armature|`, son: `bow`, `complain_01`, `depressed`, `fall`, `fold_arms`, `frustrated_01`, `greet_04`, `laugh_01`, `run`, `run_upstairs`, `swagger`, `wait` y `warm_up`. Al probarlas visualmente conviene revisar el contacto de manos y pies, ya que las proporciones de los personajes son diferentes.

Acciones originales:

| Acción en Blender y GLB | Gesto según el nombre | Duración GLB (s) | Nombre en Godot | Uso en la demo |
| --- | --- | --- | --- | --- |
| `Armature\|afraid.001` | mostrar miedo | 2,58 | `Armature\|afraid_001` | Disponible |
| `Armature\|agree.001` | asentir | 4,00 | `Armature\|agree_001` | Pose final al detenerse |
| `Armature\|clap.001` | aplaudir | 13,67 | `Armature\|clap_001` | Disponible |
| `Armature\|greet_02.001` | saludar, variante 02 | 5,58 | `Armature\|greet_02_001` | Al iniciar la escena |
| `Armature\|heart_pose.001` | hacer una pose de corazón | 5,38 | `Armature\|heart_pose_001` | Disponible |
| `Armature\|scared_01.001` | asustarse, variante 01 | 3,29 | `Armature\|scared_01_001` | Disponible |
| `Armature\|sit.001` | sentarse | 7,17 | `Armature\|sit_001` | Disponible |
| `Armature\|walk.001` | caminar | 2,33 | `Armature\|walk_001` | Al desplazarse |

### Abuelito · 21 acciones

Además de las 17 acciones originales enumeradas abajo, el Abuelito dispone de `Armature|afraid_001`, `Armature|agree_001`, `Armature|greet_02_001` y `Armature|heart_pose_001`, adaptadas de la Abuelita. Se pueden seleccionar en su AnimationPlayer; no se han asignado nuevas acciones de juego a estas cuatro animaciones.

Acciones originales:

| Acción en Blender y GLB | Gesto según el nombre | Duración GLB (s) |
| --- | --- | --- |
| `Armature\|bow` | hacer una reverencia | 6,00 |
| `Armature\|clap` | aplaudir | 13,67 |
| `Armature\|complain_01` | quejarse | 6,29 |
| `Armature\|depressed` | mostrar abatimiento | 4,58 |
| `Armature\|fall` | caer | 3,00 |
| `Armature\|fold_arms` | cruzar los brazos | 17,08 |
| `Armature\|frustrated_01` | mostrar frustración | 3,54 |
| `Armature\|greet_04` | saludar, variante 04 | 2,79 |
| `Armature\|laugh_01` | reír | 5,58 |
| `Armature\|run` | correr | 1,25 |
| `Armature\|run_upstairs` | correr escaleras arriba | 0,79 |
| `Armature\|scared_01` | asustarse, variante 01 | 3,29 |
| `Armature\|sit` | sentarse | 7,17 |
| `Armature\|swagger` | caminar con aire de suficiencia | 3,67 |
| `Armature\|wait` | esperar | 6,00 |
| `Armature\|walk` | caminar | 2,33 |
| `Armature\|warm_up` | calentar | 18,29 |

### Estudiante PUCE · 5 acciones

| Acción en Blender y GLB | Gesto según el nombre | Duración GLB (s) |
| --- | --- | --- |
| `Armature\|agree.001` | asentir | 4,00 |
| `Armature\|angry_01.001` | mostrar enfado | 3,50 |
| `Armature\|front_kick_01.001` | patada frontal, variante 01 | 2,50 |
| `Armature\|front_kick_02.001` | patada frontal, variante 02 | 1,38 |
| `Armature\|walk.001` | caminar | 2,33 |

**Material de práctica adicional.** `Blender/Movimiento-por-revisar/nino.blend` contiene dos mallas, una armadura de 65 huesos y las acciones `Comiendo - ambas manos`, `mixamo.com` y `Salto`. Se comprobó abriendo la copia en Blender. `mi_nuevo_proyecto.blend` y `suelo_esfera.blend` están en `Blender/Proyectos/`. La primera práctica conserva las acciones `TV - luz blanca_acción` y `TV - pantalla apagada_acción`.

<a id="nivel"></a>

## 6. Cómo está construido el nivel en Godot

El proyecto usa **GDScript**, renderizado **Forward+** y física **Jolt**. La configuración de ventana utiliza `canvas_items` con aspecto `expand`. El proyecto define las capas físicas por nombre y utiliza las acciones de flechas incorporadas. El recurso de arquitectura importa los sufijos de nodos, genera niveles de detalle y mallas de sombra según su archivo `.import`. La importación del personaje tiene activadas las animaciones a 30 fotogramas por segundo.

```
Recuerdos                               node_3d.tscn · raíz con agarre_oso.gd
├── Jugadora                            CharacterBody3D · caminar.gd
│   ├── CollisionShape3D                cápsula física
│   ├── Abuelitaclase                   instancia del GLB animado
│   │   ├── Abuelita/Skeleton3D
│   │   │   ├── tripo_node_5f835412    malla del personaje
│   │   │   └── AgarreMano/PuntoAgarre
│   │   ├── AnimationPlayer
│   │   └── Zona cara/CollisionShape3D
│   └── SoporteCamara/Camera3D          SpringArm3D con camara_seguimiento.gd
├── Osito_Innerscene/AreaOso/CollisionShape3D
├── CasaYPatio                          instancia de escenas/casa_y_patio.tscn
│   ├── Arquitectura
│   ├── Ambiente
│   ├── LuzSolar y LuzSala              dos nodos de iluminación
│   └── CamaraSala y CamaraPatio        dos vistas fijas del escenario
├── Interfaz/Indicacion                 CanvasLayer y Label
└── Objetos
    ├── Cuadros
    ├── Juguetes
    ├── Muebles
    ├── Patio
    ├── Plantas
    └── Recuerdos
```

`CasaYPatio` y `Objetos` comparten el desplazamiento aproximado `(0.011, 0, 2.050)` en la escena principal. Esa coincidencia mantiene la decoración alineada con la arquitectura. La Abuelita empieza aproximadamente en `(0.552, 0.020, 2.053)` y el oso en `(-0.413, 0, 2.332)`. El modelo visual del personaje lleva escala 1,65 y el oso aproximadamente 1,99.

**Luz y cámaras.** `Ambiente` usa un `WorldEnvironment` de fondo gris azulado y luz ambiental cálida de energía 0,65. `LuzSolar` es direccional y proyecta sombras. `LuzSala` es puntual, a 2,7 unidades de altura, energía 2 y alcance 9. La escena de arquitectura ofrece `CamaraSala` (64°) y `CamaraPatio` (46°). Cuando arranca la escena principal, el script de la raíz activa explícitamente `Jugadora/SoporteCamara/Camera3D`.

<a id="scripts"></a>

## 7. Controles, lógica y funciones de los cuatro scripts

| Entrada o evento | Resultado durante una partida |
| --- | --- |
| Flechas ↑ ↓ ← → | Desplazan a la Abuelita usando la orientación de la vista y la giran hacia el movimiento. ↑ avanza hacia donde mira la cámara. |
| Mantener botón derecho y arrastrar | Modifica la orientación horizontal y vertical de la cámara. Al soltarlo se mantiene el ángulo elegido. |
| Entrar o salir del alcance de un objeto | Se actualiza la indicación de proximidad en la esquina superior izquierda. |
| E dentro del alcance del oso | Une el oso a la mano derecha y cambia el mensaje a «Oso recogido». |
| Clic izquierdo sobre el oso, al alcance | Activa la misma función de recogida mediante la detección del clic sobre su área. |

### `caminar.gd` · movimiento de la jugadora

**Nodo propietario:** `Jugadora`, un `CharacterBody3D`. **Parámetro del Inspector:** `velocidad`, valor inicial 1,8 unidades/s, rango de edición 0,5–4. Sus dependencias son el soporte de cámara, la instancia del personaje y su reproductor de animaciones.

- `_physics_process(delta)` lee `ui_left`, `ui_right`, `ui_up` y `ui_down` mediante `Input.get_vector`. Transforma ese vector con la base global de `SoporteCamara`, anula su componente vertical y conserva la magnitud de la entrada. La dirección de la cámara determina el plano de marcha.
- Ajusta la velocidad horizontal, aplica gravedad en el aire y llama a `move_and_slide()`. La cápsula y el cuerpo resuelven el movimiento físico. La rotación suavizada se aplica a `Abuelitaclase`, el modelo visual.
- Con entrada activa reproduce `Armature|walk_001` con una transición de 0,12 s. Si la caminata termina mientras se conserva la entrada, puede iniciarla de nuevo. Al soltar las flechas pasa al último fotograma de `Armature|agree_001` y pausa la animación para sostener la pose.

### `camara_seguimiento.gd` · seguimiento orbital

**Nodo propietario:** `Jugadora/SoporteCamara`, un `SpringArm3D`. Lleva una `Camera3D` hija con campo de visión de aproximadamente 72,18°. El brazo tiene longitud 2,75 y margen de colisión 0,1 para acercar la cámara cuando encuentra un obstáculo que su máscara detecta.

| Función | Qué lee y qué cambia |
| --- | --- |
| `_ready()` | Activa `top_level`, sitúa el soporte sobre la posición global de la jugadora y asigna el giro inicial. El seguimiento queda bajo control del script. |
| `_input(event)` | La pulsación y liberación del botón derecho cambian `arrastrando`. Durante el arrastre, `screen_relative` actualiza el giro objetivo y limita la inclinación. |
| `_notification(what)` | Al perder el foco de la aplicación, cancela el arrastre. |
| `_process(delta)` | Interpola la posición hacia la jugadora más la altura y los ángulos hacia el giro objetivo. Calcula los factores con `1 - exp(-suavidad × delta)` en cada fotograma. |

Los valores iniciales son `altura = 1.4`, `sensibilidad = 0.006`, `suavidad_seguimiento = 12` y `suavidad_giro = 16`. La inclinación inicial es −0,12 radianes y los límites son −0,75 y +0,35. El movimiento físico del personaje se actualiza en `_physics_process` y el seguimiento visual en `_process`.

### `agarre_oso.gd` · proximidad, mano e interfaz

**Nodo propietario:** `Recuerdos`, raíz del nivel. Las referencias `@onready` conectan el oso, `AreaOso`, `Zona cara`, `PuntoAgarre`, el reproductor del personaje y `Interfaz/Indicacion`. El estado `oso_agarrado` empieza en `false`.

| Función | Comportamiento |
| --- | --- |
| `_ready()` | Selecciona la cámara de seguimiento, conecta las señales de áreas y el clic, inicia `Armature\|greet_02_001` y actualiza la indicación. |
| `_unhandled_key_input(event)` | Ante la primera pulsación física de E solicita `agarrar_oso` de forma diferida. El eco de una tecla sostenida se descarta. |
| `_on_area_oso_input_event(...)` | Una pulsación del botón izquierdo sobre el área del oso solicita el mismo agarre diferido. |
| `agarrar_oso()` | Comprueba `oso_agarrado` y que `Zona cara` se superponga con `AreaOso`. Reasigna el padre con `reparent(punto_agarre, true)`, alinea la posición global con el marcador, marca la recogida, desactiva la selección por rayo del oso, difiere el cambio de `monitorable` y refresca el texto. |
| `_actualizar_indicacion(_area = null)` | Compone las líneas de ayuda. Usa las áreas superpuestas del grupo `objetos_detectables` y compara distancias cuadradas para elegir la más próxima **al actualizar el aviso**. |

Secuencia observable del oso: la Abuelita se acerca → la interfaz ofrece **E o clic sobre el oso para recogerlo** → se pulsa E o se hace clic → el oso pasa a `PuntoAgarre` → aparece **Oso recogido** y el peluche acompaña a la mano. El anclaje se encuentra en `Skeleton3D/AgarreMano/PuntoAgarre`. `AgarreMano` sigue el hueso `mixamorig_RightHand`, índice 44 en este modelo, y `PuntoAgarre` tiene un desplazamiento local de 0,08 en Y. Este comportamiento usa el movimiento del esqueleto de la Abuelita. El oso se transporta durante el resto de esa ejecución.

### `cuadro.gd` · imagen individual de cada marco

**Nodo propietario:** la raíz de cada una de las ocho escenas de `objetos/cuadros/`. La anotación `@tool` permite previsualizar el resultado en el editor. La propiedad exportada `fotografia` es de tipo `Texture2D`.

| Función o propiedad | Comportamiento |
| --- | --- |
| Setter de `fotografia` | Guarda la textura elegida y vuelve a aplicar la foto cuando el nodo ya está listo. |
| `_ready()` | Aplica la fotografía asignada al quedar disponible la instancia. |
| `aplicar_fotografia()` | Recorre las mallas de `Modelo` y sus superficies. Busca materiales estándar cuyos nombres comiencen por `Recuerdo fotografico` o `Crayones sobre papel`. Duplica el material adecuado, sustituye `albedo_texture` y aplica la copia a esa superficie. Vaciar el campo elimina la sustitución y recupera la imagen de origen. |

<a id="fisica"></a>

## 8. Colisiones, capas y señales

El sofá ilustra las dos necesidades del nivel. Su cuerpo sólido impide que la Abuelita camine a través de él. Su área de detección permite mostrar «Cerca de Sofa mostaza» antes de que la cápsula tenga que tocar el mueble. La carta sobre la mesa solo necesita su área para que el juego pueda identificarla. La forma del árbol es otro caso: su zona se describe con una caja y su obstáculo sólido con un cilindro estrecho para el tronco.

| Capa de Godot | Valor de bits | Uso en la escena |
| --- | ---: | --- |
| 1 · Entorno sólido | 1 | Arquitectura y cuerpos sólidos de los accesorios. Los `Cuerpo` de estos últimos tienen máscara 8 para el personaje. |
| 2 · Oso | 2 | `AreaOso` se puede detectar desde la zona de la protagonista. Su propia máscara es 0. |
| 3 · Objetos detectables | 4 | `ZonaInteraccion` pertenece al grupo `objetos_detectables`. El área usa máscara 0 y actúa como objetivo detectable. |
| 4 · Personaje | 8 | `Jugadora` lleva la cápsula física. Su máscara efectiva usa la capa del entorno. |
| Sensor de la protagonista | Capa 0, máscara 6 | `Zona cara` escucha a la vez al oso (2) y a los objetos detectables (4). |

- **Jugadora.** `CapsuleShape3D` de radio 0,24 y altura 1,56. El centro está a 0,78 sobre el origen del cuerpo y `floor_snap_length` vale 0,2.
- **Zona cara.** `SphereShape3D` de radio local 0,8, centrada a 0,59 en Y. Cuelga del modelo escalado de la Abuelita. El radio guardado y el alcance en el mundo difieren por esa escala.
- **AreaOso.** `BoxShape3D` de dimensiones locales 0,36 × 0,53 × 0,30, con centro local en Y = 0,265. Esta forma hereda la escala del peluche.
- **Señales.** `Zona cara.area_entered` y `area_exited` llaman de forma diferida a `_actualizar_indicacion`. `AreaOso.input_event` lleva el clic a `_on_area_oso_input_event`. La detección por proximidad y la selección por ratón entran por rutas diferentes y comparten la comprobación final de alcance.
- **Interfaz.** `Interfaz/Indicacion` es una etiqueta sobre una capa 2D. Se ubica a 20 unidades de los bordes superior e izquierdo, con fuente de tamaño 22 y sombra. El texto empieza con «Flechas para caminar» y añade el estado del oso o «Cerca de …» cuando corresponde.

<a id="fotos"></a>

## 9. Las ocho imágenes personalizables

Cada fila identifica la imagen que utiliza hoy el material del modelo. Las cinco fotos ilustradas se conservan en `Blender/Recursos/Imagenes de los recursos/` y los dibujos en `Blender/Recursos/Modelos_3D_Ambientacion/Dibujos_infantiles/`. El cuadro 03 y el portarretrato comparten la misma imagen de origen, pero admiten sustituciones independientes por instancia.

| Nodo en Godot | Material que se cambia | Imagen de origen |
| --- | --- | --- |
| Dibujo de los hijos casa | `Crayones sobre papel \| casa` | [Dibujo_casa.png](Blender/Recursos/Modelos_3D_Ambientacion/Dibujos_infantiles/Dibujo_casa.png) |
| Dibujo de los hijos familia | `Crayones sobre papel \| familia` | [Dibujo_familia.png](Blender/Recursos/Modelos_3D_Ambientacion/Dibujos_infantiles/Dibujo_familia.png) |
| Portarretrato fotografia familiar | `Recuerdo fotografico 03` | [Gemini_Generated_Image_73ka7173ka7173ka.jpg](Blender/Recursos/Imagenes%20de%20los%20recursos/Gemini_Generated_Image_73ka7173ka7173ka.jpg) |
| Recuerdo familiar cuadro 01 | `Recuerdo fotografico 01` | [Gemini_Generated_Image_3794fi3794fi3794.jpg](Blender/Recursos/Imagenes%20de%20los%20recursos/Gemini_Generated_Image_3794fi3794fi3794.jpg) |
| Recuerdo familiar cuadro 02 | `Recuerdo fotografico 02` | [Gemini_Generated_Image_2klfob2klfob2klf.jpg](Blender/Recursos/Imagenes%20de%20los%20recursos/Gemini_Generated_Image_2klfob2klfob2klf.jpg) |
| Recuerdo familiar cuadro 03 | `Recuerdo fotografico 03` | [Gemini_Generated_Image_73ka7173ka7173ka.jpg](Blender/Recursos/Imagenes%20de%20los%20recursos/Gemini_Generated_Image_73ka7173ka7173ka.jpg) |
| Recuerdo familiar cuadro 04 | `Recuerdo fotografico 04` | [Gemini_Generated_Image_8fp3cx8fp3cx8fp3.jpg](Blender/Recursos/Imagenes%20de%20los%20recursos/Gemini_Generated_Image_8fp3cx8fp3cx8fp3.jpg) |
| Recuerdo familiar cuadro 05 | `Recuerdo fotografico 05` | [Gemini_Generated_Image_8tscdy8tscdy8tsc.jpg](Blender/Recursos/Imagenes%20de%20los%20recursos/Gemini_Generated_Image_8tscdy8tscdy8tsc.jpg) |

**Para cambiar una foto.** Copiar la imagen elegida a una carpeta dentro del proyecto Godot y esperar a que aparezca en **Sistema de archivos**. Abrir `node_3d.tscn` y elegir el nodo del marco en **Recuerdos → Objetos → Cuadros**. Arrastrar la textura al campo **Fotografia** (propiedad `fotografia`) del Inspector y guardar la escena. El material del cristal y el del marco se conservan. Para restaurar la foto inicial, vaciar ese campo. La selección desde un menú durante una partida queda pendiente.

<a id="objetos"></a>

## 10. Catálogo de los 72 objetos del nivel

Cada nombre de nodo se transcribe tal como aparece en la escena, incluidos los nombres sin tilde. La columna de forma física identifica qué objetos bloquean el paso. Todos tienen además una `ZonaInteraccion`. Los enlaces abren la escena `.tscn` o el modelo `.glb` de esa pieza dentro del paquete. La posición XYZ está redondeada a dos decimales y es local al grupo. El oso, la jugadora y la base de arquitectura se encuentran en la raíz del nivel y se documentan por separado.

| Grupo | Instancias detectables | Con cuerpo sólido |
| --- | --- | --- |
| Cuadros | 8 | 0 |
| Juguetes | 4 | 2 |
| Muebles | 15 | 9 |
| Patio | 10 | 5 |
| Plantas | 16 | 12 |
| Recuerdos | 19 | 1 |
| **Total** | **72** | **29** |

### Cuadros

| Nombre en el árbol | Escena y modelo | Zona | Sólido | X, Y, Z |
| --- | --- | --- | --- | --- |
| Dibujo de los hijos casa | [dibujo_de_los_hijos_casa.tscn](Godot/objetos/cuadros/dibujo_de_los_hijos_casa.tscn) · [GLB](Godot/modelos/cuadros/dibujo_de_los_hijos_casa.glb) | Caja | — | 4.31, 2.02, 2.25 |
| Dibujo de los hijos familia | [dibujo_de_los_hijos_familia.tscn](Godot/objetos/cuadros/dibujo_de_los_hijos_familia.tscn) · [GLB](Godot/modelos/cuadros/dibujo_de_los_hijos_familia.glb) | Caja | — | 4.31, 2.02, -0.25 |
| Portarretrato fotografia familiar | [portarretrato_fotografia_familiar.tscn](Godot/objetos/cuadros/portarretrato_fotografia_familiar.tscn) · [GLB](Godot/modelos/cuadros/portarretrato_fotografia_familiar.glb) | Caja | — | 3.29, 0.96, 0.5 |
| Recuerdo familiar cuadro 01 | [recuerdo_familiar_cuadro_01.tscn](Godot/objetos/cuadros/recuerdo_familiar_cuadro_01.tscn) · [GLB](Godot/modelos/cuadros/recuerdo_familiar_cuadro_01.glb) | Caja | — | -4.32, 1.97, 2.8 |
| Recuerdo familiar cuadro 02 | [recuerdo_familiar_cuadro_02.tscn](Godot/objetos/cuadros/recuerdo_familiar_cuadro_02.tscn) · [GLB](Godot/modelos/cuadros/recuerdo_familiar_cuadro_02.glb) | Caja | — | -4.32, 2.15, 1.35 |
| Recuerdo familiar cuadro 03 | [recuerdo_familiar_cuadro_03.tscn](Godot/objetos/cuadros/recuerdo_familiar_cuadro_03.tscn) · [GLB](Godot/modelos/cuadros/recuerdo_familiar_cuadro_03.glb) | Caja | — | -4.32, 1.94, -0.1 |
| Recuerdo familiar cuadro 04 | [recuerdo_familiar_cuadro_04.tscn](Godot/objetos/cuadros/recuerdo_familiar_cuadro_04.tscn) · [GLB](Godot/modelos/cuadros/recuerdo_familiar_cuadro_04.glb) | Caja | — | -4.32, 2.17, -1.55 |
| Recuerdo familiar cuadro 05 | [recuerdo_familiar_cuadro_05.tscn](Godot/objetos/cuadros/recuerdo_familiar_cuadro_05.tscn) · [GLB](Godot/modelos/cuadros/recuerdo_familiar_cuadro_05.glb) | Caja | — | -4.32, 2.03, -3 |

### Juguetes

| Nombre en el árbol | Escena y modelo | Zona | Sólido | X, Y, Z |
| --- | --- | --- | --- | --- |
| Bicicleta paseos familiares | [bicicleta_paseos_familiares.tscn](Godot/objetos/juguetes/bicicleta_paseos_familiares.tscn) · [GLB](Godot/modelos/juguetes/bicicleta_paseos_familiares.glb) | Caja | Caja | -4.05, 0.53, -11.1 |
| Carrito juguete conservado | [carrito_juguete_conservado.tscn](Godot/objetos/juguetes/carrito_juguete_conservado.tscn) · [GLB](Godot/modelos/juguetes/carrito_juguete_conservado.glb) | Caja | — | -3.36, 0.65, 3.21 |
| Pelota | [pelota.tscn](Godot/objetos/juguetes/pelota.tscn) · [GLB](Godot/modelos/juguetes/pelota.glb) | Esfera | — | 4.48, 0.19, -12.25 |
| Triciclo recuerdo de los hijos | [triciclo_recuerdo_de_los_hijos.tscn](Godot/objetos/juguetes/triciclo_recuerdo_de_los_hijos.tscn) · [GLB](Godot/modelos/juguetes/triciclo_recuerdo_de_los_hijos.glb) | Caja | Caja | 3.7, 0.3, -12.2 |

### Muebles

| Nombre en el árbol | Escena y modelo | Zona | Sólido | X, Y, Z |
| --- | --- | --- | --- | --- |
| Alfombra de sala | [alfombra_de_sala.tscn](Godot/objetos/muebles/alfombra_de_sala.tscn) · [GLB](Godot/modelos/muebles/alfombra_de_sala.glb) | Caja | — | -2.24, 0.04, -0.91 |
| Butaca de lectura | [butaca_de_lectura.tscn](Godot/objetos/muebles/butaca_de_lectura.tscn) · [GLB](Godot/modelos/muebles/butaca_de_lectura.glb) | Caja | Caja | -3.1, 0.41, 0.7 |
| Cojin familiar 0 | [cojin_familiar_0.tscn](Godot/objetos/muebles/cojin_familiar_0.tscn) · [GLB](Godot/modelos/muebles/cojin_familiar_0.glb) | Caja | — | -2.79, 0.62, -1.86 |
| Cojin familiar 1 | [cojin_familiar_1.tscn](Godot/objetos/muebles/cojin_familiar_1.tscn) · [GLB](Godot/modelos/muebles/cojin_familiar_1.glb) | Caja | — | -1.69, 0.62, -1.86 |
| Consola de recuerdos | [consola_de_recuerdos.tscn](Godot/objetos/muebles/consola_de_recuerdos.tscn) · [GLB](Godot/modelos/muebles/consola_de_recuerdos.glb) | Caja | Caja | 3.55, 0.37, 0.5 |
| Cortinas derecha | [cortinas_derecha.tscn](Godot/objetos/muebles/cortinas_derecha.tscn) · [GLB](Godot/modelos/muebles/cortinas_derecha.glb) | Caja | — | 4.07, 1.75, -4.1 |
| Cortinas izquierda | [cortinas_izquierda.tscn](Godot/objetos/muebles/cortinas_izquierda.tscn) · [GLB](Godot/modelos/muebles/cortinas_izquierda.glb) | Caja | — | -4.03, 1.75, -4.1 |
| Lampara de pie | [lampara_de_pie.tscn](Godot/objetos/muebles/lampara_de_pie.tscn) · [GLB](Godot/modelos/muebles/lampara_de_pie.glb) | Caja | Caja | -3.75, 0.78, -0.35 |
| Librero | [librero.tscn](Godot/objetos/muebles/librero.tscn) · [GLB](Godot/modelos/muebles/librero.glb) | Caja | Caja | 4.05, 0.88, -1.7 |
| Manta del sofa | [manta_del_sofa.tscn](Godot/objetos/muebles/manta_del_sofa.tscn) · [GLB](Godot/modelos/muebles/manta_del_sofa.glb) | Caja | — | -2.91, 0.47, -1.85 |
| Mesa de centro | [mesa_de_centro.tscn](Godot/objetos/muebles/mesa_de_centro.tscn) · [GLB](Godot/modelos/muebles/mesa_de_centro.glb) | Caja | Caja | -2.25, 0.2, -0.55 |
| Mesa de las cartas | [mesa_de_las_cartas.tscn](Godot/objetos/muebles/mesa_de_las_cartas.tscn) · [GLB](Godot/modelos/muebles/mesa_de_las_cartas.glb) | Caja | Caja | 2.55, 0.37, 2.6 |
| Mesita para lectura | [mesita_para_lectura.tscn](Godot/objetos/muebles/mesita_para_lectura.tscn) · [GLB](Godot/modelos/muebles/mesita_para_lectura.glb) | Caja | Caja | -3.65, 0.26, -0.35 |
| Silla para escribir | [silla_para_escribir.tscn](Godot/objetos/muebles/silla_para_escribir.tscn) · [GLB](Godot/modelos/muebles/silla_para_escribir.glb) | Caja | Caja | 1.65, 0.46, 2.6 |
| Sofa mostaza | [sofa_mostaza.tscn](Godot/objetos/muebles/sofa_mostaza.tscn) · [GLB](Godot/modelos/muebles/sofa_mostaza.glb) | Caja | Caja | -2.25, 0.44, -1.92 |

### Patio

| Nombre en el árbol | Escena y modelo | Zona | Sólido | X, Y, Z |
| --- | --- | --- | --- | --- |
| Banco del jardin | [banco_del_jardin.tscn](Godot/objetos/patio/banco_del_jardin.tscn) · [GLB](Godot/modelos/patio/banco_del_jardin.glb) | Caja | Caja | 0, 0.48, -15.15 |
| Bandeja de sobremesa | [bandeja_de_sobremesa.tscn](Godot/objetos/patio/bandeja_de_sobremesa.tscn) · [GLB](Godot/modelos/patio/bandeja_de_sobremesa.glb) | Caja | — | 4.22, 0.71, -6.5 |
| Guirnalda | [guirnalda.tscn](Godot/objetos/patio/guirnalda.tscn) · [GLB](Godot/modelos/patio/guirnalda.glb) | Caja | — | 0, 2.62, -13.1 |
| Mesa de jardineria | [mesa_de_jardineria.tscn](Godot/objetos/patio/mesa_de_jardineria.tscn) · [GLB](Godot/modelos/patio/mesa_de_jardineria.glb) | Caja | Caja | -4.55, 0.43, -5.65 |
| Mesa para el cafe en patio | [mesa_para_el_cafe_en_patio.tscn](Godot/objetos/patio/mesa_para_el_cafe_en_patio.tscn) · [GLB](Godot/modelos/patio/mesa_para_el_cafe_en_patio.glb) | Caja | Caja | 4.22, 0.34, -6.5 |
| Regadera | [regadera.tscn](Godot/objetos/patio/regadera.tscn) · [GLB](Godot/modelos/patio/regadera.glb) | Caja | — | -3.9, 0.99, -5.5 |
| Silla visita 01 | [silla_visita_01.tscn](Godot/objetos/patio/silla_visita_01.tscn) · [GLB](Godot/modelos/patio/silla_visita_01.glb) | Caja | Caja | 3.58, 0.49, -6.5 |
| Silla visita 02 | [silla_visita_02.tscn](Godot/objetos/patio/silla_visita_02.tscn) · [GLB](Godot/modelos/patio/silla_visita_02.glb) | Caja | Caja | 4.87, 0.49, -6.5 |
| Taza del patio 1 | [taza_del_patio_1.tscn](Godot/objetos/patio/taza_del_patio_1.tscn) · [GLB](Godot/modelos/patio/taza_del_patio_1.glb) | Caja | — | 4.12, 0.79, -6.47 |
| Taza del patio 2 | [taza_del_patio_2.tscn](Godot/objetos/patio/taza_del_patio_2.tscn) · [GLB](Godot/modelos/patio/taza_del_patio_2.glb) | Caja | — | 4.37, 0.79, -6.5 |

### Plantas

| Nombre en el árbol | Escena y modelo | Zona | Sólido | X, Y, Z |
| --- | --- | --- | --- | --- |
| Arbol sombra del patio | [arbol_sombra_del_patio.tscn](Godot/objetos/plantas/arbol_sombra_del_patio.tscn) · [GLB](Godot/modelos/plantas/arbol_sombra_del_patio.glb) | Caja | Cilindro | -3.55, 1.7, -12.1 |
| Enredadera | [enredadera.tscn](Godot/objetos/plantas/enredadera.tscn) · [GLB](Godot/modelos/plantas/enredadera.glb) | Caja | — | 0.03, 1.52, -13.07 |
| Jardinera derecha entrada | [jardinera_derecha_entrada.tscn](Godot/objetos/plantas/jardinera_derecha_entrada.tscn) · [GLB](Godot/modelos/plantas/jardinera_derecha_entrada.glb) | Caja | Caja | 5.25, 0.22, -9 |
| Jardinera derecha fondo | [jardinera_derecha_fondo.tscn](Godot/objetos/plantas/jardinera_derecha_fondo.tscn) · [GLB](Godot/modelos/plantas/jardinera_derecha_fondo.glb) | Caja | Caja | 5.25, 0.22, -13.5 |
| Jardinera izquierda entrada | [jardinera_izquierda_entrada.tscn](Godot/objetos/plantas/jardinera_izquierda_entrada.tscn) · [GLB](Godot/modelos/plantas/jardinera_izquierda_entrada.glb) | Caja | Caja | -5.25, 0.22, -9 |
| Jardinera izquierda fondo | [jardinera_izquierda_fondo.tscn](Godot/objetos/plantas/jardinera_izquierda_fondo.tscn) · [GLB](Godot/modelos/plantas/jardinera_izquierda_fondo.glb) | Caja | Caja | -5.25, 0.22, -13.5 |
| Maceta fondo derecho | [maceta_fondo_derecho.tscn](Godot/objetos/plantas/maceta_fondo_derecho.tscn) · [GLB](Godot/modelos/plantas/maceta_fondo_derecho.glb) | Caja | Cilindro | 4.55, 0.57, -15 |
| Maceta fondo izquierdo | [maceta_fondo_izquierdo.tscn](Godot/objetos/plantas/maceta_fondo_izquierdo.tscn) · [GLB](Godot/modelos/plantas/maceta_fondo_izquierdo.glb) | Caja | Cilindro | -4.55, 0.6, -15 |
| Maceta jardin derecha | [maceta_jardin_derecha.tscn](Godot/objetos/plantas/maceta_jardin_derecha.tscn) · [GLB](Godot/modelos/plantas/maceta_jardin_derecha.glb) | Caja | Cilindro | 5.3, 0.5, -10.5 |
| Maceta jardin izquierda | [maceta_jardin_izquierda.tscn](Godot/objetos/plantas/maceta_jardin_izquierda.tscn) · [GLB](Godot/modelos/plantas/maceta_jardin_izquierda.glb) | Caja | Cilindro | -5.3, 0.47, -10.5 |
| Maceta sala | [maceta_sala.tscn](Godot/objetos/plantas/maceta_sala.tscn) · [GLB](Godot/modelos/plantas/maceta_sala.glb) | Caja | Cilindro | 3.55, 0.45, 2.8 |
| Maceta terraza derecha | [maceta_terraza_derecha.tscn](Godot/objetos/plantas/maceta_terraza_derecha.tscn) · [GLB](Godot/modelos/plantas/maceta_terraza_derecha.glb) | Caja | Cilindro | 5.3, 0.42, -5.7 |
| Maceta terraza izquierda | [maceta_terraza_izquierda.tscn](Godot/objetos/plantas/maceta_terraza_izquierda.tscn) · [GLB](Godot/modelos/plantas/maceta_terraza_izquierda.glb) | Caja | Cilindro | -5.3, 0.38, -5.7 |
| Suculenta mesa cultivo 1 | [suculenta_mesa_cultivo_1.tscn](Godot/objetos/plantas/suculenta_mesa_cultivo_1.tscn) · [GLB](Godot/modelos/plantas/suculenta_mesa_cultivo_1.glb) | Caja | — | -5.13, 0.98, -5.65 |
| Suculenta mesa cultivo 2 | [suculenta_mesa_cultivo_2.tscn](Godot/objetos/plantas/suculenta_mesa_cultivo_2.tscn) · [GLB](Godot/modelos/plantas/suculenta_mesa_cultivo_2.glb) | Caja | — | -4.68, 1.01, -5.65 |
| Suculenta mesa cultivo 3 | [suculenta_mesa_cultivo_3.tscn](Godot/objetos/plantas/suculenta_mesa_cultivo_3.tscn) · [GLB](Godot/modelos/plantas/suculenta_mesa_cultivo_3.glb) | Caja | — | -4.23, 0.96, -5.65 |

### Recuerdos

| Nombre en el árbol | Escena y modelo | Zona | Sólido | X, Y, Z |
| --- | --- | --- | --- | --- |
| Album familiar | [album_familiar.tscn](Godot/objetos/recuerdos/album_familiar.tscn) · [GLB](Godot/modelos/recuerdos/album_familiar.glb) | Caja | — | -2.28, 0.43, -0.45 |
| Albumes de los hijos | [albumes_de_los_hijos.tscn](Godot/objetos/recuerdos/albumes_de_los_hijos.tscn) · [GLB](Godot/modelos/recuerdos/albumes_de_los_hijos.glb) | Caja | — | -3.45, 0.69, 2.98 |
| Baul de la infancia | [baul_de_la_infancia.tscn](Godot/objetos/recuerdos/baul_de_la_infancia.tscn) · [GLB](Godot/modelos/recuerdos/baul_de_la_infancia.glb) | Caja | Caja | -3.65, 0.3, 3.17 |
| Boligrafo conservado | [boligrafo_conservado.tscn](Godot/objetos/recuerdos/boligrafo_conservado.tscn) · [GLB](Godot/modelos/recuerdos/boligrafo_conservado.glb) | Caja | — | 2.7, 0.77, 2.61 |
| Cafe de la tarde 1 | [cafe_de_la_tarde_1.tscn](Godot/objetos/recuerdos/cafe_de_la_tarde_1.tscn) · [GLB](Godot/modelos/recuerdos/cafe_de_la_tarde_1.glb) | Caja | — | -2.59, 0.47, -0.48 |
| Cafe de la tarde 2 | [cafe_de_la_tarde_2.tscn](Godot/objetos/recuerdos/cafe_de_la_tarde_2.tscn) · [GLB](Godot/modelos/recuerdos/cafe_de_la_tarde_2.glb) | Caja | — | -1.93, 0.47, -0.59 |
| Carta abierta | [carta_abierta.tscn](Godot/objetos/recuerdos/carta_abierta.tscn) · [GLB](Godot/modelos/recuerdos/carta_abierta.glb) | Caja | — | 2.52, 0.76, 2.6 |
| Cartas guardadas | [cartas_guardadas.tscn](Godot/objetos/recuerdos/cartas_guardadas.tscn) · [GLB](Godot/modelos/recuerdos/cartas_guardadas.glb) | Caja | — | 3.5, 0.78, -0.02 |
| Cesta tejida | [cesta_tejida.tscn](Godot/objetos/recuerdos/cesta_tejida.tscn) · [GLB](Godot/modelos/recuerdos/cesta_tejida.glb) | Caja | — | -3.85, 0.15, 1.65 |
| Florero ceramica familiar | [florero_ceramica_familiar.tscn](Godot/objetos/recuerdos/florero_ceramica_familiar.tscn) · [GLB](Godot/modelos/recuerdos/florero_ceramica_familiar.glb) | Caja | — | 3.35, 0.95, 0.13 |
| Gafas de lectura | [gafas_de_lectura.tscn](Godot/objetos/recuerdos/gafas_de_lectura.tscn) · [GLB](Godot/modelos/recuerdos/gafas_de_lectura.glb) | Caja | — | 2.52, 0.79, 2.56 |
| Libros de lectura | [libros_de_lectura.tscn](Godot/objetos/recuerdos/libros_de_lectura.tscn) · [GLB](Godot/modelos/recuerdos/libros_de_lectura.glb) | Caja | — | -3.65, 0.58, -0.35 |
| Libros del librero | [libros_del_librero.tscn](Godot/objetos/recuerdos/libros_del_librero.tscn) · [GLB](Godot/modelos/recuerdos/libros_del_librero.glb) | Caja | — | 4.13, 0.87, -1.8 |
| Marcas de crecimiento | [marcas_de_crecimiento.tscn](Godot/objetos/recuerdos/marcas_de_crecimiento.tscn) · [GLB](Godot/modelos/recuerdos/marcas_de_crecimiento.glb) | Caja | — | -1.04, 1.14, -4.19 |
| Reloj heredado | [reloj_heredado.tscn](Godot/objetos/recuerdos/reloj_heredado.tscn) · [GLB](Godot/modelos/recuerdos/reloj_heredado.glb) | Caja | — | 4.25, 2.23, -2.6 |
| Reproductor familiar casetes | [reproductor_familiar_casetes.tscn](Godot/objetos/recuerdos/reproductor_familiar_casetes.tscn) · [GLB](Godot/modelos/recuerdos/reproductor_familiar_casetes.glb) | Caja | — | 3.48, 0.8, 1.08 |
| Tablero de postales | [tablero_de_postales.tscn](Godot/objetos/recuerdos/tablero_de_postales.tscn) · [GLB](Godot/modelos/recuerdos/tablero_de_postales.glb) | Caja | — | 4.29, 1.48, 1.05 |
| Tejido y agujas | [tejido_y_agujas.tscn](Godot/objetos/recuerdos/tejido_y_agujas.tscn) · [GLB](Godot/modelos/recuerdos/tejido_y_agujas.glb) | Caja | — | -3.84, 0.46, 1.64 |
| Titulo de galeria | [titulo_de_galeria.tscn](Godot/objetos/recuerdos/titulo_de_galeria.tscn) · [GLB](Godot/modelos/recuerdos/titulo_de_galeria.glb) | Caja | — | -4.28, 1.45, 0.3 |

<a id="fuentes"></a>

## 11. Recursos de arte, autorías y licencias

Las atribuciones de esta sección proceden de los créditos que acompañan a la copia. Para la bicicleta y el triciclo se conservan autor, fuente, licencia y descripción de los cambios. El directorio de créditos también contiene las licencias de los dos paquetes de Quaternius. [Fuentes y licencias del proyecto](Godot/creditos/Fuentes_y_licencias.txt)

| Recurso o paquete | Autoría y licencia documentadas | Uso o adaptación | Referencia |
| --- | --- | --- | --- |
| Bicicleta | Poly by Google · CC BY 3.0 | Escala, orientación y emplazamiento del patio. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Bicicletas_y_juguetes/Bicicleta_PolyByGoogle.glb) · [Fuente](https://poly.pizza/m/0Lk0xuhWE3b) |
| Triciclo | Poly by Google · CC BY 3.0 | Recuerdo de infancia colocado en el patio. Escala y orientación ajustadas. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Bicicletas_y_juguetes/Triciclo_PolyByGoogle.glb) · [Fuente](https://poly.pizza/m/fj-aQ4hAbNr) |
| Tree Small 02 | Rico Cilliers · CC0 | Árbol ornamental, malla LOD1 y texturas 1K. Se adaptó a 3,5 m. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Arboles/tree_small_02/tree_small_02_1k.blend) · [Fuente](https://polyhaven.com/a/tree_small_02) |
| Potted Plant 02 | Rico Cilliers · CC0 | Macetas en distintas escalas. Se simplificó la tierra y se reutilizó una hoja para la enredadera. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Plantas_y_macetas/potted_plant_02/potted_plant_02_1k.blend) · [Fuente](https://polyhaven.com/a/potted_plant_02) |
| Potted Plant 04 | James Ray Cock · CC0 | Tres suculentas en la mesa de cultivo. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Plantas_y_macetas/potted_plant_04/potted_plant_04_1k.blend) · [Fuente](https://polyhaven.com/a/potted_plant_04) |
| Standing Picture Frame 02 | James Ray Cock · CC0 | Portarretrato de consola con la foto 03. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/standing_picture_frame_02/standing_picture_frame_02_1k.blend) · [Fuente](https://polyhaven.com/a/standing_picture_frame_02) |
| Hanging Picture Frame 02 | James Ray Cock · CC0 | Marcos de pared para las fotos y dibujos. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/hanging_picture_frame_02/hanging_picture_frame_02_1k.blend) · [Fuente](https://polyhaven.com/a/hanging_picture_frame_02) |
| Cassette Player | Oday Abuzaeed · CC0 | Reproductor de casetes de la consola. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/cassette_player/cassette_player_1k.blend) · [Fuente](https://polyhaven.com/a/cassette_player) |
| Wicker Basket 01 | Kuutti Siitonen · CC0 | Cesta tejida que acompaña al tejido y las agujas. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/wicker_basket_01/wicker_basket_01_1k.blend) · [Fuente](https://polyhaven.com/a/wicker_basket_01) |
| Ceramic Vase 01 | James Ray Cock · CC0 | Florero de cerámica de la consola. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/ceramic_vase_01/ceramic_vase_01_1k.blend) · [Fuente](https://polyhaven.com/a/ceramic_vase_01) |
| Teddy bear | Innerscene · CC0 | Escala y orientación adaptadas en Blender. En la demo tiene su propia instancia y zona de recogida. | [Archivo incluido](Godot/modelos/juguetes/osito/Osito_Innerscene.glb) · [Fuente](https://www.innerscene.com/tools/library/3d-parts/teddy-bear-8cc03913) |
| Toy Car | Guido Odendahl y Eric Chadwick · CC0 | Se ocultaron la base de exposición y las cámaras del recurso. Tamaño y orientación de juguete. | [Archivo incluido](Blender/Recursos/Modelos_3D_Ambientacion/Bicicletas_y_juguetes/Carrito_Khronos.glb) · [Fuente](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/ToyCar) |
| Furniture Pack - March 2019 | Quaternius · CC0 1.0 | Biblioteca de 20 modelos de mobiliario o interior. | [Licencia incluida](Godot/creditos/Furniture%20Pack%20-%20March%202019.txt) |
| Ultimate House Interior Pack - June 2020 | Quaternius · CC0 1.0 | Biblioteca de 123 modelos de mobiliario o interior. | [Licencia incluida](Godot/creditos/Ultimate%20House%20Interior%20Pack%20-%20June%202020.txt) |

**Ubicación del oso.** El archivo que se puede abrir en esta copia es `Godot/modelos/juguetes/osito/Osito_Innerscene.glb`. La ruta del oso en la nota histórica de créditos corresponde a una organización anterior.

**Materiales y texturas.** Los recursos PBR combinan, según el modelo, color base, rugosidad, metalicidad, normales y opacidad. La carpeta de cada recurso de Poly Haven conserva sus mapas y su archivo de procedencia. El material del personaje utiliza color, normales y una imagen de metalicidad/rugosidad. El oso dispone de mapas para pelaje, tela y fieltro. Los nombres de cada imagen, los ocho archivos `fuente_descarga.json` y las versiones de los modelos se encuentran en el inventario final.

**Imágenes de autoría del proyecto.** Las cinco ilustraciones de fotos se conservaron de la carpeta de recursos del equipo. El equipo integra dos dibujos ficticios de crayones creados con la herramienta de generación de imágenes: una familia y su casa. Sus prompts están en el archivo original. Los marcos de pared y de consola recibieron ajustes de orientación, escala, coordenadas UV y cristal. [Prompts de los dibujos](Blender/Recursos/Modelos_3D_Ambientacion/Dibujos_infantiles/Prompts.txt)

**Bibliotecas y recursos activos.** La biblioteca de mobiliario trae 143 modelos fuente de Quaternius (20 y 123 por paquete) en formatos Blender, FBX y OBJ con sus MTL. El catálogo del apartado 10 enumera qué piezas usa el nivel. Los 159 `.blend` de la copia incluyen esos archivos de biblioteca, los de Poly Haven, las escenas del equipo, los personajes y los ejercicios. Los ZIP `tripo_convert_…` conservan los materiales de conversión de los personajes. La atribución de los recursos externos del escenario se detalla por pieza, y las condiciones de las conversiones de personajes deberán consultarse en su procedencia si se cambia el contexto de distribución.

<a id="pruebas"></a>

## 12. Pruebas, evidencias y alcance de la verificación

| Elemento comprobado | Método y resultado observado |
| --- | --- |
| Apertura del proyecto compartido | Se importó una copia limpia del proyecto y se ejecutó `node_3d.tscn` con Godot 4.7.2. La cámara de `Jugadora` quedó activa y el cuerpo se apoyó en el suelo. |
| Movimiento y animación | Una prueba automatizada en el motor mantuvo el avance y comprobó que se reprodujo `Armature\|walk_001`. La jugadora avanzó aproximadamente 0,96 unidades en el eje Z negativo. |
| Seguimiento y giro | Se renderizaron el encuadre inicial, la caminata y la vista lateral. La prueba envió el arrastre derecho al motor. Tras girar unos 53°, la siguiente pulsación de avance produjo desplazamiento en X y Z acorde con la nueva vista. |
| Recogida | En alcance, E cambió la indicación a «Oso recogido» y el padre del oso a `PuntoAgarre`. La práctica anterior conserva también capturas y video del peluche en la mano. La ruta del clic izquierdo está implementada en el script. |
| Fotos y dibujos | Se asignó una textura de prueba a cada una de las ocho instancias y se comprobó que su superficie recibió el material sustituido. |
| Editables y recursos | Se abrieron en Blender las dos versiones del escenario y los tres personajes principales. Se inspeccionaron colecciones, acciones, imágenes empaquetadas y materiales de los marcos. |
| Alcance de estas pruebas | La comprobación cubre esta versión local en Mac. Las pruebas de rendimiento en otras máquinas, una evaluación de accesibilidad y las pruebas de la experiencia con las personas destinatarias siguen pendientes. |

| Evidencia de la copia | Contenido |
| --- | --- |
| [01_Colision.png](Evidencias/Capturas/01_Colision.png) | Zona de detección de la protagonista y forma en el editor. |
| [02_Anclaje.png](Evidencias/Capturas/02_Anclaje.png) | Jerarquía de la mano, marcador y animación. |
| [03_Oso_disponible.png](Evidencias/Capturas/03_Oso_disponible.png) | Aviso de que se puede recoger el oso. |
| [04_Oso_recogido.png](Evidencias/Capturas/04_Oso_recogido.png) | Resultado de recoger el peluche. |
| [05_Objeto_cercano.png](Evidencias/Capturas/05_Objeto_cercano.png) | Indicación de proximidad a un objeto. |
| [06_Florero_en_depuracion.jpg](Evidencias/Capturas/06_Florero_en_depuracion.jpg) | Florero durante la depuración del entorno. |
| [07_Camara_inicio.png](Evidencias/Capturas/07_Camara_inicio.png) | Encuadre inicial de la Abuelita, el peluche y el paso al patio. |
| [08_Camara_caminando.png](Evidencias/Capturas/08_Camara_caminando.png) | Caminata vista desde atrás. |
| [09_Camara_girada.png](Evidencias/Capturas/09_Camara_girada.png) | Vista lateral tras girar la cámara. |
| [Evidencia_Recuerdos.mp4](Evidencias/Evidencia_Recuerdos.mp4) | Grabación de la práctica. Muestra el acercamiento, el agarre y el aviso junto a la consola. |
| [Informe_Recuerdos.docx](Evidencias/Informe_Recuerdos.docx) | Informe académico editable de la práctica PL2-U1. |
| [Informe_Recuerdos.pdf](Evidencias/Informe_Recuerdos.pdf) | Versión del informe para lectura y consulta de referencias. |

<a id="continuar"></a>

## 13. Cómo continuar el desarrollo

**Cambiar un mueble de sitio.** Abrir `Godot/node_3d.tscn`, desplegar `Recuerdos/Objetos/Muebles` y mover la raíz de su instancia. Así se desplazan juntos el modelo, el cuerpo y el área. Guardar y probar acercándose desde la dirección de paso. Para modificar la forma común de todas sus instancias, abrir el `.tscn` individual de la pieza.

**Añadir una pieza preparada en Blender.** Exportar la pieza desde su editable en GLB, conservando origen, escala, materiales y texturas. Colocarla en la categoría apropiada de `Godot/modelos/`. Crear una escena en `Godot/objetos/` siguiendo el ejemplo de una pieza similar: un nodo raíz con `Modelo`, `ZonaInteraccion` y su forma, más un `StaticBody3D` si la pieza bloquea el paso. Asignar el grupo y las capas del apartado 8. Instanciarla en `node_3d.tscn`, ajustar su posición y comprobar la proximidad y el paso en el juego.

**Editar el personaje o la cámara.** Para cambiar los clips o el esqueleto se trabaja en el `.blend` del personaje. Antes de sustituir el GLB jugable, comprobar los nombres de las acciones y el hueso de la mano, porque los scripts y el anclaje los referencian por nombre. Para ajustar la sensación del control, editar `velocidad` desde `Jugadora` y `altura`, `sensibilidad` y suavidades desde `SoporteCamara`. Comprobar el resultado caminando y girando junto a una pared y al pasar al patio.

| Si ocurre esto | Qué revisar en esta versión |
| --- | --- |
| Al ejecutar solo aparece la arquitectura o una vista fija | Abrir el proyecto por `project.godot` y ejecutar F5. F6 reproduce únicamente la escena que esté abierta. |
| Las animaciones aparecen en la lista pero el personaje está quieto | Seleccionar el `AnimationPlayer` de `Jugadora/Abuelitaclase`. Comparar el nombre importado con las llamadas de `caminar.gd` o `agarre_oso.gd` y probar con las flechas en la escena ejecutada. |
| El oso se ve pero E no lo recoge | Comprobar el aviso de alcance, la superposición de `Zona cara` con `AreaOso` y las máscaras. En esta escena el oso empieza como hijo de la raíz `Recuerdos`. |
| Un mueble se anuncia pero se puede atravesar | Consultar su fila en el catálogo y revisar `Cuerpo/CollisionShape3D` si debe bloquear el paso. El área por sí sola sirve para anunciarlo. |
| Una fotografía no se sustituye | Seleccionar la raíz de la instancia, asignar una `Texture2D` y comprobar que la superficie del modelo usa el prefijo de material esperado por `cuadro.gd`. |
| Al exportar desde Blender solo se ve una esfera | Revisar el contenido del GLB y la selección de exportación. La exportación pequeña conservada contiene una malla. Las versiones utilizables del escenario están en el apartado 4. |

**Decisiones del equipo.** Acordar qué hace el jugador durante una partida completa, qué objetos disparan recuerdos y qué contenido tiene cada recuerdo. Quedan por definir los diálogos, el papel de los otros personajes, si habrá más habitaciones o fachada, y cómo se evaluará la experiencia con usuarios y acompañantes. Sentarse en los muebles, levantar un portarretrato y elegir fotos durante la partida son posibles ampliaciones. La animación de sentarse y las zonas de los muebles ya ofrecen material para la primera de ellas.

<a id="inventario"></a>

## 14. Inventario de archivos de la copia compartida

La raíz del ZIP contiene esta documentación y la guía breve de exposición. El siguiente inventario recoge los archivos de Godot, Blender y evidencias, agrupados por directorio. Los bloques se pueden desplegar en un visor Markdown compatible o buscar por nombre con Ctrl/Cmd + F. Los nombres son relativos a `Recuerdos/`. Los archivos `.import` conservan opciones de importación y los `.gd.uid` identifican los scripts.

### Godot · 265 archivos



<details>
<summary>Godot/ (5 archivos)</summary>

```text
.editorconfig
.gitattributes
.gitignore
node_3d.tscn
project.godot
```

</details>

<details>
<summary>Godot/creditos/ (3 archivos)</summary>

```text
Fuentes_y_licencias.txt
Furniture Pack - March 2019.txt
Ultimate House Interior Pack - June 2020.txt
```

</details>

<details>
<summary>Godot/escenas/ (1 archivos)</summary>

```text
casa_y_patio.tscn
```

</details>

<details>
<summary>Godot/interfaz/ (2 archivos)</summary>

```text
icon.svg
icon.svg.import
```

</details>

<details>
<summary>Godot/modelos/arquitectura/ (2 archivos)</summary>

```text
casa_y_patio.glb
casa_y_patio.glb.import
```

</details>

<details>
<summary>Godot/modelos/cuadros/ (16 archivos)</summary>

```text
dibujo_de_los_hijos_casa.glb
dibujo_de_los_hijos_casa.glb.import
dibujo_de_los_hijos_familia.glb
dibujo_de_los_hijos_familia.glb.import
portarretrato_fotografia_familiar.glb
portarretrato_fotografia_familiar.glb.import
recuerdo_familiar_cuadro_01.glb
recuerdo_familiar_cuadro_01.glb.import
recuerdo_familiar_cuadro_02.glb
recuerdo_familiar_cuadro_02.glb.import
recuerdo_familiar_cuadro_03.glb
recuerdo_familiar_cuadro_03.glb.import
recuerdo_familiar_cuadro_04.glb
recuerdo_familiar_cuadro_04.glb.import
recuerdo_familiar_cuadro_05.glb
recuerdo_familiar_cuadro_05.glb.import
```

</details>

<details>
<summary>Godot/modelos/juguetes/ (8 archivos)</summary>

```text
bicicleta_paseos_familiares.glb
bicicleta_paseos_familiares.glb.import
carrito_juguete_conservado.glb
carrito_juguete_conservado.glb.import
pelota.glb
pelota.glb.import
triciclo_recuerdo_de_los_hijos.glb
triciclo_recuerdo_de_los_hijos.glb.import
```

</details>

<details>
<summary>Godot/modelos/juguetes/osito/ (20 archivos)</summary>

```text
Osito_Innerscene.glb
Osito_Innerscene.glb.import
Osito_Innerscene_ty602_col_0c0c0e_gloss.jpg
Osito_Innerscene_ty602_col_0c0c0e_gloss.jpg.import
Osito_Innerscene_ty602_col_1a1616_fabric.jpg
Osito_Innerscene_ty602_col_1a1616_fabric.jpg.import
Osito_Innerscene_ty602_col_aa1822_fabric.jpg
Osito_Innerscene_ty602_col_aa1822_fabric.jpg.import
Osito_Innerscene_ty602_col_c49c6e_fabric.jpg
Osito_Innerscene_ty602_col_c49c6e_fabric.jpg.import
Osito_Innerscene_ty602_fur_cream.jpg
Osito_Innerscene_ty602_fur_cream.jpg.import
Osito_Innerscene_ty602_fur_honey.jpg
Osito_Innerscene_ty602_fur_honey.jpg.import
Osito_Innerscene_ty602_n_fabric.jpg
Osito_Innerscene_ty602_n_fabric.jpg.import
Osito_Innerscene_ty602_n_felt.jpg
Osito_Innerscene_ty602_n_felt.jpg.import
Osito_Innerscene_ty602_n_fur.jpg
Osito_Innerscene_ty602_n_fur.jpg.import
```

</details>

<details>
<summary>Godot/modelos/muebles/ (30 archivos)</summary>

```text
alfombra_de_sala.glb
alfombra_de_sala.glb.import
butaca_de_lectura.glb
butaca_de_lectura.glb.import
cojin_familiar_0.glb
cojin_familiar_0.glb.import
cojin_familiar_1.glb
cojin_familiar_1.glb.import
consola_de_recuerdos.glb
consola_de_recuerdos.glb.import
cortinas_derecha.glb
cortinas_derecha.glb.import
cortinas_izquierda.glb
cortinas_izquierda.glb.import
lampara_de_pie.glb
lampara_de_pie.glb.import
librero.glb
librero.glb.import
manta_del_sofa.glb
manta_del_sofa.glb.import
mesa_de_centro.glb
mesa_de_centro.glb.import
mesa_de_las_cartas.glb
mesa_de_las_cartas.glb.import
mesita_para_lectura.glb
mesita_para_lectura.glb.import
silla_para_escribir.glb
silla_para_escribir.glb.import
sofa_mostaza.glb
sofa_mostaza.glb.import
```

</details>

<details>
<summary>Godot/modelos/patio/ (20 archivos)</summary>

```text
banco_del_jardin.glb
banco_del_jardin.glb.import
bandeja_de_sobremesa.glb
bandeja_de_sobremesa.glb.import
guirnalda.glb
guirnalda.glb.import
mesa_de_jardineria.glb
mesa_de_jardineria.glb.import
mesa_para_el_cafe_en_patio.glb
mesa_para_el_cafe_en_patio.glb.import
regadera.glb
regadera.glb.import
silla_visita_01.glb
silla_visita_01.glb.import
silla_visita_02.glb
silla_visita_02.glb.import
taza_del_patio_1.glb
taza_del_patio_1.glb.import
taza_del_patio_2.glb
taza_del_patio_2.glb.import
```

</details>

<details>
<summary>Godot/modelos/personajes/abuelita/ (8 archivos)</summary>

```text
Abuelitaclase.glb
Abuelitaclase.glb.import
Abuelitaclase_Abuelita_metallic-Abuelita_roughness.png
Abuelitaclase_Abuelita_metallic-Abuelita_roughness.png.import
Abuelitaclase_tripo_node_25ca580e-a836-400d-8bbe-2f39b7cb84f3_BaseColor.jpg
Abuelitaclase_tripo_node_25ca580e-a836-400d-8bbe-2f39b7cb84f3_BaseColor.jpg.import
Abuelitaclase_tripo_node_25ca580e-a836-400d-8bbe-2f39b7cb84f3_Normal_Bake.jpg
Abuelitaclase_tripo_node_25ca580e-a836-400d-8bbe-2f39b7cb84f3_Normal_Bake.jpg.import
```

</details>

<details>
<summary>Godot/modelos/plantas/ (32 archivos)</summary>

```text
arbol_sombra_del_patio.glb
arbol_sombra_del_patio.glb.import
enredadera.glb
enredadera.glb.import
jardinera_derecha_entrada.glb
jardinera_derecha_entrada.glb.import
jardinera_derecha_fondo.glb
jardinera_derecha_fondo.glb.import
jardinera_izquierda_entrada.glb
jardinera_izquierda_entrada.glb.import
jardinera_izquierda_fondo.glb
jardinera_izquierda_fondo.glb.import
maceta_fondo_derecho.glb
maceta_fondo_derecho.glb.import
maceta_fondo_izquierdo.glb
maceta_fondo_izquierdo.glb.import
maceta_jardin_derecha.glb
maceta_jardin_derecha.glb.import
maceta_jardin_izquierda.glb
maceta_jardin_izquierda.glb.import
maceta_sala.glb
maceta_sala.glb.import
maceta_terraza_derecha.glb
maceta_terraza_derecha.glb.import
maceta_terraza_izquierda.glb
maceta_terraza_izquierda.glb.import
suculenta_mesa_cultivo_1.glb
suculenta_mesa_cultivo_1.glb.import
suculenta_mesa_cultivo_2.glb
suculenta_mesa_cultivo_2.glb.import
suculenta_mesa_cultivo_3.glb
suculenta_mesa_cultivo_3.glb.import
```

</details>

<details>
<summary>Godot/modelos/recuerdos/ (38 archivos)</summary>

```text
album_familiar.glb
album_familiar.glb.import
albumes_de_los_hijos.glb
albumes_de_los_hijos.glb.import
baul_de_la_infancia.glb
baul_de_la_infancia.glb.import
boligrafo_conservado.glb
boligrafo_conservado.glb.import
cafe_de_la_tarde_1.glb
cafe_de_la_tarde_1.glb.import
cafe_de_la_tarde_2.glb
cafe_de_la_tarde_2.glb.import
carta_abierta.glb
carta_abierta.glb.import
cartas_guardadas.glb
cartas_guardadas.glb.import
cesta_tejida.glb
cesta_tejida.glb.import
florero_ceramica_familiar.glb
florero_ceramica_familiar.glb.import
gafas_de_lectura.glb
gafas_de_lectura.glb.import
libros_de_lectura.glb
libros_de_lectura.glb.import
libros_del_librero.glb
libros_del_librero.glb.import
marcas_de_crecimiento.glb
marcas_de_crecimiento.glb.import
reloj_heredado.glb
reloj_heredado.glb.import
reproductor_familiar_casetes.glb
reproductor_familiar_casetes.glb.import
tablero_de_postales.glb
tablero_de_postales.glb.import
tejido_y_agujas.glb
tejido_y_agujas.glb.import
titulo_de_galeria.glb
titulo_de_galeria.glb.import
```

</details>

<details>
<summary>Godot/objetos/cuadros/ (8 archivos)</summary>

```text
dibujo_de_los_hijos_casa.tscn
dibujo_de_los_hijos_familia.tscn
portarretrato_fotografia_familiar.tscn
recuerdo_familiar_cuadro_01.tscn
recuerdo_familiar_cuadro_02.tscn
recuerdo_familiar_cuadro_03.tscn
recuerdo_familiar_cuadro_04.tscn
recuerdo_familiar_cuadro_05.tscn
```

</details>

<details>
<summary>Godot/objetos/juguetes/ (4 archivos)</summary>

```text
bicicleta_paseos_familiares.tscn
carrito_juguete_conservado.tscn
pelota.tscn
triciclo_recuerdo_de_los_hijos.tscn
```

</details>

<details>
<summary>Godot/objetos/muebles/ (15 archivos)</summary>

```text
alfombra_de_sala.tscn
butaca_de_lectura.tscn
cojin_familiar_0.tscn
cojin_familiar_1.tscn
consola_de_recuerdos.tscn
cortinas_derecha.tscn
cortinas_izquierda.tscn
lampara_de_pie.tscn
librero.tscn
manta_del_sofa.tscn
mesa_de_centro.tscn
mesa_de_las_cartas.tscn
mesita_para_lectura.tscn
silla_para_escribir.tscn
sofa_mostaza.tscn
```

</details>

<details>
<summary>Godot/objetos/patio/ (10 archivos)</summary>

```text
banco_del_jardin.tscn
bandeja_de_sobremesa.tscn
guirnalda.tscn
mesa_de_jardineria.tscn
mesa_para_el_cafe_en_patio.tscn
regadera.tscn
silla_visita_01.tscn
silla_visita_02.tscn
taza_del_patio_1.tscn
taza_del_patio_2.tscn
```

</details>

<details>
<summary>Godot/objetos/plantas/ (16 archivos)</summary>

```text
arbol_sombra_del_patio.tscn
enredadera.tscn
jardinera_derecha_entrada.tscn
jardinera_derecha_fondo.tscn
jardinera_izquierda_entrada.tscn
jardinera_izquierda_fondo.tscn
maceta_fondo_derecho.tscn
maceta_fondo_izquierdo.tscn
maceta_jardin_derecha.tscn
maceta_jardin_izquierda.tscn
maceta_sala.tscn
maceta_terraza_derecha.tscn
maceta_terraza_izquierda.tscn
suculenta_mesa_cultivo_1.tscn
suculenta_mesa_cultivo_2.tscn
suculenta_mesa_cultivo_3.tscn
```

</details>

<details>
<summary>Godot/objetos/recuerdos/ (19 archivos)</summary>

```text
album_familiar.tscn
albumes_de_los_hijos.tscn
baul_de_la_infancia.tscn
boligrafo_conservado.tscn
cafe_de_la_tarde_1.tscn
cafe_de_la_tarde_2.tscn
carta_abierta.tscn
cartas_guardadas.tscn
cesta_tejida.tscn
florero_ceramica_familiar.tscn
gafas_de_lectura.tscn
libros_de_lectura.tscn
libros_del_librero.tscn
marcas_de_crecimiento.tscn
reloj_heredado.tscn
reproductor_familiar_casetes.tscn
tablero_de_postales.tscn
tejido_y_agujas.tscn
titulo_de_galeria.tscn
```

</details>

<details>
<summary>Godot/scripts/ (8 archivos)</summary>

```text
agarre_oso.gd
agarre_oso.gd.uid
camara_seguimiento.gd
camara_seguimiento.gd.uid
caminar.gd
caminar.gd.uid
cuadro.gd
cuadro.gd.uid
```

</details>

### Blender · 676 archivos



<details>
<summary>Blender/ (1 archivos)</summary>

```text
LEEME_original.txt
```

</details>

<details>
<summary>Blender/Movimiento-por-revisar/ (1 archivos)</summary>

```text
nino.blend
```

</details>

<details>
<summary>Blender/Proyectos/ (2 archivos)</summary>

```text
mi_nuevo_proyecto.blend
suelo_esfera.blend
```

</details>

<details>
<summary>Blender/Prueba-Tripo/Abuelita/ (4 archivos)</summary>

```text
Abuelita.blend
Abuelita.glb
Abuelita_animada_Godot.glb
tripo_convert_722d97c2-8f4b-447b-8bf9-89f36bde9e66.zip
```

</details>

<details>
<summary>Blender/Prueba-Tripo/Abuelito/ (3 archivos)</summary>

```text
Abuelito.blend
Abuelito.glb
tripo_convert_22d60b59-21be-4031-8d98-8165d649db82.zip
```

</details>

<details>
<summary>Blender/Prueba-Tripo/EstudiantePuce/ (3 archivos)</summary>

```text
EstudiantePuceV1.blend
EstudiantePuceV1.glb
tripo_convert_1a61ed59-8df4-4f04-97dd-ba6993c13b09.zip
```

</details>

<details>
<summary>Blender/Prueba-Tripo/clase/ (1 archivos)</summary>

```text
Abuelitaclase.glb
```

</details>

<details>
<summary>Blender/Recursos/DisenioCasa/ (4 archivos)</summary>

```text
Casa_y_patio_base.blend
Recuerdos_Godot.glb
sala_recuerdos_patio_ampliada_v2.blend
sala_recuerdos_patio_ampliada_v2.glb
```

</details>

<details>
<summary>Blender/Recursos/Imagenes de los recursos/ (5 archivos)</summary>

```text
Gemini_Generated_Image_2klfob2klfob2klf.jpg
Gemini_Generated_Image_3794fi3794fi3794.jpg
Gemini_Generated_Image_73ka7173ka7173ka.jpg
Gemini_Generated_Image_8fp3cx8fp3cx8fp3.jpg
Gemini_Generated_Image_8tscdy8tscdy8tsc.jpg
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/ (2 archivos)</summary>

```text
Continuar_escenario.txt
Fuentes_y_licencias.txt
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Arboles/tree_small_02/ (2 archivos)</summary>

```text
fuente_descarga.json
tree_small_02_1k.blend
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Arboles/tree_small_02/textures/ (10 archivos)</summary>

```text
tree_small_02_branch_diff_1k.png
tree_small_02_branch_nor_gl_1k.png
tree_small_02_branch_rough_1k.png
tree_small_02_diff_1k.jpg
tree_small_02_leaves_alpha_1k.png
tree_small_02_leaves_diff_1k.png
tree_small_02_leaves_nor_gl_1k.png
tree_small_02_leaves_rough_1k.png
tree_small_02_nor_gl_1k.exr
tree_small_02_rough_1k.exr
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Bicicletas_y_juguetes/ (3 archivos)</summary>

```text
Bicicleta_PolyByGoogle.glb
Carrito_Khronos.glb
Triciclo_PolyByGoogle.glb
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Dibujos_infantiles/ (3 archivos)</summary>

```text
Dibujo_casa.png
Dibujo_familia.png
Prompts.txt
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/cassette_player/ (2 archivos)</summary>

```text
cassette_player_1k.blend
fuente_descarga.json
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/cassette_player/textures/ (9 archivos)</summary>

```text
cassette_player_body_diff_1k.png
cassette_player_body_metallic_1k.png
cassette_player_body_nor_gl_1k.png
cassette_player_body_opacity_1k.png
cassette_player_body_roughness_1k.png
cassette_player_tape_metallic_1k.png
cassette_player_tape_nor_gl_1k.png
cassette_player_tape_orangeblue_diff_1k.png
cassette_player_tape_roughness_1k.png
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/ceramic_vase_01/ (2 archivos)</summary>

```text
ceramic_vase_01_1k.blend
fuente_descarga.json
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/ceramic_vase_01/textures/ (4 archivos)</summary>

```text
ceramic_vase_01_diff_1k.jpg
ceramic_vase_01_metal_1k.exr
ceramic_vase_01_nor_gl_1k.exr
ceramic_vase_01_rough_1k.jpg
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/hanging_picture_frame_02/ (2 archivos)</summary>

```text
fuente_descarga.json
hanging_picture_frame_02_1k.blend
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/hanging_picture_frame_02/textures/ (7 archivos)</summary>

```text
hanging_picture_frame_02_artwork_diff_1k.png
hanging_picture_frame_02_artwork_nor_gl_1k.png
hanging_picture_frame_02_artwork_roughness_1k.png
hanging_picture_frame_02_diff_1k.jpg
hanging_picture_frame_02_metallic_1k.exr
hanging_picture_frame_02_nor_gl_1k.exr
hanging_picture_frame_02_roughness_1k.jpg
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/standing_picture_frame_02/ (2 archivos)</summary>

```text
fuente_descarga.json
standing_picture_frame_02_1k.blend
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/standing_picture_frame_02/textures/ (6 archivos)</summary>

```text
standing_picture_frame_02_artwork_diff_1k.png
standing_picture_frame_02_artwork_rough_1k.png
standing_picture_frame_02_diff_1k.jpg
standing_picture_frame_02_metal_1k.exr
standing_picture_frame_02_nor_gl_1k.exr
standing_picture_frame_02_rough_1k.jpg
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/wicker_basket_01/ (2 archivos)</summary>

```text
fuente_descarga.json
wicker_basket_01_1k.blend
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Objetos_domesticos/wicker_basket_01/textures/ (3 archivos)</summary>

```text
wicker_basket_01_diff_1k.jpg
wicker_basket_01_nor_gl_1k.exr
wicker_basket_01_rough_1k.exr
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Plantas_y_macetas/potted_plant_02/ (2 archivos)</summary>

```text
fuente_descarga.json
potted_plant_02_1k.blend
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Plantas_y_macetas/potted_plant_02/textures/ (7 archivos)</summary>

```text
potted_plant_02_leaves_alpha_1k.png
potted_plant_02_leaves_diff_1k.png
potted_plant_02_leaves_nor_gl_1k.png
potted_plant_02_leaves_rough_1k.png
potted_plant_02_pot_diff_1k.png
potted_plant_02_pot_nor_gl_1k.png
potted_plant_02_pot_rough_1k.png
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Plantas_y_macetas/potted_plant_04/ (2 archivos)</summary>

```text
fuente_descarga.json
potted_plant_04_1k.blend
```

</details>

<details>
<summary>Blender/Recursos/Modelos_3D_Ambientacion/Plantas_y_macetas/potted_plant_04/textures/ (3 archivos)</summary>

```text
potted_plant_04_diff_1k.jpg
potted_plant_04_nor_gl_1k.exr
potted_plant_04_rough_1k.exr
```

</details>

<details>
<summary>Blender/Recursos/casita/ (1 archivos)</summary>

```text
sala_recuerdos_patio_ampliada_v2.glb
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Furniture Pack - March 2019/ (2 archivos)</summary>

```text
License.txt
Preview.png
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Furniture Pack - March 2019/Blends/ (20 archivos)</summary>

```text
BedDouble.blend
BedTwin.blend
Bookcase.blend
Bookcase_Books.blend
Chair.blend
Closet.blend
Desk.blend
Door1.blend
Door2.blend
Door3.blend
NightStand.blend
OfficeChair.blend
ShortCloset.blend
Sofa.blend
Sofa2.blend
Sofa3.blend
Sofa_individual.blend
Stool.blend
Table.blend
Table2.blend
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Furniture Pack - March 2019/FBX/ (20 archivos)</summary>

```text
BedDouble.fbx
BedTwin.fbx
Bookcase.fbx
Bookcase_Books.fbx
Chair.fbx
Closet.fbx
Desk.fbx
Door1.fbx
Door2.fbx
Door3.fbx
NightStand.fbx
OfficeChair.fbx
ShortCloset.fbx
Sofa.fbx
Sofa2.fbx
Sofa3.fbx
Sofa_individual.fbx
Stool.fbx
Table.fbx
Table2.fbx
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Furniture Pack - March 2019/OBJ/ (40 archivos)</summary>

```text
BedDouble.mtl
BedDouble.obj
BedTwin.mtl
BedTwin.obj
Bookcase.mtl
Bookcase.obj
Bookcase_Books.mtl
Bookcase_Books.obj
Chair.mtl
Chair.obj
Closet.mtl
Closet.obj
Desk.mtl
Desk.obj
Door1.mtl
Door1.obj
Door2.mtl
Door2.obj
Door3.mtl
Door3.obj
NightStand.mtl
NightStand.obj
OfficeChair.mtl
OfficeChair.obj
ShortCloset.mtl
ShortCloset.obj
Sofa.mtl
Sofa.obj
Sofa2.mtl
Sofa2.obj
Sofa3.mtl
Sofa3.obj
Sofa_individual.mtl
Sofa_individual.obj
Stool.mtl
Stool.obj
Table.mtl
Table.obj
Table2.mtl
Table2.obj
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Ultimate House Interior Pack - June 2020/ (2 archivos)</summary>

```text
License.txt
Preview.jpg
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Ultimate House Interior Pack - June 2020/Blends/ (123 archivos)</summary>

```text
Bathroom_Bathtub.blend
Bathroom_Mirror1.blend
Bathroom_Mirror2.blend
Bathroom_Shower1.blend
Bathroom_Sink.blend
Bathroom_Toilet.blend
Bathroom_Toilet2.blend
Bathroom_ToiletPaper.blend
Bathroom_ToiletPaperPile.blend
Bathroom_Towel.blend
Bathroom_WashingMachine.blend
Bed_Bunk.blend
Bed_King.blend
Bed_Single.blend
Bookshelf.blend
Carpet_1.blend
Carpet_2.blend
Carpet_Round.blend
Chair_1.blend
Chair_2.blend
Chair_3.blend
Chair_4.blend
Column_Round1.blend
Column_Round2.blend
Column_Round3.blend
Column_SquareBig.blend
Column_SquareSmall.blend
Couch_L.blend
Couch_Large1.blend
Couch_Large2.blend
Couch_Large3.blend
Couch_Medium1.blend
Couch_Medium2.blend
Couch_Small1.blend
Couch_Small2.blend
Curtains_Double.blend
Curtains_Single.blend
Door_1.blend
Door_2.blend
Door_3.blend
Door_4.blend
Door_5.blend
Door_6.blend
Door_7.blend
Door_8.blend
Door_9.blend
Door_Double.blend
Drawer_1.blend
Drawer_2.blend
Drawer_3.blend
Drawer_4.blend
Drawer_5.blend
Fireplace.blend
Fork.blend
Houseplant_1.blend
Houseplant_2.blend
Houseplant_3.blend
Houseplant_4.blend
Houseplant_5.blend
Houseplant_6.blend
Houseplant_7.blend
Houseplant_8.blend
Kitchen_1Drawers.blend
Kitchen_2Drawers.blend
Kitchen_3Drawers.blend
Kitchen_Cabinet1.blend
Kitchen_Cabinet2.blend
Kitchen_CabinetSmall.blend
Kitchen_Fridge.blend
Kitchen_Oven.blend
Kitchen_Oven_Large.blend
Kitchen_Sink.blend
Knife.blend
Light_Ceiling1.blend
Light_Ceiling2.blend
Light_Ceiling3.blend
Light_Ceiling4.blend
Light_Ceiling5.blend
Light_Ceiling6.blend
Light_CeilingSingle.blend
Light_Chandelier.blend
Light_Cube.blend
Light_Cube2.blend
Light_Desk.blend
Light_Floor1.blend
Light_Floor2.blend
Light_Floor3.blend
Light_Floor4.blend
Light_Icosahedron.blend
Light_Icosahedron2.blend
Light_Small.blend
Light_Stand1.blend
Light_Stand2.blend
NightStand_1.blend
NightStand_2.blend
NightStand_3.blend
Plate_1.blend
Plate_2.blend
Plate_3.blend
Shelf_1.blend
Shelf_2.blend
Shelf_Large.blend
Shelf_Small1.blend
Shelf_Small2.blend
Shelf_Small3.blend
Spoon.blend
Stool.blend
Table_RoundLarge.blend
Table_RoundSmall.blend
Table_RoundSmall2.blend
Trashcan_Cylindric.blend
Trashcan_Green.blend
Trashcan_Large.blend
Trashcan_Small1.blend
Trashcan_Small2.blend
Window_Large1.blend
Window_Large2.blend
Window_Round1.blend
Window_Round2.blend
Window_Round3.blend
Window_Small1.blend
Window_Small2.blend
Window_Small3.blend
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Ultimate House Interior Pack - June 2020/FBX/ (123 archivos)</summary>

```text
Bathroom_Bathtub.fbx
Bathroom_Mirror1.fbx
Bathroom_Mirror2.fbx
Bathroom_Shower1.fbx
Bathroom_Sink.fbx
Bathroom_Toilet.fbx
Bathroom_Toilet2.fbx
Bathroom_ToiletPaper.fbx
Bathroom_ToiletPaperPile.fbx
Bathroom_Towel.fbx
Bathroom_WashingMachine.fbx
Bed_Bunk.fbx
Bed_King.fbx
Bed_Single.fbx
Bookshelf.fbx
Carpet_1.fbx
Carpet_2.fbx
Carpet_Round.fbx
Chair_1.fbx
Chair_2.fbx
Chair_3.fbx
Chair_4.fbx
Column_Round1.fbx
Column_Round2.fbx
Column_Round3.fbx
Column_SquareBig.fbx
Column_SquareSmall.fbx
Couch_L.fbx
Couch_Large1.fbx
Couch_Large2.fbx
Couch_Large3.fbx
Couch_Medium1.fbx
Couch_Medium2.fbx
Couch_Small1.fbx
Couch_Small2.fbx
Curtains_Double.fbx
Curtains_Single.fbx
Door_1.fbx
Door_2.fbx
Door_3.fbx
Door_4.fbx
Door_5.fbx
Door_6.fbx
Door_7.fbx
Door_8.fbx
Door_9.fbx
Door_Double.fbx
Drawer_1.fbx
Drawer_2.fbx
Drawer_3.fbx
Drawer_4.fbx
Drawer_5.fbx
Fireplace.fbx
Fork.fbx
Houseplant_1.fbx
Houseplant_2.fbx
Houseplant_3.fbx
Houseplant_4.fbx
Houseplant_5.fbx
Houseplant_6.fbx
Houseplant_7.fbx
Houseplant_8.fbx
Kitchen_1Drawers.fbx
Kitchen_2Drawers.fbx
Kitchen_3Drawers.fbx
Kitchen_Cabinet1.fbx
Kitchen_Cabinet2.fbx
Kitchen_CabinetSmall.fbx
Kitchen_Fridge.fbx
Kitchen_Oven.fbx
Kitchen_Oven_Large.fbx
Kitchen_Sink.fbx
Knife.fbx
Light_Ceiling1.fbx
Light_Ceiling2.fbx
Light_Ceiling3.fbx
Light_Ceiling4.fbx
Light_Ceiling5.fbx
Light_Ceiling6.fbx
Light_CeilingSingle.fbx
Light_Chandelier.fbx
Light_Cube.fbx
Light_Cube2.fbx
Light_Desk.fbx
Light_Floor1.fbx
Light_Floor2.fbx
Light_Floor3.fbx
Light_Floor4.fbx
Light_Icosahedron.fbx
Light_Icosahedron2.fbx
Light_Small.fbx
Light_Stand1.fbx
Light_Stand2.fbx
NightStand_1.fbx
NightStand_2.fbx
NightStand_3.fbx
Plate_1.fbx
Plate_2.fbx
Plate_3.fbx
Shelf_1.fbx
Shelf_2.fbx
Shelf_Large.fbx
Shelf_Small1.fbx
Shelf_Small2.fbx
Shelf_Small3.fbx
Spoon.fbx
Stool.fbx
Table_RoundLarge.fbx
Table_RoundSmall.fbx
Table_RoundSmall2.fbx
Trashcan_Cylindric.fbx
Trashcan_Green.fbx
Trashcan_Large.fbx
Trashcan_Small1.fbx
Trashcan_Small2.fbx
Window_Large1.fbx
Window_Large2.fbx
Window_Round1.fbx
Window_Round2.fbx
Window_Round3.fbx
Window_Small1.fbx
Window_Small2.fbx
Window_Small3.fbx
```

</details>

<details>
<summary>Blender/Recursos/recursos descargados/Ultimate House Interior Pack - June 2020/OBJ/ (246 archivos)</summary>

```text
Bathroom_Bathtub.mtl
Bathroom_Bathtub.obj
Bathroom_Mirror1.mtl
Bathroom_Mirror1.obj
Bathroom_Mirror2.mtl
Bathroom_Mirror2.obj
Bathroom_Shower1.mtl
Bathroom_Shower1.obj
Bathroom_Sink.mtl
Bathroom_Sink.obj
Bathroom_Toilet.mtl
Bathroom_Toilet.obj
Bathroom_Toilet2.mtl
Bathroom_Toilet2.obj
Bathroom_ToiletPaper.mtl
Bathroom_ToiletPaper.obj
Bathroom_ToiletPaperPile.mtl
Bathroom_ToiletPaperPile.obj
Bathroom_Towel.mtl
Bathroom_Towel.obj
Bathroom_WashingMachine.mtl
Bathroom_WashingMachine.obj
Bed_Bunk.mtl
Bed_Bunk.obj
Bed_King.mtl
Bed_King.obj
Bed_Single.mtl
Bed_Single.obj
Bookshelf.mtl
Bookshelf.obj
Carpet_1.mtl
Carpet_1.obj
Carpet_2.mtl
Carpet_2.obj
Carpet_Round.mtl
Carpet_Round.obj
Chair_1.mtl
Chair_1.obj
Chair_2.mtl
Chair_2.obj
Chair_3.mtl
Chair_3.obj
Chair_4.mtl
Chair_4.obj
Column_Round1.mtl
Column_Round1.obj
Column_Round2.mtl
Column_Round2.obj
Column_Round3.mtl
Column_Round3.obj
Column_SquareBig.mtl
Column_SquareBig.obj
Column_SquareSmall.mtl
Column_SquareSmall.obj
Couch_L.mtl
Couch_L.obj
Couch_Large1.mtl
Couch_Large1.obj
Couch_Large2.mtl
Couch_Large2.obj
Couch_Large3.mtl
Couch_Large3.obj
Couch_Medium1.mtl
Couch_Medium1.obj
Couch_Medium2.mtl
Couch_Medium2.obj
Couch_Small1.mtl
Couch_Small1.obj
Couch_Small2.mtl
Couch_Small2.obj
Curtains_Double.mtl
Curtains_Double.obj
Curtains_Single.mtl
Curtains_Single.obj
Door_1.mtl
Door_1.obj
Door_2.mtl
Door_2.obj
Door_3.mtl
Door_3.obj
Door_4.mtl
Door_4.obj
Door_5.mtl
Door_5.obj
Door_6.mtl
Door_6.obj
Door_7.mtl
Door_7.obj
Door_8.mtl
Door_8.obj
Door_9.mtl
Door_9.obj
Door_Double.mtl
Door_Double.obj
Drawer_1.mtl
Drawer_1.obj
Drawer_2.mtl
Drawer_2.obj
Drawer_3.mtl
Drawer_3.obj
Drawer_4.mtl
Drawer_4.obj
Drawer_5.mtl
Drawer_5.obj
Fireplace.mtl
Fireplace.obj
Fork.mtl
Fork.obj
Houseplant_1.mtl
Houseplant_1.obj
Houseplant_2.mtl
Houseplant_2.obj
Houseplant_3.mtl
Houseplant_3.obj
Houseplant_4.mtl
Houseplant_4.obj
Houseplant_5.mtl
Houseplant_5.obj
Houseplant_6.mtl
Houseplant_6.obj
Houseplant_7.mtl
Houseplant_7.obj
Houseplant_8.mtl
Houseplant_8.obj
Kitchen_1Drawers.mtl
Kitchen_1Drawers.obj
Kitchen_2Drawers.mtl
Kitchen_2Drawers.obj
Kitchen_3Drawers.mtl
Kitchen_3Drawers.obj
Kitchen_Cabinet1.mtl
Kitchen_Cabinet1.obj
Kitchen_Cabinet2.mtl
Kitchen_Cabinet2.obj
Kitchen_CabinetSmall.mtl
Kitchen_CabinetSmall.obj
Kitchen_Fridge.mtl
Kitchen_Fridge.obj
Kitchen_Oven.mtl
Kitchen_Oven.obj
Kitchen_Oven_Large.mtl
Kitchen_Oven_Large.obj
Kitchen_Sink.mtl
Kitchen_Sink.obj
Knife.mtl
Knife.obj
Light_Ceiling1.mtl
Light_Ceiling1.obj
Light_Ceiling2.mtl
Light_Ceiling2.obj
Light_Ceiling3.mtl
Light_Ceiling3.obj
Light_Ceiling4.mtl
Light_Ceiling4.obj
Light_Ceiling5.mtl
Light_Ceiling5.obj
Light_Ceiling6.mtl
Light_Ceiling6.obj
Light_CeilingSingle.mtl
Light_CeilingSingle.obj
Light_Chandelier.mtl
Light_Chandelier.obj
Light_Cube.mtl
Light_Cube.obj
Light_Cube2.mtl
Light_Cube2.obj
Light_Desk.mtl
Light_Desk.obj
Light_Floor1.mtl
Light_Floor1.obj
Light_Floor2.mtl
Light_Floor2.obj
Light_Floor3.mtl
Light_Floor3.obj
Light_Floor4.mtl
Light_Floor4.obj
Light_Icosahedron.mtl
Light_Icosahedron.obj
Light_Icosahedron2.mtl
Light_Icosahedron2.obj
Light_Small.mtl
Light_Small.obj
Light_Stand1.mtl
Light_Stand1.obj
Light_Stand2.mtl
Light_Stand2.obj
NightStand_1.mtl
NightStand_1.obj
NightStand_2.mtl
NightStand_2.obj
NightStand_3.mtl
NightStand_3.obj
Plate_1.mtl
Plate_1.obj
Plate_2.mtl
Plate_2.obj
Plate_3.mtl
Plate_3.obj
Shelf_1.mtl
Shelf_1.obj
Shelf_2.mtl
Shelf_2.obj
Shelf_Large.mtl
Shelf_Large.obj
Shelf_Small1.mtl
Shelf_Small1.obj
Shelf_Small2.mtl
Shelf_Small2.obj
Shelf_Small3.mtl
Shelf_Small3.obj
Spoon.mtl
Spoon.obj
Stool.mtl
Stool.obj
Table_RoundLarge.mtl
Table_RoundLarge.obj
Table_RoundSmall.mtl
Table_RoundSmall.obj
Table_RoundSmall2.mtl
Table_RoundSmall2.obj
Trashcan_Cylindric.mtl
Trashcan_Cylindric.obj
Trashcan_Green.mtl
Trashcan_Green.obj
Trashcan_Large.mtl
Trashcan_Large.obj
Trashcan_Small1.mtl
Trashcan_Small1.obj
Trashcan_Small2.mtl
Trashcan_Small2.obj
Window_Large1.mtl
Window_Large1.obj
Window_Large2.mtl
Window_Large2.obj
Window_Round1.mtl
Window_Round1.obj
Window_Round2.mtl
Window_Round2.obj
Window_Round3.mtl
Window_Round3.obj
Window_Small1.mtl
Window_Small1.obj
Window_Small2.mtl
Window_Small2.obj
Window_Small3.mtl
Window_Small3.obj
```

</details>

<details>
<summary>Blender/Referencias_personajes/ (2 archivos)</summary>

```text
Abuelita en pose T con cardigan verde.png
Hombre mayor en pose T.png
```

</details>

### Evidencias · 12 archivos



<details>
<summary>Evidencias/ (3 archivos)</summary>

```text
Evidencia_Recuerdos.mp4
Informe_Recuerdos.docx
Informe_Recuerdos.pdf
```

</details>

<details>
<summary>Evidencias/Capturas/ (9 archivos)</summary>

```text
01_Colision.png
02_Anclaje.png
03_Oso_disponible.png
04_Oso_recogido.png
05_Objeto_cercano.png
06_Florero_en_depuracion.jpg
07_Camara_inicio.png
08_Camara_caminando.png
09_Camara_girada.png
```

</details>

**Archivo histórico local.** En el espacio de trabajo original, `Respaldos/` conserva `TrabajoClase_antes_de_separar_20261120_190356.zip`, `Antes_de_colisiones_Godot_20261120_191025.zip`, `Antes_camara_20261121_065858.zip` y copias automáticas `.blend1`. `Entrega_Recuerdos/` conserva la práctica presentada, su borrador y un ZIP anterior. La copia para el equipo reúne las fuentes de trabajo y la evidencia final. La caché de importación y los respaldos históricos quedan en el equipo de origen.

