extends Node
## Los reproductores pertenecen a la escena y respetan su pausa.
const PASOS := [
	preload("res://audio/acciones/paso1.wav"),
	preload("res://audio/acciones/paso2.wav"),
	preload("res://audio/acciones/paso3.wav"),
]
const SENTARSE := preload("res://audio/acciones/sentarse.wav")
const LEVANTARSE := preload("res://audio/acciones/levantarse.wav")
const RECOGER := preload("res://audio/acciones/recoger.wav")
const COLOCAR := preload("res://audio/acciones/colocar.wav")
const TOMAR_MARCO := preload("res://audio/acciones/tomar_marco.wav")
const DEVOLVER_MARCO := preload("res://audio/acciones/devolver_marco.wav")
const ABRIR := preload("res://audio/acciones/abrir.wav")
const CERRAR := preload("res://audio/acciones/cerrar.wav")

static func accion(origen: Node, clip: AudioStream) -> void:
	var audio := AudioStreamPlayer.new()
	audio.bus = Configuracion.BUS_EFECTOS
	audio.stream = clip
	audio.finished.connect(audio.queue_free)
	origen.add_child(audio)
	audio.play()

static func ambiente(padre: Node3D) -> void:
	# Centrado entre la mesa del patio y la pérgola. Se desvanece hacia la sala.
	var patio := AudioStreamPlayer3D.new()
	patio.name = "BrisaYAves"
	patio.bus = Configuracion.BUS_EFECTOS
	patio.stream = preload("res://audio/acciones/patio.ogg")
	patio.position = Vector3(0, 2.5, -10)
	patio.unit_size = 6.0
	patio.max_distance = 17.0
	patio.max_db = -8.0
	patio.volume_db = -9.0
	padre.add_child(patio)
	patio.play()
