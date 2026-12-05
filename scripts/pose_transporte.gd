extends SkeletonModifier3D
## Mantiene los brazos en la pose de agarre mientras las piernas siguen animadas.

var rotaciones := {}

func tomar_pose() -> void:
	var esqueleto := get_skeleton()
	for lado in ["Right", "Left"]:
		for parte in ["Shoulder", "Arm", "ForeArm", "Hand"]:
			var indice := esqueleto.find_bone("mixamorig_" + lado + parte)
			if indice >= 0:
				rotaciones[indice] = esqueleto.get_bone_pose_rotation(indice)
	active = true

func _process_modification() -> void:
	var esqueleto := get_skeleton()
	for indice in rotaciones:
		esqueleto.set_bone_pose_rotation(indice, rotaciones[indice])
