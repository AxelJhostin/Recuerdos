class_name Jugadora
extends CharacterBody3D

const Sonidos := preload("res://scripts/sonidos.gd")
## Movimiento de la jugadora, cambio de personaje según la selección y
## estado sentado sobre los muebles.

@export_range(0.5, 4.0) var velocidad := 1.8
@export_range(1.0, 8.0) var velocidad_carrera := 3.6
@export_range(45.0, 240.0) var grados_giro_por_segundo := 135.0
## Cuánto se adelanta el punto de asiento desde el centro del mueble hacia
## el lado por donde se acercó el personaje (para no sentarse sobre el respaldo).
@export_range(0.0, 0.5) var adelanto_asiento := 0.15

@onready var soporte_camara: SpringArm3D = $SoporteCamara
@onready var colision: CollisionShape3D = $CollisionShape3D
@onready var personaje: Node3D = $Abuelitaclase
@onready var animaciones: AnimationPlayer = $Abuelitaclase/AnimationPlayer
@onready var zona_interaccion: Area3D = $"Abuelitaclase/Zona cara"
@onready var agarre_mano: BoneAttachment3D = $Abuelitaclase/Abuelita/Skeleton3D/AgarreMano
@onready var punto_agarre: Marker3D = $Abuelitaclase/Abuelita/Skeleton3D/AgarreMano/PuntoAgarre

## Sigue la palma, pero conserva la vertical del personaje al caminar o correr.
var soporte_objeto := Node3D.new()
var volumen_carga: PhysicsShapeQueryParameters3D
var centro_carga: Vector3
var centro_reposo: Vector3
var pose_transporte := preload("res://scripts/pose_transporte.gd").new()

var anim_caminar: StringName
var anim_correr: StringName
var anim_reposo: StringName
var anim_sentarse: StringName

var usando_puerta := false
var gesticulando := false
const Postura := preload("res://scripts/postura_asiento.gd")
const TIEMPO_FLEXION := 0.88
var postura: Postura
var transicion_asiento := false
var subiendo := false
var flexion_asiento := 0.0
var tiempo_asiento := 0.0
var tiempo_pasos := 0.0
var giro_inicial := 0.0
var giro_asiento := 0.0
var punto_asiento := Vector3.ZERO
var sentada := false
var paso := AudioStreamPlayer.new()
var distancia_paso := 0.0
var indice_paso := 0
var asiento_actual: Node3D = null
var _posicion_antes_de_sentarse := Vector3.ZERO

func _ready() -> void:
	paso.bus = Configuracion.BUS_EFECTOS
	add_child(paso)
	if Partida.personaje != "Abuelita":
		_cambiar_personaje(Partida.personaje)
	var esqueleto := agarre_mano.get_parent() as Skeleton3D
	pose_transporte.active = false
	esqueleto.add_child(pose_transporte)
	_ubicar_agarre(false)
	personaje.add_child(soporte_objeto)
	soporte_objeto.global_position = punto_agarre.global_position
	var seguimiento := RemoteTransform3D.new()
	seguimiento.update_rotation = false
	seguimiento.update_scale = false
	punto_agarre.add_child(seguimiento)
	seguimiento.remote_path = seguimiento.get_path_to(soporte_objeto)
	anim_caminar = Partida.animacion(animaciones, "caminar")
	anim_correr = Partida.animacion(animaciones, "correr")
	anim_reposo = Partida.animacion(animaciones, "reposo")
	anim_sentarse = Partida.animacion(animaciones, "sentarse")

func _physics_process(delta: float) -> void:
	if transicion_asiento:
		_avanzar_asiento(delta)
		return
	if gesticulando or usando_puerta:
		velocity = Vector3.ZERO
		return
	var giro := Input.get_axis("ui_right", "ui_left")
	var avance := Input.get_axis("ui_down", "ui_up")
	if sentada:
		# Cualquier flecha hace que el personaje se levante.
		if giro != 0.0 or avance != 0.0:
			levantarse()
		return
	if volumen_carga and not animaciones.is_playing():
		_guardar_reposo_carga()
	var angulo := deg_to_rad(grados_giro_por_segundo) * giro * delta
	if not volumen_carga or not _giro_bloqueado(angulo):
		personaje.rotate_y(angulo)
	var movimiento := personaje.global_basis.z.normalized() * avance
	var corriendo := Input.is_action_pressed("correr")
	var velocidad_actual := velocidad_carrera if corriendo else velocidad
	if volumen_carga and avance != 0:
		velocidad_actual *= _fraccion_libre(movimiento * velocidad_actual * delta)
	velocity.x = movimiento.x * velocidad_actual
	velocity.z = movimiento.z * velocidad_actual
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if is_zero_approx(velocidad_actual):
		avance = 0.0
	_actualizar_pasos(corriendo, avance)
	if avance != 0.0:
		var animacion := anim_correr if corriendo and not anim_correr.is_empty() else anim_caminar
		if animaciones.current_animation != animacion or not animaciones.is_playing():
			animaciones.play(animacion, 0.12)
	elif animaciones.current_animation in [anim_caminar, anim_correr]:
		quedarse_quieta()

func _actualizar_pasos(corriendo: bool, avance: float) -> void:
	var desplazamiento := get_position_delta()
	var distancia := Vector2(desplazamiento.x, desplazamiento.z).length()
	if not is_on_floor() or is_zero_approx(avance) or distancia < 0.0001:
		distancia_paso = 0.0
		return
	distancia_paso += distancia
	var zancada := 1.03 if corriendo else 0.77
	if distancia_paso >= zancada:
		distancia_paso = fmod(distancia_paso, zancada)
		paso.stream = Sonidos.PASOS[indice_paso]
		indice_paso = (indice_paso + 1) % Sonidos.PASOS.size()
		paso.pitch_scale = randf_range(0.94, 1.06)
		paso.volume_db = -1.0 if corriendo else -5.0
		paso.play()

# La caja sigue la palma y gira con el personaje. No altera la posición del asa.
func medir_carga(limites: AABB) -> void:
	var caja := BoxShape3D.new()
	caja.size = limites.size.max(Vector3.ONE * 0.01)
	centro_carga = limites.get_center()
	volumen_carga = PhysicsShapeQueryParameters3D.new()
	volumen_carga.shape = caja
	volumen_carga.collision_mask = collision_mask
	volumen_carga.exclude = [get_rid()]
	_guardar_reposo_carga()

func _guardar_reposo_carga() -> void:
	var mano := soporte_objeto.global_position - global_position
	centro_reposo = personaje.global_basis.orthonormalized().inverse() * mano + centro_carga

func _posicion_carga() -> Transform3D:
	var base := personaje.global_basis.orthonormalized()
	return Transform3D(base, soporte_objeto.global_position + base * centro_carga)

func _giro_bloqueado(angulo: float) -> bool:
	if is_zero_approx(angulo):
		return false
	var espacio := get_world_3d().direct_space_state
	var actual := _posicion_carga()
	var giro := Basis(Vector3.UP, angulo)
	var centro := global_position + giro * (actual.origin - global_position)
	volumen_carga.motion = Vector3.ZERO
	volumen_carga.transform = Transform3D(giro * actual.basis, centro)
	if espacio.intersect_shape(volumen_carga, 1).is_empty():
		return false
	# Si ya había contacto al recoger, permitir que el personaje se aparte.
	volumen_carga.transform = actual
	return espacio.intersect_shape(volumen_carga, 1).is_empty()

func _fraccion_libre(paso: Vector3) -> float:
	volumen_carga.transform = _posicion_carga()
	# Reservar espacio para el movimiento de la mano entre pasos.
	var distancia := paso.length()
	if is_zero_approx(distancia):
		return 0.0
	const MARGEN_MANO := 0.05
	volumen_carga.motion = paso.normalized() * (distancia + MARGEN_MANO)
	var espacio := get_world_3d().direct_space_state
	var libre := espacio.cast_motion(volumen_carga)[0]
	# Al frenar, la mano vuelve a la pose de reposo. Reservar también ese espacio.
	var base := volumen_carga.transform.basis
	volumen_carga.transform = Transform3D(base, global_position + base * centro_reposo)
	libre = minf(libre, espacio.cast_motion(volumen_carga)[0])
	return clampf((libre * (distancia + MARGEN_MANO) - MARGEN_MANO) / distancia, 0.0, 1.0)

func preparar_transporte(asa: bool, fino: bool, perfil := {}) -> void:
	# Los dos modelos comparten este clip con los brazos relajados.
	var pose := Partida.animacion(animaciones, "pose_transporte")
	if pose.is_empty():
		return
	animaciones.play(pose, 0.0)
	animaciones.seek(animaciones.current_animation_length, true)
	animaciones.pause()
	_ubicar_agarre(asa, fino)
	pose_transporte.modelo = personaje
	pose_transporte.palma = punto_agarre.position
	pose_transporte.tomar_pose(perfil)
	punto_agarre.position = pose_transporte.palma
	# El clip solo aporta la orientación de la mano y el brazo.
	quedarse_quieta()

func _ubicar_agarre(asa: bool, fino := false) -> void:
	var esqueleto := agarre_mano.get_parent() as Skeleton3D
	var nudillo := esqueleto.find_bone("mixamorig_RightHandMiddle1")
	if nudillo < 0:
		return
	var medio := esqueleto.get_bone_rest(nudillo).origin
	punto_agarre.position = medio * (1.0 if asa else 0.65)
	if not fino:
		return
	# Acercar la pieza al hueco que queda entre los dedos y el pulgar.
	var indice := esqueleto.find_bone("mixamorig_RightHandIndex1")
	var menique := esqueleto.find_bone("mixamorig_RightHandPinky1")
	if indice >= 0 and menique >= 0:
		var eje := esqueleto.get_bone_rest(indice).origin - esqueleto.get_bone_rest(menique).origin
		punto_agarre.position = medio * 1.08 + eje.cross(medio).normalized() * medio.length() * 0.17

func reproducir(clave: String, mezcla := -1.0) -> void:
	var animacion := Partida.animacion(animaciones, clave)
	if not animacion.is_empty():
		animaciones.play(animacion, mezcla)

## Sostiene el último fotograma de la animación de reposo como pose quieta.
func quedarse_quieta() -> void:
	if anim_reposo.is_empty():
		animaciones.stop()
		return
	animaciones.play(anim_reposo)
	animaciones.seek(animaciones.current_animation_length, true)
	animaciones.pause()

func posicion_de_pie() -> Vector3:
	return _posicion_antes_de_sentarse if sentada else global_position

func sentarse(asiento: Node3D, restaurando := false) -> void:
	if sentada or not asiento or gesticulando or usando_puerta or volumen_carga or anim_sentarse.is_empty():
		return
	var destino := _calcular_asiento(asiento)
	_posicion_antes_de_sentarse = global_position
	giro_inicial = personaje.rotation.y
	giro_asiento = atan2(destino.basis.z.x, destino.basis.z.z)
	punto_asiento = Vector3(destino.origin.x, global_position.y, destino.origin.z)
	asiento_actual = asiento
	sentada = true
	subiendo = false
	velocity = Vector3.ZERO
	distancia_paso = 0.0
	colision.set_deferred("disabled", true)
	postura = Postura.new()
	postura.preparar(self, destino.origin.y - global_position.y)
	tiempo_asiento = 0.0
	tiempo_pasos = clampf(global_position.distance_to(_punto_previo()) / velocidad + 0.32, 0.64, 1.15)
	transicion_asiento = not restaurando
	if restaurando:
		_flexionar(1.0)
	else:
		_pasos_asiento(0.0)
		Sonidos.accion(self, Sonidos.SENTARSE)

func levantarse() -> void:
	if not sentada or transicion_asiento:
		return
	subiendo = true
	transicion_asiento = true
	tiempo_asiento = 0.0
	Sonidos.accion(self, Sonidos.LEVANTARSE)

func _punto_previo() -> Vector3:
	return punto_asiento + Basis(Vector3.UP, giro_asiento).z * Postura.RETROCESO

func _pasos_asiento(t: float) -> void:
	flexion_asiento = 0.0
	var avance := smoothstep(0.0, 1.0, t)
	global_position = _posicion_antes_de_sentarse.lerp(_punto_previo(), avance)
	personaje.rotation.y = giro_asiento if subiendo else lerp_angle(giro_inicial, giro_asiento, avance)
	postura.pasos(t, subiendo)

func _flexionar(t: float) -> void:
	personaje.rotation.y = giro_asiento
	flexion_asiento = smoothstep(0.10, 0.91, t)
	global_position = _punto_previo().lerp(punto_asiento, flexion_asiento)
	postura.aplicar(t)

func _avanzar_asiento(delta: float) -> void:
	tiempo_asiento += delta
	var total := tiempo_pasos + TIEMPO_FLEXION
	var instante := maxf(total - tiempo_asiento, 0.0) if subiendo else minf(tiempo_asiento, total)
	if instante < tiempo_pasos:
		_pasos_asiento(instante / tiempo_pasos)
	else:
		_flexionar((instante - tiempo_pasos) / TIEMPO_FLEXION)
	if tiempo_asiento < total:
		return
	transicion_asiento = false
	if not subiendo:
		get_tree().call_group(&"objetivos", &"registrar_evento", &"personaje_sentado", {"nodo": asiento_actual})
		return
	sentada = false
	subiendo = false
	colision.set_deferred("disabled", false)
	quedarse_quieta()
	postura = null
	get_tree().call_group(&"objetivos", &"registrar_evento", &"personaje_levantado", {"nodo": asiento_actual})
	asiento_actual = null

func _calcular_asiento(asiento: Node3D) -> Transform3D:
	var marcador := asiento.get_node_or_null("PuntoAsiento") as Node3D
	if marcador:
		var destino := marcador.global_transform.orthonormalized()
		# Conservar el lado elegido en asientos anchos.
		var ancho := float(marcador.get_meta("desplazamiento_lateral", 0.0))
		destino.origin += destino.basis.x * clampf(marcador.to_local(global_position).x, -ancho, ancho)
		return destino
	# Caja sólida del mueble (Cuerpo/CollisionShape3D en las escenas de objetos/).
	var forma_nodo := asiento.get_node_or_null("Cuerpo/CollisionShape3D") as CollisionShape3D
	var mitad := Vector3(0.25, 0.5, 0.25)
	var centro_local := Vector3.ZERO
	if forma_nodo and forma_nodo.shape is BoxShape3D:
		mitad = (forma_nodo.shape as BoxShape3D).size * 0.5
		centro_local = forma_nodo.position
	var local := asiento.global_transform.affine_inverse() * global_position - centro_local
	# Se elige la cara de la caja más próxima al personaje.
	var normal := Vector3(signf(local.x), 0.0, 0.0)
	var mitad_eje := mitad.x
	if absf(local.z) / maxf(mitad.z, 0.01) > absf(local.x) / maxf(mitad.x, 0.01):
		normal = Vector3(0.0, 0.0, signf(local.z))
		mitad_eje = mitad.z
	if normal == Vector3.ZERO:
		normal = Vector3.BACK
	var punto_local := centro_local + normal * minf(mitad_eje * 0.5, adelanto_asiento)
	# A lo largo del mueble (sofá, banco) el personaje se sienta frente a donde llegó.
	var lateral := Vector3(normal.z, 0.0, normal.x).abs()
	var limite := (mitad * lateral).length() - 0.3
	punto_local += lateral * clampf(local.dot(lateral), -maxf(limite, 0.0), maxf(limite, 0.0))
	var frente_global := (asiento.global_basis * normal).normalized()
	frente_global.y = 0.0
	return Transform3D(Basis.looking_at(-frente_global.normalized()), asiento.global_transform * punto_local)

func _cambiar_personaje(nombre: String) -> void:
	var escena := load(Partida.datos(nombre)["modelo"]) as PackedScene
	if escena == null:
		push_warning("No se pudo cargar el modelo de " + nombre)
		return
	var nuevo := escena.instantiate() as Node3D
	nuevo.name = nombre
	nuevo.transform = personaje.transform
	add_child(nuevo)
	var esqueletos := nuevo.find_children("*", "Skeleton3D", true, false)
	var reproductores := nuevo.find_children("*", "AnimationPlayer", true, false)
	if esqueletos.is_empty() or reproductores.is_empty():
		push_warning("El modelo de " + nombre + " no tiene esqueleto o animaciones")
		nuevo.queue_free()
		return
	# Se trasladan la zona de interacción y el punto de agarre de la mano.
	zona_interaccion.reparent(nuevo, false)
	var esqueleto := esqueletos[0] as Skeleton3D
	agarre_mano.reparent(esqueleto, false)
	agarre_mano.bone_idx = esqueleto.find_bone(agarre_mano.bone_name)
	personaje.queue_free()
	personaje = nuevo
	animaciones = reproductores[0] as AnimationPlayer
