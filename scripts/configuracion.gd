extends Node
## Autoload «Configuracion». Guarda las preferencias del jugador entre partidas:
## las imágenes elegidas para los cuadros, el volumen y la música de fondo.
## Todo lo que no se configura usa el valor predeterminado del juego.

signal cuadro_cambiado(clave: String)
signal descripcion_cambiada(clave: String)
signal guia_cambiada
signal musica_cambiada

const ARCHIVO := "user://configuracion.cfg"
const CARPETA_IMAGENES := "user://cuadros"
const MUSICA_PREDETERMINADA := "res://audio/musica_fondo.mp3"
const BUS_MUSICA := &"Musica"
const BUS_VOZ := &"Voz"
const BUS_EFECTOS := &"Efectos"
const LADO_MAXIMO := 2048
const EXTENSIONES_IMAGEN := ["png", "jpg", "jpeg", "webp", "bmp", "tga", "svg"]
const EXTENSIONES_MUSICA := ["mp3", "ogg", "wav"]
## Decibelios con los que se apaga la música de fondo mientras suena la radio.
const FONDO_SILENCIADO_DB := -40.0

## Cuadros configurables. La clave es la escena del cuadro, así cada instancia
## de esa escena muestra la misma imagen.
const CUADROS := [
	{"clave": "res://objetos/cuadros/portarretrato_fotografia_familiar.tscn", "nombre": "Portarretrato familiar"},
	{"clave": "res://objetos/cuadros/recuerdo_familiar_cuadro_01.tscn", "nombre": "Recuerdo familiar 1"},
	{"clave": "res://objetos/cuadros/recuerdo_familiar_cuadro_02.tscn", "nombre": "Recuerdo familiar 2"},
	{"clave": "res://objetos/cuadros/recuerdo_familiar_cuadro_03.tscn", "nombre": "Recuerdo familiar 3"},
	{"clave": "res://objetos/cuadros/recuerdo_familiar_cuadro_04.tscn", "nombre": "Recuerdo familiar 4"},
	{"clave": "res://objetos/cuadros/recuerdo_familiar_cuadro_05.tscn", "nombre": "Recuerdo familiar 5"},
	{"clave": "res://objetos/cuadros/dibujo_de_los_hijos_casa.tscn", "nombre": "Dibujo de la casa"},
	{"clave": "res://objetos/cuadros/dibujo_de_los_hijos_familia.tscn", "nombre": "Dibujo de la familia"},
]

# Con 0,8 × 0,6 la música sonaba muy baja. Al 100 % suena el doble (+6 dB);
# el nivel anterior equivale ahora al deslizador de música a la mitad.
var volumen_general := 1.0
var volumen_musica := 1.0
var volumen_voz := 1.0
var volumen_efectos := 1.0
var controles_grandes := false
var silencio := false
## clave del cuadro -> ruta en user:// de la copia de la imagen elegida.
var imagenes: Dictionary = {}
## Texto del recuerdo escrito por el jugador para cada marco.
var descripciones: Dictionary = {}
## Ruta en user:// de la canción elegida; vacía para la predeterminada.
var musica_personal := ""

var reproductor: AudioStreamPlayer
var _texturas: Dictionary = {}
var _fondo_pausado := false
var _atenuacion := 0.0
var _fundido: Tween
var _archivo := ConfigFile.new()
var _cerrando := false
## Resultado del último guardar(). El menú lo consulta para avisar.
var error_guardado := OK
var _musica_ilegible := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	for bus in [BUS_MUSICA, BUS_EFECTOS, BUS_VOZ]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var indice := AudioServer.bus_count - 1
			AudioServer.set_bus_name(indice, bus)
			AudioServer.set_bus_send(indice, &"Master")
	# Levanta la voz suave sin amplificar en la misma medida los picos fuertes.
	var voz := AudioServer.get_bus_index(BUS_VOZ)
	var compresor := AudioEffectCompressor.new()
	compresor.threshold = -18.0
	compresor.ratio = 4.0
	compresor.gain = 12.0
	compresor.attack_us = 500.0
	compresor.release_ms = 160.0
	AudioServer.add_bus_effect(voz, compresor)
	AudioServer.add_bus_effect(voz, AudioEffectLimiter.new())
	_cargar()
	reproductor = AudioStreamPlayer.new()
	reproductor.bus = BUS_MUSICA
	add_child(reproductor)
	_aplicar_volumen()
	_poner_musica()

func _exit_tree() -> void:
	# Libera la reproducción al cerrar el juego para no dejar el stream vivo.
	reproductor.stop()
	reproductor.stream = null

func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_WM_CLOSE_REQUEST and not _cerrando:
		_cerrar_ventana()

## Al cerrar con la X, detiene el audio y espera a que el servidor lo libere.
## Lo hace al mezclar, así que se cuentan mezclas en lugar de un tiempo fijo.
func _cerrar_ventana() -> void:
	_cerrando = true
	get_tree().paused = true
	for tipo in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for audio in get_tree().root.find_children("*", tipo, true, false):
			audio.stop()
	var limite := Time.get_ticks_msec() + 500
	var mezclas := 0
	var anterior := AudioServer.get_time_since_last_mix()
	while mezclas < 3 and Time.get_ticks_msec() < limite:
		await get_tree().process_frame
		var actual := AudioServer.get_time_since_last_mix()
		if actual < anterior:
			mezclas += 1
		anterior = actual
	get_tree().quit()

# --- Cuadros -----------------------------------------------------------------

## Textura elegida para el cuadro, o null si usa la imagen predeterminada.
func textura(clave: String) -> Texture2D:
	if not imagenes.has(clave):
		return null
	if not _texturas.has(clave):
		var imagen := Image.load_from_file(imagenes[clave])
		if imagen == null or imagen.is_empty():
			push_warning("No se pudo leer la imagen de %s; se usa la predeterminada." % clave)
			# Se conserva la referencia: guardar otro ajuste no debe perder la foto.
			_texturas[clave] = null
			return null
		imagen.generate_mipmaps()
		_texturas[clave] = ImageTexture.create_from_image(imagen)
	return _texturas[clave]

## Copia la imagen elegida dentro de user:// para que siga disponible aunque se
## mueva o borre el archivo original. Devuelve un mensaje de error o "".
func asignar_imagen(clave: String, ruta: String) -> String:
	if ruta.get_extension().to_lower() not in EXTENSIONES_IMAGEN:
		return "Ese archivo no sirve. Elige una foto PNG, JPG o WEBP."
	var imagen := Image.load_from_file(ruta)
	if imagen == null or imagen.is_empty():
		return "No se pudo abrir la imagen."
	var lado := maxi(imagen.get_width(), imagen.get_height())
	if lado > LADO_MAXIMO:
		var factor := float(LADO_MAXIMO) / lado
		imagen.resize(roundi(imagen.get_width() * factor), roundi(imagen.get_height() * factor), Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(CARPETA_IMAGENES)
	var destino := "%s/%s.png" % [CARPETA_IMAGENES, clave.get_file().get_basename()]
	if imagen.save_png(destino) != OK:
		return "No se pudo guardar la imagen."
	imagenes[clave] = destino
	_texturas.erase(clave)
	guardar()
	cuadro_cambiado.emit(clave)
	return "" if error_guardado == OK else "La imagen se ve ahora, pero no se pudo guardar. Revisa si queda espacio."

func quitar_imagen(clave: String) -> void:
	if not imagenes.has(clave):
		return
	DirAccess.remove_absolute(imagenes[clave])
	imagenes.erase(clave)
	_texturas.erase(clave)
	guardar()
	cuadro_cambiado.emit(clave)

func restablecer_cuadros() -> void:
	for clave in imagenes.keys():
		quitar_imagen(clave)
	for clave in descripciones.keys():
		establecer_descripcion(clave, "")

func descripcion(clave: String) -> String:
	return str(descripciones.get(clave, ""))

func establecer_descripcion(clave: String, texto: String) -> void:
	var limpio := texto.strip_edges()
	if limpio.is_empty():
		descripciones.erase(clave)
	else:
		descripciones[clave] = limpio
	guardar()
	descripcion_cambiada.emit(clave)

# --- Sonido ------------------------------------------------------------------

func establecer_volumen_general(valor: float) -> void:
	volumen_general = clampf(valor, 0.0, 1.0)
	_aplicar_volumen()
	guardar()

func establecer_volumen_musica(valor: float) -> void:
	volumen_musica = clampf(valor, 0.0, 1.0)
	_aplicar_volumen()
	guardar()

func establecer_volumen_voz(valor: float) -> void:
	volumen_voz = clampf(valor, 0.0, 1.0)
	_aplicar_volumen()
	guardar()

func establecer_volumen_efectos(valor: float) -> void:
	volumen_efectos = clampf(valor, 0.0, 1.0)
	_aplicar_volumen()
	guardar()

func fuente_lectura() -> int:
	if get_window().size.x < 1000:
		return 24 if controles_grandes else 20
	return 21 if controles_grandes else 17

func establecer_controles_grandes(valor: bool) -> void:
	controles_grandes = valor
	guardar()
	guia_cambiada.emit()

func establecer_silencio(valor: bool) -> void:
	silencio = valor
	_aplicar_volumen()
	guardar()

func asignar_musica(ruta: String) -> String:
	var extension := ruta.get_extension().to_lower()
	if extension not in EXTENSIONES_MUSICA:
		return "Ese archivo no sirve. Elige una canción MP3, OGG o WAV."
	if _cargar_audio(ruta) == null:
		return "No se pudo abrir la canción."
	var destino := "user://musica_personal." + extension
	# La canción anterior se retira solo cuando la nueva ya está en su sitio.
	var temporal := "user://musica_nueva." + extension
	var error := DirAccess.copy_absolute(ruta, temporal)
	if error == OK:
		error = DirAccess.rename_absolute(temporal, destino)
	if error != OK:
		DirAccess.remove_absolute(temporal)
		return "No se pudo guardar la canción."
	var anterior := musica_personal
	musica_personal = destino
	guardar()
	_poner_musica()
	if error_guardado != OK:
		return "La canción suena ahora, pero no se pudo guardar. Revisa si queda espacio."
	if anterior != destino and FileAccess.file_exists(anterior):
		DirAccess.remove_absolute(anterior)
	return ""

func quitar_musica() -> void:
	if musica_personal.is_empty():
		return
	DirAccess.remove_absolute(musica_personal)
	musica_personal = ""
	guardar()
	_poner_musica()

func nombre_musica() -> String:
	if _musica_ilegible:
		return "La original (no se pudo abrir tu canción)"
	return "La original" if musica_personal.is_empty() else "Tu canción (%s)" % musica_personal.get_extension().to_upper()

## Indica si una narración sonaría sin oírse, para explicarlo en pantalla.
func voz_apagada() -> bool:
	return silencio or volumen_general <= 0.0 or volumen_voz <= 0.0

func _aplicar_volumen() -> void:
	var maestro := AudioServer.get_bus_index(&"Master")
	AudioServer.set_bus_volume_db(maestro, linear_to_db(maxf(volumen_general, 0.0001)))
	AudioServer.set_bus_mute(maestro, silencio or volumen_general <= 0.0)
	var voz := AudioServer.get_bus_index(BUS_VOZ)
	AudioServer.set_bus_volume_db(voz, linear_to_db(maxf(volumen_voz, 0.0001)))
	AudioServer.set_bus_mute(voz, volumen_voz <= 0.0)
	_mezclar_fondo()

func _process(delta: float) -> void:
	# Incluye la vista previa durante la pausa y descarta la lectura pausada.
	var objetivo := 0.0
	if volumen_voz > 0.0 and not silencio:
		for audio: AudioStreamPlayer in get_tree().get_nodes_in_group(&"narraciones"):
			if audio.playing and not audio.stream_paused and audio.can_process():
				objetivo = 1.0
				break
	if _atenuacion != objetivo:
		_atenuacion = move_toward(_atenuacion, objetivo, delta / (0.12 if objetivo > 0.0 else 0.7))
		_mezclar_fondo()

func _mezclar_fondo() -> void:
	# El volumen del reproductor queda libre para el fundido propio de la radio.
	var musica := AudioServer.get_bus_index(BUS_MUSICA)
	AudioServer.set_bus_volume_db(musica, linear_to_db(maxf(volumen_musica, 0.0001)) - 9.0 - 18.0 * _atenuacion)
	AudioServer.set_bus_mute(musica, volumen_musica <= 0.0)
	# Junto a la radio, una voz suave necesita más margen que sobre la música.
	var efectos := AudioServer.get_bus_index(BUS_EFECTOS)
	AudioServer.set_bus_volume_db(efectos, linear_to_db(maxf(volumen_efectos, 0.0001)) - 24.0 * _atenuacion)
	AudioServer.set_bus_mute(efectos, volumen_efectos <= 0.0)

func _poner_musica() -> void:
	var stream: AudioStream = null
	_musica_ilegible = false
	if not musica_personal.is_empty():
		stream = _cargar_audio(musica_personal)
		if stream == null:
			push_warning("No se pudo cargar la canción personal; se usa la predeterminada.")
			_musica_ilegible = true
	if stream == null:
		stream = (load(MUSICA_PREDETERMINADA) as AudioStream).duplicate()
	_repetir(stream)
	reproductor.stream = stream
	reproductor.play()
	reproductor.stream_paused = _fondo_pausado
	musica_cambiada.emit()

## La radio de la sala llama a esta función: la música de fondo se apaga con
## un fundido mientras la radio suena y vuelve al apagarla.
func pausar_fondo(pausar: bool) -> void:
	if pausar == _fondo_pausado or reproductor == null:
		return
	_fondo_pausado = pausar
	if _fundido:
		_fundido.kill()
	_fundido = create_tween()
	if pausar:
		_fundido.tween_property(reproductor, "volume_db", FONDO_SILENCIADO_DB, 0.8)
		_fundido.tween_callback(func() -> void: reproductor.stream_paused = true)
	else:
		reproductor.stream_paused = false
		_fundido.tween_property(reproductor, "volume_db", 0.0, 1.2)

func _cargar_audio(ruta: String) -> AudioStream:
	if not FileAccess.file_exists(ruta):
		return null
	match ruta.get_extension().to_lower():
		"mp3": return AudioStreamMP3.load_from_file(ruta)
		"ogg": return AudioStreamOggVorbis.load_from_file(ruta)
		"wav": return AudioStreamWAV.load_from_file(ruta)
	return null

func _repetir(stream: AudioStream) -> void:
	if stream is AudioStreamMP3 or stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)

# --- Archivo -----------------------------------------------------------------

func guardar() -> void:
	_archivo.set_value("interfaz", "controles_grandes", controles_grandes)
	_archivo.set_value("sonido", "volumen_voz", volumen_voz)
	_archivo.set_value("sonido", "volumen_efectos", volumen_efectos)
	_archivo.set_value("sonido", "volumen_general", volumen_general)
	_archivo.set_value("sonido", "volumen_musica", volumen_musica)
	_archivo.set_value("sonido", "silencio", silencio)
	_archivo.set_value("sonido", "musica_personal", musica_personal)
	_archivo.set_value("cuadros", "imagenes", imagenes)
	_archivo.set_value("cuadros", "descripciones", descripciones)
	var temporal := ARCHIVO + ".tmp"
	var error := _archivo.save(temporal)
	if error == OK:
		error = DirAccess.rename_absolute(temporal, ARCHIVO)
	error_guardado = error
	if error != OK:
		push_error("No se pudieron guardar las preferencias: " + error_string(error))

func _cargar() -> void:
	var error := _archivo.load(ARCHIVO)
	if error != OK:
		if error != ERR_FILE_NOT_FOUND:
			# El próximo guardado lo reemplazaría; se aparta para poder recuperarlo.
			DirAccess.copy_absolute(ARCHIVO, ARCHIVO + ".respaldo")
		return
	volumen_general = _leer_volumen("volumen_general")
	volumen_musica = _leer_volumen("volumen_musica")
	volumen_voz = _leer_volumen("volumen_voz")
	volumen_efectos = _leer_volumen("volumen_efectos")
	controles_grandes = _leer("interfaz", "controles_grandes", false)
	silencio = _leer("sonido", "silencio", false)
	musica_personal = _leer("sonido", "musica_personal", "")
	imagenes = _solo_textos(_leer("cuadros", "imagenes", {}))
	descripciones = _solo_textos(_leer("cuadros", "descripciones", {}))

## Un valor ausente o de otro tipo se sustituye sin afectar a los demás.
func _leer(seccion: String, clave: String, defecto: Variant) -> Variant:
	var valor: Variant = _archivo.get_value(seccion, clave, defecto)
	return valor if typeof(valor) == typeof(defecto) else defecto

func _solo_textos(datos: Dictionary) -> Dictionary:
	var validos := {}
	for clave in datos:
		if clave is String and datos[clave] is String:
			validos[clave] = datos[clave]
	return validos

func _leer_volumen(clave: String) -> float:
	var valor: Variant = _archivo.get_value("sonido", clave, 1.0)
	if valor is float or valor is int:
		return clampf(valor, 0.0, 1.0)
	return 1.0
