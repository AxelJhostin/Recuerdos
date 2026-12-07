extends SpringArm3D

@export_range(1.0, 30.0) var suavidad_seguimiento := 10.0
@export_range(1.0, 30.0) var suavidad_giro := 7.0
@export var altura := 1.4

@onready var jugadora: Jugadora = get_parent()
@onready var distancia_normal := spring_length
var umbrales: Array[Node]
var estaba_sentada := false
var diagonal_asiento := deg_to_rad(40.0)

func _ready() -> void:
	top_level = true
	await jugadora.ready
	umbrales = get_tree().get_nodes_in_group("umbrales_camara")
	global_position = jugadora.global_position + Vector3.UP * altura
	rotation = Vector3(-0.12, jugadora.personaje.global_rotation.y + PI, 0.0)

func _physics_process(delta: float) -> void:
	if jugadora.sentada and not estaba_sentada:
		diagonal_asiento = _elegir_diagonal()
	estaba_sentada = jugadora.sentada
	var altura_objetivo := 1.05 if jugadora.sentada else altura
	var suavizado := 1.0 - exp(-suavidad_seguimiento * delta)
	global_position = global_position.lerp(jugadora.global_position + Vector3.UP * altura_objetivo, suavizado)
	var giro := 1.0 - exp(-(3.0 if jugadora.sentada else suavidad_giro) * delta)
	var angulo := diagonal_asiento if jugadora.sentada else PI
	rotation.y = lerp_angle(rotation.y, jugadora.personaje.global_rotation.y + angulo, giro)
	rotation.x = lerp_angle(rotation.x, -0.16 if jugadora.sentada else -0.12, giro)
	# Recoge el brazo antes de que la órbita alcance la hoja o la jamba.
	var objetivo := 2.4 if jugadora.sentada else distancia_normal
	for umbral: Node3D in umbrales:
		var separacion := global_position - umbral.global_position
		var mezcla := smoothstep(1.5, 4.0, Vector2(separacion.x, separacion.z).length())
		objetivo = minf(objetivo, lerpf(1.0, distancia_normal, mezcla))
	# Al librar una esquina, recuperar el encuadre a velocidad limitada.
	spring_length = minf(objetivo, get_hit_length() + 3.0 * delta)


func _elegir_diagonal() -> float:
	# Elegir el lado con más espacio delante del asiento.
	var origen := jugadora.global_position + Vector3.UP * 1.05
	var mejor := deg_to_rad(40.0)
	var espacio_mayor := -1.0
	for diagonal in [deg_to_rad(40.0), deg_to_rad(-40.0)]:
		var orientacion := Basis(Vector3.UP, jugadora.personaje.global_rotation.y + diagonal)
		var destino := origen + orientacion.z * 2.4 + Vector3.UP * 0.38
		var consulta := PhysicsRayQueryParameters3D.create(origen, destino, collision_mask, [jugadora.get_rid()])
		var choque := get_world_3d().direct_space_state.intersect_ray(consulta)
		var espacio := origen.distance_to(choque.position) if not choque.is_empty() else origen.distance_to(destino)
		if espacio > espacio_mayor:
			espacio_mayor = espacio
			mejor = diagonal
	return mejor
