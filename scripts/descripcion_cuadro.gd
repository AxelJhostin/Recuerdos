extends CanvasLayer
## Lectura opcional durante la inspección. El texto siempre se muestra como
## texto plano y se mantiene junto al borde derecho, fuera del marco central.

const Voz := preload("res://scripts/voz_cuadro.gd")
var narracion := AudioStreamPlayer.new()
var cuadro: Node3D
var panel: PanelContainer
var titulo: Label
var texto: RichTextLabel
var ayuda := Label.new()
var repetir := Label.new()

func _ready() -> void:
	layer = 5
	narracion.bus = Configuracion.BUS_VOZ
	narracion.add_to_group(&"narraciones")
	add_child(narracion)
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.075, 0.105, 0.087, 0.92)
	estilo.border_color = Color(0.75, 0.70, 0.52, 0.7)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", estilo)
	add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
	panel.add_child(columna)
	titulo = Label.new()
	titulo.text = "Sobre esta imagen"
	titulo.add_theme_color_override("font_color", Color("#f3d997"))
	columna.add_child(titulo)
	texto = RichTextLabel.new()
	texto.bbcode_enabled = false
	texto.selection_enabled = true
	texto.focus_mode = Control.FOCUS_NONE
	texto.scroll_active = true
	texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texto.add_theme_color_override("default_color", Color("#f5f1e6"))
	columna.add_child(texto)
	ayuda.text = "W / S · Subir / bajar"
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.get_v_scroll_bar().changed.connect(_mostrar_ayuda, CONNECT_DEFERRED)
	ayuda.add_theme_color_override("font_color", Color("#e0e3d7"))
	columna.add_child(ayuda)
	repetir.text = "R · Repetir voz"
	repetir.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	narracion.finished.connect(_mostrar_voz)
	narracion.finished.connect(func(): _registrar(&"voz_finalizada"))
	repetir.accessibility_name = "Repetir la voz con R"
	repetir.add_theme_color_override("font_color", Color("#f3d997"))
	columna.add_child(repetir)
	panel.hide()
	get_viewport().size_changed.connect(_ajustar)
	Configuracion.guia_cambiada.connect(_ajustar)
	MenuConfiguracion.editor_voz.voz_cambiada.connect(_al_cambiar_voz)
	Configuracion.descripcion_cambiada.connect(_al_cambiar_descripcion)

func _notification(aviso: int) -> void:
	# El sonido pudo cambiar en Configuración mientras el juego estaba en pausa.
	if aviso == NOTIFICATION_UNPAUSED and is_node_ready():
		_mostrar_voz.call_deferred()

func _unhandled_key_input(event: InputEvent) -> void:
	if not panel.visible or not event is InputEventKey or not event.pressed:
		return
	if event.physical_keycode == KEY_R and narracion.stream != null and not event.echo:
		narracion.play()
		_registrar(&"voz_iniciada")
		_mostrar_voz()
		get_viewport().set_input_as_handled()
	if event.physical_keycode in [KEY_PAGEUP, KEY_PAGEDOWN, KEY_W, KEY_S] and texto.visible:
		var barra := texto.get_v_scroll_bar()
		var sentido := 1.0 if event.physical_keycode in [KEY_PAGEDOWN, KEY_S] else -1.0
		barra.value += sentido * barra.page * 0.8
		get_viewport().set_input_as_handled()

func mostrar(objeto: Node3D, reproducir := true) -> void:
	cuadro = objeto
	titulo.text = Configuracion.OBJETOS.get(objeto.scene_file_path, "Sobre esta imagen")
	titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	narracion.stream = Voz.cargar(cuadro.scene_file_path)
	if reproducir and narracion.stream != null:
		narracion.play()
	_actualizar()

func _registrar(evento: StringName) -> void:
	if is_instance_valid(cuadro):
		Objetivos.registrar_evento(evento, {"cuadro_id": Objetivos.id_de(cuadro)})

func _al_cambiar_voz(clave: String) -> void:
	# Si se editó durante la pausa, no reanudar una narración eliminada o sustituida.
	if is_instance_valid(cuadro) and cuadro.scene_file_path == clave:
		narracion.stop()
		narracion.stream = Voz.cargar(clave)
		_actualizar()

func ocultar() -> void:
	narracion.stop()
	narracion.stream = null
	cuadro = null
	panel.hide()

func _actualizar() -> void:
	if not is_instance_valid(cuadro):
		panel.hide()
		return
	if cuadro.has_method("descripcion_para_lectura"):
		texto.text = cuadro.descripcion_para_lectura()
	else:
		texto.text = Configuracion.descripcion(cuadro.scene_file_path)
	texto.scroll_to_line(0)
	texto.visible = not texto.text.is_empty()
	_mostrar_ayuda.call_deferred()
	repetir.visible = Voz.existe(cuadro.scene_file_path)
	_mostrar_voz()
	panel.visible = not texto.text.is_empty() or repetir.visible
	_ajustar()
	if narracion.playing:
		_registrar(&"voz_iniciada")
	if texto.visible:
		_registrar(&"descripcion_mostrada")

func _al_cambiar_descripcion(clave: String) -> void:
	if is_instance_valid(cuadro) and cuadro.scene_file_path == clave:
		_actualizar()

## La voz también se anuncia por escrito, para quien juega sin sonido.
func _mostrar_voz() -> void:
	if narracion.stream == null:
		repetir.text = "No se pudo abrir la voz"
	elif Configuracion.voz_apagada():
		repetir.text = "Sonido apagado (K)"
	else:
		repetir.text = "Voz sonando · R repite" if narracion.playing else "R · Repetir voz"

func _mostrar_ayuda() -> void:
	var barra := texto.get_v_scroll_bar()
	ayuda.visible = texto.visible and barra.max_value > barra.page

func _ajustar() -> void:
	var ventana := get_viewport().get_visible_rect().size
	var grande := Configuracion.controles_grandes
	var fuente := Configuracion.fuente_lectura()
	var ancho := minf(ventana.x * 0.28, fuente * 17.0)
	var alto := ventana.y * (0.44 if grande else 0.40) if texto.visible else 0.0
	# La ruedita de Configuración ocupa los primeros 68 píxeles.
	panel.offset_left = -12.0 - ancho
	panel.offset_right = -12.0
	panel.offset_top = 80.0
	panel.offset_bottom = 80.0 + alto
	ayuda.add_theme_font_size_override("font_size", fuente)
	repetir.add_theme_font_size_override("font_size", fuente)
	titulo.add_theme_font_size_override("font_size", fuente)
	texto.add_theme_font_size_override("normal_font_size", fuente)
