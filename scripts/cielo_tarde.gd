@tool
extends Sky3D
## Cielo de tarde fijo, alineado con la luz de la sala.

func _ready() -> void:
	editor_time_enabled = false
	game_time_enabled = false
	current_time = 16.0
	tod.pause()
	lights_enabled = false
	fog_enabled = false
	# El sol existente ilumina la sala. El disco del cielo usa su dirección.
	var luz := get_parent().get_node_or_null("LuzSolar") as DirectionalLight3D
	if luz:
		var direccion := luz.global_basis.z.normalized()
		sky.sun_altitude = acos(clampf(direccion.y, -1.0, 1.0))
		sky.sun_azimuth = atan2(direccion.x, direccion.z)
	sky.cumulus_coverage = 0.25
