extends SceneTree
## Ejecutar en una copia con perfil de prueba y 60 pasos físicos por segundo.
## godot --headless --max-fps 60 --script res://pruebas/codex/recorrido.gd

var nivel
var jugador
var camara: Camera3D
var anterior: Vector3
var salto_maximo := 0.0
var fuera := 0
var fallos := 0

func _initialize() -> void:
	_recorrer.call_deferred()

func _comprobar(condicion: bool, detalle: String) -> void:
	if not condicion:
		fallos += 1
		push_error(detalle)

func _esperar(pasos: int) -> void:
	for paso in pasos:
		await physics_frame
		if nivel.inspeccion.activo:
			continue
		var centro: Vector3 = jugador.global_position + Vector3.UP * (1.0 if jugador.sentada else 1.35)
		salto_maximo = maxf(salto_maximo, anterior.distance_to(camara.global_position))
		anterior = camara.global_position
		if not camara.is_position_in_frustum(centro):
			fuera += 1

func _tecla(codigo: Key) -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = codigo
	evento.keycode = codigo
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)
	await _esperar(3)
	if codigo == KEY_G:
		var puerta = nivel.get_node("CasaYPatio/Fachada")
		for i in 240:
			if not jugador.usando_puerta and puerta.progreso == (1.0 if puerta.abierta else 0.0):
				break
			await _esperar(1)
	if codigo in [KEY_E, KEY_Q, KEY_F] and is_instance_valid(nivel):
		await _esperar_gesto()

func _mantener(accion: String, pasos: int) -> void:
	Input.action_press(accion)
	await _esperar(pasos)
	Input.action_release(accion)
	await _esperar(2)

func _ir(x: float, z: float, correr := false) -> void:
	# Girar y avanzar con las entradas del juego, sin teletransportar al personaje.
	var direccion: Vector3 = Vector3(x, 0, z) - jugador.global_position
	direccion.y = 0
	var angulo: float = jugador.personaje.global_basis.z.signed_angle_to(direccion, Vector3.UP)
	var giro := roundi(absf(rad_to_deg(angulo)) * 60 / jugador.grados_giro_por_segundo)
	await _mantener("ui_left" if angulo > 0 else "ui_right", giro)
	if correr:
		Input.action_press("correr")
	var velocidad: float = jugador.velocidad_carrera if correr else jugador.velocidad
	await _mantener("ui_up", roundi(direccion.length() * 60 / velocidad))
	Input.action_release("correr")
	await _esperar(14)
	_comprobar(Vector2(jugador.position.x, jugador.position.z).distance_to(Vector2(x, z)) < 0.15,
			"Paso bloqueado hacia " + str(Vector2(x, z)))

func _tomar(nombre: String, giro: String) -> void:
	for opcion in nivel._objetivos_cercanos():
		if nivel.objetivo_visible and nivel.objetivo_visible.get_parent().name == nombre:
			break
		await _tecla(KEY_TAB)
	if not nivel.objetivo_visible or nivel.objetivo_visible.get_parent().name != nombre:
		_comprobar(false, "Objetivo inaccesible " + nombre)
		return
	var objeto: Node3D = nivel.objetivo_visible.get_parent()
	await _tecla(KEY_E)
	await _esperar(18)
	if objeto.has_method("aplicar_fotografia"):
		_comprobar(nivel.inspeccion.activo, "Falta la inspección")
		await _tecla(KEY_ESCAPE)
		await _esperar(12)
		_comprobar(not nivel.inspeccion.activo, "No se devolvió el cuadro")
		return
	_comprobar(nivel.objeto_en_manos == objeto, "No se recogió " + nombre)
	if nombre == "Osito_Innerscene":
		await _ir(0, -4, true)
	await _mantener(giro, 40)
	var contacto := objeto.get_node_or_null("ContactoMano") as Marker3D
	if contacto:
		_comprobar(contacto.global_position.distance_to(jugador.punto_agarre.global_position) < 0.01,
				"Se perdió el contacto con " + nombre)
	await _tecla(KEY_Q)
	_comprobar(nivel.objeto_en_manos == null and not jugador.pose_transporte.active,
			"No se soltó " + nombre)

func _puerta(progreso: float) -> void:
	await _tecla(KEY_G)
	await _esperar(60)
	_comprobar(is_equal_approx(nivel.get_node("CasaYPatio/Fachada").progreso, progreso),
			"Puerta detenida a mitad de recorrido")

func _recorrer() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("RecuerdosPruebasOpus"):
		printerr("Usa una copia con perfil de pruebas para no reiniciar tu partida")
		quit(2)
		return
	change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await scene_changed
	for nombre in ["Abuelita", "Abuelito"]:
		# La ruta empieza en el pórtico con la puerta cerrada para cada personaje.
		root.get_node("Objetivos").iniciar_recorrido()
		current_scene.seleccionar(nombre)
		current_scene.comenzar()
		await scene_changed
		nivel = current_scene
		jugador = nivel.jugadora
		camara = root.get_camera_3d()
		_comprobar(root.get_node("Partida").personaje == nombre, "Selección incorrecta")
		await _esperar(60)
		salto_maximo = 0
		fuera = 0
		await _ir(0, 7.77)
		await _puerta(1)
		await _ir(0, 4.65)
		await _ir(1.19, 4.65)
		await _tomar("Carta abierta", "ui_right")
		await _ir(0, 4.65)
		await _ir(-3.25, 4.65)
		await _tomar("Recuerdo familiar cuadro 01", "")
		await _ir(0, 4.65)
		await _ir(0, 3.2)
		await _tomar("Osito_Innerscene", "ui_left")
		await _ir(3.1, -4.48)
		await _tomar("Taza del patio 1", "ui_left")
		await _ir(0, -4.5)
		await _ir(0, -8, true)
		await _ir(0, -12.12, true)
		await _tecla(KEY_F)
		await _esperar(130)
		var vista := camara.global_position.direction_to(jugador.global_position)
		_comprobar(jugador.sentada and vista.dot(jugador.personaje.global_basis.z.normalized()) < -0.4,
				"Falta la vista frontal del banco")
		await _tecla(KEY_F)
		await _esperar(45)
		_comprobar(not jugador.sentada, "No se levantó")
		await _ir(0, 4, true)
		await _ir(0, 4.85)
		await _puerta(0)
		await _puerta(1)
		await _ir(0, 7.65)
		await _ir(0, 4.8)
		print(nombre, " · desplazamiento máximo por paso ", salto_maximo, " m · fuera de plano ", fuera)
		_comprobar(fuera == 0 and salto_maximo < 0.3, "Revisar cámara")
		var pausa = nivel.get_children().filter(func(h): return h.get_script() == load("res://scripts/menu_pausa.gd"))[0]
		await _tecla(KEY_P)
		_comprobar(paused, "No se activó la pausa")
		pausa._preguntar(false)
		pausa._confirmar()
		await scene_changed
	print("Fallos del recorrido ", fallos)
	# El cierre normal de Configuracion devuelve 0. Conservar los fallos para CI.
	if fallos:
		quit(1)
		return
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)


func _esperar_gesto() -> void:
	for i in 140:
		if not nivel.jugadora.gesticulando and not nivel.jugadora.transicion_asiento:
			return
		await _esperar(1)
	_comprobar(false, "El gesto no terminó")
