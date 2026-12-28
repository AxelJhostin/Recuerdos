extends "res://pruebas/opus/prueba.gd"
## Graba por separado la voz y el fondo ya mezclados para comparar su sonoridad.
## Opciones: <musica|radio|patio> <carpeta con suave.wav, media.wav y fuerte.wav> <salida>
## Los efectos de un bus actúan antes de su volumen: se imprime para sumarlo.

func medir(nombre: String, segundos: float, salida: String) -> void:
	var grabadoras := {}
	for bus: StringName in [&"Voz", &"Musica", &"Efectos", &"Radio"]:
		var g := AudioEffectRecord.new()
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), g)
		g.set_recording_active(true)
		grabadoras[bus] = g
	await esperar(segundos)
	for bus in grabadoras:
		var indice := AudioServer.get_bus_index(bus)
		grabadoras[bus].get_recording().save_to_wav("%s/%s_%s.wav" % [salida, nombre, bus])
		print("MEDIDA %s %s %s" % [nombre, bus, db(bus)])
		AudioServer.remove_bus_effect(indice, AudioServer.get_bus_effect_count(indice) - 1)

func probar() -> void:
	var fondo := opcion(1)
	var clave: String = Configuracion.CUADROS[0].clave
	var juego := await abrir_juego()
	var radio: Node3D = juego.get_node("Objetos/Recuerdos/Radio antigua")
	var cuadros: Array = juego.get_node("Objetos/Cuadros").get_children()
	var referencia: Vector3 = juego.get_node("BrisaYAves").global_position if fondo == "patio" else radio.global_position
	cuadros.sort_custom(func(a, b): return a.global_position.distance_to(referencia) < b.global_position.distance_to(referencia))
	clave = cuadros[0].scene_file_path
	var hacia: Vector3 = (referencia - cuadros[0].global_position).slide(Vector3.UP).normalized()
	juego.jugadora.global_position = Vector3(cuadros[0].global_position.x, juego.jugadora.global_position.y, cuadros[0].global_position.z) + hacia * 0.8
	print("CUADRO ", cuadros[0].name, " a ", snappedf(cuadros[0].global_position.distance_to(referencia), 0.1), " m de la fuente")
	if fondo == "radio":
		radio.usar()
	await esperar(1.6)
	await medir(fondo + "_reposo", 4.0, opcion(3))
	for nivel in ["suave", "media", "fuerte"]:
		Voz.guardar_toma(clave, AudioStreamWAV.load_from_file(opcion(2).path_join(nivel + ".wav")))
		juego.inspeccion.comenzar(cuadros[0])
		await esperar(0.9)
		await medir(fondo + "_" + nivel, 4.0, opcion(3))
		juego.inspeccion.terminar()
		await esperar(1.0)
	Voz.eliminar(clave)
	terminar()
