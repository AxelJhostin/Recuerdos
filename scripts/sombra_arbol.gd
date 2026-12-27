extends Node3D
## La copa visible mantiene el detalle original. Para los mapas de sombra
## se reutilizan los niveles de detalle que Godot importó del mismo GLB.

func _ready() -> void:
	for modelo: MeshInstance3D in $Modelo.find_children("*", "MeshInstance3D", true, false):
		if not modelo.mesh or modelo.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			continue
		var sombra := MeshInstance3D.new()
		sombra.name = "SombraArbol"
		sombra.mesh = modelo.mesh
		sombra.layers = modelo.layers
		sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		sombra.lod_bias = 0.065
		modelo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		modelo.add_child(sombra)
