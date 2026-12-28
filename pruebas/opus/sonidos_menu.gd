extends "res://pruebas/opus/prueba.gd"
## Cuenta los tonos que llegan a oírse por cada acción del menú.
## Sin ventana, Godot mezcla en bloques de unos 90 ms: un tono de 60 ms puede
## empezar y terminar entre dos fotogramas. Esos se cuentan al terminar.

var tonos := PackedStringArray()
var anterior := 0.0
var clip: AudioStream
var contado := false

func _process(_delta: float) -> void:
	var efecto: AudioStreamPlayer = MenuConfiguracion.efecto
	var posicion := efecto.get_playback_position() if efecto.playing else -1.0
	if efecto.playing and (efecto.stream != clip or posicion < anterior or anterior < 0.0):
		_contar()
		contado = true
	clip = efecto.stream if efecto.playing else null
	anterior = posicion

func _contar() -> void:
	tonos.append(MenuConfiguracion.efecto.stream.resource_path.get_file().get_basename())

func _al_terminar() -> void:
	if not contado:
		_contar()
	contado = false

func accion(nombre: String, esperado: Array, hacer: Callable) -> void:
	await esperar(0.35)
	tonos.clear()
	await hacer.call()
	await esperar(0.3)
	comprobar(nombre, Array(tonos) == esperado, "%s (esperado %s)" % [tonos, esperado])

func clic(control: Control) -> void:
	for pulsado in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = get_viewport().get_screen_transform() * control.get_global_rect().get_center()
		evento.global_position = evento.position
		evento.pressed = pulsado
		Input.parse_input_event(evento)
		await esperar(0.08)

func probar() -> void:
	var menu := MenuConfiguracion
	menu.efecto.finished.connect(_al_terminar)
	var clave: String = Configuracion.CUADROS[0].clave
	Voz.eliminar(clave)
	await accion("abrir la pantalla inicial no suena", [], func():
		get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await get_tree().scene_changed)
	await accion("una pulsación de Tab, un tono de foco", ["foco"], func(): await tecla(KEY_TAB))
	await accion("K abre", ["confirmar"], func(): await tecla(KEY_K))
	await accion("Esc cierra", ["confirmar"], func(): await tecla(KEY_ESCAPE))
	await tecla(KEY_K)
	await accion("clic en una casilla", ["confirmar"], func(): await clic(menu.casilla_silencio))
	menu.casilla_silencio.button_pressed = false
	await accion("flecha en las pestañas", ["foco"], func():
		menu.pestanas.get_tab_bar().grab_focus()
		await esperar(0.2)
		tonos.clear()
		await tecla(KEY_RIGHT))
	await accion("mantener Tab pulsado no repite el tono", ["foco"], func():
		for i in 12:
			var evento := InputEventKey.new()
			evento.keycode = KEY_TAB
			evento.physical_keycode = KEY_TAB
			evento.pressed = true
			evento.echo = i > 0
			Input.parse_input_event(evento)
			await esperar(0.05)
		var fin := InputEventKey.new()
		fin.keycode = KEY_TAB
		fin.physical_keycode = KEY_TAB
		Input.parse_input_event(fin))
	await accion("clic en Grabar voz", ["confirmar"], func(): await clic_a_la_vista(menu.fichas[clave].voz))
	await accion("cancelar la voz", ["confirmar"], func(): await clic(menu.editor_voz.volver))
	menu._abrir_voz(clave, "Portarretrato familiar")
	menu.editor_voz.toma = tono(1.0)
	menu.editor_voz._actualizar()
	await accion("guardar la voz", ["guardar"], func(): await clic(menu.editor_voz.guardar))
	comprobar("guardar la voz se confirma por escrito", menu.aviso.visible and "guardada" in menu.aviso.text.to_lower(), menu.aviso.text)
	menu._abrir_voz(clave, "Portarretrato familiar")
	menu.editor_voz.borrar.pressed.emit()
	await esperar(0.7)
	await accion("borrar la voz", ["confirmar"], func(): await clic(menu.editor_voz.borrar))
	comprobar("borrar la voz se confirma por escrito", menu.aviso.visible and "borrada" in menu.aviso.text.to_lower(), menu.aviso.text)
	menu.cerrar()
	var juego := await abrir_juego()
	var pausa: CanvasLayer = juego.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]
	await accion("P pausa", ["confirmar"], func(): await tecla(KEY_P))
	await accion("clic en Salir", ["confirmar"], func(): await clic(pausa.salir))
	await accion("clic en Cancelar", ["confirmar"], func(): await clic(pausa.cancelar))
	await accion("clic en Continuar", ["confirmar"], func(): await clic(pausa.continuar))
	terminar()

func clic_a_la_vista(control: Control) -> void:
	var padre := control.get_parent()
	while not padre is ScrollContainer:
		padre = padre.get_parent()
	(padre as ScrollContainer).ensure_control_visible(control)
	await esperar(0.1)
	await clic(control)
