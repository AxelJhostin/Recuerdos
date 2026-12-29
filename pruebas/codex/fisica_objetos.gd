extends SceneTree
## Ejecutar en la copia de pruebas con --headless --fixed-fps 60.
const INICIO := Vector3(0, 0.05, -8)
var nivel
var jugador
var fallos := 0

func _initialize() -> void:
	_probar.call_deferred()

func _esperar(pasos: int) -> void:
	for paso in pasos:
		await physics_frame

func _comprobar(ok: bool, caso: String) -> void:
	if not ok:
		fallos += 1
		push_error(caso)

func _obstaculo(centro: Vector3, medidas: Vector3) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = medidas
	forma.shape = caja
	cuerpo.add_child(forma)
	nivel.add_child(cuerpo)
	cuerpo.global_position = centro
	return cuerpo

func _situar() -> void:
	jugador.global_position = INICIO
	jugador.personaje.rotation.y = PI
	await _esperar(16)

func _probar() -> void:
	for nombre in ["Abuelita", "Abuelito"]:
		root.get_node("Partida").personaje = nombre
		change_scene_to_file("res://node_3d.tscn")
		await scene_changed
		nivel = current_scene
		jugador = nivel.jugadora
		await _situar()
		await _probar_suelo()
		var bandeja := nivel.find_child("Bandeja de sobremesa", true, false) as Node3D
		bandeja.global_position = INICIO + Vector3(0, 0.5, -0.8)
		await _esperar(5)
		var inicial := bandeja.global_transform
		nivel._recoger_objeto(nivel._area_de(bandeja))
		await _esperar(8)
		_comprobar(jugador.gesticulando and not nivel.objeto_en_manos and bandeja.global_transform.is_equal_approx(inicial),
				"Movió la bandeja antes de alcanzarla")
		var tiempo: float = nivel.tiempo_gesto
		nivel._recoger_objeto(nivel._area_de(bandeja))
		nivel._alternar_asiento()
		paused = true
		await _esperar(5)
		paused = false
		_comprobar(nivel.tiempo_gesto == tiempo, "El doble clic o la pausa alteraron el gesto")
		await _esperar_gesto()
		await _esperar(15)
		_comprobar(nivel.objeto_en_manos == bandeja, "Agarre")
		# Con dos manos la bandeja sobresale hacia delante. La cápsula por sí sola no frenaría a tiempo.
		var pared := _obstaculo(Vector3(0, 0.9, -9), Vector3(0.66, 2, 0.1))
		await _esperar(3)
		Input.action_press("ui_up")
		Input.action_press("correr")
		var minimo := 10.0
		for paso in 23:
			await physics_frame
			minimo = minf(minimo, nivel._limites_visibles(bandeja).position.z)
		Input.action_release("ui_up")
		Input.action_release("correr")
		print(nombre, " distancia mínima al muro ", minimo + 8.95)
		_comprobar(minimo >= -8.951, "La bandeja atravesó el muro")
		var detenido: float = jugador.global_position.z
		Input.action_press("ui_down")
		await _esperar(12)
		Input.action_release("ui_down")
		_comprobar(jugador.global_position.z > detenido + 0.2, "No pudo retroceder")
		pared.queue_free()
		await _situar()
		# Un giro hacia un obstáculo debe parar antes de alcanzar el tablero.
		var borde: float = nivel._limites_visibles(bandeja).position.z - 0.06
		var mueble := _obstaculo(Vector3(0, 0.55, borde - 0.05), Vector3(2, 1.1, 0.1))
		await _esperar(3)
		Input.action_press("ui_left")
		for paso in 25:
			await physics_frame
			_comprobar(nivel._limites_visibles(bandeja).position.z >= borde - 0.002, "Giro dentro del mueble")
		Input.action_release("ui_left")
		mueble.queue_free()
		await _situar()
		var centro := Vector3(0, 0.35, -8.77)
		var mesa := _obstaculo(centro + Vector3.RIGHT * 0.34, Vector3(0.72, 0.7, 0.8))
		await _esperar(3)
		nivel._colocar_objeto()
		await _esperar_gesto()
		_comprobar(nivel.objeto_en_manos == bandeja, "Aceptó un apoyo de solo medio tablero")
		if nivel.objeto_en_manos:
			mesa.global_position = centro
			var taza := nivel.find_child("Taza del patio 1", true, false) as Node3D
			var anterior := taza.global_position
			taza.global_position = centro + Vector3.UP * 0.35
			taza.global_position.y += 0.7 - nivel._limites_visibles(taza).position.y
			await _esperar(3)
			nivel._colocar_objeto()
			await _esperar_gesto()
			_comprobar(nivel.objeto_en_manos == bandeja, "Superposición con taza")
			var ocupada := taza.global_position
			taza.global_position = anterior
			await _esperar(3)
			nivel._colocar_objeto()
			await _esperar(8)
			_comprobar(jugador.gesticulando and nivel.objeto_en_manos == bandeja, "Soltó antes de apoyar")
			taza.global_position = ocupada
			await _esperar_gesto()
			_comprobar(nivel.objeto_en_manos == bandeja, "Soltó sobre un apoyo que dejó de estar libre")
			taza.global_position = anterior
			await _esperar(3)
			nivel._colocar_objeto()
			await _esperar_gesto()
			_comprobar(not nivel.objeto_en_manos and absf(nivel._limites_visibles(bandeja).position.y - 0.7) < 0.002, "Base fuera del tablero")
	print("Fallos de física ", fallos)
	if fallos:
		quit(1)
	else:
		root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)


func _esperar_gesto() -> void:
	for i in 100:
		if not nivel.jugadora.gesticulando:
			return
		await _esperar(1)
	_comprobar(false, "El gesto no terminó")

func _probar_suelo() -> void:
	var carta := nivel.find_child("Carta abierta", true, false) as Node3D
	var original := carta.global_transform
	carta.global_position = Vector3(0, 0, -8.65)
	carta.global_position.y -= nivel._limites_visibles(carta).position.y
	await _esperar(5)
	nivel._recoger_objeto(nivel._area_de(carta))
	await _esperar(30)
	var distancia: float = jugador.punto_agarre.global_position.distance_to(carta.global_transform * nivel.contacto_local)
	_comprobar(distancia < 0.025 and not nivel.objeto_en_manos, "Contacto con la carta en el suelo " + str(distancia))
	await _esperar_gesto()
	_comprobar(nivel.objeto_en_manos == carta, "No levantó la carta")
	nivel._colocar_objeto()
	await _esperar_gesto()
	_comprobar(not nivel.objeto_en_manos and not jugador.pose_transporte.active, "No retiró la mano")
	carta.global_transform = original
	await _esperar(5)
