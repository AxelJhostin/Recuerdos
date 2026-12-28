extends Node3D

const Sonidos := preload("res://scripts/sonidos.gd")
## Vista cercana de los marcos, con los brazos del personaje sobre los bordes.

var activo := false
var cuadro: Node3D
var original: Transform3D
var camara: Camera3D
var anterior: Camera3D
var giro: Node3D
var padre_original: Node3D
var huesos: Dictionary = {}
var esqueleto: Skeleton3D
var brazos: Array[Dictionary] = []
var jugador: Jugadora
var posicion_modelo: Vector3
var animaba := false
var escala_cabeza := Vector3.ONE
var inclinacion := Vector2.ZERO
var lectura: CanvasLayer
const DISTANCIA := 0.25

func _ready() -> void:
	jugador = get_parent().get_node("Jugadora")
	camara = Camera3D.new()
	camara.near = 0.03
	camara.fov = 65.0
	add_child(camara)
	giro = Node3D.new()
	camara.add_child(giro)
	lectura = preload("res://scripts/descripcion_cuadro.gd").new()
	add_child(lectura)

func comenzar(objeto: Node3D) -> void:
	if activo or not objeto or jugador.sentada:
		return
	cuadro = objeto
	original = cuadro.global_transform
	padre_original = cuadro.get_parent_node_3d()
	camara.fov = 65.0
	anterior = get_viewport().get_camera_3d()
	animaba = jugador.animaciones.is_playing()
	jugador.animaciones.pause()
	jugador.velocity = Vector3.ZERO
	jugador.set_physics_process(false)
	var frente := jugador.personaje.global_basis.z.normalized()
	esqueleto = jugador.agarre_mano.get_parent() as Skeleton3D
	var hombro_izq := esqueleto.get_bone_global_pose(esqueleto.find_bone("mixamorig_LeftArm")).origin
	var hombro_der := esqueleto.get_bone_global_pose(esqueleto.find_bone("mixamorig_RightArm")).origin
	camara.global_position = esqueleto.to_global(hombro_izq.lerp(hombro_der, 0.5)) + Vector3.UP * 0.16 + frente * 0.085
	camara.look_at(camara.global_position + frente)
	camara.make_current()
	# Usa la normal de la fotografía para presentar siempre la cara ilustrada.
	var normal := Vector3.ZERO
	var caja: AABB
	var primera := true
	for malla in cuadro.get_node("Modelo").find_children("*", "MeshInstance3D", true, false) + [cuadro.get_node("Modelo")]:
		if not malla is MeshInstance3D or not malla.mesh:
			continue
		var limites: AABB = malla.global_transform * malla.get_aabb()
		caja = limites if primera else caja.merge(limites)
		primera = false
		for i in malla.mesh.get_surface_count():
			var material = malla.mesh.surface_get_material(i)
			if material and (material.resource_name.begins_with("Recuerdo fotografico") or material.resource_name.begins_with("Crayones sobre papel")):
				var datos = malla.mesh.surface_get_arrays(i)
				for n in datos[Mesh.ARRAY_NORMAL]:
					normal += malla.global_basis * n
	if normal.length_squared() < 0.001:
		normal = Vector3.RIGHT
	var frente_original := Basis.looking_at(-normal.normalized(), Vector3.UP)
	var rotacion := camara.global_basis * frente_original.inverse()
	var factor := 0.20 / maxf(caja.size.x, maxf(caja.size.y, caja.size.z))
	cuadro.global_transform = Transform3D(rotacion.scaled(Vector3.ONE * factor) * original.basis, camara.global_position)
	var centro_local := original.affine_inverse() * caja.get_center()
	# Centrar el marco deja margen para las esquinas al girar en diagonal.
	giro.position = Vector3(0, 0, -DISTANCIA)
	giro.rotation = Vector3.ZERO
	cuadro.global_position = giro.global_position - cuadro.global_basis * centro_local
	cuadro.reparent(giro, true)
	# Medimos los cantos en el espacio de giro del marco.
	var limites_vista: AABB
	primera = true
	for malla in cuadro.find_children("*", "MeshInstance3D", true, false):
		var limites: AABB = giro.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		limites_vista = limites if primera else limites_vista.merge(limites)
		primera = false
	_separar_de_paredes(limites_vista, caja.get_center(), normal.normalized())
	inclinacion = Vector2.ZERO
	var cabeza := esqueleto.find_bone("mixamorig_Head")
	escala_cabeza = esqueleto.get_bone_pose_scale(cabeza)
	esqueleto.set_bone_pose_scale(cabeza, Vector3.ONE * 0.001)
	for lado in ["Left", "Right"]:
		var prefijo := "mixamorig_" + str(lado)
		var brazo := esqueleto.find_bone(prefijo + "Arm")
		var codo := esqueleto.find_bone(prefijo + "ForeArm")
		var mano := esqueleto.find_bone(prefijo + "Hand")
		for indice in esqueleto.get_bone_count():
			if indice in [brazo, codo] or esqueleto.get_bone_name(indice).begins_with(prefijo + "Hand"):
				huesos[indice] = esqueleto.get_bone_pose_rotation(indice)
				esqueleto.set_bone_pose_rotation(indice, esqueleto.get_bone_rest(indice).basis.get_rotation_quaternion())
		var medio := esqueleto.get_bone_rest(esqueleto.find_bone(prefijo + "HandMiddle1")).origin
		var indice_dedo := esqueleto.get_bone_rest(esqueleto.find_bone(prefijo + "HandIndex1")).origin
		var menique := esqueleto.get_bone_rest(esqueleto.find_bone(prefijo + "HandPinky1")).origin
		var signo := -1.0 if lado == "Left" else 1.0
		var dedos := Vector3(-signo * 0.60, 0.45, -0.75).normalized()
		var pulgar := Vector3(-signo * 0.22, 0.9, 0.75)
		var base_mano := Basis.looking_at(dedos, pulgar) * Basis.looking_at(medio.normalized(), (indice_dedo - menique).normalized()).inverse()
		var borde := limites_vista.get_center()
		borde.x += signo * limites_vista.size.x * 0.5
		borde.y -= limites_vista.size.y * 0.26
		borde.z = limites_vista.end.z
		# El nudillo queda junto al canto; la muñeca se calcula para cada modelo.
		var contacto_pulgar := borde + Vector3(-signo * 0.007, 0.012, 0.004)
		var nudillo := borde + Vector3(signo * 0.023, 0, -0.006)
		brazos.append({"brazo": brazo, "codo": codo, "mano": mano, "signo": signo,
			"base": base_mano, "nudillo": nudillo, "medio": medio,
			"pulgar": esqueleto.find_bone(prefijo + "HandThumb1"),
			"falange": esqueleto.find_bone(prefijo + "HandThumb2"), "contacto_pulgar": contacto_pulgar})
	activo = true
	_posar_brazos()
	Sonidos.accion(self, Sonidos.TOMAR_MARCO)
	get_tree().call_group(&"objetivos", &"registrar_evento", &"cuadro_observado", {"nodo": cuadro})
	lectura.mostrar(cuadro)

## Reserva espacio para todas las inclinaciones del marco y las puntas de los dedos.
## Se desplaza la postura visual completa; la cápsula permanece donde se pulsó E.
func _separar_de_paredes(limites: AABB, centro_original: Vector3, normal_foto: Vector3) -> void:
	posicion_modelo = jugador.personaje.position
	var radio := limites.position.abs().max(limites.end.abs()).length() + 0.04
	var centro := giro.global_position
	if not cuadro.is_in_group("objetos_transportables"):
		# El frente del cuadro colgado también sirve de límite si la malla de la
		# pared sobresale un poco de su colisión.
		var normal := normal_foto.slide(Vector3.UP).normalized()
		if normal.dot(jugador.global_position - centro_original) < 0:
			normal = -normal
		centro += normal * maxf(0, radio - normal.dot(centro - centro_original))

	# Detecta también la segunda pared de una esquina y obstáculos junto al portarretrato.
	var origen := jugador.global_position
	origen.y = giro.global_position.y
	var espacio := jugador.get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(origen, origen, 1, [jugador.get_rid()])
	for i in 8:
		consulta.to = origen + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 8) * (origen.distance_to(centro) + radio + 0.15)
		var choque := espacio.intersect_ray(consulta)
		if choque.is_empty():
			continue
		var normal: Vector3 = choque.normal
		if absf(normal.y) > 0.2:
			continue
		centro += normal * maxf(0, radio - normal.dot(centro - Vector3(choque.position)))
	var ajuste := centro - giro.global_position
	camara.global_position += ajuste
	jugador.personaje.global_position += ajuste

func _process(delta: float) -> void:
	if not activo:
		return
	var flechas := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	inclinacion.x = clampf(inclinacion.x + flechas.y * delta, -0.4, 0.4)
	inclinacion.y = clampf(inclinacion.y + flechas.x * delta, -0.5, 0.5)
	giro.rotation = Vector3(inclinacion.x, inclinacion.y, 0)
	var zoom := int(Input.is_physical_key_pressed(KEY_X)) - int(Input.is_physical_key_pressed(KEY_Z))
	camara.fov = clampf(camara.fov + zoom * 35.0 * delta, 40.0, 75.0)
	_posar_brazos()

func _posar_brazos() -> void:
	for cadena in brazos:
		var brazo: int = cadena.brazo
		var codo: int = cadena.codo
		var mano: int = cadena.mano
		var marco := esqueleto.global_transform.affine_inverse() * giro.global_transform
		var orientacion: Basis = marco.basis.orthonormalized() * cadena.base
		var destino: Vector3 = marco * Vector3(cadena.nudillo) - orientacion * Vector3(cadena.medio)
		var hombro := esqueleto.get_bone_global_pose(brazo).origin
		var eje := hombro.direction_to(destino)
		var superior := esqueleto.get_bone_rest(codo).origin.length()
		var inferior := esqueleto.get_bone_rest(mano).origin.length()
		var alcance := clampf(hombro.distance_to(destino), absf(superior - inferior) + 0.0001, superior + inferior - 0.0001)
		var avance := (superior * superior - inferior * inferior + alcance * alcance) / (2.0 * alcance)
		var lateral := esqueleto.global_basis.inverse() * camara.global_basis * Vector3(cadena.signo, -1.4, 0.2)
		var pliegue := lateral.slide(eje).normalized()
		var codo_destino := hombro + eje * avance + pliegue * sqrt(maxf(0.0, superior * superior - avance * avance))
		_orientar_segmento(brazo, codo, codo_destino)
		_orientar_segmento(codo, mano, hombro + eje * alcance)
		var antebrazo := esqueleto.get_bone_global_pose(codo).basis.orthonormalized()
		esqueleto.set_bone_pose_rotation(mano, (antebrazo.inverse() * orientacion).get_rotation_quaternion())
		_orientar_segmento(cadena.pulgar, cadena.falange, marco * Vector3(cadena.contacto_pulgar))

func _orientar_segmento(indice: int, hijo: int, destino: Vector3) -> void:
	var base_padre := esqueleto.get_bone_global_pose(esqueleto.get_bone_parent(indice)).basis.orthonormalized()
	var reposo := esqueleto.get_bone_rest(indice).basis.orthonormalized()
	var eje := reposo * esqueleto.get_bone_rest(hijo).origin.normalized()
	var direccion := base_padre.inverse() * esqueleto.get_bone_global_pose(indice).origin.direction_to(destino)
	esqueleto.set_bone_pose_rotation(indice, Quaternion(eje, direccion.normalized()) * reposo.get_rotation_quaternion())

func terminar() -> void:
	if not activo:
		return
	esqueleto.set_bone_pose_scale(esqueleto.find_bone("mixamorig_Head"), escala_cabeza)
	for indice in huesos:
		esqueleto.set_bone_pose_rotation(indice, huesos[indice])
	jugador.personaje.position = posicion_modelo
	huesos.clear()
	brazos.clear()
	cuadro.reparent(padre_original, true)
	cuadro.global_transform = original
	anterior.make_current()
	jugador.set_physics_process(true)
	if animaba:
		jugador.animaciones.play()
	activo = false
	get_tree().call_group(&"objetivos", &"registrar_evento", &"cuadro_devuelto", {"nodo": cuadro})
	cuadro = null
	lectura.ocultar()
	Sonidos.accion(self, Sonidos.DEVOLVER_MARCO)

func _input(event: InputEvent) -> void:
	if not activo:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_E, KEY_ESCAPE, KEY_Q]:
		terminar.call_deferred()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		inclinacion.x = clampf(inclinacion.x + event.relative.y * 0.004, -0.4, 0.4)
		inclinacion.y = clampf(inclinacion.y + event.relative.x * 0.004, -0.5, 0.5)
		giro.rotation = Vector3(inclinacion.x, inclinacion.y, 0)
	elif event is InputEventMouseButton and event.pressed:
		if lectura.panel.visible and lectura.panel.get_global_rect().has_point(event.position):
			return # La rueda desplaza la descripción cuando el puntero está encima.
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camara.fov = maxf(40, camara.fov - 3)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camara.fov = minf(75, camara.fov + 3)
