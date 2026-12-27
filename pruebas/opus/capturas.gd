extends "res://pruebas/opus/prueba.gd"
## Bloque 3, puntos 1 y 3: capturas reales. Necesita ventana.
## Opciones: <ancho>x<alto>|max  <Abuelita|Abuelito>  <carpeta de salida>  <normal|grande>

const LARGA := "En esta fotografía aparecen la abuela Inés, el tío Ramón y los niños en el jardín. Era una mañana de agosto y acabábamos de regar los geranios.\n\nDespués del almuerzo, Íñigo tocó la guitarra y todos cantamos. ¿Recuerdas la canción?\n\nLa mesa azul todavía está en el patio, junto a la pérgola. Cada año añadimos una taza más para quien viniera de visita, y aún guardamos la de Begoña.\n\nAl anochecer encendimos los faroles y el perro se quedó dormido bajo el banco."
var carpeta := ""
var prefijo := ""

func foto(nombre: String) -> void:
	await esperar(0.35)
	# Una ventana tapada no se dibuja sola en macOS.
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [carpeta, prefijo, nombre])

func libre(nombre: String, a: Rect2, b: Rect2) -> void:
	comprobar(nombre, not a.intersects(b), "" if not a.intersects(b) else "%s ∩ %s" % [a, b])

## Proyecta la caja del nodo sobre la pantalla.
func en_pantalla(camara: Camera3D, nodo: Node3D) -> Rect2:
	var rect := Rect2()
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		var caja := malla.get_aabb()
		for i in 8:
			var punto := camara.unproject_position(malla.global_transform * caja.get_endpoint(i))
			rect = rect.expand(punto) if rect.has_area() or rect.position != Vector2.ZERO else Rect2(punto, Vector2.ONE)
	return rect

func probar() -> void:
	var tamano := opcion(1, "800x450")
	var quien := opcion(2, "Abuelita")
	carpeta = opcion(3)
	Configuracion.establecer_silencio(true)
	if tamano == "max":
		get_window().mode = Window.MODE_MAXIMIZED
	else:
		var partes := tamano.split("x")
		get_window().size = Vector2i(int(partes[0]), int(partes[1]))
	await esperar(0.8)
	print("VENTANA ", get_window().size, " lienzo ", get_viewport().get_visible_rect().size)
	var menu := MenuConfiguracion
	var claves: Array = Configuracion.CUADROS.map(func(d): return d.clave)
	for grande in [opcion(4) == "grande"]:
		prefijo = "%s_%s_%s" % [tamano, quien, "grande" if grande else "normal"]
		Configuracion.establecer_controles_grandes(grande)
		Configuracion.establecer_descripcion(claves[1], LARGA)
		Configuracion.establecer_descripcion(claves[0], LARGA)
		Voz.guardar_toma(claves[1], tono(1.0))
		Partida.personaje = quien
		get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await get_tree().scene_changed
		await foto("1_seleccion")
		get_tree().current_scene.boton_comenzar.grab_focus()
		await foto("1b_foco_comenzar")
		menu.abrir()
		await foto("2_sonido")
		menu.deslizador_voz.grab_focus()
		await foto("2b_foco_deslizador")
		menu.casilla_silencio.grab_focus()
		await foto("2c_foco_casilla")
		menu.pestanas.current_tab = 1
		await foto("3_cuadros")
		menu.pestanas.current_tab = 2
		await foto("4_interfaz")
		menu.pestanas.current_tab = 1
		menu._abrir_voz(claves[1], "Recuerdo familiar 1")
		await foto("5_voz")
		menu.editor_voz.grabar.pressed.emit()
		await foto("6_grabando")
		menu.editor_voz.grabar.pressed.emit()
		await foto("7_sin_senal")
		var boton: Button = menu.editor_voz.borrar
		boton.pressed.emit()
		await foto("8_borrar_voz")
		menu.editor_voz._actualizar()
		menu.editor_voz.escuchar.pressed.emit()
		await foto("8b_sonando")
		menu.editor_voz.toma = tono(1.0)
		menu.editor_voz.guardar.pressed.emit()
		await foto("8c_voz_guardada")
		menu.pestanas.current_tab = 1
		menu._clave_pendiente = claves[1]
		menu._archivo_elegido("user://no_existe.png")
		menu.boton_restablecer.grab_focus()
		menu.boton_restablecer.pressed.emit()
		await foto("9_error_y_confirmar")
		menu.cerrar()
		var juego := await abrir_juego(quien)
		await foto("10_partida")
		var pausa: CanvasLayer = juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
		pausa._pausar()
		await foto("11_pausa")
		pausa._preguntar(true)
		await foto("12_confirmar_salida")
		pausa._cancelar()
		pausa._reanudar()
		for i in [1, 0]:
			var vista: Node3D = juego.inspeccion
			vista.comenzar(cuadro_de(juego, claves[i]))
			await foto("13_lectura_%d" % i)
			var panel: Rect2 = vista.lectura.panel.get_global_rect()
			var guia: Rect2 = juego.guia.panel.get_global_rect()
			var marco := en_pantalla(vista.camara, vista.cuadro)
			print("    panel=", panel, " guía=", guia, " marco=", marco, " fuente=", Configuracion.fuente_lectura())
			libre("%s cuadro %d: lectura no tapa la foto" % [prefijo, i], panel, marco)
			libre("%s cuadro %d: guía no tapa la foto" % [prefijo, i], guia, marco)
			libre("%s cuadro %d: lectura no tapa la guía" % [prefijo, i], panel, guia)
			comprobar("%s cuadro %d: panel dentro de la ventana" % [prefijo, i], get_viewport().get_visible_rect().encloses(panel), panel)
			vista.terminar()
			await get_tree().process_frame
	terminar()
