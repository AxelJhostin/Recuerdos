extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Capturas de prueba. Opciones: personaje, carpeta, caso, lugar («banco» o
## «casa») y mano libre («Right» o «Left»).
## Una lámina por caso: filas = momentos, columnas = espalda, costado, frente y mano.
## Con ventana y con --fixed-fps 60.

const LADO := 460
const COLUMNAS := 4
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
	var lugar_real := opcion(4, "banco") == "casa"
	var izquierda := opcion(5, "Right") == "Left"
	_escenario(lugar_real)
	for caso: String in CASOS:
		if opcion(3, caso) != caso:
			continue
		montar(personaje, lugar_real)
		puerta.derecha_ocupada = izquierda
		jugadora.get_node("SoporteCamara/Camera3D").current = false
		var abrir: bool = CASOS[caso][1]
		# La hoja abierta quedó del lado contrario al que la abrió.
		dejar(not abrir, -1.0)
		await pasos(3)
		var lugar := aproximar(CASOS[caso][0], abrir)
		print(caso, " ", lugar, " ", gesto.motivo)
		await pasos(3)
		await _secuencia(carpeta.path_join("%s_%s_%s%s.png" % ["casa" if lugar_real else "banco", personaje.to_lower(), caso, "_izquierda" if izquierda else ""]))
	terminar()

func _escenario(lugar_real: bool) -> void:
	for i in COLUMNAS:
		var vista := SubViewport.new()
		vista.size = Vector2i(LADO, LADO)
		vista.msaa_3d = Viewport.MSAA_4X
		vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var camara := Camera3D.new()
		camara.fov = 38 if i < 3 else 30
		camara.near = 0.02
		vista.add_child(camara)
		add_child(vista)
		vistas.append(vista)
		camaras.append(camara)
	if lugar_real:
		return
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

## Cada vista prueba varios ángulos y se queda con el primero sin obstáculos.
## Los grados se cuentan desde el frente del personaje hacia la mano que actúa.
const ANGULOS := [[128, 150, 170, 200, 220], [77, 95, 60, -80, -95, 110, -110], [35, 20, -20, 5, -40, 50, -60, 65]]

func _encuadrar() -> void:
	var marco := gesto.marco_personaje()
	var signo := -1.0 if gesto.lado == "Right" else 1.0
	var medio := marco * Vector3(0, 1.0, 0.15)
	var mano := hueso(gesto.lado + "HandMiddle1").origin
	for i in ANGULOS.size():
		var elegida := Vector3.INF
		for lejos: float in [2.3, 1.7, 1.3]:
			for grados: float in ANGULOS[i]:
				var giro := deg_to_rad(grados * signo)
				var lugar := marco * Vector3(sin(giro) * lejos, 1.3, cos(giro) * lejos)
				if not elegida.is_finite() and _se_ve(lugar, marco * Vector3(0, 1.3, 0)) and _se_ve(lugar, medio) and _se_ve(lugar, mano):
					elegida = lugar
		if not elegida.is_finite():
			elegida = marco * Vector3(signo * 1.2, 1.5, -1.6)
		camaras[i].look_at_from_position(elegida, medio)
	var cerca := mano + marco.basis * Vector3(signo * 0.45, 0.28, -0.28)
	for desvio: Vector3 in [Vector3(0.45, 0.28, -0.28), Vector3(0.1, 0.45, -0.38), Vector3(-0.35, 0.4, 0.25), Vector3(-0.5, 0.3, 0.0), Vector3(0.2, 0.4, 0.4), Vector3(0.0, 0.6, -0.1)]:
		var lugar := mano + marco.basis * (desvio * Vector3(signo, 1, 1))
		if _se_ve(lugar, mano + Vector3.UP * 0.03):
			cerca = lugar
			break
	camaras[3].look_at_from_position(cerca, mano)

func _se_ve(desde: Vector3, hasta: Vector3) -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(desde, desde.lerp(hasta, 0.93), 0xFFFFFFFF, [jugadora.get_rid()])
	rayo.hit_from_inside = true
	return get_viewport().find_world_3d().direct_space_state.intersect_ray(rayo).is_empty()

func _secuencia(archivo: String) -> void:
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
	var lamina := Image.create(LADO * COLUMNAS, LADO * filas.size(), false, Image.FORMAT_RGB8)
	for i in filas.size():
		lamina.blit_rect(filas[i], Rect2i(0, 0, LADO * COLUMNAS, LADO), Vector2i(0, LADO * i))
	lamina.save_png(archivo)

func _foto() -> Image:
	_encuadrar()
	await RenderingServer.frame_post_draw
	var fila := Image.create(LADO * COLUMNAS, LADO, false, Image.FORMAT_RGB8)
	for i in COLUMNAS:
		var imagen := vistas[i].get_texture().get_image()
		imagen.convert(Image.FORMAT_RGB8)
		fila.blit_rect(imagen, Rect2i(0, 0, LADO, LADO), Vector2i(LADO * i, 0))
	return fila
