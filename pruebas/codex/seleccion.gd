extends SceneTree
## Prueba aislada con datos de demostración y la escena importada.
## godot --headless --max-fps 60 --script res://pruebas/codex/seleccion.gd

var nivel
var jugador
var fallos := 0

func _initialize() -> void:
	_probar.call_deferred()

func _verificar(ok: bool, detalle: String) -> void:
	if not ok:
		fallos += 1
		push_error(detalle)

func _esperar(pasos: int) -> void:
	for i in pasos:
		await physics_frame

func _tecla(codigo: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.physical_keycode = codigo
	evento.pressed = true
	root.push_input(evento, true)
	evento.pressed = false
	root.push_input(evento, true)
	await _esperar(3)
	if codigo == KEY_G:
		var puerta = nivel.get_node("CasaYPatio/Fachada")
		for i in 240:
			if not jugador.usando_puerta and puerta.progreso == (1.0 if puerta.abierta else 0.0):
				break
			await _esperar(1)
	if codigo in [KEY_E, KEY_Q, KEY_F] and is_instance_valid(nivel):
		await _esperar_gesto()

func _situar(punto: Vector3, giro: float) -> void:
	jugador.global_position = punto
	jugador.personaje.rotation.y = giro
	await _esperar(16)

func _mesa(punto: Vector3, giro: float, esperados: Array) -> void:
	await _situar(punto, giro)
	var opciones: Array = nivel._objetivos_cercanos()
	var vistos := []
	for i in opciones.size():
		await _tecla(KEY_TAB)
		# Dar tiempo al refresco automático de la guía.
		await _esperar(14)
		if not nivel.objetivo_visible:
			_verificar(false, "Se perdió el objetivo")
			return
		var objeto: Node3D = nivel.objetivo_visible.get_parent()
		_verificar(objeto not in vistos, "Tab repite " + objeto.name)
		var aviso: String = objeto.texto_uso() if objeto.has_method("texto_uso") else str(objeto.name)
		aviso = root.get_node("Configuracion").OBJETOS.get(objeto.scene_file_path, aviso)
		for ficha in root.get_node("Configuracion").CUADROS:
			if ficha.clave == objeto.scene_file_path:
				aviso = "E para observar: " + ficha.nombre
		_verificar(nivel.indicacion.text.contains(aviso), "Aviso incorrecto " + objeto.name)
		_verificar(not nivel.superposiciones.is_empty(), "Falta el brillo " + objeto.name)
		for malla in nivel.superposiciones:
			_verificar(objeto.is_ancestor_of(malla) and malla.material_overlay == nivel.contorno,
					"Brillo incorrecto " + objeto.name)
		vistos.append(objeto)
	print("Objetivos ", vistos.map(func(o): return o.name))
	for nombre in esperados:
		var objeto := nivel.find_child(nombre, true, false) as Node3D
		if objeto not in vistos:
			_verificar(false, "No se pudo elegir " + nombre)
			continue
		for i in opciones.size():
			if nivel.objetivo_visible == nivel._area_de(objeto):
				break
			await _tecla(KEY_TAB)
		var original := objeto.global_transform
		await _tecla(KEY_E)
		_verificar(nivel.objeto_en_manos == objeto and nivel.superposiciones.is_empty(),
				"E no recogió el objeto señalado " + nombre)
		await _colocar(objeto, original)
		await _situar(punto, giro)

func _colocar(objeto: Node3D, original: Transform3D) -> void:
	await _situar(Vector3(0, 0.05, -8), PI)
	await _tecla(KEY_Q)
	_verificar(not nivel.objeto_en_manos and not nivel.indicacion.text.contains("Llevas"),
			"El objeto o el aviso siguen activos " + objeto.name)
	_verificar(objeto.global_basis.is_equal_approx(original.basis), "Orientación alterada " + objeto.name)
	objeto.global_transform = original

var error_apoyo := 0.0

func _medir_apoyo() -> void:
	var pose = jugador.pose_transporte
	if not pose.dos_manos or jugador.gesticulando or not nivel.objeto_en_manos:
		return
	# Medir ambas palmas en el mismo fotograma, antes de RemoteTransform3D.
	var s: Skeleton3D = pose.get_skeleton()
	var izquierda: Vector3 = s.global_transform * s.get_bone_global_pose(pose.huesos.LeftHand) * pose.apoyo_izquierdo.origin
	var derecha: Vector3 = s.global_transform * s.get_bone_global_pose(pose.huesos.RightHand) * pose.palma
	var objetivo: Vector3 = derecha + nivel.objeto_en_manos.global_basis * pose.separacion
	error_apoyo = maxf(error_apoyo, izquierda.distance_to(objetivo))

func _transporte() -> void:
	jugador.pose_transporte.get_skeleton().skeleton_updated.connect(_medir_apoyo)
	var total := 0
	for objeto: Node3D in get_nodes_in_group("objetos_transportables"):
		var original := objeto.global_transform
		objeto.global_position = Vector3(0, 0.55, -8.85)
		await _situar(Vector3(0, 0.05, -8), PI)
		nivel._recoger_objeto(nivel._area_de(objeto))
		await _esperar_gesto()
		error_apoyo = 0.0
		var acciones := ["ui_up", "correr", "ui_left"]
		for accion in acciones:
			Input.action_press(accion)
		await _esperar(18)
		_verificar(error_apoyo < 0.01, "Apoyo izquierdo %s: %.3f m" % [objeto.name, error_apoyo])
		for accion in acciones:
			Input.action_release(accion)
		_verificar(nivel.objeto_en_manos == objeto and jugador.pose_transporte.active,
				"Agarre fallido " + objeto.name)
		var contacto := objeto.get_node_or_null("ContactoMano") as Marker3D
		if contacto:
			_verificar(contacto.global_position.distance_to(jugador.punto_agarre.global_position) < 0.01,
					"Contacto perdido " + objeto.name)
		await _colocar(objeto, original)
		total += 1
	print("Transportables probados ", total)
	_verificar(total >= 31, "Faltan transportables")

func _cuadros() -> void:
	var fichas := {}
	for ficha in root.get_node("Configuracion").CUADROS:
		fichas[ficha.clave] = ficha.nombre
	var cuadros: Array = nivel.get_node("Objetos/Cuadros").get_children()
	_verificar(cuadros.size() == 8, "Se esperaban ocho cuadros")
	for cuadro in cuadros:
		var nombre: String = fichas.get(cuadro.scene_file_path, "")
		_verificar(not nombre.is_empty(), "Falta ficha de " + cuadro.name)
		nivel.inspeccion.comenzar(cuadro)
		nivel._actualizar_indicacion()
		_verificar(nivel.indicacion.text == "Observando: " + nombre, "Aviso incorrecto en " + nombre)
		nivel.inspeccion.terminar()
		fichas.erase(cuadro.scene_file_path)
		await _esperar(3)
	_verificar(fichas.is_empty(), "Hay fichas sin cuadro")

func _probar() -> void:
	for nombre in ["Abuelita", "Abuelito"]:
		print(nombre)
		root.get_node("Partida").personaje = nombre
		change_scene_to_file("res://node_3d.tscn")
		await scene_changed
		nivel = current_scene
		jugador = nivel.jugadora
		await _mesa(Vector3(2.55, 0.04, 3.62), 0, ["Carta abierta", "Gafas de lectura", "Boligrafo conservado"])
		await _mesa(Vector3(-4.56, 0.04, -4.56), 0, ["Suculenta mesa cultivo 1",
				"Suculenta mesa cultivo 2", "Suculenta mesa cultivo 3", "Regadera", "Maceta terraza izquierda"])
		await _mesa(Vector3(3.1, 0.04, -4.48), PI / 2, ["Taza del patio 1", "Taza del patio 2", "Bandeja de sobremesa"])
		await _transporte()
		await _cuadros()
	print("Fallos de selección y transporte ", fallos)
	# El cierre normal de Configuracion devuelve 0. Conservar los fallos para CI.
	if fallos:
		quit(1)
		return
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)


func _esperar_gesto() -> void:
	for i in 140:
		if not nivel.jugadora.gesticulando and not nivel.jugadora.transicion_asiento:
			return
		await _esperar(1)
	_verificar(false, "El gesto no terminó")
