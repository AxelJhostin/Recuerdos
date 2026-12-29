extends "res://pruebas/opus/prueba.gd"
## Contraste WCAG 2.x sobre píxeles reales, foco visible y tamaño de pictogramas.
## Necesita ventana. Opciones: <ancho>x<alto>|max  <normal|grande>

const Teclado := preload("res://pruebas/opus/teclado.gd")

func lineal(c: float) -> float:
	return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)

func luz(c: Color) -> float:
	return 0.2126 * lineal(c.r) + 0.7152 * lineal(c.g) + 0.0722 * lineal(c.b)

func razon(a: float, b: float) -> float:
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)

func imagen() -> Image:
	await get_tree().process_frame
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	return get_viewport().get_texture().get_image()

func visible_de(control: Control) -> Rect2:
	var rect := control.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, control.size)
	var padre := control.get_parent()
	while padre is Control:
		if padre is ScrollContainer or padre is RichTextLabel:
			rect = rect.intersection(padre.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, padre.size))
		padre = padre.get_parent()
	return rect.intersection(get_viewport().get_visible_rect())

func estado_color(control: Control) -> StringName:
	if control is RichTextLabel:
		return &"default_color"
	if control is Button:
		if control.disabled: return &"font_disabled_color"
		if control.button_pressed: return &"font_pressed_color"
		if control.has_focus(): return &"font_focus_color"
	return &"font_color"

## Oculta las letras, captura el fondo real y lo compara con el color del texto.
func textos(pantalla: String, raiz: Node) -> void:
	var escala: float = get_viewport().get_screen_transform().get_scale().x
	var lista := raiz.find_children("*", "Control", true, false).filter(func(c):
		return (c is Label or c is Button or c is RichTextLabel) and c.text != "" and c.is_visible_in_tree() and visible_de(c).size.y > 6)
	var datos := []
	for c: Control in lista:
		var nombre := estado_color(c)
		var medida: StringName = &"normal_font_size" if c is RichTextLabel else &"font_size"
		var color := c.get_theme_color(nombre)
		datos.append([c, color, c.get_theme_font_size(medida) * escala * c.get_global_transform_with_canvas().get_scale().x, nombre, c.has_theme_color_override(nombre)])
	for dato in datos:
		dato[0].add_theme_color_override(dato[3], Color(dato[1], 0.0))
	var foto := await imagen()
	for dato in datos:
		if not is_instance_valid(dato[0]):
			continue
		if dato[4]:
			dato[0].add_theme_color_override(dato[3], dato[1])
		else:
			dato[0].remove_theme_color_override(dato[3])
		var rect := visible_de(dato[0]).grow(-4)
		if dato[0] is Button and dato[0].icon != null:
			# Solo la zona de la letra, a la derecha del icono.
			rect.position.x += rect.size.x * 0.75
			rect.size.x *= 0.25
			# Sin las esquinas redondeadas: ahí se ve el escenario, no el botón.
			var alto: float = minf(rect.size.y, dato[2] / escala)
			rect.position.y += (rect.size.y - alto) / 2
			rect.size = Vector2(rect.size.x * 0.6, alto)
		var luces := []
		for x in 24:
			for y in 8:
				var p := (rect.position + rect.size * Vector2((x + 0.5) / 24, (y + 0.5) / 8)) * escala
				var pixel := foto.get_pixelv(Vector2i(p).clamp(Vector2i.ZERO, foto.get_size() - Vector2i.ONE))
				luces.append(luz(pixel))
			luces.sort()
		var texto := luz(dato[1])
		var peor := minf(razon(texto, luces[10]), razon(texto, luces[-11]))
		var limite := 3.0 if dato[2] >= 24.0 else 4.5
		var etiqueta := "%s · %s [%s]" % [pantalla, str(dato[0].text).substr(0, 34).replace("\n", " "), dato[3]]
		comprobar(etiqueta, peor >= limite, "%.2f:1 (mínimo %.1f) letra %.1f px" % [peor, limite, dato[2]])

## El foco debe cambiar píxeles con 3:1 o más respecto al mismo control sin foco.
func focos(pantalla: String, raiz: Node) -> void:
	var ayuda := Teclado.new()
	for c: Control in ayuda.enfocables(raiz):
		c.grab_focus()
		var con := await imagen()
		var rect := visible_de(c).grow(6)
		get_viewport().gui_release_focus()
		var sin := await imagen()
		var escala: float = get_viewport().get_screen_transform().get_scale().x
		var claros := 0
		# Un deslizador señala el foco en la etiqueta de su fila.
		if c is HSlider:
			rect = visible_de(c.get_parent()).grow(4)
		var zona := Rect2i(Rect2(rect.position * escala, rect.size * escala)).intersection(Rect2i(Vector2i.ZERO, con.get_size()))
		for x in range(zona.position.x, zona.end.x):
			for y in range(zona.position.y, zona.end.y):
				if razon(luz(con.get_pixel(x, y)), luz(sin.get_pixel(x, y))) >= 3.0:
					claros += 1
		var minimo := 60.0 if c is HSlider else (zona.size.x + zona.size.y) * 1.0
		# La barra ocupa todo el ancho, pero el borde rodea solo una pestaña.
		if c is TabBar:
			minimo = 300.0
		comprobar("%s · foco en %s" % [pantalla, ayuda.nombre(c).substr(0, 40)], claros >= minimo, "%d px con 3:1 (mínimo %d)" % [claros, minimo])
	ayuda.free()

func pares(nombre: String, a: Color, b: Color, limite := 3.0) -> void:
	comprobar(nombre, razon(luz(a), luz(b)) >= limite, "%.2f:1 (mínimo %.1f)" % [razon(luz(a), luz(b)), limite])

func probar() -> void:
	Configuracion.establecer_silencio(true)
	var tamano := opcion(1, "800x450")
	if tamano == "max":
		get_window().mode = Window.MODE_MAXIMIZED
	else:
		get_window().size = Vector2i(int(tamano.get_slice("x", 0)), int(tamano.get_slice("x", 1)))
	Configuracion.establecer_controles_grandes(opcion(2) == "grande")
	await esperar(0.8)
	var menu := MenuConfiguracion
	var clave: String = Configuracion.CUADROS[1].clave
	Voz.guardar_toma(clave, tono(1.0))
	Configuracion.establecer_descripcion(clave, "Canción, niñez y corazón.")
	get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await get_tree().scene_changed
	await esperar(0.5)
	var inicio := get_tree().current_scene
	await textos("inicio", inicio.get_node("Interfaz"))
	await focos("inicio", inicio.get_node("Interfaz"))
	var album := preload("res://scripts/album/album.gd").abrir(inicio)
	album.actual = 1
	album._mostrar()
	album._avisar("Esta voz no se pudo abrir.")
	await textos("álbum", album.fondo)
	await focos("álbum", album.fondo)
	album.cerrar()
	for pestana in 3:
		menu.abrir(pestana)
		var nombre: String = ["sonido", "cuadros", "interfaz"][pestana]
		await textos(nombre, menu.ventana)
		if pestana != 1 or tamano == "800x450":
			await focos(nombre, menu.ventana)
	var origen := "user://contraste.wav"
	for hercios in [300.0, 400.0]:
		tono(3.0, hercios).save_to_wav(origen)
		Configuracion.canciones.agregar(origen)
	var cancion: String = Configuracion.canciones.canciones[0].id
	Configuracion.establecer_descripcion(cancion, "La escuchábamos los domingos.")
	menu.pestanas.current_tab = menu.PESTANA_RADIO
	menu.biblioteca._actualizar()
	await textos("radio", menu.ventana)
	await focos("radio", menu.ventana)
	menu.biblioteca.abrir_ficha(cancion)
	await textos("ficha", menu.ventana)
	await focos("ficha", menu.ventana)
	menu.biblioteca.cerrar_ficha()
	menu.pestanas.current_tab = 1
	menu._abrir_voz(clave, "Recuerdo familiar 1")
	await textos("voz", menu.ventana)
	await focos("voz", menu.ventana)
	menu.editor_voz.cancelar()
	menu.aviso.text = "No se pudo abrir la imagen."
	menu.aviso.show()
	await esperar(0.2)
	await textos("aviso", menu.aviso.get_parent())
	menu.cerrar()
	print("— Partes de los controles")
	var tema: Theme = menu.ventana.theme
	var panel: Color = tema.get_stylebox("panel", "TabContainer").bg_color
	pares("pista vacía del deslizador", tema.get_stylebox("slider", "HSlider").bg_color, panel)
	pares("parte llena del deslizador", tema.get_stylebox("grabber_area", "HSlider").bg_color, panel)
	var campo: StyleBoxFlat = menu.fichas[clave].descripcion.get_theme_stylebox("normal")
	pares("borde del campo de texto", campo.border_color if campo.border_width_left > 0 else campo.bg_color, Color(1, 0.97, 0.9))
	var juego := await abrir_juego()
	juego.jugadora.animaciones.advance(0)
	await textos("partida", juego)
	var radio: Node3D = juego.get_node("Objetos/Recuerdos/Radio antigua")
	juego.jugadora.global_position = Vector3(2.6, juego.jugadora.global_position.y, 2.65)
	juego.jugadora.personaje.rotation.y = PI / 2
	await esperar(0.8)
	for i in 6:
		if radio.panel.es_objetivo():
			break
		await tecla(KEY_TAB)
		await esperar(0.25)
	radio.usar()
	await esperar(0.4)
	await textos("mandos de la radio", radio.panel)
	radio.apagar()
	await textos("ruedita", menu.boton_engranaje.get_parent())
	var pausa: CanvasLayer = juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
	pausa._pausar()
	await textos("pausa", pausa)
	await focos("pausa", pausa)
	pausa._preguntar(true)
	await textos("salir", pausa)
	pausa._cancelar()
	pausa._reanudar()
	juego.inspeccion.comenzar(cuadro_de(juego, clave))
	await esperar(0.5)
	await textos("lectura", juego)
	print("— Pictogramas en píxeles reales")
	var escala: float = get_viewport().get_screen_transform().get_scale().x
	for icono: TextureRect in juego.guia.find_children("*", "TextureRect", true, false).slice(0, 1):
		print("PICTO guía ", icono.size.x * escala)
	print("PICTO ruedita botón ", menu.boton_engranaje.size * escala, " pausa ", pausa.acceso.size * escala)
	print("PICTO pestañas ", 24 * menu.ventana.scale.x * escala)
	juego.inspeccion.terminar()
	terminar()
