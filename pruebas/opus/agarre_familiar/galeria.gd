extends "res://pruebas/opus/agarre_familiar/banco_comun.gd"
## Láminas del banco de pruebas, no del juego integrado. Cada fila es un objeto.
## Opciones: <personaje> <ids separados por comas o «todos»> <archivo.png> [cierre] [base]
## Con «base» se ven los dedos actuales de pose_transporte.gd para comparar.

const LADO := 400
const COLUMNAS := 6
var lienzo := SubViewport.new()
var camara := Camera3D.new()

func probar() -> void:
	montar(opcion(1, "Abuelita"))
	_estudio()
	var ids: Array = objetos.keys() if opcion(2, "todos") == "todos" else Array(opcion(2).split(","))
	var cierre := opcion(4, "1").to_float()
	var hoja := Image.create_empty(LADO * COLUMNAS, LADO * ids.size(), false, Image.FORMAT_RGB8)
	for fila in ids.size():
		if opcion(5) == "base":
			sujetar_base(ids[fila])
		else:
			sujetar(ids[fila], cierre)
		await asentar()
		var vistas := encuadres()
		for columna in vistas.size():
			camara.fov = vistas[columna][2]
			camara.near = vistas[columna][3]
			camara.look_at_from_position(vistas[columna][0], vistas[columna][1], Vector3.UP)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var foto := lienzo.get_texture().get_image()
			foto.convert(Image.FORMAT_RGB8)
			hoja.blit_rect(foto, Rect2i(0, 0, LADO, LADO), Vector2i(columna, fila) * LADO)
	hoja.save_png(opcion(3))
	print("RESULTADO lámina ", opcion(3), " filas: ", ids)
	desmontar()
	get_tree().quit()

## Frontal, lateral, la mano derecha de frente, desde fuera y desde arriba, y la
## izquierda. Cada vista es posición, centro, ángulo y plano de corte cercano.
func encuadres() -> Array:
	var base := marco().basis
	var mano := (hueso_global("RightHand").origin + hueso_global("RightHandMiddle2").origin) * 0.5
	var otra := (hueso_global("LeftHand").origin + hueso_global("LeftHandMiddle2").origin) * 0.5
	var cuerpo := marco().origin + Vector3.UP * 1.0
	return [
		[cuerpo + base * Vector3(-0.5, 0.25, 3.0), cuerpo, 40.0, 0.05],
		[cuerpo + base * Vector3(-3.0, 0.2, 0.3), cuerpo, 40.0, 0.05],
		[mano + base * Vector3(-0.25, 0.1, 0.7), mano, 26.0, 0.05],
		[mano + base * Vector3(-0.7, 0.15, -0.05), mano, 26.0, 0.05],
		[mano + base * Vector3(0.1, 0.7, 0.12), mano, 26.0, 0.05],
		[otra + base * Vector3(0.45, 0.2, 0.5), otra, 26.0, 0.05],
	]

func _estudio() -> void:
	get_window().unfocusable = true
	lienzo.size = Vector2i(LADO, LADO)
	lienzo.msaa_3d = Viewport.MSAA_4X
	lienzo.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(lienzo)
	lienzo.add_child(camara)
	camara.make_current()
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color(0.62, 0.68, 0.72)
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color.WHITE
	entorno.environment.ambient_light_energy = 0.55
	add_child(entorno)
	for giro in [Vector3(-45, 30, 0), Vector3(-20, -140, 0)]:
		var luz := DirectionalLight3D.new()
		luz.rotation_degrees = giro
		luz.light_energy = 0.8
		add_child(luz)
