extends Node3D
## La hoja corre por la cara exterior del muro y deja libre el umbral.
@onready var puerta: AnimatableBody3D = $Puerta
@onready var umbral: Area3D = $Umbral

func _physics_process(delta: float) -> void:
	var destino := 1.65 if umbral.has_overlapping_bodies() else 0.0
	puerta.position.x = move_toward(puerta.position.x, destino, 3.8 * delta)
