extends "res://pruebas/opus/musica_comun.gd"
## Partida larga con acciones al azar y semilla fija para poder repetirla.
## Opciones: <semilla> <minutos>  [paso desde el que se imprime cada acción]
## Usa teclas y clics. Solo se colocan por código el personaje, para llegar a
## todos los rincones, y las respuestas del selector de archivos del sistema.

class Registro extends Logger:
	var errores: Array[String] = []
	var cerrojo := Mutex.new()
	func _log_error(funcion: String, archivo: String, linea: int, codigo: String, razon: String, _editor: bool, tipo: int, _pilas: Array[ScriptBacktrace]) -> void:
		cerrojo.lock()
		errores.append("%s %s:%d %s — %s%s" % ["AVISO" if tipo == 1 else "ERROR", archivo.get_file(), linea, funcion, codigo, " " + razon])
		cerrojo.unlock()
	func tomar() -> Array:
		cerrojo.lock()
		var lista := errores.duplicate()
		errores.clear()
		cerrojo.unlock()
		return lista

## Acciones que abren el selector del sistema o cierran el juego.
const PROHIBIDOS := ["Elegir", "Agregar canciones", "Salir del juego", "Sí, salir", "Guardar y cerrar", "Cerrar sin guardar", "Salir"]
const INICIO := "res://escenas/seleccion_personaje.tscn"
const TECLAS := [KEY_E, KEY_E, KEY_E, KEY_Q, KEY_F, KEY_G, KEY_TAB, KEY_R, KEY_1, KEY_2, KEY_P, KEY_K, KEY_H, KEY_ESCAPE, KEY_ESCAPE, KEY_ENTER, KEY_SPACE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_S, KEY_X]
const TEXTOS := ["", "Los domingos en el patio.", "Ñandú, corazón y «comillas» — 100 % [b]texto[/b]\nSegunda línea", "Muy largo. "]

var azar := RandomNumberGenerator.new()
var registro := Registro.new()
var acciones: Array[String] = []
var vistos := {}
var pasos := 0
var hechas := {}
var logradas := []
var eventos := {}
var medidas: Array = []

func probar() -> void:
	OS.add_logger(registro)
	azar.seed = int(opcion(1, "1"))
	var minutos := float(opcion(2, "5"))
	print("SEMILLA ", azar.seed, " · ", minutos, " min")
	Configuracion.establecer_silencio(false)
	Configuracion.establecer_volumen_general(0.05)
	vaciar()
	Objetivos.evento_registrado.connect(func(evento, _d):
		eventos[evento] = eventos.get(evento, 0) + 1
		if evento == &"partida_iniciada":
			logradas.clear())
	for i in 4:
		agregar("azar %d.wav" % i, azar.randf_range(2.0, 12.0), 300.0 + 40 * i)
	for datos in Configuracion.CUADROS.slice(0, 4):
		Voz.guardar_toma(datos.clave, tono(azar.randf_range(1.0, 6.0), 220.0, 0.3))
	for clave in Configuracion.OBJETOS.keys().slice(0, 6):
		Voz.guardar_toma(clave, tono(azar.randf_range(1.0, 5.0), 240.0, 0.3))
		Configuracion.establecer_descripcion(clave, TEXTOS[1])
	Voz.guardar_toma(biblioteca.canciones[0].id, tono(2.0))
	_imagen(1200, 800).save_png("user://origen/foto.png")
	get_tree().change_scene_to_file(INICIO)
	await get_tree().scene_changed
	await esperar(0.3)
	var fin := Time.get_ticks_msec() + int(minutos * 60000)
	var proxima := 0
	while Time.get_ticks_msec() < fin and vistos.size() < 12:
		pasos += 1
		await _accion()
		await esperar(azar.randf_range(0.0, 0.15))
		_revisar()
		if pasos % 20 == 0:
			await _reposo()
		if Time.get_ticks_msec() > proxima:
			proxima = Time.get_ticks_msec() + 60000
			medidas.append({"paso": pasos, "nodos": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "huerfanos": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), "objetos": int(Performance.get_monitor(Performance.OBJECT_COUNT)), "recursos": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), "mb": int(OS.get_static_memory_usage() / 1048576), "conexiones": _conexiones(), "escena": _escena()})
	print("PASOS ", pasos, " · acciones ", hechas, " · eventos ", eventos)
	for medida in medidas:
		print("MEDIDA ", medida)
	comprobar("sin estados incoherentes con la semilla %d" % azar.seed, vistos.is_empty(), vistos.keys())
	OS.remove_logger(registro)
	terminar()

func _escena() -> String:
	return get_tree().current_scene.scene_file_path.get_file() if get_tree().current_scene else "(ninguna)"

func _juego() -> Node:
	var escena := get_tree().current_scene
	return escena if escena and escena.scene_file_path == JUEGO else null

func _pausa() -> CanvasLayer:
	return _juego().get_children().filter(func(h): return "en_pausa" in h)[0]

func _conexiones() -> int:
	var total := 0
	for nodo in [Configuracion, MenuConfiguracion, Objetivos, MenuConfiguracion.editor_voz, biblioteca, get_viewport()]:
		for datos in nodo.get_signal_list():
			total += nodo.get_signal_connection_list(datos.name).size()
	return total

func _hacer(nombre: String) -> void:
	acciones.append(nombre)
	hechas[nombre.get_slice(" ", 0)] = hechas.get(nombre.get_slice(" ", 0), 0) + 1
	if pasos >= int(opcion(3, "99999999")):
		print("  ", pasos, " ", nombre)

func _accion() -> void:
	var suerte := azar.randf()
	var juego := _juego()
	# En los menús hay muchas teclas que no hacen nada: se sale a menudo de ellos.
	var album := _album()
	if album and not MenuConfiguracion.abierto() and suerte < 0.8:
		var sonidos: Array = [album.escuchar_voz, album.escuchar_cancion].filter(func(b): return b.visible)
		if not sonidos.is_empty() and azar.randf() < 0.4:
			_hacer("sonido del álbum")
			sonidos[azar.randi() % sonidos.size()].pressed.emit()
		else:
			await _pulsar_tecla([KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_LEFT, KEY_R, KEY_S, KEY_K, KEY_ESCAPE][azar.randi() % 8])
		return
	if album == null and not MenuConfiguracion.abierto() and (juego == null or _pausa().en_pausa) and suerte < 0.12:
		for boton: Button in get_tree().root.find_children("*", "Button", true, false):
			if boton.text == "Álbum de recuerdos" and boton.is_visible_in_tree():
				_hacer("abrir el álbum")
				boton.pressed.emit()
				return
	if get_tree().paused and suerte < 0.2:
		await _pulsar_tecla(KEY_ESCAPE)
		return
	if MenuConfiguracion.abierto() and suerte < 0.38:
		_editar()
		return
	if juego and not get_tree().paused and not juego.inspeccion.activo and suerte < 0.4:
		if is_instance_valid(juego.objeto_en_manos) and azar.randf() < 0.6 and not juego.jugadora.sentada:
			# Con las manos ocupadas no se puede hacer casi nada más.
			_hacer("soltar en zona libre")
			juego.jugadora.global_position = [Vector3(0, 0.05, -9), Vector3(0.3, 0.05, 1.2)][azar.randi() % 2]
			await esperar(0.2)
			await _pulsar_tecla(KEY_Q)
			return
		var destino := _acercar()
		await esperar(0.25)
		if destino and destino.is_in_group("asientos"):
			await _pulsar_tecla(KEY_F)
			return
		# Con Tab se elige justo ese objeto, como haría quien juega.
		for i in 5:
			if destino == null or get_tree().paused or not is_instance_valid(juego.objetivo_visible) or juego.objetivo_visible.get_parent() == destino:
				break
			await tecla(KEY_TAB)
		await _pulsar_tecla([KEY_E, KEY_E, KEY_E, KEY_E, KEY_Q, KEY_R][azar.randi() % 6])
		if destino == radio_de(juego) and radio_de(juego).actual >= 0:
			await _pulsar_tecla([KEY_1, KEY_2, KEY_R, KEY_2][azar.randi() % 4])
		return
	suerte = azar.randf()
	if suerte < 0.42:
		await _pulsar_tecla(TECLAS[azar.randi() % TECLAS.size()])
	elif suerte < 0.60:
		await _pulsar_boton()
	elif suerte < 0.72:
		await _caminar()
	elif suerte < 0.90:
		_acercar()
	elif suerte < 0.94:
		await _rafaga()
	elif suerte < 0.985:
		_editar()
	else:
		await _cambiar_ventana()

func _prohibido(boton: Control) -> bool:
	return boton is Button and PROHIBIDOS.any(func(texto): return (boton.text as String).begins_with(texto))

func _pulsar_tecla(codigo: Key) -> void:
	if codigo in [KEY_ENTER, KEY_SPACE] and _prohibido(foco()):
		return
	_hacer("tecla " + OS.get_keycode_string(codigo))
	await tecla(codigo)

## Varias teclas en el mismo fotograma.
func _rafaga() -> void:
	var lista := []
	for i in azar.randi_range(2, 4):
		lista.append(TECLAS[azar.randi() % TECLAS.size()])
	# Dos Intro seguidos podrían confirmar «Salir».
	lista = lista.filter(func(codigo): return codigo not in [KEY_ENTER, KEY_SPACE])
	_hacer("rafaga " + " ".join(lista.map(func(codigo): return OS.get_keycode_string(codigo))))
	for pulsada in [true, false]:
		for codigo in lista:
			_evento(codigo, pulsada)
		await get_tree().process_frame

func _evento(codigo: Key, pulsada: bool) -> void:
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.physical_keycode = codigo
	evento.pressed = pulsada
	Input.parse_input_event(evento)

func _caminar() -> void:
	if not _juego():
		return
	var teclas := [[KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT][azar.randi() % 4]]
	if azar.randf() < 0.4:
		teclas.append([KEY_LEFT, KEY_RIGHT, KEY_SHIFT][azar.randi() % 3])
	_hacer("caminar " + " ".join(teclas.map(func(codigo): return OS.get_keycode_string(codigo))))
	for codigo in teclas:
		_evento(codigo, true)
	await esperar(azar.randf_range(0.2, 1.2))
	for codigo in teclas:
		_evento(codigo, false)

## Un botón visible y accesible de la capa superior, con un clic de verdad.
func _pulsar_boton() -> void:
	var raiz: Node = get_tree().root
	if MenuConfiguracion.abierto():
		raiz = MenuConfiguracion.ventana
	var botones := raiz.find_children("*", "BaseButton", true, false).filter(func(b):
		if not b.is_visible_in_tree() or b.disabled or _prohibido(b):
			return false
		var centro: Vector2 = b.get_global_transform_with_canvas() * (b.size / 2)
		return get_viewport().get_visible_rect().has_point(centro))
	if botones.is_empty():
		return
	var boton: BaseButton = botones[azar.randi() % botones.size()]
	_hacer("boton " + (boton.text if boton is Button else str(boton.name)).left(40).replace("\n", " "))
	await clic(boton)

## Coloca al personaje libre de obstáculos cerca de algo con lo que se puede actuar.
func _acercar() -> Node3D:
	var juego := _juego()
	if not juego or get_tree().paused or juego.inspeccion.activo or juego.jugadora.sentada:
		return null
	var destinos: Array = juego.get_node("Objetos/Cuadros").get_children() + get_tree().get_nodes_in_group("objetos_transportables") + get_tree().get_nodes_in_group("asientos")
	for i in 8:
		destinos.append(radio_de(juego))
	for i in 2:
		destinos.append_array(juego.get_node("Objetos/Cuadros").get_children())
	var destino: Node3D = destinos[azar.randi() % destinos.size()]
	if juego.jugadora.is_ancestor_of(destino):
		return null
	var espacio: PhysicsDirectSpaceState3D = juego.jugadora.get_world_3d().direct_space_state
	var consulta := PhysicsShapeQueryParameters3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.3
	capsula.height = 1.5
	consulta.shape = capsula
	consulta.exclude = [juego.jugadora.get_rid()]
	for intento in 25:
		var angulo := azar.randf() * TAU
		var punto := destino.global_position + Vector3(cos(angulo), 0, sin(angulo)) * azar.randf_range(0.45, 0.95)
		punto.y = 0.05
		if punto.z < -13.0 or punto.z > 6.0 or absf(punto.x) > (5.8 if punto.z < -2.6 else 4.0):
			continue
		consulta.transform = Transform3D(Basis.IDENTITY, punto + Vector3.UP * 0.9)
		if not espacio.intersect_shape(consulta, 1).is_empty():
			continue
		juego.jugadora.global_position = punto
		var hacia := destino.global_position - punto
		juego.jugadora.personaje.global_rotation.y = atan2(hacia.x, hacia.z)
		_hacer("acercar " + str(destino.name))
		return destino
	return null

## Lo que la familia cambiaría, con las mismas funciones que usan los menús.
func _editar() -> void:
	if not MenuConfiguracion.abierto():
		return
	var claves: Array = Configuracion.CUADROS.map(func(d): return d.clave) + Configuracion.OBJETOS.keys() + biblioteca.canciones.map(func(c): return c.id)
	var clave: String = claves[azar.randi() % claves.size()]
	match azar.randi() % 7:
		0:
			_hacer("editar texto " + clave.get_file())
			Configuracion.establecer_descripcion(clave, TEXTOS[azar.randi() % 4].repeat(azar.randi_range(1, 30)).left(1500))
		1:
			_hacer("editar voz " + clave.get_file())
			Voz.guardar_toma(clave, tono(azar.randf_range(0.5, 6.0), 260.0, 0.3))
			MenuConfiguracion.editor_voz.voz_cambiada.emit(clave)
		2:
			_hacer("editar borrar_voz " + clave.get_file())
			Voz.eliminar(clave)
			MenuConfiguracion.editor_voz.voz_cambiada.emit(clave)
		3:
			var cuadro: String = Configuracion.CUADROS[azar.randi() % Configuracion.CUADROS.size()].clave
			_hacer("editar imagen " + cuadro.get_file())
			MenuConfiguracion._clave_pendiente = cuadro
			Configuracion.asignar_imagen(cuadro, "user://origen/foto.png")
		4:
			_hacer("editar volumen")
			[Configuracion.establecer_volumen_voz, Configuracion.establecer_volumen_musica, Configuracion.establecer_volumen_radio, Configuracion.establecer_volumen_efectos][azar.randi() % 4].call([0.0, 0.5, 1.0][azar.randi() % 3])
		5:
			if biblioteca.canciones.size() < 8:
				_hacer("editar agregar")
				MenuConfiguracion.biblioteca.agregar_archivos(PackedStringArray([cancion("nueva %d.wav" % (pasos % 40), azar.randf_range(1.5, 6.0), 200.0 + pasos % 700)]))
		6:
			_hacer("editar musica")
			Configuracion.asignar_musica(cancion("fondo.wav", 6.0, 200.0))

func _cambiar_ventana() -> void:
	_hacer("ventana")
	get_tree().root.propagate_notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	await esperar(0.1)
	get_tree().root.propagate_notification(NOTIFICATION_WM_WINDOW_FOCUS_IN)

# --- Comprobaciones ----------------------------------------------------------

func _anotar(que: String, detalle: Variant = "") -> void:
	if vistos.has(que):
		return
	vistos[que] = pasos
	print("HALLAZGO semilla %d paso %d: %s · %s" % [azar.seed, pasos, que, detalle])
	print("   antes: ", ", ".join(acciones.slice(-22)))

func _revisar() -> void:
	for texto: String in registro.tomar():
		# En las pruebas el micrófono está desactivado a propósito.
		if "enable_input" in texto:
			continue
		_anotar("consola: " + texto.left(220))
	if reproducciones_activas() > 1:
		_anotar("dos narraciones a la vez", get_tree().get_nodes_in_group(&"narraciones").filter(func(a): return a.playing).map(func(a): return str(a.get_path())))
	var juego := _juego()
	var menu := MenuConfiguracion
	var debe := menu.abierto()
	if juego and juego.is_node_ready():
		var pausa := _pausa()
		debe = debe or pausa.en_pausa or pausa.objetivo.ventana.abierta()
		var jugadora: Node3D = juego.jugadora
		var p := jugadora.global_position
		if not p.is_finite() or p.y < -0.6 or p.y > 1.2 or p.z < -15.0 or p.z > 10.5 or absf(p.x) > 7.0:
			_anotar("personaje fuera del escenario", p)
		var r := radio_de(juego)
		if (r.actual >= 0) != Configuracion._motivos_pausa.has(&"radio"):
			_anotar("la radio y la música de fondo no coinciden", [r.actual, Configuracion._motivos_pausa])
		if r.actual >= r.lista.size():
			_anotar("índice de radio fuera de la lista", [r.actual, r.lista.size()])
		if juego.inspeccion.activo and jugadora.sentada:
			_anotar("sentada mientras observa un cuadro")
		if juego.inspeccion.activo and juego.inspeccion.lectura.cuadro != juego.inspeccion.cuadro:
			_anotar("la lectura no es la del cuadro observado", juego.inspeccion.lectura.cuadro)
		var en_mano: bool = is_instance_valid(juego.objeto_en_manos)
		if en_mano and jugadora.sentada:
			_anotar("sentada con un objeto en las manos")
		if jugadora.soporte_objeto.get_child_count() != int(en_mano):
			_anotar("el objeto de la mano no coincide", [jugadora.soporte_objeto.get_child_count(), en_mano])
	elif Configuracion._motivos_pausa.has(&"radio"):
		_anotar("fuera de la casa, la radio aún retiene la música")
	if juego == null or juego.is_node_ready():
		if get_tree().paused != debe:
			_anotar("la pausa no corresponde a lo que se ve", {"pausado": get_tree().paused, "config": menu.abierto()})
	var album := _album()
	if album == null and Configuracion._motivos_pausa.has(&"album"):
		_anotar("con el álbum cerrado, aún retiene la música")
	elif album and Configuracion._motivos_pausa.has(&"album") != album.musica.playing:
		_anotar("la canción del álbum y la música de fondo no coinciden", album.musica.playing)
	if album and juego and not get_tree().paused:
		_anotar("la partida sigue con el álbum abierto")
	if album and not menu.abierto() and menu.boton_engranaje.visible:
		_anotar("la rueda queda encima del álbum")
	if not menu.abierto() and (menu.editor_voz.visible or menu.editor_voz.grabando or menu.biblioteca.previa.playing):
		_anotar("queda algo de Configuración en marcha con el menú cerrado")
	if not menu.editor_voz.grabando and AudioServer.get_bus_index(&"MicrofonoCuadros") >= 0:
		_anotar("queda el bus del micrófono")
	var ahora: Array = Objetivos._con_estado(Objetivos.COMPLETADA)
	for id in logradas:
		if id not in ahora:
			_anotar("una actividad completada se perdió", id)
	logradas = ahora
	if Objetivos.activo and not Objetivos.actual.is_empty() and Objetivos._estados[Objetivos.actual] != Objetivos.PENDIENTE:
		_anotar("la sugerencia ya estaba hecha", Objetivos.actual)

## Cada veinte pasos se sueltan las teclas y se espera a que todo se asiente.
func _reposo() -> void:
	for codigo in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SHIFT]:
		_evento(codigo, false)
	await esperar(0.9)
	var antes := _sonando()
	await esperar(0.9)
	_revisar()
	var menu := MenuConfiguracion
	if antes == _sonando():
		var baja: bool = antes and Configuracion.volumen_voz > 0.0 and not Configuracion.silencio
		if not is_equal_approx(Configuracion._atenuacion, 1.0 if baja else 0.0):
			_anotar("la mezcla no se asentó", [baja, Configuracion._atenuacion])
		if not menu.editor_voz.grabando and Configuracion._motivos_pausa.is_empty() and (Configuracion.reproductor.stream_paused or not Configuracion.reproductor.playing or Configuracion.reproductor.volume_db < -20.0):
			_anotar("la música de fondo no volvió", [Configuracion.reproductor.stream_paused, Configuracion.reproductor.playing, Configuracion.reproductor.volume_db])
	var dueno := foco()
	var necesita := menu.abierto()
	var juego := _juego()
	if juego:
		var pausa := _pausa()
		necesita = necesita or pausa.en_pausa or pausa.objetivo.ventana.abierta()
	elif _escena() == "seleccion_personaje.tscn":
		necesita = true
	var album := _album()
	if album and not menu.abierto() and (dueno == null or not album.is_ancestor_of(dueno)):
		_anotar("el foco salió del álbum", dueno)
	if necesita and (dueno == null or not dueno.is_visible_in_tree()):
		_anotar("un menú abierto se quedó sin foco", [_escena(), menu.abierto(), dueno, menu.pestanas.current_tab, menu.editor_voz.visible])
	if juego and not get_tree().paused and dueno != null:
		_anotar("un control retiene el teclado durante la partida", dueno)
	if juego and not get_tree().paused and not juego.inspeccion.activo:
		if not juego.jugadora.is_physics_processing() and not juego.jugadora.sentada:
			_anotar("el personaje no se puede mover")
		if get_viewport().get_camera_3d() == juego.inspeccion.camara:
			_anotar("la cámara se quedó en la vista del cuadro")
	for ruta in ["user://configuracion.cfg", Biblio.ARCHIVO] + (["user://progreso.cfg"] if Objetivos.hay_progreso() else []):
		var archivo := ConfigFile.new()
		if FileAccess.file_exists(ruta) and archivo.load(ruta) != OK:
			_anotar("archivo ilegible", ruta)
		if FileAccess.file_exists(ruta + ".tmp"):
			_anotar("archivo temporal olvidado", ruta)

func _album() -> CanvasLayer:
	for nodo in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if nodo.get_script() == preload("res://scripts/album/album.gd") and not nodo.is_queued_for_deletion():
			return nodo
	return null

func _sonando() -> bool:
	return get_tree().get_nodes_in_group(&"narraciones").any(func(a): return a.playing and a.can_process())

static func _imagen(ancho: int, alto: int) -> Image:
	var imagen := Image.create(ancho, alto, false, Image.FORMAT_RGB8)
	imagen.fill(Color(0.5, 0.6, 0.7))
	return imagen
