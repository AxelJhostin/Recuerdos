extends Node3D
## Interacciones del nivel: recoger y soltar el oso, y sentarse en los muebles.
##   E  recoge el oso cuando está al alcance o lo suelta si ya está en la mano.
##   Q  suelta el objeto que se lleva en la mano.
##   F  se sienta en el mueble cercano (grupo «asientos») o se levanta.
##   Las flechas también levantan al personaje.

## Distancia por delante del personaje a la que cae el objeto soltado.
@export_range(0.2, 1.5) var distancia_soltar := 0.45

@onready var jugadora: Jugadora = $Jugadora
@onready var oso: Node3D = $Osito_Innerscene
@onready var area_oso: Area3D = $Osito_Innerscene/AreaOso
@onready var indicacion: Label = $Interfaz/Indicacion

var zona_interaccion: Area3D
var punto_agarre: Marker3D
var oso_agarrado: bool = false
var _escala_oso := Vector3.ONE

func _ready() -> void:
	# El script de la Jugadora ya cambió el modelo si se eligió otro personaje,
	# así que las referencias del personaje se toman desde ella.
	zona_interaccion = jugadora.zona_interaccion
	punto_agarre = jugadora.punto_agarre
	_escala_oso = oso.global_basis.get_scale()
	$Jugadora/SoporteCamara/Camera3D.make_current()
	zona_interaccion.area_entered.connect(_actualizar_indicacion, CONNECT_DEFERRED)
	zona_interaccion.area_exited.connect(_actualizar_indicacion, CONNECT_DEFERRED)
	area_oso.input_event.connect(_on_area_oso_input_event)
	jugadora.reproducir("saludo")
	_actualizar_indicacion()

func _unhandled_key_input(event: InputEvent) -> void:
	var tecla := event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	match tecla.physical_keycode:
		KEY_E:
			if oso_agarrado:
				soltar_oso.call_deferred()
			else:
				agarrar_oso.call_deferred()
		KEY_Q:
			soltar_oso.call_deferred()
		KEY_F:
			alternar_sentarse.call_deferred()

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

func soltar_oso() -> void:
	if not oso_agarrado:
		return
	var personaje: Node3D = jugadora.personaje
	var frente := personaje.global_basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length_squared() > 0.0001 else Vector3.BACK
	var punto := jugadora.global_position + frente * distancia_soltar
	punto.y = _altura_suelo(punto, jugadora.global_position.y)
	oso.reparent(self, true)
	# Queda de pie, mirando en la misma dirección que el personaje.
	oso.global_transform = Transform3D(
		Basis(Vector3.UP, atan2(frente.x, frente.z)).scaled(_escala_oso), punto)
	oso_agarrado = false
	area_oso.input_ray_pickable = true
	area_oso.set_deferred("monitorable", true)
	_actualizar_indicacion.call_deferred()

func alternar_sentarse() -> void:
	if jugadora.sentada:
		jugadora.levantarse()
	else:
		var asiento := _asiento_cercano()
		if asiento:
			jugadora.sentarse(asiento)
	_actualizar_indicacion()

## Busca la superficie bajo «punto» (suelo, mesa…) en la capa del entorno sólido.
func _altura_suelo(punto: Vector3, por_defecto: float) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(
		punto + Vector3.UP * 1.2, punto + Vector3.DOWN * 2.0, 1)
	consulta.exclude = [jugadora.get_rid()]
	var choque := get_world_3d().direct_space_state.intersect_ray(consulta)
	return choque.position.y if choque else por_defecto

func _asiento_cercano() -> Node3D:
	var cercano: Area3D = null
	var distancia_minima := INF
	for area in zona_interaccion.get_overlapping_areas():
		if not area.is_inside_tree() or not area.is_in_group("asientos"):
			continue
		var distancia := zona_interaccion.global_position.distance_squared_to(area.global_position)
		if distancia < distancia_minima:
			cercano = area
			distancia_minima = distancia
	return cercano.get_parent() as Node3D if cercano else null

func _on_area_oso_input_event(_camera: Node, event: InputEvent,
		_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			agarrar_oso.call_deferred()

func _actualizar_indicacion(_area: Area3D = null) -> void:
	if not is_inside_tree() or not zona_interaccion.is_inside_tree():
		return
	var detalles := PackedStringArray()
	if jugadora.sentada:
		var sentado := "Sentada" if Partida.personaje == "Abuelita" else "Sentado"
		detalles.append(sentado + " en " + str(jugadora.asiento_actual.name))
		detalles.append("F o flechas para levantarse")
	else:
		detalles.append("Flechas para caminar")
	if oso_agarrado:
		detalles.append("Oso en la mano · Q o E para soltarlo")
	elif zona_interaccion.overlaps_area(area_oso):
		detalles.append("E o clic sobre el oso para recogerlo")
	if not jugadora.sentada:
		var asiento := _asiento_cercano()
		if asiento:
			detalles.append("F para sentarse en " + str(asiento.name))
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
