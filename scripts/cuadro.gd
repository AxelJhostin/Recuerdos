@tool
extends Node3D

## Imagen de este marco. Al vaciar el campo se recupera la imagen original.
## Si el jugador elige otra imagen en la configuración, esa tiene prioridad.
@export var fotografia: Texture2D:
	set(valor):
		fotografia = valor
		if is_node_ready():
			aplicar_fotografia()

func _ready() -> void:
	if not Engine.is_editor_hint():
		var configuracion := _configuracion()
		if configuracion:
			configuracion.cuadro_cambiado.connect(_al_cambiar_configuracion)
	aplicar_fotografia()

func aplicar_fotografia() -> void:
	var imagen := _imagen_elegida()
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
				if imagen:
					material = original.duplicate() as StandardMaterial3D
					material.albedo_texture = imagen
					_recortar(material, original.albedo_texture, imagen)
				pieza.set_surface_override_material(superficie, material)

## Imagen de la configuración del jugador, la del inspector o null (original).
func _imagen_elegida() -> Texture2D:
	if not Engine.is_editor_hint():
		var configuracion := _configuracion()
		if configuracion:
			var personal: Texture2D = configuracion.textura(scene_file_path)
			if personal:
				return personal
	return fotografia

## Centra la imagen nueva y la recorta a la proporción de la original para que
## no se vea estirada dentro del marco.
func _recortar(material: StandardMaterial3D, anterior: Texture2D, nueva: Texture2D) -> void:
	material.uv1_scale = Vector3.ONE
	material.uv1_offset = Vector3.ZERO
	if anterior == null or anterior.get_height() == 0 or nueva.get_height() == 0:
		return
	var proporcion_marco := float(anterior.get_width()) / anterior.get_height()
	var proporcion_imagen := float(nueva.get_width()) / nueva.get_height()
	if proporcion_imagen > proporcion_marco:
		var escala := proporcion_marco / proporcion_imagen
		material.uv1_scale.x = escala
		material.uv1_offset.x = (1.0 - escala) / 2.0
	else:
		var escala := proporcion_imagen / proporcion_marco
		material.uv1_scale.y = escala
		material.uv1_offset.y = (1.0 - escala) / 2.0

func _al_cambiar_configuracion(clave: String) -> void:
	if clave == scene_file_path:
		aplicar_fotografia()

func _configuracion() -> Node:
	return get_node_or_null(^"/root/Configuracion")
