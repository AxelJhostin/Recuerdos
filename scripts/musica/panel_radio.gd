extends CanvasLayer
## Mandos de la radio, abajo a la derecha. Se ven solo junto a ella, o mientras
## se lee el recuerdo de una canción. La lectura de cuadros y objetos está
## arriba a la derecha y tiene prioridad: el texto de la canción se retira.

const Menu := preload("res://scripts/menu_configuracion.gd")
const Iconos := preload("res://interfaz/pictogramas.gd")
const DORADO := Color("#f3d997")
const PAPEL := Color("#f5f1e6")
const TECLAS_ANTERIOR := [KEY_1, KEY_KP_1]
const TECLAS_SIGUIENTE := [KEY_2, KEY_KP_2]

var radio: Node3D
var panel := PanelContainer.new()
var icono := TextureRect.new()
var titulo := Label.new()
var posicion := Label.new()
var texto := Label.new()
var voz := Label.new()
var fila := HFlowContainer.new()
var anterior := Button.new()
var encender := Button.new()
var siguiente := Button.new()
var _ritmo := Timer.new()
var _leer_hasta := 0

func _ready() -> void:
	layer = 4
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.075, 0.105, 0.087, 0.92)
	estilo.border_color = Color(0.75, 0.70, 0.52, 0.7)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", estilo)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.minimum_size_changed.connect(_colocar, CONNECT_DEFERRED)
	panel.hide()
	add_child(panel)
	var columna := VBoxContainer.new()
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna.add_theme_constant_override("separation", 8)
	panel.add_child(columna)
	var cabecera := HBoxContainer.new()
	cabecera.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cabecera.add_theme_constant_override("separation", 10)
	columna.add_child(cabecera)
	icono.texture = Iconos.icono(Iconos.RADIO)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cabecera.add_child(icono)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titulo.max_lines_visible = 2
	titulo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	titulo.add_theme_color_override("font_color", PAPEL)
	cabecera.add_child(titulo)
	texto.max_lines_visible = 8
	texto.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for etiqueta: Label in [titulo, texto]:
		etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for etiqueta: Label in [posicion, texto, voz]:
		etiqueta.add_theme_color_override("font_color", PAPEL if etiqueta == texto else DORADO)
		columna.add_child(etiqueta)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_theme_constant_override("h_separation", 8)
	fila.add_theme_constant_override("v_separation", 8)
	columna.add_child(fila)
	anterior.text = "1 · Anterior"
	siguiente.text = "2 · Siguiente"
	for boton: Button in [anterior, siguiente, encender]:
		# Sin foco: las flechas y Tab son del juego.
		boton.focus_mode = Control.FOCUS_NONE
		# Actúa al pulsar. Si esperara a soltar, un temblor que saque el puntero,
		# un cambio de objetivo o el final de la canción anularían el clic.
		boton.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		boton.add_theme_color_override("font_color", DORADO)
		for estado in ["normal", "hover", "pressed"]:
			var forma: StyleBoxFlat = MenuConfiguracion._estilo(Color(1, 1, 1, 0.08) if estado == "normal" else Menu.VERDE, 8)
			forma.set_content_margin_all(7)
			forma.content_margin_left = 12
			forma.content_margin_right = 12
			boton.add_theme_stylebox_override(estado, forma)
		fila.add_child(boton)
	anterior.pressed.connect(func(): radio.anterior())
	siguiente.pressed.connect(func(): radio.siguiente())
	encender.pressed.connect(func(): radio.usar())
	radio.cambio.connect(_actualizar)
	Configuracion.guia_cambiada.connect(_ajustar)
	Configuracion.descripcion_cambiada.connect(func(_clave): _actualizar())
	get_viewport().size_changed.connect(_ajustar)
	# La guía elige el objetivo cinco veces por segundo; no hace falta más.
	_ritmo.wait_time = 0.2
	_ritmo.autostart = true
	_ritmo.timeout.connect(_actualizar)
	add_child(_ritmo)
	_ajustar()

## La radio es lo que se usaría ahora mismo con E.
func es_objetivo() -> bool:
	var escena := get_tree().current_scene
	var area: Variant = escena.get("objetivo_visible") if escena else null
	return is_instance_valid(area) and area.get_parent() == radio

func mostrar_texto() -> void:
	# Tiempo de lectura tranquila. Con voz, al menos hasta que termine.
	_leer_hasta = Time.get_ticks_msec() + 8000 + radio.texto_recuerdo().length() * 100
	_actualizar()

func dejar_de_leer() -> void:
	_leer_hasta = 0

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.is_command_or_control_pressed():
		return
	if radio.actual < 0 or not es_objetivo() or _inspeccionando():
		return
	if event.physical_keycode in TECLAS_ANTERIOR:
		radio.anterior()
	elif event.physical_keycode in TECLAS_SIGUIENTE:
		radio.siguiente()
	elif event.physical_keycode == KEY_R and not _leyendo_otro():
		radio.repetir_recuerdo()
	else:
		return
	get_viewport().set_input_as_handled()

func _lectura() -> CanvasLayer:
	var inspeccion: Variant = get_tree().current_scene.get("inspeccion") if get_tree().current_scene else null
	return inspeccion.lectura if is_instance_valid(inspeccion) else null

func _inspeccionando() -> bool:
	var inspeccion: Variant = get_tree().current_scene.get("inspeccion") if get_tree().current_scene else null
	return is_instance_valid(inspeccion) and inspeccion.activo

func _leyendo_otro() -> bool:
	var lectura := _lectura()
	return lectura != null and lectura.panel.visible

func _actualizar() -> void:
	if not is_inside_tree() or not is_node_ready():
		return
	var encendida: bool = radio.actual >= 0
	var cerca := es_objetivo()
	var recuerdo: String = radio.texto_recuerdo()
	var hay_voz: bool = radio.hay_voz()
	var narrando: bool = radio.narracion.playing or not radio.espera.is_stopped()
	var leyendo: bool = encendida and not recuerdo.is_empty() and not _leyendo_otro() and (narrando or Time.get_ticks_msec() < _leer_hasta)
	panel.visible = (cerca or leyendo or encendida and narrando) and not _inspeccionando()
	if not panel.visible:
		return
	titulo.text = "Suena: " + radio.titulo() if encendida else "Radio apagada"
	var varias: bool = encendida and radio.lista.size() > 1
	posicion.visible = varias and cerca
	posicion.text = "Canción %d de %d" % [radio.actual + 1, radio.lista.size()]
	texto.visible = leyendo
	texto.text = recuerdo
	voz.visible = encendida and (hay_voz or not recuerdo.is_empty() and cerca)
	if hay_voz and Configuracion.voz_apagada():
		voz.text = "Sonido apagado (K)"
	elif narrando:
		voz.text = "Voz sonando"
	else:
		voz.text = "R · Repetir voz" if hay_voz else "R · Leer su recuerdo"
		voz.visible = voz.visible and cerca and not leyendo and not _leyendo_otro()
	anterior.visible = varias
	siguiente.visible = varias
	encender.text = "E · Apagar" if encendida else "E · Encender"
	fila.visible = cerca

func _ajustar() -> void:
	var fuente := Configuracion.fuente_lectura()
	var ancho := minf(get_viewport().get_visible_rect().size.x * 0.34, fuente * 18.0)
	icono.custom_minimum_size = Vector2.ONE * (fuente + 13)
	titulo.custom_minimum_size.x = ancho - icono.custom_minimum_size.x - 34.0
	texto.custom_minimum_size.x = ancho - 24.0
	fila.custom_minimum_size.x = ancho - 24.0
	for control: Control in [titulo, posicion, texto, voz, anterior, siguiente, encender]:
		control.add_theme_font_size_override("font_size", fuente)
	_actualizar()
	_colocar()

func _colocar() -> void:
	panel.reset_size()
	var alto := panel.get_combined_minimum_size()
	panel.offset_left = -12.0 - alto.x
	panel.offset_top = -12.0 - alto.y
	panel.offset_right = -12.0
	panel.offset_bottom = -12.0
