extends SpringArm3D

@export_range(1.0, 30.0) var suavidad_seguimiento := 12.0
@export_range(1.0, 30.0) var suavidad_giro := 8.0
@export var altura := 1.4

@onready var jugadora: Jugadora = get_parent()
@onready var distancia_normal := spring_length
var umbrales: Array[Node]

func _ready() -> void:
	top_level = true
	await jugadora.ready
	umbrales = get_tree().get_nodes_in_group("umbrales_camara")
	global_position = jugadora.global_position + Vector3.UP * altura
	rotation = Vector3(-0.12, jugadora.personaje.global_rotation.y + PI, 0.0)

func _physics_process(delta: float) -> void:
	var suavizado := 1.0 - exp(-suavidad_seguimiento * delta)
	global_position = global_position.lerp(jugadora.global_position + Vector3.UP * altura, suavizado)
	var giro := 1.0 - exp(-suavidad_giro * delta)
	rotation.y = lerp_angle(rotation.y, jugadora.personaje.global_rotation.y + PI, giro)
	# Recoge el brazo antes de que la órbita alcance la hoja o la jamba.
	var objetivo := distancia_normal
	for umbral: Node3D in umbrales:
		var separacion := global_position - umbral.global_position
		var mezcla := smoothstep(1.5, 4.0, Vector2(separacion.x, separacion.z).length())
		objetivo = minf(objetivo, lerpf(1.0, distancia_normal, mezcla))
	# Al librar una esquina, recuperar el encuadre a velocidad limitada.
	spring_length = minf(objetivo, get_hit_length() + 3.0 * delta)
