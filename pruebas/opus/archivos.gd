extends "res://pruebas/opus/prueba.gd"
## Bloque 2, punto 3: selector, archivos inválidos y preferencias dañadas.
## archivos fallos · archivos ilegibles · archivos escritura <prepara> · archivos antiguas

func bloquear(ruta: String) -> void:
	DirAccess.make_dir_recursive_absolute(ruta)

func probar() -> void:
	match opcion(1):
		"fallos": await fallos_de_archivo()
		"ilegibles": ilegibles()
		"escritura": escritura()
		"antiguas": antiguas()
		"danado": danado()
	terminar()

func fallos_de_archivo() -> void:
	var clave: String = Configuracion.CUADROS[0].clave
	Image.create(50, 50, false, Image.FORMAT_RGB8).save_png("user://buena.png")
	tono(1.0).save_to_wav("user://cancion.wav")
	var mp3 := FileAccess.get_file_as_bytes("res://audio/musica_fondo.mp3")
	if mp3.is_empty():
		mp3 = (load("res://audio/musica_fondo.mp3") as AudioStreamMP3).data
	var f := FileAccess.open("user://cancion.mp3", FileAccess.WRITE)
	f.store_buffer(mp3)
	f.close()
	f = FileAccess.open("user://falsa.png", FileAccess.WRITE)
	f.store_string("esto no es una imagen")
	f.close()
	f = FileAccess.open("user://falsa.mp3", FileAccess.WRITE)
	f.store_string("esto no es música")
	f.close()
	comprobar("foto y canción válidas", Configuracion.asignar_imagen(clave, "user://buena.png") == "" and Configuracion.asignar_musica("user://cancion.wav") == "")
	var foto := huella(Configuracion.imagenes[clave])
	var cancion := huella(Configuracion.musica_personal)
	var menu := MenuConfiguracion
	menu.abrir(menu.PESTANA_CUADROS)
	menu.dialogo.use_native_dialog = false
	menu._elegir_imagen(clave)
	await esperar(0.2)
	menu.dialogo.hide()
	menu.dialogo.canceled.emit()
	await get_tree().process_frame
	comprobar("cancelar el selector no cambia nada", huella(Configuracion.imagenes[clave]) == foto and menu.abierto() and not menu.aviso.visible)
	for mala in ["user://falsa.png", "user://no_existe.png", "user://cancion.wav"]:
		menu._clave_pendiente = clave
		menu._archivo_elegido(mala)
		comprobar("imagen rechazada " + mala, menu.aviso.visible and huella(Configuracion.imagenes[clave]) == foto, menu.aviso.text)
	for mala in ["user://falsa.mp3", "user://no_existe.ogg", "user://buena.png"]:
		menu._clave_pendiente = ""
		menu._archivo_elegido(mala)
		comprobar("canción rechazada " + mala, menu.aviso.visible and huella(Configuracion.musica_personal) == cancion, menu.aviso.text)
	bloquear("user://musica_personal.mp3")
	var error := Configuracion.asignar_musica("user://cancion.mp3")
	comprobar("si falla la copia se conserva la canción anterior", error != "" and FileAccess.file_exists("user://musica_personal.wav") and Configuracion.musica_personal == "user://musica_personal.wav", error)
	DirAccess.remove_absolute("user://musica_personal.mp3")
	if not FileAccess.file_exists("user://musica_personal.wav"):
		Configuracion.asignar_musica("user://cancion.wav")
	comprobar("cambiar de formato", Configuracion.asignar_musica("user://cancion.mp3") == "" and not FileAccess.file_exists("user://musica_personal.wav") and Configuracion.reproductor.stream is AudioStreamMP3)
	comprobar("volver a elegir la copia activa no la daña", Configuracion.asignar_musica(ProjectSettings.globalize_path("user://musica_personal.mp3")) == "" and FileAccess.get_file_as_bytes("user://musica_personal.mp3").size() == mp3.size())
	comprobar("los originales siguen en su sitio", FileAccess.file_exists("user://cancion.wav") and FileAccess.file_exists("user://cancion.mp3") and FileAccess.file_exists("user://buena.png"))
	menu.cerrar()

## La copia existe pero no se puede leer en esta sesión.
func ilegibles() -> void:
	var clave: String = Configuracion.CUADROS[0].clave
	Image.create(50, 50, false, Image.FORMAT_RGB8).save_png("user://buena.png")
	tono(1.0).save_to_wav("user://cancion.wav")
	Configuracion.asignar_imagen(clave, "user://buena.png")
	Configuracion.asignar_musica("user://cancion.wav")
	var destino: String = Configuracion.imagenes[clave]
	DirAccess.rename_absolute(destino, "user://aparte.png")
	DirAccess.rename_absolute("user://musica_personal.wav", "user://aparte.wav")
	Configuracion._texturas.clear()
	comprobar("sin la foto se usa la original", Configuracion.textura(clave) == null)
	Configuracion._poner_musica()
	comprobar("sin la canción suena la predeterminada", Configuracion.reproductor.stream is AudioStreamMP3)
	Configuracion.establecer_volumen_voz(0.5)
	var archivo := ConfigFile.new()
	archivo.load(Configuracion.ARCHIVO)
	comprobar("el menú explica qué suena", "no se pudo abrir" in Configuracion.nombre_musica(), Configuracion.nombre_musica())
	comprobar("mover un volumen no borra la foto guardada", archivo.get_value("cuadros", "imagenes", {}).has(clave), archivo.get_value("cuadros", "imagenes"))
	comprobar("ni la canción guardada", archivo.get_value("sonido", "musica_personal", "") != "", archivo.get_value("sonido", "musica_personal"))
	DirAccess.rename_absolute("user://aparte.png", destino)
	DirAccess.rename_absolute("user://aparte.wav", "user://musica_personal.wav")
	Configuracion._texturas.clear() # Equivale a reiniciar.
	comprobar("al reaparecer se recupera la foto", Configuracion.textura(clave) != null)

func escritura() -> void:
	var clave: String = Configuracion.CUADROS[0].clave
	Configuracion.establecer_descripcion(clave, "Texto anterior")
	bloquear("user://configuracion.cfg.tmp")
	var menu := MenuConfiguracion
	menu.abrir(menu.PESTANA_CUADROS)
	var ficha: Dictionary = menu.fichas[clave]
	ficha.descripcion.text = "Texto que no cabe en el disco"
	ficha.descripcion.text_changed.emit()
	ficha.guardar.pressed.emit()
	comprobar("no anuncia «Guardada» si falla la escritura", not "✓" in ficha.guardar.text, ficha.guardar.text)
	comprobar("muestra un aviso", menu.aviso.visible and not menu.aviso.text.is_empty(), menu.aviso.text)
	comprobar("permite reintentar con el texto intacto", not ficha.guardar.disabled and ficha.descripcion.text == "Texto que no cabe en el disco")
	DirAccess.remove_absolute("user://configuracion.cfg.tmp")
	ficha.guardar.pressed.emit()
	var archivo := ConfigFile.new()
	archivo.load(Configuracion.ARCHIVO)
	comprobar("el reintento guarda", "✓" in ficha.guardar.text and archivo.get_value("cuadros", "descripciones")[clave] == "Texto que no cabe en el disco" and not menu.aviso.visible)
	menu.cerrar()

## Requiere un configuracion.cfg preparado antes de arrancar (ver LEEME.md).
func antiguas() -> void:
	var clave: String = Configuracion.CUADROS[0].clave
	comprobar("arranca con valores del tipo correcto", Configuracion.imagenes is Dictionary and Configuracion.descripciones is Dictionary and Configuracion.reproductor.stream != null)
	comprobar("conserva lo válido", is_equal_approx(Configuracion.volumen_musica, 0.4), Configuracion.volumen_musica)
	comprobar("recupera el texto válido", Configuracion.descripcion(clave) == "Texto antiguo", Configuracion.descripciones)
	comprobar("volumen fuera de rango o de otro tipo", Configuracion.volumen_general == 1.0 and Configuracion.volumen_voz == 1.0)
	comprobar("no silencia por un valor dañado", not Configuracion.silencio)
	MenuConfiguracion.abrir()
	MenuConfiguracion.cerrar()

## Requiere un configuracion.cfg cortado a la mitad.
func danado() -> void:
	comprobar("arranca con valores iniciales", Configuracion.volumen_general <= 1.0 and Configuracion.reproductor.stream != null)
	Configuracion.establecer_volumen_voz(0.5)
	comprobar("el archivo dañado queda en un respaldo", "Texto antiguo" in FileAccess.get_file_as_string("user://configuracion.cfg.respaldo"))
