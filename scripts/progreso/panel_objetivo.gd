extends CanvasLayer
## Sugerencia durante el juego, arriba a la izquierda. La guía de controles está
## abajo y, al observar un cuadro, pasa arriba: entonces este panel se oculta.
## Pertenece a la pausa, y con ella al nivel.

const Menu := preload("res://scripts/menu_configuracion.gd")
const Mensajes := preload("res://scripts/progreso/mensajes.gd")
const Ventana := preload("res://scripts/progreso/ventana_mensaje.gd")
const NIVEL := "res://node_3d.tscn"
const VERDE_CLARO := Color("#a9d3a0")
const DORADO := Color("#f3d997")
## Segundos que se ve un reconocimiento y una ayuda sin actividad.
const RECONOCER := 4.5
const AVISO := 9.0

var pausa: CanvasLayer
var ventana := Ventana.new()
var panel := PanelContainer.new()
var icono := TextureRect.new()
var texto := Label.new()
var fila := HBoxContainer.new()
var ayuda := Button.new()
var actividades := Button.new()
var estilo := StyleBoxFlat.new()

## La vista final espera a que no haya nada en curso.
var final_pendiente := false
var _logradas: Array[StringName] = []
var _temporal := 0.0  # Tiempo que le queda al mensaje actual.
var _reconociendo := false
var _aparicion: Tween

func _ready() -> void:
	layer = 4
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ventana)
	estilo.bg_color = Color(0.075, 0.105, 0.087, 0.86)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", estilo)
	panel.position = Vector2(12, 12)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# El texto solo conoce sus líneas cuando recibe el ancho definitivo.
	panel.minimum_size_changed.connect(panel.reset_size, CONNECT_DEFERRED)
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
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cabecera.add_child(icono)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_color_override("font_color", Color("#f5f1e6"))
	cabecera.add_child(texto)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_theme_constant_override("separation", 8)
	columna.add_child(fila)
	for boton: Button in [ayuda, actividades]:
		# Sin foco: las flechas y Tab son del juego.
		boton.focus_mode = Control.FOCUS_NONE
		boton.add_theme_color_override("font_color", DORADO)
		for estado in ["normal", "hover", "pressed"]:
			var forma: StyleBoxFlat = MenuConfiguracion._estilo(Color(1, 1, 1, 0.08) if estado == "normal" else Menu.VERDE, 8)
			forma.set_content_margin_all(5)
			forma.content_margin_left = 10
			forma.content_margin_right = 10
			boton.add_theme_stylebox_override(estado, forma)
		fila.add_child(boton)
	ayuda.text = Mensajes.PEDIR_AYUDA
	ayuda.pressed.connect(_pedir_ayuda)
	actividades.text = Mensajes.ACTIVIDADES
	actividades.pressed.connect(func(): pausa.abrir_actividades(true))

	Objetivos.actividad_actual_cambiada.connect(func(_id): _mostrar_actual())
	Objetivos.modalidad_cambiada.connect(func(_modalidad): _interrumpir())
	Objetivos.actividad_completada.connect(_al_completar)
	Objetivos.mensaje_cercano.connect(_al_acercarse)
	Objetivos.recorrido_finalizado.connect(func(): final_pendiente = Objetivos.modalidad == Objetivos.ACOMPANADO)
	Configuracion.guia_cambiada.connect(_ajustar)
	get_viewport().size_changed.connect(_ajustar)
	var cuadros := pausa.get_parent().get_node_or_null(^"Objetos/Cuadros")
	if cuadros:
		Objetivos.revisar_recuerdos(cuadros.get_children())
	_mostrar_actual()

## Nada de esto debe aparecer sobre una inspección o un menú.
func _ocupado() -> bool:
	var inspeccion: Variant = pausa.get_parent().get("inspeccion")
	return get_tree().paused or (is_instance_valid(inspeccion) and inspeccion.activo)

func _process(delta: float) -> void:
	var ver := Objetivos.activo and not _ocupado()
	if panel.visible != ver:
		panel.visible = ver
	if not ver:
		return
	if not _logradas.is_empty():
		_reconocer()
	elif _temporal > 0.0:
		_temporal -= delta
		if _temporal <= 0.0:
			_mostrar_actual()
	elif final_pendiente and not Input.is_anything_pressed() and not _suena_voz():
		mostrar_final()

func _suena_voz() -> bool:
	return get_tree().get_nodes_in_group(&"narraciones").any(func(audio): return audio.playing)

func _unhandled_key_input(event: InputEvent) -> void:
	if panel.visible and event.is_action_pressed("pedir_ayuda") and not event.is_command_or_control_pressed():
		get_viewport().set_input_as_handled()
		_pedir_ayuda()

func _pedir_ayuda() -> void:
	MenuConfiguracion.sonar(Menu.CONFIRMAR_AUDIO)
	if Objetivos.modalidad == Objetivos.LIBRE:
		_escribir(Mensajes.AYUDA, Mensajes.AYUDA_LIBRE, AVISO)
	elif Objetivos.actual.is_empty():
		_escribir(Mensajes.AYUDA, Mensajes.AYUDA_FINAL, AVISO)
	else:
		Objetivos.solicitar_ayuda()
		_temporal = 0.0
		_mostrar_actual()

func _al_completar(id: StringName) -> void:
	if Objetivos.modalidad == Objetivos.ACOMPANADO:
		_logradas.append(id)

func _al_acercarse(id: StringName, frase: String) -> void:
	if _temporal <= 0.0 and _logradas.is_empty():
		_escribir(Objetivos.obtener_actividad_actual().pictograma, frase)

func _reconocer() -> void:
	var frase := Objetivos.reconocimiento(_logradas[0]) if _logradas.size() == 1 else Mensajes.VARIAS
	_logradas.clear()
	_escribir(Mensajes.HECHO, frase, RECONOCER, true)
	if not _suena_voz():
		MenuConfiguracion.sonar(Menu.GUARDAR_AUDIO)

## Un cambio pedido por el jugador se ve al momento.
func _interrumpir() -> void:
	_temporal = 0.0
	_logradas.clear()
	_mostrar_actual()

func pedir_final() -> void:
	_interrumpir()
	final_pendiente = true

func _mostrar_actual() -> void:
	if not is_inside_tree():
		return
	# Un reconocimiento en pantalla termina antes de mostrar lo siguiente.
	if _temporal > 0.0 and _reconociendo:
		return
	var ficha := Objetivos.obtener_actividad_actual()
	if ficha.is_empty() or Objetivos.modalidad == Objetivos.LIBRE:
		_escribir(-1, "")
	else:
		_escribir(ficha.pictograma, ficha.mensaje)

## Sin texto queda solo el botón de ayuda.
func _escribir(pictograma: int, frase: String, segundos := 0.0, reconocer := false) -> void:
	_temporal = segundos
	_reconociendo = reconocer
	icono.get_parent().visible = not frase.is_empty()
	actividades.visible = not frase.is_empty()
	fila.visible = not reconocer
	estilo.border_color = VERDE_CLARO if reconocer else Color(0.75, 0.70, 0.52, 0.7)
	icono.modulate = VERDE_CLARO if reconocer else DORADO
	if pictograma >= 0:
		icono.texture = Mensajes.icono(pictograma)
	if texto.text != frase:
		texto.text = frase
		if _aparicion:
			_aparicion.kill()
		icono.get_parent().modulate.a = 0.0
		_aparicion = create_tween()
		_aparicion.tween_property(icono.get_parent(), "modulate:a", 1.0, 0.35)
	_ajustar()

func _ajustar() -> void:
	var fuente := Configuracion.fuente_lectura()
	var hueco := get_viewport().get_visible_rect().size.x - 270.0
	icono.custom_minimum_size = Vector2.ONE * (fuente + 13)
	texto.custom_minimum_size.x = minf(hueco, fuente * 17.0) - icono.custom_minimum_size.x - 34.0
	for control: Control in [texto, ayuda, actividades]:
		control.add_theme_font_size_override("font_size", fuente)

# --- Final -------------------------------------------------------------------

func mostrar_final() -> void:
	final_pendiente = false
	get_tree().paused = true
	panel.hide()
	pausa.acceso.hide()
	MenuConfiguracion.boton_engranaje.hide()
	ventana.abrir(Mensajes.FINAL_TITULO, Mensajes.FINAL, [
		[Mensajes.FINAL_SEGUIR, Menu.VERDE, _seguir],
		[Mensajes.FINAL_INICIO, Menu.TINTA, pausa.ir_a.bind(pausa.INICIO)],
		[Mensajes.FINAL_OTRO, Menu.TINTA, _preguntar_otro],
	], _seguir)

func _seguir() -> void:
	ventana.cerrar()
	get_tree().paused = false
	pausa._actualizar()

func _preguntar_otro() -> void:
	ventana.abrir(Mensajes.NUEVA_TITULO, Mensajes.NUEVA, [
		[Mensajes.NUEVA_NO, Menu.VERDE, mostrar_final],
		[Mensajes.NUEVA_SI, Menu.NARANJA, _otro_recorrido],
	], mostrar_final)

func _otro_recorrido() -> void:
	# Cerrarlo antes evita que el nivel que se retira guarde su estado en el nuevo.
	Objetivos.cerrar_recorrido()
	if pausa.ir_a(NIVEL) == OK:
		Objetivos.iniciar_recorrido(Objetivos.modalidad)
