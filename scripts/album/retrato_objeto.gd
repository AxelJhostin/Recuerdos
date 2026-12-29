extends SubViewport
## Imagen quieta de un objeto de la casa para el álbum. Usa solo sus mallas, sin
## scripts, colisiones ni grupos, para no mezclarse con el nivel que esté abierto.

const LADO := 768

var _pieza: Node3D
var _camara := Camera3D.new()

func _ready() -> void:
	size = Vector2i(LADO, LADO)
	own_world_3d = true
	transparent_bg = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	_camara.fov = 30.0
	_camara.environment = Environment.new()
	_camara.environment.background_mode = Environment.BG_COLOR
	_camara.environment.background_color = Color(1, 0.976, 0.929, 0)
	_camara.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_camara.environment.ambient_light_color = Color(1, 0.95, 0.88)
	_camara.environment.ambient_light_energy = 0.65
	add_child(_camara)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-42, 35, 0)
	luz.light_energy = 1.15
	add_child(luz)

## Textura del objeto, o null si su escena no se puede abrir.
func de(ruta: String) -> Texture2D:
	vaciar()
	var escena := load(ruta) as PackedScene
	if escena == null:
		return null
	var original := escena.instantiate() as Node3D
	_pieza = Node3D.new()
	var limites := AABB()
	for malla: MeshInstance3D in original.find_children("*", "MeshInstance3D", true, false):
		if malla.mesh == null or not malla.visible:
			continue
		var copia := MeshInstance3D.new()
		copia.mesh = malla.mesh
		copia.material_override = malla.material_override
		for i in malla.get_surface_override_material_count():
			copia.set_surface_override_material(i, malla.get_surface_override_material(i))
		copia.transform = _respecto_a(malla, original)
		_pieza.add_child(copia)
		var caja := copia.transform * malla.mesh.get_aabb()
		limites = limites.merge(caja) if limites.has_volume() else caja
	_liberar(original)
	add_child(_pieza)
	# Algo de lado y desde arriba, como se ven sobre la mesa.
	var radio := maxf(limites.size.length() / 2.0, 0.01)
	var distancia := radio / sin(deg_to_rad(_camara.fov / 2.0)) * 1.05
	var mirada := Vector3(0.45, 0.42, 1.0).normalized()
	_camara.near = distancia * 0.05
	_camara.far = distancia * 4.0
	_camara.look_at_from_position(limites.get_center() + mirada * distancia, limites.get_center())
	render_target_update_mode = SubViewport.UPDATE_ONCE
	return get_texture()

func vaciar() -> void:
	if _pieza:
		remove_child(_pieza)
		_pieza.queue_free()
		_pieza = null

## Un script puede crear nodos propios que solo adopta al entrar en el nivel. Aquí
## nunca entra, así que se liberan con él.
static func _liberar(original: Node) -> void:
	for propiedad in original.get_property_list():
		if propiedad.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var valor: Variant = original.get(propiedad.name)
			if valor is Node and is_instance_valid(valor) and valor.get_parent() == null:
				valor.free()
	original.free()

static func _respecto_a(nodo: Node3D, raiz: Node3D) -> Transform3D:
	var total := Transform3D.IDENTITY
	var paso: Node = nodo
	while paso != raiz and paso is Node3D:
		total = (paso as Node3D).transform * total
		paso = paso.get_parent()
	return total
