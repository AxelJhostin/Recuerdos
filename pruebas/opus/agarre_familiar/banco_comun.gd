extends "res://pruebas/opus/prueba.gd"
## Banco aislado para la mano. Toma a la Jugadora y los objetos reales de
## node_3d.tscn, sin poner el nivel en marcha. La postura del brazo y el punto de
## la palma salen de caminar.gd. Los dedos los pone el modificador DedosDePrueba,
## que solo existe aquí: en el juego los aplicará pose_transporte.gd.

const Perfiles := preload("res://scripts/agarre_familiar/perfiles.gd")
const LADOS := ["Right", "Left"]

class DedosDePrueba extends SkeletonModifier3D:
	var rotaciones := {}
	func _process_modification() -> void:
		for indice in rotaciones:
			get_skeleton().set_bone_pose_rotation(indice, rotaciones[indice])

var jugadora: Jugadora
var esqueleto: Skeleton3D
var dedos: DedosDePrueba
## Identificador estable -> objeto real, con la escala y el marcador del nivel.
var objetos := {}

func montar(personaje: String) -> void:
	desmontar()
	Partida.personaje = personaje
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
	jugadora.set_physics_process(false)
	esqueleto = jugadora.agarre_mano.get_parent()
	dedos = DedosDePrueba.new()
	esqueleto.add_child(dedos)

func desmontar() -> void:
	for nodo in objetos.values() + [jugadora]:
		if is_instance_valid(nodo):
			nodo.free()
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
