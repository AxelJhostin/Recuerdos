extends VBoxContainer
## Presenta cada atajo como una tecla y adapta la guía a la inspección.

var teclas: Array[HBoxContainer] = []
var acciones: Array[Label] = []
var inspeccion := false

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 6:
		var fila := HBoxContainer.new()
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_theme_constant_override("separation", 12)
		add_child(fila)
		var atajos := HBoxContainer.new()
		atajos.custom_minimum_size.x = 134
		atajos.add_theme_constant_override("separation", 4)
		atajos.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(atajos)
		teclas.append(atajos)
		var accion := Label.new()
		accion.add_theme_font_size_override("font_size", 18)
		accion.add_theme_color_override("font_color", Color("#eee8db"))
		accion.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(accion)
		acciones.append(accion)
	_actualizar()

func mostrar_inspeccion(valor: bool) -> void:
	if inspeccion == valor:
		return
	inspeccion = valor
	_actualizar()

func _actualizar() -> void:
	var filas := [
		[["↑", "↓", "←", "→"], "Caminar"],
		[["Shift"], "Mantener para correr"],
		[["Clic der."], "Mirar alrededor"],
		[["E"], "Recoger / observar"],
		[["E", "Q"], "Colocar objeto"],
		[["F"], "Sentarse / levantarse"],
	]
	if inspeccion:
		filas = [
			[["Clic der."], "Girar cuadro"],
			[["Rueda"], "Acercar / alejar"],
			[["E", "Q", "Esc"], "Devolver cuadro"],
			[["↑", "↓", "←", "→"], "Movimiento en pausa"],
		]
	for i in teclas.size():
		teclas[i].get_parent().visible = i < filas.size()
		if i >= filas.size():
			continue
		for hijo in teclas[i].get_children():
			teclas[i].remove_child(hijo)
			hijo.queue_free()
		for nombre in filas[i][0]:
			var tecla := Label.new()
			tecla.text = nombre
			tecla.custom_minimum_size = Vector2(29, 28)
			tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tecla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tecla.add_theme_font_size_override("font_size", 17)
			tecla.add_theme_color_override("font_color", Color("#e7d4a6"))
			var fondo := StyleBoxFlat.new()
			fondo.bg_color = Color("#3d4740")
			fondo.border_color = Color(0.75, 0.78, 0.67, 0.25)
			fondo.set_border_width_all(1)
			fondo.set_corner_radius_all(5)
			fondo.content_margin_left = 7
			fondo.content_margin_right = 7
			tecla.add_theme_stylebox_override("normal", fondo)
			tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
			teclas[i].add_child(tecla)
		acciones[i].text = filas[i][1]
