extends CharacterBody3D

@export_range(0.5, 4.0) var velocidad := 1.8
@onready var soporte_camara: SpringArm3D = $SoporteCamara
@onready var personaje: Node3D = $Abuelitaclase
@onready var animaciones: AnimationPlayer = $Abuelitaclase/AnimationPlayer
const CAMINAR := &"Armature|walk_001"

func _physics_process(delta: float) -> void:
	var direccion := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var movimiento := soporte_camara.global_basis * Vector3(direccion.x, 0.0, direccion.y)
	movimiento.y = 0.0
	movimiento = movimiento.normalized() * direccion.length()
	velocity.x = movimiento.x * velocidad
	velocity.z = movimiento.z * velocidad
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direccion.length_squared() > 0.01:
		personaje.rotation.y = lerp_angle(personaje.rotation.y, atan2(movimiento.x, movimiento.z), minf(delta * 12.0, 1.0))
		if animaciones.current_animation != CAMINAR or not animaciones.is_playing():
			animaciones.play(CAMINAR, 0.12)
	elif animaciones.current_animation == CAMINAR:
		animaciones.play(&"Armature|agree_001")
		animaciones.seek(animaciones.current_animation_length, true)
		animaciones.pause()
