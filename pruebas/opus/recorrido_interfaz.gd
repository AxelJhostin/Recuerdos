extends "res://pruebas/opus/pantallas.gd"
## Interfaz completa del recorrido, con teclado y ratón y eventos SIMULADOS.
## Opciones: tamaño (o max), normal|grande, carpeta de capturas, personaje.

const Simulados := preload("res://pruebas/opus/eventos_simulados.gd")
const Progreso := preload("res://scripts/progreso/gestor_progreso.gd")
const INICIO := "res://escenas/seleccion_personaje.tscn"
const PISTA := 0.45

func foco() -> Control:
	return get_viewport().gui_get_focus_owner()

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

func pausa_de(juego: Node) -> CanvasLayer:
	return juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]

func ir_al_inicio() -> Node:
	get_tree().change_scene_to_file(INICIO)
	await get_tree().scene_changed
	await esperar(0.3)
	return get_tree().current_scene

func boton_de(raiz: Node, frase: String) -> Button:
	for boton in raiz.find_children("*", "Button", true, false):
		if boton.text == frase and boton.is_visible_in_tree():
			return boton
	return null

func sin_tapar(nombre: String, panel: Control, otros: Array) -> void:
	var tapados := otros.filter(func(o): return o.is_visible_in_tree() and panel.is_visible_in_tree() and panel.get_global_rect().intersects(o.get_global_rect()))
	comprobar("%s %s" % [prefijo, nombre], tapados.is_empty(), tapados.map(func(o): return [o.name, o.get_global_rect()]))

func probar() -> void:
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	var elegido := opcion(4, "Abuelita")
	Configuracion.establecer_silencio(true)
	Configuracion.establecer_controles_grandes(opcion(2) == "grande")
	Configuracion.establecer_descripcion(claves[1], "Texto ficticio para la prueba.")
	prefijo = "%s_%s" % [opcion(1, "800x450"), opcion(2, "normal")]
	if opcion(1) == "max":
		get_window().mode = Window.MODE_MAXIMIZED
	else:
		var partes := opcion(1, "800x450").split("x")
		get_window().size = Vector2i(int(partes[0]), int(partes[1]))
	await esperar(0.6)
	for ruta in [Progreso.ARCHIVO, Progreso.COPIA]:
		DirAccess.remove_absolute(ruta)
	Objetivos._guardado = false

	print("— Inicio sin progreso")
	var inicio := await ir_al_inicio()
	inicio.seleccionar(elegido)
	comprobar("ofrece Comenzar y no Nueva partida", "Comenzar" in inicio.boton_comenzar.text and not inicio.boton_nueva.visible)
	await revisar("r1_inicio_sin_progreso", inicio.get_node("Interfaz"))
	(inicio.botones[elegido] as Button).grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Intro abre la bienvenida con el foco en comenzar", inicio.ventana.abierta() and foco() != null and foco().text == "Comenzar el recorrido", foco())
	await tecla(KEY_ENTER)
	comprobar("una segunda pulsación inmediata no la salta", get_tree().current_scene == inicio and inicio.ventana.abierta())
	await revisar("r2_bienvenida", inicio.ventana)
	var vistos := {}
	for i in 5:
		vistos[foco()] = true
		await tecla(KEY_TAB)
	comprobar("Tab se queda dentro de la ventana", vistos.size() == 2 and vistos.keys().all(func(c): return inicio.ventana.is_ancestor_of(c)))
	await esperar(PISTA)
	await tecla(KEY_ESCAPE)
	comprobar("Esc vuelve a la selección sin empezar", not inicio.ventana.abierta() and not Objetivos.hay_progreso() and foco() == inicio.botones[elegido])
	await clic(inicio.boton_comenzar)
	await esperar(PISTA)
	await clic(boton_de(inicio.ventana, "Comenzar el recorrido"))
	await esperar(0.6)

	print("— Durante el juego")
	var juego := get_tree().current_scene
	comprobar("entra al nivel con el personaje elegido", juego.scene_file_path == JUEGO and Partida.personaje == elegido and Objetivos.activo)
	var pausa := pausa_de(juego)
	var panel: CanvasLayer = pausa.objetivo
	comprobar("aparece la primera sugerencia", panel.panel.visible and panel.texto.text == Objetivos.obtener_actividad_actual().mensaje, panel.texto.text)
	await esperar(0.5)
	await revisar("r3_sugerencia", panel)
	sin_tapar("la sugerencia no tapa la guía, la pausa ni la ruedita", panel.panel, [juego.guia.panel, pausa.acceso, MenuConfiguracion.boton_engranaje])
	var camara := get_viewport().get_camera_3d()
	var cabeza: Vector2 = camara.unproject_position(juego.jugadora.global_position + Vector3.UP * 1.6)
	var pies: Vector2 = camara.unproject_position(juego.jugadora.global_position)
	var cuerpo := Rect2(cabeza, Vector2.ZERO).expand(pies).grow((pies.y - cabeza.y) * 0.2)
	comprobar("%s no tapa al personaje" % prefijo, not panel.panel.get_global_rect().intersects(cuerpo), [panel.panel.get_global_rect(), cuerpo])
	var posicion: Vector3 = juego.jugadora.global_position
	await tecla(KEY_H)
	comprobar("H muestra dónde", Objetivos.nivel_ayuda == 2 and panel.texto.text == Objetivos.obtener_actividad_actual().mensaje, panel.texto.text)
	await clic(panel.ayuda)
	comprobar("el botón muestra cómo", Objetivos.nivel_ayuda == 3)
	await esperar(0.5)
	await revisar("r4_ayuda", panel)
	sin_tapar("la ayuda más larga no tapa nada", panel.panel, [juego.guia.panel, pausa.acceso])
	comprobar("pedir ayuda no mueve al personaje ni toma el foco", juego.jugadora.global_position.distance_to(posicion) < 0.01 and foco() == null)

	Simulados.hacer(get_tree(), &"entrar_casa")
	await esperar(0.5)
	comprobar("reconoce la acción", panel.texto.text == Objetivos.reconocimiento(&"entrar_casa") and not panel.fila.visible, panel.texto.text)
	await foto("r5_reconocimiento")
	await esperar(4.6)
	comprobar("y pasa a la siguiente sugerencia", panel.texto.text == Objetivos.obtener_actividad_actual().mensaje and Objetivos.actual == &"observar_foto", panel.texto.text)

	print("— Al observar un cuadro")
	Simulados.hacer(get_tree(), &"observar_foto")
	juego.inspeccion.comenzar(cuadro_de(juego, claves[1]))
	await esperar(0.2)
	comprobar("el panel se oculta", not panel.panel.visible)
	comprobar("abrir el texto reconoce «escuchar un recuerdo» (evento propio, real)", Objetivos.obtener_actividades()[2].estado == &"completada")
	await tecla(KEY_H)
	comprobar("H no hace nada mientras se observa", Objetivos.nivel_ayuda == 1)
	await foto("r6_inspeccion")
	await esperar(1.0)
	juego.inspeccion.terminar()
	await esperar(0.3)
	comprobar("al volver hay un solo mensaje para las dos", panel.texto.text == panel.Mensajes.VARIAS, panel.texto.text)

	print("— Actividades en la pausa")
	await tecla(KEY_P)
	comprobar("la pausa oculta el panel", not panel.panel.visible)
	await revisar("r7_pausa", pausa)
	pausa.ver_actividades.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("la lista enfoca la ayuda de la actual", pausa.actividades.visible and foco().text == "Necesito ayuda")
	await revisar("r8_actividades", pausa)
	pausa.actividades.abrir()
	await tecla(KEY_ENTER)
	comprobar("consultar ayuda", Objetivos.nivel_ayuda == 2 and foco().text == "Necesito ayuda")
	await tecla(KEY_ENTER)
	comprobar("con toda la ayuda a la vista queda un foco útil", Objetivos.nivel_ayuda == 3 and foco().text == "Dejar para otro momento", foco())
	var antes := Objetivos.actual
	await tecla(KEY_ENTER)
	comprobar("omitir la actual", Objetivos.actual != antes and Objetivos._estados[antes] == &"omitida")
	var retomar := boton_de(pausa.actividades, "Retomar")
	await foto("r9_omitida")
	retomar.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("retomar la omitida", Objetivos.actual == antes)
	var visitados := {}
	for i in 40:
		visitados[foco()] = true
		await tecla(KEY_TAB)
		if foco() in visitados:
			break
	comprobar("Tab recorre la lista sin salir", visitados.size() >= 8 and visitados.keys().all(func(c): return c != null and pausa.is_ancestor_of(c)), visitados.size())
	boton_de(pausa.actividades, "Explorar libremente").grab_focus()
	await tecla(KEY_ENTER)
	comprobar("pasar a exploración libre", Objetivos.modalidad == &"libre" and foco().text == "Volver a las sugerencias", foco())
	await esperar(0.1)
	await foto("r10_lista_libre")
	await tecla(KEY_ESCAPE)
	comprobar("Esc vuelve a la pausa", pausa.opciones.visible and foco() == pausa.ver_actividades and get_tree().paused)
	await tecla(KEY_ESCAPE)
	await esperar(0.2)
	comprobar("en libre solo queda la ayuda", panel.panel.visible and not panel.texto.is_visible_in_tree() and panel.ayuda.is_visible_in_tree())
	await foto("r11_libre")
	Simulados.hacer(get_tree(), &"escuchar_radio")
	await esperar(0.2)
	comprobar("en libre se guarda sin mensajes", Objetivos._estados[&"escuchar_radio"] == &"completada" and not panel.texto.is_visible_in_tree())
	await tecla(KEY_H)
	comprobar("H explica cómo volver", panel.texto.text == panel.Mensajes.AYUDA_LIBRE)
	await revisar("r12_ayuda_libre", panel)
	sin_tapar("la ayuda en libre no tapa nada", panel.panel, [juego.guia.panel, pausa.acceso])
	await clic(panel.actividades)
	comprobar("el botón abre la lista directamente", pausa.actividades.visible and get_tree().paused)
	await clic(foco())
	await tecla(KEY_ESCAPE)
	comprobar("al cerrarla se vuelve al juego", not get_tree().paused and Objetivos.modalidad == &"acompanado")

	print("— Configuración encima")
	await tecla(KEY_K)
	comprobar("Configuración oculta el panel", MenuConfiguracion.abierto() and not panel.panel.visible)
	await tecla(KEY_H)
	await tecla(KEY_ESCAPE)
	comprobar("y no pide ayuda", Objetivos.nivel_ayuda == 1)

	print("— Volver al inicio y continuar")
	await tecla(KEY_P)
	pausa.volver.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("avisa de que queda guardado", "guardado" in pausa.aviso.text)
	await revisar("r13_volver", pausa)
	pausa.confirmar.grab_focus()
	await tecla(KEY_ENTER)
	await esperar(0.5)
	inicio = get_tree().current_scene
	comprobar("el inicio ofrece Continuar y Nueva partida", inicio.scene_file_path == INICIO and "Continuar" in inicio.boton_comenzar.text and inicio.boton_nueva.visible and inicio.elegido == elegido and not Objetivos.activo)
	await revisar("r14_inicio_con_progreso", inicio.get_node("Interfaz"))
	vistos = {}
	for i in 12:
		if foco() in vistos:
			break
		vistos[foco()] = true
		await tecla(KEY_TAB)
	comprobar("Tab alcanza los cinco botones", inicio._orden().size() == 5 and inicio._orden().all(func(b): return b in vistos), vistos.size())
	inicio.boton_nueva.grab_focus()
	var guardado := FileAccess.get_file_as_string(Progreso.ARCHIVO)
	await tecla(KEY_ENTER)
	comprobar("Nueva partida pregunta con el foco en conservar", foco().text == "Seguir con mi recorrido")
	await revisar("r15_nueva_partida", inicio.ventana)
	await esperar(PISTA)
	await tecla(KEY_ENTER)
	comprobar("conservar no cambia nada", not inicio.ventana.abierta() and foco() == inicio.boton_nueva and FileAccess.get_file_as_string(Progreso.ARCHIVO) == guardado)
	await tecla(KEY_ENTER)
	await esperar(PISTA)
	await clic(boton_de(inicio.ventana, "Comenzar de nuevo"))
	comprobar("comenzar de nuevo muestra la bienvenida y aún no borra", boton_de(inicio.ventana, "Explorar libremente") != null and FileAccess.get_file_as_string(Progreso.ARCHIVO) == guardado)
	await esperar(PISTA)
	await tecla(KEY_ESCAPE)
	var otro := "Abuelito" if elegido == "Abuelita" else "Abuelita"
	inicio.seleccionar(otro)
	await clic(inicio.boton_comenzar)
	await esperar(0.6)
	juego = get_tree().current_scene
	comprobar("continuar con el otro personaje conserva el recorrido, sin bienvenida", juego.scene_file_path == JUEGO and Partida.personaje == otro and Objetivos._estados[&"escuchar_radio"] == &"completada" and Objetivos.personaje_guardado() == otro)

	print("— Final")
	pausa = pausa_de(juego)
	panel = pausa.objetivo
	for id in Simulados.POR_ACTIVIDAD:
		if id != &"observar_foto":
			Simulados.hacer(get_tree(), id)
	juego.inspeccion.comenzar(cuadro_de(juego, claves[1]))
	await esperar(0.5)
	comprobar("no interrumpe la inspección", not panel.ventana.abierta() and juego.inspeccion.activo)
	juego.inspeccion.terminar()
	await esperar(5.2)
	comprobar("aparece después, con el foco en seguir", panel.ventana.abierta() and get_tree().paused and foco().text == "Seguir explorando", foco())
	await revisar("r16_final", panel.ventana)
	await tecla(KEY_P)
	comprobar("P no abre la pausa encima", not pausa.en_pausa)
	await esperar(PISTA)
	await tecla(KEY_ESCAPE)
	await esperar(0.5)
	comprobar("Esc sigue explorando", not panel.ventana.abierta() and not get_tree().paused and pausa.acceso.visible and MenuConfiguracion.boton_engranaje.visible)
	Simulados.hacer(get_tree(), &"escuchar_radio")
	await esperar(5.0)
	comprobar("no se repite", not panel.ventana.abierta())
	await foto("r17_tras_el_final")
	await clic(panel.ayuda)
	comprobar("la ayuda tras el final", panel.texto.text == panel.Mensajes.AYUDA_FINAL)
	pausa.abrir_actividades(true)
	await esperar(0.1)
	boton_de(pausa.actividades, "Terminar el recorrido").grab_focus()
	await get_tree().process_frame
	await clic(foco())
	await esperar(0.3)
	comprobar("se puede pedir el final desde la lista", panel.ventana.abierta())
	await esperar(PISTA)
	await clic(boton_de(panel.ventana, "Comenzar otro recorrido"))
	comprobar("otro recorrido también pregunta", foco().text == "Seguir con mi recorrido")
	await esperar(PISTA)
	await clic(boton_de(panel.ventana, "Comenzar de nuevo"))
	await esperar(0.6)
	comprobar("y empieza limpio en el nivel", get_tree().current_scene != juego and get_tree().current_scene.scene_file_path == JUEGO and Objetivos.actual == &"entrar_casa" and not get_tree().paused and not Objetivos.finalizado)
	print("    texto más pequeño: %.1f px" % menor)
	terminar()
