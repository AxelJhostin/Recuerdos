extends "res://pruebas/opus/proteccion.gd"
## Compatibilidad y persistencia entre reinicios.
## Opciones: version <con textos: 0|1> <con voz: 0|1> (perfil creado por versiones.sh) ·
## independencia · respaldos · varios · varios_leer

func probar() -> void:
	claves = Configuracion.CUADROS.map(func(d): return d.clave)
	match opcion(1):
		"version": version(opcion(2) == "1", opcion(3) == "1")
		"independencia": independencia()
		"respaldos": respaldos()
		"varios":
			await varios()
			return
		"varios_leer": varios_leer()
	terminar()

## Archivos del perfil con su tamaño, sin los registros del motor.
func inventario(carpeta := "user://") -> Dictionary:
	var datos := {}
	for archivo in DirAccess.get_files_at(carpeta):
		datos[carpeta.path_join(archivo)] = FileAccess.get_file_as_bytes(carpeta.path_join(archivo)).size()
	for hija in DirAccess.get_directories_at(carpeta):
		if hija in ["cuadros", "voces", "ajenos"]:
			datos.merge(inventario(carpeta.path_join(hija)))
	return datos

func version(con_textos: bool, con_voz: bool) -> void:
	var fotos_leidas := 0
	var textos_leidos := 0
	for i in 8:
		var textura: Texture2D = Configuracion.textura(claves[i])
		fotos_leidas += 1 if textura and textura.get_width() == 40 + i * 10 else 0
		textos_leidos += 1 if Configuracion.descripcion(claves[i]) == texto(i) else 0
	comprobar("ocho fotos", fotos_leidas == 8, fotos_leidas)
	comprobar("textos", textos_leidos == (8 if con_textos else 0), textos_leidos)
	comprobar("canción personal", Configuracion.reproductor.stream is AudioStreamWAV and not Configuracion._musica_ilegible, Configuracion.nombre_musica())
	comprobar("volúmenes y silencio", is_equal_approx(Configuracion.volumen_general, 0.7) and is_equal_approx(Configuracion.volumen_musica, 0.4) and Configuracion.silencio, [Configuracion.volumen_general, Configuracion.volumen_musica, Configuracion.silencio])
	comprobar("lo que no existía usa su valor inicial", Configuracion.volumen_voz == 1.0 and Configuracion.volumen_efectos == 1.0)
	if con_voz:
		comprobar("voz", Voz.cargar(claves[0]) != null)
	comprobar("no aparta el archivo como dañado", not FileAccess.file_exists("user://configuracion.cfg.respaldo"))
	print("INVENTARIO ", JSON.stringify(inventario()).md5_text(), " ", inventario().size(), " archivos")

func independencia() -> void:
	DirAccess.make_dir_recursive_absolute("user://ajenos")
	preparar()
	color(3, 90).save_png("user://ajenos/mi_foto.png")
	tono(1.0).save_to_wav("user://ajenos/mi_cancion.wav")
	Configuracion.asignar_imagen(claves[0], "user://ajenos/mi_foto.png")
	Configuracion.asignar_musica("user://ajenos/mi_cancion.wav")
	var ajenos := [huella("user://ajenos/mi_foto.png"), huella("user://ajenos/mi_cancion.wav")]
	var voces := claves.map(func(c): return huella(Voz.ruta(c)))

	Configuracion.quitar_imagen(claves[2])
	var nuevo := reiniciar()
	comprobar("quitar una foto conserva su texto y su voz", nuevo.textura(claves[2]) == null and nuevo.descripcion(claves[2]) == texto(2) and huella(Voz.ruta(claves[2])) == voces[2])
	comprobar("y las otras siete fotos", claves.filter(func(c): return nuevo.textura(c) != null).size() == 7)
	nuevo.free()
	Voz.eliminar(claves[4])
	nuevo = reiniciar()
	comprobar("borrar una voz conserva su foto y su texto", not Voz.existe(claves[4]) and nuevo.textura(claves[4]) != null and nuevo.descripcion(claves[4]) == texto(4))
	comprobar("y las otras siete voces", claves.filter(func(c): return Voz.existe(c)).size() == 7)
	nuevo.free()
	Configuracion.establecer_descripcion(claves[5], "")
	nuevo = reiniciar()
	comprobar("vaciar un texto conserva su foto y su voz", nuevo.descripcion(claves[5]).is_empty() and nuevo.textura(claves[5]) != null and huella(Voz.ruta(claves[5])) == voces[5])
	nuevo.free()

	var restantes := claves.map(func(c): return huella(Voz.ruta(c)))
	MenuConfiguracion._restablecer_cuadros()
	nuevo = reiniciar()
	comprobar("restablecer quita fotos y textos", nuevo.imagenes.is_empty() and nuevo.descripciones.is_empty())
	comprobar("restablecer conserva las voces", claves.map(func(c): return huella(Voz.ruta(c))) == restantes)
	comprobar("restablecer conserva canción y volumen", nuevo.musica_personal == Configuracion.musica_personal and is_equal_approx(nuevo.volumen_musica, 0.4))
	nuevo.free()
	Configuracion.quitar_musica()
	comprobar("los archivos originales siguen intactos", ajenos == [huella("user://ajenos/mi_foto.png"), huella("user://ajenos/mi_cancion.wav")])

## Daña, recupera, sustituye y reinicia muchas veces: no deben acumularse archivos.
func respaldos() -> void:
	preparar()
	var primero := {}
	for vuelta in 30:
		var original := FileAccess.get_file_as_bytes("user://configuracion.cfg")
		escribir("user://configuracion.cfg", original.slice(0, original.size() / 2))
		var nuevo := reiniciar()
		var datos := conservados(nuevo)
		nuevo.free()
		if datos != [8, 8]:
			comprobar("recuperación %d" % vuelta, false, datos)
		Configuracion.asignar_imagen(claves[0], "user://origen_0.png")
		Voz.guardar_toma(claves[0], tono(0.5, 200.0))
		Configuracion.asignar_musica("user://origen.wav")
		if vuelta == 1:
			primero = inventario()
	var ultimo := inventario()
	comprobar("mismos archivos tras 30 daños y reemplazos", ultimo.keys() == primero.keys(), "%d archivos" % ultimo.size())
	comprobar("mismo tamaño total", ultimo.values() == primero.values(), ultimo.values().reduce(func(a, b): return a + b))
	comprobar("sin temporales", ultimo.keys().all(func(r): return not ".tmp" in r))

## Cambia los ocho recuerdos sin pulsar Guardar en los textos y cierra con la X.
func varios() -> void:
	var menu := MenuConfiguracion
	menu.abrir(1)
	for i in 8:
		color(i, 40 + i * 10).save_png("user://origen_%d.png" % i)
		menu._clave_pendiente = claves[i]
		menu._archivo_elegido("user://origen_%d.png" % i)
		menu.fichas[claves[i]].descripcion.text = texto(i)
		menu.fichas[claves[i]].descripcion.text_changed.emit()
	menu._abrir_voz(claves[6], "Dibujo de la casa")
	menu.editor_voz.toma = tono(0.5)
	menu.editor_voz._actualizar()
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	comprobar("pregunta por la voz", menu.editor_voz.confirmar_descarte and not Configuracion._cerrando)
	await esperar(0.7)
	resumen()
	menu.editor_voz.guardar.pressed.emit()

func varios_leer() -> void:
	comprobar("ocho fotos y ocho textos", conservados(Configuracion) == [8, 8], conservados(Configuracion))
	comprobar("y la voz", Voz.existe(claves[6]))
