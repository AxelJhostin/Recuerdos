extends Node3D
## Pantalla inicial: muestra a los personajes y permite elegir con cuál jugar.
## Flechas ← → o clic en los botones para elegir; Intro o «Comenzar» para jugar.
## «Personalizar cuadros» abre la configuración antes de entrar.

const ESCENA_JUEGO := "res://node_3d.tscn"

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
@onready var boton_configurar: Button = $Interfaz/Panel/Acciones/Configurar

var elegido: String = ""

func _ready() -> void:
	get_viewport().size_changed.connect(_encuadrar)
	_encuadrar()
	for nombre in botones:
		var boton: Button = botones[nombre]
		boton.pressed.connect(seleccionar.bind(nombre))
		boton.focus_entered.connect(seleccionar.bind(nombre))
		boton.gui_input.connect(_tecla_personaje.bind(boton))
	boton_comenzar.pressed.connect(comenzar)
	# El borde dorado común se pierde sobre el fondo amarillo de este botón.
	var borde := MenuConfiguracion.FOCO.duplicate() as StyleBoxFlat
	borde.border_color = boton_comenzar.get_theme_color("font_color")
	borde.set_corner_radius_all(14)
	boton_comenzar.add_theme_stylebox_override("focus", borde)
	boton_comenzar.focus_next = boton_comenzar.get_path_to(boton_configurar)
	boton_configurar.focus_previous = boton_configurar.get_path_to(boton_comenzar)
	# Antes de entrar se pueden elegir las imágenes de los cuadros.
	boton_configurar.pressed.connect(MenuConfiguracion.abrir.bind(MenuConfiguracion.PESTANA_CUADROS))
	for nombre in modelos:
		var reproductor := _reproductor(nombre)
		if reproductor:
			reproductor.animation_finished.connect(_al_terminar.bind(nombre))
	seleccionar(Partida.personaje if Partida.personaje in modelos else "Abuelita")
	(botones[elegido] as Button).grab_focus()

func _encuadrar() -> void:
	var vista := get_viewport().get_visible_rect().size
	var pequena := get_window().size.x < 1000
	descripcion.add_theme_font_size_override("font_size", 21 if pequena else 18)
	$Interfaz/Panel/AyudaTeclado.add_theme_font_size_override("font_size", 19 if pequena else 16)
	boton_configurar.add_theme_font_size_override("font_size", 23 if pequena else 19)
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
		boton.focus_previous = boton.get_path_to(boton_configurar)
	if not elegido.is_empty():
		foco.position.x = modelos[elegido].position.x

func _tecla_personaje(event: InputEvent, boton: Button) -> void:
	if event is InputEventKey and event.is_action_pressed("ui_accept"):
		boton.accept_event()
		comenzar()

func seleccionar(nombre: String) -> void:
	if nombre == elegido:
		return
	elegido = nombre
	boton_comenzar.focus_neighbor_top = boton_comenzar.get_path_to(botones[nombre])
	boton_comenzar.focus_previous = boton_comenzar.get_path_to(botones[nombre])
	boton_configurar.focus_next = boton_configurar.get_path_to(botones[nombre])
	descripcion.text = Partida.datos(nombre)["descripcion"]
	for otro in modelos:
		var boton: Button = botones[otro]
		boton.button_pressed = otro == nombre
		boton.text = ("✓  " if otro == nombre else "") + otro
		_pose(otro, "saludo" if otro == nombre else "reposo")
	var destino: Node3D = modelos[nombre]
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(foco, "global_position:x", destino.global_position.x, 0.35)

func comenzar() -> void:
	MenuConfiguracion.sonar(MenuConfiguracion.CONFIRMAR_AUDIO)
	Partida.personaje = elegido
	get_tree().change_scene_to_file(ESCENA_JUEGO)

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
