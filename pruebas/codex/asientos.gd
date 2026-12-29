extends "res://pruebas/codex/seleccion.gd"
## Copia de pruebas con Godot a 60 pasos de física por segundo.
func _probar() -> void:
	for nombre in ["Abuelita", "Abuelito"]:
		root.get_node("Partida").personaje = nombre
		change_scene_to_file("res://node_3d.tscn")
		await scene_changed
		nivel = current_scene
		jugador = nivel.jugadora
		var asientos := get_nodes_in_group("asientos")
		_verificar(asientos.size() == 6, "Se esperaban seis asientos")
		for area in asientos:
			await _probar_asiento(area.get_parent())
		print(nombre, " · asientos ", asientos.size())
	print("Fallos de asientos ", fallos)
	if fallos:
		quit(1)
	else:
		root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func _probar_asiento(mueble: Node3D) -> void:
	var marca := mueble.get_node("PuntoAsiento") as Marker3D
	var inicio := marca.global_position + marca.global_basis.z * 0.95
	if "silla" in mueble.scene_file_path:
		# Las sillas están frente a una mesa. Entrar por el lateral.
		inicio = marca.global_position + Vector3.FORWARD * 0.85
	inicio.y = 0.05
	await _situar(inicio, marca.global_rotation.y + PI)
	var posicion: Vector3 = jugador.global_position
	jugador.sentarse(mueble)
	await _esperar(8)
	var parcial: Vector3 = jugador.global_position
	jugador.levantarse()
	paused = true
	await _esperar(6)
	_verificar(jugador.transicion_asiento and not jugador.subiendo and jugador.global_position == parcial,
			"Interrupción o pausa en " + mueble.name)
	paused = false
	await _verificar_trayectoria(mueble)
	_verificar(jugador.sentada and jugador.colision.disabled and jugador.flexion_asiento > 0.99,
			"Postura incompleta en " + mueble.name)
	_verificar(jugador.personaje.global_basis.z.normalized().dot(marca.global_basis.z) > 0.99,
			"Orientación incorrecta en " + mueble.name)
	Input.action_press("ui_up")
	await _esperar(2)
	Input.action_release("ui_up")
	await _verificar_trayectoria(mueble)
	await _esperar(2)
	_verificar(not jugador.sentada and not jugador.colision.disabled and jugador.global_position.distance_to(posicion) < 0.05,
			"Salida incorrecta en " + mueble.name)

func _verificar_trayectoria(mueble: Node3D) -> void:
	for i in 140:
		if not jugador.transicion_asiento:
			return
		var anterior: Vector3 = jugador.global_position
		await physics_frame
		_verificar(anterior.distance_to(jugador.global_position) < 0.08, "Salto en " + mueble.name)
	_verificar(false, "Transición atascada en " + mueble.name)
