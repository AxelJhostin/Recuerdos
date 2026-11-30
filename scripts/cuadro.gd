@tool
extends Node3D

## Imagen de este marco. Al vaciar el campo se recupera la imagen original.
@export var fotografia: Texture2D:
	set(valor):
		fotografia = valor
		if is_node_ready():
			aplicar_fotografia()

func _ready() -> void:
	aplicar_fotografia()

func aplicar_fotografia() -> void:
	for nodo in $Modelo.find_children("*", "MeshInstance3D", true, false) + [$Modelo]:
		var pieza := nodo as MeshInstance3D
		if pieza == null or pieza.mesh == null:
			continue
		for superficie in pieza.mesh.get_surface_count():
			var original := pieza.mesh.surface_get_material(superficie) as StandardMaterial3D
			if original == null:
				continue
			if original.resource_name.begins_with("Recuerdo fotografico") or original.resource_name.begins_with("Crayones sobre papel"):
				var material: StandardMaterial3D = null
				if fotografia:
					material = original.duplicate() as StandardMaterial3D
					material.albedo_texture = fotografia
				pieza.set_surface_override_material(superficie, material)
