extends VBoxContainer
## Atajos de exploración y de inspección, junto al borde de la pantalla.

const EXPLORACION := [
	["↑ ↓", "Avanzar / retroceder"],
	["← →", "Girar"],
	["Shift", "Correr"],
	["E", "Recoger / observar / radio"],
	["E / Q", "Colocar"],
	["F", "Sentarse / levantarse"],
	["G", "Abrir / cerrar puerta"],
]
const INSPECCION := [
	["↑ ↓ ← →", "Girar cuadro"],
	["Z / X", "Acercar / alejar"],
	["E / Q / Esc", "Devolver"],
]

const MARGEN := 12

@onready var panel: PanelContainer = get_node("../../..")

var inspeccion := false

func _ready() -> void:
	panel.minimum_size_changed.connect(_ajustar_altura)
	add_theme_constant_override("separation", 1)
	_actualizar()

func mostrar_inspeccion(valor: bool) -> void:
	if inspeccion != valor:
		inspeccion = valor
		_actualizar()

func _actualizar() -> void:
	for fila in get_children():
		remove_child(fila)
		fila.queue_free()
	for atajo in (INSPECCION if inspeccion else EXPLORACION):
		var fila := HBoxContainer.new()
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fila)
		var tecla := Label.new()
		tecla.text = atajo[0]
		tecla.custom_minimum_size.x = 82 if inspeccion else 48
		tecla.add_theme_color_override("font_color", Color("#f3d997"))
		fila.add_child(tecla)
		var accion := Label.new()
		accion.text = atajo[1]
		fila.add_child(accion)

	# Las manos entran por abajo al levantar el cuadro.
	var esquina := Control.PRESET_TOP_LEFT if inspeccion else Control.PRESET_BOTTOM_LEFT
	panel.set_anchors_preset(esquina)
	panel.offset_left = MARGEN
	panel.grow_vertical = Control.GROW_DIRECTION_END if inspeccion else Control.GROW_DIRECTION_BEGIN
	panel.offset_right = 234 if inspeccion else 260
	_ajustar_altura()

func _ajustar_altura() -> void:
	# La indicación puede ocupar menos líneas cuando recibe su ancho definitivo.
	var altura := panel.get_combined_minimum_size().y
	panel.offset_top = MARGEN if inspeccion else -MARGEN - altura
	panel.offset_bottom = MARGEN + altura if inspeccion else -MARGEN
