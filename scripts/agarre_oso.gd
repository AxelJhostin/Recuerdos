extends Node3D

@onready var oso: Node3D = $Osito_Innerscene
@onready var area_oso: Area3D = $Osito_Innerscene/AreaOso
@onready var zona_interaccion: Area3D = $"Jugadora/Abuelitaclase/Zona cara"
@onready var punto_agarre: Marker3D = $Jugadora/Abuelitaclase/Abuelita/Skeleton3D/AgarreMano/PuntoAgarre
@onready var anim_personaje: AnimationPlayer = $Jugadora/Abuelitaclase/AnimationPlayer
@onready var indicacion: Label = $Interfaz/Indicacion

var oso_agarrado: bool = false

func _ready() -> void:
	$Jugadora/SoporteCamara/Camera3D.make_current()
	zona_interaccion.area_entered.connect(_actualizar_indicacion, CONNECT_DEFERRED)
	zona_interaccion.area_exited.connect(_actualizar_indicacion, CONNECT_DEFERRED)
	area_oso.input_event.connect(_on_area_oso_input_event)
	anim_personaje.play("Armature|greet_02_001")
	_actualizar_indicacion()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo and event.physical_keycode == KEY_E:
			agarrar_oso.call_deferred()

func agarrar_oso() -> void:
	if oso_agarrado or not zona_interaccion.overlaps_area(area_oso):
		return
	# Conserva el tamaño del oso y lo une al punto que sigue la mano.
	oso.reparent(punto_agarre, true)
	oso.global_position = punto_agarre.global_position
	oso_agarrado = true
	area_oso.input_ray_pickable = false
	area_oso.set_deferred("monitorable", false)
	_actualizar_indicacion()

func _on_area_oso_input_event(_camera: Node, event: InputEvent,
		_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			agarrar_oso.call_deferred()

func _actualizar_indicacion(_area: Area3D = null) -> void:
	if not is_inside_tree() or not zona_interaccion.is_inside_tree():
		return
	var detalles := PackedStringArray(["Flechas para caminar"])
	if oso_agarrado:
		detalles.append("Oso recogido")
	elif zona_interaccion.overlaps_area(area_oso):
		detalles.append("E o clic sobre el oso para recogerlo")
	var cercano: Area3D = null
	var distancia_minima := INF
	for area in zona_interaccion.get_overlapping_areas():
		if not area.is_inside_tree() or not area.is_in_group("objetos_detectables"):
			continue
		var distancia := zona_interaccion.global_position.distance_squared_to(area.global_position)
		if distancia < distancia_minima:
			cercano = area
			distancia_minima = distancia
	if cercano:
		detalles.append("Cerca de " + str(cercano.get_parent().name))
	indicacion.text = "\n".join(detalles)
