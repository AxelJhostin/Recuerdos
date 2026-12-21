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
var toma: AudioStreamWAV
var grabando := false
var musica_pausada := false
var inicio := 0
var confirmar_borrado := false

static func ruta(id: String) -> String:
	return CARPETA.path_join(id.get_file().get_basename() + ".wav")

static func existe(id: String) -> bool:
	return FileAccess.file_exists(ruta(id))

static func cargar(id: String) -> AudioStreamWAV:
	return AudioStreamWAV.load_from_file(ruta(id)) if existe(id) else null

static func eliminar(id: String) -> Error:
	if not existe(id):
		return OK
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta(id)))

static func guardar_toma(id: String, audio: AudioStreamWAV) -> Error:
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARPETA))
	if error != OK:
		return error
	var destino := ProjectSettings.globalize_path(ruta(id))
	var temporal := destino + ".tmp.wav"
	error = audio.save_to_wav(temporal)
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
	volver = menu._boton("Cancelar", menu.TINTA)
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
	previa.finished.connect(_actualizar)

func abrir(id: String, nombre: String, texto: String) -> void:
	clave = id
	titulo.text = "Voz de " + nombre
	lectura.text = texto if not texto.strip_edges().is_empty() else "Puedes contar el recuerdo con tus propias palabras."
	lectura.scroll_to_line(0)
	estado.text = "Hasta 2 minutos. Guardar voz también guarda la descripción en este dispositivo."
	_actualizar()
	show()
	grabar.grab_focus()

func _actualizar() -> void:
	confirmar_borrado = false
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
	micro.bus = BUS
	micro.stream = AudioStreamMicrophone.new()
	musica_pausada = Configuracion.reproductor.stream_paused
	Configuracion.reproductor.stream_paused = true
	grabando = true
	registro.set_recording_active(true)
	micro.play()
	inicio = Time.get_ticks_msec()
	set_process(true)
	_actualizar()

func _process(_delta: float) -> void:
	var segundos := int((Time.get_ticks_msec() - inicio) / 1000.0)
	estado.text = "● Grabando   %02d:%02d / 02:00    Pulsa Detener al terminar." % [segundos / 60, segundos % 60]
	if segundos >= LIMITE:
		_detener(true)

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
	Configuracion.reproductor.stream_paused = musica_pausada
	if revisar:
		var audio := registro.get_recording()
		if _hay_senal(audio):
			toma = audio
			estado.text = "Escucha la toma y guarda la voz o vuelve a grabar. Se reemplazará la voz anterior al guardar."
		else:
			estado.text = "No se detectó sonido. Revisa el micrófono y los permisos. Se conserva la toma anterior."
	registro = null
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
	else:
		previa.stream = toma if toma != null else cargar(clave)
		if previa.stream != null:
			previa.play()
		else:
			estado.text = "No se pudo leer la voz. Intenta grabarla de nuevo."
	_actualizar()

func _guardar() -> void:
	if guardar_toma(clave, toma) != OK:
		estado.text = "No se pudo guardar la voz. Revisa el espacio disponible e intenta de nuevo."
		return
	voz_cambiada.emit(clave)
	_salir(true)

func _borrar() -> void:
	previa.stop()
	escuchar.text = "Escuchar"
	if not confirmar_borrado:
		confirmar_borrado = true
		borrar.text = "Confirmar borrado"
		estado.text = "¿Borrar definitivamente la voz de este cuadro?"
		return
	if eliminar(clave) != OK:
		estado.text = "No se pudo borrar la voz."
		return
	voz_cambiada.emit(clave)
	cancelar()

func cancelar() -> void:
	_salir(false)

func _salir(guardada: bool) -> void:
	_detener(false)
	previa.stop()
	previa.stream = null
	toma = null
	hide()
	terminado.emit(clave, guardada)

func _exit_tree() -> void:
	_detener(false)
	previa.stop()
