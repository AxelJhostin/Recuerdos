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
	"Abuelita": $Interfaz/Panel/Opciones/BotonAbuelita,
	"Abuelito": $Interfaz/Panel/Opciones/BotonAbuelito,
}
@onready var foco: SpotLight3D = $Foco
@onready var descripcion: Label = $Interfaz/Panel/Descripcion
@onready var boton_comenzar: Button = $Interfaz/Panel/Acciones/Comenzar
@onready var boton_configurar: Button = $Interfaz/Panel/Acciones/Configurar

var elegido: String = ""

func _ready() -> void:
	for nombre in botones:
		var boton: Button = botones[nombre]
		boton.pressed.connect(seleccionar.bind(nombre))
		boton.mouse_entered.connect(seleccionar.bind(nombre))
	boton_comenzar.pressed.connect(comenzar)
	# Antes de entrar se pueden elegir las imágenes de los cuadros.
	boton_configurar.pressed.connect(MenuConfiguracion.abrir.bind(MenuConfiguracion.PESTANA_CUADROS))
	for nombre in modelos:
		var reproductor := _reproductor(nombre)
		if reproductor:
			reproductor.animation_finished.connect(_al_terminar.bind(nombre))
	seleccionar(Partida.personaje if Partida.personaje in modelos else "Abuelita")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var nombres: Array = modelos.keys()
		var paso := -1 if event.is_action_pressed("ui_left") else 1
		seleccionar(nombres[posmod(nombres.find(elegido) + paso, nombres.size())])
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		comenzar()

func seleccionar(nombre: String) -> void:
	if nombre == elegido:
		return
	elegido = nombre
	descripcion.text = Partida.datos(nombre)["descripcion"]
	for otro in modelos:
		var boton: Button = botones[otro]
		boton.button_pressed = otro == nombre
		_pose(otro, "saludo" if otro == nombre else "reposo")
	var destino: Node3D = modelos[nombre]
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(foco, "global_position:x", destino.global_position.x, 0.35)

func comenzar() -> void:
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
