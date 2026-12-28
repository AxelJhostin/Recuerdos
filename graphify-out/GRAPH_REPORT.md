# Graph Report - Recuerdos-Integracion-01  (2026-12-27)

## Corpus Check
- 127 files · ~61,559 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1262 nodes · 2141 edges · 104 communities (93 shown, 11 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- node 3d
- gestor objetivos
- menu configuracion
- agarre oso
- configuracion
- voz cuadro
- radio
- panel biblioteca
- biblioteca
- seleccion personaje
- fachada portico
- panel radio
- radio antigua
- casa y patio
- pelota
- seleccion personaje
- caminar
- project
- arbol sombra del patio
- valle terrabrush
- triciclo recuerdo de los hijos
- maceta fondo derecho
- maceta fondo izquierdo
- maceta jardin derecha
- maceta jardin izquierda
- maceta sala
- maceta terraza derecha
- maceta terraza izquierda
- guardado nivel
- bicicleta paseos familiares
- butaca de lectura
- consola de recuerdos
- lampara de pie
- librero
- mesa de centro
- mesa de las cartas
- mesita para lectura
- silla para escribir
- sofa mostaza
- banco del jardin
- mesa de jardineria
- mesa para el cafe en patio
- silla visita 01
- silla visita 02
- jardinera derecha entrada
- jardinera derecha fondo
- jardinera izquierda entrada
- jardinera izquierda fondo
- baul de la infancia
- cuadro
- regadera
- taza del patio 1
- taza del patio 2
- suculenta mesa cultivo 1
- suculenta mesa cultivo 2
- suculenta mesa cultivo 3
- album familiar
- boligrafo conservado
- cafe de la tarde 1
- cafe de la tarde 2
- carta abierta
- cartas guardadas
- gafas de lectura
- dibujo de los hijos casa
- dibujo de los hijos familia
- portarretrato fotografia familiar
- recuerdo familiar cuadro 01
- recuerdo familiar cuadro 02
- recuerdo familiar cuadro 03
- recuerdo familiar cuadro 04
- recuerdo familiar cuadro 05
- carrito juguete conservado
- alfombra de sala
- cojin familiar 0
- cojin familiar 1
- cortinas derecha
- cortinas izquierda
- manta del sofa
- bandeja de sobremesa
- guirnalda
- enredadera
- cesta tejida
- florero ceramica familiar
- libros del librero
- marcas de crecimiento
- reloj heredado
- reproductor familiar casetes
- tablero de postales
- tejido y agujas
- caminar
- titulo de galeria
- camara seguimiento
- pose transporte
- sala inicio
- cielo tarde

## God Nodes (most connected - your core abstractions)
1. `menu_configuracion.sonar` - 28 edges
2. `menu_configuracion._crear_ventana` - 17 edges
3. `configuracion.guardar` - 15 edges
4. `menu_configuracion._estilo` - 14 edges
5. `voz_cuadro.existe` - 13 edges
6. `agarre_oso._actualizar_indicacion` - 12 edges
7. `panel_actividades._rehacer` - 12 edges
8. `seleccion_personaje._ready` - 12 edges
9. `voz_cuadro._detener` - 12 edges
10. `menu_configuracion._boton` - 11 edges

## Surprising Connections (you probably didn't know these)
- `guia_controles.mostrar_accion` --calls_preloaded--> `pictogramas.icono`  [EXTRACTED]
  scripts/guia_controles.gd → interfaz/pictogramas.gd
- `menu_configuracion._crear_ventana` --calls_preloaded--> `pictogramas.icono`  [EXTRACTED]
  scripts/menu_configuracion.gd → interfaz/pictogramas.gd
- `guia_controles._actualizar` --calls_preloaded--> `pictogramas.icono`  [EXTRACTED]
  scripts/guia_controles.gd → interfaz/pictogramas.gd
- `panel_radio._ready` --calls_preloaded--> `pictogramas.icono`  [EXTRACTED]
  scripts/musica/panel_radio.gd → interfaz/pictogramas.gd
- `seleccion_personaje._ready` --calls_autoload--> `gestor_objetivos.personaje_guardado`  [EXTRACTED]
  scripts/seleccion_personaje.gd → scripts/progreso/gestor_objetivos.gd

## Communities (104 total, 11 thin omitted)

### Community 0 - "node 3d"
Cohesion: 0.03
Nodes (75): AccesoPergola [instancia/heredado], Ambiente [instancia/heredado], MoonLight [DirectionalLight3D], SkyDome [Node], SunLight [DirectionalLight3D], TimeOfDay [Node], Fachada [instancia/heredado], CierreDerechoCasa [instancia/heredado] (+67 more)

### Community 1 - "gestor objetivos"
Cohesion: 0.05
Nodes (64): configuracion.fuente_lectura, actividad.acepta, actividad.mensaje, gestor_objetivos._acercarse, gestor_objetivos._avanzar, gestor_objetivos._con_estado, gestor_objetivos._entrar, gestor_objetivos._exit_tree (+56 more)

### Community 2 - "menu configuracion"
Cohesion: 0.07
Nodes (68): configuracion.descripcion, configuracion.nombre_musica, menu_configuracion._abrir_voz, menu_configuracion._actualizar_descripcion, menu_configuracion._actualizar_ficha, menu_configuracion._actualizar_sonido, menu_configuracion._al_cambiar_foco, menu_configuracion._archivo_elegido (+60 more)

### Community 3 - "agarre oso"
Cohesion: 0.06
Nodes (39): contorno.fragment, contorno.vertex, agarre_oso._actualizar_indicacion, agarre_oso._al_alcance, agarre_oso._al_pulsar_objeto, agarre_oso._alternar_asiento, agarre_oso._area_de, agarre_oso._asiento_cercano (+31 more)

### Community 4 - "configuracion"
Cohesion: 0.08
Nodes (46): Albumes de los hijos [instancia/heredado], Albumes de los hijos [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D], configuracion._aplicar_volumen, configuracion._cargar, configuracion._cargar_audio (+38 more)

### Community 5 - "voz cuadro"
Cohesion: 0.13
Nodes (41): descripcion_cuadro._actualizar, descripcion_cuadro._ajustar, descripcion_cuadro._al_cambiar_descripcion, descripcion_cuadro._al_cambiar_voz, descripcion_cuadro._mostrar_ayuda, descripcion_cuadro._mostrar_voz, descripcion_cuadro._notification, descripcion_cuadro._ready (+33 more)

### Community 6 - "radio"
Cohesion: 0.16
Nodes (30): configuracion.hay_narracion, radio._actualizar_aspecto, radio._al_cambiar_lista, radio._al_cambiar_voz, radio._aplicar_lista, radio._audio, radio._callar, radio._cargar_originales (+22 more)

### Community 7 - "panel biblioteca"
Cohesion: 0.15
Nodes (31): configuracion.pausar_fondo, panel_biblioteca._actualizar, panel_biblioteca._actualizar_muestra, panel_biblioteca._alternar_muestra, panel_biblioteca._boton_de, panel_biblioteca._construir_detalle, panel_biblioteca._construir_lista, panel_biblioteca._crear_fila (+23 more)

### Community 8 - "biblioteca"
Cohesion: 0.16
Nodes (28): biblioteca._abrir, biblioteca._archivos, biblioteca._confirmar, biblioteca._es_valida, biblioteca._guardar, biblioteca._id_nuevo, biblioteca._leer, biblioteca._limpiar_sobrantes (+20 more)

### Community 9 - "seleccion personaje"
Cohesion: 0.07
Nodes (24): Ambiente [WorldEnvironment], Camara [Camera3D], Foco [SpotLight3D], Fondo [CanvasLayer], Sala [ColorRect], Interfaz [CanvasLayer], Opciones [Control], BotonAbuelita [Button] (+16 more)

### Community 10 - "fachada portico"
Cohesion: 0.10
Nodes (19): Borde [StaticBody3D], Frente [CollisionShape3D], LateralDerecha [CollisionShape3D], LateralIzquierda [CollisionShape3D], Estructura [StaticBody3D], ColumnaDerecha [CollisionShape3D], ColumnaIzquierda [CollisionShape3D], Dintel [CollisionShape3D] (+11 more)

### Community 11 - "panel radio"
Cohesion: 0.18
Nodes (18): pictogramas.icono, configuracion.voz_apagada, guia_controles._actualizar, guia_controles._ajustar_altura, guia_controles._ready, guia_controles.mostrar_accion, guia_controles.mostrar_inspeccion, panel_radio._actualizar (+10 more)

### Community 12 - "radio antigua"
Cohesion: 0.10
Nodes (19): Radio antigua [instancia/heredado], Altavoz [AudioStreamPlayer3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [Node3D], Antena [MeshInstance3D], Caja [MeshInstance3D], Dial [MeshInstance3D] (+11 more)

### Community 13 - "casa y patio"
Cohesion: 0.11
Nodes (17): AccesoPergola [StaticBody3D], CollisionShape3D [CollisionShape3D], Tablon [MeshInstance3D], Ambiente [WorldEnvironment], Arquitectura [instancia/heredado], CamaraPatio [Camera3D], CamaraSala [Camera3D], CasaYPatio [Node3D] (+9 more)

### Community 14 - "pelota"
Cohesion: 0.14
Nodes (11): Pelota [instancia/heredado], Libros de lectura [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Pelota [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D], Libros de lectura [Node3D] (+3 more)

### Community 15 - "seleccion personaje"
Cohesion: 0.29
Nodes (14): gestor_objetivos.hay_progreso, seleccion_personaje._al_terminar, seleccion_personaje._dar_bienvenida, seleccion_personaje._encuadrar, seleccion_personaje._entrar, seleccion_personaje._jugar, seleccion_personaje._orden, seleccion_personaje._pose (+6 more)

### Community 16 - "caminar"
Cohesion: 0.29
Nodes (12): caminar._actualizar_pasos, caminar._calcular_asiento, caminar._fraccion_libre, caminar._giro_bloqueado, caminar._guardar_reposo_carga, caminar._physics_process, caminar._posicion_carga, caminar.levantarse (+4 more)

### Community 17 - "project"
Cohesion: 0.20
Nodes (6): Autoload Configuracion, Autoload MenuConfiguracion, Autoload Objetivos, Autoload Partida, Abuelita [instancia/heredado], Abuelitaclase [instancia/heredado]

### Community 18 - "arbol sombra del patio"
Cohesion: 0.20
Nodes (8): Arbol sombra del patio [instancia/heredado], Arbol sombra del patio [Node3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D], sombra_arbol._ready

### Community 19 - "valle terrabrush"
Cohesion: 0.20
Nodes (4): ValleExterior [instancia/heredado], ArboledaDistante [MultiMeshInstance3D], Terreno [TerraBrush], ValleTerraBrush [Node3D]

### Community 20 - "triciclo recuerdo de los hijos"
Cohesion: 0.22
Nodes (8): Triciclo recuerdo de los hijos [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], Triciclo recuerdo de los hijos [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 21 - "maceta fondo derecho"
Cohesion: 0.22
Nodes (8): Maceta fondo derecho [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta fondo derecho [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 22 - "maceta fondo izquierdo"
Cohesion: 0.22
Nodes (8): Maceta fondo izquierdo [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta fondo izquierdo [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 23 - "maceta jardin derecha"
Cohesion: 0.22
Nodes (8): Maceta jardin derecha [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta jardin derecha [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 24 - "maceta jardin izquierda"
Cohesion: 0.22
Nodes (8): Maceta jardin izquierda [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta jardin izquierda [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 25 - "maceta sala"
Cohesion: 0.22
Nodes (8): Maceta sala [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta sala [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 26 - "maceta terraza derecha"
Cohesion: 0.22
Nodes (8): Maceta terraza derecha [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta terraza derecha [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 27 - "maceta terraza izquierda"
Cohesion: 0.22
Nodes (8): Maceta terraza izquierda [instancia/heredado], ContactoMano [Marker3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Maceta terraza izquierda [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 28 - "guardado nivel"
Cohesion: 0.33
Nodes (9): guardado_nivel._al_colocar, guardado_nivel._en_mapa, guardado_nivel._exit_tree, guardado_nivel._notification, guardado_nivel._process, guardado_nivel._recuperar_mano, guardado_nivel._restaurar, guardado_nivel.guardar (+1 more)

### Community 29 - "bicicleta paseos familiares"
Cohesion: 0.25
Nodes (7): Bicicleta paseos familiares [instancia/heredado], Bicicleta paseos familiares [Node3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 30 - "butaca de lectura"
Cohesion: 0.25
Nodes (7): Butaca de lectura [instancia/heredado], Butaca de lectura [Node3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 31 - "consola de recuerdos"
Cohesion: 0.25
Nodes (7): Consola de recuerdos [instancia/heredado], Consola de recuerdos [Node3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 32 - "lampara de pie"
Cohesion: 0.25
Nodes (7): Lampara de pie [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Lampara de pie [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 33 - "librero"
Cohesion: 0.25
Nodes (7): Librero [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Librero [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 34 - "mesa de centro"
Cohesion: 0.25
Nodes (7): Mesa de centro [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Mesa de centro [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 35 - "mesa de las cartas"
Cohesion: 0.25
Nodes (7): Mesa de las cartas [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Mesa de las cartas [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 36 - "mesita para lectura"
Cohesion: 0.25
Nodes (7): Mesita para lectura [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Mesita para lectura [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 37 - "silla para escribir"
Cohesion: 0.25
Nodes (7): Silla para escribir [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], Silla para escribir [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 38 - "sofa mostaza"
Cohesion: 0.25
Nodes (7): Sofa mostaza [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], Sofa mostaza [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 39 - "banco del jardin"
Cohesion: 0.25
Nodes (7): Banco del jardin [instancia/heredado], Banco del jardin [Node3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 40 - "mesa de jardineria"
Cohesion: 0.25
Nodes (7): Mesa de jardineria [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Mesa de jardineria [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 41 - "mesa para el cafe en patio"
Cohesion: 0.25
Nodes (7): Mesa para el cafe en patio [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Mesa para el cafe en patio [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 42 - "silla visita 01"
Cohesion: 0.25
Nodes (7): Silla visita 01 [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], Silla visita 01 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 43 - "silla visita 02"
Cohesion: 0.25
Nodes (7): Silla visita 02 [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], Silla visita 02 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 44 - "jardinera derecha entrada"
Cohesion: 0.25
Nodes (7): Jardinera derecha entrada [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Jardinera derecha entrada [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 45 - "jardinera derecha fondo"
Cohesion: 0.25
Nodes (7): Jardinera derecha fondo [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Jardinera derecha fondo [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 46 - "jardinera izquierda entrada"
Cohesion: 0.25
Nodes (7): Jardinera izquierda entrada [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Jardinera izquierda entrada [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 47 - "jardinera izquierda fondo"
Cohesion: 0.25
Nodes (7): Jardinera izquierda fondo [instancia/heredado], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Jardinera izquierda fondo [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 48 - "baul de la infancia"
Cohesion: 0.25
Nodes (7): Baul de la infancia [instancia/heredado], Baul de la infancia [Node3D], Cuerpo [StaticBody3D], CollisionShape3D [CollisionShape3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 49 - "cuadro"
Cohesion: 0.47
Nodes (8): cuadro._ajustar_fotografia, cuadro._al_cambiar_configuracion, cuadro._configuracion, cuadro._imagen_completa, cuadro._imagen_elegida, cuadro._ready, cuadro.aplicar_fotografia, cuadro.descripcion_para_lectura

### Community 50 - "regadera"
Cohesion: 0.29
Nodes (6): Regadera [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Regadera [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 51 - "taza del patio 1"
Cohesion: 0.29
Nodes (6): Taza del patio 1 [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Taza del patio 1 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 52 - "taza del patio 2"
Cohesion: 0.29
Nodes (6): Taza del patio 2 [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Taza del patio 2 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 53 - "suculenta mesa cultivo 1"
Cohesion: 0.29
Nodes (6): Suculenta mesa cultivo 1 [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Suculenta mesa cultivo 1 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 54 - "suculenta mesa cultivo 2"
Cohesion: 0.29
Nodes (6): Suculenta mesa cultivo 2 [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Suculenta mesa cultivo 2 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 55 - "suculenta mesa cultivo 3"
Cohesion: 0.29
Nodes (6): Suculenta mesa cultivo 3 [instancia/heredado], ContactoMano [Marker3D], Modelo [instancia/heredado], Suculenta mesa cultivo 3 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 56 - "album familiar"
Cohesion: 0.29
Nodes (6): Album familiar [instancia/heredado], Album familiar [Node3D], ContactoMano [Marker3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 57 - "boligrafo conservado"
Cohesion: 0.29
Nodes (6): Boligrafo conservado [instancia/heredado], Boligrafo conservado [Node3D], ContactoMano [Marker3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 58 - "cafe de la tarde 1"
Cohesion: 0.29
Nodes (6): Cafe de la tarde 1 [instancia/heredado], Cafe de la tarde 1 [Node3D], ContactoMano [Marker3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 59 - "cafe de la tarde 2"
Cohesion: 0.29
Nodes (6): Cafe de la tarde 2 [instancia/heredado], Cafe de la tarde 2 [Node3D], ContactoMano [Marker3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 60 - "carta abierta"
Cohesion: 0.29
Nodes (6): Carta abierta [instancia/heredado], Carta abierta [Node3D], ContactoMano [Marker3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 61 - "cartas guardadas"
Cohesion: 0.29
Nodes (6): Cartas guardadas [instancia/heredado], Cartas guardadas [Node3D], ContactoMano [Marker3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 62 - "gafas de lectura"
Cohesion: 0.29
Nodes (6): Gafas de lectura [instancia/heredado], ContactoMano [Marker3D], Gafas de lectura [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 63 - "dibujo de los hijos casa"
Cohesion: 0.33
Nodes (5): Dibujo de los hijos casa [instancia/heredado], Dibujo de los hijos casa [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 64 - "dibujo de los hijos familia"
Cohesion: 0.33
Nodes (5): Dibujo de los hijos familia [instancia/heredado], Dibujo de los hijos familia [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 65 - "portarretrato fotografia familiar"
Cohesion: 0.33
Nodes (5): Portarretrato fotografia familiar [instancia/heredado], Modelo [instancia/heredado], Portarretrato fotografia familiar [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 66 - "recuerdo familiar cuadro 01"
Cohesion: 0.33
Nodes (5): Recuerdo familiar cuadro 01 [instancia/heredado], Modelo [instancia/heredado], Recuerdo familiar cuadro 01 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 67 - "recuerdo familiar cuadro 02"
Cohesion: 0.33
Nodes (5): Recuerdo familiar cuadro 02 [instancia/heredado], Modelo [instancia/heredado], Recuerdo familiar cuadro 02 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 68 - "recuerdo familiar cuadro 03"
Cohesion: 0.33
Nodes (5): Recuerdo familiar cuadro 03 [instancia/heredado], Modelo [instancia/heredado], Recuerdo familiar cuadro 03 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 69 - "recuerdo familiar cuadro 04"
Cohesion: 0.33
Nodes (5): Recuerdo familiar cuadro 04 [instancia/heredado], Modelo [instancia/heredado], Recuerdo familiar cuadro 04 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 70 - "recuerdo familiar cuadro 05"
Cohesion: 0.33
Nodes (5): Recuerdo familiar cuadro 05 [instancia/heredado], Modelo [instancia/heredado], Recuerdo familiar cuadro 05 [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 71 - "carrito juguete conservado"
Cohesion: 0.33
Nodes (5): Carrito juguete conservado [instancia/heredado], Carrito juguete conservado [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 72 - "alfombra de sala"
Cohesion: 0.33
Nodes (5): Alfombra de sala [instancia/heredado], Alfombra de sala [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 73 - "cojin familiar 0"
Cohesion: 0.33
Nodes (5): Cojin familiar 0 [instancia/heredado], Cojin familiar 0 [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 74 - "cojin familiar 1"
Cohesion: 0.33
Nodes (5): Cojin familiar 1 [instancia/heredado], Cojin familiar 1 [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 75 - "cortinas derecha"
Cohesion: 0.33
Nodes (5): Cortinas derecha [instancia/heredado], Cortinas derecha [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 76 - "cortinas izquierda"
Cohesion: 0.33
Nodes (5): Cortinas izquierda [instancia/heredado], Cortinas izquierda [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 77 - "manta del sofa"
Cohesion: 0.33
Nodes (5): Manta del sofa [instancia/heredado], Manta del sofa [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 78 - "bandeja de sobremesa"
Cohesion: 0.33
Nodes (5): Bandeja de sobremesa [instancia/heredado], Bandeja de sobremesa [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 79 - "guirnalda"
Cohesion: 0.33
Nodes (5): Guirnalda [instancia/heredado], Guirnalda [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 80 - "enredadera"
Cohesion: 0.33
Nodes (5): Enredadera [instancia/heredado], Enredadera [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 81 - "cesta tejida"
Cohesion: 0.33
Nodes (5): Cesta tejida [instancia/heredado], Cesta tejida [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 82 - "florero ceramica familiar"
Cohesion: 0.33
Nodes (5): Florero ceramica familiar [instancia/heredado], Florero ceramica familiar [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 83 - "libros del librero"
Cohesion: 0.33
Nodes (5): Libros del librero [instancia/heredado], Libros del librero [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 84 - "marcas de crecimiento"
Cohesion: 0.33
Nodes (5): Marcas de crecimiento [instancia/heredado], Marcas de crecimiento [Node3D], Modelo [instancia/heredado], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 85 - "reloj heredado"
Cohesion: 0.33
Nodes (5): Reloj heredado [instancia/heredado], Modelo [instancia/heredado], Reloj heredado [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 86 - "reproductor familiar casetes"
Cohesion: 0.33
Nodes (5): Reproductor familiar casetes [instancia/heredado], Modelo [instancia/heredado], Reproductor familiar casetes [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 87 - "tablero de postales"
Cohesion: 0.33
Nodes (5): Tablero de postales [instancia/heredado], Modelo [instancia/heredado], Tablero de postales [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 88 - "tejido y agujas"
Cohesion: 0.33
Nodes (5): Tejido y agujas [instancia/heredado], Modelo [instancia/heredado], Tejido y agujas [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 89 - "caminar"
Cohesion: 0.38
Nodes (7): caminar._cambiar_personaje, caminar._ready, caminar._ubicar_agarre, caminar.preparar_transporte, caminar.reproducir, partida.animacion, partida.datos

### Community 90 - "titulo de galeria"
Cohesion: 0.40
Nodes (4): Modelo [instancia/heredado], Titulo de galeria [Node3D], ZonaInteraccion [Area3D], CollisionShape3D [CollisionShape3D]

### Community 91 - "camara seguimiento"
Cohesion: 0.67
Nodes (3): camara_seguimiento._elegir_diagonal, camara_seguimiento._physics_process, camara_seguimiento._ready

### Community 92 - "pose transporte"
Cohesion: 0.67
Nodes (3): pose_transporte._ajustar_dedos, pose_transporte._process_modification, pose_transporte.tomar_pose

## Knowledge Gaps
- **476 isolated node(s):** `contorno.vertex`, `contorno.fragment`, `sala_inicio.sombra`, `sala_inicio.fragment`, `camara_seguimiento._ready` (+471 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 524 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `descripcion_cuadro._actualizar` connect `voz cuadro` to `menu configuracion`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **What connects `contorno.vertex`, `contorno.fragment`, `sala_inicio.sombra` to the rest of the system?**
  _476 weakly-connected nodes found - possible missing edges._
- **Should `node 3d` be split into smaller, more focused modules?**
  _Cohesion score 0.02564102564102564 - nodes in this community are weakly interconnected._
- **Should `gestor objetivos` be split into smaller, more focused modules?**
  _Cohesion score 0.05427905427905428 - nodes in this community are weakly interconnected._
- **Should `menu configuracion` be split into smaller, more focused modules?**
  _Cohesion score 0.07333333333333333 - nodes in this community are weakly interconnected._
- **Should `agarre oso` be split into smaller, more focused modules?**
  _Cohesion score 0.06363636363636363 - nodes in this community are weakly interconnected._
- **Should `configuracion` be split into smaller, more focused modules?**
  _Cohesion score 0.0815686274509804 - nodes in this community are weakly interconnected._
## Alcance verificado del índice Godot

- Extracción estructural local de `.gd`, `.tscn`, `.tres`, `.gdshader`, `.svg` y `project.godot`.
- Funciones, referencias literales a recursos, instancias de nodos y llamadas directas a autoloads.
- Los documentos aparecen como archivos, sin análisis semántico de su contenido.
- No interpreta llamadas dinámicas ni el interior de `.glb`, `.blend` o complementos.
- Usa patrones de texto para Godot, no un parser AST; verificar el código al modificarlo.
- Las relaciones de comunidad son agrupaciones automáticas, no pruebas de comportamiento.
- Actualizar con este script; el extractor nativo de Graphify omite Godot.
- Tokens de modelos externos: 0 entrada / 0 salida.
- Recursos referenciados ausentes: 0.
