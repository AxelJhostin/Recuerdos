extends SpringArm3D

@export_range(1.0, 30.0) var suavidad_seguimiento := 12.0
@export_range(1.0, 30.0) var suavidad_giro := 8.0
@export var altura := 1.4

@onready var jugadora: Jugadora = get_parent()

func _ready() -> void:
	top_level = true
	await jugadora.ready
	global_position = jugadora.global_position + Vector3.UP * altura
	rotation = Vector3(-0.12, jugadora.personaje.global_rotation.y + PI, 0.0)

func _process(delta: float) -> void:
	var suavizado := 1.0 - exp(-suavidad_seguimiento * delta)
	global_position = global_position.lerp(jugadora.global_position + Vector3.UP * altura, suavizado)
	var giro := 1.0 - exp(-suavidad_giro * delta)
	rotation.y = lerp_angle(rotation.y, jugadora.personaje.global_rotation.y + PI, giro)
