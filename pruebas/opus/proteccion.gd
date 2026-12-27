extends "res://pruebas/opus/prueba.gd"
## Protección de recuerdos personales. Un error en un recuerdo debe dejar seguir
## jugando y conservar los demás.
## Opciones: preferencias · fotos · voces · cancion · permisos · disco ·
## cortar <semilla> (guarda sin parar hasta que lo maten) · tras_corte <semilla>
## «disco» necesita un user:// en un volumen pequeño: ver volumen_pequeno.sh.

const Ajustes := preload("res://scripts/configuracion.gd")
var claves: Array

func probar() -> void:
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	match opcion(1):
		"preferencias": preferencias()
		"fotos": await fotos()
		"voces": await voces()
		"cancion": cancion()
		"permisos": permisos()
		"disco": disco()
		"cortar": await cortar()
		"tras_corte": tras_corte()
	terminar()

# --- Datos ficticios ---------------------------------------------------------

func color(i: int, lado := 60) -> Image:
	var foto := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	foto.fill(Color.from_hsv(i / 8.0, 0.8, 0.8))
	return foto

func texto(i: int) -> String:
	return "Recuerdo %d: niñez, \"comillas\" y corazón.\nSegunda línea [%d]" % [i, i]

func preparar() -> void:
	for i in 8:
		color(i, 40 + i * 10).save_png("user://origen_%d.png" % i)
		Configuracion.asignar_imagen(claves[i], "user://origen_%d.png" % i)
		Configuracion.establecer_descripcion(claves[i], texto(i))
		Voz.guardar_toma(claves[i], tono(0.5, 200.0 + i * 40))
	tono(1.0).save_to_wav("user://origen.wav")
	Configuracion.asignar_musica("user://origen.wav")
	Configuracion.establecer_volumen_musica(0.4)

## Equivale a reiniciar el juego: lee el disco con un autoload nuevo.
func reiniciar() -> Node:
	var nuevo: Node = Ajustes.new()
	nuevo._cargar()
	return nuevo

func escribir(ruta: String, bytes: PackedByteArray) -> void:
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	archivo.store_buffer(bytes)
	archivo.close()

func conservados(ajustes: Node) -> Array:
	var total_fotos := 0
	var total_textos := 0
	for i in 8:
		var textura: Texture2D = ajustes.textura(claves[i])
		total_fotos += 1 if textura and textura.get_width() == 40 + i * 10 else 0
		total_textos += 1 if ajustes.descripcion(claves[i]) == texto(i) else 0
	return [total_fotos, total_textos]

# --- Archivo de preferencias -------------------------------------------------

func preferencias() -> void:
	preparar()
	var copia := "user://configuracion.cfg.copia"
	var sano := FileAccess.get_file_as_bytes(Configuracion.ARCHIVO)
	var completos := 0
	var cortes := 0
	var peor := [8, 8]
	for corte in range(0, sano.size(), 61):
		escribir(Configuracion.ARCHIVO, sano.slice(0, corte))
		var ajustes := reiniciar()
		var quedan := conservados(ajustes)
		cortes += 1
		completos += 1 if quedan == [8, 8] and ajustes.musica_personal != "" else 0
		peor = [mini(peor[0], quedan[0]), mini(peor[1], quedan[1])]
		ajustes.free()
	comprobar("archivo cortado en cualquier punto: se recupera todo", completos == cortes, "%d de %d cortes; peor caso %s fotos y textos" % [completos, cortes, peor])

	for caso in {"vacío": PackedByteArray(), "con ceros": sano.slice(0, 40) + PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0]), "ilegible": "??? <<<".to_utf8_buffer()}.values():
		escribir(Configuracion.ARCHIVO, caso)
		var ajustes := reiniciar()
		ajustes.volumen_voz = 0.5
		ajustes.guardar()
		ajustes.free()
		ajustes = reiniciar()
		comprobar("dañado (%d bytes), se mueve un volumen y se reinicia" % caso.size(), conservados(ajustes) == [8, 8] and is_equal_approx(ajustes.volumen_voz, 0.5), conservados(ajustes))
		ajustes.free()
		escribir(Configuracion.ARCHIVO, sano)
		reiniciar().free()

	DirAccess.remove_absolute(Configuracion.ARCHIVO)
	var ajustes := reiniciar()
	comprobar("archivo desaparecido a mitad de un reemplazo", conservados(ajustes) == [8, 8], conservados(ajustes))
	ajustes.free()

	# Primer arranque tras actualizar: todavía no existe la copia.
	var parcial := sano.get_string_from_utf8()
	parcial = parcial.substr(0, parcial.find("descripciones=") + 60)
	escribir(Configuracion.ARCHIVO, parcial.to_utf8_buffer())
	DirAccess.remove_absolute(copia)
	ajustes = reiniciar()
	comprobar("sin copia y con textos dañados: quedan fotos, canción y volumen", conservados(ajustes)[0] == 8 and ajustes.musica_personal != "" and is_equal_approx(ajustes.volumen_musica, 0.4), conservados(ajustes))
	ajustes.free()
	escribir(Configuracion.ARCHIVO, "[sonido]\n\nvolumen_mus".to_utf8_buffer())
	DirAccess.remove_absolute(copia)
	ajustes = reiniciar()
	comprobar("sin copia y sin referencias: las fotos y la canción guardadas se vuelven a enlazar", conservados(ajustes)[0] == 8 and ajustes.musica_personal != "", conservados(ajustes))
	ajustes.free()

	print("— Versiones anteriores")
	DirAccess.remove_absolute(copia)
	escribir(Configuracion.ARCHIVO, ("[sonido]\n\nvolumen_general=0.8\nvolumen_musica=nan\nsilencio=false\nopcion_futura=7\n\n[cuadros]\n\nimagenes={\n\"%s\": \"user://cuadros/%s.png\"\n}\n" % [claves[2], String(claves[2]).get_file().get_basename()]).to_utf8_buffer())
	ajustes = reiniciar()
	comprobar("archivo antiguo sin voz, efectos ni textos", is_equal_approx(ajustes.volumen_general, 0.8) and ajustes.volumen_voz == 1.0 and ajustes.descripciones.is_empty() and ajustes.imagenes.size() == 1, ajustes.imagenes.size())
	comprobar("un volumen imposible vuelve a su valor inicial", ajustes.volumen_musica == 1.0, ajustes.volumen_musica)
	ajustes.guardar()
	ajustes.free()
	comprobar("se conservan opciones que esta versión no conoce", "opcion_futura=7" in FileAccess.get_file_as_string(Configuracion.ARCHIVO))
	Configuracion.quitar_imagen(claves[0])
	Configuracion.establecer_descripcion(claves[0], "")
	ajustes = reiniciar()
	comprobar("lo quitado a propósito no reaparece", not ajustes.imagenes.has(claves[0]) and ajustes.descripcion(claves[0]) == "" and ajustes.imagenes.size() == 7, ajustes.imagenes.size())
	ajustes.free()
	var inicio := Time.get_ticks_usec()
	for i in 100:
		Configuracion.establecer_volumen_voz(i / 100.0)
	print("    guardar cuesta %.2f ms de media" % ((Time.get_ticks_usec() - inicio) / 100000.0))

# --- Fotos -------------------------------------------------------------------

func fotos() -> void:
	preparar()
	var menu := MenuConfiguracion
	var ruta: String = Configuracion.imagenes[claves[3]]
	var sana := FileAccess.get_file_as_bytes(ruta)
	for caso in {"vacía": PackedByteArray(), "falsa": "no es una foto".to_utf8_buffer(), "cortada": sana.slice(0, sana.size() / 2), "eliminada": null}.keys():
		match caso:
			"vacía": escribir(ruta, PackedByteArray())
			"falsa": escribir(ruta, "no es una foto".to_utf8_buffer())
			"cortada": escribir(ruta, sana.slice(0, sana.size() / 2))
			"eliminada": DirAccess.remove_absolute(ruta)
		Configuracion._texturas.clear()
		var juego := await abrir_juego()
		juego.inspeccion.comenzar(cuadro_de(juego, claves[3]))
		await get_tree().process_frame
		comprobar("foto %s: la partida abre y el cuadro se observa" % caso, juego.inspeccion.activo and juego.inspeccion.lectura.texto.text == texto(3))
		juego.inspeccion.terminar()
		menu.abrir(menu.PESTANA_CUADROS)
		var ficha: Dictionary = menu.fichas[claves[3]]
		comprobar("foto %s: el menú lo explica" % caso, "no se pudo abrir" in ficha.estado.text.to_lower(), ficha.estado.text)
		comprobar("foto %s: se puede volver a la original" % caso, not ficha.quitar.disabled)
		var otras := 0
		for i in 8:
			if i != 3 and Configuracion.textura(claves[i]) != null and menu.fichas[claves[i]].estado.text == "Tu imagen":
				otras += 1
		comprobar("foto %s: las otras siete siguen" % caso, otras == 7, otras)
		menu.cerrar()
	comprobar("reemplazar la foto dañada", Configuracion.asignar_imagen(claves[3], "user://origen_3.png") == "" and Configuracion.textura(claves[3]) != null)

	print("— Archivos ajenos al juego")
	color(1).save_png("user://foto_original_del_jugador.png")
	Configuracion.imagenes[claves[5]] = "user://foto_original_del_jugador.png"
	Configuracion.quitar_imagen(claves[5])
	comprobar("quitar una imagen no borra un archivo fuera de la carpeta del juego", FileAccess.file_exists("user://foto_original_del_jugador.png"))
	Configuracion.imagenes[claves[5]] = Configuracion.imagenes[claves[6]]
	Configuracion.quitar_imagen(claves[5])
	comprobar("ni la foto de otro cuadro", FileAccess.file_exists(Configuracion.imagenes[claves[6]]))

	print("— Formas extremas")
	for medidas in [Vector2i(5000, 1), Vector2i(1, 5000), Vector2i(1, 1), Vector2i(3000, 2000)]:
		var foto := Image.create(medidas.x, medidas.y, false, Image.FORMAT_RGBA8)
		foto.save_png("user://extrema.png")
		var error := Configuracion.asignar_imagen(claves[1], "user://extrema.png")
		var textura := Configuracion.textura(claves[1])
		comprobar("imagen de %s" % medidas, error == "" and textura != null and maxi(textura.get_width(), textura.get_height()) <= 2048, "%s %s" % [error, textura.get_size() if textura else "sin textura"])

	print("— No se puede escribir la preferencia al quitar")
	DirAccess.make_dir_recursive_absolute("user://configuracion.cfg.tmp")
	menu.abrir(menu.PESTANA_CUADROS)
	var quitar: Button = menu.fichas[claves[7]].quitar
	quitar.pressed.emit()
	await esperar(0.7)
	quitar.pressed.emit()
	comprobar("se avisa", menu.aviso.visible, menu.aviso.text)
	var ajustes := reiniciar()
	comprobar("tras reiniciar la foto sigue entera", ajustes.textura(claves[7]) != null)
	ajustes.free()
	DirAccess.remove_absolute("user://configuracion.cfg.tmp")
	menu.cerrar()

# --- Voces -------------------------------------------------------------------

func voces() -> void:
	preparar()
	var menu := MenuConfiguracion
	var ruta: String = Voz.ruta(claves[2])
	var sana := FileAccess.get_file_as_bytes(ruta)
	var mentira := sana.duplicate()
	mentira.encode_u32(40, 90000000)
	var casos := {"vacía": PackedByteArray(), "falsa": "no es audio".to_utf8_buffer(), "solo cabecera": sana.slice(0, 44), "cabecera cortada": sana.slice(0, 30), "cortada": sana.slice(0, sana.size() / 2), "tamaño falso": mentira}
	for caso in casos:
		escribir(ruta, casos[caso])
		var juego := await abrir_juego()
		juego.inspeccion.comenzar(cuadro_de(juego, claves[2]))
		await esperar(0.15)
		var lectura: CanvasLayer = juego.inspeccion.lectura
		var suena: bool = lectura.narracion.playing
		comprobar("voz %s: se puede leer el recuerdo" % caso, lectura.panel.visible and lectura.texto.text == texto(2))
		comprobar("voz %s: suena o se explica" % caso, suena or (lectura.repetir.visible and "no se pudo" in lectura.repetir.text.to_lower()), "suena=%s «%s»" % [suena, lectura.repetir.text if lectura.repetir.visible else "(sin aviso)"])
		await tecla(KEY_R)
		await tecla(KEY_E)
		juego.inspeccion.comenzar(cuadro_de(juego, claves[4]))
		await esperar(0.1)
		comprobar("voz %s: otro cuadro sí suena" % caso, lectura.narracion.playing)
		await tecla(KEY_E)
		menu.abrir(menu.PESTANA_CUADROS)
		menu._abrir_voz(claves[2], "Recuerdo familiar 2")
		menu.editor_voz.escuchar.pressed.emit()
		await get_tree().process_frame
		comprobar("voz %s: el editor responde" % caso, menu.editor_voz.previa.playing or "No se pudo abrir" in menu.editor_voz.estado.text, menu.editor_voz.estado.text)
		comprobar("voz %s: se puede grabar o borrar" % caso, not menu.editor_voz.grabar.disabled and not menu.editor_voz.borrar.disabled)
		menu.cerrar()
	print("— Reemplazo interrumpido después de retirar la anterior")
	DirAccess.remove_absolute(ruta)
	escribir(ruta + ".tmp.wav", sana)
	reiniciar().free()
	comprobar("la voz nueva y completa se recupera", Voz.existe(claves[2]) and huella(ruta) == sana_md5(sana))
	DirAccess.remove_absolute(ruta)
	escribir(ruta + ".tmp.wav", sana.slice(0, sana.size() / 2))
	reiniciar().free()
	comprobar("una voz a medio escribir no aparece como válida", not Voz.existe(claves[2]))

func sana_md5(bytes: PackedByteArray) -> String:
	escribir("user://comparar.bin", bytes)
	return huella("user://comparar.bin")

# --- Canción -----------------------------------------------------------------

func cancion() -> void:
	preparar()
	var copia: String = Configuracion.musica_personal
	var sana := FileAccess.get_file_as_bytes(copia)
	var casos := {"vacía": PackedByteArray(), "solo cabecera": sana.slice(0, 44), "falsa": "nada".to_utf8_buffer()}
	for caso in casos:
		escribir("user://mala.wav", casos[caso])
		var error := Configuracion.asignar_musica("user://mala.wav")
		comprobar("elegir una canción %s se rechaza y sigue la anterior" % caso, error != "" and huella(copia) == sana_md5(sana), error)
		if huella(copia) != sana_md5(sana):
			escribir(copia, sana)
		escribir(copia, casos[caso])
		Configuracion._poner_musica()
		comprobar("la copia %s: suena la original y se explica" % caso, Configuracion.reproductor.stream is AudioStreamMP3 and "no se pudo abrir" in Configuracion.nombre_musica(), Configuracion.nombre_musica())
		escribir(copia, sana)
		Configuracion._poner_musica()
	tono(1.0).save_to_wav("user://cancion_original_del_jugador.wav")
	Configuracion.musica_personal = "user://cancion_original_del_jugador.wav"
	Configuracion.quitar_musica()
	comprobar("quitar la canción no borra un archivo ajeno", FileAccess.file_exists("user://cancion_original_del_jugador.wav"))
	Configuracion.asignar_musica("user://origen.wav")
	DirAccess.make_dir_recursive_absolute("user://configuracion.cfg.tmp")
	Configuracion.quitar_musica()
	DirAccess.remove_absolute("user://configuracion.cfg.tmp")
	var ajustes := reiniciar()
	comprobar("si no se guarda el cambio, la canción sigue tras reiniciar", ajustes.musica_personal != "" and FileAccess.file_exists(ajustes.musica_personal))
	ajustes.free()

# --- Permisos y espacio ------------------------------------------------------

func permisos() -> void:
	preparar()
	color(7, 200).save_png("user://nueva.png")
	var foto := huella(Configuracion.imagenes[claves[0]])
	var voz := huella(Voz.ruta(claves[0]))
	var solo_leer := FileAccess.UNIX_READ_OWNER | FileAccess.UNIX_EXECUTE_OWNER
	var todo := solo_leer | FileAccess.UNIX_WRITE_OWNER
	for carpeta in ["user://cuadros", "user://voces"]:
		FileAccess.set_unix_permissions(carpeta, solo_leer)
	var error := Configuracion.asignar_imagen(claves[0], "user://nueva.png")
	comprobar("carpeta sin permiso: la foto anterior sigue y se avisa", error != "" and huella(Configuracion.imagenes[claves[0]]) == foto, error)
	comprobar("carpeta sin permiso: la voz anterior sigue y se avisa", Voz.guardar_toma(claves[0], tono(0.9)) != OK and huella(Voz.ruta(claves[0])) == voz)
	for carpeta in ["user://cuadros", "user://voces"]:
		FileAccess.set_unix_permissions(carpeta, todo)
	comprobar("al recuperar el permiso se puede guardar", Configuracion.asignar_imagen(claves[0], "user://nueva.png") == "" and Voz.guardar_toma(claves[0], tono(0.9)) == OK)
	FileAccess.set_unix_permissions(Configuracion.ARCHIVO, 0)
	var ajustes := reiniciar()
	comprobar("preferencias sin permiso de lectura: se usa la copia", ajustes.descripcion(claves[1]) == texto(1), ajustes.descripciones.size())
	ajustes.free()
	FileAccess.set_unix_permissions(Configuracion.ARCHIVO, todo)

## Deja libre aproximadamente lo indicado llenando el volumen de pruebas.
func dejar_libre(bytes: int) -> void:
	DirAccess.remove_absolute("user://relleno.bin")
	var libres := DirAccess.open("user://").get_space_left()
	var archivo := FileAccess.open("user://relleno.bin", FileAccess.WRITE)
	var trozo := PackedByteArray()
	trozo.resize(4096)
	for i in maxi(0, (libres - bytes) / 4096):
		archivo.store_buffer(trozo)
	archivo.close()

func disco() -> void:
	var total := DirAccess.open("user://").get_space_left()
	print("    espacio libre del volumen: ", total)
	if total > 64000000:
		comprobar("user:// está en un volumen pequeño", false, "cancelado para no llenar el disco")
		return
	preparar()
	var ruido := Image.create(500, 500, false, Image.FORMAT_RGB8)
	for y in 500:
		for x in 500:
			ruido.set_pixel(x, y, Color(randf(), randf(), randf()))
	ruido.save_png("user://grande.png")
	tono(6.0, 300).save_to_wav("user://grande.wav")
	var larga := "Recuerdo largo. ".repeat(900).strip_edges()
	for libre in [0, 4096, 16384, 131072]:
		print("— Con unos %d bytes libres" % libre)
		var foto := huella(Configuracion.imagenes[claves[0]])
		var voz := huella(Voz.ruta(claves[0]))
		var musica := huella(Configuracion.musica_personal)
		dejar_libre(libre)
		var error := Configuracion.asignar_imagen(claves[0], "user://grande.png")
		comprobar("foto: avisa y conserva la anterior", error != "" and huella(Configuracion.imagenes[claves[0]]) == foto, error)
		dejar_libre(libre)
		var fallo := Voz.guardar_toma(claves[0], tono(6.0))
		comprobar("voz: avisa y conserva la anterior", fallo != OK and huella(Voz.ruta(claves[0])) == voz, error_string(fallo))
		dejar_libre(libre)
		error = Configuracion.asignar_musica("user://grande.wav")
		comprobar("canción: avisa y conserva la anterior", error != "" and huella(Configuracion.musica_personal) == musica, error)
		dejar_libre(libre)
		Configuracion.establecer_descripcion(claves[1], larga)
		var ajustes := reiniciar()
		var intacto: bool = ajustes.imagenes.size() == 8 and ajustes.descripcion(claves[4]) == texto(4)
		var coherente: bool = (Configuracion.error_guardado == OK) == (ajustes.descripcion(claves[1]) == larga)
		comprobar("texto: los demás recuerdos siguen", intacto, "%d fotos, %d textos" % [ajustes.imagenes.size(), ajustes.descripciones.size()])
		comprobar("texto: el resultado anunciado es el real", coherente, error_string(Configuracion.error_guardado))
		ajustes.free()
		DirAccess.remove_absolute("user://relleno.bin")
		for i in 8:
			color(i, 40 + i * 10).save_png("user://origen_%d.png" % i)
		preparar()
	comprobar("con espacio vuelve a guardar todo", Configuracion.asignar_imagen(claves[0], "user://grande.png") == "" and Voz.guardar_toma(claves[0], tono(6.0)) == OK and Configuracion.asignar_musica("user://grande.wav") == "" and Configuracion.error_guardado == OK)

# --- Interrupciones ----------------------------------------------------------

func cortar() -> void:
	if not FileAccess.file_exists("user://origen_0.png"):
		preparar()
		for i in 2:
			var ruido := Image.create(400, 400, false, Image.FORMAT_RGB8)
			for y in 400:
				for x in 400:
					ruido.set_pixel(x, y, Color(randf(), randf(), randf()))
			ruido.save_png("user://version_%d.png" % i)
			tono(3.0 + i, 300).save_to_wav("user://version_%d.wav" % i)
	print("GUARDANDO")
	var vuelta := 0
	while true:
		var i := vuelta % 2
		Configuracion.asignar_imagen(claves[0], "user://version_%d.png" % i)
		Voz.guardar_toma(claves[0], tono(3.0 + i, 300))
		Configuracion.asignar_musica("user://version_%d.wav" % i)
		Configuracion.establecer_descripcion(claves[0], ("Versión %d. " % i).repeat(2000))
		vuelta += 1
		await get_tree().process_frame

func tras_corte() -> void:
	var foto := Configuracion.textura(claves[0])
	comprobar("foto entera", foto != null and foto.get_width() == 400)
	var voz: AudioStreamWAV = Voz.cargar(claves[0])
	comprobar("voz entera", voz != null and (is_equal_approx(voz.get_length(), 3.0) or is_equal_approx(voz.get_length(), 4.0)), voz.get_length() if voz else -1.0)
	comprobar("canción entera", Configuracion.reproductor.stream is AudioStreamWAV and not Configuracion._musica_ilegible)
	var leido := Configuracion.descripcion(claves[0])
	comprobar("texto entero", leido in [("Versión 0. ").repeat(2000).strip_edges(), ("Versión 1. ").repeat(2000).strip_edges(), texto(0)], leido.length())
	var otros := conservados(Configuracion)
	comprobar("los otros siete recuerdos siguen", otros[0] == 7 and otros[1] >= 7, otros)
