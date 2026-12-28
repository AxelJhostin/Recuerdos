extends Node3D
## Radio antigua de la sala. Con E se enciende, pasa a la siguiente canción y,
## después de la última, se apaga. Mientras suena, la música de fondo se apaga.
##
## Para añadir canciones, copia archivos MP3, OGG o WAV en la carpeta
## `audio/radio/` del proyecto, o arrástralos a «Canciones» en el Inspector.
## Si no hay ninguna, la radio toca la música de fondo del juego.

const EXTENSIONES := ["mp3", "ogg", "wav"]

## Canciones elegidas en el Inspector. Se suman a las de «carpeta».
@export var canciones: Array[AudioStream] = []
## Carpeta del proyecto de la que se cargan canciones automáticamente.
@export_dir var carpeta := "res://audio/radio"
## Brillo del dial cuando la radio está encendida.
@export_range(0.0, 8.0) var brillo_dial := 2.5

@onready var altavoz: AudioStreamPlayer3D = $Altavoz
@onready var luz: OmniLight3D = $Modelo/Luz
@onready var dial: MeshInstance3D = $Modelo/Dial

var lista: Array[AudioStream] = []
## -1 apagada; si no, índice de la canción que suena.
var actual := -1

func _ready() -> void:
	add_to_group(&"objetos_usables")
	altavoz.bus = Configuracion.BUS_EFECTOS
	lista.assign(canciones)
	_cargar_carpeta()
	if lista.is_empty():
		lista.append(load(Configuracion.MUSICA_PREDETERMINADA) as AudioStream)
	altavoz.finished.connect(_siguiente_automatica)
	_actualizar_aspecto()

func _exit_tree() -> void:
	# Si se sale del nivel con la radio encendida, vuelve la música de fondo.
	if actual >= 0:
		Configuracion.pausar_fondo(false)

## E: apagada → canción 1 → canción 2 → … → apagada.
func usar() -> void:
	if actual + 1 >= lista.size():
		apagar()
	else:
		_tocar(actual + 1)
		if actual == 0:
			get_tree().call_group(&"objetivos", &"registrar_evento", &"radio_encendida", {"nodo": self})

func apagar() -> void:
	if actual < 0:
		return
	actual = -1
	altavoz.stop()
	Configuracion.pausar_fondo(false)
	_actualizar_aspecto()
	get_tree().call_group(&"objetivos", &"registrar_evento", &"radio_apagada", {"nodo": self})

## Texto que muestra la guía cuando la radio es el objetivo.
func texto_uso() -> String:
	if actual < 0:
		return "E para encender la radio"
	var titulo := "Suena: " + _titulo(lista[actual])
	if actual + 1 >= lista.size():
		return titulo + "\nE para apagar la radio"
	return titulo + "\nE para cambiar de canción"

func _tocar(indice: int) -> void:
	actual = indice
	altavoz.stream = lista[indice]
	altavoz.play()
	Configuracion.pausar_fondo(true)
	_actualizar_aspecto()

func _siguiente_automatica() -> void:
	# Al terminar una canción sigue la próxima; la lista vuelve al principio.
	if actual >= 0:
		_tocar((actual + 1) % lista.size())

func _cargar_carpeta() -> void:
	if not DirAccess.dir_exists_absolute(carpeta):
		return
	var archivos := Array(ResourceLoader.list_directory(carpeta))
	archivos.sort()
	for archivo: String in archivos:
		if archivo.get_extension().to_lower() in EXTENSIONES:
			var cancion := load(carpeta.path_join(archivo)) as AudioStream
			if cancion and cancion not in lista:
				lista.append(cancion)

func _titulo(cancion: AudioStream) -> String:
	if cancion.resource_path.is_empty():
		return "Canción %d" % (actual + 1)
	return cancion.resource_path.get_file().get_basename().replace("_", " ").capitalize()

func _actualizar_aspecto() -> void:
	var encendida := actual >= 0
	luz.visible = encendida
	var material := dial.get_active_material(0) as StandardMaterial3D
	if material:
		material.emission_energy_multiplier = brillo_dial if encendida else 0.0
