extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Capturas del banco. Opciones: personaje, carpeta y, si se quiere, un solo caso.
## Una lámina por caso: filas = momentos, columnas = frente, costado y mano.
## Con ventana y con --fixed-fps 60.

const LADO := 460
const CASOS := {
	"abrir_sala": [SALA, true], "abrir_portico": [PORTICO, true],
	"cerrar_sala": [SALA, false], "cerrar_portico": [PORTICO, false],
}
var vistas: Array[SubViewport] = []
var camaras: Array[Camera3D] = []

func probar() -> void:
	var personaje := opcion(1, "Abuelita")
	var carpeta := opcion(2, "user://")
	DirAccess.make_dir_recursive_absolute(carpeta)
	_escenario()
	for caso: String in CASOS:
		if opcion(3, caso) != caso:
			continue
		montar(personaje)
		jugadora.get_node("SoporteCamara/Camera3D").current = false
		var abrir: bool = CASOS[caso][1]
		# La hoja abierta quedó del lado contrario al que la abrió.
		dejar(not abrir, -1.0)
		await pasos(3)
		var lugar := aproximar(CASOS[caso][0], abrir)
		print(caso, " ", lugar, " ", gesto.motivo)
		await pasos(3)
		await _secuencia(caso, carpeta, personaje)
	terminar()

func _escenario() -> void:
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color(0.78, 0.82, 0.86)
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color.WHITE
	entorno.environment.ambient_light_energy = 0.75
	add_child(entorno)
	for giro: Vector3 in [Vector3(-45, 35, 0), Vector3(-30, 200, 0)]:
		var sol := DirectionalLight3D.new()
		sol.rotation_degrees = giro
		sol.light_energy = 0.7
		add_child(sol)
	for i in 3:
		var vista := SubViewport.new()
		vista.size = Vector2i(LADO, LADO)
		vista.msaa_3d = Viewport.MSAA_4X
		vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var camara := Camera3D.new()
		camara.fov = 38 if i < 2 else 30
		camara.near = 0.02
		vista.add_child(camara)
		add_child(vista)
		vistas.append(vista)
		camaras.append(camara)

func _encuadrar() -> void:
	var marco := gesto.marco_personaje()
	var signo := -1.0 if gesto.lado == "Right" else 1.0
	var medio := marco * Vector3(0, 1.0, 0.15)
	# Vista desde el lado de la mano, algo por detrás; otra desde el lado opuesto.
	camaras[0].look_at_from_position(marco * Vector3(signo * 1.9, 1.35, -1.5), medio)
	camaras[1].look_at_from_position(marco * Vector3(signo * 2.4, 1.1, 0.55), medio)
	var mano := hueso(gesto.lado + "HandMiddle1").origin
	camaras[2].look_at_from_position(mano + marco.basis * Vector3(signo * 0.45, 0.28, -0.28), mano)

func _secuencia(caso: String, carpeta: String, personaje: String) -> void:
	var filas: Array[Image] = []
	filas.append(await _foto())
	print("  inicia ", puerta.pulsar(), " ", gesto.motivo, " ", gesto.lado)
	var hechas := {}
	for i in 240:
		await paso()
		var momento := ""
		if gesto.fase == Gesto.Fase.APROXIMAR and gesto._alcance.valor > 0.55:
			momento = "extension"
		elif gesto.fase == Gesto.Fase.ACOMPANAR:
			momento = "contacto" if not hechas.has("contacto") else ("acompana" if absf(puerta.progreso - hechas.contacto) > 0.08 else "")
		elif gesto.fase == Gesto.Fase.SOLTAR and gesto._cierre.valor < 0.5:
			momento = "suelta"
		elif gesto.fase == Gesto.Fase.RETIRAR and gesto._alcance.valor < 0.6:
			momento = "retira"
		if momento and not hechas.has(momento):
			hechas[momento] = puerta.progreso
			filas.append(await _foto())
			if momento in ["contacto", "acompana"]:
				print("  ", momento, " progreso ", snappedf(puerta.progreso, 0.001), " palma ", snappedf(palma_a_pomo(), 0.0001), " ", contacto_piel())
		if not gesto.esta_activo():
			break
	await pasos(4)
	filas.append(await _foto())
	print("  momentos ", hechas.keys(), " ", senales)
	var lamina := Image.create(LADO * 3, LADO * filas.size(), false, Image.FORMAT_RGB8)
	for i in filas.size():
		lamina.blit_rect(filas[i], Rect2i(0, 0, LADO * 3, LADO), Vector2i(0, LADO * i))
	lamina.save_png(carpeta.path_join("banco_%s_%s.png" % [personaje.to_lower(), caso]))

func _foto() -> Image:
	_encuadrar()
	await RenderingServer.frame_post_draw
	var fila := Image.create(LADO * 3, LADO, false, Image.FORMAT_RGB8)
	for i in 3:
		var imagen := vistas[i].get_texture().get_image()
		imagen.convert(Image.FORMAT_RGB8)
		fila.blit_rect(imagen, Rect2i(0, 0, LADO, LADO), Vector2i(LADO * i, 0))
	return fila
