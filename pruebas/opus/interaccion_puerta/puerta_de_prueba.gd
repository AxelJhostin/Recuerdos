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

## Los pasos previos: G los empieza y la hoja espera. Si no hay buen sitio, o
## algo corta el camino, la puerta se mueve igual que siempre.
const TIEMPO_PASOS := 1.6
var llegada := {}
var tiempo_pasos := 0.0

func pulsar_acercando(valido := Callable()) -> void:
	if not llegada.is_empty() or gesto.esta_activo() or progreso not in [0.0, 1.0]:
		soltar_pasos()
		pulsar()
		return
	fijar_sentido()
	llegada = gesto.aproximacion(self, not abierta, derecha_ocupada, izquierda_ocupada, 1.3, valido)
	if llegada.is_empty():
		pulsar()
		return
	tiempo_pasos = 0.0
	cuerpo.gesticulando = true
	if cuerpo.global_position.distance_to(llegada.posicion) > 0.1:
		cuerpo.animaciones.play(cuerpo.anim_caminar, 0.12)

func soltar_pasos() -> void:
	if not llegada.is_empty():
		llegada = {}
		cuerpo.velocity = Vector3.ZERO
		cuerpo.gesticulando = false
		cuerpo.quedarse_quieta()

func _dar_pasos(delta: float) -> void:
	tiempo_pasos += delta
	var falta: Vector3 = llegada.posicion - cuerpo.global_position
	falta.y = 0.0
	var cerca := falta.length() < 0.02
	# Mirar por donde camina y, en el último tramo, hacia el pomo.
	var rumbo: float = llegada.giro if falta.length() < 0.35 else atan2(falta.x, falta.z)
	cuerpo.personaje.rotation.y = rotate_toward(cuerpo.personaje.rotation.y, rumbo, delta * 4.5)
	cuerpo.velocity = Vector3.ZERO if cerca else falta.normalized() * minf(cuerpo.velocidad, falta.length() / delta)
	cuerpo.move_and_slide()
	if cerca and cuerpo.animaciones.current_animation == cuerpo.anim_caminar:
		cuerpo.quedarse_quieta()
	var orientado := absf(angle_difference(cuerpo.personaje.rotation.y, llegada.giro)) < 0.02
	if cerca and orientado or tiempo_pasos > TIEMPO_PASOS:
		soltar_pasos()
		pulsar()

func _physics_process(delta: float) -> void:
	if not llegada.is_empty():
		_dar_pasos(delta)
		return
	if gesto.esperando_contacto():
		return
	var antes := progreso
	super(delta * (gesto.ritmo() if con_ritmo else 1.0))
	var destino := 1.0 if abierta else 0.0
	bloqueada = progreso == antes and progreso != destino
	gesto.actualizar_progreso(progreso, bloqueada)
	if progreso == destino and antes != destino:
		gesto.terminar()
