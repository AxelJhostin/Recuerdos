extends "res://pruebas/opus/musica_comun.gd"
## Biblioteca y radio, sin ventana. Opciones: archivos · danados · panel · radio ·
## recuerdos · mezcla · partida · cierre <muestra|radio|voz|grabando> · disco (con
## volumen_pequeno.sh) · migrar · reinicio_1, reinicio_2 y reinicio_3 seguidas.

func probar() -> void:
	match opcion(1):
		"archivos": archivos()
		"danados": danados()
		"panel": await panel()
		"radio": await radio()
		"recuerdos": await recuerdos()
		"mezcla": await mezcla()
		"partida": await partida()
		"cierre":
			await cierre(opcion(2))
			return
		"disco": disco()
		"migrar": migrar()
		"cortar": cortar()
		"tras_corte": tras_corte()
		"reinicio_1": reinicio_1()
		"reinicio_2": reinicio_2()
		"reinicio_3": reinicio_3()
	terminar()

# --- Biblioteca --------------------------------------------------------------

func archivos() -> void:
	vaciar()
	print("— Vacía y una")
	comprobar("vacía", biblioteca.canciones.is_empty() and releer().canciones.is_empty())
	var original := cancion("Mi_canción ñ.wav")
	var antes := huella(original)
	comprobar("una canción", biblioteca.agregar(original).is_empty() and nombres() == ["Mi canción ñ"], nombres())
	var id: String = biblioteca.canciones[0].id
	comprobar("se copia igual y el original no cambia", huella(biblioteca.ruta(id)) == antes and huella(original) == antes)
	comprobar("identificador propio, sin el nombre", Biblio.es_cancion(id) and not "canci" in biblioteca.canciones[0].archivo.trim_prefix("cancion_"), biblioteca.canciones[0].archivo)
	DirAccess.remove_absolute(original)
	comprobar("suena aunque se borre el original", biblioteca.cargar_audio(id) != null)

	print("— Varias, formatos y nombres")
	comprobar("MP3", not agregar("tres.mp3").is_empty())
	comprobar("OGG con extensión en mayúsculas", not agregar("CUATRO.OGG").is_empty())
	comprobar("repetir el mismo archivo no lo duplica", biblioteca.agregar(ORIGEN + "tres.mp3") == "ya estaba en la lista" and biblioteca.canciones.size() == 3)
	DirAccess.make_dir_recursive_absolute(ORIGEN + "otra")
	comprobar("mismo nombre, otra canción", not agregar("otra/tres.wav", 3.0, 500.0).is_empty() and nombres()[-1] == "tres (2)", nombres()[-1])
	comprobar("nombre largo y con signos", not agregar("«¡Ay, corazón!» & más — %s #1 [final]" % "niña ".repeat(14) + ".wav", 3.0, 520.0).is_empty() and nombres()[-1].length() <= 60, nombres()[-1])
	comprobar("emojis y otros alfabetos", not agregar("Песня 日本 🎵.wav", 3.0, 540.0).is_empty(), nombres()[-1])
	var tres: String = biblioteca.canciones[1].id
	comprobar("renombrar no cambia el identificador ni el archivo", biblioteca.renombrar(tres, "  El vals\n de la abuela ").is_empty() and biblioteca.nombre(tres) == "El vals de la abuela" and not biblioteca.falta_archivo(tres))
	comprobar("un nombre vacío no se acepta", not biblioteca.renombrar(tres, " \n ").is_empty() and biblioteca.nombre(tres) == "El vals de la abuela")
	comprobar("un nombre ocupado añade (2)", biblioteca.renombrar(tres, "MI CANCIÓN Ñ").is_empty() and biblioteca.nombre(tres) == "MI CANCIÓN Ñ (2)", biblioteca.nombre(tres))
	biblioteca.mover(tres, -1)
	comprobar("el orden y los nombres se leen igual del disco", releer().canciones == biblioteca.canciones and nombres()[0] == "MI CANCIÓN Ñ (2)")

	print("— Archivos que no sirven")
	var total: int = biblioteca.canciones.size()
	escribir(ORIGEN + "texto.mp3", "Esto no es música".to_utf8_buffer())
	escribir(ORIGEN + "vacio.wav", PackedByteArray())
	escribir(ORIGEN + "ruido.ogg", Crypto.new().generate_random_bytes(5000))
	escribir(ORIGEN + "cabecera.wav", FileAccess.get_file_as_bytes(cancion("base.wav")).slice(0, 44))
	cancion("breve.wav", 0.3)
	copiar("res://icon.svg" if FileAccess.file_exists("res://icon.svg") else "res://interfaz/engranaje.svg", ORIGEN + "imagen.png")
	for archivo in ["texto.mp3", "vacio.wav", "ruido.ogg", "cabecera.wav", "breve.wav", "imagen.png", "no_existe.mp3"]:
		var motivo: String = biblioteca.agregar(ORIGEN + archivo)
		comprobar("se rechaza " + archivo, not motivo.is_empty(), motivo)
	comprobar("la lista no cambia ni quedan restos", biblioteca.canciones.size() == total and DirAccess.get_files_at(Biblio.CARPETA).size() == total)

	print("— Quitar, deshacer y restablecer")
	Configuracion.establecer_descripcion(id, "Texto de prueba")
	Voz.guardar_toma(id, tono(1.0))
	var lista: Array = biblioteca.canciones.duplicate(true)
	biblioteca.quitar(id)
	comprobar("quitada, con los archivos aún a salvo", biblioteca.indice(id) < 0 and releer_sin_limpiar(id))
	biblioteca.deshacer()
	comprobar("deshacer la devuelve igual", biblioteca.canciones == lista and Voz.existe(id) and Configuracion.descripcion(id) == "Texto de prueba")
	biblioteca.quitar(id)
	biblioteca.renombrar(tres, "Otro nombre")
	agregar("nueva.wav", 2.0, 700.0)
	biblioteca.deshacer()
	comprobar("deshacer conserva lo hecho después", biblioteca.nombre(tres) == "Otro nombre" and nombres()[-1] == "nueva" and biblioteca.indice(id) == 1, nombres())
	biblioteca.quitar(id)
	biblioteca.olvidar_retiradas()
	comprobar("al cerrar Configuración se borran copia, texto y voz", DirAccess.get_files_at(Biblio.CARPETA).size() == biblioteca.canciones.size() and not Voz.existe(id) and Configuracion.descripcion(id).is_empty())
	biblioteca.restablecer()
	comprobar("restablecer vacía la lista", biblioteca.canciones.is_empty() and biblioteca.se_puede_deshacer())
	releer()
	comprobar("si el juego se cierra ahí, el siguiente arranque limpia", DirAccess.get_files_at(Biblio.CARPETA).is_empty())
	biblioteca._retiradas.clear()
	comprobar("los originales siguen en su carpeta", FileAccess.file_exists(ORIGEN + "tres.mp3") and FileAccess.file_exists(ORIGEN + "CUATRO.OGG"))

func releer_sin_limpiar(id: String) -> bool:
	return DirAccess.get_files_at(Biblio.CARPETA).size() == biblioteca.canciones.size() + 1 and Voz.existe(id)

func danados() -> void:
	vaciar()
	for i in 3:
		agregar("cancion %d.wav" % i, 2.0, 300.0 + i * 50)
	var id: String = biblioteca.canciones[0].id
	Configuracion.establecer_descripcion(id, "Texto")
	Voz.guardar_toma(id, tono(1.0))
	var buena: Array = biblioteca.canciones.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(Biblio.ARCHIVO)
	var casos := {"vacío": PackedByteArray(), "cortado": bytes.slice(0, bytes.size() / 2), "sin la lista": bytes.slice(0, 24),
		"basura": Crypto.new().generate_random_bytes(300), "ruta ajena": bytes.get_string_from_utf8().replace(buena[0].archivo, "../configuracion.wav").to_utf8_buffer(),
		"identificador repetido": bytes.get_string_from_utf8().replace(buena[1].id, buena[0].id).to_utf8_buffer(), "otro tipo": "[formato]\nversion=1\n[biblioteca]\ncanciones=7\n".to_utf8_buffer()}
	for caso in casos:
		escribir(Biblio.ARCHIVO, casos[caso])
		var leida := releer()
		comprobar("archivo %s: se usa la copia y se repara" % caso, leida.canciones == buena and releer().canciones == buena and DirAccess.get_files_at(Biblio.CARPETA).size() == 3)
	DirAccess.remove_absolute(Biblio.ARCHIVO)
	comprobar("archivo ausente", releer().canciones == buena)
	escribir(Biblio.ARCHIVO, casos["cortado"])
	escribir(Biblio.COPIA, casos["cortado"])
	var recuperada := releer()
	comprobar("dañados los dos: la música, el texto y la voz siguen", recuperada.canciones.size() == 3 and recuperada.indice(id) >= 0 and Voz.existe(id) and Configuracion.descripcion(id) == "Texto" and FileAccess.file_exists(Biblio.RESPALDO), nombres(recuperada))
	escribir(Biblio.ARCHIVO, bytes)
	escribir(Biblio.COPIA, bytes)

	print("— Versión futura")
	var futuro := bytes.get_string_from_utf8().replace("version=1", "version=9").to_utf8_buffer()
	escribir(Biblio.ARCHIVO, futuro)
	var ajena := releer()
	comprobar("no se modifica ni se borra nada", ajena.bloqueada and not ajena.agregar(cancion("x.wav", 2.0, 900.0)).is_empty() and FileAccess.get_file_as_bytes(Biblio.ARCHIVO) == futuro and DirAccess.get_files_at(Biblio.CARPETA).size() == 3)
	escribir(Biblio.ARCHIVO, bytes)

	print("— Escritura imposible e interrupciones")
	DirAccess.make_dir_recursive_absolute(Biblio.ARCHIVO + ".tmp")
	var lista: Array = biblioteca.canciones.duplicate(true)
	var motivos := [biblioteca.agregar(cancion("y.wav", 2.0, 950.0)), biblioteca.renombrar(id, "Otro"), biblioteca.mover(id, 1), biblioteca.quitar(id), biblioteca.restablecer()]
	comprobar("cada cambio avisa y nada se pierde", not motivos.has("") and biblioteca.canciones == lista and DirAccess.get_files_at(Biblio.CARPETA).size() == 3 and FileAccess.get_file_as_bytes(Biblio.ARCHIVO) == bytes, motivos[0])
	DirAccess.remove_absolute(Biblio.ARCHIVO + ".tmp")
	escribir(Biblio.CARPETA.path_join("cancion_00ff00ff00ff.wav.tmp"), bytes)
	escribir(Biblio.CARPETA.path_join("cancion_00ff00ff00ee.wav"), bytes)
	DirAccess.rename_absolute(biblioteca.ruta(id), biblioteca.ruta(id) + ".tmp")
	comprobar("un arranque completa la copia a medias y retira los sobrantes", releer().canciones == buena and not biblioteca.falta_archivo(id) and DirAccess.get_files_at(Biblio.CARPETA).size() == 3)
	vaciar()

## Borradores y canciones que vuelven, desde la sección de Configuración.
func panel() -> void:
	vaciar()
	var menu := MenuConfiguracion
	var seccion: Control = menu.biblioteca
	var primera := agregar("panel 0.wav", 2.0, 300.0)
	agregar("panel 1.wav", 2.0, 350.0)
	Voz.guardar_toma(primera, tono(1.0))
	menu.abrir(menu.PESTANA_RADIO)
	seccion.abrir_ficha(primera)
	_escribir(primera, "Borrador que nadie guardó")
	DirAccess.make_dir_recursive_absolute(Biblio.ARCHIVO + ".tmp")
	seccion._quitar(primera)
	comprobar("si no se puede quitar, la ficha sigue abierta con lo escrito", seccion.detalle.visible and seccion.abierta == primera and (menu.fichas[primera].descripcion.text if menu.fichas.has(primera) else "") == "Borrador que nadie guardó", seccion.abierta)
	DirAccess.remove_absolute(Biblio.ARCHIVO + ".tmp")
	if seccion.abierta != primera:
		seccion.abrir_ficha(primera)
	_escribir(primera, "Borrador que nadie guardó")
	seccion._quitar(primera)
	comprobar("quitada", biblioteca.canciones.size() == 1 and not seccion.detalle.visible)
	seccion._deshacer()
	comprobar("deshacer devuelve también lo que se estaba escribiendo", Configuracion.descripcion(primera) == "Borrador que nadie guardó" and biblioteca.indice(primera) == 0, Configuracion.descripcion(primera))
	seccion._quitar(primera)
	comprobar("volver a agregarla", biblioteca.agregar(ORIGEN + "panel 0.wav").is_empty())
	comprobar("conserva su texto y su voz", biblioteca.indice(primera) >= 0 and Voz.existe(primera), nombres())
	biblioteca.deshacer()
	comprobar("y deshacer no la duplica", biblioteca.canciones.size() == 2, nombres())
	biblioteca.quitar(primera)
	biblioteca.renombrar(biblioteca.canciones[0].id, "panel 0")
	biblioteca.deshacer()
	comprobar("al deshacer no quedan dos nombres iguales", nombres().size() == 2 and nombres()[0].to_lower() != nombres()[1].to_lower(), nombres())
	menu.cerrar()
	await esperar(0.2)
	comprobar("al cerrar no se borra nada suyo", Voz.existe(biblioteca.canciones[0].id) or Voz.existe(biblioteca.canciones[-1].id))
	comprobar("sin archivos sobrantes", DirAccess.get_files_at(Biblio.CARPETA).size() == biblioteca.canciones.size(), DirAccess.get_files_at(Biblio.CARPETA))

	# La única voz era de una canción que ya no está: no se debe proponer escucharla.
	Configuracion.descripciones.clear()
	vaciar()
	for clave in Configuracion.CUADROS.map(func(d): return d.clave) + Configuracion.OBJETOS.keys():
		Voz.eliminar(clave)
	var unica := agregar("panel voz.wav", 2.0, 420.0)
	Voz.guardar_toma(unica, tono(1.0))
	Objetivos.revisar_recuerdos()
	comprobar("con una voz se propone escuchar un recuerdo", Objetivos.disponible(&"escuchar_recuerdo"))
	menu.abrir(menu.PESTANA_RADIO)
	seccion.abrir_ficha(unica)
	seccion._quitar(unica)
	menu.cerrar()
	await esperar(0.2)
	comprobar("al borrar la última voz deja de proponerse", not Objetivos.disponible(&"escuchar_recuerdo") and not Voz.existe(unica))

func _escribir(id: String, texto: String) -> void:
	var editor: TextEdit = MenuConfiguracion.fichas[id].descripcion
	editor.text = texto
	editor.text_changed.emit()

func disco() -> void:
	vaciar()
	agregar("una.wav", 2.0)
	var bueno := FileAccess.get_file_as_string(Biblio.ARCHIVO)
	var grande := cancion("grande.wav", 12.0, 500.0)
	var relleno := FileAccess.open("user://relleno.bin", FileAccess.WRITE)
	for bloque in [262144, 4096, 512]:
		var datos := PackedByteArray()
		datos.resize(bloque)
		for i in 600:
			relleno.store_buffer(datos)
			relleno.flush()
	relleno.close()
	var motivo: String = biblioteca.agregar(grande)
	comprobar("sin espacio avisa", "espacio" in motivo, [motivo, DirAccess.open("user://").get_space_left()])
	comprobar("la lista anterior sigue entera y sin restos", FileAccess.get_file_as_string(Biblio.ARCHIVO) == bueno and biblioteca.canciones.size() == 1 and DirAccess.get_files_at(Biblio.CARPETA).size() == 1)
	DirAccess.remove_absolute("user://relleno.bin")
	comprobar("con espacio se agrega", biblioteca.agregar(grande).is_empty() and releer().canciones.size() == 2)

func migrar() -> void:
	var archivo := ConfigFile.new()
	archivo.set_value("sonido", "volumen_efectos", 0.35)
	archivo.set_value("sonido", "volumen_musica", 0.8)
	archivo.save("user://configuracion.cfg")
	archivo.save("user://configuracion.cfg.copia")
	Configuracion._cargar()
	comprobar("la radio hereda «Radio y efectos»", is_equal_approx(Configuracion.volumen_radio, 0.35) and is_equal_approx(Configuracion.volumen_efectos, 0.35))
	Configuracion._aplicar_volumen()
	comprobar("suena igual que antes", db(&"Radio") == db(&"Efectos"), db(&"Radio"))
	Configuracion.establecer_volumen_radio(0.9)
	Configuracion._cargar()
	comprobar("después son independientes y se conservan", is_equal_approx(Configuracion.volumen_radio, 0.9) and is_equal_approx(Configuracion.volumen_efectos, 0.35) and is_equal_approx(Configuracion.volumen_musica, 0.8))

## Agrega y quita sin parar hasta que alguien mate el proceso desde fuera.
func cortar() -> void:
	vaciar()
	agregar("fija.wav", 2.0, 300.0)
	print("LISTO")
	for i in 100000:
		var id := agregar("corte.wav", 8.0, 310.0 + i)
		if i % 2:
			biblioteca.quitar(id)
			biblioteca.olvidar_retiradas()
		if biblioteca.canciones.size() > 8:
			biblioteca.quitar(biblioteca.canciones[1].id)
			biblioteca.olvidar_retiradas()

func tras_corte() -> void:
	var sanas: bool = biblioteca.canciones.all(func(c): return biblioteca.cargar_audio(c.id) != null)
	comprobar("la primera canción sigue y todas se abren", not biblioteca.canciones.is_empty() and nombres()[0] == "fija" and sanas, nombres().size())
	comprobar("sin copias sueltas", DirAccess.get_files_at(Biblio.CARPETA).size() == biblioteca.canciones.size())
	comprobar("no hizo falta reconstruir la lista", not FileAccess.file_exists(Biblio.RESPALDO))

func reinicio_1() -> void:
	vaciar()
	for i in 4:
		agregar("reinicio %d.wav" % i, 2.0, 300.0 + i * 40)
	var id: String = biblioteca.canciones[3].id
	biblioteca.renombrar(id, "Vals ñandú")
	biblioteca.mover(id, -3)
	Configuracion.establecer_descripcion(id, "Bailábamos en el patio.")
	Voz.guardar_toma(id, tono(1.0))
	Configuracion.establecer_volumen_radio(0.55)
	escribir("user://esperado.txt", var_to_str([biblioteca.canciones, inventario()]).to_utf8_buffer())
	comprobar("preparado", nombres()[0] == "Vals ñandú")

func esperado() -> bool:
	var datos: Array = str_to_var(FileAccess.get_file_as_string("user://esperado.txt"))
	return biblioteca.canciones == Array(datos[0], TYPE_DICTIONARY, &"", null) and inventario() == datos[1]

func reinicio_2() -> void:
	comprobar("orden, nombres, texto, voz y volumen siguen tras cerrar", esperado() and is_equal_approx(Configuracion.volumen_radio, 0.55), nombres())
	biblioteca.quitar(biblioteca.canciones[1].id)
	comprobar("se cierra con una canción quitada", biblioteca.canciones.size() == 3)

func reinicio_3() -> void:
	comprobar("sigue quitada y sin restos", biblioteca.canciones.size() == 3 and DirAccess.get_files_at(Biblio.CARPETA).size() == 3 and nombres()[0] == "Vals ñandú" and Voz.existe(biblioteca.canciones[0].id))
	vaciar()

# --- Radio -------------------------------------------------------------------

func eventos(lista: Array) -> void:
	Objetivos.evento_registrado.connect(func(evento, datos): lista.append(evento))

func radio() -> void:
	vaciar()
	Objetivos.iniciar_recorrido()
	var vistos := []
	eventos(vistos)
	var juego := await abrir_juego()
	var r := radio_de(juego)
	print("— Biblioteca vacía")
	r.usar()
	await esperar(0.9)
	comprobar("toca la música del juego", r.actual == 0 and r.altavoz.playing and r.titulo() == "Música de la casa" and Configuracion.reproductor.stream_paused, r.titulo())
	r.siguiente()
	comprobar("siguiente con una sola canción no la apaga", r.actual == 0 and r.altavoz.playing)
	r.usar()
	comprobar("E la apaga y vuelve el fondo", r.actual < 0 and not Configuracion._fondo_pausado)
	comprobar("un encendido y un apagado", vistos.count(&"radio_encendida") == 1 and vistos.count(&"radio_apagada") == 1)

	print("— Varias")
	for i in 3:
		agregar("radio %d.wav" % i, 1.5, 300.0 + i * 90)
	r.usar()
	comprobar("con la familia, solo suenan las suyas", r.lista.size() == 3 and r.titulo() == "radio 0")
	vistos.clear()
	r.anterior()
	comprobar("anterior desde la primera va a la última", r.titulo() == "radio 2")
	r.siguiente()
	r.siguiente()
	comprobar("siguiente", r.titulo() == "radio 1")
	await esperar(2.0)
	comprobar("al terminar pasa sola a la próxima", r.titulo() == "radio 2", r.titulo())
	await esperar(1.6)
	comprobar("y después de la última vuelve a la primera", r.titulo() == "radio 0", r.titulo())
	comprobar("cambiar de canción no emite encendidos ni apagados", not vistos.has(&"radio_encendida") and not vistos.has(&"radio_apagada"), vistos)
	r.usar()
	r.usar()
	comprobar("al encender de nuevo sigue por la misma", r.titulo() == "radio 0")

	print("— Archivos que dejan de abrirse")
	DirAccess.rename_absolute(biblioteca.ruta(biblioteca.canciones[1].id), "user://aparte.wav")
	r.siguiente()
	comprobar("salta la que falta", r.titulo() == "radio 2")
	r.anterior()
	comprobar("también hacia atrás", r.titulo() == "radio 0")
	for i in [0, 2]:
		escribir(biblioteca.ruta(biblioteca.canciones[i].id), "roto".to_utf8_buffer())
	r.siguiente()
	comprobar("si las demás no se abren, sigue la que ya sonaba", r.titulo() == "radio 0" and r.altavoz.playing)
	r.usar()
	var inicio := Time.get_ticks_msec()
	r.usar()
	comprobar("si no se abre ninguna, toca las del juego sin bloquearse", r.actual == 0 and r.titulo() == "Música de la casa" and Time.get_ticks_msec() - inicio < 1000, "%d ms" % (Time.get_ticks_msec() - inicio))
	r.lista = [{"audio": AudioStreamWAV.new(), "titulo": "muda"}, {"audio": AudioStreamWAV.new(), "titulo": "muda 2"}] as Array[Dictionary]
	r._tocar(0, r.lista[0].audio)
	for i in 5:
		r.altavoz.finished.emit()
	comprobar("canciones que terminan al instante no giran sin fin", r.actual < 0)

	print("— Cambios de la lista con la radio encendida")
	vaciar()
	for i in 3:
		agregar("lista %d.wav" % i, 6.0, 300.0 + i * 90)
	r._ultima = 0
	r.usar()
	MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_RADIO)
	await esperar(0.2)
	var id: String = r.id_actual()
	biblioteca.mover(id, 2)
	biblioteca.renombrar(id, "La nuestra")
	MenuConfiguracion.cerrar()
	await esperar(0.2)
	comprobar("reordenar y renombrar no interrumpe la que suena", r.id_actual() == id and r.actual == 2 and r.titulo() == "La nuestra" and r.altavoz.playing)
	MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_RADIO)
	biblioteca.quitar(id)
	MenuConfiguracion.cerrar()
	await esperar(0.2)
	comprobar("si se quita la que suena, sigue otra", r.actual >= 0 and r.id_actual() != id and r.altavoz.playing and r.lista.size() == 2, r.titulo())
	MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_RADIO)
	biblioteca.restablecer()
	MenuConfiguracion.cerrar()
	await esperar(0.2)
	comprobar("al restablecer vuelve la música del juego", r.titulo() == "Música de la casa" and r.altavoz.playing)
	r.apagar()

	print("— Distancia")
	agregar("tono.wav", 30.0, 440.0)
	r.usar()
	juego.jugadora.set_physics_process(false)
	var nivel := {}
	for z in [2.65, 0.0, -4.0, -8.0, -12.0]:
		juego.jugadora.global_position = Vector3(2.4 if z > 0 else 0.0, 0.05, z)
		await esperar(1.0)
		nivel[z] = await pico(&"Radio", 0.6)
	print("    pico en el bus Radio según z: ", nivel)
	comprobar("baja con la distancia", nivel[2.65] > nivel[-4.0] and nivel[-4.0] > nivel[-12.0])
	comprobar("en el fondo del patio todavía se oye", nivel[-12.0] > nivel[2.65] - 24.0, "%.1f dB menos" % (nivel[2.65] - nivel[-12.0]))
	r.apagar()

# --- Recuerdos ---------------------------------------------------------------

func recuerdos() -> void:
	vaciar()
	Objetivos.iniciar_recorrido()
	var vistos := []
	eventos(vistos)
	for i in 2:
		agregar("recuerdo %d.wav" % i, 6.0, 300.0 + i * 90)
	var id: String = biblioteca.canciones[0].id
	Voz.guardar_toma(id, tono(1.2, 220.0))
	Configuracion.establecer_descripcion(id, "La escuchábamos los domingos.")
	comprobar("con el recuerdo de una canción hay algo que escuchar", Objetivos.disponible(&"escuchar_recuerdo"))
	var claves: Array = Configuracion.CUADROS.map(func(c): return c.clave)
	Voz.guardar_toma(claves[1], tono(2.0, 260.0))
	Voz.guardar_toma("res://modelos/juguetes/osito/Osito_Innerscene.glb", tono(2.0, 280.0))
	var juego := await abrir_juego()
	var r := radio_de(juego)
	var lectura: CanvasLayer = juego.inspeccion.lectura
	comprobar("junto a la radio", await acercarse(juego))
	r.usar()
	comprobar("primero suena la música", r.altavoz.playing and not r.narracion.playing and vistos.has(&"descripcion_mostrada"))
	await esperar(2.4)
	comprobar("después la voz, con la música más baja", r.narracion.playing and db(&"Radio") <= -20.0 and vistos.count(&"voz_iniciada") == 1, db(&"Radio"))
	comprobar("cuenta como escuchar un recuerdo", Objetivos._estados[&"escuchar_recuerdo"] == &"completada")
	await esperar(2.2)
	comprobar("al terminar se recupera el nivel", not r.narracion.playing and db(&"Radio") > -0.1, db(&"Radio"))
	r.siguiente()
	r.anterior()
	await esperar(2.5)
	comprobar("volver a la canción no repite la voz", r.id_actual() == id and not r.narracion.playing and vistos.count(&"voz_iniciada") == 1)
	await esperar(10.5)
	comprobar("completar la lista tampoco", vistos.count(&"voz_iniciada") == 1, r.titulo())

	print("— Prioridad")
	r._tocar_desde(0, 1)
	r.repetir_recuerdo()
	await esperar(0.2)
	juego.inspeccion.comenzar(cuadro_de(juego, claves[1]))
	var simultaneas := await vigilar(0.6)
	comprobar("la voz de un cuadro calla la de la canción", lectura.narracion.playing and not r.narracion.playing and simultaneas <= 1, "%d fotogramas con dos" % simultaneas)
	r.repetir_recuerdo()
	await esperar(0.1)
	comprobar("y no puede empezar encima", not r.narracion.playing)
	juego.inspeccion.terminar()
	await esperar(0.2)
	r.repetir_recuerdo()
	await esperar(0.2)
	juego._sujetar(juego.oso, juego._area_de(juego.oso))
	simultaneas = await vigilar(0.6)
	comprobar("la voz de un objeto también", lectura.narracion.playing and not r.narracion.playing and simultaneas <= 1, "%d fotogramas con dos" % simultaneas)
	lectura.ocultar()

	print("— Lejos y apagada")
	r._presentadas.clear()
	juego.jugadora.global_position = Vector3(0, 0.05, -9)
	r.siguiente()
	r.anterior()
	await esperar(2.4)
	comprobar("en el patio no aparece una voz sin origen", not r.narracion.playing and not r._presentadas.has(id))
	juego.jugadora.global_position = Vector3(2.6, 0.05, 2.65)
	r.siguiente()
	r.anterior()
	await esperar(0.5)
	r.apagar()
	await esperar(2.2)
	comprobar("apagar antes de la voz la cancela", not r.narracion.playing)
	r._presentadas.clear()
	r.usar()
	await esperar(2.4)
	MenuConfiguracion.abrir()
	await esperar(0.2)
	comprobar("Configuración detiene la voz y la radio", not r.narracion.can_process() and not r.altavoz.can_process())
	Voz.eliminar(id)
	MenuConfiguracion.editor_voz.voz_cambiada.emit(id)
	MenuConfiguracion.cerrar()
	await esperar(0.3)
	comprobar("borrar la voz en la pausa no la reanuda", not r.narracion.playing and r.altavoz.playing)
	Voz.eliminar(claves[1])

## Fotogramas con más de una narración audible.
func vigilar(segundos: float) -> int:
	var dobles := 0
	var fin := Time.get_ticks_msec() + int(segundos * 1000)
	while Time.get_ticks_msec() < fin:
		await get_tree().process_frame
		dobles += int(reproducciones_activas() > 1)
	return dobles

# --- Mezcla ------------------------------------------------------------------

func mezcla() -> void:
	vaciar()
	agregar("mezcla.wav", 20.0)
	var id: String = biblioteca.canciones[0].id
	var menu := MenuConfiguracion
	var juego := await abrir_juego()
	var r := radio_de(juego)
	r.usar()
	await esperar(1.0)
	comprobar("con la radio, el fondo se detiene", Configuracion.reproductor.stream_paused)
	Configuracion.establecer_volumen_radio(0.5)
	comprobar("el volumen de la radio no toca los demás", db(&"Radio") < -5.9 and db(&"Efectos") == 0.0 and db(&"Musica") == -9.0, [db(&"Radio"), db(&"Efectos"), db(&"Musica")])
	Configuracion.establecer_volumen_radio(0.0)
	comprobar("a cero se silencia solo la radio", mudo(&"Radio") and not mudo(&"Efectos"))
	Configuracion.establecer_volumen_radio(1.0)
	menu.abrir(menu.PESTANA_RADIO)
	menu.biblioteca._alternar_muestra(id)
	var punto: float = r.altavoz.get_playback_position()
	await esperar(0.5)
	comprobar("la muestra suena sola: la radio espera y el fondo sigue detenido", menu.biblioteca.previa.playing and absf(r.altavoz.get_playback_position() - punto) < 0.1 and Configuracion.reproductor.stream_paused)
	menu.cerrar()
	await esperar(0.4)
	comprobar("al cerrar vuelve la radio y no el fondo", not menu.biblioteca.previa.playing and r.altavoz.playing and Configuracion._fondo_pausado)
	r.apagar()
	menu.abrir(menu.PESTANA_RADIO)
	menu.biblioteca._alternar_muestra(id)
	await esperar(1.0)
	menu.biblioteca.abrir_ficha(id)
	menu._abrir_voz(id, "")
	comprobar("abrir el editor de voz detiene la muestra", not menu.biblioteca.previa.playing and not Configuracion._fondo_pausado)
	menu.editor_voz._alternar_grabacion()
	await esperar(0.3)
	comprobar("al grabar no suena nada más", Configuracion.reproductor.stream_paused and not menu.biblioteca.previa.playing)
	menu.editor_voz._detener(false)
	menu.editor_voz.cancelar()
	await esperar(1.3)
	comprobar("y el fondo vuelve", not Configuracion.reproductor.stream_paused and is_zero_approx(Configuracion.reproductor.volume_db))
	menu.cerrar()
	menu.abrir(menu.PESTANA_RADIO)
	menu.biblioteca._alternar_muestra(id)
	for i in 6:
		menu.biblioteca._alternar_muestra(id)
	menu.cerrar()
	await esperar(1.4)
	comprobar("alternar deprisa no deja el fondo apagado", not Configuracion.reproductor.stream_paused and is_zero_approx(Configuracion.reproductor.volume_db))

# --- Partida -----------------------------------------------------------------

func partida() -> void:
	vaciar()
	for i in 3:
		agregar("partida %d.wav" % i, 4.0, 300.0 + i * 70)
	Configuracion.establecer_descripcion(biblioteca.canciones[0].id, "Texto")
	Voz.guardar_toma(biblioteca.canciones[0].id, tono(1.0))
	var antes := inventario()
	for personaje in ["Abuelita", "Abuelito"]:
		Objetivos.iniciar_recorrido()
		comprobar("nueva partida con %s conserva cada archivo" % personaje, inventario() == antes)
		var juego := await abrir_juego(personaje)
		var r := radio_de(juego)
		r.usar()
		r.siguiente()
		await esperar(0.3)
		comprobar("%s escucha la biblioteca" % personaje, r.titulo() == "partida 1" and Objetivos._estados[&"escuchar_radio"] == &"completada")
		get_tree().change_scene_to_file("res://escenas/seleccion_personaje.tscn")
		await get_tree().scene_changed
		await esperar(0.3)
		comprobar("al salir se apaga y vuelve el fondo", not Configuracion._fondo_pausado)
		Objetivos.continuar_recorrido()
		juego = await abrir_juego(personaje)
		comprobar("al continuar está la misma lista", radio_de(juego).lista.size() == 3 and inventario() == antes)
	var medidas := []
	for i in 6:
		var juego := await abrir_juego()
		var r := radio_de(juego)
		r.usar()
		r.siguiente()
		await esperar(0.3)
		medidas.append([Configuracion.canciones.cambiada.get_connections().size(), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	comprobar("entrar y salir no acumula nodos ni conexiones", medidas[2] == medidas[5], medidas)

func cierre(caso: String) -> void:
	vaciar()
	agregar("cierre.wav", 10.0)
	var id: String = biblioteca.canciones[0].id
	Voz.guardar_toma(id, tono(5.0))
	var menu := MenuConfiguracion
	var juego := await abrir_juego()
	var r := radio_de(juego)
	match caso:
		"radio": r.usar()
		"voz":
			r.usar()
			r.repetir_recuerdo()
		"muestra":
			r.usar()
			menu.abrir(menu.PESTANA_RADIO)
			menu.biblioteca._alternar_muestra(id)
		"grabando":
			menu.abrir(menu.PESTANA_RADIO)
			menu.biblioteca.abrir_ficha(id)
			menu._abrir_voz(id, "")
			menu.editor_voz._alternar_grabacion()
	await esperar(0.6)
	comprobar("en curso: " + caso, r.altavoz.playing or menu.editor_voz.grabando)
	terminar()
