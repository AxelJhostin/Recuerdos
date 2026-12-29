extends "res://pruebas/opus/prueba.gd"
## Bloque 3, punto 2: recorridos con teclado y lo principal con ratón.

func foco() -> Control:
	return get_viewport().gui_get_focus_owner()

func nombre(control: Control) -> String:
	if control == null:
		return "(ninguno)"
	if control.accessibility_name != "":
		return control.accessibility_name
	return control.text if "text" in control and control.text != "" else control.get_class()

func a_la_vista(control: Control) -> bool:
	var rect := control.get_global_rect()
	var padre := control.get_parent()
	while padre is Control:
		if padre is ScrollContainer and not padre.get_global_rect().grow(3).encloses(rect):
			return false
		padre = padre.get_parent()
	return get_viewport().get_visible_rect().grow(1).encloses(rect)

func enfocables(raiz: Node) -> Array:
	return raiz.find_children("*", "Control", true, false).filter(func(c):
		return c.focus_mode == Control.FOCUS_ALL and c.is_visible_in_tree() and not (c is BaseButton and c.disabled))

## Da una vuelta con Tab o Mayús+Tab y comprueba que se ve cada control.
func recorrer(titulo: String, raiz: Node, mayus := false) -> void:
	var esperados := enfocables(raiz)
	var vistos := []
	var ocultos := PackedStringArray()
	for i in esperados.size() * 3 + 5:
		var actual := foco()
		if actual == null or actual in vistos:
			break
		vistos.append(actual)
		await get_tree().process_frame
		if not a_la_vista(actual):
			ocultos.append(nombre(actual))
		await tecla(KEY_TAB, mayus)
	var faltan := esperados.filter(func(c): return c not in vistos).map(nombre)
	comprobar("%s%s: %d controles alcanzables" % [titulo, " (Mayús+Tab)" if mayus else "", esperados.size()], faltan.is_empty(), "faltan %s" % [faltan] if not faltan.is_empty() else "")
	comprobar("%s%s: el control activo queda a la vista" % [titulo, " (Mayús+Tab)" if mayus else ""], ocultos.is_empty(), ocultos if not ocultos.is_empty() else "")

func escribir(letra: String) -> void:
	for pulsada in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = OS.find_keycode_from_string(letra.to_upper())
		evento.physical_keycode = evento.keycode
		evento.unicode = letra.unicode_at(0)
		evento.pressed = pulsada
		Input.parse_input_event(evento)
		await get_tree().process_frame

func clic(control: Control) -> void:
	var punto: Vector2 = get_viewport().get_screen_transform() * control.get_global_rect().get_center()
	for pulsado in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = punto
		evento.global_position = punto
		evento.pressed = pulsado
		Input.parse_input_event(evento)
		await get_tree().process_frame
	await get_tree().process_frame

func probar() -> void:
	var tamano := opcion(1, "800x450").split("x")
	get_window().size = Vector2i(int(tamano[0]), int(tamano[1]))
	await esperar(0.2)
	var menu := MenuConfiguracion
	print("— Selección ", get_window().size)
	get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await get_tree().scene_changed
	await esperar(0.3)
	var inicio := get_tree().current_scene
	comprobar("foco inicial en el personaje", foco() == inicio.botones[inicio.elegido])
	# Al continuar se enfoca el personaje guardado, que puede ser el Abuelito.
	if inicio.elegido == "Abuelito":
		await tecla(KEY_LEFT)
		comprobar("Cambio desde el personaje guardado", inicio.elegido == "Abuelita")
	await tecla(KEY_RIGHT)
	comprobar("→ elige al Abuelito", inicio.elegido == "Abuelito")
	await tecla(KEY_LEFT)
	comprobar("← elige a la Abuelita", inicio.elegido == "Abuelita")
	await tecla(KEY_TAB)
	comprobar("Tab lleva a Comenzar", foco() == inicio.boton_comenzar)
	await tecla(KEY_TAB)
	if inicio.boton_nueva.visible:
		comprobar("Tab lleva a Nueva partida", foco() == inicio.boton_nueva)
		await tecla(KEY_TAB)
	comprobar("Tab lleva al álbum", foco() == inicio.boton_album)
	await tecla(KEY_TAB, true)
	if inicio.boton_nueva.visible:
		comprobar("Mayús+Tab vuelve a Nueva partida", foco() == inicio.boton_nueva)
		await tecla(KEY_TAB, true)
	comprobar("Mayús+Tab vuelve a Comenzar", foco() == inicio.boton_comenzar)
	await tecla(KEY_TAB)
	await tecla(KEY_TAB)
	if inicio.boton_nueva.visible:
		await tecla(KEY_TAB)
	comprobar("y después a Personalizar", foco() == inicio.boton_configurar)
	await tecla(KEY_ENTER)
	comprobar("Intro abre Cuadros", menu.abierto() and menu.pestanas.current_tab == menu.PESTANA_CUADROS)
	await tecla(KEY_ESCAPE)
	comprobar("Esc vuelve al botón de origen", not menu.abierto() and foco() == inicio.boton_configurar, nombre(foco()))

	print("— Configuración")
	await tecla(KEY_K)
	comprobar("la pestaña activa usa el borde de foco del juego", menu.pestanas.get_tab_bar().get_theme_stylebox("tab_focus") == menu.FOCO)
	comprobar("K abre Sonido con foco en las pestañas", menu.abierto() and foco() == menu.pestanas.get_tab_bar())
	for pestana in menu.pestanas.get_tab_count():
		menu.pestanas.current_tab = pestana
		menu.pestanas.get_tab_bar().grab_focus()
		await recorrer(menu.pestanas.get_tab_title(pestana).strip_edges(), menu.ventana)
		menu.pestanas.get_tab_bar().grab_focus()
		await recorrer(menu.pestanas.get_tab_title(pestana).strip_edges(), menu.ventana, true)
	menu.pestanas.current_tab = 0
	menu.pestanas.get_tab_bar().grab_focus()
	await tecla(KEY_RIGHT)
	comprobar("→ cambia de pestaña", menu.pestanas.current_tab == 1)
	await tecla(KEY_LEFT)
	menu.deslizador_voz.grab_focus()
	var otros := [Configuracion.volumen_general, Configuracion.volumen_musica, Configuracion.volumen_efectos]
	await tecla(KEY_LEFT)
	comprobar("← baja solo la voz", Configuracion.volumen_voz < 1.0 and otros == [Configuracion.volumen_general, Configuracion.volumen_musica, Configuracion.volumen_efectos], Configuracion.volumen_voz)
	menu.deslizador_voz.value = 100

	print("— Escribir")
	menu.pestanas.current_tab = 1
	var clave: String = Configuracion.CUADROS[7].clave
	var editor: TextEdit = menu.fichas[clave].descripcion
	editor.text = ""
	editor.grab_focus()
	await get_tree().process_frame
	for letra in "kpegfr qzx":
		await escribir(letra)
	comprobar("las letras solo escriben", editor.text == "kpegfr qzx" and menu.abierto() and foco() == editor, editor.text)
	await tecla(KEY_ENTER)
	comprobar("Intro añade una línea", editor.text.ends_with("\n"))
	await tecla(KEY_TAB)
	comprobar("Tab sale del texto", foco() != editor, nombre(foco()))
	menu.fichas[clave].guardar.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Intro guarda y lo indica", "✓" in menu.fichas[clave].guardar.text)
	comprobar("tras guardar el foco sigue en un control utilizable", foco() != null and a_la_vista(foco()), nombre(foco()))
	await tecla(KEY_TAB)
	comprobar("y Tab continúa desde ahí", foco() != null and foco() != menu.pestanas.get_tab_bar(), nombre(foco()))

	print("— Edición de voz")
	menu.fichas[clave].voz.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Intro abre el editor con foco en Grabar", menu.editor_voz.visible and foco() == menu.editor_voz.grabar)
	await recorrer("Editor de voz", menu.ventana)
	menu.editor_voz.grabar.grab_focus()
	await tecla(KEY_ENTER)
	await esperar(0.3)
	comprobar("grabando se indica con texto", "Grabando" in menu.editor_voz.estado.text and menu.editor_voz.grabar.text == "Detener")
	await tecla(KEY_ENTER)
	comprobar("sin señal lo explica y conserva el foco", "No se oyó" in menu.editor_voz.estado.text and foco() == menu.editor_voz.grabar)
	await tecla(KEY_ESCAPE)
	comprobar("Esc vuelve a la ficha del cuadro", menu.abierto() and not menu.editor_voz.visible and foco() == menu.fichas[clave].voz and a_la_vista(foco()), nombre(foco()))
	await tecla(KEY_ESCAPE)
	comprobar("el siguiente Esc cierra Configuración", not menu.abierto())

	print("— Partida y pausa")
	var juego := await abrir_juego(opcion(2, "Abuelita"))
	var pausa: CanvasLayer = juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
	await tecla(KEY_P)
	comprobar("P pausa con foco en Continuar", pausa.en_pausa and foco() == pausa.continuar)
	var reales := []
	for control: Control in [pausa.titulo, pausa.continuar, pausa.aviso]:
		reales.append(snappedf(control.get_theme_font_size("font_size") * get_viewport().get_screen_transform().get_scale().x, 0.1))
	comprobar("la pausa se lee a 14 px reales o más", reales.min() >= 14.0, reales)
	comprobar("la pausa cabe en la ventana", a_la_vista(pausa.titulo) and a_la_vista(pausa.salir))
	await recorrer("Pausa", pausa)
	await tecla(KEY_TAB)
	var boton: Button = pausa.opciones.get_child(1)
	boton.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Configuración sobre la pausa", menu.abierto())
	await tecla(KEY_ESCAPE)
	comprobar("Esc regresa a Configuración en la pausa", pausa.en_pausa and get_tree().paused and foco() == boton, nombre(foco()))
	pausa.salir.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("confirmar empieza en Cancelar", pausa.confirmacion.visible and foco() == pausa.cancelar)
	await recorrer("Confirmación", pausa)
	await tecla(KEY_ESCAPE)
	comprobar("Esc cancela y vuelve a Salir", pausa.opciones.visible and foco() == pausa.salir)
	await tecla(KEY_ESCAPE)
	comprobar("Esc reanuda", not get_tree().paused)

	print("— Observando un cuadro")
	Configuracion.establecer_descripcion(clave, "Texto con acentos: niñez.")
	juego.inspeccion.comenzar(cuadro_de(juego, clave))
	await tecla(KEY_K)
	comprobar("K abre encima del cuadro", menu.abierto() and juego.inspeccion.activo)
	menu.pestanas.current_tab = 1
	editor.grab_focus()
	var giro: Vector2 = juego.inspeccion.inclinacion
	var antes: float = juego.inspeccion.camara.fov
	for letra in "eqzxr":
		await escribir(letra)
	await tecla(KEY_LEFT)
	comprobar("escribir no mueve ni devuelve el cuadro", juego.inspeccion.activo and juego.inspeccion.inclinacion == giro and juego.inspeccion.camara.fov == antes)
	await tecla(KEY_ESCAPE)
	comprobar("primer Esc: solo Configuración", not menu.abierto() and juego.inspeccion.activo)
	await tecla(KEY_ESCAPE)
	comprobar("segundo Esc: devuelve el cuadro sin pausar", not juego.inspeccion.activo and not pausa.en_pausa)

	print("— Ratón")
	await clic(pausa.acceso)
	comprobar("clic en Pausa", pausa.en_pausa)
	await clic(boton)
	comprobar("clic en Configuración", menu.abierto())
	menu.pestanas.current_tab = 1
	await get_tree().process_frame
	await clic(menu.boton_restablecer)
	comprobar("primer clic en Restablecer solo pregunta", menu._preguntando == menu.boton_restablecer and Configuracion.descripcion(clave) != "", menu.boton_restablecer.text)
	menu.pestanas.get_tab_bar().grab_focus()
	comprobar("cambiar de control anula la pregunta", menu._preguntando == null)
	await clic(menu.boton_restablecer)
	await clic(menu.boton_restablecer)
	comprobar("un doble clic no restablece", Configuracion.descripcion(clave) != "")
	await esperar(0.7)
	await clic(menu.boton_restablecer)
	comprobar("confirmar en el mismo sitio restablece", Configuracion.descripcion(clave) == "")
	var cerrar: Button = menu.ventana.find_children("*", "Button", true, false).filter(func(b): return b.text == "Cerrar (Esc)")[0]
	await clic(cerrar)
	comprobar("clic en Cerrar", not menu.abierto() and pausa.en_pausa)
	await clic(pausa.continuar)
	comprobar("clic en Continuar", not get_tree().paused)
	await clic(menu.boton_engranaje)
	comprobar("clic en la ruedita", menu.abierto())
	menu.cerrar()
	terminar()
