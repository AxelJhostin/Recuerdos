extends SkeletonModifier3D
## Mantiene los brazos en la pose de agarre mientras las piernas siguen animadas.

var rotaciones := {}

func tomar_pose(asa: bool, fino: bool) -> void:
	rotaciones.clear()
	var esqueleto := get_skeleton()
	for lado in ["Right", "Left"]:
		for parte in ["Shoulder", "Arm", "ForeArm", "Hand"]:
			var indice := esqueleto.find_bone("mixamorig_" + lado + parte)
			if indice >= 0:
				rotaciones[indice] = esqueleto.get_bone_pose_rotation(indice)
	_ajustar_dedos(esqueleto, asa, fino)
	active = true

func _ajustar_dedos(esqueleto: Skeleton3D, asa: bool, fino: bool) -> void:
	# Las orientaciones locales de los huesos difieren entre los dos modelos.
	# Construir el plano de la palma a partir de los nudillos en la pose de transporte.
	var prefijo := "mixamorig_RightHand"
	var puntos: Array[Vector3] = []
	for parte in ["", "Index1", "Middle1", "Pinky1"]:
		var hueso := esqueleto.find_bone(prefijo + parte)
		if hueso < 0:
			return
		puntos.append(esqueleto.get_bone_global_pose(hueso).origin)
	var eje := (puntos[1] - puntos[3]).normalized()
	var avance := (puntos[2] - puntos[0]).slide(eje).normalized()
	var angulos := Vector3(24, 57, 80)
	if asa:
		angulos = Vector3(54, 124, 172)
	elif fino:
		angulos = Vector3(38, 83, 111)
	for dedo in ["Index", "Middle", "Ring", "Pinky"]:
		var padre := esqueleto.get_bone_global_pose(esqueleto.find_bone(prefijo)).basis.orthonormalized()
		for tramo in 3:
			var id := esqueleto.find_bone(prefijo + dedo + str(tramo + 1))
			var hijo := esqueleto.find_bone(prefijo + dedo + str(tramo + 2))
			if id < 0 or hijo < 0:
				break
			var local := esqueleto.get_bone_pose_rotation(id)
			var direccion := padre * (local * esqueleto.get_bone_rest(hijo).origin.normalized())
			var objetivo := avance.rotated(eje, deg_to_rad(angulos[tramo]))
			var ajuste := Quaternion(direccion.normalized(), objetivo)
			var resultado := (padre.inverse() * Basis(ajuste) * padre * Basis(local)).orthonormalized()
			rotaciones[id] = resultado.get_rotation_quaternion()
			padre = padre * resultado


func _process_modification() -> void:
	var esqueleto := get_skeleton()
	for indice in rotaciones:
		esqueleto.set_bone_pose_rotation(indice, rotaciones[indice])
