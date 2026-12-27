extends VBoxContainer
## Atajos de exploración y de inspección, junto al borde de la pantalla.

const Iconos := preload("res://interfaz/pictogramas.gd")

const EXPLORACION := [
	["↑ ↓", "Avanzar / retroceder", Iconos.CAMINAR],
	["← →", "Girar", Iconos.GIRAR],
	["Shift", "Correr", Iconos.CORRER],
	["E", "Interactuar", Iconos.MANO],
	["E / Q", "Colocar", Iconos.COLOCAR],
	["F", "Sentarse / levantarse", Iconos.ASIENTO],
	["G", "Abrir / cerrar puerta", Iconos.PUERTA],
]
const INSPECCION := [
	["↑ ↓ ← →", "Girar cuadro", Iconos.CUADRO],
	["Z / X", "Acercar / alejar", Iconos.ZOOM],
	["E / Q / Esc", "Devolver", Iconos.VOLVER],
]

const MARGEN := 12

@onready var panel: PanelContainer = get_node("../../..")

var inspeccion := false
var icono_interaccion: TextureRect
var tipo_interaccion := Iconos.MANO

func mostrar_accion(tipo: int) -> void:
	if tipo_interaccion != tipo:
		tipo_interaccion = tipo
		if is_instance_valid(icono_interaccion):
			icono_interaccion.texture = Iconos.icono(tipo)

func _ready() -> void:
	Configuracion.guia_cambiada.connect(_actualizar)
	panel.minimum_size_changed.connect(_ajustar_altura)
	get_viewport().size_changed.connect(_actualizar)
	add_theme_constant_override("separation", 1)
	_actualizar()

func mostrar_inspeccion(valor: bool) -> void:
	if inspeccion != valor:
		inspeccion = valor
		_actualizar()

func _actualizar() -> void:
	var grande := Configuracion.controles_grandes
	var pequena := get_window().size.x < 1000
	var fuente := (22 if grande else 19) if pequena else (20 if grande else 17)
	get_node("../Indicacion").add_theme_font_size_override("font_size", fuente)
	get_node("../TituloControles").add_theme_font_size_override("font_size", fuente if pequena else fuente - 2)
	icono_interaccion = null
	for fila in get_children():
		remove_child(fila)
		fila.queue_free()
	for atajo in (INSPECCION if inspeccion else EXPLORACION):
		var fila := HBoxContainer.new()
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_theme_constant_override("separation", 7)
		add_child(fila)
		var icono := TextureRect.new()
		if atajo[2] == Iconos.MANO:
			icono_interaccion = icono
			icono.texture = Iconos.icono(tipo_interaccion)
		else:
			icono.texture = Iconos.icono(atajo[2])
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.custom_minimum_size = Vector2.ONE * (fuente + (10 if pequena else 4))
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(icono)
		var tecla := Label.new()
		tecla.text = atajo[0]
		tecla.custom_minimum_size.x = ceilf(fuente * (5.0 if inspeccion else 2.85))
		tecla.add_theme_color_override("font_color", Color("#f3d997"))
		tecla.add_theme_font_size_override("font_size", fuente)
		fila.add_child(tecla)
		var accion := Label.new()
		accion.text = atajo[1]
		accion.add_theme_font_size_override("font_size", fuente)
		fila.add_child(accion)

	# Las manos entran por abajo al levantar el cuadro.
	var esquina := Control.PRESET_TOP_LEFT if inspeccion else Control.PRESET_BOTTOM_LEFT
	panel.set_anchors_preset(esquina)
	panel.offset_left = MARGEN
	panel.grow_vertical = Control.GROW_DIRECTION_END if inspeccion else Control.GROW_DIRECTION_BEGIN
	panel.offset_right = MARGEN + fuente * (15 if inspeccion else 16)
	_ajustar_altura()

func _ajustar_altura() -> void:
	# La indicación puede ocupar menos líneas cuando recibe su ancho definitivo.
	var altura := panel.get_combined_minimum_size().y
	panel.offset_top = MARGEN if inspeccion else -MARGEN - altura
	panel.offset_bottom = MARGEN + altura if inspeccion else -MARGEN
