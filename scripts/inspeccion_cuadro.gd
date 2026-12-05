extends Node3D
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
var blancos: Array[Marker3D] = []
var jugador: Jugadora
var animaba := false
var escala_cabeza := Vector3.ONE
var ancho := 0.5
var inclinacion := Vector2.ZERO
var distancia := 0.36

func _ready() -> void:
	jugador = get_parent().get_node("Jugadora")
	camara = Camera3D.new()
	camara.near = 0.03
	camara.fov = 65.0
	add_child(camara)
	giro = Node3D.new()
	camara.add_child(giro)

func cercano() -> Node3D:
	var resultado: Node3D
	var menor := INF
	for area in jugador.zona_interaccion.get_overlapping_areas():
		var objeto := area.get_parent() as Node3D
		if not objeto or not objeto.has_method("aplicar_fotografia"):
			continue
		var distancia_cuadro := jugador.global_position.distance_squared_to(area.global_position)
		if distancia_cuadro < menor:
			menor = distancia_cuadro
			resultado = objeto
	return resultado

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
	camara.global_position = jugador.global_position + Vector3.UP * 1.4 + frente * 0.02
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
	var factor := 0.29 / maxf(caja.size.x, maxf(caja.size.y, caja.size.z))
	cuadro.global_transform = Transform3D(rotacion.scaled(Vector3.ONE * factor) * original.basis, camara.global_position)
	var centro_local := original.affine_inverse() * caja.get_center()
	cuadro.global_position = camara.to_global(Vector3(0, -0.04, -distancia)) - cuadro.global_basis * centro_local
	cuadro.reparent(giro, true)
	# La anchura se mide después de orientar la imagen hacia la cámara.
	var limites_vista: AABB
	primera = true
	for malla in cuadro.find_children("*", "MeshInstance3D", true, false):
		var limites: AABB = camara.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		limites_vista = limites if primera else limites_vista.merge(limites)
		primera = false
	ancho = limites_vista.size.x
	inclinacion = Vector2.ZERO
	giro.rotation = Vector3.ZERO
	esqueleto = jugador.agarre_mano.get_parent() as Skeleton3D
	var cabeza := esqueleto.find_bone("mixamorig_Head")
	escala_cabeza = esqueleto.get_bone_pose_scale(cabeza)
	esqueleto.set_bone_pose_scale(cabeza, Vector3.ONE * 0.001)
	for lado in ["Left", "Right"]:
		for parte in ["Arm", "ForeArm", "Hand"]:
			var indice := esqueleto.find_bone("mixamorig_" + lado + parte)
			huesos[indice] = esqueleto.get_bone_pose_rotation(indice)
			esqueleto.set_bone_pose_rotation(indice, Quaternion.IDENTITY)
		var blanco := Marker3D.new()
		giro.add_child(blanco)
		blanco.position = Vector3((-1 if lado == "Left" else 1) * ancho * 0.65, -0.12, -distancia + 0.04)
		blancos.append(blanco)
	activo = true

func _process(delta: float) -> void:
	if not activo:
		return
	var flechas := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	inclinacion.x = clampf(inclinacion.x + flechas.y * delta, -0.4, 0.4)
	inclinacion.y = clampf(inclinacion.y + flechas.x * delta, -0.5, 0.5)
	giro.rotation = Vector3(inclinacion.x, inclinacion.y, 0)
	var zoom := int(Input.is_physical_key_pressed(KEY_X)) - int(Input.is_physical_key_pressed(KEY_Z))
	camara.fov = clampf(camara.fov + zoom * 35.0 * delta, 40.0, 75.0)
	for i in 2:
		var lado := "Left" if i == 0 else "Right"
		var mano := esqueleto.find_bone("mixamorig_" + lado + "Hand")
		var destino := esqueleto.to_local(blancos[i].global_position)
		for paso in 8:
			for parte in ["ForeArm", "Arm"]:
				var indice := esqueleto.find_bone("mixamorig_" + lado + parte)
				var posicion := esqueleto.get_bone_global_pose(indice).origin
				var actual := esqueleto.get_bone_global_pose(mano).origin - posicion
				var deseado := destino - posicion
				if actual.length_squared() < 0.00001 or deseado.length_squared() < 0.00001:
					continue
				var cambio := Basis(Quaternion(actual.normalized(), deseado.normalized()))
				var padre := esqueleto.get_bone_parent(indice)
				var base := esqueleto.get_bone_global_pose(padre).basis * esqueleto.get_bone_rest(indice).basis
				var local := base.inverse() * cambio * base
				esqueleto.set_bone_pose_rotation(indice, local.get_rotation_quaternion() * esqueleto.get_bone_pose_rotation(indice))
				esqueleto.force_update_all_bone_transforms()

func terminar() -> void:
	if not activo:
		return
	esqueleto.set_bone_pose_scale(esqueleto.find_bone("mixamorig_Head"), escala_cabeza)
	for indice in huesos:
		esqueleto.set_bone_pose_rotation(indice, huesos[indice])
	huesos.clear()
	for blanco in blancos:
		blanco.queue_free()
	blancos.clear()
	cuadro.reparent(padre_original, true)
	cuadro.global_transform = original
	anterior.make_current()
	jugador.set_physics_process(true)
	if animaba:
		jugador.animaciones.play()
	activo = false
	cuadro = null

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
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camara.fov = maxf(40, camara.fov - 3)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camara.fov = minf(75, camara.fov + 3)
