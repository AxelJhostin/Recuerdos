extends "res://pruebas/codex/seleccion.gd"
## Comprueba la conexión real de G con el modificador y la carga de la partida.
var puerta
var contactos := 0

func _probar() -> void:
	if not "RecuerdosPruebasOpus" in OS.get_user_data_dir():
		quit(2)
		return
	for nombre in ["Abuelita", "Abuelito"]:
		root.get_node("Partida").personaje = nombre
		change_scene_to_file("res://node_3d.tscn")
		await scene_changed
		nivel = current_scene
		jugador = nivel.jugadora
		puerta = nivel.get_node("CasaYPatio/Fachada")
		await _esperar(12)
		for lado in [1, -1]:
			await _situar(Vector3(0, 0.05, puerta.global_position.z + 0.17 + lado * 1.0), PI if lado > 0 else 0.0)
			await _accion(true, true)
			await _accion(false, true)
		for objeto in [nivel.oso, nivel.find_child("Bandeja de sobremesa", true, false)]:
			await _situar(Vector3(0, 0.05, -8), PI)
			objeto.global_position = Vector3(0, 0.55, -8.8)
			await _esperar(5)
			nivel._recoger_objeto(nivel._area_de(objeto))
			await _esperar_gesto()
			await _situar(Vector3(0, 0.05, 7.77), PI)
			_verificar(jugador.pose_transporte.dos_manos == (objeto != nivel.oso), "Manos ocupadas")
			if objeto == nivel.oso:
				puerta.sentido = -1.0
				var lugar: Dictionary = puerta.animacion.aproximacion(puerta, true, true, false, 1.3, puerta._alcanzable)
				_verificar(not lugar.is_empty(), "Sin lugar para abrir con la izquierda")
				if not lugar.is_empty():
					await _situar(lugar.posicion, lugar.giro)
			await _accion(true, objeto == nivel.oso)
			await _accion(false, false)
			_verificar(nivel.objeto_en_manos == objeto and jugador.pose_transporte.active, "Carga perdida")
			await _situar(Vector3(0, 0.05, -8), PI)
			await _tecla(KEY_Q)
			objeto.global_position = Vector3(2, 0.55, -8)
		print(nombre, " · puerta y cargas terminadas")
	print("Fallos de puerta y agarre ", fallos)
	if fallos:
		quit(1)
	else:
		root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func _accion(abrir: bool, exigir_contacto: bool) -> void:
	contactos = 0
	var evento := InputEventKey.new()
	evento.keycode = KEY_G
	evento.physical_keycode = KEY_G
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)
	await _esperar(2)
	if not is_instance_valid(puerta.animacion):
		_verificar(false, "G no llegó al controlador")
		return
	if not puerta.animacion.contacto_alcanzado.is_connected(_contacto):
		puerta.animacion.contacto_alcanzado.connect(_contacto)
	for i in 250:
		if not jugador.usando_puerta and puerta.progreso == (1.0 if abrir else 0.0):
			break
		await physics_frame
	print("abrir ", abrir, " contactos ", contactos, " progreso ", puerta.progreso, " motivo ", puerta.animacion.motivo, " posición ", jugador.global_position)
	_verificar(not jugador.usando_puerta and puerta.progreso == (1.0 if abrir else 0.0), "Giro o gesto atascado")
	if exigir_contacto:
		_verificar(contactos == 1, "Contacto con el pomo")
	elif jugador.pose_transporte.dos_manos:
		_verificar(contactos == 0, "Usó una mano ocupada")

func _contacto() -> void:
	contactos += 1
	if jugador.volumen_carga:
		_verificar(puerta.animacion.lado == "Left", "Usó la derecha ocupada")
