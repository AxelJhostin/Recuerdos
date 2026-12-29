extends "res://pruebas/opus/musica_comun.gd"
## Álbum de recuerdos. Opciones: contenido · uso · danados · partida <personaje>
## · repetido · cierre (cierra el juego con la voz sonando)
## · capturas <ancho>x<alto>|max <carpeta> <normal|grande> (necesita ventana).

const Album := preload("res://scripts/album/album.gd")
const INICIO := "res://escenas/seleccion_personaje.tscn"
const LARGO := "Aquí estamos en el jardín, una mañana de agosto. «Ñandú», Íñigo y Begoña — 50 % risas & [b]mucho sol[/b].\n\nDespués del almuerzo cantamos todos juntos. La mesa azul todavía está en el patio, junto a la pérgola. Cada año añadíamos una taza más para quien viniera de visita.\n\nAl anochecer encendimos los faroles y el perro se quedó dormido bajo el banco. Nadie quería irse a casa.\n\nTe queremos mucho. 💛"
const CORTO := "El día que estrenamos la mesa del patio."
const OSITO := "res://modelos/juguetes/osito/Osito_Innerscene.glb"
const REGADERA := "res://objetos/patio/regadera.tscn"
var claves: Array = Configuracion.CUADROS.map(func(d): return d.clave)
var album: CanvasLayer

func probar() -> void:
	limpiar()
	match opcion(1, "contenido"):
		"contenido": await contenido()
		"uso": await uso()
		"danados": await danados()
		"partida": await partida(opcion(2, "Abuelita"))
		"repetido": await repetido()
		"cierre": await cierre()
		"capturas": await capturas()
	terminar()

func limpiar() -> void:
	vaciar()
	for clave in claves + Configuracion.OBJETOS.keys():
		Voz.eliminar(clave)
		if Configuracion.descripciones.has(clave):
			Configuracion.establecer_descripcion(clave, "")
		Configuracion.quitar_imagen(clave)

func inicio() -> Node:
	get_tree().change_scene_to_file(INICIO)
	await get_tree().scene_changed
	await esperar(0.4)
	return get_tree().current_scene

func abrir_album(padre: Node) -> CanvasLayer:
	album = Album.abrir(padre)
	await esperar(0.35)
	return album

## Foto sintética con una franja de color en cada borde, para ver si se recorta.
func foto_de(clave: String, ancho: int, alto: int, color := Color("#7fa6b8")) -> String:
	var imagen := Image.create(ancho, alto, false, Image.FORMAT_RGB8)
	imagen.fill(color)
	var borde := maxi(2, mini(ancho, alto) / 25)
	imagen.fill_rect(Rect2i(0, 0, ancho, borde), Color.RED)
	imagen.fill_rect(Rect2i(0, alto - borde, ancho, borde), Color.BLUE)
	imagen.fill_rect(Rect2i(0, 0, borde, alto), Color.YELLOW)
	imagen.fill_rect(Rect2i(ancho - borde, 0, borde, alto), Color.GREEN)
	imagen.fill_rect(Rect2i(ancho / 3, alto / 3, ancho / 3, alto / 3), color.lightened(0.5))
	DirAccess.make_dir_recursive_absolute(ORIGEN)
	var ruta := ORIGEN + "foto_%dx%d.png" % [ancho, alto]
	imagen.save_png(ruta)
	return Configuracion.asignar_imagen(clave, ruta)

func pulsar(boton: Button) -> void:
	var punto := boton.get_global_transform_with_canvas() * (boton.size / 2)
	punto = get_viewport().get_screen_transform() * punto
	for apretado in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = apretado
		evento.position = punto
		evento.global_position = punto
		Input.parse_input_event(evento)
		await get_tree().process_frame
	await get_tree().process_frame

func ir_a(clave: String) -> void:
	for i in album.recuerdos.size():
		if album.recuerdos[i].clave == clave:
			album.actual = i
	album._mostrar()
	await esperar(0.35)

## Contenido de todos los archivos del perfil, sin los registros de Godot.
func archivos_del_perfil(carpeta := "user://") -> Dictionary:
	var todo := {}
	for archivo in DirAccess.get_files_at(carpeta):
		todo[carpeta.path_join(archivo)] = huella(carpeta.path_join(archivo))
	for otra in DirAccess.get_directories_at(carpeta):
		if otra not in ["logs", "shader_cache", "vulkan"]:
			todo.merge(archivos_del_perfil(carpeta.path_join(otra)))
	return todo

func progreso() -> String:
	return str(Objetivos.obtener_actividades()) + str(Objetivos.datos_nivel()) + str(Objetivos.finalizado) + str(Objetivos.modalidad)

# --- Pruebas -----------------------------------------------------------------

func contenido() -> void:
	var pantalla := await inicio()
	await abrir_album(pantalla)
	comprobar("sin nada de la familia, están los ocho cuadros", album.recuerdos.size() == 8)
	var completas := true
	var limpias := true
	for i in 8:
		completas = completas and album.imagen.texture != null
		limpias = limpias and not album.hoja.visible and not album.aviso.visible and not album.escuchar_voz.visible and not album.escuchar_cancion.visible
		album.pasar(1)
	comprobar("cada uno con su imagen", completas)
	comprobar("y sin avisos ni botones de lo que falta", limpias)
	comprobar("tras el último vuelve al primero", album.actual == 0)
	album.pasar(-1)
	comprobar("y hacia atrás, al último", album.actual == 7)
	album.cerrar()
	await esperar(0.1)

	Configuracion.establecer_descripcion(claves[1], CORTO)
	Voz.guardar_toma(claves[2], tono(1.0))
	Configuracion.establecer_descripcion(REGADERA, LARGO)
	Voz.guardar_toma(OSITO, tono(1.0))
	var con_texto := agregar("vals.wav", 3.0)
	Configuracion.establecer_descripcion(con_texto, CORTO)
	var con_voz := agregar("bolero.wav", 3.0, 500.0)
	Voz.guardar_toma(con_voz, tono(1.0))
	agregar("sin recuerdo.wav", 3.0, 600.0)
	await abrir_album(pantalla)
	comprobar("se suman los objetos y canciones con recuerdo", album.recuerdos.map(func(r): return r.clave) == claves + [OSITO, REGADERA, con_texto, con_voz], album.recuerdos.size())
	await ir_a(claves[1])
	comprobar("cuadro con texto y sin voz", album.hoja.visible and album.texto.text == CORTO and not album.escuchar_voz.visible)
	await ir_a(claves[2])
	comprobar("cuadro con voz y sin texto", not album.hoja.visible and album.escuchar_voz.visible and not album.voz.playing)
	await ir_a(REGADERA)
	comprobar("los corchetes y símbolos se leen tal cual", album.texto.get_parsed_text() == LARGO)
	comprobar("un texto largo se puede desplazar y lo indica", album.ayuda.visible == (album.texto.get_v_scroll_bar().max_value > album.texto.get_v_scroll_bar().page + 1))
	comprobar("el objeto tiene su retrato", album.imagen.texture is ViewportTexture and album.retrato._pieza.get_child_count() > 0)
	await ir_a(con_voz)
	comprobar("canción con voz", album.escuchar_voz.visible and album.escuchar_cancion.visible and album.titulo.text == "bolero", album.titulo.text)
	for medida in [[400, 300], [300, 400], [3000, 200], [150, 2400], [5000, 4000], [40, 30]]:
		var error := foto_de(claves[0], medida[0], medida[1])
		await ir_a(claves[0])
		var textura: Texture2D = album.imagen.texture
		var razon := textura.get_width() / float(textura.get_height())
		comprobar("foto de %d × %d entera y sin deformar" % medida, error.is_empty() and absf(razon - medida[0] / float(medida[1])) < razon * 0.05 and album.imagen.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and album.imagen.size.y > 100, album.imagen.size)
	album.cerrar()
	await esperar(0.1)
	comprobar("los retratos de todos los objetos se pueden crear", await _retratos())

func _retratos() -> bool:
	var retrato := preload("res://scripts/album/retrato_objeto.gd").new()
	add_child(retrato)
	var bien := true
	for clave in Configuracion.OBJETOS:
		if retrato.de(clave) == null or retrato._pieza.get_child_count() == 0:
			bien = false
			print("sin retrato: ", clave)
	retrato.queue_free()
	return bien

func uso() -> void:
	Configuracion.establecer_descripcion(claves[0], LARGO + LARGO)
	Voz.guardar_toma(claves[0], tono(6.0))
	Voz.guardar_toma(claves[1], tono(6.0))
	var cancion_id := agregar("vals.wav", 6.0)
	Voz.guardar_toma(cancion_id, tono(6.0))
	var pantalla := await inicio()
	pantalla.boton_album.grab_focus()
	await tecla(KEY_ENTER)
	album = pantalla.get_child(-1)
	comprobar("Intro lo abre desde el inicio", album is Album and album.siguiente.has_focus())
	var antes: int = album.actual
	await tecla(KEY_ENTER)
	comprobar("la misma pulsación repetida no pasa de foto", album.actual == antes)
	await esperar(0.5)
	comprobar("nada suena al abrir", not album.voz.playing and not album.musica.playing)
	comprobar("la música de fondo sigue", Configuracion.reproductor.playing and not Configuracion.reproductor.stream_paused)
	await tecla(KEY_RIGHT)
	comprobar("flecha derecha", album.actual == 1)
	await esperar(0.35)
	await tecla(KEY_LEFT)
	comprobar("flecha izquierda", album.actual == 0)
	await pulsar(album.siguiente)
	comprobar("ratón en «Siguiente»", album.actual == 1)
	await pulsar(album.siguiente)
	comprobar("una doble pulsación cuenta una vez", album.actual == 1)
	await esperar(0.35)
	await pulsar(album.anterior)
	comprobar("ratón en «Anterior»", album.actual == 0)
	for i in 40:
		await tecla(KEY_RIGHT)
	comprobar("pulsaciones rápidas: sigue en su sitio", album.actual < album.recuerdos.size() and album.imagen.texture != null)
	await ir_a(claves[0])

	var barra: VScrollBar = album.texto.get_v_scroll_bar()
	await tecla(KEY_S)
	comprobar("S baja el texto largo", barra.value > 0.0 and album.ayuda.visible, barra.value)
	await tecla(KEY_W)
	comprobar("W lo sube", barra.value == 0.0)

	await pulsar(album.escuchar_voz)
	await esperar(0.5)
	comprobar("la voz suena al pedirla", album.voz.playing and album.escuchar_voz.text == "Detener la voz")
	comprobar("y baja la música de fondo", db(&"Musica") < -20.0, db(&"Musica"))
	await tecla(KEY_RIGHT)
	comprobar("cambiar de foto la detiene", not album.voz.playing and reproducciones_activas() == 0)
	await esperar(1.2)
	comprobar("la música vuelve a su nivel", db(&"Musica") == -9.0, db(&"Musica"))
	await tecla(KEY_R)
	comprobar("R también la inicia, como en los cuadros", album.voz.playing)
	await esperar(0.35)
	await tecla(KEY_R)
	comprobar("y la detiene", not album.voz.playing)

	await ir_a(cancion_id)
	await pulsar(album.escuchar_cancion)
	await esperar(1.2)
	comprobar("la canción suena y el fondo calla", album.musica.playing and Configuracion.reproductor.stream_paused)
	await pulsar(album.escuchar_voz)
	comprobar("la voz detiene la canción", album.voz.playing and not album.musica.playing and reproducciones_activas() == 1)
	await pulsar(album.escuchar_cancion)
	comprobar("y la canción detiene la voz", album.musica.playing and not album.voz.playing)

	await tecla(KEY_K)
	comprobar("Configuración se abre encima y todo calla", MenuConfiguracion.abierto() and not album.musica.playing)
	Configuracion.establecer_descripcion(claves[3], CORTO)
	Configuracion.canciones.quitar(cancion_id)
	await tecla(KEY_RIGHT)
	await tecla(KEY_ESCAPE)
	await esperar(0.1)
	comprobar("Esc cierra solo Configuración", not MenuConfiguracion.abierto() and is_instance_valid(album) and album.visible)
	comprobar("la canción quitada ya no está y hay página", album.recuerdos.size() == 8 and album.imagen.texture != null)
	comprobar("el foco sigue en el álbum", album.is_ancestor_of(get_viewport().gui_get_focus_owner()))
	comprobar("la rueda no queda encima", not MenuConfiguracion.boton_engranaje.visible)
	await ir_a(claves[3])
	comprobar("el texto editado se ve", album.texto.text == CORTO)

	var recorrido := {}
	for i in 12:
		await tecla(KEY_TAB)
		recorrido[get_viewport().gui_get_focus_owner()] = true
	comprobar("Tab recorre solo los botones del álbum", recorrido.keys().all(func(c): return album.is_ancestor_of(c)) and recorrido.size() == 3, recorrido.size())
	await ir_a(claves[1])
	album.escuchar_voz.grab_focus()
	await tecla(KEY_ENTER)
	comprobar("Intro en «Escuchar»", album.voz.playing)
	Configuracion.establecer_silencio(true)
	album.callar()
	album.alternar_voz()
	comprobar("en silencio lo explica", album.aviso.visible and "apagado" in album.aviso.text)
	Configuracion.establecer_silencio(false)
	await tecla(KEY_ESCAPE)
	await esperar(0.1)
	comprobar("Esc vuelve al inicio con el foco en su botón", not is_instance_valid(album) and pantalla.boton_album.has_focus())
	comprobar("sin voces y con la rueda a la vista", reproducciones_activas() == 0 and MenuConfiguracion.boton_engranaje.visible)
	await esperar(1.5)
	comprobar("el fondo queda como estaba", not Configuracion.reproductor.stream_paused and is_equal_approx(Configuracion.reproductor.volume_db, 0.0) and db(&"Musica") == -9.0)

func danados() -> void:
	foto_de(claves[0], 400, 300)
	Voz.guardar_toma(claves[0], tono(1.0))
	var id := agregar("rota.wav", 3.0)
	Configuracion.establecer_descripcion(id, CORTO)
	escribir(Configuracion.imagenes[claves[0]], "esto no es una foto".to_utf8_buffer())
	escribir(Voz.ruta(claves[0]), "esto no es una voz".to_utf8_buffer())
	escribir(biblioteca.ruta(id), "esto no es música".to_utf8_buffer())
	Configuracion._texturas.clear()
	var pantalla := await inicio()
	await abrir_album(pantalla)
	comprobar("una foto dañada se explica y se ve la original", album.imagen.texture != null and "no se pudo abrir" in album.aviso.text, album.aviso.text)
	await pulsar(album.escuchar_voz)
	comprobar("una voz dañada se explica", not album.voz.playing and "voz no se pudo" in album.aviso.text, album.aviso.text)
	await tecla(KEY_RIGHT)
	comprobar("no impide seguir, y el aviso desaparece", album.actual == 1 and not album.aviso.visible)
	await ir_a(id)
	await pulsar(album.escuchar_cancion)
	comprobar("una canción dañada se explica", not album.musica.playing and "canción no se pudo" in album.aviso.text, album.aviso.text)
	DirAccess.remove_absolute(biblioteca.ruta(id))
	DirAccess.remove_absolute(Configuracion.imagenes[claves[0]])
	await esperar(0.35)
	await pulsar(album.escuchar_cancion)
	comprobar("tampoco si el archivo falta", "canción no se pudo" in album.aviso.text)
	await ir_a(claves[0])
	comprobar("ni si falta la foto", album.imagen.texture != null and album.aviso.visible)
	comprobar("el fondo no queda pausado", not Configuracion._motivos_pausa.has(&"album"))
	album.cerrar()

func partida(quien: String) -> void:
	Configuracion.establecer_descripcion(claves[0], CORTO)
	Voz.guardar_toma(claves[0], tono(6.0))
	var id := agregar("vals.wav", 20.0)
	Configuracion.establecer_descripcion(id, CORTO)
	Partida.personaje = quien
	Objetivos.iniciar_recorrido()
	var juego := await abrir_juego(quien)
	await esperar(0.5)
	await acercarse(juego)
	var radio := radio_de(juego)
	if radio.actual < 0:
		radio.usar()
	await esperar(1.2)
	await tecla(KEY_P)
	var pausa: CanvasLayer = juego.find_children("*", "CanvasLayer", true, false).filter(func(n): return n.get("ver_actividades") != null)[0]
	var boton: Button = pausa.opciones.get_children().filter(func(b): return b.text == "Álbum de recuerdos")[0]
	boton.grab_focus()
	await esperar(0.3)
	var antes := archivos_del_perfil()
	var estado := progreso()
	var cancion_radio: int = radio.actual
	var punto: float = radio.altavoz.get_playback_position()
	var lugar: Vector3 = juego.jugadora.global_position
	var eventos := []
	var anotar := func(evento, _datos): eventos.append(evento)
	Objetivos.evento_registrado.connect(anotar)
	await tecla(KEY_ENTER)
	album = pausa.get_child(-1)
	comprobar("se abre desde la pausa", album is Album and get_tree().paused)
	await esperar(0.4)
	for codigo in [KEY_P, KEY_H, KEY_E, KEY_F, KEY_Q, KEY_1, KEY_2, KEY_SPACE]:
		await tecla(codigo)
	comprobar("las teclas del juego no actúan", is_instance_valid(album) and get_tree().paused and pausa.en_pausa and radio.actual == cancion_radio)
	for i in album.recuerdos.size():
		await tecla(KEY_RIGHT)
		await esperar(0.32)
	await ir_a(claves[0])
	album.alternar_voz()
	await esperar(0.4)
	comprobar("suena una sola voz", reproducciones_activas() == 1)
	await ir_a(id)
	album.alternar_cancion()
	await esperar(0.5)
	comprobar("la canción se oye con la radio en pausa", album.musica.playing and not radio.altavoz.can_process())
	await tecla(KEY_ESCAPE)
	await esperar(0.2)
	comprobar("Esc vuelve a la pausa, al mismo botón", not is_instance_valid(album) and pausa.en_pausa and get_tree().paused and boton.has_focus())
	comprobar("la rueda sigue oculta en la pausa", not MenuConfiguracion.boton_engranaje.visible)
	comprobar("ningún evento ni actividad completada", eventos.is_empty() and progreso() == estado, eventos)
	comprobar("ningún archivo cambió", archivos_del_perfil() == antes)
	comprobar("la radio conserva su canción y su punto", radio.actual == cancion_radio and absf(radio.altavoz.get_playback_position() - punto) < 0.5, [punto, radio.altavoz.get_playback_position()])
	await tecla(KEY_ESCAPE)
	await esperar(0.5)
	comprobar("al seguir jugando suena la radio y no el fondo", radio.altavoz.playing and Configuracion.reproductor.stream_paused and not get_tree().paused)
	comprobar("en el mismo sitio", juego.jugadora.global_position.distance_to(lugar) < 0.05)
	Objetivos.evento_registrado.disconnect(anotar)

func repetido() -> void:
	for i in 8:
		foto_de(claves[i], 2048, 1536, Color.from_hsv(i / 8.0, 0.4, 0.8))
	Configuracion.establecer_descripcion(REGADERA, CORTO)
	Configuracion.establecer_descripcion(agregar("vals.wav"), CORTO)
	Configuracion._texturas.clear()
	var pantalla := await inicio()
	var mayor := 0
	await _visita(pantalla)
	var nodos := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var objetos := Performance.get_monitor(Performance.OBJECT_COUNT)
	var memoria := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
	for i in 30:
		mayor = maxi(mayor, await _visita(pantalla))
	comprobar("30 visitas no dejan nodos", Performance.get_monitor(Performance.OBJECT_NODE_COUNT) == nodos, [nodos, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	comprobar("ni objetos", absf(Performance.get_monitor(Performance.OBJECT_COUNT) - objetos) < 20, [objetos, Performance.get_monitor(Performance.OBJECT_COUNT)])
	comprobar("ni huérfanos", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == 0)
	comprobar("ni memoria de vídeo", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) <= memoria + 4194304, [memoria / 1048576, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576])
	print("MEDIDA foto de 2048 × 1536: %d ms como máximo" % mayor)

func _visita(pantalla: Node) -> int:
	album = Album.abrir(pantalla)
	var mayor := 0
	for i in album.recuerdos.size():
		var empieza := Time.get_ticks_msec()
		album.pasar(1)
		mayor = maxi(mayor, Time.get_ticks_msec() - empieza)
		await get_tree().process_frame
	album.cerrar()
	await get_tree().process_frame
	await get_tree().process_frame
	return mayor

func cierre() -> void:
	Voz.guardar_toma(claves[0], tono(10.0))
	await abrir_album(await inicio())
	album.alternar_voz()
	await esperar(0.5)
	comprobar("la voz suena al cerrar el juego", album.voz.playing)

func capturas() -> void:
	var tamano := opcion(2, "800x450")
	var carpeta := opcion(3)
	var grande := opcion(4) == "grande"
	Configuracion.establecer_silencio(true)
	Configuracion.establecer_controles_grandes(grande)
	if tamano == "max":
		get_window().mode = Window.MODE_MAXIMIZED
	else:
		get_window().size = Vector2i(int(tamano.get_slice("x", 0)), int(tamano.get_slice("x", 1)))
	await esperar(0.8)
	var prefijo := "%s/album_%s_%s_" % [carpeta, tamano, "grande" if grande else "normal"]
	Objetivos.iniciar_recorrido()
	Objetivos.cerrar_recorrido()
	Configuracion.establecer_descripcion(claves[1], CORTO)
	Configuracion.establecer_descripcion(claves[2], LARGO)
	Voz.guardar_toma(claves[2], tono(3.0))
	foto_de(claves[3], 1600, 900)
	foto_de(claves[4], 900, 1600)
	Configuracion.establecer_descripcion(claves[4], CORTO)
	foto_de(claves[5], 3000, 260)
	Voz.guardar_toma(OSITO, tono(2.0))
	Configuracion.establecer_descripcion(OSITO, CORTO)
	Configuracion.establecer_descripcion(REGADERA, LARGO)
	var id := agregar("El vals de los domingos en casa de la abuela Inés.wav", 3.0)
	Configuracion.establecer_descripcion(id, CORTO)
	Voz.guardar_toma(id, tono(2.0))
	var pantalla := await inicio()
	await foto(prefijo + "0_inicio")
	await abrir_album(pantalla)
	var sitios := {}
	for caso in [[claves[0], "1_solo_foto"], [claves[1], "2_corto"], [claves[2], "3_largo_voz"], [claves[3], "4_horizontal"], [claves[4], "5_vertical"], [claves[5], "6_extrema"], [OSITO, "7_osito"], [REGADERA, "8_regadera"], [id, "9_cancion"]]:
		await ir_a(caso[0])
		dentro(caso[1])
		sitios[[album.anterior.global_position, album.siguiente.global_position.x + album.siguiente.size.x]] = true
		await foto(prefijo + caso[1])
	comprobar("«Anterior» y «Siguiente» no cambian de sitio", sitios.size() == 1, sitios.keys())
	album.alternar_voz()
	await foto(prefijo + "10_sonando")
	album.cerrar()
	var juego := await abrir_juego()
	await tecla(KEY_P)
	await foto(prefijo + "11_pausa")
	comprobar("captura de la pausa", juego != null and get_tree().paused)

## Todo lo visible cabe en la ventana y los botones no se tapan.
func dentro(nombre: String) -> void:
	var pantalla := get_viewport().get_visible_rect()
	var visibles: Array = [album.titulo, album.volver, album.marco, album.anterior, album.siguiente, album.escuchar_voz, album.escuchar_cancion, album.hoja].filter(func(c): return c.is_visible_in_tree())
	var mal := visibles.filter(func(c): return not pantalla.encloses(c.get_global_rect()))
	comprobar(nombre + ": cabe en la ventana", mal.is_empty() and album.marco.size.y > pantalla.size.y * 0.4, [mal, album.marco.size])

func foto(ruta: String) -> void:
	await esperar(0.35)
	# Una ventana tapada no se dibuja sola en macOS.
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png(ruta + ".png")
