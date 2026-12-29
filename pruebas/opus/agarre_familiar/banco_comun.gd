extends "res://pruebas/opus/prueba.gd"
## Banco aislado para la mano. Toma a la Jugadora y los objetos reales de
## node_3d.tscn, sin poner el nivel en marcha. La postura del brazo y el punto de
## la palma salen de caminar.gd. Los dedos los pone el modificador DedosDePrueba,
## que solo existe aquí: en el juego los aplicará pose_transporte.gd.

const Perfiles := preload("res://scripts/agarre_familiar/perfiles.gd")
const LADOS := ["Right", "Left"]

## Ayuda de prueba. Aplica los dedos y, si hay destinos, lleva cada mano a su
## contacto con un brazo provisional de dos segmentos.
class DedosDePrueba extends SkeletonModifier3D:
	var rotaciones := {}
	## Prefijo del lado -> transformación de la mano en el espacio del esqueleto.
	var manos := {}
	var polos := {}
	## Distancia que le faltó a cada brazo para llegar, en metros.
	var faltante := {}
	## Poses finales. Godot descarta el resultado de los modificadores al terminar
	## el fotograma, así que hay que copiarlas aquí para poder medirlas.
	var finales: Array[Transform3D] = []
	func _process_modification() -> void:
		var s := get_skeleton()
		for lado: String in manos:
			_brazo(s, lado, manos[lado])
		for indice in rotaciones:
			s.set_bone_pose_rotation(indice, rotaciones[indice])
		finales.clear()
		for hueso in s.get_bone_count():
			finales.append(s.global_transform * s.get_bone_global_pose(hueso))
	func _brazo(s: Skeleton3D, lado: String, meta: Transform3D) -> void:
		var a := s.find_bone("mixamorig_" + lado + "Arm")
		var b := s.find_bone("mixamorig_" + lado + "ForeArm")
		var c := s.find_bone("mixamorig_" + lado + "Hand")
		var hombro := s.get_bone_global_pose(a).origin
		var largo := hombro.distance_to(s.get_bone_global_pose(b).origin)
		var corto := s.get_bone_global_pose(b).origin.distance_to(s.get_bone_global_pose(c).origin)
		var hacia := meta.origin - hombro
		var distancia := clampf(hacia.length(), absf(largo - corto) + 0.0001, (largo + corto) * 0.999)
		faltante[lado] = maxf(0.0, hacia.length() - distancia) * s.global_basis.get_scale().x
		var eje := hacia.normalized()
		var x := (distancia * distancia + largo * largo - corto * corto) / (2.0 * distancia)
		var codo := hombro + eje * x + (polos[lado] as Vector3).slide(eje).normalized() * sqrt(maxf(0.0, largo * largo - x * x))
		_apuntar(s, a, b, codo)
		_apuntar(s, b, c, hombro + eje * distancia)
		var mano := s.get_bone_global_pose(c)
		s.set_bone_global_pose(c, Transform3D(meta.basis.scaled_local(mano.basis.get_scale()), mano.origin))
	func _apuntar(s: Skeleton3D, hueso: int, hijo: int, destino: Vector3) -> void:
		var pose := s.get_bone_global_pose(hueso)
		var giro := Quaternion(pose.origin.direction_to(s.get_bone_global_pose(hijo).origin), pose.origin.direction_to(destino))
		pose.basis = Basis(giro) * pose.basis
		s.set_bone_global_pose(hueso, pose)

var jugadora: Jugadora
var esqueleto: Skeleton3D
var dedos: DedosDePrueba
## Identificador estable -> objeto real, con la escala y el marcador del nivel.
var objetos := {}

func montar(personaje: String) -> void:
	desmontar()
	Partida.personaje = personaje
	var sueltos := Node.get_orphan_node_ids()
	var nivel := (load(JUEGO) as PackedScene).instantiate()
	jugadora = nivel.get_node("Jugadora")
	for nodo in [jugadora] + _transportables(nivel):
		var giro: Vector3 = nodo.scale
		nodo.owner = null
		nodo.get_parent().remove_child(nodo)
		add_child(nodo)
		nodo.transform = Transform3D(Basis.from_scale(giro), Vector3.ZERO)
		if nodo != jugadora:
			nodo.visible = false
			objetos[identificador(nodo)] = nodo
	nivel.free()
	# Temporizadores y reproductores que el nivel crea al instanciarse y que solo
	# adopta al entrar en el árbol, algo que en este banco no ocurre.
	for id in Node.get_orphan_node_ids():
		if id not in sueltos:
			instance_from_id(id).free()
	jugadora.set_physics_process(false)
	esqueleto = jugadora.agarre_mano.get_parent()
	dedos = DedosDePrueba.new()
	esqueleto.add_child(dedos)

func desmontar() -> void:
	for nodo in objetos.values() + [jugadora]:
		if is_instance_valid(nodo):
			nodo.free()
	for cuerpo in get_children():
		if cuerpo is StaticBody3D:
			cuerpo.free()
	_mallas.clear()
	objetos.clear()
	jugadora = null

func _transportables(nivel: Node) -> Array:
	var lista := [nivel.get_node("Osito_Innerscene")]
	for nodo in nivel.get_node("Objetos").find_children("*", "Node3D", true, false):
		if nodo.is_in_group("objetos_transportables"):
			lista.append(nodo)
	return lista

static func identificador(objeto: Node) -> String:
	return objeto.scene_file_path.get_file().get_basename() if objeto.name != "Osito_Innerscene" else "osito"

## Caja de la geometría visible en el espacio pedido, igual que agarre_oso.gd.
static func limites(objeto: Node3D, espacio: Transform3D) -> AABB:
	var total := AABB()
	for malla: MeshInstance3D in objeto.find_children("*", "MeshInstance3D", true, false):
		if malla.mesh:
			var caja := espacio * malla.global_transform * malla.get_aabb()
			total = total.merge(caja) if total.has_surface() else caja
	return total

func perfil_de(objeto: Node3D) -> Dictionary:
	return Perfiles.perfil(objeto, limites(objeto, objeto.global_transform.affine_inverse()))

func huesos_de_dedos(lado: String) -> Array[int]:
	var lista: Array[int] = []
	for i in esqueleto.get_bone_count():
		var nombre := esqueleto.get_bone_name(i)
		if nombre.begins_with("mixamorig_" + lado + "Hand") and nombre.right(1).is_valid_int():
			lista.append(i)
	return lista

func _elegir(id: String) -> Node3D:
	for otro in objetos:
		objetos[otro].visible = otro == id
	return objetos[id]

func _posar(objeto: Node3D) -> void:
	var fino := limites(objeto, Transform3D.IDENTITY).size.y < 0.06
	jugadora.preparar_transporte(objeto.is_in_group("con_asa"), fino)

## Agarre de la base 2ea5d1c: brazo del clip, dedos y orientación de entonces.
func sujetar_base(id: String) -> void:
	var objeto := _elegir(id)
	_posar(objeto)
	dedos.rotaciones = {}
	dedos.manos = {}
	var datos := perfil_de(objeto)
	objeto.global_basis = (marco().basis * (datos.derecha as Transform3D).basis.inverse()).scaled_local(objeto.scale)
	var mano := esqueleto.get_bone_global_pose(esqueleto.find_bone("mixamorig_RightHand"))
	objeto.global_position = esqueleto.global_transform * mano * jugadora.punto_agarre.position - objeto.global_basis * (datos.derecha as Transform3D).origin

## Agarre con los datos del módulo. El brazo es provisional, pero el punto de
## reposo es el mismo que usa la rama de Codex (3a42e32).
func sujetar(id: String, cierre := 1.0) -> Dictionary:
	var objeto := _elegir(id)
	_posar(objeto)
	var datos := perfil_de(objeto)
	var hombro := marco().affine_inverse() * esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("mixamorig_RightArm")).origin
	var contacto := marco() * (hombro + Vector3(-0.045, -0.245, 0.235))
	objeto.global_basis = (marco().basis * (datos.giro as Basis)).scaled_local(objeto.scale)
	objeto.global_position = contacto - objeto.global_basis * (datos.derecha as Transform3D).origin
	dedos.manos = {"Right": _destino(datos, contacto, false)}
	var ejes := esqueleto.global_basis.orthonormalized().inverse() * marco().basis
	dedos.polos = {"Right": ejes * Vector3(-0.6, -1, -0.45), "Left": ejes * Vector3(0.6, -1, -0.45)}
	if datos.dos_manos:
		dedos.manos.Left = _destino(datos, objeto.global_transform * (datos.izquierda as Transform3D).origin, true)
	cerrar(datos, cierre)
	return datos

## Mano que deja la palma en «contacto» con la orientación del perfil.
func _destino(datos: Dictionary, contacto: Vector3, izquierda: bool) -> Transform3D:
	var apoyo := Perfiles.apoyo_palma(esqueleto, datos, izquierda)
	var base := esqueleto.global_basis.orthonormalized().inverse() * marco().basis * apoyo.basis.inverse()
	return Transform3D(base, esqueleto.global_transform.affine_inverse() * contacto - base * apoyo.origin)

func cerrar(datos: Dictionary, cierre: float) -> void:
	dedos.rotaciones = Perfiles.rotaciones(Perfiles.preparar(esqueleto, datos, false), cierre)
	if datos.dos_manos:
		dedos.rotaciones.merge(Perfiles.rotaciones(Perfiles.preparar(esqueleto, datos, true), cierre))

## Espacio del personaje en metros, con el frente en +Z.
func marco() -> Transform3D:
	return Transform3D(jugadora.personaje.global_basis.orthonormalized(), jugadora.personaje.global_position)

func hueso_global(nombre: String) -> Transform3D:
	return dedos.finales[esqueleto.find_bone("mixamorig_" + nombre)]

## Espera a que el modificador haya calculado la postura pedida.
func asentar() -> void:
	for i in 2:
		await get_tree().process_frame
	await esqueleto.skeleton_updated
	# No seguir dentro de la señal: quien espera puede liberar el esqueleto.
	await get_tree().process_frame

## Radio de la piel alrededor de cada falange en metros. Medido en las mallas de
## los dos personajes, que difieren en menos de 2 mm.
const RADIOS := [0.013, 0.0113, 0.0085]
const RADIOS_PULGAR := [0.018, 0.0134, 0.01]
## Puntos de cada falange que se comparan con el objeto. La base del dedo y casi
## toda la del pulgar están dentro de la carne de la palma y no cuentan.
static func muestras(dedo: String, tramo: int) -> Array:
	if tramo > 0:
		return [0.5, 1.0]
	return [1.0] if dedo == "Thumb" else [0.6, 1.0]

const CAPA_MALLAS := 1 << 24
var _mallas := {}

## Malla visible como colisión, sin el follaje, en un lugar fijo y sin la escala del
## objeto. Devuelve su origen. Las consultas se convierten a ese espacio.
func malla_de(id: String) -> Vector3:
	if not _mallas.has(id):
		var objeto: Node3D = objetos[id]
		var caras := PackedVector3Array()
		var a_local := Transform3D(Basis.from_scale(objeto.scale), Vector3.ZERO) * objeto.global_transform.affine_inverse()
		for malla: MeshInstance3D in objeto.find_children("*", "MeshInstance3D", true, false):
			# Las hojas ceden: los dedos solo se detienen en la maceta y la tierra.
			var follaje := malla.name.ends_with("leaves") or malla.name.ends_with("plant")
			if malla.mesh and not follaje:
				caras.append_array(a_local * malla.global_transform * malla.mesh.get_faces())
		var forma := ConcavePolygonShape3D.new()
		forma.backface_collision = true
		forma.set_faces(caras)
		var colision := CollisionShape3D.new()
		colision.shape = forma
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = CAPA_MALLAS
		cuerpo.add_child(colision)
		cuerpo.position = Vector3(100 + 6 * _mallas.size(), 0, 0)
		add_child(cuerpo)
		_mallas[id] = cuerpo.position
	return _mallas[id]

func toca(punto: Vector3, radio: float) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = radio
	consulta.shape = esfera
	consulta.transform.origin = punto
	consulta.collision_mask = CAPA_MALLAS
	return not get_viewport().find_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()

## Distancia sin signo a la superficie, hasta 6 cm.
func distancia(punto: Vector3) -> float:
	if not toca(punto, 0.06):
		return 0.06
	var cerca := 0.0
	var lejos := 0.06
	for i in 7:
		var medio := (cerca + lejos) * 0.5
		if toca(punto, medio):
			lejos = medio
		else:
			cerca = medio
	return lejos

## Verdadero si el eje del hueso cruza la superficie.
func cruza(desde: Vector3, hasta: Vector3) -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(desde, hasta, CAPA_MALLAS)
	rayo.hit_back_faces = true
	return not get_viewport().find_world_3d().direct_space_state.intersect_ray(rayo).is_empty()

## Lleva un punto del hueso de la mano, en unidades del esqueleto, a la copia de
## colisión del objeto. Sale solo de los datos del perfil, sin depender del brazo.
func mano_en_malla(id: String, datos: Dictionary, izquierda: bool) -> Transform3D:
	var escala: Vector3 = objetos[id].scale
	var unidad := esqueleto.global_basis.get_scale().x
	var apoyo := Perfiles.apoyo_palma(esqueleto, datos, izquierda)
	var contacto: Vector3 = (datos.izquierda if izquierda else datos.derecha).origin * escala
	var giro := (datos.giro as Basis).inverse() * apoyo.basis.inverse()
	return Transform3D(giro * unidad, malla_de(id) + contacto - giro * apoyo.origin * unidad)
