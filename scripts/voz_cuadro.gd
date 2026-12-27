extends VBoxContainer
## Editor de una narración. Solo se escribe en disco al confirmar la toma.
signal voz_cambiada(clave: String)
signal terminado(clave: String, guardar_texto: bool)

const LIMITE := 120
const CARPETA := "user://voces"
const BUS := &"MicrofonoCuadros"

var clave := ""
var titulo := Label.new()
var lectura := RichTextLabel.new()
var estado := Label.new()
var grabar: Button
var escuchar: Button
var guardar: Button
var borrar: Button
var volver: Button
var micro := AudioStreamPlayer.new()
var previa := AudioStreamPlayer.new()
var registro: AudioEffectRecord
var escucha: AudioEffectCapture
var toma: AudioStreamWAV
var grabando := false
var inicio := 0
var confirmar_borrado := false
var confirmar_descarte := false
var _se_oye := false
var _pregunta_en := 0

## Segundos sin señal antes de avisar durante la grabación.
const ESPERA_SENAL := 3
## Pulsar deprisa no debe preguntar y confirmar un borrado a la vez. Cada
## pulsación adelantada reinicia la espera.
const PAUSA_CONFIRMAR := 600

static func ruta(id: String) -> String:
	return CARPETA.path_join(id.get_file().get_basename() + ".wav")

static func existe(id: String) -> bool:
	if FileAccess.file_exists(ruta(id)):
		return true
	# En Windows, un cierre a mitad del reemplazo deja solo el archivo temporal.
	var temporal := ruta(id) + ".tmp.wav"
	return _completa(temporal) and DirAccess.rename_absolute(temporal, ruta(id)) == OK

## Null si no hay voz o si el archivo no contiene sonido.
static func cargar(id: String) -> AudioStreamWAV:
	var audio := AudioStreamWAV.load_from_file(ruta(id)) if existe(id) else null
	return audio if audio != null and audio.get_length() > 0.0 else null

## El tamaño anunciado al principio del WAV debe coincidir con el real. Godot no
## avisa si el disco se llena mientras escribe.
static func _completa(archivo_wav: String) -> bool:
	if not FileAccess.file_exists(archivo_wav):
		return false
	var archivo := FileAccess.open(archivo_wav, FileAccess.READ)
	if archivo == null or archivo.get_length() <= 44:
		return false
	archivo.seek(4)
	return archivo.get_32() + 8 == archivo.get_length()

static func eliminar(id: String) -> Error:
	if not existe(id):
		return OK
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta(id) + ".tmp.wav"))
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta(id)))

static func guardar_toma(id: String, audio: AudioStreamWAV) -> Error:
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARPETA))
	if error != OK:
		return error
	var destino := ProjectSettings.globalize_path(ruta(id))
	var temporal := destino + ".tmp.wav"
	error = audio.save_to_wav(temporal)
	if error == OK and not _completa(temporal):
		error = ERR_FILE_CANT_WRITE
	if error == OK:
		error = DirAccess.rename_absolute(temporal, destino)
	if error != OK:
		DirAccess.remove_absolute(temporal)
	return error

func construir(menu: CanvasLayer) -> void:
	hide()
	set_process(false)
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	titulo.add_theme_font_size_override("font_size", 20)
	add_child(titulo)
	lectura.size_flags_vertical = SIZE_EXPAND_FILL
	lectura.add_theme_color_override("default_color", menu.TINTA)
	lectura.add_theme_font_size_override("normal_font_size", 19)
	lectura.focus_mode = FOCUS_ALL
	lectura.add_theme_stylebox_override("focus", menu.FOCO)
	var papel: StyleBoxFlat = menu._estilo(Color("#fff9ed"), 10)
	papel.set_content_margin_all(12)
	lectura.add_theme_stylebox_override("normal", papel)
	add_child(lectura)
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(estado)
	var fila := HFlowContainer.new()
	fila.add_theme_constant_override("h_separation", 8)
	add_child(fila)
	grabar = menu._boton("Grabar", menu.VERDE)
	escuchar = menu._boton("Escuchar", menu.VERDE)
	guardar = menu._boton("Guardar voz", menu.VERDE)
	borrar = menu._boton("Borrar voz", menu.NARANJA)
	volver = menu._boton("Volver", menu.TINTA)
	for boton in [grabar, escuchar, guardar, borrar, volver]:
		fila.add_child(boton)
	grabar.pressed.connect(_alternar_grabacion)
	escuchar.pressed.connect(_escuchar)
	guardar.pressed.connect(_guardar)
	borrar.pressed.connect(_borrar)
	volver.pressed.connect(cancelar)
	add_child(micro)
	previa.bus = Configuracion.BUS_VOZ
	previa.add_to_group(&"narraciones")
	add_child(previa)
	previa.finished.connect(func():
		_actualizar()
		_mostrar_situacion())

func abrir(id: String, nombre: String, texto: String) -> void:
	clave = id
	titulo.text = "Voz de " + nombre
	lectura.text = texto if not texto.strip_edges().is_empty() else "Puedes contar el recuerdo con tus propias palabras."
	lectura.scroll_to_line(0)
	_mostrar_situacion()
	_actualizar()
	show()
	grabar.grab_focus()

func _mostrar_situacion() -> void:
	_colorear(false)
	if toma != null:
		estado.text = "Grabación lista. Escúchala y pulsa Guardar voz."
		if existe(clave):
			estado.text += " Reemplazará la voz anterior."
	elif existe(clave):
		estado.text = "Este cuadro ya tiene una voz guardada."
	else:
		estado.text = "Puedes grabar hasta 2 minutos. Al guardar la voz también se guarda el texto."

func _colorear(aviso: bool) -> void:
	if aviso:
		estado.add_theme_color_override("font_color", MenuConfiguracion.ROJO)
	else:
		estado.remove_theme_color_override("font_color")

func _actualizar() -> void:
	confirmar_borrado = false
	confirmar_descarte = false
	volver.text = "Volver"
	grabar.text = "Detener" if grabando else "Grabar"
	escuchar.text = "Parar audio" if previa.playing else "Escuchar"
	escuchar.disabled = grabando or (toma == null and not existe(clave))
	guardar.disabled = grabando or toma == null
	borrar.text = "Borrar voz"
	borrar.disabled = grabando or not existe(clave) or toma != null

func _alternar_grabacion() -> void:
	if grabando:
		_detener(true)
		return
	previa.stop()
	# El bus aislado recibe solo el micrófono. Se silencia su salida para evitar eco.
	var indice := AudioServer.bus_count
	registro = AudioEffectRecord.new()
	registro.format = AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus()
	AudioServer.set_bus_name(indice, BUS)
	AudioServer.set_bus_mute(indice, true)
	AudioServer.add_bus_effect(indice, registro)
	escucha = AudioEffectCapture.new()
	AudioServer.add_bus_effect(indice, escucha)
	micro.bus = BUS
	micro.stream = AudioStreamMicrophone.new()
	Configuracion.reproductor.stream_paused = true
	grabando = true
	_se_oye = false
	_colorear(true)
	registro.set_recording_active(true)
	micro.play()
	inicio = Time.get_ticks_msec()
	set_process(true)
	_actualizar()

func _process(_delta: float) -> void:
	var segundos := int((Time.get_ticks_msec() - inicio) / 1000.0)
	if not _se_oye:
		_se_oye = _llega_sonido()
	var consejo := "Pulsa Detener al terminar."
	if not _se_oye and segundos >= ESPERA_SENAL:
		consejo = "No se oye nada. Revisa el micrófono."
	estado.text = "● Grabando   %02d:%02d de 02:00   %s" % [segundos / 60, segundos % 60, consejo]
	if segundos >= LIMITE:
		_detener(true)

## El bus está silenciado y no informa de su nivel; se leen las muestras.
func _llega_sonido() -> bool:
	var muestras := escucha.get_buffer(escucha.get_frames_available())
	for i in range(0, muestras.size(), 8):
		if absf(muestras[i].x) > 0.003 or absf(muestras[i].y) > 0.003:
			return true
	return false

func _detener(revisar: bool) -> void:
	if not grabando:
		return
	set_process(false)
	grabando = false
	registro.set_recording_active(false)
	micro.stop()
	micro.stream = null
	var indice := AudioServer.get_bus_index(BUS)
	if indice > 0:
		AudioServer.remove_bus(indice)
	# La radio pudo terminar de apagar la música mientras se grababa.
	Configuracion.reproductor.stream_paused = Configuracion._fondo_pausado
	if revisar:
		var audio := registro.get_recording()
		if _hay_senal(audio):
			toma = audio
			_mostrar_situacion()
		else:
			_colorear(true)
			estado.text = "No se oyó nada. Revisa el micrófono y su permiso en el equipo."
			if toma != null or existe(clave):
				estado.text += " Tu grabación anterior sigue aquí."
	registro = null
	escucha = null
	_actualizar()

static func _hay_senal(audio: AudioStreamWAV) -> bool:
	if audio == null or audio.get_length() < 0.4:
		return false
	var pcm := audio.data
	var muestras := 0
	for i in range(0, pcm.size() - 1, 22):
		if absi(pcm.decode_s16(i)) > 100:
			muestras += 1
			if muestras >= 80:
				return true
	return false

func _escuchar() -> void:
	if previa.playing:
		previa.stop()
		_mostrar_situacion()
	else:
		previa.stream = toma if toma != null else cargar(clave)
		if previa.stream != null:
			previa.play()
			_colorear(Configuracion.voz_apagada())
			estado.text = "▶ Sonando " + ("la grabación nueva." if toma != null else "la voz guardada.")
			if Configuracion.voz_apagada():
				estado.text += " No se oye porque el sonido está apagado."
		else:
			_colorear(true)
			estado.text = "No se pudo abrir la voz. Grábala de nuevo."
	_actualizar()

func _guardar() -> void:
	if guardar_toma(clave, toma) != OK:
		_colorear(true)
		estado.text = "No se pudo guardar la voz. Revisa si queda espacio y prueba otra vez."
		return
	voz_cambiada.emit(clave)
	_salir(true)

func _borrar() -> void:
	previa.stop()
	escuchar.text = "Escuchar"
	if not confirmar_borrado:
		confirmar_borrado = true
		_pregunta_en = Time.get_ticks_msec()
		borrar.text = "Sí, borrar"
		_colorear(true)
		estado.text = "¿Borrar la voz de este cuadro? No se podrá recuperar."
		return
	if Time.get_ticks_msec() - _pregunta_en < PAUSA_CONFIRMAR:
		_pregunta_en = Time.get_ticks_msec()
		return
	if eliminar(clave) != OK:
		_colorear(true)
		estado.text = "No se pudo borrar la voz. Prueba otra vez."
		return
	voz_cambiada.emit(clave)
	cancelar()

## Con una grabación sin guardar pregunta antes de descartarla.
func cancelar() -> void:
	_detener(true)
	if toma == null:
		_salir(false)
	elif not confirmar_descarte:
		previa.stop()
		_actualizar()
		confirmar_descarte = true
		_pregunta_en = Time.get_ticks_msec()
		volver.text = "Sí, descartar"
		_colorear(true)
		estado.text = "Tu grabación no está guardada. ¿Quieres descartarla?"
		guardar.grab_focus()
	elif Time.get_ticks_msec() - _pregunta_en < PAUSA_CONFIRMAR:
		_pregunta_en = Time.get_ticks_msec()
	else:
		_salir(false)

func _salir(guardada: bool) -> void:
	_detener(false)
	_colorear(false)
	previa.stop()
	previa.stream = null
	toma = null
	hide()
	terminado.emit(clave, guardada)

func _exit_tree() -> void:
	_detener(false)
	previa.stop()
