extends CanvasLayer
## Autoload «MenuConfiguracion». Muestra la ruedita de configuración en la esquina
## de todas las pantallas y abre la vista de configuración con las pestañas
## «Sonido», «Cuadros», «Lectura», «Objetos» y «Radio».
## Mientras está abierta, el juego queda en pausa.

const Iconos := preload("res://interfaz/pictogramas.gd")
const FOCO := preload("res://interfaz/foco.tres")
const CREMA := Color(0.98, 0.93, 0.84)
const TINTA := Color(0.25, 0.18, 0.14)
const VERDE := Color(0.22, 0.38, 0.25)
const NARANJA := Color(0.54, 0.29, 0.12)
const ROJO := Color(0.65, 0.25, 0.18)
## Borde de campos y deslizadores: supera 3:1 sobre los papeles claros.
const BORDE := Color("#8f7a58")
const PESTANA_SONIDO := 0
const PESTANA_CUADROS := 1
const PESTANA_RADIO := 4
const PanelBiblioteca := preload("res://scripts/musica/panel_biblioteca.gd")

var boton_engranaje: Button
var fondo: ColorRect
var ventana: PanelContainer
var pestanas: TabContainer
var dialogo: FileDialog
var aviso: Label

var deslizador_general: HSlider
var deslizador_musica: HSlider
var deslizador_voz: HSlider
var deslizador_efectos: HSlider
var deslizador_radio: HSlider
var biblioteca := PanelBiblioteca.new()
var casilla_silencio: CheckBox
var etiqueta_musica: Label
var fichas: Dictionary = {}  # Texto y voz por escena. Solo los cuadros incluyen miniatura.
var _predeterminadas: Dictionary = {}
var _clave_pendiente := ""
var _eligiendo := false  # El selector de archivos está abierto.
var _aviso_al_cerrar := false  # Al cerrar el menú.
var _cierre_avisado := false  # Al cerrar el juego.
var boton_cerrar: Button
var boton_restablecer: Button
var boton_quitar_musica: Button
var _preguntando: Button  # Botón que espera la segunda pulsación.
var _pregunta_en := 0
var _novedad_voz := ""
var _foco_anterior: Control
var rejilla: GridContainer
const FOCO_AUDIO := preload("res://audio/interfaz/foco.wav")
const CONFIRMAR_AUDIO := preload("res://audio/interfaz/confirmar.wav")
const GUARDAR_AUDIO := preload("res://audio/interfaz/guardar.wav")
const ERROR_AUDIO := preload("res://audio/interfaz/error.wav")
var efecto := AudioStreamPlayer.new()

const Voz := preload("res://scripts/voz_cuadro.gd")
var editor_voz := Voz.new()
var _pausaba := false

func sonar(clip: AudioStream) -> void:
	if editor_voz.grabando:
		return
	efecto.stream = clip
	efecto.play()

## Solo suena al moverse con el teclado. Los cambios por ratón o por código ya
## tienen el tono de su acción, y mantener la tecla pulsada no lo repite.
func _al_cambiar_foco(_control: Control) -> void:
	for accion in [&"ui_focus_next", &"ui_focus_prev", &"ui_left", &"ui_right", &"ui_up", &"ui_down"]:
		if Input.is_action_just_pressed(accion):
			sonar(FOCO_AUDIO)
			return

func _avisar(texto: String, error := true) -> void:
	aviso.text = texto
	aviso.visible = not texto.is_empty()
	aviso.add_theme_color_override("font_color", ROJO if error else VERDE)

func _exit_tree() -> void:
	efecto.stop()
	efecto.stream = null

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	efecto.bus = Configuracion.BUS_EFECTOS
	add_child(efecto)
	get_viewport().gui_focus_changed.connect(_al_cambiar_foco)
	_crear_engranaje()
	_crear_ventana()
	_crear_dialogo()
	Configuracion.permiso_cierre = _preparar_cierre
	get_viewport().size_changed.connect(_dimensionar)
	_dimensionar()
	Configuracion.cuadro_cambiado.connect(_actualizar_ficha)
	Configuracion.descripcion_cambiada.connect(_actualizar_descripcion)
	Configuracion.musica_cambiada.connect(_actualizar_sonido)
	ventana.hide()
	fondo.hide()

func _input(event: InputEvent) -> void:
	if not abierto():
		if event is InputEventKey and event.keycode == KEY_K and event.pressed and not event.echo and not event.is_command_or_control_pressed():
			abrir()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		if editor_voz.visible:
			editor_voz.atras()
		else:
			cerrar()
		get_viewport().set_input_as_handled()

## Configuracion lo consulta antes de cerrar el juego. Devuelve false si queda
## una grabación o un texto sin guardar y hay que preguntar o avisar.
func _preparar_cierre() -> bool:
	if editor_voz.visible and editor_voz.retener_cierre():
		return false
	if biblioteca.guardar_pendientes():
		return true
	var ahora := Time.get_ticks_msec()
	if _cierre_avisado and ahora - _pregunta_en >= Voz.PAUSA_CONFIRMAR:
		return true
	_cierre_avisado = true
	_pregunta_en = ahora
	if not abierto():
		abrir(PESTANA_CUADROS)
	_avisar("No se pudo guardar el texto. Si cierras otra vez, se perderá.")
	return false

## Guarda los textos escritos sin pulsar Guardar. Vaciar un recuerdo solo cuenta
## si se confirma con el botón: puede ser un descuido.
func _guardar_pendientes() -> bool:
	for clave in fichas:
		if not fichas[clave]["pendiente"]:
			continue
		if (fichas[clave]["descripcion"].text as String).strip_edges().is_empty():
			fichas[clave]["pendiente"] = false
			continue
		_guardar_descripcion(clave)
		if Configuracion.error_guardado != OK:
			return false
	return true

func abierto() -> bool:
	return ventana.visible

func abrir(pestana := PESTANA_SONIDO) -> void:
	if abierto():
		pestanas.current_tab = pestana
		return
	_foco_anterior = get_viewport().gui_get_focus_owner()
	_pausaba = get_tree().paused
	get_tree().paused = true
	pestanas.current_tab = pestana
	_actualizar_sonido()
	for clave in fichas:
		_actualizar_ficha(clave)
		_actualizar_descripcion(clave)
	_avisar("")
	# El selector del sistema bloquea la ventana: si se pudo abrir el menú, ya no
	# está. Evita tener que reiniciar si el sistema no avisó de su cierre.
	_eligiendo = false
	fondo.show()
	ventana.show()
	boton_engranaje.hide()
	pestanas.get_tab_bar().grab_focus()
	sonar(CONFIRMAR_AUDIO)

func cerrar() -> void:
	if not abierto():
		return
	if editor_voz.visible:
		editor_voz.cancelar()
		if editor_voz.visible:
			return
	# Si no se puede guardar un texto, el primer intento de cerrar lo avisa.
	if not biblioteca.guardar_pendientes() and not _aviso_al_cerrar:
		_aviso_al_cerrar = true
		return
	_aviso_al_cerrar = false
	biblioteca.cerrar_ficha()
	Configuracion.canciones.olvidar_retiradas()
	ventana.hide()
	fondo.hide()
	boton_engranaje.visible = not _pausaba
	get_tree().paused = _pausaba
	if is_instance_valid(_foco_anterior) and _foco_anterior.is_visible_in_tree():
		_foco_anterior.grab_focus()
	_foco_anterior = null
	sonar(CONFIRMAR_AUDIO)

func _dimensionar() -> void:
	var disponible := get_viewport().get_visible_rect().size
	# Compensa la reducción del lienzo en ventanas pequeñas para conservar el tamaño de lectura.
	var escala := clampf(disponible.x / maxf(1, get_window().size.x), 1.0, 1.8)
	var espacio := disponible / escala
	var limite := Vector2(minf(850, espacio.x - 24), minf(570, espacio.y - 24))
	ventana.scale = Vector2.ONE * escala
	rejilla.columns = 2 if minf(limite.x, get_window().size.x) >= 760 else 1
	ventana.offset_left = -limite.x / 2
	ventana.offset_right = limite.x / 2
	ventana.offset_top = -limite.y / 2
	ventana.offset_bottom = limite.y / 2
	ventana.pivot_offset = limite / 2
	boton_engranaje.add_theme_font_size_override("font_size", 23 if get_window().size.x < 1000 else 19)

# --- Construcción ------------------------------------------------------------

func _crear_engranaje() -> void:
	boton_engranaje = Button.new()
	boton_engranaje.icon = preload("res://interfaz/engranaje.svg")
	boton_engranaje.expand_icon = true
	boton_engranaje.text = "K"
	boton_engranaje.tooltip_text = "Configuración (K)"
	boton_engranaje.accessibility_name = "Configuración (K)"
	boton_engranaje.focus_mode = Control.FOCUS_NONE
	boton_engranaje.custom_minimum_size = Vector2(52, 52)
	boton_engranaje.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	boton_engranaje.offset_left = -92
	boton_engranaje.offset_top = 16
	boton_engranaje.offset_right = -16
	boton_engranaje.offset_bottom = 68
	for estado in ["normal", "hover", "pressed"]:
		var estilo := _estilo(Color(0.17, 0.13, 0.11, 0.55) if estado == "normal" else Color(0.2, 0.36, 0.23, 0.95), 26)
		estilo.set_content_margin_all(9)
		boton_engranaje.add_theme_stylebox_override(estado, estilo)
	boton_engranaje.pressed.connect(abrir)
	boton_engranaje.add_theme_font_size_override("font_size", 19)
	add_child(boton_engranaje)

func _crear_ventana() -> void:
	fondo = ColorRect.new()
	fondo.color = Color(0.08, 0.06, 0.05, 0.6)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fondo)

	ventana = PanelContainer.new()
	ventana.set_anchors_preset(Control.PRESET_CENTER)

	ventana.offset_left = -360
	ventana.offset_right = 360
	ventana.offset_top = -280
	ventana.offset_bottom = 280
	ventana.grow_horizontal = Control.GROW_DIRECTION_BOTH
	ventana.grow_vertical = Control.GROW_DIRECTION_BOTH
	var estilo_ventana := _estilo(CREMA, 18)
	estilo_ventana.set_content_margin_all(22)
	estilo_ventana.shadow_color = Color(0, 0, 0, 0.35)
	estilo_ventana.shadow_size = 18
	ventana.add_theme_stylebox_override("panel", estilo_ventana)
	ventana.theme = _tema()
	add_child(ventana)

	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	ventana.add_child(columna)

	var cabecera := HBoxContainer.new()
	columna.add_child(cabecera)
	var titulo := Label.new()
	titulo.text = "Configuración"
	titulo.add_theme_font_size_override("font_size", 30)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabecera.add_child(titulo)
	# El naranja se reserva para lo que quita algo o termina la partida.
	boton_cerrar = _boton("Cerrar (Esc)", TINTA)
	boton_cerrar.pressed.connect(cerrar)
	cabecera.add_child(boton_cerrar)

	pestanas = TabContainer.new()
	pestanas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(pestanas)
	pestanas.add_child(_crear_pestana_sonido())
	pestanas.add_child(_crear_pestana_cuadros())
	var lectura := VBoxContainer.new()
	var interfaz := _margen(lectura)
	interfaz.name = "Lectura"
	pestanas.add_child(interfaz)
	pestanas.add_child(_crear_pestana_objetos())
	var radio := _margen(biblioteca)
	radio.name = "Radio"
	biblioteca.construir(self)
	pestanas.add_child(radio)
	var grandes := CheckBox.new()
	grandes.text = "Texto grande en la guía y los recuerdos"
	grandes.button_pressed = Configuracion.controles_grandes
	grandes.toggled.connect(Configuracion.establecer_controles_grandes)
	grandes.toggled.connect(func(_activo: bool): sonar(CONFIRMAR_AUDIO))
	lectura.add_child(grandes)
	var ejemplo := Label.new()
	ejemplo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ejemplo.text = "Así se verá el texto de tus recuerdos."
	ejemplo.add_theme_color_override("font_color", CREMA)
	var muestra := _estilo(Color("#1d2922"), 10)
	muestra.set_content_margin_all(14)
	ejemplo.add_theme_stylebox_override("normal", muestra)
	lectura.add_child(ejemplo)
	var actualizar_ejemplo := func():
		var escala := maxf(ventana.scale.x, 1.0)
		var fuente := Configuracion.fuente_lectura()
		ejemplo.add_theme_font_size_override("font_size", roundi(fuente / escala))
		grandes.set_pressed_no_signal(Configuracion.controles_grandes)
	Configuracion.guia_cambiada.connect(actualizar_ejemplo)
	get_viewport().size_changed.connect(actualizar_ejemplo, CONNECT_DEFERRED)
	actualizar_ejemplo.call_deferred()
	pestanas.get_tab_bar().focus_mode = Control.FOCUS_ALL
	pestanas.set_tab_icon(PESTANA_SONIDO, Iconos.icono(Iconos.SONIDO))
	pestanas.set_tab_icon(PESTANA_CUADROS, Iconos.icono(Iconos.CUADRO))
	pestanas.tab_changed.connect(func(_indice: int):
		if abierto():
			_avisar("") # Hablaba de la pestaña anterior.
			sonar(FOCO_AUDIO))
	pestanas.set_tab_icon(PESTANA_RADIO, Iconos.icono(Iconos.RADIO))
	pestanas.set_tab_title(PESTANA_SONIDO, "  Sonido  ")
	pestanas.set_tab_title(PESTANA_CUADROS, "  Cuadros  ")

	columna.add_child(editor_voz)
	editor_voz.construir(self)
	editor_voz.terminado.connect(_volver_de_voz)
	editor_voz.voz_cambiada.connect(func(clave: String):
		_novedad_voz = "Voz guardada ✓" if Voz.existe(clave) else "Voz borrada")
	aviso = Label.new()
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(aviso)

func _crear_pestana_sonido() -> Control:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 7)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(caja)
	var margen := _margen(scroll)
	margen.name = "Sonido"

	deslizador_general = _deslizador(caja, "Volumen general", Configuracion.establecer_volumen_general)
	deslizador_musica = _deslizador(caja, "Música de fondo", Configuracion.establecer_volumen_musica)

	deslizador_voz = _deslizador(caja, "Voz de los recuerdos", Configuracion.establecer_volumen_voz)
	deslizador_radio = _deslizador(caja, "Radio", Configuracion.establecer_volumen_radio)
	deslizador_efectos = _deslizador(caja, "Efectos y ambiente", Configuracion.establecer_volumen_efectos)
	casilla_silencio = CheckBox.new()
	casilla_silencio.text = "Silenciar todo"
	casilla_silencio.toggled.connect(Configuracion.establecer_silencio)
	casilla_silencio.toggled.connect(func(_activo: bool): sonar(CONFIRMAR_AUDIO))
	caja.add_child(casilla_silencio)

	caja.add_child(HSeparator.new())
	etiqueta_musica = Label.new()
	etiqueta_musica.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	etiqueta_musica.add_theme_color_override("font_color", Color(0.45, 0.36, 0.3))
	caja.add_child(etiqueta_musica)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	caja.add_child(fila)
	var elegir := _boton("Elegir canción…", VERDE)
	elegir.pressed.connect(_elegir_musica)
	fila.add_child(elegir)
	boton_quitar_musica = _boton("Usar la original", NARANJA)
	_con_pregunta(boton_quitar_musica, "Sí, quitar mi canción", _quitar_musica)
	fila.add_child(boton_quitar_musica)
	return margen

func _crear_pestana_cuadros() -> Control:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 10)
	var margen := _margen(caja)
	margen.name = "Cuadros"

	var explicacion := Label.new()
	explicacion.text = "Elige una imagen, escribe su historia y graba tu voz."
	explicacion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explicacion.add_theme_color_override("font_color", Color(0.45, 0.36, 0.3))
	caja.add_child(explicacion)

	var desplazable := ScrollContainer.new()
	desplazable.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desplazable.follow_focus = true
	desplazable.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caja.add_child(desplazable)
	rejilla = GridContainer.new()
	rejilla.columns = 2
	rejilla.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rejilla.add_theme_constant_override("h_separation", 14)
	rejilla.add_theme_constant_override("v_separation", 14)
	desplazable.add_child(rejilla)

	for datos in Configuracion.CUADROS:
		rejilla.add_child(_crear_ficha(datos))

	boton_restablecer = _boton("Restablecer fotos y textos", NARANJA)
	boton_restablecer.tooltip_text = "Vuelve a las imágenes originales y borra los textos. Las voces se conservan."
	boton_restablecer.size_flags_horizontal = Control.SIZE_SHRINK_END
	_con_pregunta(boton_restablecer, "Sí, borrar las 8 fotos y textos", _restablecer_cuadros)
	caja.add_child(boton_restablecer)
	return margen

func _crear_ficha(datos: Dictionary) -> Control:
	var clave: String = datos["clave"]
	var ficha := PanelContainer.new()
	ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var estilo := _estilo(Color(1, 0.97, 0.9), 12)
	estilo.set_content_margin_all(10)
	estilo.set_border_width_all(1)
	estilo.border_color = Color(0.82, 0.74, 0.62)
	ficha.add_theme_stylebox_override("panel", estilo)

	var contenido := VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 8)
	ficha.add_child(contenido)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	contenido.add_child(fila)

	var miniatura := TextureRect.new()
	miniatura.custom_minimum_size = Vector2(96, 96)
	miniatura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	miniatura.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila.add_child(miniatura)

	var columna := VBoxContainer.new()
	columna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columna.add_theme_constant_override("separation", 4)
	fila.add_child(columna)
	var nombre := Label.new()
	nombre.text = datos["nombre"]
	nombre.add_theme_font_size_override("font_size", 17)
	columna.add_child(nombre)
	var estado := Label.new()
	estado.add_theme_font_size_override("font_size", 15)
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(estado)
	var elegir := _boton("Elegir imagen…", VERDE, 14)
	elegir.accessibility_name = "Elegir imagen para " + str(datos["nombre"])
	elegir.pressed.connect(_elegir_imagen.bind(clave))
	columna.add_child(elegir)
	var quitar := _boton("Usar la original", NARANJA, 14)
	quitar.accessibility_name = "Restaurar imagen de " + str(datos["nombre"])
	quitar.tooltip_text = "Vuelve a la imagen original. El texto y la voz se conservan."
	_con_pregunta(quitar, "Sí, quitar mi imagen", _quitar_imagen.bind(clave))
	columna.add_child(quitar)

	_crear_editor_recuerdo(contenido, datos)
	fichas[clave].merge({"miniatura": miniatura, "estado": estado, "quitar": quitar})
	_actualizar_ficha(clave)
	return ficha

func _crear_pestana_objetos() -> Control:
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	var pestana := _margen(columna)
	pestana.name = "Objetos"
	var ayuda := Label.new()
	ayuda.text = "Elige un objeto. Al recogerlo se mostrará el texto y se escuchará tu voz."
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(ayuda)
	var selector := OptionButton.new()
	selector.name = "ElegirObjeto"
	selector.accessibility_name = "Objeto para personalizar"
	selector.custom_minimum_size.y = 40
	for estado in ["normal", "hover", "pressed", "hover_pressed"]:
		var estilo := _estilo(TINTA.lightened(0.08) if estado != "normal" else TINTA, 8)
		estilo.content_margin_left = 14
		estilo.content_margin_right = 14
		selector.add_theme_stylebox_override(estado, estilo)
	selector.add_theme_stylebox_override("focus", FOCO)
	selector.add_theme_font_size_override("font_size", 17)
	selector.add_theme_color_override("font_color", CREMA)
	selector.get_popup().add_theme_font_size_override("font_size", 17)
	columna.add_child(selector)
	for clave in Configuracion.OBJETOS:
		selector.add_item(Configuracion.OBJETOS[clave])
		selector.set_item_metadata(selector.item_count - 1, clave)
	var lista := ScrollContainer.new()
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lista.follow_focus = true
	columna.add_child(lista)
	selector.item_selected.connect(func(indice: int):
		var clave: String = selector.get_item_metadata(indice)
		# Crear cada ficha al visitarla conserva los borradores al cambiar de objeto.
		for hijo in lista.get_children():
			hijo.hide()
		if not fichas.has(clave):
			var editor := VBoxContainer.new()
			editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
			editor.add_theme_constant_override("separation", 8)
			lista.add_child(editor)
			_crear_editor_recuerdo(editor, {"clave": clave, "nombre": Configuracion.OBJETOS[clave]})
			fichas[clave]["editor"] = editor
		fichas[clave]["editor"].show()
		_actualizar_ficha(clave)
		lista.scroll_vertical = 0)
	selector.item_selected.emit(0)
	return pestana

func _crear_editor_recuerdo(contenido: VBoxContainer, datos: Dictionary) -> void:
	var clave: String = datos.clave
	var cabecera_descripcion := HBoxContainer.new()
	contenido.add_child(cabecera_descripcion)
	var titulo_descripcion := Label.new()
	titulo_descripcion.text = "Texto del recuerdo"
	titulo_descripcion.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo_descripcion.add_theme_font_size_override("font_size", 16)
	cabecera_descripcion.add_child(titulo_descripcion)
	var guardar := _boton("Guardar texto", VERDE, 14)
	guardar.accessibility_name = "Guardar texto de " + str(datos["nombre"])
	guardar.disabled = true
	guardar.pressed.connect(_guardar_descripcion.bind(clave))
	cabecera_descripcion.add_child(guardar)
	var descripcion := TextEdit.new()
	descripcion.custom_minimum_size = Vector2(0, 90)
	descripcion.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	descripcion.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	descripcion.tab_input_mode = false
	descripcion.accessibility_name = "Texto de " + str(datos["nombre"])
	descripcion.placeholder_text = "¿Quién aparece en esta imagen?"
	if Configuracion.OBJETOS.has(clave):
		descripcion.placeholder_text = "¿Qué historia tiene este objeto?"
		descripcion.size_flags_vertical = Control.SIZE_EXPAND_FILL
	elif Configuracion.canciones.es_cancion(clave):
		descripcion.placeholder_text = "¿Qué recuerdo les trae esta canción?"
	descripcion.add_theme_font_size_override("font_size", 16)
	descripcion.add_theme_color_override("font_color", TINTA)
	descripcion.add_theme_color_override("caret_color", TINTA)
	descripcion.add_theme_color_override("font_placeholder_color", Color("#685545"))
	var papel := _estilo(Color(1, 0.99, 0.95), 6)
	papel.set_content_margin_all(8)
	papel.set_border_width_all(1)
	papel.border_color = BORDE
	descripcion.add_theme_stylebox_override("normal", papel)
	descripcion.add_theme_stylebox_override("focus", FOCO)
	contenido.add_child(descripcion)
	descripcion.text_changed.connect(_descripcion_editada.bind(clave))
	var voz := _boton("Grabar voz", VERDE, 15)
	voz.accessibility_name = "Voz de " + str(datos["nombre"])
	voz.pressed.connect(_abrir_voz.bind(clave, datos["nombre"]))
	contenido.add_child(voz)
	fichas[clave] = {"voz": voz, "descripcion": descripcion, "guardar": guardar, "pendiente": false}
	_actualizar_descripcion(clave)

func _abrir_voz(clave: String, nombre: String) -> void:
	if _selector_abierto():
		return
	sonar(CONFIRMAR_AUDIO)
	_novedad_voz = ""
	pestanas.hide()
	aviso.hide()
	# Dentro del editor, Esc vuelve atrás: un solo botón de salida.
	boton_cerrar.hide()
	# El nombre de una canción puede cambiar con su ficha abierta.
	if Configuracion.canciones.es_cancion(clave):
		nombre = Configuracion.canciones.nombre(clave)
	editor_voz.abrir(clave, nombre, fichas[clave]["descripcion"].text)

func _volver_de_voz(clave: String, guardada: bool) -> void:
	pestanas.show()
	boton_cerrar.show()
	sonar(GUARDAR_AUDIO if guardada else CONFIRMAR_AUDIO)
	var texto_guardado := true
	if guardada and fichas[clave]["pendiente"]:
		_guardar_descripcion(clave)
		texto_guardado = Configuracion.error_guardado == OK
	if texto_guardado and not _novedad_voz.is_empty():
		_avisar(_novedad_voz, false)
	_actualizar_ficha(clave)
	fichas[clave]["voz"].grab_focus()

func _descripcion_editada(clave: String) -> void:
	var ficha: Dictionary = fichas[clave]
	ficha["pendiente"] = true
	_cierre_avisado = false
	ficha["guardar"].disabled = false
	ficha["guardar"].text = "Guardar texto"

## La primera pulsación pregunta en el propio botón y la segunda confirma. Salir
## del botón cancela. Pulsar muy seguido no confirma: cada vez reinicia la espera.
func _con_pregunta(boton: Button, pregunta: String, accion: Callable) -> void:
	var normal := boton.text
	boton.pressed.connect(func():
		var ahora := Time.get_ticks_msec()
		if _preguntando != boton:
			_preguntando = boton
			_pregunta_en = ahora
			boton.text = pregunta
			sonar(CONFIRMAR_AUDIO)
		elif ahora - _pregunta_en < Voz.PAUSA_CONFIRMAR:
			_pregunta_en = ahora
		else:
			_preguntando = null
			boton.text = normal
			sonar(CONFIRMAR_AUDIO)
			accion.call())
	boton.focus_exited.connect(func():
		if _preguntando == boton:
			_preguntando = null
			boton.text = normal)

func _quitar_imagen(clave: String) -> void:
	Configuracion.quitar_imagen(clave)
	_avisar_cambio("Imagen original recuperada ✓")

func _quitar_musica() -> void:
	Configuracion.quitar_musica()
	_avisar_cambio("Canción original recuperada ✓")

func _avisar_cambio(hecho: String) -> void:
	if Configuracion.error_guardado == OK:
		_avisar(hecho, false)
	else:
		_avisar("No se pudo guardar el cambio. Revisa si queda espacio en el equipo.")
		sonar(ERROR_AUDIO)

func _restablecer_cuadros() -> void:
	for datos in Configuracion.CUADROS:
		var clave: String = datos.clave
		fichas[clave]["pendiente"] = false
		fichas[clave]["guardar"].text = "Guardar texto"
	Configuracion.restablecer_cuadros()
	for datos in Configuracion.CUADROS:
		_actualizar_descripcion(datos.clave)
	_avisar_cambio("Fotos y textos originales recuperados ✓")

func _guardar_descripcion(clave: String) -> void:
	var ficha: Dictionary = fichas[clave]
	ficha["pendiente"] = false
	Configuracion.establecer_descripcion(clave, ficha["descripcion"].text)
	var guardada := Configuracion.error_guardado == OK
	if not guardada:
		ficha["pendiente"] = true
		ficha["guardar"].disabled = false
	ficha["guardar"].text = "Guardado ✓" if guardada else "Reintentar"
	_avisar("" if guardada else "No se pudo guardar el texto. Revisa si queda espacio en el equipo.")
	sonar(GUARDAR_AUDIO if guardada else ERROR_AUDIO)

func _actualizar_descripcion(clave: String) -> void:
	if not fichas.has(clave):
		return
	var ficha: Dictionary = fichas[clave]
	if ficha["pendiente"]:
		return
	var editor: TextEdit = ficha["descripcion"]
	# Reescribir el mismo texto llenaría el historial de deshacer en cada apertura.
	if editor.text != Configuracion.descripcion(clave):
		editor.set_block_signals(true)
		editor.text = Configuracion.descripcion(clave)
		editor.set_block_signals(false)
	ficha["guardar"].disabled = true

func _crear_dialogo() -> void:
	dialogo = FileDialog.new()
	dialogo.access = FileDialog.ACCESS_FILESYSTEM
	dialogo.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialogo.use_native_dialog = true
	dialogo.process_mode = Node.PROCESS_MODE_ALWAYS
	dialogo.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	dialogo.file_selected.connect(_archivo_elegido)
	dialogo.canceled.connect(func(): _eligiendo = false)
	add_child(dialogo)

# --- Acciones ----------------------------------------------------------------

## Con dos selectores a la vez, la primera foto acabaría en el segundo cuadro.
func _selector_abierto() -> bool:
	if _eligiendo:
		_avisar("Primero elige el archivo o cierra la otra ventana.")
	return _eligiendo

func _elegir_imagen(clave: String) -> void:
	if _selector_abierto():
		return
	_eligiendo = true
	sonar(CONFIRMAR_AUDIO)
	_clave_pendiente = clave
	dialogo.title = "Elegir imagen para el cuadro"
	dialogo.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp, *.bmp, *.tga, *.svg ; Imágenes"])
	dialogo.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	dialogo.popup_file_dialog()

func _elegir_musica() -> void:
	if _selector_abierto():
		return
	_eligiendo = true
	sonar(CONFIRMAR_AUDIO)
	_clave_pendiente = ""
	dialogo.title = "Elegir canción de fondo"
	dialogo.filters = PackedStringArray(["*.mp3, *.ogg, *.wav ; Música"])
	dialogo.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_MUSIC)
	dialogo.popup_file_dialog()

func _archivo_elegido(ruta: String) -> void:
	_eligiendo = false
	var error := Configuracion.asignar_musica(ruta) if _clave_pendiente.is_empty() else Configuracion.asignar_imagen(_clave_pendiente, ruta)
	if error.is_empty():
		_avisar("Canción guardada ✓" if _clave_pendiente.is_empty() else "Imagen guardada ✓", false)
	else:
		_avisar(error)
	sonar(GUARDAR_AUDIO if error.is_empty() else ERROR_AUDIO)

func _actualizar_sonido() -> void:
	deslizador_general.set_value_no_signal(Configuracion.volumen_general * 100)
	deslizador_musica.set_value_no_signal(Configuracion.volumen_musica * 100)
	deslizador_voz.set_value_no_signal(Configuracion.volumen_voz * 100)
	_mostrar_porcentaje(deslizador_voz)
	deslizador_efectos.set_value_no_signal(Configuracion.volumen_efectos * 100)
	_mostrar_porcentaje(deslizador_efectos)
	deslizador_radio.set_value_no_signal(Configuracion.volumen_radio * 100)
	_mostrar_porcentaje(deslizador_radio)
	_mostrar_porcentaje(deslizador_general)
	_mostrar_porcentaje(deslizador_musica)
	casilla_silencio.set_pressed_no_signal(Configuracion.silencio)
	etiqueta_musica.text = "Música de fondo · " + Configuracion.nombre_musica()
	boton_quitar_musica.disabled = Configuracion.musica_personal.is_empty()

func _actualizar_ficha(clave: String) -> void:
	if not fichas.has(clave):
		return
	var ficha: Dictionary = fichas[clave]
	fichas[clave]["voz"].text = "Escuchar o cambiar voz" if Voz.existe(clave) else "Grabar voz"
	if not ficha.has("miniatura"):
		return
	var personal := Configuracion.textura(clave)
	ficha["miniatura"].texture = personal if personal else _predeterminada(clave)
	var elegida := Configuracion.imagenes.has(clave)
	var ilegible := elegida and personal == null
	ficha["estado"].text = "No se pudo abrir tu imagen" if ilegible else ("Tu imagen" if elegida else "Imagen original")
	ficha["estado"].add_theme_color_override("font_color", ROJO if ilegible else (VERDE if elegida else Color("#685545")))
	ficha["quitar"].disabled = not elegida

## Busca la textura original de la fotografía dentro de la escena del cuadro.
func _predeterminada(clave: String) -> Texture2D:
	if _predeterminadas.has(clave):
		return _predeterminadas[clave]
	var textura: Texture2D = null
	var escena := load(clave) as PackedScene
	if escena:
		var cuadro := escena.instantiate()
		for nodo in cuadro.find_children("*", "MeshInstance3D", true, false):
			var malla := (nodo as MeshInstance3D).mesh
			if malla == null:
				continue
			for i in malla.get_surface_count():
				var material := malla.surface_get_material(i) as StandardMaterial3D
				if material and _es_fotografia(material):
					textura = material.albedo_texture
		cuadro.free()
	_predeterminadas[clave] = textura
	return textura

static func _es_fotografia(material: Material) -> bool:
	return material.resource_name.begins_with("Recuerdo fotografico") or material.resource_name.begins_with("Crayones sobre papel")

# --- Utilidades de interfaz --------------------------------------------------

func _deslizador(padre: Control, texto: String, al_cambiar: Callable) -> HSlider:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 14)
	padre.add_child(fila)
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.custom_minimum_size.x = 194
	fila.add_child(etiqueta)
	var deslizador := HSlider.new()
	deslizador.accessibility_name = texto
	deslizador.min_value = 0
	deslizador.max_value = 100
	deslizador.step = 1
	deslizador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deslizador.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(deslizador)
	# HSlider no dibuja el borde de foco de los botones.
	deslizador.focus_entered.connect(func():
		etiqueta.text = "▶ " + texto
		etiqueta.add_theme_color_override("font_color", VERDE))
	deslizador.focus_exited.connect(func():
		etiqueta.text = texto
		etiqueta.remove_theme_color_override("font_color"))
	var porcentaje := Label.new()
	porcentaje.custom_minimum_size.x = 64
	porcentaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fila.add_child(porcentaje)
	deslizador.set_meta("porcentaje", porcentaje)
	deslizador.value_changed.connect(func(valor: float) -> void:
		al_cambiar.call(valor / 100.0)
		_mostrar_porcentaje(deslizador))
	return deslizador

func _mostrar_porcentaje(deslizador: HSlider) -> void:
	(deslizador.get_meta("porcentaje") as Label).text = "%d %%" % roundi(deslizador.value)

func _margen(hijo: Control) -> MarginContainer:
	var margen := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 14)
	margen.add_child(hijo)
	return margen

func _boton(texto: String, color: Color, tamano := 17) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.focus_mode = Control.FOCUS_ALL
	boton.add_theme_font_size_override("font_size", maxi(16, tamano))
	for estado in ["font_color", "font_hover_color", "font_pressed_color"]:
		boton.add_theme_color_override(estado, Color(1, 0.97, 0.9))
	boton.add_theme_color_override("font_disabled_color", Color("#564738"))
	var normal := _estilo(color, 10)
	var encima := _estilo(color.lightened(0.05), 10)
	var apagado := _estilo(Color("#ded4c3"), 10)
	for estilo in [normal, encima, apagado]:
		estilo.content_margin_left = 14
		estilo.content_margin_right = 14
		estilo.content_margin_top = 6
		estilo.content_margin_bottom = 6
	boton.add_theme_stylebox_override("normal", normal)
	boton.add_theme_stylebox_override("hover", encima)
	boton.add_theme_stylebox_override("pressed", encima)
	boton.add_theme_stylebox_override("disabled", apagado)
	return boton

func _estilo(color: Color, radio: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.set_corner_radius_all(radio)
	return estilo

func _tema() -> Theme:
	var tema := Theme.new()
	tema.default_font_size = 17
	for tipo in ["Button", "TextEdit"]:
		tema.set_stylebox("focus", tipo, FOCO)
	tema.set_color("font_focus_color", "CheckBox", TINTA)
	for tipo in ["Label", "CheckBox"]:
		tema.set_color("font_color", tipo, TINTA)
	tema.set_color("font_hover_color", "CheckBox", TINTA)
	tema.set_color("font_pressed_color", "CheckBox", TINTA)
	tema.set_color("font_hover_pressed_color", "CheckBox", TINTA)
	tema.set_color("font_selected_color", "TabContainer", CREMA)
	tema.set_color("font_unselected_color", "TabContainer", CREMA)
	tema.set_color("font_hovered_color", "TabContainer", CREMA)
	tema.set_stylebox("tab_selected", "TabContainer", _estilo_pestana(VERDE))
	tema.set_stylebox("tab_unselected", "TabContainer", _estilo_pestana(Color(0.34, 0.30, 0.26)))
	# TabContainer impone sus estilos a la barra; el foco también va aquí.
	tema.set_stylebox("tab_focus", "TabContainer", FOCO)
	tema.set_stylebox("tab_hovered", "TabContainer", _estilo_pestana(Color(0.39, 0.34, 0.29)))
	var panel := _estilo(Color(0.95, 0.89, 0.78), 10)
	tema.set_stylebox("panel", "TabContainer", panel)
	# El borde oscuro sigue siendo visible sobre el papel claro.
	var borde := FOCO.duplicate() as StyleBoxFlat
	borde.border_color = TINTA
	borde.shadow_size = 0
	borde.set_expand_margin_all(2)
	tema.set_stylebox("focus", "CheckBox", borde)
	var marca := GradientTexture2D.new()
	marca.width = 22
	marca.height = 22
	marca.fill = GradientTexture2D.FILL_RADIAL
	marca.fill_from = Vector2(0.5, 0.5)
	marca.fill_to = Vector2(1.0, 0.5)
	marca.gradient = Gradient.new()
	marca.gradient.offsets = PackedFloat32Array([0.0, 0.61, 0.66, 0.88, 0.98])
	marca.gradient.colors = PackedColorArray([CREMA, CREMA, TINTA, TINTA, Color(TINTA, 0)])
	tema.set_icon("grabber", "HSlider", marca)
	tema.set_icon("grabber_highlight", "HSlider", marca)
	var pista := _estilo(BORDE, 4)
	pista.content_margin_top = 4
	pista.content_margin_bottom = 4
	tema.set_stylebox("slider", "HSlider", pista)
	var lleno := _estilo(VERDE, 4)
	tema.set_stylebox("grabber_area", "HSlider", lleno)
	tema.set_stylebox("grabber_area_highlight", "HSlider", lleno)
	return tema

func _estilo_pestana(color: Color) -> StyleBoxFlat:
	var estilo := _estilo(color, 0)
	estilo.corner_radius_top_left = 10
	estilo.corner_radius_top_right = 10
	estilo.content_margin_left = 12
	estilo.content_margin_right = 12
	estilo.content_margin_top = 6
	estilo.content_margin_bottom = 6
	return estilo
