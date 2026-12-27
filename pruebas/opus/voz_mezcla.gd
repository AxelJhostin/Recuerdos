extends "res://pruebas/opus/prueba.gd"
## Bloque 1, puntos 2 y 3: narración al observar, R, devolución y mezcla.

func probar() -> void:
	var con_voz: String = Configuracion.CUADROS[1].clave
	var otro: String = Configuracion.CUADROS[2].clave
	var con_texto: String = Configuracion.CUADROS[3].clave
	Voz.eliminar(otro)
	Voz.eliminar(con_texto)
	comprobar("guardar tono", Voz.guardar_toma(con_voz, tono(2.5)) == OK)
	Configuracion.establecer_descripcion(con_texto, "Canción, niñez y corazón.")
	Configuracion.establecer_descripcion(otro, "")
	Configuracion.establecer_descripcion(con_voz, "")
	var juego := await abrir_juego()
	var vista: Node3D = juego.inspeccion
	var lectura: CanvasLayer = vista.lectura

	print("— Tres tipos de cuadro y tres teclas de devolución")
	for salida in [KEY_E, KEY_Q, KEY_ESCAPE]:
		var nombre := OS.get_keycode_string(salida)
		vista.comenzar(cuadro_de(juego, con_voz))
		await esperar(0.15)
		comprobar(nombre + ": suena al abrir", lectura.narracion.playing)
		for i in 3:
			await esperar(0.2)
			await tecla(KEY_R)
			comprobar("%s: R %d reinicia sin acumular" % [nombre, i + 1], reproducciones_activas() == 1 and lectura.narracion.get_playback_position() < 0.15, lectura.narracion.get_playback_position())
		await tecla(salida)
		comprobar(nombre + ": devuelve y calla", not vista.activo and not lectura.narracion.playing and lectura.narracion.stream == null)
		await esperar(0.1)
		comprobar(nombre + ": bus Voz sin señal", await pico(&"Voz", 0.2) < -60.0)
		vista.comenzar(cuadro_de(juego, otro))
		await tecla(KEY_R)
		comprobar(nombre + ": el siguiente no hereda voz", reproducciones_activas() == 0 and lectura.narracion.stream == null and not lectura.panel.visible)
		await tecla(salida)
		vista.comenzar(cuadro_de(juego, con_texto))
		await tecla(KEY_R)
		comprobar(nombre + ": solo texto muestra panel sin aviso de R", lectura.panel.visible and not lectura.repetir.visible and reproducciones_activas() == 0)
		await tecla(salida)

	var radio: Node3D = juego.get_node("Objetos/Recuerdos/Radio antigua")
	for fuente in ["música", "radio"]:
		print("— Atenuación con ", fuente)
		if fuente == "radio":
			radio.usar()
			await esperar(1.0)
			comprobar("la radio detiene la música", Configuracion.reproductor.stream_paused)
		await esperar(1.0)
		var bus: StringName = &"Musica" if fuente == "música" else &"Efectos"
		var baja := 18.0 if fuente == "música" else 12.0
		var reposo := db(bus)
		var pico_reposo := await pico(bus)
		vista.comenzar(cuadro_de(juego, con_voz))
		await esperar(0.5)
		comprobar(fuente + ": baja con la voz", is_equal_approx(snappedf(reposo - db(bus), 0.1), baja), "%s → %s dB · pico %s → %s · voz %s" % [reposo, db(bus), pico_reposo, await pico(bus), await pico(&"Voz", 0.2)])
		await esperar(2.6)
		comprobar(fuente + ": vuelve al terminar", is_equal_approx(db(bus), reposo), db(bus))
		await tecla(KEY_R)
		await esperar(0.3)
		await tecla(KEY_E)
		await esperar(0.9)
		comprobar(fuente + ": vuelve al interrumpir", is_equal_approx(db(bus), reposo), db(bus))
		vista.comenzar(cuadro_de(juego, con_voz))
		await esperar(0.3)
		MenuConfiguracion.abrir()
		await esperar(0.9)
		comprobar(fuente + ": vuelve al pausar", is_equal_approx(db(bus), reposo), db(bus))
		var antes: float = lectura.narracion.get_playback_position()
		await esperar(0.3)
		comprobar(fuente + ": la voz no avanza en pausa", is_equal_approx(antes, lectura.narracion.get_playback_position()), antes)
		MenuConfiguracion.cerrar()
		await esperar(0.3)
		comprobar(fuente + ": la voz sigue al reanudar", lectura.narracion.playing and db(bus) < reposo - 5.0)
		Voz.guardar_toma(con_voz, tono(2.5, 660.0))
		MenuConfiguracion.editor_voz.voz_cambiada.emit(con_voz)
		await esperar(0.9)
		comprobar(fuente + ": sustituir detiene la anterior", not lectura.narracion.playing and is_equal_approx(db(bus), reposo))
		await tecla(KEY_ESCAPE)
	radio.apagar()
	await esperar(1.4)
	comprobar("apagar la radio devuelve la música", not Configuracion.reproductor.stream_paused and is_zero_approx(Configuracion.reproductor.volume_db))

	print("— Volúmenes en mínimo, medio y máximo (dB del bus)")
	var controles := {"general": &"Master", "musica": &"Musica", "voz": &"Voz", "efectos": &"Efectos"}
	for control in controles:
		var bus: StringName = controles[control]
		var valores := []
		for valor in [0.0, 0.5, 1.0]:
			Configuracion.call("establecer_volumen_" + control, valor)
			await get_tree().process_frame
			valores.append(db(bus))
			comprobar("%s %d %%" % [control, valor * 100], mudo(bus) == (valor == 0.0), "%s dB mudo=%s" % [db(bus), mudo(bus)])
		comprobar(control + " crece", valores[0] < valores[1] and valores[1] < valores[2])
	Configuracion.establecer_silencio(true)
	vista.comenzar(cuadro_de(juego, con_voz))
	await esperar(0.3)
	for control in controles:
		Configuracion.call("establecer_volumen_" + control, 1.0)
	comprobar("el silencio prevalece", mudo(&"Master") and Configuracion.silencio)
	await tecla(KEY_E)
	Configuracion.establecer_silencio(false)
	comprobar("quitar el silencio", not mudo(&"Master"))
	terminar()
