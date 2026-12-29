extends "res://pruebas/opus/prueba.gd"
## Teclas y clics muy seguidos. Los eventos de rafaga() llegan en el mismo
## fotograma, como cuando el juego se detiene un instante y el jugador insiste.
## Opciones: menus · confirmaciones · archivos · textos · textos_leer

var menu: Node
var claves: Array

func foco() -> Control:
	return get_viewport().gui_get_focus_owner()

func evento(codigo: Key, pulsada := true, eco := false) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.physical_keycode = codigo
	e.pressed = pulsada
	e.echo = eco
	Input.parse_input_event(e)

func rafaga(codigos: Array) -> void:
	for codigo in codigos:
		evento(codigo)
		evento(codigo, false)
	await get_tree().process_frame
	await get_tree().process_frame

func raton(control: Control, pulsado: bool, desplazar := Vector2.ZERO) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = get_viewport().get_screen_transform() * (control.get_global_rect().get_center() + desplazar)
	e.global_position = e.position
	e.pressed = pulsado
	Input.parse_input_event(e)

func pausa_de(nivel: Node) -> CanvasLayer:
	return nivel.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]

func probar() -> void:
	menu = MenuConfiguracion
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	match opcion(1):
		"menus": await menus()
		"confirmaciones": await confirmaciones()
		"archivos": await archivos()
		"textos": await textos()
		"textos_leer": textos_leer()
	terminar()

func menus() -> void:
	Voz.guardar_toma(claves[1], tono(6.0))
	Voz.guardar_toma(claves[2], tono(6.0))
	Configuracion.establecer_descripcion(claves[1], "Texto")
	get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await get_tree().scene_changed
	await esperar(0.3)
	print("— Comenzar varias veces y K a la vez")
	get_tree().current_scene.boton_comenzar.grab_focus()
	# Sin progreso, la primera ráfaga se detiene en la bienvenida.
	for i in 1 if Objetivos.hay_progreso() else 2:
		await rafaga([KEY_ENTER, KEY_ENTER, KEY_ENTER, KEY_K])
		await esperar(1.0)
		if menu.abierto():
			await tecla(KEY_ESCAPE)
	var juego := get_tree().current_scene
	comprobar("entra una sola partida y sin pausa", juego.name != "" and "inspeccion" in juego and get_tree().root.find_children("Jugadora", "", true, false).size() == 1 and not get_tree().paused)

	print("— Configuración durante una narración")
	var vista: Node3D = juego.inspeccion
	var voz: AudioStreamPlayer = vista.lectura.narracion
	vista.comenzar(cuadro_de(juego, claves[1]))
	await esperar(0.4)
	await rafaga([KEY_K, KEY_R, KEY_K, KEY_R])
	comprobar("K abre y R no actúa debajo", menu.abierto() and vista.activo and reproducciones_activas() <= 1)
	await tecla(KEY_ESCAPE)
	await esperar(0.2)
	comprobar("al cerrar sigue la misma voz", voz.playing and vista.activo and reproducciones_activas() == 1, voz.get_playback_position())
	for i in 30:
		await rafaga([KEY_R] if i % 3 else [KEY_R, KEY_R, KEY_R])
	comprobar("R repetida deja una voz", reproducciones_activas() == 1)

	print("— Volumen durante la reproducción")
	await tecla(KEY_ESCAPE)
	menu.abrir(1)
	menu._abrir_voz(claves[1], "Recuerdo familiar 1")
	var empezo := Time.get_ticks_msec()
	menu.editor_voz.escuchar.pressed.emit()
	await esperar(0.3)
	menu.abrir(0)
	comprobar("pedir otra pestaña durante la preescucha no la duplica", reproducciones_activas() == 1 and menu.editor_voz.visible and not menu.pestanas.visible)
	for i in 40:
		Configuracion.establecer_volumen_voz(0.0 if i % 2 else 1.0)
		Configuracion.establecer_volumen_musica(i / 40.0)
		await get_tree().process_frame
	Configuracion.establecer_volumen_voz(1.0)
	Configuracion.establecer_volumen_musica(1.0)
	await esperar(0.4)
	var lleva := Time.get_ticks_msec() - empezo
	if lleva >= 6000 and not menu.editor_voz.previa.playing:
		# La voz dura 6 s y el equipo se detuvo más que eso: lo correcto es que
		# la música ya haya vuelto. Se anota para no confundirlo con un fallo.
		print("  AVISO  El equipo se detuvo y la voz terminó (%d ms). Repite la prueba para medir la atenuación." % lleva)
	else:
		comprobar("tras mover volúmenes la música sigue atenuada", is_equal_approx(db(&"Musica"), -27.0) and menu.editor_voz.previa.playing, {"musica": db(&"Musica"), "suena": menu.editor_voz.previa.playing, "ms": lleva})
	await rafaga([KEY_ESCAPE, KEY_ESCAPE])
	comprobar("dos Esc seguidos paran la voz y cierran", not menu.abierto() and reproducciones_activas() == 0 and not get_tree().paused)
	await esperar(1.0)
	comprobar("la música recupera su nivel", is_equal_approx(db(&"Musica"), -9.0), db(&"Musica"))

	print("— K, P y Esc repetidas")
	var pausa := pausa_de(juego)
	var teclas := [KEY_K, KEY_ESCAPE, KEY_P]
	seed(7)
	var incoherencias := []
	for i in 150:
		var tanda := []
		for j in 1 + randi() % 5:
			tanda.append(teclas[randi() % 3])
		await rafaga(tanda)
		var debe: bool = menu.abierto() or pausa.en_pausa
		if get_tree().paused != debe or menu.fondo.visible != menu.abierto() or pausa.fondo.visible != (pausa.en_pausa and not menu.abierto()) or (debe and foco() == null):
			incoherencias.append([i, tanda, menu.abierto(), pausa.en_pausa, get_tree().paused, foco()])
	comprobar("150 ráfagas sin estados incoherentes", incoherencias.is_empty(), incoherencias.slice(0, 3))
	while menu.abierto() or pausa.en_pausa:
		await tecla(KEY_ESCAPE)

	print("— Perder y recuperar la ventana")
	vista.comenzar(cuadro_de(juego, claves[2]))
	await esperar(0.2)
	for aviso in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]:
		get_tree().root.propagate_notification(aviso)
		await esperar(0.2)
	comprobar("la narración sigue una sola vez", voz.playing and reproducciones_activas() == 1)
	menu.abrir(1)
	menu._abrir_voz(claves[2], "Recuerdo familiar 2")
	menu.editor_voz.grabar.pressed.emit()
	for aviso in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]:
		get_tree().root.propagate_notification(aviso)
		await esperar(0.2)
	comprobar("la grabación sigue y el foco también", menu.editor_voz.grabando and foco() == menu.editor_voz.grabar)
	await rafaga([KEY_ESCAPE, KEY_ESCAPE, KEY_ESCAPE])
	await esperar(0.2)
	comprobar("tres Esc devuelven todo a su sitio", not menu.abierto() and not vista.activo and not get_tree().paused and AudioServer.get_bus_index(Voz.BUS) == -1 and not pausa.en_pausa, [menu.abierto(), vista.activo, pausa.en_pausa])

	print("— Teclado y ratón")
	menu.abrir(0)
	await get_tree().process_frame
	var barra: HSlider = menu.deslizador_musica
	raton(barra, true)
	evento(KEY_TAB)
	evento(KEY_TAB, false)
	await get_tree().process_frame
	var valor := barra.value
	await tecla(KEY_ESCAPE)
	var mover := InputEventMouseMotion.new()
	mover.position = barra.get_global_rect().position
	mover.global_position = mover.position
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(mover)
	await get_tree().process_frame
	comprobar("cerrar mientras se arrastra no mueve el volumen", barra.value == valor and not menu.abierto(), [valor, barra.value])
	raton(barra, false)
	await get_tree().process_frame
	await tecla(KEY_K)
	mover = mover.duplicate()
	mover.button_mask = 0
	Input.parse_input_event(mover)
	await get_tree().process_frame
	comprobar("al volver a abrir el deslizador no sigue agarrado", barra.value == valor, barra.value)
	await tecla(KEY_ESCAPE)

	print("— Volver al inicio varias veces")
	await tecla(KEY_P)
	pausa.volver.pressed.emit()
	await get_tree().process_frame
	var confirmar: Button = pausa.confirmacion.get_child(2)
	confirmar.grab_focus()
	await rafaga([KEY_ENTER, KEY_ENTER, KEY_P, KEY_K, KEY_ESCAPE])
	await esperar(0.8)
	var inicio := get_tree().current_scene
	comprobar("queda la selección, sin pausa y con foco", "boton_comenzar" in inicio and not get_tree().paused and foco() != null and not menu.abierto(), [inicio.name, get_tree().paused, foco()])

## Pulsa Intro sin descanso durante un tiempo, como un jugador nervioso.
func insistir(segundos: float, cada := 0.12) -> void:
	var fin := Time.get_ticks_msec() + int(segundos * 1000)
	while Time.get_ticks_msec() < fin:
		await tecla(KEY_ENTER)
		await esperar(cada)

func confirmaciones() -> void:
	for i in 8:
		var foto := Image.create(50, 50, false, Image.FORMAT_RGB8)
		foto.save_png("user://foto.png")
		Configuracion.asignar_imagen(claves[i], "user://foto.png")
		Configuracion.establecer_descripcion(claves[i], "Texto %d" % i)
	Voz.guardar_toma(claves[0], tono(0.5))
	tono(1.0).save_to_wav("user://cancion.wav")
	Configuracion.asignar_musica("user://cancion.wav")
	menu.abrir(1)
	await get_tree().process_frame
	var quitar: Button = menu.fichas[claves[0]].quitar
	var casos := [
		["restablecer", menu.boton_restablecer, func(): return Configuracion.imagenes.size() == 8 and Configuracion.descripciones.size() == 8],
		["quitar una imagen", quitar, func(): return Configuracion.imagenes.has(claves[0])],
	]
	for caso in casos:
		var boton: Button = caso[1]
		var intacto: Callable = caso[2]
		boton.grab_focus()
		await insistir(2.0)
		comprobar("%s: insistir con Intro no confirma" % caso[0], intacto.call(), boton.text)
		menu.pestanas.get_tab_bar().grab_focus()
		boton.grab_focus()
		evento(KEY_ENTER)
		for i in 40:
			evento(KEY_ENTER, true, true)
			await esperar(0.04)
		evento(KEY_ENTER, false)
		await get_tree().process_frame
		comprobar("%s: mantener Intro no confirma" % caso[0], intacto.call(), boton.text)
		raton(boton, true)
		raton(boton, false)
		await rafaga([KEY_ENTER])
		comprobar("%s: clic e Intro juntos no confirman" % caso[0], intacto.call(), boton.text)
		menu.pestanas.get_tab_bar().grab_focus()
		comprobar("%s: salir del botón cancela la pregunta" % caso[0], not boton.text.begins_with("Sí"), boton.text)
	menu.pestanas.current_tab = 0
	var cancion: Button = menu.ventana.find_children("*", "Button", true, false).filter(func(b): return b.text == "Usar la original" and b.is_visible_in_tree())[0]
	cancion.grab_focus()
	await insistir(1.5)
	comprobar("canción: insistir con Intro no la quita", Configuracion.musica_personal != "")
	menu.pestanas.current_tab = 1
	menu._abrir_voz(claves[0], "Portarretrato")
	menu.editor_voz.borrar.grab_focus()
	await insistir(2.0)
	comprobar("voz: insistir con Intro no la borra", Voz.existe(claves[0]), menu.editor_voz.estado.text)
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("voz: tras una pausa sí se borra", not Voz.existe(claves[0]))
	quitar.grab_focus()
	await tecla(KEY_ENTER)
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("imagen: tras una pausa sí se quita, solo esa", Configuracion.imagenes.size() == 7 and not Configuracion.imagenes.has(claves[0]))
	comprobar("el foco no se pierde al desactivarse el botón", foco() != null, foco())
	menu.cerrar()
	print("— Salir del juego")
	var juego := await abrir_juego()
	await tecla(KEY_P)
	var pausa := pausa_de(juego)
	pausa.salir.grab_focus()
	await insistir(2.0)
	comprobar("insistir en Salir no cierra el juego", is_instance_valid(pausa) and pausa.en_pausa and not pausa.titulo.text.begins_with("Cerrando"), pausa.titulo.text)

func archivos() -> void:
	for i in 2:
		Image.create(100 + i, 50, false, Image.FORMAT_RGB8).save_png("user://foto_%d.png" % i)
	tono(1.0).save_to_wav("user://cancion.wav")
	menu.dialogo.use_native_dialog = false
	menu.abrir(1)
	menu._elegir_imagen(claves[0])
	menu._elegir_imagen(claves[1])
	await get_tree().process_frame
	menu.dialogo.hide()
	menu.dialogo.file_selected.emit("user://foto_0.png")
	comprobar("con dos clics la foto va al primer cuadro elegido", Configuracion.imagenes.has(claves[0]) and not Configuracion.imagenes.has(claves[1]), Configuracion.imagenes.keys())
	menu._elegir_imagen(claves[1])
	menu.dialogo.hide()
	menu.dialogo.canceled.emit()
	menu._elegir_imagen(claves[2])
	menu.dialogo.hide()
	menu.dialogo.file_selected.emit("user://foto_1.png")
	comprobar("tras cancelar se puede elegir otra vez", Configuracion.imagenes.has(claves[2]) and not Configuracion.imagenes.has(claves[1]))
	var antes := huella(Configuracion.imagenes[claves[2]])
	for i in 2:
		menu._elegir_imagen(claves[2])
		menu.dialogo.hide()
		menu.dialogo.file_selected.emit("user://foto_1.png")
	comprobar("guardar dos veces la misma foto la deja igual", huella(Configuracion.imagenes[claves[2]]) == antes and Configuracion.imagenes.size() == 2)
	menu._elegir_musica()
	menu.dialogo.hide()
	menu._abrir_voz(claves[0], "Portarretrato")
	# Al llegar la canción empezaría a sonar y se colaría en la grabación.
	comprobar("con el selector abierto no se puede grabar y se explica", not menu.editor_voz.visible and menu.aviso.visible, menu.aviso.text)
	menu.dialogo.file_selected.emit("user://cancion.wav")
	comprobar("la canción queda guardada", Configuracion.musica_personal != "")
	comprobar("se confirma por escrito", "guardada" in menu.aviso.text, menu.aviso.text)
	menu.pestanas.current_tab = 0
	comprobar("cambiar de pestaña retira el aviso anterior", not menu.aviso.visible)
	menu.cerrar()
	menu.abrir(1)
	menu._elegir_imagen(claves[3])
	menu.dialogo.hide()
	menu.cerrar()
	menu.dialogo.file_selected.emit("user://foto_0.png")
	comprobar("elegir después de cerrar Configuración guarda en el cuadro correcto", Configuracion.imagenes.has(claves[3]) and not get_tree().paused)

func editar(i: int, texto: String) -> void:
	menu.fichas[claves[i]].descripcion.text = texto
	menu.fichas[claves[i]].descripcion.text_changed.emit()

func leido(i: int) -> String:
	var archivo := ConfigFile.new()
	archivo.load(Configuracion.ARCHIVO)
	return archivo.get_value("cuadros", "descripciones", {}).get(claves[i], "")

func textos() -> void:
	Configuracion.establecer_descripcion(claves[1], "Texto anterior")
	menu.abrir(1)
	editar(0, "Escrito sin pulsar Guardar")
	editar(1, "")
	await tecla(KEY_ESCAPE)
	comprobar("cerrar con Esc guarda lo escrito", leido(0) == "Escrito sin pulsar Guardar", leido(0))
	comprobar("vaciar un texto sin guardar no lo borra", leido(1) == "Texto anterior", leido(1))
	menu.abrir(1)
	comprobar("al volver se ve lo que está guardado", menu.fichas[claves[1]].descripcion.text == "Texto anterior", menu.fichas[claves[1]].descripcion.text)
	DirAccess.make_dir_recursive_absolute("user://configuracion.cfg.tmp")
	editar(2, "No cabe")
	await tecla(KEY_ESCAPE)
	comprobar("si no se puede guardar, avisa antes de cerrar", menu.abierto() and menu.aviso.visible, menu.aviso.text)
	await tecla(KEY_ESCAPE)
	comprobar("un segundo Esc cierra igualmente", not menu.abierto())
	DirAccess.remove_absolute("user://configuracion.cfg.tmp")
	menu.abrir(1)
	comprobar("el texto sin guardar sigue en su campo", menu.fichas[claves[2]].descripcion.text == "No cabe")

	print("— Grabación sin guardar")
	menu._abrir_voz(claves[4], "Recuerdo familiar 4")
	menu.editor_voz.toma = tono(1.0)
	menu.editor_voz._actualizar()
	await rafaga([KEY_ESCAPE, KEY_ESCAPE, KEY_ESCAPE])
	comprobar("Esc repetido no descarta una grabación nueva", menu.editor_voz.visible and menu.editor_voz.toma != null, menu.editor_voz.estado.text)
	if not menu.editor_voz.confirmar_descarte:
		await tecla(KEY_ESCAPE)
	await esperar(0.7)
	menu.editor_voz.descartar.pressed.emit()
	comprobar("«Sí, salir sin guardar» la descarta", not menu.editor_voz.visible and menu.abierto())
	# Se cierra la ventana con otro texto a medias; «textos_leer» lo comprueba.
	editar(3, "Escrito justo antes de cerrar la ventana")

func textos_leer() -> void:
	comprobar("cerrar la ventana también guarda lo escrito", Configuracion.descripcion(claves[3]) == "Escrito justo antes de cerrar la ventana", Configuracion.descripcion(claves[3]))
	comprobar("y lo que no se pudo guardar antes", Configuracion.descripcion(claves[2]) == "No cabe", Configuracion.descripcion(claves[2]))
