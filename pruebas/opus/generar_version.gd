extends SceneTree
## Lo usa versiones.sh: crea un perfil con el configuracion.gd de otra versión.

func _initialize() -> void:
	if not "RecuerdosPruebasOpus" in OS.get_user_data_dir():
		printerr("CANCELADO: perfil real")
		quit(2)
		return
	process_frame.connect(_generar, CONNECT_ONE_SHOT)

func _generar() -> void:
	var ajustes := root.get_node_or_null("Configuracion")
	if ajustes == null or ajustes.get_script() == null:
		printerr("No se pudo cargar esa versión")
		quit(2)
		return
	for i in 8:
		var clave: String = ajustes.CUADROS[i].clave
		var lado := 40 + i * 10
		var foto := Image.create(lado, lado, false, Image.FORMAT_RGB8)
		foto.fill(Color.from_hsv(i / 8.0, 0.8, 0.8))
		foto.save_png("user://origen_%d.png" % i)
		ajustes.asignar_imagen(clave, "user://origen_%d.png" % i)
		if ajustes.has_method("establecer_descripcion"):
			ajustes.establecer_descripcion(clave, "Recuerdo %d: niñez, \"comillas\" y corazón.\nSegunda línea [%d]" % [i, i])
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = 44100
	var datos := PackedByteArray()
	datos.resize(44100)
	for i in datos.size() / 2:
		datos.encode_s16(i * 2, int(sin(i * 0.06) * 9000.0))
	audio.data = datos
	audio.save_to_wav("user://origen.wav")
	ajustes.asignar_musica("user://origen.wav")
	ajustes.establecer_volumen_general(0.7)
	ajustes.establecer_volumen_musica(0.4)
	ajustes.establecer_silencio(true)
	if "--voz" in OS.get_cmdline_user_args():
		var voz := load("res://voz_cuadro.gd") as GDScript
		print("VOZ ", voz.guardar_toma(ajustes.CUADROS[0].clave, audio))
	print("GENERADO ", ajustes.has_method("establecer_descripcion"))
	quit()
