extends "res://scripts/puerta_portico.gd"
## Conexión de ejemplo, SOLO para pruebas. Reproduce lo que Codex debe aplicar en
## puerta_portico.gd: el giro, el obstáculo y los sonidos siguen siendo suyos.

var gesto: Node
## Quién pulsa G. En el juego sale de umbral.get_overlapping_bodies().
var cuerpo: Node3D
var derecha_ocupada := false
var izquierda_ocupada := false
## Falso para comprobar que todo funciona sin la velocidad aconsejada.
var con_ritmo := true
var bloqueada := false

func _unhandled_key_input(_evento: InputEvent) -> void:
	pass

## Antes de pedir una aproximación, el sentido del giro ya debe ser el definitivo.
func fijar_sentido() -> void:
	if progreso == 0.0:
		sentido = -1.0 if to_local(cuerpo.global_position).z > bisagra.z else 1.0

func pulsar() -> bool:
	fijar_sentido()
	abierta = not abierta
	return gesto.iniciar(self, abierta, derecha_ocupada, izquierda_ocupada)

func _physics_process(delta: float) -> void:
	if gesto.esperando_contacto():
		return
	var antes := progreso
	super(delta * (gesto.ritmo() if con_ritmo else 1.0))
	var destino := 1.0 if abierta else 0.0
	bloqueada = progreso == antes and progreso != destino
	gesto.actualizar_progreso(progreso, bloqueada)
	if progreso == destino and antes != destino:
		gesto.terminar()
