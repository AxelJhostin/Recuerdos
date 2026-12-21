extends Node3D

const Sonidos := preload("res://scripts/sonidos.gd")
## Puerta batiente de la sala. La hoja y su colisión giran sobre la bisagra.
@onready var puerta: AnimatableBody3D = $Puerta
@onready var umbral: Area3D = $Umbral
@onready var hoja: CollisionShape3D = $Puerta/HojaSolida

@onready var bisagra := puerta.position

const APERTURA := deg_to_rad(96.0)
const DURACION := 0.85
var abierta := false
var progreso := 0.0

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.physical_keycode != KEY_G:
		return
	for cuerpo in umbral.get_overlapping_bodies():
		if cuerpo is Jugadora and cuerpo.is_physics_processing() and not cuerpo.sentada:
			abierta = not abierta
			get_viewport().set_input_as_handled()
			return

func _physics_process(delta: float) -> void:
	var siguiente := move_toward(progreso, 1.0 if abierta else 0.0, delta / DURACION)
	if siguiente == progreso:
		return
	var angulo := APERTURA * smoothstep(0.0, 1.0, siguiente)
	var giro := Transform3D(Basis(Vector3.UP, angulo), bisagra)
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
