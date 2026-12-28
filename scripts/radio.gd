extends Node3D
## Radio antigua de la sala. Con E se enciende y se apaga. Mientras suena, el
## panel cercano permite cambiar de canción y la música de fondo se apaga.
##
## Toca las canciones de la familia (Configuración → Radio). Si no hay ninguna,
## toca las del juego: los MP3, OGG o WAV de `audio/radio/` y los arrastrados a
## «Canciones» en el Inspector. Sin ellos, la música de fondo original.

const EXTENSIONES := ["mp3", "ogg", "wav"]
const Voz := preload("res://scripts/voz_cuadro.gd")
const PanelRadio := preload("res://scripts/musica/panel_radio.gd")
## Metros a los que se presenta el recuerdo de una canción. Más lejos, una voz
## que no viene de ningún sitio podría desconcertar.
const DISTANCIA_RECUERDO := 6.0
## Segundos de música antes de la voz, para reconocer la canción.
const ESPERA_VOZ := 2.0

signal cambio

## Canciones del juego elegidas en el Inspector. Se suman a las de «carpeta».
@export var canciones: Array[AudioStream] = []
## Carpeta del proyecto de la que se cargan canciones automáticamente.
@export_dir var carpeta := "res://audio/radio"
## Brillo del dial cuando la radio está encendida.
@export_range(0.0, 8.0) var brillo_dial := 2.5

@onready var altavoz: AudioStreamPlayer3D = $Altavoz
@onready var luz: OmniLight3D = $Modelo/Luz
@onready var dial: MeshInstance3D = $Modelo/Dial

## {"id", "titulo"} para las de la familia; {"audio", "titulo"} para las del juego.
var lista: Array[Dictionary] = []
## -1 apagada; si no, índice de la canción que suena.
var actual := -1
## Voz de la familia sobre la canción. Cede ante la de un cuadro u objeto.
var narracion := AudioStreamPlayer.new()
var espera := Timer.new()
var panel: CanvasLayer
var _originales: Array[Dictionary] = []
var _ultima := 0
var _inicio := 0
var _fallos := 0
var _lista_cambiada := false
## Canciones cuyo recuerdo ya se presentó en esta visita a la casa.
var _presentadas := {}

func _ready() -> void:
	add_to_group(&"objetos_usables")
	altavoz.bus = Configuracion.BUS_RADIO
	_cargar_originales()
	_preparar_lista()
	altavoz.finished.connect(_siguiente_automatica)
	narracion.bus = Configuracion.BUS_VOZ
	narracion.add_to_group(&"narraciones")
	narracion.add_to_group(Configuracion.NARRACION_SECUNDARIA)
	narracion.finished.connect(func():
		_registrar(&"voz_finalizada")
		cambio.emit())
	add_child(narracion)
	espera.one_shot = true
	espera.timeout.connect(_narrar)
	add_child(espera)
	panel = PanelRadio.new()
	panel.radio = self
	add_child(panel)
	Configuracion.canciones.cambiada.connect(_al_cambiar_lista)
	MenuConfiguracion.editor_voz.voz_cambiada.connect(_al_cambiar_voz)
	_actualizar_aspecto()

func _exit_tree() -> void:
	narracion.stop()
	narracion.stream = null
	# Si se sale del nivel con la radio encendida, vuelve la música de fondo.
	if actual >= 0:
		Configuracion.pausar_fondo(false)

func _notification(aviso: int) -> void:
	# La lista se cambia en Configuración, con el juego en pausa.
	if aviso == NOTIFICATION_UNPAUSED and _lista_cambiada:
		_aplicar_lista.call_deferred()

# --- Uso ---------------------------------------------------------------------

## E: enciende o apaga.
func usar() -> void:
	if actual >= 0:
		apagar()
		return
	if not _tocar_desde(_ultima, 1):
		return
	get_tree().call_group(&"objetivos", &"registrar_evento", &"radio_encendida", {"nodo": self})

func apagar() -> void:
	if actual < 0:
		return
	actual = -1
	altavoz.stop()
	altavoz.stream = null
	_callar()
	Configuracion.pausar_fondo(false)
	_actualizar_aspecto()
	get_tree().call_group(&"objetivos", &"registrar_evento", &"radio_apagada", {"nodo": self})

func siguiente() -> void:
	if actual >= 0 and not _tocar_desde(actual + 1, 1):
		apagar()

func anterior() -> void:
	if actual >= 0 and not _tocar_desde(actual - 1, -1):
		apagar()

## Texto que muestra la guía cuando la radio es el objetivo.
func texto_uso() -> String:
	return "E para encender la radio" if actual < 0 else "E para apagar la radio"

func titulo() -> String:
	return lista[actual].titulo if actual >= 0 else ""

## Identificador de la canción que suena si es de la familia; si no, vacío.
func id_actual() -> String:
	return lista[actual].get("id", "") if actual >= 0 else ""

# --- Recuerdo de la canción --------------------------------------------------

func texto_recuerdo() -> String:
	return Configuracion.descripcion(id_actual()) if not id_actual().is_empty() else ""

func hay_voz() -> bool:
	return not id_actual().is_empty() and Voz.existe(id_actual())

## R: vuelve a mostrar el texto y a contar el recuerdo de la canción actual.
func repetir_recuerdo() -> void:
	if texto_recuerdo().is_empty() and not hay_voz():
		return
	espera.stop()
	_mostrar_texto()
	_narrar()

## Cada recuerdo se presenta solo una vez por visita, la primera vez que su
## canción empieza con el personaje cerca. Después queda disponible con R.
func _presentar() -> void:
	var id := id_actual()
	if id.is_empty() or _presentadas.has(id) or not _se_oye_cerca():
		return
	if texto_recuerdo().is_empty() and not hay_voz() or Configuracion.hay_narracion():
		return
	_presentadas[id] = true
	_mostrar_texto()
	if hay_voz():
		espera.start(ESPERA_VOZ)

func _mostrar_texto() -> void:
	if not texto_recuerdo().is_empty():
		panel.mostrar_texto()
		_registrar(&"descripcion_mostrada")

func _narrar() -> void:
	# La voz de un cuadro o un objeto siempre va primero.
	if actual < 0 or Configuracion.hay_narracion():
		return
	narracion.stream = Voz.cargar(id_actual()) if hay_voz() else null
	if narracion.stream:
		narracion.play()
		_registrar(&"voz_iniciada")
	cambio.emit()

func _callar() -> void:
	panel.dejar_de_leer()
	espera.stop()
	narracion.stop()
	narracion.stream = null

func _registrar(evento: StringName) -> void:
	if actual >= 0:
		Objetivos.registrar_evento(evento, {"cuadro_id": id_actual()})

func _se_oye_cerca() -> bool:
	var oyente := get_tree().current_scene.get("jugadora") as Node3D if get_tree().current_scene else null
	return oyente == null or oyente.global_position.distance_to(global_position) <= DISTANCIA_RECUERDO

func _al_cambiar_voz(clave: String) -> void:
	if clave == id_actual():
		_callar()
		cambio.emit()

# --- Reproducción ------------------------------------------------------------

## Busca desde «indice» la primera canción que se pueda abrir. Recorre la lista
## una sola vez. Si ninguna de la familia se abre, recurre a las del juego.
func _tocar_desde(indice: int, sentido: int) -> bool:
	for paso in lista.size():
		var i := posmod(indice + sentido * paso, lista.size())
		var audio := _audio(lista[i])
		if audio:
			_tocar(i, audio)
			return true
	if lista != _originales:
		push_warning("No se pudo abrir ninguna canción de la familia; la radio toca las del juego.")
		lista = _originales
		return _tocar_desde(0, 1)
	return false

func _audio(cancion: Dictionary) -> AudioStream:
	# Con una sola canción no hace falta volver a leerla del disco.
	if actual >= 0 and actual < lista.size() and lista[actual] == cancion and altavoz.stream:
		return altavoz.stream
	return cancion.audio if cancion.has("audio") else Configuracion.canciones.cargar_audio(cancion.id)

func _tocar(indice: int, audio: AudioStream) -> void:
	_callar()
	actual = indice
	_ultima = indice
	_inicio = Time.get_ticks_msec()
	altavoz.stream = audio
	altavoz.play()
	Configuracion.pausar_fondo(true)
	_actualizar_aspecto()
	_presentar()

func _siguiente_automatica() -> void:
	if actual < 0:
		return
	# Un archivo que se abre pero no suena termina enseguida. Si les pasa a
	# todos, la radio se apaga en lugar de saltar sin parar.
	_fallos = _fallos + 1 if Time.get_ticks_msec() - _inicio < 500 else 0
	if _fallos >= lista.size() or not _tocar_desde(actual + 1, 1):
		_fallos = 0
		apagar()

# --- Lista -------------------------------------------------------------------

func _preparar_lista() -> void:
	var familiares: Array[Dictionary] = []
	for cancion in Configuracion.canciones.canciones:
		familiares.append({"id": cancion.id, "titulo": cancion.nombre})
	lista = _originales if familiares.is_empty() else familiares

func _al_cambiar_lista() -> void:
	_lista_cambiada = true
	if not get_tree().paused:
		_aplicar_lista()

## Sigue sonando la misma canción si continúa en la lista, aunque cambie de sitio.
func _aplicar_lista() -> void:
	if not _lista_cambiada:
		return
	_lista_cambiada = false
	var sonaba := id_actual()
	var encendida := actual >= 0
	_preparar_lista()
	_ultima = clampi(_ultima, 0, lista.size() - 1)
	if not encendida:
		return
	for i in lista.size():
		if not sonaba.is_empty() and lista[i].get("id", "") == sonaba:
			actual = i
			_ultima = i
			cambio.emit()
			return
	actual = _ultima
	altavoz.stream = null
	if not _tocar_desde(_ultima if not sonaba.is_empty() else 0, 1):
		apagar()

func _cargar_originales() -> void:
	var audios: Array[AudioStream] = []
	audios.assign(canciones.filter(func(cancion): return cancion != null))
	if DirAccess.dir_exists_absolute(carpeta):
		var archivos := Array(ResourceLoader.list_directory(carpeta))
		archivos.sort()
		for archivo: String in archivos:
			if archivo.get_extension().to_lower() in EXTENSIONES:
				var cancion := load(carpeta.path_join(archivo)) as AudioStream
				if cancion and cancion not in audios:
					audios.append(cancion)
	if audios.is_empty():
		audios.append(load(Configuracion.MUSICA_PREDETERMINADA) as AudioStream)
	for i in audios.size():
		_originales.append({"audio": audios[i], "titulo": _titulo(audios[i], i)})

func _titulo(cancion: AudioStream, indice: int) -> String:
	if cancion.resource_path == Configuracion.MUSICA_PREDETERMINADA:
		return "Música de la casa"
	if cancion.resource_path.is_empty():
		return "Canción %d" % (indice + 1)
	return cancion.resource_path.get_file().get_basename().replace("_", " ").capitalize()

func _actualizar_aspecto() -> void:
	var encendida := actual >= 0
	luz.visible = encendida
	var material := dial.get_active_material(0) as StandardMaterial3D
	if material:
		material.emission_energy_multiplier = brillo_dial if encendida else 0.0
	cambio.emit()
