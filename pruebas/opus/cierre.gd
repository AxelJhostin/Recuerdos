extends "res://pruebas/opus/prueba.gd"
## Bloque 1, punto 5: diez ciclos y cierre. Ejecutar con --verbose.
## Opciones: con|sin (narración) y menu, ventana, ventana_voz, ventana_radio,
## ventana_fundido, ventana_grabando, ventana_previa, ventana_pausa, ventana_doble,
## inicio o externo_<caso> (espera a que otro proceso cierre la aplicación).

func probar() -> void:
	var con_voz := opcion(1, "con") == "con"
	var salida := opcion(2, "menu")
	var ciclos := int(opcion(3, "10"))
	var clave: String = Configuracion.CUADROS[1].clave
	Voz.eliminar(clave)
	if DisplayServer.get_name() != "headless":
		# Con ventana se usa el audio real: se mezcla igual, pero no se oye.
		Configuracion.establecer_silencio(true)
		print("AUDIO ", AudioServer.get_driver_name(), " VENTANA ", DisplayServer.get_name())
	if con_voz:
		Voz.guardar_toma(clave, tono(2.0))
	for i in ciclos:
		var juego := await abrir_juego("Abuelita" if i % 2 == 0 else "Abuelito")
		juego.inspeccion.comenzar(cuadro_de(juego, clave))
		await esperar(0.5)
		comprobar("ciclo %d" % (i + 1), juego.inspeccion.lectura.narracion.playing == con_voz)
		await tecla(KEY_E)
		if i == ciclos - 1:
			break
		await tecla(KEY_P)
		var pausa: CanvasLayer = juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
		pausa.volver.pressed.emit()
		pausa._confirmar()
		await get_tree().scene_changed
		await esperar(0.2)
		print("    objetos=%d nodos=%d huérfanos=%d" % [Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	resumen()
	print("CIERRE ", salida)
	var escena := get_tree().current_scene
	if salida == "menu":
		await tecla(KEY_P)
		var pausa: CanvasLayer = escena.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
		pausa.salir.pressed.emit()
		await get_tree().process_frame
		pausa._confirmar()
		return
	if salida == "ventana_voz":
		escena.inspeccion.comenzar(cuadro_de(escena, clave))
		await esperar(0.3)
	elif salida == "ventana_radio":
		escena.get_node("Objetos/Recuerdos/Radio antigua").usar()
		await esperar(0.3)
	elif salida == "ventana_fundido":
		escena.get_node("Objetos/Recuerdos/Radio antigua").usar()
		await esperar(0.2)
	elif "grabando" in salida:
		MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_CUADROS)
		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		MenuConfiguracion.editor_voz.grabar.pressed.emit()
		var falso := AudioStreamPlayer.new()
		falso.stream = tono(5.0)
		falso.bus = Voz.BUS
		add_child(falso)
		falso.play()
		await esperar(0.5)
	elif salida == "ventana_previa":
		MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_CUADROS)
		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		MenuConfiguracion.editor_voz.escuchar.pressed.emit()
		await esperar(0.3)
	elif salida == "ventana_pausa":
		escena.inspeccion.comenzar(cuadro_de(escena, clave))
		await esperar(0.3)
		MenuConfiguracion.abrir()
		await esperar(0.2)
	elif salida == "inicio":
		get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await get_tree().scene_changed
		await esperar(0.2)
	if salida.begins_with("externo"):
		if salida.ends_with("voz"):
			escena.inspeccion.comenzar(cuadro_de(escena, clave))
			await esperar(0.3)
		print("ESPERANDO CIERRE EXTERNO")
		return
	# Lo mismo que hace el motor con la X: aviso a los nodos y señal de la ventana.
	var inicio := Time.get_ticks_msec()
	tree_exiting.connect(func(): print("CERRADO en %d ms" % (Time.get_ticks_msec() - inicio)))
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().root.close_requested.emit()
	if "grabando" in salida:
		# Con una grabación en curso el juego pregunta antes de cerrar.
		await esperar(0.7)
		MenuConfiguracion.editor_voz.descartar.pressed.emit()
	if salida == "ventana_doble":
		await get_tree().process_frame
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
