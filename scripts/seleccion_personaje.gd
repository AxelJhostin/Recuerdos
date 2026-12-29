extends Node3D
## Pantalla inicial: muestra a los personajes y permite elegir con cuál jugar.
## Flechas ← → o clic en los botones para elegir; Intro o «Comenzar» para jugar.
## Si hay un recorrido guardado, ese botón lo continúa con el personaje elegido.
## «Personalizar cuadros» abre la configuración antes de entrar.

const ESCENA_JUEGO := "res://node_3d.tscn"
const Mensajes := preload("res://scripts/progreso/mensajes.gd")
const Album := preload("res://scripts/album/album.gd")
const Ventana := preload("res://scripts/progreso/ventana_mensaje.gd")

@onready var modelos := {
	"Abuelita": $Personajes/Abuelita,
	"Abuelito": $Personajes/Abuelito,
}
@onready var botones := {
	"Abuelita": $Interfaz/Opciones/BotonAbuelita,
	"Abuelito": $Interfaz/Opciones/BotonAbuelito,
}
@onready var foco: SpotLight3D = $Foco
@onready var descripcion: Label = $Interfaz/Panel/Descripcion
@onready var boton_comenzar: Button = $Interfaz/Panel/Acciones/Comenzar
@onready var boton_nueva: Button = $Interfaz/Panel/Acciones/NuevaPartida
@onready var boton_album: Button = $Interfaz/Panel/Acciones/Album
@onready var boton_configurar: Button = $Interfaz/Panel/Acciones/Configurar
@onready var boton_ajustes: Button = $Interfaz/Panel/Acciones/Otras/Configuracion
@onready var boton_salir: Button = $Interfaz/Panel/Acciones/Otras/Salir

var elegido: String = ""
var ventana := Ventana.new()

func _ready() -> void:
	Objetivos.cerrar_recorrido()
	add_child(ventana)
	boton_nueva.visible = Objetivos.hay_progreso()
	if Objetivos.hay_progreso():
		boton_comenzar.text = "Continuar  ▶"
	get_viewport().size_changed.connect(_encuadrar)
	_encuadrar()
	for nombre in botones:
		var boton: Button = botones[nombre]
		boton.pressed.connect(seleccionar.bind(nombre))
		boton.focus_entered.connect(seleccionar.bind(nombre))
		boton.gui_input.connect(_tecla_personaje.bind(boton))
	boton_comenzar.pressed.connect(_jugar)
	boton_nueva.pressed.connect(_preguntar_nueva)
	boton_album.pressed.connect(Album.abrir.bind(self))
	boton_ajustes.pressed.connect(MenuConfiguracion.abrir)
	boton_salir.pressed.connect(Configuracion.pedir_cierre)
	# El borde dorado común se pierde sobre el fondo amarillo de este botón.
	var borde := MenuConfiguracion.FOCO.duplicate() as StyleBoxFlat
	borde.border_color = boton_comenzar.get_theme_color("font_color")
	borde.set_corner_radius_all(14)
	boton_comenzar.add_theme_stylebox_override("focus", borde)
	var orden := _orden()
	for i in range(1, orden.size()):
		orden[i - 1].focus_next = orden[i - 1].get_path_to(orden[i])
		orden[i].focus_previous = orden[i].get_path_to(orden[i - 1])
	# Antes de entrar se pueden elegir las imágenes de los cuadros.
	boton_configurar.pressed.connect(MenuConfiguracion.abrir.bind(MenuConfiguracion.PESTANA_CUADROS))
	for nombre in modelos:
		var reproductor := _reproductor(nombre)
		if reproductor:
			reproductor.animation_finished.connect(_al_terminar.bind(nombre))
	var guardado: String = Objetivos.personaje_guardado() if Objetivos.hay_progreso() else ""
	var inicial := guardado if not guardado.is_empty() else Partida.personaje
	seleccionar(inicial if inicial in modelos else "Abuelita")
	(botones[elegido] as Button).grab_focus()

## Botones de la columna que están a la vista, de arriba abajo.
func _orden() -> Array[Button]:
	var orden: Array[Button] = [boton_comenzar, boton_nueva, boton_album, boton_configurar, boton_ajustes, boton_salir]
	return orden.filter(func(boton): return boton.visible)

func _encuadrar() -> void:
	var vista := get_viewport().get_visible_rect().size
	var pequena := get_window().size.x < 1000
	descripcion.add_theme_font_size_override("font_size", 21 if pequena else 18)
	$Interfaz/Panel/AyudaTeclado.add_theme_font_size_override("font_size", 19 if pequena else 16)
	for boton: Button in [boton_nueva, boton_album, boton_configurar, boton_ajustes, boton_salir]:
		boton.add_theme_font_size_override("font_size", 23 if pequena else 19)
	var camara: Camera3D = $Camara
	# Conserva la alineación de cada nombre con los pies al cambiar de formato.
	for nombre in modelos:
		var x := vista.x * (0.55 if nombre == "Abuelita" else 0.81)
		var modelo: Node3D = modelos[nombre]
		modelo.global_position = camara.project_position(Vector2(x, vista.y * 0.755), 3.65)
		var boton: Button = botones[nombre]
		boton.position = Vector2(x - boton.size.x / 2, vista.y * 0.83)
		boton.focus_neighbor_bottom = boton.get_path_to(boton_comenzar)
		boton.focus_next = boton.get_path_to(boton_comenzar)
		boton.focus_previous = boton.get_path_to(boton_salir)
	if not elegido.is_empty():
		foco.position.x = modelos[elegido].position.x

func _tecla_personaje(event: InputEvent, boton: Button) -> void:
	if event is InputEventKey and event.is_action_pressed("ui_accept"):
		boton.accept_event()
		_jugar()

func seleccionar(nombre: String) -> void:
	if nombre == elegido:
		return
	elegido = nombre
	boton_comenzar.focus_neighbor_top = boton_comenzar.get_path_to(botones[nombre])
	boton_comenzar.focus_previous = boton_comenzar.get_path_to(botones[nombre])
	boton_salir.focus_next = boton_salir.get_path_to(botones[nombre])
	descripcion.text = Partida.datos(nombre)["descripcion"]
	for otro in modelos:
		var boton: Button = botones[otro]
		boton.button_pressed = otro == nombre
		boton.text = ("✓  " if otro == nombre else "") + otro
		_pose(otro, "saludo" if otro == nombre else "reposo")
	var destino: Node3D = modelos[nombre]
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(foco, "global_position:x", destino.global_position.x, 0.35)

## Entra al nivel sin preguntas: continúa el recorrido guardado o empieza uno.
func comenzar() -> void:
	_entrar(Objetivos.continuar_recorrido)

func _entrar(preparar: Callable) -> void:
	MenuConfiguracion.sonar(MenuConfiguracion.CONFIRMAR_AUDIO)
	Partida.personaje = elegido
	preparar.call()
	get_tree().change_scene_to_file(ESCENA_JUEGO)

func _jugar() -> void:
	if ventana.abierta():
		return
	if Objetivos.hay_progreso():
		comenzar()
	else:
		MenuConfiguracion.sonar(MenuConfiguracion.CONFIRMAR_AUDIO)
		_dar_bienvenida()

## El recorrido anterior se conserva hasta elegir cómo empezar el nuevo.
func _dar_bienvenida() -> void:
	ventana.abrir(Mensajes.BIENVENIDA_TITULO, Mensajes.BIENVENIDA, [
		[Mensajes.RECORRER, MenuConfiguracion.VERDE, _entrar.bind(Objetivos.iniciar_recorrido.bind(Objetivos.ACOMPANADO))],
		[Mensajes.EXPLORAR, MenuConfiguracion.TINTA, _entrar.bind(Objetivos.iniciar_recorrido.bind(Objetivos.LIBRE))],
	], ventana.cerrar)

func _preguntar_nueva() -> void:
	MenuConfiguracion.sonar(MenuConfiguracion.CONFIRMAR_AUDIO)
	ventana.abrir(Mensajes.NUEVA_TITULO, Mensajes.NUEVA, [
		[Mensajes.NUEVA_NO, MenuConfiguracion.VERDE, ventana.cerrar],
		[Mensajes.NUEVA_SI, MenuConfiguracion.NARANJA, _dar_bienvenida],
	], ventana.cerrar)

func _pose(nombre: String, clave: String) -> void:
	var reproductor := _reproductor(nombre)
	if reproductor == null:
		return
	var animacion := Partida.animacion(reproductor, clave, nombre)
	if animacion.is_empty():
		return
	reproductor.play(animacion, 0.25)
	if clave == "reposo":
		# Igual que en el juego: se sostiene el último fotograma como pose quieta.
		reproductor.seek(reproductor.current_animation_length, true)
		reproductor.pause()

func _al_terminar(_animacion: StringName, nombre: String) -> void:
	# El personaje elegido sigue saludando mientras está seleccionado.
	if nombre == elegido:
		_pose(nombre, "saludo")

func _reproductor(nombre: String) -> AnimationPlayer:
	var hallados: Array[Node] = (modelos[nombre] as Node).find_children("*", "AnimationPlayer", true, false)
	return hallados[0] as AnimationPlayer if not hallados.is_empty() else null
