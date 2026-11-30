extends SpringArm3D

@export_range(0.001, 0.02) var sensibilidad := 0.006
@export_range(1.0, 30.0) var suavidad_seguimiento := 12.0
@export_range(1.0, 30.0) var suavidad_giro := 16.0
@export var altura := 1.4

@onready var jugadora: CharacterBody3D = get_parent()
var objetivo_giro := Vector2(-0.12, 0.0)
var arrastrando := false

func _ready() -> void:
	top_level = true
	global_position = jugadora.global_position + Vector3.UP * altura
	rotation = Vector3(objetivo_giro.x, objetivo_giro.y, 0.0)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		arrastrando = event.pressed
	elif event is InputEventMouseMotion and arrastrando:
		objetivo_giro.y -= event.screen_relative.x * sensibilidad
		objetivo_giro.x = clampf(objetivo_giro.x - event.screen_relative.y * sensibilidad, -0.75, 0.35)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		arrastrando = false

func _process(delta: float) -> void:
	var suavizado := 1.0 - exp(-suavidad_seguimiento * delta)
	global_position = global_position.lerp(jugadora.global_position + Vector3.UP * altura, suavizado)
	var giro := 1.0 - exp(-suavidad_giro * delta)
	rotation.x = lerp_angle(rotation.x, objetivo_giro.x, giro)
	rotation.y = lerp_angle(rotation.y, objetivo_giro.y, giro)
