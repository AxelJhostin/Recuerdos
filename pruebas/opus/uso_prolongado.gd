extends "res://pruebas/opus/prueba.gd"
## Repite una actividad en tandas y mide al terminar cada una. La primera tanda
## llena cachés; una fuga seguiría creciendo en todas las siguientes.
## Opciones: menu · sonido · voces · contenido · partidas, y número de tandas.

const TANDAS := 5
var medidas: Array[Dictionary] = []
var claves: Array
var juego: Node

func probar() -> void:
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	for i in 8:
		Voz.guardar_toma(claves[i], tono(0.4, 200.0 + i * 40))
		Configuracion.establecer_descripcion(claves[i], "Texto %d" % i)
	for i in 2:
		var foto := Image.create(300 + i * 50, 200, false, Image.FORMAT_RGB8)
		foto.save_png("user://foto_%d.png" % i)
	var actividad := opcion(1)
	juego = await abrir_juego()
	var tandas := int(opcion(2, str(TANDAS)))
	await medir("inicio")
	for t in tandas:
		match actividad:
			"menu": await tanda_menu()
			"sonido": await tanda_sonido()
			"voces": await tanda_voces()
			"contenido": await tanda_contenido()
			"partidas": await tanda_partidas()
		await medir("tanda %d" % (t + 1))
		await responde(t + 1)
	evaluar()
	terminar()

# --- Actividades -------------------------------------------------------------

func tanda_menu() -> void:
	var menu := MenuConfiguracion
	for i in 50:
		await tecla(KEY_K)
		for pestana in [1, 0, 2, 0]:
			menu.pestanas.current_tab = pestana
			await get_tree().process_frame
		await tecla(KEY_ESCAPE)
	comprobar("50 aperturas: cerrado y sin pausa", not menu.abierto() and not get_tree().paused)

func pausa_de(nivel: Node) -> CanvasLayer:
	return nivel.get_children().filter(func(n): return n is CanvasLayer and "en_pausa" in n)[0]

func tanda_sonido() -> void:
	var radio: Node3D = juego.get_node("Objetos/Recuerdos/Radio antigua")
	var menu := MenuConfiguracion
	for i in 20:
		radio.usar()
		await tecla(KEY_P)
		await tecla(KEY_K)
		await tecla(KEY_ESCAPE)
		menu.abrir()
		menu.casilla_silencio.button_pressed = not menu.casilla_silencio.button_pressed
		for barra in [menu.deslizador_general, menu.deslizador_musica, menu.deslizador_voz, menu.deslizador_efectos]:
			barra.value = 40 + i
		menu.casilla_silencio.button_pressed = not menu.casilla_silencio.button_pressed
		await tecla(KEY_ESCAPE)
		await tecla(KEY_ESCAPE)
	if radio.actual >= 0:
		radio.apagar()
	await esperar(1.4)
	comprobar("la música vuelve y nada queda en pausa", not Configuracion.reproductor.stream_paused and is_equal_approx(Configuracion.reproductor.volume_db, 0.0) and not get_tree().paused and not Configuracion.silencio)

func tanda_voces() -> void:
	var vista: Node3D = juego.inspeccion
	var editor: Node = MenuConfiguracion.editor_voz
	for i in 16:
		vista.comenzar(cuadro_de(juego, claves[i % 8]))
		await get_tree().process_frame
		for r in 3:
			await tecla(KEY_R)
		if reproducciones_activas() != 1:
			comprobar("una sola voz a la vez", false, reproducciones_activas())
		MenuConfiguracion.abrir(1)
		MenuConfiguracion._abrir_voz(claves[i % 8], "Recuerdo")
		for r in 3:
			editor.escuchar.pressed.emit()
			await get_tree().process_frame
		editor.grabar.pressed.emit()
		await get_tree().process_frame
		await tecla(KEY_ESCAPE)
		await tecla(KEY_ESCAPE)
		await tecla(KEY_ESCAPE)
		await get_tree().process_frame
	comprobar("16 cuadros: sin inspección, voces ni bus de micrófono pendientes", not vista.activo and reproducciones_activas() == 0 and AudioServer.get_bus_index(Voz.BUS) == -1 and not get_tree().paused)

func tanda_contenido() -> void:
	var menu := MenuConfiguracion
	menu.abrir(1)
	for i in 16:
		var clave: String = claves[i % 8]
		menu._clave_pendiente = clave
		menu._archivo_elegido("user://foto_%d.png" % (i % 2))
		menu.fichas[clave].descripcion.text = "Descripción %d" % i
		menu.fichas[clave].descripcion.text_changed.emit()
		menu.fichas[clave].guardar.pressed.emit()
		await get_tree().process_frame
	for i in 8:
		Configuracion.quitar_imagen(claves[i])
	menu.cerrar()
	comprobar("fotos quitadas y textos guardados", Configuracion.imagenes.is_empty() and Configuracion.descripciones.size() == 8 and DirAccess.get_files_at("user://cuadros").is_empty())

func tanda_partidas() -> void:
	for i in 4:
		await tecla(KEY_P)
		var pausa := pausa_de(juego)
		pausa.volver.pressed.emit()
		pausa._confirmar()
		await get_tree().scene_changed
		await esperar(0.2)
		var inicio := get_tree().current_scene
		comprobar("inicio %d con foco" % (i + 1), get_viewport().gui_get_focus_owner() == inicio.botones[inicio.elegido] and not get_tree().paused)
		juego = await abrir_juego("Abuelito" if i % 2 == 0 else "Abuelita")

# --- Medición ----------------------------------------------------------------

func medir(nombre: String) -> void:
	# Los sonidos cortos terminan y se liberan antes de contar.
	await esperar(1.5)
	var m := {"nombre": nombre}
	m.objetos = Performance.get_monitor(Performance.OBJECT_COUNT)
	m.nodos = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	m.huerfanos = Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	m.recursos = Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
	m.memoria_kb = roundi(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024.0)
	m.conexiones = 0
	m.repetidas = 0
	m.audios = 0
	for nodo in [get_tree().root] + get_tree().root.find_children("*", "", true, false):
		m.audios += 1 if nodo is AudioStreamPlayer or nodo is AudioStreamPlayer3D else 0
		for senal in nodo.get_signal_list():
			var vistas := {}
			for conexion in nodo.get_signal_connection_list(senal.name):
				m.conexiones += 1
				var destino: Callable = conexion.callable
				if destino.is_custom():
					continue
				m.repetidas += 1 if vistas.has(destino) else 0
				vistas[destino] = true
	m.buses = AudioServer.bus_count
	var salida := []
	if OS.get_name() != "Windows":
		OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], salida)
	m.residente_mb = int(str(salida[0])) / 1024 if not salida.is_empty() else -1
	medidas.append(m)
	print("MEDIDA ", m)

func responde(numero: int) -> void:
	var menu := MenuConfiguracion
	await tecla(KEY_K)
	var antes := get_viewport().gui_get_focus_owner()
	await tecla(KEY_TAB)
	var despues := get_viewport().gui_get_focus_owner()
	await tecla(KEY_ESCAPE)
	comprobar("tras la tanda %d el teclado responde" % numero, antes != null and despues != null and antes != despues and not menu.abierto())

func evaluar() -> void:
	var fin: Dictionary = medidas[-1]
	var base: Dictionary = medidas[2]
	for dato in ["objetos", "nodos", "recursos", "conexiones", "audios", "buses"]:
		comprobar("%s estables desde la segunda tanda" % dato, fin[dato] <= base[dato], medidas.map(func(m): return m[dato]))
	comprobar("sin nodos huérfanos nuevos", fin.huerfanos <= medidas[0].huerfanos, medidas.map(func(m): return m.huerfanos))
	comprobar("ninguna señal conectada dos veces", medidas.all(func(m): return m.repetidas == 0), medidas.map(func(m): return m.repetidas))
	var crece := medidas.slice(3).all(func(m): return m.memoria_kb > medidas[medidas.find(m) - 1].memoria_kb + 64)
	comprobar("la memoria no crece en todas las tandas", not crece, medidas.map(func(m): return m.memoria_kb))
