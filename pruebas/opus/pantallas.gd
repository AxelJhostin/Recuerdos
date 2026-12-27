extends "res://pruebas/opus/prueba.gd"
## Revisa cada pantalla en los tamaños indicados con textos extensos.
## Opciones: tamaños separados por comas (o max), normal|grande y carpeta de
## capturas. Sin --headless guarda imágenes; con --headless solo mide.

const LARGA := "En esta fotografía aparecen la abuela Inés, el tío Ramón y los niños en el jardín. ¿Recuerdas la canción? «Ay, corazón», decía Begoña.\n\n"
var claves: Array
var prefijo := ""
var menor := 99.0

func foto(nombre: String) -> void:
	if DisplayServer.get_name() == "headless" or opcion(3).is_empty():
		return
	await esperar(0.15)
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [opcion(3), prefijo, nombre])

func con_desplazamiento(control: Control) -> ScrollContainer:
	var padre := control.get_parent()
	while padre is Control:
		if padre is ScrollContainer:
			return padre
		padre = padre.get_parent()
	return null

func quien(c: Control) -> String:
	return "«%s»" % str(c.text).left(30) if "text" in c else str(c.get_class())

## Comprueba encaje, recortes, solapes y acceso a todos los controles visibles.
func revisar(nombre: String, raiz: Node) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var vista := get_viewport().get_visible_rect().grow(1)
	var escala := get_viewport().get_screen_transform().get_scale().x
	var problemas := PackedStringArray()
	var hojas: Array = raiz.find_children("*", "Control", true, false).filter(func(c):
		return c.is_visible_in_tree() and (c is BaseButton or c is Label or c is Slider or c is TextEdit or c is RichTextLabel or c is TabBar))
	for c: Control in hojas:
		var rect := c.get_global_rect()
		var rollo := con_desplazamiento(c)
		if rollo == null and not vista.encloses(rect):
			problemas.append("fuera de la ventana " + quien(c))
		if rollo and (rect.position.x < rollo.get_global_rect().position.x - 1 or rect.end.x > rollo.get_global_rect().end.x + 1):
			problemas.append("cortado a los lados " + quien(c))
		if c is Label and not c.text.is_empty():
			if c.autowrap_mode != TextServer.AUTOWRAP_OFF and c.get_visible_line_count() < c.get_line_count():
				problemas.append("texto cortado " + quien(c))
			elif c.autowrap_mode == TextServer.AUTOWRAP_OFF and c.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
				var ancho: float = c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
				if ancho > c.size.x + 1:
					problemas.append("texto con puntos suspensivos " + quien(c))
		if c is Label or c is BaseButton:
			var real: float = c.get_theme_font_size("font_size") * escala * c.get_global_transform().get_scale().x
			if not c.text.is_empty():
				menor = minf(menor, real)
	for i in hojas.size():
		for j in range(i + 1, hojas.size()):
			var a: Control = hojas[i]
			var b: Control = hojas[j]
			if a.is_ancestor_of(b) or b.is_ancestor_of(a) or con_desplazamiento(a) != con_desplazamiento(b):
				continue
			var cruce := a.get_global_rect().intersection(b.get_global_rect())
			if cruce.size.x > 1.5 and cruce.size.y > 1.5:
				problemas.append("se tapan %s y %s" % [quien(a), quien(b)])
	for c: Control in hojas:
		if c.focus_mode != Control.FOCUS_ALL or (c is BaseButton and c.disabled):
			continue
		var rollo := con_desplazamiento(c)
		if rollo:
			c.grab_focus()
			await get_tree().process_frame
			if not rollo.get_global_rect().grow(2).encloses(c.get_global_rect()):
				problemas.append("no se puede ver entero " + quien(c))
	for rollo: ScrollContainer in raiz.find_children("*", "ScrollContainer", true, false):
		if rollo.is_visible_in_tree():
			rollo.scroll_vertical = 1000000
			await get_tree().process_frame
			if (rollo.get_child(0) as Control).get_global_rect().end.y > rollo.get_global_rect().end.y + 2:
				problemas.append("el desplazamiento no llega al final")
			rollo.scroll_vertical = 0
	comprobar("%s %s" % [prefijo, nombre], problemas.is_empty(), ", ".join(problemas))
	await foto(nombre)

func probar() -> void:
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	Configuracion.establecer_silencio(true)
	Configuracion.establecer_controles_grandes(opcion(2) == "grande")
	nombres_raros()
	for clave in claves:
		Configuracion.establecer_descripcion(clave, LARGA.repeat(12) + "FIN")
	Voz.guardar_toma(claves[1], tono(3.0))
	var pedidos := opcion(1, "800x450").split(",")
	for pedido in pedidos:
		if pedido == "max":
			get_window().mode = Window.MODE_MAXIMIZED
		else:
			var partes := pedido.split("x")
			get_window().size = Vector2i(int(partes[0]), int(partes[1]))
		await esperar(0.6)
		prefijo = "%s_%s" % [pedido, opcion(2, "normal")]
		menor = 99.0
		print("— ", pedido, " → ventana ", get_window().size, " lienzo ", get_viewport().get_visible_rect().size, " pantalla ", DisplayServer.screen_get_size())
		if pedido != "max":
			comprobar("%s: el sistema acepta el tamaño" % pedido, str(get_window().size.x) + "x" + str(get_window().size.y) == pedido, get_window().size)
		await recorrido()
		print("    texto más pequeño: %.1f px" % menor)
	terminar()

## Rutas largas, con tildes, espacios, símbolos y otros alfabetos.
func nombres_raros() -> void:
	var largo := "niñez — 1.º día (copia) 100% #2 & «jardín» 漢字 " + "muy largo ".repeat(14)
	var carpeta := "user://Álbum de la señora Íñiguez, año 1968"
	DirAccess.make_dir_recursive_absolute(carpeta)
	var ruta := "%s/%s.png" % [carpeta, largo.strip_edges()]
	Image.create(300, 200, false, Image.FORMAT_RGB8).save_png(ruta)
	comprobar("foto con nombre largo y símbolos", Configuracion.asignar_imagen(claves[2], ruta) == "", largo.length())
	ruta = ruta.get_basename() + ".WAV"
	tono(1.0).save_to_wav(ruta)
	comprobar("canción con nombre largo y extensión en mayúsculas", Configuracion.asignar_musica(ruta) == "", Configuracion.nombre_musica())

func recorrido() -> void:
	var menu := MenuConfiguracion
	get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await get_tree().scene_changed
	await esperar(0.2)
	await revisar("1_seleccion", get_tree().current_scene.get_node("Interfaz"))
	for pestana in 3:
		menu.abrir(pestana)
		menu._avisar("La imagen se ve ahora, pero no se pudo guardar. Revisa si queda espacio en el equipo.")
		await revisar("2_pestaña_%d" % pestana, menu.ventana)
		if pestana == 1:
			menu.boton_restablecer.grab_focus()
			menu.boton_restablecer.pressed.emit()
			await revisar("3_pregunta_restablecer", menu.ventana)
			menu.fichas[claves[2]].quitar.grab_focus()
			menu.fichas[claves[2]].quitar.pressed.emit()
			await get_tree().process_frame
			await foto("3b_pregunta_imagen")
			comprobar("%s la pregunta de quitar cabe en su botón" % prefijo, menu.fichas[claves[2]].quitar.get_global_rect().end.x <= menu.ventana.get_global_rect().end.x)
			var ruta: String = Configuracion.imagenes[claves[2]]
			DirAccess.rename_absolute(ruta, "user://aparte.png")
			Configuracion._texturas.clear()
			menu._actualizar_ficha(claves[2])
			await revisar("4_foto_ilegible", menu.ventana)
			menu.fichas[claves[2]].quitar.grab_focus()
			await foto("4b_foto_ilegible")
			DirAccess.rename_absolute("user://aparte.png", ruta)
			Configuracion._texturas.clear()
	menu.abrir(1)
	menu._abrir_voz(claves[1], "Portarretrato familiar")
	await revisar("5_voz", menu.ventana)
	menu.editor_voz.toma = tono(1.0)
	menu.editor_voz._actualizar()
	menu.editor_voz.cancelar()
	await revisar("6_voz_sin_guardar", menu.ventana)
	menu.editor_voz.toma = null
	menu.editor_voz.cancelar()
	menu.cerrar()
	var juego := await abrir_juego()
	var pausa: CanvasLayer = juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
	pausa._pausar()
	await revisar("7_pausa", pausa)
	pausa._preguntar(true)
	await revisar("8_salir", pausa)
	pausa._cancelar()
	pausa._reanudar()
	juego.inspeccion.comenzar(cuadro_de(juego, claves[1]))
	await esperar(0.2)
	var lectura: CanvasLayer = juego.inspeccion.lectura
	await revisar("9_lectura", lectura)
	var barra: VScrollBar = lectura.texto.get_v_scroll_bar()
	for i in 60:
		if barra.value + barra.page >= barra.max_value - 1:
			break
		await tecla(KEY_S)
	comprobar("%s S llega al final del texto" % prefijo, barra.value + barra.page >= barra.max_value - 1 and lectura.ayuda.visible)
	await foto("9b_lectura_final")
	comprobar("%s la lectura no tapa la guía" % prefijo, not lectura.panel.get_global_rect().intersects(juego.guia.panel.get_global_rect()))
	await tecla(KEY_E)
