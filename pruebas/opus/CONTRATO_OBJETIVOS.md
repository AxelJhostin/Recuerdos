# Contrato de objetivos, acompañamiento y progreso

Versión 1. Lo mantiene Opus 5.3. La parte que Codex necesita es la sección 1; el resto explica el sistema.

## 1. Lo que conecta Codex

**Estado:** `integracion/recuerdos-01` (`b5f98f0`) ya emite los once eventos y restaura el nivel. En una copia temporal con las dos ramas, `recorrido_real.gd` completa las ocho actividades con ambos personajes. Falta repetirlo cuando la integración sea definitiva.

Una sola llamada, en el momento en que la acción **ya ha ocurrido**:

```gdscript
get_tree().call_group(&"objetivos", &"registrar_evento", &"objeto_recogido", {"nodo": objeto})
```

- Se llama por grupo para que el código de Codex funcione aunque esta rama no esté integrada: si nadie escucha, no pasa nada. Con la rama integrada también vale `Objetivos.registrar_evento(&"objeto_recogido", {"objeto_id": &"osito"})`.
- `nodo` es la raíz del objeto, cuadro o mueble. El gestor obtiene de él el identificador estable. Se puede dar el identificador en su lugar (`objeto_id`, `cuadro_id` o `asiento_id`).
- `personaje` (`&"abuelita"` o `&"abuelito"`) es opcional: si falta, se toma de `Partida`.
- Repetir un evento es inofensivo. Un evento desconocido, un dato que falta o un tipo equivocado se ignoran sin detener el juego.
- No emitir en `_process`: solo al ocurrir la acción.

| Evento | Dato principal | Archivo y función | Momento |
|---|---|---|---|
| `objeto_recogido` | `nodo: objeto` | `agarre_oso.gd`, `_recoger_objeto()` | Al final, junto a `Sonidos.RECOGER` |
| `objeto_colocado` | `nodo: objeto_en_manos` | `agarre_oso.gd`, `_colocar_objeto()` | Tras devolverlo a su padre, **antes** de `objeto_en_manos = null` |
| `objeto_cercano` (nuevo, opcional) | `nodo: area.get_parent()` | `agarre_oso.gd`, `_resaltar()` | Dentro de `if area:`; ya solo se ejecuta al cambiar de objetivo |
| `cuadro_observado` | `nodo: cuadro` | `inspeccion_cuadro.gd`, `comenzar()` | Justo antes de `lectura.mostrar(cuadro)` |
| `cuadro_devuelto` | `nodo: cuadro` | `inspeccion_cuadro.gd`, `terminar()` | **Antes** de `cuadro = null` |
| `radio_encendida` | `nodo: self` | `radio.gd`, `usar()` | En la rama que llama a `_tocar()` |
| `radio_apagada` | `nodo: self` | `radio.gd`, `apagar()` | Al final |
| `personaje_sentado` | `nodo: asiento` | `caminar.gd`, `sentarse()` | Al final |
| `personaje_levantado` | `nodo: asiento_actual` | `caminar.gd`, `levantarse()` | **Antes** de `asiento_actual = null` |
| `entrada_sala` | ninguno | zona nueva | Al entrar el personaje en la sala |
| `entrada_patio` | ninguno | zona nueva | Al entrar el personaje en el patio |

`entrada_sala` y `entrada_patio` necesitan dos `Area3D`, que Codex ya añadió como `EntradaSala` y `EntradaPatio`. Medidas de referencia tomadas en `node_3d.tscn`, en coordenadas globales: el suelo de la sala va de z = −2,2 a 6,3 y la pared del patio termina en z = −2,37. Propuesta, dejando margen con los umbrales:

| Zona | Centro | Tamaño |
|---|---|---|
| Sala | (0, 1.2, 1.8) | (8.6, 2.4, 7.8) |
| Patio | (0, 1.2, −8.6) | (11.8, 2.4, 11.4) |

`collision_layer = 0`, `collision_mask = 8` (capa «Personaje») y:

```gdscript
zona.body_entered.connect(func(cuerpo: Node3D):
	if cuerpo is Jugadora:
		get_tree().call_group(&"objetivos", &"registrar_evento", &"entrada_sala"))
```

`objeto_cercano` solo sirve para cambiar la sugerencia por una frase de proximidad. Para la puerta puede emitirse desde `Umbral.body_entered` con `{"nodo": self}` en `puerta_portico.gd`. Sin este evento todo lo demás funciona.

**Tecla reservada:** `H` (acción `pedir_ayuda`). Está libre en `main` y en `integracion/recuerdos-01` (6144cc1). Codex no debería asignarla a otra cosa.

**Llamadas que se conservan:** `seleccionar(nombre)` y `comenzar()` de la pantalla inicial siguen entrando directamente al nivel, sin preguntas. `comenzar()` continúa el recorrido guardado, con la posición y las puertas que restaura Codex. Una prueba que necesite un nivel intacto debe llamar antes a `Objetivos.iniciar_recorrido()`: es el caso de `pruebas/codex/recorrido.gd`, línea 103, al cambiar de personaje. Si el nivel se abre directamente, sin pasar por el inicio, no hay recorrido activo: no aparece el panel ni se guarda nada.

## 2. Identificadores

**Regla:** nombre del archivo de la escena, sin carpeta ni extensión. No depende del nombre visible, del nombre del nodo ni de su posición en el árbol. `Objetivos.id_de(nodo)` la aplica. Única excepción: el osito, que es un GLB (`Osito_Innerscene.glb`) y se identifica como `osito`.

| Objeto en `node_3d.tscn` | Identificador | Cuenta para |
|---|---|---|
| `Osito_Innerscene` | `osito` | `recoger_osito` |
| `Objetos/Cuadros/Portarretrato fotografia familiar` | `portarretrato_fotografia_familiar` | `observar_foto` |
| `Objetos/Cuadros/Recuerdo familiar cuadro 01` … `05` | `recuerdo_familiar_cuadro_01` … `05` | `observar_foto` |
| `Objetos/Cuadros/Dibujo de los hijos casa` | `dibujo_de_los_hijos_casa` | `observar_foto` |
| `Objetos/Cuadros/Dibujo de los hijos familia` | `dibujo_de_los_hijos_familia` | `observar_foto` |
| `Objetos/Recuerdos/Radio antigua` | `radio_antigua` | `escuchar_radio` |
| `Objetos/Patio/Regadera` | `regadera` | `cuidar_plantas` |
| `Objetos/Plantas/Maceta sala` | `maceta_sala` | `cuidar_plantas` |
| `Objetos/Plantas/Maceta terraza izquierda`, `derecha` | `maceta_terraza_izquierda`, `maceta_terraza_derecha` | `cuidar_plantas` |
| `Objetos/Plantas/Maceta jardin izquierda`, `derecha` | `maceta_jardin_izquierda`, `maceta_jardin_derecha` | `cuidar_plantas` |
| `Objetos/Plantas/Maceta fondo izquierdo`, `derecho` | `maceta_fondo_izquierdo`, `maceta_fondo_derecho` | `cuidar_plantas` |
| `Objetos/Plantas/Suculenta mesa cultivo 1` … `3` | `suculenta_mesa_cultivo_1` … `3` | `cuidar_plantas` |
| `Objetos/Patio/Banco del jardin` | `banco_del_jardin` | `descansar_banco` |
| `CasaYPatio/Fachada` | `fachada_portico` | solo proximidad de `entrar_casa` |

Otros asientos, por si Codex los emite: `sofa_mostaza`, `butaca_de_lectura`, `silla_para_escribir`, `silla_visita_01`, `silla_visita_02`. Se aceptan y no completan nada. Jardineras, enredadera y árbol no se pueden usar con E, por eso no cuentan.

## 3. Eventos que emite Opus

| Evento | Dato | Origen |
|---|---|---|
| `voz_iniciada` | `nodo` del cuadro u objeto | `descripcion_cuadro.gd`, al sonar la narración o repetirla |
| `voz_finalizada` | `nodo` | `descripcion_cuadro.gd`, al terminar por sí sola |
| `descripcion_mostrada` | `nodo` | `descripcion_cuadro.gd`, al aparecer un texto |
| `partida_iniciada` | ninguno | `Objetivos.iniciar_recorrido()` |
| `partida_continuada` | ninguno | `Objetivos.continuar_recorrido()` |

## 4. Actividades

| Orden | Identificador | Nombre | Se completa con |
|---|---|---|---|
| 10 | `entrar_casa` | Entrar en casa | `entrada_sala` |
| 20 | `observar_foto` | Mirar una fotografía | `cuadro_observado`, cualquiera |
| 30 | `escuchar_recuerdo` | Escuchar un recuerdo | `voz_iniciada` o `descripcion_mostrada` |
| 40 | `recoger_osito` | Encontrar el osito | `objeto_recogido` con `osito` |
| 50 | `escuchar_radio` | Escuchar música | `radio_encendida` |
| 60 | `visitar_patio` | Visitar el jardín | `entrada_patio` |
| 70 | `cuidar_plantas` | Acercarse a las plantas | `objeto_recogido` con una planta, maceta o la regadera |
| 80 | `descansar_banco` | Descansar un momento | `personaje_sentado` con `banco_del_jardin` |

El orden es una sugerencia. Una acción hecha antes se reconoce y no se vuelve a pedir.

**Estados:** `pendiente`, `activa`, `completada`, `omitida`. Aparte, `disponible` indica si hoy se puede hacer. Una omitida se retoma al elegirla y también se completa si la acción ocurre.

**`escuchar_recuerdo` sin contenido:** si ningún cuadro ni objeto tiene voz ni texto, no está disponible: no se sugiere, no se cuenta y no impide terminar. No se marca como omitida. Si después se añade una voz o un texto, vuelve a estar pendiente en su orden, sin interrumpir la actividad actual. Si el recorrido ya había terminado, queda en la lista para quien quiera hacerla y no se repite el final.

## 5. Arquitectura

| Pieza | Función |
|---|---|
| `scripts/progreso/gestor_objetivos.gd` | Autoload `Objetivos`. Estados, eventos, ayuda, modalidad y señales. No conoce la interfaz ni el nivel. |
| `scripts/progreso/gestor_progreso.gd` | Lectura y escritura segura de `user://progreso.cfg`. |
| `scripts/progreso/actividad.gd` | Recurso con los datos y textos de una actividad. |
| `scripts/progreso/mensajes.gd` | Textos generales: bienvenida, final, confirmaciones. |
| `scripts/progreso/panel_objetivo.gd` | Sugerencia durante el juego. La crea `menu_pausa.gd` y vive con el nivel. |
| `scripts/progreso/panel_actividades.gd` | Lista de actividades en la pausa. |
| `scripts/progreso/ventana_mensaje.gd` | Ventana común de la bienvenida, la confirmación de nueva partida y la vista final. |
| `recursos/actividades/*.tres` | Una actividad por archivo. |

Autoload nuevo: `Objetivos`, después de `MenuConfiguracion`. Acción de entrada nueva: `pedir_ayuda` (H). No hay sondeo del escenario: todo llega por eventos.

**Para cambiar la narrativa** basta con editar `recursos/actividades/*.tres` y `scripts/progreso/mensajes.gd`.

## 6. Interfaz pública de `Objetivos`

Señales:

```gdscript
signal actividad_iniciada(id: StringName)
signal actividad_completada(id: StringName)
signal actividad_omitida(id: StringName)
signal actividad_actual_cambiada(id: StringName)  # &"" cuando no hay sugerencia
signal ayuda_solicitada(id: StringName)
signal modalidad_cambiada(modalidad: StringName)
signal mensaje_cercano(id: StringName, texto: String)
signal recorrido_finalizado
signal progreso_guardado
signal evento_registrado(evento: StringName, datos: Dictionary)
```

Métodos:

```gdscript
registrar_evento(evento: StringName, datos: Dictionary = {}) -> bool  # true si completó algo
iniciar_recorrido(modalidad: StringName = &"acompanado") -> void       # borra solo el recorrido
continuar_recorrido() -> void
cerrar_recorrido() -> void                                            # al volver al inicio
elegir_actividad(id: StringName) -> bool                              # también retoma una omitida
omitir_actividad(id: StringName = &"") -> bool                        # vacío: la actual
solicitar_ayuda() -> String                                           # siguiente nivel de ayuda
cambiar_modalidad(modalidad: StringName) -> void                      # &"acompanado" o &"libre"
terminar_recorrido() -> void                                          # final pedido por el jugador
obtener_actividad_actual() -> Dictionary                              # {} si no hay
obtener_actividades() -> Array[Dictionary]
hay_progreso() -> bool
personaje_guardado() -> String
disponible(id: StringName) -> bool
id_de(nodo: Node) -> StringName
datos_nivel() -> Dictionary                                           # reservado para Codex
guardar_datos_nivel(datos: Dictionary) -> void
```

Cada diccionario de actividad contiene `id`, `nombre`, `descripcion`, `pictograma`, `estado`, `disponible`, `se_puede_omitir`, `nivel_ayuda` y `mensaje`.

## 7. Progreso guardado

`user://progreso.cfg`, con copia en `user://progreso.cfg.copia`:

```ini
[formato]
version=1
[recorrido]
personaje="abuelita"
modalidad="acompanado"
actual="observar_foto"
completadas=["entrar_casa"]
omitidas=[]
finalizado=false
[nivel]
datos={}
```

- Se escribe al completar, omitir, elegir o terminar, al cambiar de modalidad y al empezar o continuar. Si una escritura falla se reintenta en el siguiente cambio, al volver al inicio y al cerrar.
- Usa la escritura segura de `Configuracion`: archivo temporal, relectura y reemplazo.
- Un archivo dañado se aparta como `progreso.cfg.respaldo` y se recupera la copia.
- Un archivo con una versión mayor que 1 no se modifica nunca. Se puede jugar, pero ese recorrido no se guarda.
- Las secciones y claves desconocidas se conservan al guardar.
- **Reservado para Codex:** `[nivel] datos`, un diccionario libre para posición, objetos, puertas y cámara. Se vacía al empezar un recorrido nuevo.
- Las fotos, textos, voces, música y preferencias están en otros archivos y este sistema no los toca.

## 8. Añadir una actividad

1. Copiar un `.tres` de `recursos/actividades/`, cambiar `id`, `orden`, textos, `pictograma`, `eventos` y, si hace falta, `objetivos` (identificadores aceptados; vacío acepta cualquiera).
2. Añadir su ruta a `ACTIVIDADES` en `gestor_objetivos.gd`. La lista es explícita porque en un juego exportado no conviene recorrer carpetas.
3. Si usa un evento nuevo, añadirlo a `EVENTOS` en ese mismo archivo.

No se debe cambiar el `id` de una actividad publicada: está en los archivos guardados.

## 9. Pruebas

En una copia temporal con perfil aislado, como explica `LEEME.md`:

```bash
godot --headless --path <copia> --script res://pruebas/opus/ejecutar.gd -- objetivos
```

`objetivos`, `progreso` y `recorrido_interfaz` simulan los eventos de Codex. `recorrido_real.gd` usa los del nivel y necesita las dos ramas. **Una prueba simulada no valida la integración real**: después de conectar los eventos hay que repetir el recorrido con el nivel.

## 10. Decisiones pendientes

- Textos definitivos de actividades y mensajes: los sustituye Codex.
- Probar los textos con personas usuarias y acompañantes.
