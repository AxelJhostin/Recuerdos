extends "res://pruebas/opus/prueba.gd"
## Bloque 1, punto 4: editor de voz. La señal del micrófono se simula con un
## tono enviado al bus de grabación. La copia de pruebas tiene desactivada la
## entrada de audio, así que el micrófono real nunca se abre.

var editor: Node
var clave: String

func grabar(audio: AudioStreamWAV, segundos := 0.9) -> void:
	await esperar(0.1) # Que el bus anterior termine de vaciarse, como al pulsar a mano.
	editor.grabar.pressed.emit()
	var falso := AudioStreamPlayer.new()
	falso.stream = audio
	falso.bus = Voz.BUS
	add_child(falso)
	falso.play()
	await esperar(segundos)
	editor.grabar.pressed.emit()
	falso.free()
	await get_tree().process_frame

## Con una grabación sin guardar, Esc pregunta y «Sí, salir sin guardar» la descarta.
func descartar() -> void:
	var habia: bool = editor.toma != null
	await tecla(KEY_ESCAPE)
	comprobar("volver pregunta antes de descartar", editor.visible and editor.toma != null and "sin guardarla" in editor.estado.text if habia else not editor.visible, editor.estado.text)
	if habia:
		await esperar(0.7)
		editor.descartar.pressed.emit()

func probar() -> void:
	comprobar("entrada de audio desactivada", not ProjectSettings.get_setting("audio/driver/enable_input"))
	editor = MenuConfiguracion.editor_voz
	clave = Configuracion.CUADROS[1].clave
	var ruta: String = Voz.ruta(clave)
	Voz.eliminar(clave)
	for desde in ["menú", "inspección"]:
		print("— Desde ", desde)
		var juego: Node
		if desde == "inspección":
			Voz.eliminar(clave)
			juego = await abrir_juego()
			juego.inspeccion.comenzar(cuadro_de(juego, clave))
		MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_CUADROS)
		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		comprobar("sin toma no hay nada que escuchar, guardar ni borrar", editor.escuchar.disabled and editor.guardar.disabled and editor.borrar.disabled)
		await grabar(tono(2.0))
		comprobar("toma con señal", editor.toma != null, editor.estado.text)
		editor.escuchar.pressed.emit()
		await esperar(0.2)
		comprobar("se indica qué suena", "Sonando la grabación nueva" in editor.estado.text, editor.estado.text)
		comprobar("preescucha suena una vez", editor.previa.playing and reproducciones_activas() == 1)
		comprobar("aún no se escribe", not Voz.existe(clave))
		await descartar()
		comprobar("Esc cancela solo el editor", not editor.visible and MenuConfiguracion.abierto() and not editor.previa.playing and not Voz.existe(clave))
		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		await grabar(tono(2.0))
		editor.guardar.pressed.emit()
		var primera := huella(ruta)
		comprobar("guardar escribe la voz", Voz.existe(clave) and not editor.visible)
		if juego:
			comprobar("la inspección carga la voz nueva", juego.inspeccion.lectura.narracion.stream != null and juego.inspeccion.lectura.repetir.visible)

		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		await grabar(tono(2.0, 880.0))
		await descartar()
		comprobar("cancelar conserva la anterior", huella(ruta) == primera)

		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		await grabar(tono(2.0, 440.0, 0.0))
		comprobar("toma silenciosa rechazada", editor.toma == null and "No se oyó nada" in editor.estado.text and huella(ruta) == primera, editor.estado.text)
		editor.grabar.pressed.emit()
		await esperar(0.7)
		comprobar("sin dispositivo se ve el estado de grabación", "Grabando" in editor.estado.text)
		await esperar(2.6)
		comprobar("a los 3 s sin señal avisa sin cortar", "No se oye nada" in editor.estado.text and editor.grabando, editor.estado.text)
		await tecla(KEY_ESCAPE)
		comprobar("Esc sin dispositivo sale", not editor.visible and not editor.grabando and AudioServer.get_bus_index(Voz.BUS) == -1 and huella(ruta) == primera)

		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		await grabar(tono(2.0, 880.0))
		await grabar(tono(2.0, 440.0, 0.0))
		comprobar("una toma muda no borra la toma por guardar", editor.toma != null)
		# Bloquea la escritura del archivo temporal con una carpeta del mismo nombre.
		var carpeta := ProjectSettings.globalize_path(ruta) + ".tmp.wav"
		DirAccess.make_dir_absolute(carpeta)
		editor.guardar.pressed.emit()
		comprobar("error de escritura conserva la anterior y avisa", huella(ruta) == primera and editor.visible and "No se pudo guardar" in editor.estado.text, editor.estado.text)
		DirAccess.remove_absolute(carpeta)
		editor.guardar.pressed.emit()
		comprobar("reintentar reemplaza", huella(ruta) != primera and not editor.visible)

		MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
		editor.borrar.pressed.emit()
		comprobar("borrar pide confirmación", Voz.existe(clave) and editor.confirmar_borrado)
		editor.borrar.pressed.emit()
		comprobar("un doble clic no borra", Voz.existe(clave) and editor.visible)
		await esperar(0.7)
		editor.borrar.pressed.emit()
		comprobar("confirmar borra", not Voz.existe(clave) and not editor.visible)
		if juego:
			comprobar("la inspección retira la voz", juego.inspeccion.lectura.narracion.stream == null and not juego.inspeccion.lectura.repetir.visible)
		MenuConfiguracion.cerrar()

	print("— Avisos durante la grabación y con el sonido apagado")
	MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_CUADROS)
	MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
	editor.grabar.pressed.emit()
	var voz_falsa := AudioStreamPlayer.new()
	voz_falsa.stream = tono(1.0)
	voz_falsa.bus = Voz.BUS
	add_child(voz_falsa)
	voz_falsa.play()
	await esperar(3.4)
	comprobar("con señal no avisa aunque luego haya una pausa", "Pulsa Detener" in editor.estado.text, editor.estado.text)
	editor.grabar.pressed.emit()
	voz_falsa.free()
	Configuracion.establecer_silencio(true)
	editor.escuchar.pressed.emit()
	await get_tree().process_frame
	comprobar("explica por qué no se oye", "sonido está apagado" in editor.estado.text, editor.estado.text)
	await descartar()
	MenuConfiguracion.cerrar()
	Voz.guardar_toma(clave, tono(1.0))
	var nivel := get_tree().current_scene
	nivel.inspeccion.terminar()
	await get_tree().process_frame
	nivel.inspeccion.comenzar(cuadro_de(nivel, clave))
	comprobar("la lectura avisa del sonido apagado", "Sonido apagado" in nivel.inspeccion.lectura.repetir.text)
	MenuConfiguracion.abrir()
	Configuracion.establecer_silencio(false)
	MenuConfiguracion.cerrar()
	await get_tree().process_frame
	comprobar("al activarlo indica que suena", "Voz sonando" in nivel.inspeccion.lectura.repetir.text, nivel.inspeccion.lectura.repetir.text)
	await esperar(1.2)
	comprobar("al terminar ofrece repetir", nivel.inspeccion.lectura.repetir.text == "R · Repetir voz")
	Voz.eliminar(clave)

	print("— Grabar durante el fundido de la radio")
	var escena := get_tree().current_scene
	escena.inspeccion.terminar()
	var radio: Node3D = escena.get_node("Objetos/Recuerdos/Radio antigua")
	radio.usar()
	await esperar(0.1)
	MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_CUADROS)
	MenuConfiguracion._abrir_voz(clave, "Recuerdo familiar 1")
	await grabar(tono(2.0), 1.1)
	await descartar()
	MenuConfiguracion.cerrar()
	comprobar("con la radio encendida la música sigue detenida", Configuracion.reproductor.stream_paused, "volumen %s dB" % Configuracion.reproductor.volume_db)
	radio.apagar()
	await esperar(1.4)
	comprobar("al apagarla vuelve la música", not Configuracion.reproductor.stream_paused and is_zero_approx(Configuracion.reproductor.volume_db))
	terminar()
