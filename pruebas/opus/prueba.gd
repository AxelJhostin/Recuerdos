extends Node
## Utilidades comunes. Cada prueba hereda de aquí y define probar().
## Solo usa tonos e imágenes sintéticos.

const Voz := preload("res://scripts/voz_cuadro.gd")
const JUEGO := "res://node_3d.tscn"
var correctas := 0
var fallos := PackedStringArray()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	await probar()

func probar() -> void:
	pass

func opcion(posicion: int, defecto := "") -> String:
	var argumentos := OS.get_cmdline_user_args()
	return argumentos[posicion] if argumentos.size() > posicion else defecto

func comprobar(nombre: String, valor: bool, detalle: Variant = "") -> void:
	if valor:
		correctas += 1
		print("  ok    ", nombre, "  ", detalle)
	else:
		fallos.append(nombre)
		print("  FALLO ", nombre, "  ", detalle)

func resumen() -> void:
	print("RESULTADO %d correctas, %d fallos" % [correctas, fallos.size()])
	for fallo in fallos:
		print("  · ", fallo)

func terminar() -> void:
	resumen()
	# Mismo cierre que la X de la ventana, para vigilar también los recursos.
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)

func esperar(segundos: float) -> void:
	# Reloj real: un fotograma lento no debe acortar la espera.
	var fin := Time.get_ticks_msec() + int(segundos * 1000)
	while Time.get_ticks_msec() < fin:
		await get_tree().process_frame

func tecla(codigo: Key, mayus := false) -> void:
	for pulsada in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.shift_pressed = mayus
		evento.pressed = pulsada
		Input.parse_input_event(evento)
		await get_tree().process_frame
	await get_tree().process_frame

## Tono de 16 bits. Amplitud 0 produce una toma silenciosa.
static func tono(segundos := 1.0, hercios := 440.0, amplitud := 0.5) -> AudioStreamWAV:
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = 44100
	var datos := PackedByteArray()
	datos.resize(int(segundos * 44100) * 2)
	for i in datos.size() / 2:
		datos.encode_s16(i * 2, int(sin(TAU * hercios * i / 44100.0) * 32767.0 * amplitud))
	audio.data = datos
	return audio

func db(bus: StringName) -> float:
	return snappedf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)), 0.01)

func mudo(bus: StringName) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus))

## Mayor pico medido en el bus durante el intervalo.
func pico(bus: StringName, segundos := 0.4) -> float:
	var mayor := -200.0
	var fin := Time.get_ticks_msec() + int(segundos * 1000)
	while Time.get_ticks_msec() < fin:
		await get_tree().process_frame
		var indice := AudioServer.get_bus_index(bus)
		mayor = maxf(mayor, AudioServer.get_bus_peak_volume_left_db(indice, 0))
	return snappedf(mayor, 0.1)

func huella(ruta: String) -> String:
	return FileAccess.get_md5(ruta) if FileAccess.file_exists(ruta) else "(no existe)"

func abrir_juego(personaje := "Abuelita") -> Node:
	Partida.personaje = personaje
	get_tree().change_scene_to_file(JUEGO)
	await get_tree().scene_changed
	await esperar(0.3)
	return get_tree().current_scene

func cuadro_de(juego: Node, clave: String) -> Node3D:
	for nodo in juego.get_node("Objetos/Cuadros").get_children():
		if nodo.scene_file_path == clave:
			return nodo
	return null

func reproducciones_activas() -> int:
	var total := 0
	for audio in get_tree().get_nodes_in_group(&"narraciones"):
		total += 1 if audio.playing else 0
	return total
