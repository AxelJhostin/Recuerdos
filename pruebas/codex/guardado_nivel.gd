extends "res://pruebas/codex/seleccion.gd"
## Usar un perfil temporal con Objetivos. Ejecutar -- preparar Abuelita y
## después -- continuar Abuelita en otro proceso. Repetir con Abuelito.
var gestor
var partida
var fachada
var avisos := []

func _abrir(desde_menu := false) -> void:
	if desde_menu:
		current_scene.boton_comenzar.pressed.emit()
	else:
		change_scene_to_file("res://node_3d.tscn")
	await scene_changed
	nivel = current_scene
	jugador = nivel.jugadora
	fachada = nivel.get_node("CasaYPatio/Fachada")
	await _esperar(12)

func _recargar() -> void:
	change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await scene_changed
	avisos.clear()
	await _abrir(true)

func _probar() -> void:
	var args := OS.get_cmdline_user_args()
	gestor = root.get_node_or_null("Objetivos")
	partida = root.get_node("Partida")
	if not gestor or not OS.get_user_data_dir().get_file().begins_with("RecuerdosPruebasOpus"):
		printerr("Se requiere la integración con Objetivos y un perfil de pruebas")
		quit(2)
		return
	if args.size() != 2 or args[0] not in ["preparar", "continuar"] or args[1] not in partida.PERSONAJES:
		quit(2)
		return
	gestor.evento_registrado.connect(func(evento, _datos): avisos.append(evento))
	var config = root.get_node("Configuracion")
	var clave: String = config.OBJETOS.keys()[0]
	if args[0] == "preparar":
		partida.personaje = args[1]
		gestor.iniciar_recorrido()
		config.establecer_descripcion(clave, "Mi primer osito")
		await _abrir()
		await _situar(Vector3(0, 0.05, 7.7), PI)
		await _tecla(KEY_G)
		await _esperar(60)
		_verificar(fachada.progreso == 1.0, "No abrió la puerta")
		nivel.oso.global_position = Vector3(0, 0.55, -8.85)
		await _situar(Vector3(0, 0.05, -8), PI)
		await _tecla(KEY_E)
		_verificar(nivel.objeto_en_manos == nivel.oso, "No tomó el osito")
		await _situar(Vector3(1, 0.05, -7), 0.75)
		await _esperar(325)
		_verificar(gestor.datos_nivel().get("mano") == "osito", "Autoguardado")
		await _situar(Vector3(1, 0.05, -7.5), 0.75)
		paused = true
		_verificar(absf(gestor.datos_nivel().posicion.z + 7.5) < 0.05, "Pausa sin guardar")
		paused = false
		await _situar(Vector3(1, 0.05, -8), 0.75)
	else:
		_verificar(gestor.personaje_guardado() == args[1], "Personaje equivocado")
		change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await scene_changed
		_verificar(current_scene.elegido == args[1], "Selección al continuar")
		await _abrir(true)
		_verificar(jugador.global_position.distance_to(Vector3(1, 0, -8)) < 0.2, "Posición al cerrar")
		_verificar(absf(angle_difference(jugador.personaje.rotation.y, 0.75)) < 0.01, "Giro")
		_verificar(absf(angle_difference(jugador.soporte_camara.rotation.y, 0.75 + PI)) < 0.06, "Cámara")
		_verificar(fachada.abierta and fachada.progreso == 1.0 and absf(fachada.puerta.rotation.y) > 1.5, "Hoja cerrada")
		_verificar(nivel.objeto_en_manos == nivel.oso and jugador.pose_transporte.active, "Manos vacías")
		_verificar(&"objeto_recogido" not in avisos, "Evento de recogida duplicado")
		await _situar(Vector3(0, 0.05, -8), PI)
		await _tecla(KEY_Q)
		var punto: Vector3 = nivel.oso.global_position
		_verificar(nivel.objeto_en_manos == null, "No se pudo colocar")
		await _situar(Vector3(0, 0.05, -12.12), PI)
		nivel._alternar_asiento()
		await _esperar(18)
		_verificar(jugador.transicion_asiento, "No empezó el giro")
		await _recargar()
		_verificar(not jugador.sentada and absf(jugador.global_position.z + 12.12) < 0.05, "Guardó un giro incompleto")
		await _tecla(KEY_F)
		await _esperar(20)
		_verificar(jugador.sentada, "No se sentó")
		await _recargar()
		_verificar(jugador.sentada and &"personaje_sentado" not in avisos, "Restaurar banco")
		_verificar(nivel.oso.global_position.distance_to(punto) < 0.001, "Posición del objeto")
		nivel._alternar_asiento()
		await _esperar(18)
		_verificar(jugador.transicion_asiento, "No empezó a levantarse")
		await _recargar()
		_verificar(jugador.sentada and not jugador.transicion_asiento, "Guardó la subida a medias")
		await _tecla(KEY_F)
		_verificar(not jugador.sentada and absf(jugador.global_position.z + 12.12) < 0.05, "Levantarse")
		fachada.abierta = false
		await _esperar(15)
		var apertura: float = fachada.progreso
		await _recargar()
		_verificar(not fachada.abierta and fachada.progreso > 0 and fachada.progreso < apertura, "Movimiento de la puerta")
		var marco = nivel.get_node("Objetos/Cuadros").get_child(0)
		var origen: Vector3 = marco.global_position
		nivel.inspeccion.comenzar(marco)
		await _recargar()
		_verificar(not nivel.inspeccion.activo and nivel.get_node("Objetos/Cuadros").get_child(0).global_position.distance_to(origen) < 0.001, "Cuadro fuera de sitio")
		change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await scene_changed
		gestor.iniciar_recorrido()
		await _abrir()
		_verificar(jugador.global_position.z > 8 and not fachada.abierta and nivel.oso.global_position.z > 2, "Partida nueva")
		_verificar(config.descripcion(clave) == "Mi primer osito", "Se perdió el recuerdo")
		change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await scene_changed
		gestor.continuar_recorrido()
		gestor.guardar_datos_nivel({"version": 1, "posicion": Vector3(500, 0, 0), "mano": "desconocido",
			"objetos": {"osito": Vector3(0, -900, 0)}, "puerta": {"progreso": "inválido"}})
		await _abrir()
		_verificar(jugador.global_position.z > 8 and not fachada.abierta and nivel.oso.global_position.z > 2, "Datos fuera del mapa")
	print(args, " · Fallos del guardado ", fallos)
	if fallos:
		quit(1)
		return
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
