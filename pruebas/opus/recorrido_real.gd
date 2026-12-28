extends "res://pruebas/codex/recorrido.gd"
## Recorrido con los eventos REALES del nivel, caminando y pulsando teclas.
## Necesita los eventos de Codex: solo sirve con las dos ramas integradas.
## godot --headless --max-fps 60 --script res://pruebas/opus/recorrido_real.gd -- <Abuelita|Abuelito>

var objetivos
var correctas := 0

func _verificar(nombre: String, valor: bool, detalle: Variant = "") -> void:
	correctas += int(valor)
	fallos += int(not valor)
	print("  ok    " if valor else "  FALLO ", nombre, "  ", detalle)

func _comprobar(condicion: bool, detalle: String) -> void:
	if not condicion:
		_verificar(detalle, false)

func _hecha(id: StringName) -> bool:
	return objetivos._estados[id] == &"completada"

func _foco() -> Control:
	return root.gui_get_focus_owner()

func _intro() -> void:
	for i in 40:
		await physics_frame
	for pulsada in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = KEY_ENTER
		evento.physical_keycode = KEY_ENTER
		evento.pressed = pulsada
		root.push_input(evento, true)
		await process_frame

func _al_nivel() -> void:
	while current_scene == null or not "jugadora" in current_scene:
		await process_frame
	nivel = current_scene
	jugador = nivel.jugadora
	camara = root.get_camera_3d()
	anterior = camara.global_position
	await _esperar(60)

func _recorrer() -> void:
	if not "RecuerdosPruebasOpus" in OS.get_user_data_dir():
		quit(2)
		return
	var argumentos := OS.get_cmdline_user_args()
	var elegido := argumentos[0] if not argumentos.is_empty() else "Abuelita"
	objetivos = root.get_node("Objetivos")
	var configuracion = root.get_node("Configuracion")
	configuracion.establecer_descripcion(configuracion.CUADROS[1].clave, "Texto ficticio")
	change_scene_to_file("res://escenas/seleccion_personaje.tscn")
	await scene_changed
	current_scene.seleccionar(elegido)
	if objetivos.hay_progreso():
		current_scene.boton_nueva.grab_focus()
		await _intro()
		current_scene.ventana.botones.get_child(1).grab_focus()
		await _intro()
	else:
		current_scene.boton_comenzar.grab_focus()
		await _intro()
	_verificar("bienvenida", _foco().text == "Comenzar el recorrido")
	await _intro()
	await _al_nivel()
	_verificar("empieza en entrar en casa", objetivos.actual == &"entrar_casa" and objetivos.personaje_guardado() == elegido)
	await _ir(0, 7.77)
	await _tecla(KEY_H)
	_verificar("H pide ayuda sin mover nada", objetivos.nivel_ayuda == 2)
	await _puerta(1)
	_verificar("la puerta abierta todavía no es entrar", not _hecha(&"entrar_casa"))
	await _ir(0, 4.65)
	_verificar("entrar_casa", _hecha(&"entrar_casa") and objetivos.actual == &"observar_foto")
	await _ir(-3.25, 4.65)
	await _tomar("Recuerdo familiar cuadro 01", "")
	_verificar("observar_foto y escuchar_recuerdo", _hecha(&"observar_foto") and _hecha(&"escuchar_recuerdo"))
	await _ir(0, 4.65)
	await _ir(0, 3.2)
	await _tomar("Osito_Innerscene", "ui_left")
	_verificar("recoger_osito y visitar_patio con él en las manos", _hecha(&"recoger_osito") and _hecha(&"visitar_patio"))
	_verificar("sigue la radio", objetivos.actual == &"escuchar_radio")
	await _ir(0, -3.45)
	await _ir(-2.95, -3.45)
	await _tomar("Regadera", "ui_right")
	_verificar("cuidar_plantas", _hecha(&"cuidar_plantas"))
	await _ir(0, -3.45)
	await _ir(0, -12.12, true)
	await _tecla(KEY_F)
	await _esperar(30)
	_verificar("descansar_banco", _hecha(&"descansar_banco") and jugador.sentada)
	_verificar("falta la radio: todavía no hay final", not objetivos.finalizado)
	await _tecla(KEY_F)
	await _esperar(45)
	await _ir(0, 2.65, true)
	await _ir(2.6, 2.65)
	var radio: Node3D = nivel.get_node("Objetos/Recuerdos/Radio antigua")
	for i in nivel._objetivos_cercanos().size():
		if nivel.objetivo_visible and nivel.objetivo_visible.get_parent() == radio:
			break
		await _tecla(KEY_TAB)
	await _tecla(KEY_E)
	_verificar("escuchar_radio", _hecha(&"escuchar_radio") and objetivos.finalizado)
	var pausa = nivel.get_children().filter(func(h): return "en_pausa" in h)[0]
	for i in 420:
		await physics_frame
	_verificar("la vista final aparece sola", pausa.objetivo.ventana.abierta() and paused and _foco().text == "Seguir explorando")
	await _intro()
	await _esperar(30)
	_verificar("se sigue explorando", not paused and nivel == current_scene)
	await _ir(0, 2.65)
	var posicion: Vector3 = jugador.global_position
	await _tecla(KEY_P)
	pausa.volver.grab_focus()
	await _intro()
	pausa.confirmar.grab_focus()
	await _intro()
	for i in 30:
		await physics_frame
	_verificar("el inicio ofrece continuar", "Continuar" in current_scene.boton_comenzar.text and current_scene.elegido == elegido)
	var con_nivel: bool = not objetivos.datos_nivel().is_empty()
	current_scene.boton_comenzar.grab_focus()
	await _intro()
	await _al_nivel()
	_verificar("continuar conserva todo sin repetir el final", objetivos.finalizado and objetivos._estados.values().count(&"completada") == 8 and not paused)
	print("    datos del nivel guardados: ", con_nivel, " · posición recuperada: ", jugador.global_position.distance_to(posicion) < 0.3)
	print("RESULTADO %d correctas, %d fallos" % [correctas, fallos])
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
