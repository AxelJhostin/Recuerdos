@tool
extends Node3D

## Imagen de este marco. Al vaciar el campo se recupera la imagen original.
## Si el jugador elige otra imagen en la configuración, esa tiene prioridad.
@export var fotografia: Texture2D:
	set(valor):
		fotografia = valor
		if is_node_ready():
			aplicar_fotografia()

## Texto opcional para el equipo. La descripción guardada en Configuración
## tiene prioridad. Si ambos están vacíos, no aparece un panel de lectura.
@export_multiline var descripcion := ""

func descripcion_para_lectura() -> String:
	var configuracion := _configuracion() if not Engine.is_editor_hint() else null
	if configuracion:
		var personal: String = configuracion.descripcion(scene_file_path)
		if not personal.is_empty():
			return personal
	return descripcion.strip_edges()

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
					_ajustar_fotografia(material, pieza, superficie, imagen)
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

## Las fotos importadas ocupan solo una región de las UV del modelo.
## Medimos sus ejes sobre la superficie real, incluidas las escalas del marco,
## y normalizamos esa región. La textura original no define su proporción.
func _ajustar_fotografia(material: StandardMaterial3D, pieza: MeshInstance3D, superficie: int, nueva: Texture2D) -> void:
	var datos := pieza.mesh.surface_get_arrays(superficie)
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = datos[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = datos[Mesh.ARRAY_INDEX]
	var limites := Rect2(uv[0], Vector2.ZERO)
	for punto in uv:
		limites = limites.expand(punto)
	if limites.size.x <= 0.00001 or limites.size.y <= 0.00001:
		return
	var cantidad := indices.size() if not indices.is_empty() else vertices.size()
	for triangulo in range(0, cantidad - 2, 3):
		var a := indices[triangulo] if not indices.is_empty() else triangulo
		var b := indices[triangulo + 1] if not indices.is_empty() else triangulo + 1
		var c := indices[triangulo + 2] if not indices.is_empty() else triangulo + 2
		var duv1 := uv[b] - uv[a]
		var duv2 := uv[c] - uv[a]
		var determinante := duv1.cross(duv2)
		if absf(determinante) <= 0.00001:
			continue
		var lado1 := pieza.global_basis * (vertices[b] - vertices[a])
		var lado2 := pieza.global_basis * (vertices[c] - vertices[a])
		var eje_u := (lado1 * duv2.y - lado2 * duv1.y) / determinante
		var eje_v := (lado2 * duv1.x - lado1 * duv2.x) / determinante
		var ancho := eje_u.length() * limites.size.x
		var alto := eje_v.length() * limites.size.y
		if ancho <= 0.00001 or alto <= 0.00001:
			continue
		material.albedo_texture = _imagen_completa(nueva, ancho / alto)
		material.uv1_scale = Vector3(1.0 / limites.size.x, 1.0 / limites.size.y, 1.0)
		material.uv1_offset = Vector3(-limites.position.x / limites.size.x, -limites.position.y / limites.size.y, 0.0)
		material.texture_repeat = false
		return

## Conserva la foto entera y añade un paspartú crema si sobra espacio.
## Se genera al elegir/cargar la imagen, nunca durante cada fotograma.
func _imagen_completa(textura: Texture2D, proporcion: float) -> ImageTexture:
	var foto := textura.get_image().duplicate() as Image
	if foto.is_compressed():
		foto.decompress()
	foto.clear_mipmaps()
	foto.convert(Image.FORMAT_RGBA8)
	var alto := maxf(foto.get_height(), foto.get_width() / proporcion)
	var tamano := Vector2(proporcion * alto, alto)
	tamano *= minf(1.0, 2048.0 / maxf(tamano.x, tamano.y))
	var lienzo := Image.create(maxi(1, roundi(tamano.x)), maxi(1, roundi(tamano.y)), false, Image.FORMAT_RGBA8)
	lienzo.fill(Color(0.94, 0.90, 0.82))
	var factor := minf(float(lienzo.get_width()) / foto.get_width(), float(lienzo.get_height()) / foto.get_height())
	foto.resize(maxi(1, roundi(foto.get_width() * factor)), maxi(1, roundi(foto.get_height() * factor)), Image.INTERPOLATE_LANCZOS)
	var centro := (lienzo.get_size() - foto.get_size()) / 2
	lienzo.blend_rect(foto, Rect2i(Vector2i.ZERO, foto.get_size()), centro)
	lienzo.generate_mipmaps()
	return ImageTexture.create_from_image(lienzo)

func _al_cambiar_configuracion(clave: String) -> void:
	if clave == scene_file_path:
		aplicar_fotografia()

func _configuracion() -> Node:
	return get_node_or_null(^"/root/Configuracion")
