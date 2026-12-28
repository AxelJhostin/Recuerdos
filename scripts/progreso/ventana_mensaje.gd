extends CanvasLayer
## Ventana sencilla con un texto y varios botones. La usan la bienvenida, la
## confirmación de un nuevo recorrido y la vista final.

const Menu := preload("res://scripts/menu_configuracion.gd")
## Evita que una pulsación repetida responda antes de poder leer.
const PAUSA := 400

var fondo := ColorRect.new()
var titulo := Label.new()
var texto := Label.new()
var botones := VBoxContainer.new()
var columna := VBoxContainer.new()
var _al_escapar: Callable
var _abierta_en := 0
var _foco_anterior: Control

func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color(0.08, 0.06, 0.05, 0.6)
	fondo.hide()
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	var panel := PanelContainer.new()
	panel.theme = MenuConfiguracion._tema()
	var papel := MenuConfiguracion._estilo(Menu.CREMA, 20)
	papel.set_content_margin_all(26)
	papel.shadow_size = 12
	papel.shadow_color = Color(0, 0, 0, 0.25)
	panel.add_theme_stylebox_override("panel", papel)
	centro.add_child(panel)
	columna.add_theme_constant_override("separation", 16)
	panel.add_child(columna)
	for etiqueta: Label in [titulo, texto]:
		etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		columna.add_child(etiqueta)
	botones.add_theme_constant_override("separation", 10)
	columna.add_child(botones)
	get_viewport().size_changed.connect(_ajustar)

func abierta() -> bool:
	return fondo.visible

## «opciones» es una lista de [texto, color, acción]. La primera recibe el foco.
## Cada acción decide si cierra la ventana.
func abrir(nuevo_titulo: String, nuevo_texto: String, opciones: Array, al_escapar: Callable) -> void:
	if not abierta():
		_foco_anterior = get_viewport().gui_get_focus_owner()
	titulo.text = nuevo_titulo
	texto.text = nuevo_texto
	_al_escapar = al_escapar
	_abierta_en = Time.get_ticks_msec()
	for boton in botones.get_children():
		botones.remove_child(boton)
		boton.queue_free()
	for opcion in opciones:
		var boton: Button = MenuConfiguracion._boton(opcion[0], opcion[1], 19)
		boton.custom_minimum_size.y = 48
		boton.pressed.connect(_pulsar.bind(opcion[2]))
		botones.add_child(boton)
	# El foco no debe salir hacia los botones que quedan detrás.
	var total := botones.get_child_count()
	for i in total:
		var boton: Button = botones.get_child(i)
		var anterior := boton.get_path_to(botones.get_child((i - 1 + total) % total))
		var siguiente := boton.get_path_to(botones.get_child((i + 1) % total))
		boton.focus_previous = anterior
		boton.focus_neighbor_top = anterior
		boton.focus_next = siguiente
		boton.focus_neighbor_bottom = siguiente
		boton.focus_neighbor_left = NodePath(".")
		boton.focus_neighbor_right = NodePath(".")
	fondo.show()
	_ajustar()
	(botones.get_child(0) as Button).grab_focus()

func cerrar() -> void:
	fondo.hide()
	if is_instance_valid(_foco_anterior) and _foco_anterior.is_visible_in_tree():
		_foco_anterior.grab_focus()
	_foco_anterior = null

func _pulsar(accion: Callable) -> void:
	if abierta() and Time.get_ticks_msec() - _abierta_en >= PAUSA:
		MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)
		accion.call()

func _input(event: InputEvent) -> void:
	if abierta() and not MenuConfiguracion.abierto() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not event.is_echo():
			_pulsar(_al_escapar)

func _ajustar() -> void:
	var fuente := Configuracion.fuente_lectura()
	columna.custom_minimum_size.x = minf(get_viewport().get_visible_rect().size.x - 100, fuente * 25.0)
	titulo.add_theme_font_size_override("font_size", fuente + 8)
	texto.add_theme_font_size_override("font_size", fuente + 2)
	for boton: Button in botones.get_children():
		boton.add_theme_font_size_override("font_size", fuente + 2)
