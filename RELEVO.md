# Recuerdos · Relevo de Astra a Sol y coordinación con Opus

**Objetivo de esta etapa.** Dejar una versión estable y compartible del juego de Godot 4.7.2. Sol releva a Astra en la coordinación técnica. Opus continúa con audio y accesibilidad. La prioridad es pulir el recorrido existente. El informe, el video, la historia y las nuevas mecánicas quedan fuera de esta etapa.

## Estado actual de la integración

Trabajar desde `~/Recuerdos-Integracion-01` en `integracion/recuerdos-01`. Ya se integró `ef11541` en `2f03175`, se conservó la revisión de Sol en `a2b0456` y se ajustaron la guía, los nombres y el cierre en `f1b9b22`. El árbol local de main conserva cambios sin confirmar. No duplicar los cambios de Sol al actualizar main.

La tercera ronda de Opus (`8719887`) ya se integró en `988a25e`. El siguiente bloque de Opus se desarrolla en `opus/estabilizacion-final`. Revisar su entrega desde `8719887` cuando se confirme el SHA. No generar ZIP. La publicación sigue pendiente de indicación de Axel. Las instrucciones iniciales de creación de ramas ya se completaron.

## Mensaje para Sol

> Soy Axel. Retoma el rol de Astra como Sol en Recuerdos. En mi Mac abre ~/trabajo-clase y lee RELEVO.md, AGENTS.md, GUIA_EQUIPO.md, ESTADO_PROYECTO.md y MAPA_TECNICO.md. Comprueba primero las ramas y los cambios sin guardar. Usa Graphify para localizar el código y comprueba las referencias en los scripts actuales. Consulta el estado actual en ~/Recuerdos-Integracion-01/RELEVO.md y continúa en esa carpeta. Respeta el trabajo local y la carpeta de Opus. Si Opus sigue trabajando, avanza solo en tareas independientes. Cuando te pase su entrega, comprueba el commit exacto y sigue la fase conjunta en una copia aislada. No publiques sin mi indicación. Al terminar cada bloque, registra evidencia, pendientes y siguiente paso para quien te releve. Respóndeme en español.

## Mensaje para Opus

> Opus 5.3, sigue en ~/Recuerdos-Opus, rama opus/audio-accesibilidad. Sol releva a Astra. Lee el plan compartido en ~/trabajo-clase/RELEVO.md sin cambiar de rama. Revisa tu estado actual y continúa O1 a O3 desde el primer punto pendiente. Conserva tus cambios en curso. Usa perfiles aislados y documenta tus pruebas en pruebas/opus/LEEME.md. No edites la carpeta de Sol. Entrega el SHA final, estado de Git, resultados y pendientes con la plantilla del plan. Haz commits locales de lo tuyo y avisa cuando la rama esté lista para integrar. Sin merge, rebase ni push.

## Punto de partida verificable

Estos datos corresponden al relevo inicial. Si Git ha avanzado, manda el estado real. En otra máquina las ramas locales solo estarán disponibles tras compartirlas.

| Ubicación en este Mac | Referencia al preparar el plan | Qué contiene |
| --- | --- | --- |
| GitHub, AxelJhostin/Recuerdos | main en `bf16974`, también base común | El recorrido se bloqueó en la puerta. Los fallos posteriores pueden derivarse de ese bloqueo. |
| `~/trabajo-clase` | main hasta `4fde350`, antes de este plan | `842329b` puerta, cámara y dedos · `8ab5e64` recorrido · `f4aceca` agarre y selección · `176c59f` paisaje · `4fde350` instalación y ZIP |
| `~/Recuerdos-Opus` | opus/audio-accesibilidad hasta `3e04700` | Cinco commits sobre grabación con radio, cierre, archivos, foco y pruebas. Hay ediciones posteriores y pruebas nuevas sin confirmar. Esperar el SHA de entrega. |
| Escritorio | `Recuerdos-176c59f.zip` | Referencia jugable anterior a la integración. Pasó ambos recorridos en macOS. No contiene los cambios de Opus ni la revisión posterior de importación. |

**Preservar en main.** Ya estaban eliminadas tres fuentes en Fuentes_Blender y había un cambio de orden de la radio en node_3d.tscn. No restaurar, limpiar, guardar en stash ni incluir esos cambios en commits del equipo. Usar rutas explícitas al preparar commits. No copiar perfiles, fotos ni voces reales.

### Comprobación al empezar o cambiar de asistente

```bash
cd ~/trabajo-clase
git worktree list
git status -sb
git -C ~/Recuerdos-Opus status -sb
git ls-remote origin refs/heads/main
git log --oneline --left-right main...opus/audio-accesibilidad
git diff --name-only main...opus/audio-accesibilidad
git diff --name-only opus/audio-accesibilidad...main
```

Comprobar también archivos nuevos y cambios sin commit en cada carpeta. Los puntos de partida de Graphify son `agarre_oso._resaltar`, `camara_seguimiento.gd`, `menu_pausa._confirmar`, `voz_cuadro.guardar_toma` y `descripcion_cuadro.mostrar`. Consultar [la guía](GUIA_EQUIPO.md) si falta la herramienta. El grafo puede ir por detrás de Git.

## Trabajo en paralelo

| Responsable | Archivos que puede modificar | Coordinación necesaria |
| --- | --- | --- |
| Sol | Movimiento, puerta, cámara, agarre, pose, escenario, paisaje, pruebas/codex, empaquetado y documentación general | Si falla una indicación, aislar si el objeto elegido es incorrecto o si falla el texto. Pasar el segundo caso a Opus. |
| Opus | Configuración, menús, selección de personaje, guía visual, audio, voz, descripción y pruebas/opus | Si un cambio requiere tocar movimiento, inspección 3D o escenario, comunicar archivo, función y motivo a Sol. |

Para cambios en project.godot, node_3d.tscn, escenas compartidas, acciones de entrada, señales o métodos públicos, acordar un único editor antes de tocar el archivo. Conservar las firmas que usan las pruebas o actualizar los consumidores en la integración. Solo Sol actualiza este plan y regenera Graphify.

### Sol mientras Opus termina

- [x] **S1 · Preparar la comparación.** Verificar el estado anterior, registrar SHA y revisar diferencias nuevas. En una copia limpia de main ejecutar recorrido y selección. Comparar con la referencia de cero fallos. Si nada cambió desde la última prueba documentada, reutilizar sus resultados indicando el SHA.
- [x] **S2 · Revisión visual.** Se completaron los casos con los dos personajes y se corrigió el recorte del marco durante el giro diagonal. Ver el registro de S2 y su comprobación.
- [x] **S3 · Preparar Windows.** Axel confirmó acceso a Windows x64. La lista de comprobaciones distingue la referencia del ZIP anterior de la validación del ZIP integrado. Ambas ejecuciones quedan pendientes.

### Opus en su rama

- [ ] **O1 · Audio y cierre.** Repetir narración con R, cambiar de cuadro, devolverlo, pausar, activar radio y grabar. Confirmar que solo suena la voz elegida, que el fondo vuelve al nivel correcto y que los volúmenes persisten. Comparar salida por menú, X y fin del guion con registro detallado. En el recorrido anterior quedaron ocho instancias y tres recursos al finalizar. Distinguir un fallo del juego de uno del guion.
- [ ] **O2 · Datos y recuperación.** Verificar los ocho cuadros, reinicio, cancelación, silencio, reemplazo, borrado y errores de lectura o escritura. Una operación fallida debe conservar los datos anteriores. Probar permiso de micrófono denegado y voz autorizada si hay dispositivo disponible. Separar los resultados simulados.
- [ ] **O3 · Accesibilidad.** Probar Tab, flechas, Intro, K, Esc y ratón en inicio, pausa, ajustes y cuadros. Revisar foco, contraste, texto grande, pictogramas y avisos sin sonido en 800 × 450, 1440 × 810 y maximizada. Comprobar una sola respuesta sonora por acción. Revisar archivos nuevos y sus UID, documentar resultados y entregar SHA.

## Integración a cargo de Sol

1. **Recibir la entrega.** Comparar el SHA informado con la punta de Opus y revisar su estado. Si faltan cambios del bloque, mantenerlo abierto. Actualizar las referencias con `git fetch origin` y comprobar si llegaron cambios de las compañeras. No sobrescribirlos.
2. **Aislar la unión.** Desde la raíz de main, crear una rama y carpeta nuevas con `git worktree add -b integracion/recuerdos-01 ../Recuerdos-Integracion-01 main`. Si ya existen, revisar si corresponden a esta tarea antes de continuar. Dentro de la carpeta nueva, ejecutar `git lfs pull` y `git lfs fsck`. Incorporar origin/main si avanzó, revisar el resultado y fusionar el SHA entregado por Opus. Resolver diferencias por función y revisar el diff resultante. Ante una duda de comportamiento, consultar al responsable.
3. **Probar sin datos personales.** Usar una copia temporal de la integración sin .git, .godot ni Fuentes_Blender. Solo en esa copia, cambiar config/name a un nombre único que incluya `RecuerdosPruebasOpus` y poner driver/enable_input=false para pruebas simuladas. Importar desde cero. En este Mac, si falta el comando godot, usar `~/Downloads/Godot.app/Contents/MacOS/Godot`.

```bash
# Desde la copia temporal con el perfil de prueba
godot --headless --import
godot --headless --max-fps 60 --script res://pruebas/codex/recorrido.gd
godot --headless --max-fps 60 --script res://pruebas/codex/seleccion.gd
godot --resolution 1440x810 --script res://pruebas/codex/paisaje.gd
```

4. **Validar el conjunto.** Ejecutar las pruebas de Opus según `pruebas/opus/LEEME.md` de la rama integrada, con perfiles nuevos donde corresponda. Exigir cero fallos de recorrido y selección con ambos personajes. Verificar en ventana que el contorno, el aviso y E coinciden al alternar con Tab. Abrir K durante una narración, cerrar con Esc, devolver el cuadro, sentarse y volver al menú. Revisar los registros de cierre por separado. La prueba de paisaje compara geometría y llamadas de dibujo, no permite calcular FPS.
5. **Preparar la entrega.** Revisar el diff contra origin/main y actualizar README, mapa, estado y este plan. Regenerar Graphify con `python3 herramientas/actualizar_indice_godot.py` con graphifyy instalado y revisar HTML, JSON e informe. Confirmar los cambios antes de ejecutar `python3 herramientas/empaquetar_juego.py`, que usa HEAD. Sacar el ZIP del repositorio. El ZIP automático de GitHub contenía punteros LFS.
6. **Repetir desde el ZIP.** Extraer en otra carpeta, usar un perfil nuevo, importar project.godot y pulsar F5. Probar ambos personajes, puerta, foto, texto, voz y reinicio. En Windows seguir la lista de Opus, incluidos archivos con ñ, cancelación del selector y nombres inválidos. Registrar sistema, SHA, resultado y cualquier prueba pendiente. El ZIP jugable excluye los guiones de prueba.
7. **Publicar cuando Axel lo indique.** Revisar el remoto de nuevo. Si avanzó, integrar y repetir las pruebas afectadas. Publicar únicamente la revisión verificada, sin forzar. Confirmar el SHA remoto, coordinar la actualización de main local sin tocar los cambios ajenos y comunicar al equipo qué ZIP corresponde a esa revisión.

## Registro para el siguiente relevo

Marcar una tarea solo con evidencia. Si una prueba depende de un equipo o persona que falta, dejarla pendiente. La comprensión de la interfaz por jugadores requiere validación humana. No darla por aprobada a partir de capturas o pruebas automáticas.

```text
Responsable y tarea
Rama y SHA probado
Cambios locales que deben conservarse
Pruebas realizadas, sistema, resolución y resultado
Fallos reproducibles y archivos relacionados
Pendiente, responsable y próximo paso concreto
```

**Último relevo de Astra.** Plan preparado. Sol empieza en S1. Opus continúa su bloque y comunica el SHA final. La integración, la publicación y el ZIP conjunto siguen pendientes.

### Sol · S1 verificada el 27 de diciembre de 2026

- **Git.** Se probó `main` en `36d634ec380f08db0f72c3cce4830947b9b2652f`. `origin/main` seguía en `bf16974`, seis commits por detrás. Se preservaron las tres eliminaciones en `Fuentes_Blender/` y el cambio local en el orden de la declaración de la radio en `node_3d.tscn`. La rama de Opus estaba limpia en `ef11541c5626882fe765b02e8172df6461a191f0`, con cuatro commits posteriores a `3e04700` sobre mezcla, foco, avisos y pruebas. Falta que Opus confirme su SHA de entrega.
- **Entorno.** macOS 27.2.1 en Apple M4, Godot 4.7.2 sin ventana, perfil temporal de Sol y micrófono desactivado. La copia salió del commit, se importó desde cero y se verificaron los 162 recursos Git LFS del juego. Se usaron los guiones del repositorio con `--headless --max-fps 60 --verbose`.
- **Resultado.** `recorrido.gd` y `seleccion.gd` terminaron con código 0 y cero fallos, igual que la referencia. En el recorrido, ninguno de los personajes quedó fuera de encuadre y la cámara se desplazó como máximo 20,9 cm por paso. La selección comprobó el contorno, el aviso y la acción de E en las tres mesas, además de 31 objetos transportables por personaje.
- **Cierre.** `recorrido.gd` reprodujo el aviso de ocho instancias de ObjectDB y tres recursos de audio pendientes. `seleccion.gd` cerró sin avisos. Opus tiene en O1 la comparación con la salida desde el menú.
- **Siguiente paso de Sol.** S2, revisión en ventana de la maceta y el recuerdo fino en la mano, el giro de la foto junto a la pared, la puerta en ambos sentidos y la vista al sentarse con los dos personajes.

### Sol · S2 revisada el 27 de diciembre de 2026

Revisión con Abuelita y Abuelito en una copia aislada de `main` en `36d634e`, macOS 27.2.1, Godot 4.7.2, Forward+ con Metal y ventana de 1440 × 810. Se usaron los controles del juego desde un guion temporal y primeros planos de diagnóstico para la mano.

- **Agarre.** Ambos recogieron y colocaron la Maceta terraza izquierda y la Carta abierta. La maceta se mantuvo en la mano derecha al caminar y girar, con algunos dedos ocultos por el borde y las hojas. La carta mantuvo el contacto con la mano al correr y girar.
- **Puerta.** Ambos abrieron con G desde el pórtico, entraron a la sala, cerraron y volvieron a abrir desde dentro para salir. La hoja abrió alejándose del personaje y la cámara mantuvo el torso visible durante los cuatro cruces.
- **Asientos.** La cámara pasó a una diagonal frontal en el banco del jardín y en el sofá de la sala. Con ambos personajes volvió al seguimiento trasero al levantarse.
- **Cuadro junto a la pared.** El marco giró en ambas diagonales del lado de la sala y se devolvió con Esc. En esta pasada se reprodujo el recorte con ambos personajes. Al pulsar E frente a «Recuerdo familiar cuadro 01» y mantener ↑ + → hasta el tope con el zoom inicial, la esquina inferior izquierda del marco quedaba fuera de la ventana. Se conservaron las dos capturas del recorte previo a la corrección.

La prueba emitió una advertencia puntual de la cola de trabajos de Jolt al probar los asientos. Ambas comprobaciones de cámara del Abuelito se completaron.

### Sol · Recorte corregido y verificado antes de S3

Se centró el pivote del marco en la cámara de inspección y se conservó el zoom inicial de 65°. [Script de inspección](scripts/inspeccion_cuadro.gd)

En Godot 4.7.2 con Metal, sobre una copia aislada de `36d634e` con el ajuste, ambos personajes reprodujeron el mismo giro con ↑ + → a 1440 × 810 y 800 × 450. El marco se vio completo desde el zoom inicial, conservó su separación respecto al plano original junto a la pared y volvió a su sitio con Esc. La prueba de proyección revisó 25 orientaciones de cada uno de los ocho marcos por personaje en cada resolución y obtuvo cero recortes. El guion de recorrido volvió a terminar con cero fallos.

El siguiente punto del plan es S3, preparación de la validación en Windows.

### Sol · S3 preparada el 27 de diciembre de 2026

Axel confirmó que puede ejecutar las dos pasadas en un equipo Windows x64. Sol prepara el ZIP integrado y le indica el SHA cuando esté validado en la copia de integración. Las comprobaciones de abajo están pendientes de ejecución en Windows.

#### Pasada preliminar con `Recuerdos-176c59f.zip`

El ZIP del Escritorio corresponde a `176c59f84d1ad157ec63743dbf51b9cdcd0a13a1`. Se comprobó su integridad y la presencia de las bibliotecas TerraBrush para Windows x64. Sirve como referencia de partida y se generó antes de `4fde350` (importación limpia), de los cambios de Opus y de la corrección del encuadre de S2.

1. Extraer el ZIP completo en una carpeta nueva. En esa copia, dar a `config/name` en `project.godot` un nombre único como `RecuerdosPruebaWindows-176c59f`. Importar `project.godot` con Godot 4.7.2, esperar a que termine y pulsar F5. Comprobar que abre el menú y que se ven la casa y el paisaje. Si se atasca la importación o aparece un recurso ausente, anotar el primer error y el paso alcanzado.
2. Hacer un recorrido corto con la Abuelita y el Abuelito. Abrir con G y cruzar el pórtico en ambos sentidos, elegir un objeto con Tab y recogerlo con E, sentarse y levantarse con F, inspeccionar y devolver un cuadro, y volver al inicio desde la pausa.
3. En K → Cuadros y K → Sonido, comprobar que se abren los selectores nativos de imagen y canción. Probar cancelación, elegir una imagen y un audio de prueba con `ñ` en el nombre y reiniciar para comprobar la persistencia básica. Registrar estos resultados junto al SHA `176c59f` como referencia para la segunda pasada.

#### Validación con el ZIP integrado

Usar el ZIP preparado por Sol desde el commit integrado. Extraerlo en otra carpeta, usar un nombre de perfil nuevo con el SHA correspondiente y repetir la importación desde cero, el recorrido con ambos personajes y las pruebas de persistencia. Usar imágenes, sonidos y descripciones de prueba.

1. **Recorrido y encuadre.** Comprobar en las mesas de cartas, jardinería y café que Tab cambia a la vez el aviso y el contorno, E recoge el objeto anunciado y Q lo coloca. Junto a «Recuerdo familiar cuadro 01», pulsar E y mantener ↑ + → hasta el tope con el zoom inicial. El marco debe verse entero con ambos personajes y volver a su posición al pulsar Esc. Confirmar la vista al sentarse y el retorno al seguimiento al levantarse.
2. **Selectores nativos.** Preparar una carpeta `Prueba niñez` en Documentos con `foto ñ.png`, `foto.jpg`, `canción.mp3`, `otra.wav` y `falsa.png` (un archivo de texto renombrado). En K → Cuadros → Elegir imagen, el selector debe abrirse por encima del juego. Cancelar con Esc y con la X del selector. La ficha debe conservar la imagen y responder al teclado. Cargar `foto ñ.png` en Recuerdo familiar 1 y comprobar que los otros siete quedan iguales. Probar `falsa.png`. Debe aparecer el aviso y conservarse la última foto válida. En Sonido, elegir el MP3 y después el WAV. Comprobar que cada uno se reproduce y que se indica el formato del elegido.
3. **Persistencia de los recuerdos.** Guardar una descripción, una foto, una canción y ajustes de volumen y texto grande. Reiniciar dos veces y comprobar que se conservan. Mover los originales de prueba a otra carpeta y volver a abrir el juego para comprobar que usa sus copias. Restaurar la imagen y la canción desde sus fichas y comprobar que los archivos fuente siguen en su carpeta. Los errores simulados de lectura y escritura se prueban aparte en la copia de integración con los guiones de Opus.
4. **Voz, radio y cierre.** Abrir dos cuadros con narraciones de prueba diferentes y otro sin narración. Comprobar que R repite la voz del cuadro abierto, que se detiene al devolverlo y que la música y la radio recuperan sus niveles después de la narración. Abrir K durante una voz y volver con Esc. Con micrófono disponible, probar grabación con la radio encendida, preescucha, guardado, cancelación, reemplazo y borrado. Denegar el permiso en una prueba separada y comprobar que se conserva la toma anterior. Reabrir y comprobar voz y volúmenes. Comparar la salida desde el menú con la X del juego y anotar cualquier aviso.
5. **Accesibilidad en ventana.** Recorrer inicio, pausa, ajustes y cuadros con Tab, Mayús + Tab, flechas, Intro, K, Esc y ratón. Revisar el foco visible, el contraste, los pictogramas, el texto grande y los avisos con el sonido silenciado en 800 × 450, 1440 × 810 y maximizada. Volver a activar el sonido y comprobar un solo tono por acción. En maximizada, repetir la apertura y cancelación del selector de archivos.

Para cada pasada, anotar el ZIP y el SHA, la versión y compilación de Windows, la versión de Godot, el renderizador y la resolución. Por cada caso, registrar personaje cuando corresponda, pasos, resultado esperado y observado, y estado (pasa, falla o pendiente). Adjuntar el primer mensaje de error o evidencia de los fallos reproducibles. La validación de Windows para la entrega corresponde al SHA integrado.

### Comprobaciones adicionales de Windows tras la tercera ronda

En una copia y un perfil desechables, con imágenes ficticias, repetir los casos 11 a 13 de [las pruebas de Opus](pruebas/opus/LEEME.md).

- Con el selector de imagen abierto, intentar elegir otra foto desde otra ficha. Debe quedar un solo selector.
- Escribir un texto sin pulsar **Guardar texto**, cerrar el juego con la X y volver a abrirlo. Debe conservarse.
- Reemplazar una foto de prueba y terminar únicamente el proceso de esa copia de prueba desde el Administrador de tareas justo después de confirmar. Al reiniciar debe estar la foto anterior o la nueva. Un marco vacío indica fallo.
