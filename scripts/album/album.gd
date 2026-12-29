extends CanvasLayer
## Álbum de recuerdos: una pantalla tranquila para ver, de uno en uno, los
## cuadros, los objetos con texto o voz y las canciones con un recuerdo.
## Solo sirve para mirar. No registra eventos ni toca el recorrido: lo que se ve
## aquí no completa actividades. Se crea al abrirlo y se libera al cerrarlo.
## Las decisiones están en pruebas/opus/ALBUM.md.

signal cerrado

const Menu := preload("res://scripts/menu_configuracion.gd")
const Voz := preload("res://scripts/voz_cuadro.gd")
const Iconos := preload("res://interfaz/pictogramas.gd")
const Retrato := preload("res://scripts/album/retrato_objeto.gd")
const PAPEL := Color("#fff9ed")
## Un temblor que pulsa dos veces seguidas cuenta como una sola pulsación.
const REBOTE := 300
const RADIO := "res://objetos/recuerdos/radio_antigua.tscn"
const FOTO := &"foto"
const OBJETO := &"objeto"
const CANCION := &"cancion"
const MOTIVO := &"album"

## Cada recuerdo: {"tipo", "clave", "nombre"}.
var recuerdos: Array[Dictionary] = []
var actual := 0
var fondo := ColorRect.new()
var margen := MarginContainer.new()
var titulo := Label.new()
var posicion := Label.new()
var centro := HBoxContainer.new()
var marco := PanelContainer.new()
var imagen := TextureRect.new()
var retrato := Retrato.new()
var hoja := PanelContainer.new()
var texto := RichTextLabel.new()
var ayuda := Label.new()
var aviso := Label.new()
var acciones := HBoxContainer.new()
var sonidos := HFlowContainer.new()
var volver: Button
var anterior: Button
var siguiente: Button
var escuchar_voz: Button
var escuchar_cancion: Button
var voz := AudioStreamPlayer.new()
var musica := AudioStreamPlayer.new()
var _foco_anterior: Control
var _engranaje := false
var _ultima := &""
var _ultima_en := 0
var _cerrando := false

## «padre» es la pantalla que lo abre. Al cerrar, el foco vuelve a donde estaba.
static func abrir(padre: Node) -> CanvasLayer:
	var album := new()
	padre.add_child(album)
	return album

func _ready() -> void:
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	_foco_anterior = get_viewport().gui_get_focus_owner()
	_engranaje = MenuConfiguracion.boton_engranaje.visible
	MenuConfiguracion.boton_engranaje.hide()
	# La pulsación que abre el álbum no debe pulsar también uno de sus botones.
	_ultima_en = Time.get_ticks_msec()
	_construir()
	voz.bus = Configuracion.BUS_VOZ
	voz.add_to_group(&"narraciones")
	musica.bus = Configuracion.BUS_RADIO
	for audio in [voz, musica]:
		add_child(audio)
		audio.finished.connect(callar)
	recuerdos = reunir()
	get_viewport().size_changed.connect(_ajustar)
	Configuracion.guia_cambiada.connect(_ajustar)
	MenuConfiguracion.ventana.visibility_changed.connect(_al_cambiar_configuracion)
	_ajustar()
	_mostrar()
	siguiente.grab_focus()
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)

func _exit_tree() -> void:
	callar()

## Los cuadros están siempre. Los objetos y las canciones, solo si la familia
## les puso un texto o una voz.
static func reunir() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for datos in Configuracion.CUADROS:
		lista.append({"tipo": FOTO, "clave": datos.clave, "nombre": datos.nombre})
	for clave: String in Configuracion.OBJETOS:
		if _tiene_recuerdo(clave):
			lista.append({"tipo": OBJETO, "clave": clave, "nombre": Configuracion.OBJETOS[clave]})
	for cancion in Configuracion.canciones.canciones:
		if _tiene_recuerdo(cancion.id):
			lista.append({"tipo": CANCION, "clave": cancion.id, "nombre": cancion.nombre})
	return lista

static func _tiene_recuerdo(clave: String) -> bool:
	return not Configuracion.descripcion(clave).is_empty() or Voz.existe(clave)

# --- Uso ---------------------------------------------------------------------

func cerrar() -> void:
	if _cerrando:
		return
	_cerrando = true
	callar()
	hide()
	MenuConfiguracion.boton_engranaje.visible = _engranaje
	if is_instance_valid(_foco_anterior) and _foco_anterior.is_visible_in_tree():
		_foco_anterior.grab_focus()
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)
	cerrado.emit()
	queue_free()

## Al llegar al final vuelve al principio: ningún botón deja de funcionar.
func pasar(pasos: int) -> void:
	actual = posmod(actual + pasos, recuerdos.size())
	_mostrar()
	MenuConfiguracion.sonar(Menu.FOCO_AUDIO)

## Nada suena hasta que se pide: una voz inesperada puede sobresaltar.
func alternar_voz() -> void:
	if voz.playing:
		callar()
		return
	callar()
	voz.stream = Voz.cargar(_clave())
	if voz.stream == null:
		_avisar("Esta voz no se pudo abrir.")
		return
	voz.play()
	_actualizar_sonido()
	if Configuracion.voz_apagada():
		_avisar("El sonido está apagado. Se cambia en Configuración (K).")

func alternar_cancion() -> void:
	if musica.playing:
		callar()
		return
	callar()
	musica.stream = Configuracion.canciones.cargar_audio(_clave())
	if musica.stream == null:
		_avisar("Esta canción no se pudo abrir.")
		return
	# Con otro motivo que la radio: al terminar, cada una queda como estaba.
	Configuracion.pausar_fondo(true, MOTIVO)
	musica.play()
	_actualizar_sonido()
	if Configuracion.silencio or Configuracion.volumen_general <= 0.0 or Configuracion.volumen_radio <= 0.0:
		_avisar("El sonido está apagado. Se cambia en Configuración (K).")

## Detiene la voz y la canción. Nunca suenan las dos a la vez.
func callar() -> void:
	for audio in [voz, musica]:
		audio.stop()
		audio.stream = null
	Configuracion.pausar_fondo(false, MOTIVO)
	_actualizar_sonido()

func _clave() -> String:
	return recuerdos[actual].clave

func _input(event: InputEvent) -> void:
	if _cerrando or MenuConfiguracion.abierto() or not event is InputEventKey or not event.pressed:
		return
	if event.is_action_pressed("ui_cancel", true):
		if not event.echo:
			cerrar()
	elif event.keycode in [KEY_LEFT, KEY_RIGHT]:
		# Mantener la flecha pulsada no hace correr las fotos.
		if not event.echo:
			_pulsar(&"siguiente" if event.keycode == KEY_RIGHT else &"anterior", pasar.bind(1 if event.keycode == KEY_RIGHT else -1))
	elif event.physical_keycode in [KEY_W, KEY_S, KEY_PAGEUP, KEY_PAGEDOWN] and hoja.visible:
		var barra := texto.get_v_scroll_bar()
		barra.value += barra.page * (0.8 if event.physical_keycode in [KEY_S, KEY_PAGEDOWN] else -0.8)
	elif event.physical_keycode == KEY_R and escuchar_voz.visible:
		if not event.echo:
			_pulsar(&"voz", alternar_voz)
	else:
		return
	get_viewport().set_input_as_handled()

## Las teclas del menú que queda detrás (P, H…) no deben actuar desde aquí.
func _unhandled_key_input(_event: InputEvent) -> void:
	if not _cerrando:
		get_viewport().set_input_as_handled()

func _pulsar(cual: StringName, accion: Callable) -> void:
	var ahora := Time.get_ticks_msec()
	if _cerrando or (cual == _ultima or _ultima.is_empty()) and ahora - _ultima_en < REBOTE:
		return
	_ultima = cual
	_ultima_en = ahora
	accion.call()

## Configuración puede abrirse encima. Al volver, los recuerdos pueden ser otros.
func _al_cambiar_configuracion() -> void:
	callar()
	if MenuConfiguracion.abierto() or _cerrando:
		return
	var clave := _clave()
	recuerdos = reunir()
	actual = mini(actual, recuerdos.size() - 1)
	for i in recuerdos.size():
		if recuerdos[i].clave == clave:
			actual = i
	_ajustar()
	_mostrar()
	_recuperar.call_deferred()

func _recuperar() -> void:
	MenuConfiguracion.boton_engranaje.visible = _cerrando and _engranaje
	_asegurar_foco()

# --- Página ------------------------------------------------------------------

func _mostrar() -> void:
	callar()
	var recuerdo := recuerdos[actual]
	var clave: String = recuerdo.clave
	titulo.text = recuerdo.nombre
	posicion.text = "%d de %d" % [actual + 1, recuerdos.size()]
	_avisar("")
	# Solo se conserva en memoria la imagen que se está viendo.
	imagen.texture = null
	retrato.vaciar()
	match recuerdo.tipo:
		FOTO:
			var personal := Configuracion.leer_textura(clave)
			imagen.texture = personal if personal else MenuConfiguracion._predeterminada(clave)
			if personal == null and Configuracion.imagenes.has(clave):
				_avisar("Tu foto no se pudo abrir. Se muestra la original.")
		OBJETO:
			imagen.texture = retrato.de(clave)
		CANCION:
			imagen.texture = retrato.de(RADIO)
	imagen.accessibility_name = recuerdo.nombre
	texto.text = Configuracion.descripcion(clave)
	hoja.visible = not texto.text.is_empty()
	texto.scroll_to_line(0)
	escuchar_voz.visible = Voz.existe(clave)
	escuchar_cancion.visible = recuerdo.tipo == CANCION
	_ordenar_foco()
	_mostrar_ayuda.call_deferred()
	_asegurar_foco()

## Si el botón pulsado ya no está en la página nueva, sigue «Siguiente».
func _asegurar_foco() -> void:
	var foco := get_viewport().gui_get_focus_owner()
	if not MenuConfiguracion.abierto() and not _cerrando and (foco == null or not is_ancestor_of(foco) or not foco.is_visible_in_tree()):
		siguiente.grab_focus()

func _actualizar_sonido() -> void:
	if escuchar_voz == null:
		return
	escuchar_voz.text = "Detener la voz" if voz.playing else "Escuchar la voz"
	escuchar_cancion.text = "Detener la canción" if musica.playing else "Escuchar la canción"

func _avisar(mensaje: String) -> void:
	aviso.text = mensaje
	aviso.visible = not mensaje.is_empty()

func _mostrar_ayuda() -> void:
	var barra := texto.get_v_scroll_bar()
	ayuda.visible = barra.max_value > barra.page + 1.0

# --- Construcción ------------------------------------------------------------

func _construir() -> void:
	fondo.color = Menu.CREMA
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.theme = MenuConfiguracion._tema()
	add_child(fondo)
	margen.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(margen)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 14)
	margen.add_child(columna)

	var cabecera := HBoxContainer.new()
	cabecera.add_theme_constant_override("separation", 18)
	columna.add_child(cabecera)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	titulo.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	cabecera.add_child(titulo)
	cabecera.add_child(posicion)
	volver = _crear_boton("Volver (Esc)", Menu.TINTA, &"volver", cerrar)
	volver.icon = Iconos.icono(Iconos.VOLVER)
	cabecera.add_child(volver)

	centro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	centro.add_theme_constant_override("separation", 18)
	columna.add_child(centro)
	marco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marco.size_flags_stretch_ratio = 1.7
	var papel := MenuConfiguracion._estilo(PAPEL, 10)
	papel.set_content_margin_all(14)
	papel.set_border_width_all(1)
	papel.border_color = Menu.BORDE
	marco.add_theme_stylebox_override("panel", papel)
	centro.add_child(marco)
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	marco.add_child(imagen)
	add_child(retrato)
	hoja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hoja.add_theme_stylebox_override("panel", papel)
	centro.add_child(hoja)
	var lectura := VBoxContainer.new()
	hoja.add_child(lectura)
	# Texto de la familia: se muestra tal cual, sin interpretar corchetes.
	texto.bbcode_enabled = false
	texto.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	texto.focus_mode = Control.FOCUS_NONE
	texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texto.add_theme_color_override("default_color", Menu.TINTA)
	texto.get_v_scroll_bar().changed.connect(_mostrar_ayuda, CONNECT_DEFERRED)
	lectura.add_child(texto)
	ayuda.text = "W / S · Subir / bajar"
	lectura.add_child(ayuda)

	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(aviso)
	acciones.add_theme_constant_override("separation", 16)
	columna.add_child(acciones)
	sonidos.alignment = FlowContainer.ALIGNMENT_CENTER
	sonidos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for lado in ["h_separation", "v_separation"]:
		sonidos.add_theme_constant_override(lado, 12)
	anterior = _crear_boton("←  Anterior", Menu.VERDE, &"anterior", pasar.bind(-1))
	escuchar_voz = _crear_boton("Escuchar la voz", Menu.NARANJA, &"voz", alternar_voz)
	escuchar_voz.icon = Iconos.icono(Iconos.SONIDO)
	escuchar_cancion = _crear_boton("Escuchar la canción", Menu.NARANJA, &"cancion", alternar_cancion)
	escuchar_cancion.icon = Iconos.icono(Iconos.RADIO)
	siguiente = _crear_boton("Siguiente  →", Menu.VERDE, &"siguiente", pasar.bind(1))
	# «Anterior» y «Siguiente» ocupan siempre el mismo sitio, a cada lado.
	for control in [anterior, sonidos, siguiente]:
		acciones.add_child(control)
	sonidos.add_child(escuchar_voz)
	sonidos.add_child(escuchar_cancion)

func _crear_boton(rotulo: String, color: Color, cual: StringName, accion: Callable) -> Button:
	var boton: Button = MenuConfiguracion._boton(rotulo, color, 19)
	# Como en la radio: actúa al pulsar, aunque la mano se mueva antes de soltar.
	boton.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	boton.add_theme_constant_override("h_separation", 10)
	boton.pressed.connect(_pulsar.bind(cual, accion))
	return boton

## Tab, arriba y abajo recorren solo los botones del álbum.
func _ordenar_foco() -> void:
	var orden: Array[Button] = [volver, anterior, escuchar_voz, escuchar_cancion, siguiente]
	orden = orden.filter(func(boton): return boton.visible)
	for i in orden.size():
		var previo := orden[i].get_path_to(orden[i - 1])
		var proximo := orden[i].get_path_to(orden[(i + 1) % orden.size()])
		orden[i].focus_previous = previo
		orden[i].focus_neighbor_top = previo
		orden[i].focus_next = proximo
		orden[i].focus_neighbor_bottom = proximo

func _ajustar() -> void:
	var fuente := Configuracion.fuente_lectura()
	var borde := 18 if get_window().size.x < 1000 else 28
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, borde)
	titulo.add_theme_font_size_override("font_size", fuente + 9)
	posicion.add_theme_font_size_override("font_size", fuente)
	texto.add_theme_font_size_override("normal_font_size", fuente + 4)
	ayuda.add_theme_font_size_override("font_size", fuente)
	aviso.add_theme_font_size_override("font_size", fuente + 1)
	for boton: Button in [volver, anterior, escuchar_voz, escuchar_cancion, siguiente]:
		boton.add_theme_font_size_override("font_size", fuente + 3)
		boton.custom_minimum_size.y = 48 if boton == volver else 60
	for boton: Button in [anterior, siguiente]:
		boton.custom_minimum_size.x = fuente * 9
