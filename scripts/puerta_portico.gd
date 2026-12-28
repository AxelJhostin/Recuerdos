extends Node3D

const Sonidos := preload("res://scripts/sonidos.gd")
## Puerta batiente de la sala. La hoja y su colisión giran sobre la bisagra.
@onready var puerta: AnimatableBody3D = $Puerta
@onready var umbral: Area3D = $Umbral
@onready var hoja: CollisionShape3D = $Puerta/HojaSolida

@onready var bisagra := puerta.position

const APERTURA := deg_to_rad(96.0)
const DURACION := 0.85
var sentido := 1.0
var abierta := false
var progreso := 0.0

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.physical_keycode != KEY_G:
		return
	for cuerpo in umbral.get_overlapping_bodies():
		if cuerpo is Jugadora and cuerpo.is_physics_processing() and not cuerpo.sentada:
			# Abrir alejando la hoja del personaje. Mantener el mismo arco
			# si se invierte la marcha antes de cerrar del todo.
			if progreso == 0.0:
				sentido = -1.0 if to_local(cuerpo.global_position).z > bisagra.z else 1.0
			abierta = not abierta
			get_viewport().set_input_as_handled()
			return

func _giro(apertura: float) -> Transform3D:
	var angulo := sentido * APERTURA * smoothstep(0.0, 1.0, apertura)
	return Transform3D(Basis(Vector3.UP, angulo), bisagra)

func restaurar(datos: Dictionary) -> void:
	var avance: Variant = datos.get("progreso")
	if not (avance is float or avance is int) or not is_finite(avance) or avance < 0 or avance > 1:
		return
	if not datos.get("abierta") is bool or datos.get("sentido") not in [-1.0, 1.0]:
		return
	abierta = datos.abierta
	sentido = datos.sentido
	progreso = avance
	# Aplicar la pose sin barrer al personaje desde la posición cerrada.
	puerta.transform = _giro(progreso)

func _physics_process(delta: float) -> void:
	var siguiente := move_toward(progreso, 1.0 if abierta else 0.0, delta / DURACION)
	if siguiente == progreso:
		return
	var giro := _giro(siguiente)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = hoja.shape
	consulta.transform = global_transform * giro * hoja.transform
	consulta.collision_mask = umbral.collision_mask
	if not get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty():
		return
	if progreso == 0.0:
		Sonidos.accion(self, Sonidos.ABRIR)
	elif siguiente == 0.0:
		Sonidos.accion(self, Sonidos.CERRAR)
	progreso = siguiente
	puerta.transform = giro
