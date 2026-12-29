extends "res://pruebas/opus/prueba.gd"
## Archivos sintéticos y utilidades de las pruebas de música. Los MP3 y OGG son
## copias de los sonidos del proyecto; los WAV, tonos generados.

const Biblio := preload("res://scripts/musica/biblioteca.gd")
const ORIGEN := "user://origen/"
var biblioteca := Configuracion.canciones

## Deja el perfil sin biblioteca, como la primera vez.
func vaciar() -> void:
	biblioteca.bloqueada = false
	if not biblioteca.canciones.is_empty():
		biblioteca.restablecer()
	biblioteca.olvidar_retiradas()
	for archivo in [Biblio.ARCHIVO, Biblio.COPIA, Biblio.RESPALDO]:
		DirAccess.remove_absolute(archivo)

func cancion(nombre: String, segundos := 3.0, hercios := 440.0) -> String:
	DirAccess.make_dir_recursive_absolute(ORIGEN)
	var ruta := ORIGEN + nombre
	match nombre.get_extension().to_lower():
		"mp3": copiar("res://audio/musica_fondo.mp3", ruta)
		"ogg": copiar("res://audio/acciones/patio.ogg", ruta)
		_: tono(segundos, hercios, 0.3).save_to_wav(ruta)
	return ruta

func copiar(origen: String, destino: String) -> void:
	escribir(destino, FileAccess.get_file_as_bytes(origen))

func escribir(ruta: String, bytes: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute(ruta.get_base_dir())
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	archivo.store_buffer(bytes)
	archivo.close()

func nombres(lista: Object = biblioteca) -> Array:
	return lista.canciones.map(func(c): return c.nombre)

func agregar(nombre: String, segundos := 3.0, hercios := 440.0) -> String:
	var motivo: String = biblioteca.agregar(cancion(nombre, segundos, hercios))
	return biblioteca.canciones[-1].id if motivo.is_empty() else ""

## Equivale a reiniciar el juego: lee el disco con una biblioteca nueva.
func releer() -> Object:
	var nueva := Biblio.new()
	nueva.cargar()
	return nueva

func radio_de(juego: Node) -> Node3D:
	return juego.get_node("Objetos/Recuerdos/Radio antigua")

## Coloca al personaje frente a la radio hasta que sea el objetivo de E.
func acercarse(juego: Node) -> bool:
	var radio := radio_de(juego)
	juego.jugadora.global_position = Vector3(2.6, juego.jugadora.global_position.y, 2.65)
	juego.jugadora.personaje.rotation.y = PI / 2
	await esperar(0.7)
	for i in 6:
		if radio.panel.es_objetivo():
			return true
		await tecla(KEY_TAB)
		await esperar(0.25)
	return radio.panel.es_objetivo()

func inventario(carpetas := ["user://canciones", "user://voces", "user://cuadros"]) -> Dictionary:
	var datos := {}
	for carpeta in carpetas:
		if DirAccess.dir_exists_absolute(carpeta):
			for archivo in DirAccess.get_files_at(carpeta):
				datos[carpeta.path_join(archivo)] = huella(carpeta.path_join(archivo))
	for archivo in [Biblio.ARCHIVO, "user://configuracion.cfg"]:
		datos[archivo] = huella(archivo)
	return datos

func clic(control: Control) -> void:
	# Un botón que actúa al pulsar puede desaparecer antes de soltar.
	var punto := get_viewport().get_screen_transform() * control.get_global_transform_with_canvas() * (control.size / 2)
	for pulsado in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = punto
		evento.global_position = evento.position
		evento.pressed = pulsado
		Input.parse_input_event(evento)
		await esperar(0.08)

func foco() -> Control:
	return get_viewport().gui_get_focus_owner()
