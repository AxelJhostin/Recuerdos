extends "res://pruebas/opus/musica_comun.gd"
## Sección «Radio» y mandos durante la partida, con teclado y ratón.
## Opciones: tamaño (800x450, 1440x810 o max), normal o grande, carpeta, personaje.
## El selector de archivos del sistema no se abre: se simula su respuesta.

var prefijo := ""

func foto(nombre: String) -> void:
	await esperar(0.35)
	if DisplayServer.get_name() == "headless" or opcion(3).is_empty():
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(opcion(3).path_join("%s_%s.png" % [prefijo, nombre]))

## Ningún control visible se sale de la ventana ni queda tapado por otro panel.
func cabe(nombre: String, control: Control) -> void:
	var rect := control.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, control.size)
	comprobar(nombre, get_viewport().get_visible_rect().grow(1).encloses(rect), rect)

func sin_solapes(nombre: String, juego: Node) -> void:
	var pausa: CanvasLayer = juego.get_children().filter(func(h): return "en_pausa" in h)[0]
	var zonas := {"radio": radio_de(juego).panel.panel, "sugerencia": pausa.objetivo.panel, "lectura": juego.inspeccion.lectura.panel,
		"guía": juego.get_node("Interfaz/Controles"), "pausa": pausa.acceso, "ajustes": MenuConfiguracion.boton_engranaje}
	var choques := PackedStringArray()
	for otra in zonas:
		if otra != "radio" and zonas[otra].is_visible_in_tree() and zonas.radio.get_global_rect().intersects(zonas[otra].get_global_rect()):
			choques.append(otra)
	comprobar(nombre, choques.is_empty(), choques)

func probar() -> void:
	Configuracion.establecer_silencio(true)
	var tamano := opcion(1, "800x450")
	if tamano == "max":
		get_window().mode = Window.MODE_MAXIMIZED
	else:
		get_window().size = Vector2i(int(tamano.get_slice("x", 0)), int(tamano.get_slice("x", 1)))
	Configuracion.establecer_controles_grandes(opcion(2) == "grande")
	Configuracion.establecer_silencio(false)
	Configuracion.establecer_volumen_general(0.02)
	prefijo = "%s_%s" % [tamano, opcion(2, "normal")]
	vaciar()
	await esperar(0.6)
	await configuracion()
	await partida(opcion(4, "Abuelita"))
	terminar()

func configuracion() -> void:
	var menu := MenuConfiguracion
	var panel: Control = menu.biblioteca
	print("— Configuración")
	get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await get_tree().scene_changed
	await esperar(0.3)
	await tecla(KEY_K)
	for i in 4:
		await tecla(KEY_RIGHT)
	comprobar("se llega a Radio con las flechas", menu.pestanas.current_tab == menu.PESTANA_RADIO and panel.is_visible_in_tree())
	comprobar("vacía lo explica y no ofrece quitar", panel.explicacion.text == panel.VACIA and not panel.originales.visible)
	await foto("m1_vacia")
	for boton in [panel.agregar]:
		cabe("cabe «%s»" % boton.text, boton)
	await tecla(KEY_TAB)
	for i in 3:
		if foco() == panel.agregar:
			break
		await tecla(KEY_TAB)
	comprobar("Tab llega a Agregar", foco() == panel.agregar, foco())
	menu._eligiendo = true
	await panel.agregar_archivos(PackedStringArray([
		cancion("La canción de los domingos.wav", 4.0, 330.0), cancion("Vals de la niñez y del corazón, versión larga con un nombre que no termina nunca.wav", 5.0, 392.0),
		cancion("Tema del patio.ogg"), cancion("falsa.txt"), cancion("La casa.mp3")]))
	comprobar("las válidas quedan y el aviso nombra la que no", biblioteca.canciones.size() == 4 and "falsa.txt" in menu.aviso.text and "4 canciones" in menu.aviso.text, menu.aviso.text)
	await foto("m2_lista")
	cabe("cabe el aviso", menu.aviso)
	cabe("cabe Usar las del juego", panel.originales)
	var ids: Array = biblioteca.canciones.map(func(c): return c.id)

	print("— Orden y muestra")
	panel._boton_de(ids[0], "Bajar").grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Bajar cambia el orden y conserva el foco", biblioteca.indice(ids[0]) == 1 and foco() == panel._boton_de(ids[0], "Bajar"), nombres())
	await tecla(KEY_ENTER)
	await tecla(KEY_ENTER)
	comprobar("en el último lugar el foco pasa a Subir", biblioteca.indice(ids[0]) == 3 and foco() == panel._boton_de(ids[0], "Subir"), foco())
	for i in 3:
		await tecla(KEY_ENTER)
	comprobar("vuelve al primero", biblioteca.indice(ids[0]) == 0)
	panel._boton_de(ids[0], "Escuchar").grab_focus()
	await tecla(KEY_ENTER)
	await esperar(1.0)
	comprobar("la muestra suena y la música de fondo se detiene", panel.previa.playing and Configuracion.reproductor.stream_paused and foco().text == "Detener")
	await foto("m3_muestra")
	await clic(panel._boton_de(ids[0], "Escuchar"))
	comprobar("Detener la para y vuelve el fondo", not panel.previa.playing and not Configuracion._fondo_pausado)
	await clic(panel._boton_de(ids[2], "Escuchar"))
	menu.pestanas.current_tab = 0
	await esperar(0.1)
	comprobar("cambiar de pestaña la detiene", not panel.previa.playing and not Configuracion._fondo_pausado)
	await foto("m3b_sonido")
	menu.pestanas.current_tab = menu.PESTANA_RADIO

	print("— Ficha")
	await clic(panel._boton_de(ids[0], "Cambiar"))
	comprobar("la ficha empieza en el nombre", panel.detalle.visible and foco() == panel.nombre)
	panel.nombre.text = "Nuestra canción"
	panel.nombre.text_changed.emit(panel.nombre.text)
	await tecla(KEY_ENTER)
	comprobar("Intro guarda el nombre", biblioteca.nombre(ids[0]) == "Nuestra canción")
	var ficha: Dictionary = menu.fichas[ids[0]]
	ficha.descripcion.text = "Esta canción la escuchábamos los domingos mientras preparábamos el desayuno juntos."
	ficha.descripcion.text_changed.emit()
	await foto("m4_ficha")
	for boton in [panel.volver, panel.escuchar_ficha, panel.quitar, panel.guardar_nombre]:
		cabe("cabe «%s»" % boton.text, boton)
	ficha.voz.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Grabar voz abre el editor de siempre", menu.editor_voz.visible and "Nuestra canción" in menu.editor_voz.titulo.text and "domingos" in menu.editor_voz.lectura.text)
	menu.editor_voz.toma = tono(3.0, 220.0)
	menu.editor_voz._guardar()
	await esperar(0.1)
	comprobar("guardar la voz guarda también el texto y vuelve a la ficha", Voz.existe(ids[0]) and "domingos" in Configuracion.descripcion(ids[0]) and foco() == ficha.voz)
	panel.volver.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("vuelve a la lista, al mismo botón", panel.principal.visible and foco() == panel._boton_de(ids[0], "Cambiar"), foco())
	await foto("m5_con_recuerdo")

	print("— Quitar y deshacer")
	await clic(panel._boton_de(ids[1], "Cambiar"))
	panel.quitar.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("primero pregunta", biblioteca.canciones.size() == 4 and panel.quitar.text == "Sí, quitarla")
	await tecla(KEY_ENTER)
	comprobar("pulsar enseguida no confirma", biblioteca.canciones.size() == 4)
	await foto("m6_quitar")
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("quitada, con el foco en Deshacer", biblioteca.canciones.size() == 3 and foco() == panel.deshacer, foco())
	await foto("m7_deshacer")
	await tecla(KEY_ENTER)
	comprobar("Deshacer la devuelve a su sitio", biblioteca.canciones.size() == 4 and biblioteca.indice(ids[1]) == 1)
	panel.originales.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("la pregunta dice cuántas se quitan", panel.originales.text == "Sí, quitar mis 4 canciones", panel.originales.text)
	await foto("m8_restablecer")
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("restablecida", biblioteca.canciones.is_empty() and biblioteca.se_puede_deshacer())
	await tecla(KEY_ENTER)
	comprobar("y recuperada con su voz y su texto", biblioteca.canciones.size() == 4 and Voz.existe(ids[0]) and not Configuracion.descripcion(ids[0]).is_empty())
	comprobar("el texto más pequeño se lee", _menor_letra(panel) >= 13.0, "%.1f px" % _menor_letra(panel))
	await tecla(KEY_ESCAPE)
	comprobar("Esc cierra", not menu.abierto())

## Pulsar «Siguiente» y que algo ocurra antes de soltar.
func _clic_interrumpido(juego: Node, mandos: CanvasLayer, caso: String) -> void:
	var boton: Button = mandos.siguiente
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.position = get_viewport().get_screen_transform() * boton.get_global_transform_with_canvas() * (boton.size / 2)
	evento.global_position = evento.position
	evento.pressed = true
	Input.parse_input_event(evento)
	await esperar(0.05)
	match caso:
		"sale el puntero":
			var gesto := InputEventMouseMotion.new()
			gesto.position = Vector2(300, 300)
			gesto.global_position = gesto.position
			Input.parse_input_event(gesto)
		"cambia el objetivo":
			juego._resaltar(null)
			mandos._actualizar()
	await esperar(0.05)
	evento = evento.duplicate()
	evento.pressed = false
	Input.parse_input_event(evento)
	await esperar(0.3)

func _menor_letra(raiz: Node) -> float:
	var escala: float = get_viewport().get_screen_transform().get_scale().x * MenuConfiguracion.ventana.scale.x
	var menor := 100.0
	for control in raiz.find_children("*", "Control", true, false):
		if (control is Label or control is Button) and control.is_visible_in_tree():
			menor = minf(menor, control.get_theme_font_size(&"font_size") * escala)
	return menor

func partida(personaje: String) -> void:
	print("— Partida con ", personaje)
	Objetivos.iniciar_recorrido()
	var juego := await abrir_juego(personaje)
	var radio := radio_de(juego)
	var mandos: CanvasLayer = radio.panel
	comprobar("lejos no hay mandos", not mandos.panel.visible)
	comprobar("la radio queda al alcance", await acercarse(juego))
	await esperar(0.3)
	comprobar("cerca aparecen con la radio apagada", mandos.panel.visible and mandos.titulo.text == "Radio apagada")
	await foto("p1_apagada")
	cabe("caben los mandos", mandos.panel)
	sin_solapes("no tapan nada con la radio apagada", juego)
	await tecla(KEY_E)
	await esperar(0.3)
	comprobar("E enciende y se ve qué suena", radio.actual == 0 and "Nuestra canción" in mandos.titulo.text and mandos.posicion.text == "Canción 1 de 4")
	comprobar("se lee su recuerdo", mandos.texto.visible and "domingos" in mandos.texto.text)
	await foto("p2_recuerdo")
	cabe("caben con el recuerdo", mandos.panel)
	sin_solapes("no tapan nada con el recuerdo", juego)
	await tecla(KEY_2)
	await esperar(0.3)
	comprobar("2 pasa a la siguiente", radio.actual == 1 and not mandos.texto.visible, radio.titulo())
	await foto("p3_nombre_largo")
	cabe("cabe el nombre largo", mandos.panel)
	sin_solapes("no tapan nada con el nombre largo", juego)
	await clic(mandos.siguiente)
	comprobar("clic en Siguiente", radio.actual == 2, [radio.titulo(), mandos.panel.get_global_rect(), mandos.siguiente.get_global_rect(), get_viewport().gui_get_hovered_control()])
	var suena: int = radio.actual
	for caso in ["sale el puntero", "cambia el objetivo"]:
		await _clic_interrumpido(juego, mandos, caso)
		comprobar("Siguiente funciona aunque al pulsar: " + caso, radio.actual == posmod(suena + 1, 4), [suena, radio.actual])
		radio._tocar_desde(suena, 1)
		await esperar(0.3)
	await clic(mandos.anterior)
	await tecla(KEY_1)
	comprobar("Anterior con ratón y con 1", radio.actual == 0)
	await esperar(0.3)
	comprobar("el recuerdo no se repite solo", not mandos.texto.visible and radio.espera.is_stopped() and not radio.narracion.playing)
	await tecla(KEY_R)
	await esperar(0.2)
	comprobar("R lo repite", mandos.texto.visible and radio.narracion.playing)
	juego.jugadora.global_position = Vector3(0, juego.jugadora.global_position.y, -8)
	await esperar(0.6)
	comprobar("lejos no quedan botones y la radio sigue", not mandos.fila.visible and radio.altavoz.playing)
	radio._callar()
	mandos._leer_hasta = 0
	await esperar(0.4)
	comprobar("y la pantalla queda libre", not mandos.panel.visible)
	await tecla(KEY_2)
	comprobar("lejos, 2 no hace nada", radio.actual == 0)
	await acercarse(juego)
	await clic(mandos.encender)
	comprobar("clic en Apagar", radio.actual < 0)
	await clic(mandos.encender)
	comprobar("clic en Encender", radio.actual == 0)

	print("— Con un objeto con texto en las manos")
	for clave in Configuracion.OBJETOS:
		Configuracion.establecer_descripcion(clave, "Texto ficticio de un recuerdo querido, escrito con calma para ver cómo ocupa varias líneas en la pantalla.")
	radio.repetir_recuerdo()
	juego._sujetar(juego.oso, juego._area_de(juego.oso))
	await esperar(0.5)
	comprobar("la lectura del objeto tiene prioridad", juego.inspeccion.lectura.panel.visible and not mandos.texto.visible)
	sin_solapes("no se tapan entre sí", juego)
	await foto("p4_objeto_en_mano")
	juego.inspeccion.lectura.ocultar()
	var pausa: CanvasLayer = juego.get_children().filter(func(h): return "en_pausa" in h)[0]
	await tecla(KEY_P)
	await esperar(0.2)
	await foto("p5_pausa")
	var posicion: float = radio.altavoz.get_playback_position()
	await esperar(0.4)
	comprobar("la pausa detiene la radio donde estaba", absf(radio.altavoz.get_playback_position() - posicion) < 0.1)
	await tecla(KEY_P)
	await esperar(0.4)
	comprobar("y continúa al volver", radio.altavoz.playing and not pausa.en_pausa)
