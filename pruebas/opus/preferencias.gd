extends "res://pruebas/opus/prueba.gd"
## Bloque 2, puntos 1 y 2. Ejecutar tres veces en el mismo perfil:
## preferencias escribir → preferencias leer → preferencias leer
## y después: preferencias cambiar → preferencias cambiado

const VALORES := {"general": 0.91, "musica": 0.37, "voz": 0.64, "efectos": 0.18}

func imagen(i: int) -> String:
	var ruta := "user://origen_%d.png" % i
	var foto := Image.create(40 + i * 10, 60, false, Image.FORMAT_RGB8)
	foto.fill(Color.from_hsv(i / 8.0, 0.8, 0.8))
	foto.save_png(ruta)
	return ruta

func texto(i: int) -> String:
	return "Recuerdo n.º %d: niñez, corazón y «canción».\nSegunda línea \"entre comillas\" = [%d]" % [i, i]

func probar() -> void:
	match opcion(1):
		"escribir": await escribir()
		"leer": leer(-1)
		"cambiar": cambiar()
		"cambiado": leer(3)
		"restablecer": await restablecer()
	terminar()

func escribir() -> void:
	var menu := MenuConfiguracion
	comprobar("perfil vacío: valores iniciales", Configuracion.volumen_general == 1.0 and not Configuracion.silencio and Configuracion.imagenes.is_empty() and Configuracion.musica_personal.is_empty())
	menu.abrir()
	var barras := {"general": menu.deslizador_general, "musica": menu.deslizador_musica, "voz": menu.deslizador_voz, "efectos": menu.deslizador_efectos}
	for movida in barras:
		var antes := {}
		for otra in barras:
			antes[otra] = barras[otra].value
		barras[movida].value = VALORES[movida] * 100
		await get_tree().process_frame
		var intactas := true
		for otra in barras:
			if otra != movida:
				intactas = intactas and barras[otra].value == antes[otra] and is_equal_approx(Configuracion.get("volumen_" + otra), antes[otra] / 100.0)
		comprobar("mover %s no altera los demás" % movida, intactas)
	menu.casilla_silencio.button_pressed = true
	Configuracion.establecer_controles_grandes(true)
	tono(1.0).save_to_wav("user://origen.wav")
	comprobar("música", Configuracion.asignar_musica("user://origen.wav") == "")
	for i in Configuracion.CUADROS.size():
		var clave: String = Configuracion.CUADROS[i].clave
		comprobar("cuadro %d" % i, Configuracion.asignar_imagen(clave, imagen(i)) == "" and Voz.guardar_toma(clave, tono(0.6, 200.0 + i * 50)) == OK)
		menu.fichas[clave].descripcion.text = texto(i)
		menu.fichas[clave].descripcion.text_changed.emit()
		menu.fichas[clave].guardar.pressed.emit()
	menu.cerrar()

func leer(cambiado: int) -> void:
	for control in VALORES:
		comprobar("volumen " + control, is_equal_approx(Configuracion.get("volumen_" + control), VALORES[control]), Configuracion.get("volumen_" + control))
	comprobar("silencio, texto grande y música", Configuracion.silencio and mudo(&"Master") and Configuracion.controles_grandes and Configuracion.reproductor.stream is AudioStreamWAV)
	MenuConfiguracion.abrir()
	comprobar("el menú muestra lo guardado", MenuConfiguracion.deslizador_musica.value == 37 and MenuConfiguracion.casilla_silencio.button_pressed)
	MenuConfiguracion.cerrar()
	var rutas := {}
	for i in Configuracion.CUADROS.size():
		var clave: String = Configuracion.CUADROS[i].clave
		rutas[Voz.ruta(clave)] = true
		var textura := Configuracion.textura(clave)
		var voz: AudioStreamWAV = Voz.cargar(clave)
		if i == cambiado:
			comprobar("cuadro %d cambiado" % i, textura.get_width() == 333 and Configuracion.descripcion(clave) == "Texto nuevo" and is_equal_approx(voz.get_length(), 1.5))
		else:
			comprobar("cuadro %d conserva foto, texto y voz" % i, textura != null and textura.get_width() == 40 + i * 10 and Configuracion.descripcion(clave) == texto(i) and voz != null and voz.data == tono(0.6, 200.0 + i * 50).data)
	comprobar("ocho identificadores distintos", rutas.size() == 8)

func cambiar() -> void:
	var clave: String = Configuracion.CUADROS[3].clave
	var foto := Image.create(333, 100, false, Image.FORMAT_RGB8)
	foto.save_png("user://nueva.png")
	comprobar("cambiar foto, texto y voz", Configuracion.asignar_imagen(clave, "user://nueva.png") == "" and Voz.guardar_toma(clave, tono(1.5)) == OK)
	Configuracion.establecer_descripcion(clave, "Texto nuevo")

func restablecer() -> void:
	var claves: Array = Configuracion.CUADROS.map(func(d): return d.clave)
	MenuConfiguracion.abrir(MenuConfiguracion.PESTANA_CUADROS)
	var quitar: Button = MenuConfiguracion.fichas[claves[0]].quitar
	quitar.pressed.emit()
	comprobar("quitar una imagen pide confirmación", Configuracion.imagenes.size() == 8, quitar.text)
	await esperar(0.7)
	quitar.pressed.emit()
	comprobar("Predeterminada restaura una sola imagen y conserva texto y voz", not Configuracion.imagenes.has(claves[0]) and Configuracion.imagenes.size() == 7 and Configuracion.descripcion(claves[0]) == texto(0) and Voz.existe(claves[0]))
	comprobar("los originales siguen en su sitio", FileAccess.file_exists("user://origen_0.png") and FileAccess.file_exists("user://origen.wav"))
	var boton: Button = MenuConfiguracion.find_children("*", "Button", true, false).filter(func(b): return b.text == "Restablecer fotos y textos")[0]
	boton.pressed.emit()
	comprobar("restablecer todo pide confirmación", Configuracion.imagenes.size() == 7, "%d fotos, %d textos tras el primer clic" % [Configuracion.imagenes.size(), Configuracion.descripciones.size()])
	await esperar(0.7)
	boton.pressed.emit()
	comprobar("al confirmar borra fotos y textos y conserva voces", Configuracion.imagenes.is_empty() and Configuracion.descripciones.is_empty() and claves.all(func(c): return Voz.existe(c)))
	Configuracion.quitar_musica()
	comprobar("la música vuelve a la predeterminada sin borrar el original", Configuracion.musica_personal.is_empty() and FileAccess.file_exists("user://origen.wav"))
	MenuConfiguracion.cerrar()
