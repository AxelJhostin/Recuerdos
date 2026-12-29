extends CanvasLayer
## Pertenece al nivel. Configuración se abre encima y conserva la pausa.
const INICIO := "res://escenas/seleccion_personaje.tscn"
const Menu := preload("res://scripts/menu_configuracion.gd")
const Album := preload("res://scripts/album/album.gd")
const PanelObjetivo := preload("res://scripts/progreso/panel_objetivo.gd")
const PanelActividades := preload("res://scripts/progreso/panel_actividades.gd")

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
var objetivo := PanelObjetivo.new()
var actividades := PanelActividades.new()
var ver_actividades: Button
var _directo := false  # Se abrió la lista sin pasar por la pausa.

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
	_opcion(opciones, "Álbum de recuerdos", Menu.TINTA, Album.abrir.bind(self))
	ver_actividades = _opcion(opciones, "Actividades", Menu.TINTA, abrir_actividades)
	ver_actividades.visible = Objetivos.activo
	volver = _opcion(opciones, "Volver al inicio", Menu.TINTA, _preguntar.bind(false))
	salir = _opcion(opciones, "Salir del juego", Menu.NARANJA, _preguntar.bind(true))
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirmacion.add_child(aviso)
	cancelar = _opcion(confirmacion, "No, quedarme", Menu.VERDE, _cancelar)
	confirmar = _opcion(confirmacion, "Sí, salir", Menu.NARANJA, _confirmar)
	confirmacion.hide()
	columna.add_child(actividades)
	actividades.hide()
	actividades.volver.pressed.connect(_cerrar_actividades)
	actividades.terminar_pedido.connect(_terminar_recorrido)
	objetivo.pausa = self
	add_child(objetivo)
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
	elif actividades.visible:
		_cerrar_actividades()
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

func abrir_actividades(directo := false) -> void:
	if directo:
		_pausar()
		if not en_pausa:
			return
	else:
		MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)
	_directo = directo
	titulo.text = "Actividades"
	opciones.hide()
	actividades.abrir()

func _cerrar_actividades() -> void:
	actividades.hide()
	titulo.text = "Partida en pausa"
	opciones.show()
	if _directo:
		_reanudar()
	else:
		ver_actividades.grab_focus()
		MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)

func _terminar_recorrido() -> void:
	_directo = true
	_cerrar_actividades()
	Objetivos.terminar_recorrido()
	objetivo.pedir_final()

func _preguntar(cerrar: bool) -> void:
	destino = salir if cerrar else volver
	titulo.text = "¿Salir del juego?" if cerrar else "¿Volver al inicio?"
	confirmar.text = "Sí, salir" if cerrar else "Sí, volver"
	if not Objetivos.activo:
		aviso.text = "Tus fotos, textos y voces guardados se conservan."
	elif Objetivos.progreso.pendiente or Objetivos.progreso.bloqueado:
		aviso.text = "Este recorrido no se pudo guardar en el equipo. Tus fotos, textos y voces se conservan."
	else:
		aviso.text = "Tu recorrido queda guardado. Podrás continuarlo cuando quieras."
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
		if Configuracion.pedir_cierre():
			confirmacion.hide()
			titulo.text = "Cerrando el juego…"
		return
	if ir_a(INICIO) != OK:
		aviso.text = "No se pudo abrir el inicio. Pulsa «No, quedarme» para seguir jugando."

func ir_a(escena: String) -> Error:
	var arbol := get_tree()
	var error := arbol.change_scene_to_file(escena)
	if error == OK:
		arbol.paused = false
		MenuConfiguracion.boton_engranaje.show()
	return error
