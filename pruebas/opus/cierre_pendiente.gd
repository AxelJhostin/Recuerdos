extends "res://pruebas/opus/simultaneas.gd"
## Cerrar el juego con una grabación o un texto sin guardar.
## Opciones: preguntar <ancho>x<alto>|max [captura.png, con ventana] · guardar · descartar · en_curso · texto ·
## texto_menu · externo (espera a que otro proceso ordene cerrar).
## leer <segundos de voz, 0 si no hay> <texto> comprueba el arranque siguiente.
## Los casos que cierran terminan con «CERRADO» y código 0.

var editor: Node
var clave: String

func pedir_x(veces := 1) -> void:
	for i in veces:
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		get_tree().root.close_requested.emit()
	await get_tree().process_frame

func clic(control: Control) -> void:
	raton(control, true)
	raton(control, false)
	await get_tree().process_frame
	await get_tree().process_frame

## Deja una toma sin guardar en el editor, sobre una voz ya guardada.
func preparar_toma() -> void:
	Voz.guardar_toma(clave, tono(0.6, 300.0))
	menu.abrir(1)
	menu._abrir_voz(clave, "Recuerdo familiar 1")
	editor.toma = tono(1.4, 500.0)
	editor._mostrar_situacion()
	editor._actualizar()

func abierta() -> bool:
	return editor.visible and editor.toma != null and not Configuracion._cerrando

func probar() -> void:
	menu = MenuConfiguracion
	editor = menu.editor_voz
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	clave = claves[1]
	var caso := opcion(1)
	tree_exiting.connect(func(): print("CERRADO ", caso))
	if caso == "leer":
		var voz: AudioStreamWAV = Voz.cargar(clave)
		var segundos := voz.get_length() if voz else 0.0
		comprobar("voz guardada: %s s" % opcion(2), absf(segundos - float(opcion(2))) < 0.01, segundos)
		comprobar("texto guardado", Configuracion.descripcion(claves[0]) == opcion(3), Configuracion.descripcion(claves[0]))
		terminar()
		return
	await abrir_juego()
	match caso:
		"preguntar": await preguntar()
		"guardar", "descartar": await responder(caso)
		"en_curso": await en_curso()
		"texto": await texto()
		"texto_menu": await texto_menu()
		"externo": await externo()

func preguntar() -> void:
	Configuracion.establecer_silencio(true)
	if opcion(2) == "max":
		get_window().mode = Window.MODE_MAXIMIZED
	else:
		var tamano := opcion(2, "800x450").split("x")
		get_window().size = Vector2i(int(tamano[0]), int(tamano[1]))
	await esperar(0.8)
	print("VENTANA ", get_window().size)
	preparar_toma()
	var anterior := huella(Voz.ruta(clave))
	await pedir_x()
	comprobar("la X no cierra con una grabación sin guardar", abierta())
	if Configuracion._cerrando:
		resumen()
		return
	var botones: Array = editor.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree())
	comprobar("quedan tres respuestas", botones == [editor.seguir, editor.guardar, editor.descartar], botones.map(func(b): return b.text))
	comprobar("las respuestas caben en la ventana", botones.all(func(b): return get_viewport().get_visible_rect().encloses(b.get_global_rect())))
	comprobar("el foco empieza en Seguir aquí", foco() == editor.seguir)
	if not opcion(3).is_empty():
		await esperar(0.2)
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png(opcion(3))
		# Guardar la captura tarda más que la espera de seguridad: se pregunta de nuevo.
		print("CAPTURA %d ms después de preguntar" % (Time.get_ticks_msec() - editor._pregunta_en))
		await tecla(KEY_ESCAPE)
		await pedir_x()
	comprobar("la pregunta habla de cerrar el juego", "Cerrar el juego" in editor.estado.text, editor.estado.text)
	await pedir_x(6)
	comprobar("insistir con la X mantiene una sola pregunta", abierta() and editor.confirmar_descarte and foco() == editor.seguir)
	editor.descartar.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Intro inmediato no descarta", abierta())
	editor.guardar.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Intro inmediato no guarda", abierta() and huella(Voz.ruta(clave)) == anterior)
	editor.seguir.grab_focus()
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("Seguir aquí cancela el cierre", abierta() and not editor.confirmar_descarte and editor.volver.visible and foco() == editor.escuchar)
	evento(KEY_ENTER)
	for i in 30:
		evento(KEY_ENTER, true, true)
		await esperar(0.04)
	evento(KEY_ENTER, false)
	await get_tree().process_frame
	comprobar("mantener Intro conserva la grabación", abierta() and not editor.grabando)
	await pedir_x()
	await tecla(KEY_ESCAPE)
	comprobar("Esc también cancela el cierre", abierta() and not editor.confirmar_descarte)
	await pedir_x()
	await tecla(KEY_K)
	comprobar("K no hace nada durante la pregunta", abierta() and editor.confirmar_descarte)
	var vistos := []
	for i in 6:
		if foco() not in vistos:
			vistos.append(foco())
		await tecla(KEY_TAB)
	comprobar("Tab recorre las tres respuestas", botones.all(func(b): return b in vistos), vistos.size())
	await clic(editor.seguir)
	comprobar("clic en Seguir aquí", abierta() and not editor.confirmar_descarte)
	await clic(editor.volver)
	comprobar("Volver pregunta sin hablar de cerrar", abierta() and editor.confirmar_descarte and not editor.cerrar_despues and "Salir sin" in editor.estado.text, editor.estado.text)
	await pedir_x()
	comprobar("la X durante esa pregunta pasa a la de cerrar", abierta() and editor.cerrar_despues and editor.guardar.text == "Guardar y cerrar", editor.guardar.text)
	var bloqueo := ProjectSettings.globalize_path(Voz.ruta(clave)) + ".tmp.wav"
	DirAccess.make_dir_absolute(bloqueo)
	await esperar(0.7)
	await clic(editor.guardar)
	comprobar("si falla el guardado no cierra, avisa y conserva ambas voces", abierta() and "No se pudo guardar" in editor.estado.text and huella(Voz.ruta(clave)) == anterior and editor.seguir.visible, editor.estado.text)
	DirAccess.remove_absolute(bloqueo)
	await clic(editor.seguir)
	await clic(editor.volver)
	await esperar(0.7)
	await clic(editor.descartar)
	comprobar("salir sin guardar vuelve a los cuadros y no cierra", menu.abierto() and not editor.visible and not Configuracion._cerrando and huella(Voz.ruta(clave)) == anterior and foco() == menu.fichas[clave].voz)
	menu._abrir_voz(clave, "Recuerdo familiar 1")
	comprobar("al volver a entrar no queda la pregunta", not editor.confirmar_descarte and editor.toma == null and editor.volver.visible and not editor.seguir.visible)
	resumen()
	await pedir_x(3)
	comprobar("sin grabación pendiente la X cierra", Configuracion._cerrando)

func responder(caso: String) -> void:
	preparar_toma()
	menu.fichas[claves[0]].descripcion.text = "Texto a medias"
	menu.fichas[claves[0]].descripcion.text_changed.emit()
	await pedir_x(2)
	await esperar(0.7)
	var boton: Button = editor.guardar if caso == "guardar" else editor.descartar
	boton.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("%s cierra el juego" % caso, Configuracion._cerrando)
	resumen()
	await pedir_x(2)

func en_curso() -> void:
	Voz.guardar_toma(clave, tono(0.6, 300.0))
	menu.abrir(1)
	menu._abrir_voz(clave, "Recuerdo familiar 1")
	editor.grabar.pressed.emit()
	var falso := AudioStreamPlayer.new()
	falso.stream = tono(3.0)
	falso.bus = Voz.BUS
	add_child(falso)
	falso.play()
	await esperar(1.0)
	await pedir_x()
	comprobar("una grabación en curso se detiene y se pregunta", abierta() and not editor.grabando and editor.cerrar_despues and AudioServer.get_bus_index(Voz.BUS) == -1, editor.estado.text)
	await esperar(0.7)
	await clic(editor.descartar)
	comprobar("cerrar sin guardar", Configuracion._cerrando and is_equal_approx(Voz.cargar(clave).get_length(), 0.6))
	resumen()

## Texto que no se puede guardar, con Configuración ya cerrada.
func texto() -> void:
	DirAccess.make_dir_recursive_absolute("user://configuracion.cfg.tmp")
	menu.abrir(1)
	menu.fichas[claves[0]].descripcion.text = "Texto a medias"
	menu.fichas[claves[0]].descripcion.text_changed.emit()
	menu.cerrar()
	menu.cerrar()
	comprobar("Configuración queda cerrada con el texto pendiente", not menu.abierto() and menu.fichas[claves[0]].pendiente)
	await pedir_x(3)
	comprobar("varias X seguidas avisan una vez y no cierran", not Configuracion._cerrando and menu.abierto() and "se perderá" in menu.aviso.text, menu.aviso.text)
	await tecla(KEY_ESCAPE)
	DirAccess.remove_absolute("user://configuracion.cfg.tmp")
	await tecla(KEY_ESCAPE)
	comprobar("se puede seguir jugando", not menu.abierto() and not get_tree().paused)
	resumen()
	await pedir_x()

func texto_menu() -> void:
	DirAccess.make_dir_recursive_absolute("user://configuracion.cfg.tmp")
	menu.abrir(1)
	menu.fichas[claves[0]].descripcion.text = "Texto a medias"
	menu.fichas[claves[0]].descripcion.text_changed.emit()
	menu.cerrar()
	menu.cerrar()
	var pausa := pausa_de(get_tree().current_scene)
	await tecla(KEY_P)
	pausa.salir.grab_focus()
	await tecla(KEY_ENTER)
	pausa.confirmar.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("«Salir del juego» también avisa", not Configuracion._cerrando and menu.abierto() and menu.aviso.visible, menu.aviso.text)
	await tecla(KEY_ESCAPE)
	await tecla(KEY_ESCAPE)
	comprobar("Esc regresa a la confirmación con foco", not menu.abierto() and pausa.fondo.visible and pausa.confirmacion.visible and foco() == pausa.confirmar, foco())
	await esperar(0.7)
	await tecla(KEY_ENTER)
	comprobar("la segunda vez cierra", Configuracion._cerrando)
	DirAccess.remove_absolute("user://configuracion.cfg.tmp")
	resumen()

func externo() -> void:
	Configuracion.establecer_silencio(true)
	preparar_toma()
	print("ESPERANDO CIERRE EXTERNO")
	var limite := Time.get_ticks_msec() + 15000
	while not editor.confirmar_descarte and Time.get_ticks_msec() < limite:
		await get_tree().process_frame
	comprobar("la orden del sistema pregunta y no cierra", abierta() and editor.cerrar_despues, editor.estado.text)
	await esperar(0.7)
	await clic(editor.guardar)
	comprobar("guardar y cerrar", Configuracion._cerrando)
	resumen()
