extends CanvasLayer
## Pertenece al nivel. Configuración se abre encima y conserva la pausa.
const INICIO := "res://escenas/seleccion_personaje.tscn"
const Menu := preload("res://scripts/menu_configuracion.gd")

var acceso := Button.new()
var fondo := ColorRect.new()
var opciones := VBoxContainer.new()
var confirmacion := VBoxContainer.new()
var titulo := Label.new()
var aviso := Label.new()
var continuar: Button
var cancelar: Button
var volver: Button
var salir: Button
var destino: Button
var confirmar: Button
var en_pausa := false

func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	acceso.text = "Pausa (P)"
	acceso.focus_mode = Control.FOCUS_NONE
	acceso.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	acceso.offset_left = -212
	acceso.offset_right = -102
	acceso.offset_top = 16
	acceso.offset_bottom = 68
	for estado in ["normal", "hover", "pressed"]:
		var color := Color(0.17, 0.13, 0.11, 0.78) if estado == "normal" else Menu.VERDE
		acceso.add_theme_stylebox_override(estado, MenuConfiguracion._estilo(color, 26))
	acceso.pressed.connect(_pausar)
	add_child(acceso)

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
	papel.set_content_margin_all(22)
	papel.shadow_size = 12
	papel.shadow_color = Color(0, 0, 0, 0.25)
	panel.add_theme_stylebox_override("panel", papel)
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.custom_minimum_size.x = 320
	columna.add_theme_constant_override("separation", 14)
	panel.add_child(columna)
	titulo.text = "Partida en pausa"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(titulo)
	for lista in [opciones, confirmacion]:
		lista.add_theme_constant_override("separation", 10)
		columna.add_child(lista)
	continuar = _opcion(opciones, "Continuar", Menu.VERDE, _reanudar)
	_opcion(opciones, "Configuración", Menu.TINTA, MenuConfiguracion.abrir)
	volver = _opcion(opciones, "Volver al inicio", Menu.TINTA, _preguntar.bind(false))
	salir = _opcion(opciones, "Salir del juego", Menu.NARANJA, _preguntar.bind(true))
	aviso.text = "Tu recorrido terminará. Tus fotos, textos y voces guardados se conservan."
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirmacion.add_child(aviso)
	cancelar = _opcion(confirmacion, "No, quedarme", Menu.VERDE, _cancelar)
	confirmar = _opcion(confirmacion, "Sí, salir", Menu.NARANJA, _confirmar)
	confirmacion.hide()
	MenuConfiguracion.ventana.visibility_changed.connect(_actualizar)
	get_viewport().size_changed.connect(_ajustar_texto)
	_ajustar_texto()

## Compensa la reducción del lienzo en ventanas pequeñas, como la guía.
func _ajustar_texto() -> void:
	var extra := 6 if get_window().size.x < 1000 else 0
	acceso.add_theme_font_size_override("font_size", 23 if extra else 19)
	acceso.offset_left = -232 if extra else -212
	titulo.add_theme_font_size_override("font_size", 26 + extra)
	aviso.add_theme_font_size_override("font_size", 17 + extra)
	for boton: Button in opciones.get_children() + confirmacion.find_children("*", "Button", false, false):
		boton.add_theme_font_size_override("font_size", 19 + extra)

func _opcion(lista: VBoxContainer, texto: String, color: Color, accion: Callable) -> Button:
	var boton := MenuConfiguracion._boton(texto, color, 19)
	boton.custom_minimum_size.y = 46
	boton.pressed.connect(accion)
	lista.add_child(boton)
	return boton

func _unhandled_key_input(event: InputEvent) -> void:
	if MenuConfiguracion.abierto() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if not event.is_action_pressed("ui_cancel") and event.keycode != KEY_P:
		return
	get_viewport().set_input_as_handled()
	if not en_pausa:
		_pausar()
	elif confirmacion.visible:
		_cancelar()
	else:
		_reanudar()

func _actualizar() -> void:
	var ajustes := MenuConfiguracion.abierto()
	acceso.visible = not ajustes and not en_pausa
	fondo.visible = not ajustes and en_pausa
	if not ajustes:
		MenuConfiguracion.boton_engranaje.visible = not en_pausa

func _pausar() -> void:
	if get_tree().paused:
		return
	en_pausa = true
	get_tree().paused = true
	_actualizar()
	continuar.grab_focus()
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)

func _reanudar() -> void:
	en_pausa = false
	get_tree().paused = false
	_actualizar()
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)

func _preguntar(cerrar: bool) -> void:
	destino = salir if cerrar else volver
	titulo.text = "¿Salir del juego?" if cerrar else "¿Volver al inicio?"
	confirmar.text = "Sí, salir" if cerrar else "Sí, volver"
	opciones.hide()
	confirmacion.show()
	cancelar.grab_focus()
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)

func _cancelar() -> void:
	titulo.text = "Partida en pausa"
	confirmacion.hide()
	opciones.show()
	destino.grab_focus()
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)

func _confirmar() -> void:
	if destino == salir:
		# El servidor de audio libera las reproducciones en su siguiente mezcla.
		set_process_unhandled_key_input(false)
		MenuConfiguracion.set_process_input(false)
		confirmacion.hide()
		titulo.text = "Cerrando el juego…"
		var arbol_actual := get_tree()
		for tipo in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
			for audio in arbol_actual.root.find_children("*", tipo, true, false):
				audio.stop()
		await arbol_actual.create_timer(0.2, true, false, true).timeout
		arbol_actual.quit()
		return
	var arbol := get_tree()
	var error := arbol.change_scene_to_file(INICIO)
	if error == OK:
		arbol.paused = false
		MenuConfiguracion.boton_engranaje.show()
	else:
		aviso.text = "No se pudo abrir el inicio. Pulsa «No, quedarme» para seguir jugando."
