extends "res://pruebas/opus/simultaneas.gd"
## De cada pantalla se puede volver, con teclado y con ratón, y el foco no se pierde.

func clic_en(control: Control) -> void:
	raton(control, true)
	raton(control, false)
	await get_tree().process_frame
	await get_tree().process_frame

func enfocado() -> bool:
	return foco() != null and foco().is_visible_in_tree()

func probar() -> void:
	menu = MenuConfiguracion
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await get_tree().scene_changed
	await esperar(0.2)
	print("— Selección de personaje")
	var inicio := get_tree().current_scene
	var antes := foco()
	menu.abrir(1)
	await tecla(KEY_ESCAPE)
	comprobar("Configuración vuelve a la selección con su foco", not menu.abierto() and foco() == antes and not get_tree().paused)
	inicio.boton_comenzar.grab_focus()
	# Pulsaciones seguidas dentro del mismo fotograma. Sin progreso, las primeras
	# se detienen en la bienvenida.
	if not Objetivos.hay_progreso():
		await rafaga([KEY_ENTER, KEY_ENTER, KEY_ENTER])
		await esperar(0.5)
		comprobar("tres pulsaciones seguidas no saltan la bienvenida", inicio.ventana.abierta())
	for i in 3:
		evento(KEY_ENTER)
		evento(KEY_ENTER, false)
	await get_tree().scene_changed
	await esperar(0.5)
	comprobar("pulsar dos veces Comenzar abre una sola partida", get_tree().current_scene.scene_file_path == JUEGO and get_tree().root.get_children().filter(func(n): return n.scene_file_path == JUEGO).size() == 1)

	print("— Configuración desde cada sitio")
	var juego := get_tree().current_scene
	var pausa := pausa_de(juego)
	menu.abrir(0)
	await clic_en(menu.boton_cerrar)
	comprobar("botón de cerrar durante la partida", not menu.abierto() and not get_tree().paused)
	await tecla(KEY_P)
	pausa.volver.grab_focus()
	await tecla(KEY_K)
	await tecla(KEY_ESCAPE)
	comprobar("al cerrarla regresa a la pausa y a su botón", pausa.fondo.visible and get_tree().paused and foco() == pausa.volver)
	await tecla(KEY_ENTER)
	comprobar("la confirmación empieza en No, quedarme", pausa.confirmacion.visible and foco() == pausa.cancelar)
	await tecla(KEY_ESCAPE)
	comprobar("Esc regresa a la pausa", pausa.opciones.visible and foco() == pausa.volver)
	await tecla(KEY_ESCAPE)
	comprobar("Esc reanuda", not get_tree().paused and not pausa.fondo.visible)
	juego.inspeccion.comenzar(cuadro_de(juego, claves[1]))
	await tecla(KEY_K)
	await tecla(KEY_ESCAPE)
	comprobar("cerrar Configuración sigue observando el cuadro", juego.inspeccion.activo and not get_tree().paused)
	await tecla(KEY_E)
	comprobar("E deja el cuadro", not juego.inspeccion.activo)

	print("— Foco cuando el botón pulsado deja de estar disponible")
	menu.abrir(1)
	var foto := Image.create(40, 40, false, Image.FORMAT_RGB8)
	foto.save_png("user://origen.png")
	Configuracion.asignar_imagen(claves[0], "user://origen.png")
	var ficha: Dictionary = menu.fichas[claves[0]]
	ficha.quitar.grab_focus()
	await tecla(KEY_ENTER)
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("tras quitar la imagen queda un foco visible", not Configuracion.imagenes.has(claves[0]) and enfocado(), foco())
	await tecla(KEY_TAB)
	comprobar("y Tab sigue avanzando", enfocado() and foco() != ficha.quitar, foco())
	ficha.descripcion.text = "Hola"
	ficha.descripcion.text_changed.emit()
	ficha.guardar.grab_focus()
	await tecla(KEY_ENTER)
	await tecla(KEY_TAB)
	comprobar("tras guardar el texto Tab sigue avanzando", enfocado() and foco() != ficha.guardar, foco())
	tono(1.0).save_to_wav("user://origen.wav")
	menu.pestanas.current_tab = 0
	Configuracion.asignar_musica("user://origen.wav")
	menu.boton_quitar_musica.grab_focus()
	await tecla(KEY_ENTER)
	await esperar(0.7)
	await tecla(KEY_ENTER)
	await tecla(KEY_TAB)
	comprobar("tras quitar la canción Tab sigue avanzando", Configuracion.musica_personal.is_empty() and enfocado(), foco())
	menu.pestanas.current_tab = 1
	await clic_en(menu.pestanas.get_current_tab_control())
	await tecla(KEY_TAB)
	comprobar("tras un clic en una zona vacía Tab funciona", enfocado(), foco())

	print("— Selector que no avisa de su cierre")
	menu._eligiendo = true
	await tecla(KEY_ESCAPE)
	await tecla(KEY_K)
	comprobar("cerrar y abrir Configuración permite volver a elegir", menu.abierto() and not menu._selector_abierto())
	menu._abrir_voz(claves[2], "Recuerdo familiar 2")
	await esperar(0.1)
	await clic_en(menu.editor_voz.volver)
	comprobar("el editor de voz vuelve a los cuadros", not menu.editor_voz.visible and foco() == menu.fichas[claves[2]].voz)
	menu.cerrar()

	print("— Trabajo por fotograma")
	var inicio_us := Time.get_ticks_usec()
	for i in 10000:
		Configuracion._process(0.016)
	print("    Configuracion._process: %.2f µs por fotograma" % ((Time.get_ticks_usec() - inicio_us) / 10000.0))
	var propios := []
	for nodo in get_tree().root.find_children("*", "", true, false):
		var guion := nodo.get_script() as Script
		if guion and guion.resource_path.get_file() in ["configuracion.gd", "voz_cuadro.gd", "descripcion_cuadro.gd", "menu_configuracion.gd", "radio.gd", "menu_pausa.gd"] and (nodo.is_processing() or nodo.is_physics_processing()):
			propios.append(guion.resource_path.get_file())
	comprobar("solo Configuracion trabaja en cada fotograma", propios == ["configuracion.gd"], propios)
	terminar()
