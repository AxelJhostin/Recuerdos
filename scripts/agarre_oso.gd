extends Node3D

const Sonidos := preload("res://scripts/sonidos.gd")

# Las escenas que pertenezcan a este grupo se pueden transportar.
const GRUPO_TRANSPORTABLE := &"objetos_transportables"
# Objetos que se activan con E sin recogerlos, como la radio. Deben tener los
# métodos usar() y texto_uso().
const GRUPO_USABLE := &"objetos_usables"

@onready var oso: Node3D = $Osito_Innerscene
@onready var area_oso: Area3D = $Osito_Innerscene/AreaOso
var zona_interaccion: Area3D
@onready var jugadora: Jugadora = $Jugadora
var personaje: Node3D
@onready var indicacion: Label = $Interfaz/Controles/Margen/Contenido/Indicacion
@onready var guia: VBoxContainer = $Interfaz/Controles/Margen/Contenido/Guia

var inspeccion: Node3D
var objeto_en_manos: Node3D
var padre_original: Node3D
var base_original: Basis
var area_en_manos: Area3D
var cuerpo_en_manos: StaticBody3D
var capa_original := 0
var mascara_original := 0
var limites_objeto: AABB
var centro_relativo := Vector3.ZERO
var mensaje_colocacion := ""
var tiempo_indicacion := 0.0
var objetivo_visible: Area3D
var contorno := ShaderMaterial.new()
var superposiciones: Dictionary = {}
var objetivo_elegido: Area3D

func _ready() -> void:
	add_child(preload("res://scripts/menu_pausa.gd").new())
	Sonidos.ambiente(self)
	contorno.shader = preload("res://interfaz/contorno.gdshader")
	inspeccion = Node3D.new()
	inspeccion.set_script(preload("res://scripts/inspeccion_cuadro.gd"))
	add_child(inspeccion)
	zona_interaccion = jugadora.zona_interaccion
	personaje = jugadora.personaje
	$Jugadora/SoporteCamara/Camera3D.make_current()
	oso.add_to_group(GRUPO_TRANSPORTABLE)
	zona_interaccion.area_entered.connect(_actualizar_indicacion, CONNECT_DEFERRED)
	zona_interaccion.area_exited.connect(_actualizar_indicacion, CONNECT_DEFERRED)
	for objeto in get_tree().get_nodes_in_group(GRUPO_TRANSPORTABLE):
		var area := _area_de(objeto)
		if area:
			area.input_event.connect(_al_pulsar_objeto.bind(area))
	jugadora.reproducir("saludo")
	# Aplica la pose incluso si se pausa antes del primer paso de física.
	jugadora.animaciones.advance(0.0)
	_actualizar_indicacion()

func _unhandled_key_input(event: InputEvent) -> void:
	if inspeccion.activo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E: _interactuar.call_deferred(objetivo_visible)
			KEY_TAB:
				var opciones := _objetivos_cercanos()
				if opciones.size() > 1 and not is_instance_valid(objeto_en_manos):
					objetivo_elegido = opciones[(opciones.find(objetivo_visible) + 1) % opciones.size()]
					_actualizar_indicacion()
					get_viewport().set_input_as_handled()
			KEY_Q:
				if is_instance_valid(objeto_en_manos): _colocar_objeto.call_deferred()
			KEY_F: _alternar_asiento.call_deferred()

func _process(delta: float) -> void:
	tiempo_indicacion += delta
	if tiempo_indicacion >= 0.2:
		tiempo_indicacion = 0.0
		_actualizar_indicacion()

func _area_de(objeto: Node) -> Area3D:
	if objeto == oso:
		return area_oso
	return objeto.get_node_or_null("ZonaInteraccion") as Area3D

func _objetivos_cercanos() -> Array[Area3D]:
	var opciones: Array[Area3D] = []
	for area in zona_interaccion.get_overlapping_areas():
		var objeto := area.get_parent()
		if jugadora.sentada and not objeto.is_in_group(GRUPO_USABLE):
			continue
		if objeto.is_in_group(GRUPO_TRANSPORTABLE) or objeto.is_in_group(GRUPO_USABLE) or objeto.has_method("aplicar_fotografia"):
			opciones.append(area)
	# La altura del florero y del cuadro puede diferir aunque ambos estén enfrente.
	var frente := _direccion_frente()
	opciones.sort_custom(func(a: Area3D, b: Area3D):
		return _prioridad(a, frente) < _prioridad(b, frente))
	return opciones

func _prioridad(area: Area3D, frente: Vector3) -> float:
	var hacia := area.global_position - jugadora.global_position
	hacia.y = 0
	return hacia.length() + 2.0 * (1.0 - frente.dot(hacia.normalized()))

func _resaltar(area: Area3D) -> void:
	if area == objetivo_visible:
		return
	for malla in superposiciones:
		if is_instance_valid(malla):
			malla.material_overlay = superposiciones[malla]
	superposiciones.clear()
	objetivo_visible = area
	if area:
		for malla: MeshInstance3D in area.get_parent().find_children("*", "MeshInstance3D", true, false):
			superposiciones[malla] = malla.material_overlay
			malla.material_overlay = contorno

func _interactuar(area: Area3D) -> void:
	if inspeccion.activo:
		return
	if is_instance_valid(objeto_en_manos):
		if not jugadora.sentada:
			_colocar_objeto()
	elif is_instance_valid(area) and zona_interaccion.overlaps_area(area):
		var objeto := area.get_parent()
		if objeto.is_in_group(GRUPO_USABLE):
			objeto.usar()
		elif not jugadora.sentada:
			if objeto.has_method("aplicar_fotografia"):
				inspeccion.comenzar(objeto)
			else:
				_recoger_objeto(area)
	_actualizar_indicacion()

func _al_pulsar_objeto(_camera: Node, event: InputEvent, _position: Vector3,
		_normal: Vector3, _shape_idx: int, area: Area3D) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not is_instance_valid(objeto_en_manos) and zona_interaccion.overlaps_area(area):
			_recoger_objeto.call_deferred(area)

func _recoger_objeto(area: Area3D) -> void:
	if jugadora.sentada or is_instance_valid(objeto_en_manos) or not is_instance_valid(area) or not zona_interaccion.overlaps_area(area):
		return
	var objeto := area.get_parent() as Node3D
	if not objeto or not objeto.is_in_group(GRUPO_TRANSPORTABLE):
		return
	var forma := area.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if not forma or not forma.shape:
		return
	# La zona de detección puede ser más grande que la pieza visible.
	var mallas := objeto.find_children("*", "MeshInstance3D", true, false)
	var tiene_malla := false
	for nodo in mallas:
		var malla := nodo as MeshInstance3D
		if not malla.mesh or not malla.is_visible_in_tree():
			continue
		var caja := malla.global_transform * malla.get_aabb()
		limites_objeto = limites_objeto.merge(caja) if tiene_malla else caja
		tiene_malla = true
	if not tiene_malla:
		limites_objeto = forma.global_transform * forma.shape.get_debug_mesh().get_aabb()
	centro_relativo = limites_objeto.get_center() - objeto.global_position
	objeto_en_manos = objeto
	area_en_manos = area
	cuerpo_en_manos = objeto.get_node_or_null("Cuerpo") as StaticBody3D
	if cuerpo_en_manos:
		capa_original = cuerpo_en_manos.collision_layer
		mascara_original = cuerpo_en_manos.collision_mask
		cuerpo_en_manos.collision_layer = 0
		cuerpo_en_manos.collision_mask = 0
	area_en_manos.monitorable = false
	area_en_manos.input_ray_pickable = false
	mensaje_colocacion = ""
	padre_original = objeto.get_parent_node_3d()
	base_original = objeto.global_basis
	var contacto := objeto.get_node_or_null("ContactoMano") as Marker3D
	if contacto:
		jugadora.preparar_transporte()
		objeto.reparent(jugadora.soporte_objeto, true)
		objeto.global_basis = personaje.global_basis.orthonormalized().scaled_local(base_original.get_scale())
		objeto.global_position += jugadora.soporte_objeto.global_position - contacto.global_position
	else:
		var palma := jugadora.punto_agarre
		var desplazamiento := centro_relativo + Vector3.UP * limites_objeto.size.y * 0.35
		objeto.reparent(palma, true)
		objeto.global_position = palma.global_position - desplazamiento
	Sonidos.accion(self, Sonidos.RECOGER)
	_actualizar_indicacion()

func _direccion_frente() -> Vector3:
	var frente := personaje.global_basis.z
	frente.y = 0.0
	return frente.normalized() if frente.length_squared() > 0.001 else Vector3.FORWARD

func _colocar_objeto() -> void:
	if not is_instance_valid(objeto_en_manos):
		return
	var espacio := get_world_3d().direct_space_state
	var distancia := 0.55 + maxf(limites_objeto.size.x, limites_objeto.size.z) * 0.5
	var centro := jugadora.global_position + _direccion_frente() * distancia
	var excluir: Array[RID] = [jugadora.get_rid()]
	if cuerpo_en_manos:
		excluir.append(cuerpo_en_manos.get_rid())
	# Evita colocar un objeto a través de una pared o de la cerca.
	var inicio := jugadora.global_position + Vector3.UP * 1.4
	var fin := Vector3(centro.x, inicio.y, centro.z)
	var paso := PhysicsRayQueryParameters3D.create(inicio, fin, 17, excluir)
	if not espacio.intersect_ray(paso).is_empty():
		mensaje_colocacion = "Busca un lugar libre para colocarlo"
		return
	var desde := Vector3(centro.x, jugadora.global_position.y + 2.5, centro.z)
	var hasta := Vector3(centro.x, jugadora.global_position.y - 1.5, centro.z)
	var suelo := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1, excluir))
	if suelo.is_empty() or suelo.normal.y < 0.7:
		mensaje_colocacion = "Busca una superficie para colocarlo"
		return
	var centro_destino := Vector3(centro.x, suelo.position.y + limites_objeto.size.y * 0.5, centro.z)
	var caja := BoxShape3D.new()
	caja.size = Vector3(maxf(0.02, limites_objeto.size.x - 0.04), maxf(0.02, limites_objeto.size.y - 0.04), maxf(0.02, limites_objeto.size.z - 0.04))
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = caja
	# La caja mínima de un recuerdo fino puede ser más alta que la malla.
	# Mantener la comprobación sobre el apoyo sin elevar el objeto visible.
	var centro_consulta := centro_destino
	centro_consulta.y = maxf(centro_consulta.y, suelo.position.y + caja.size.y * 0.5 + 0.002)
	consulta.transform = Transform3D(Basis.IDENTITY, centro_consulta)
	consulta.collision_mask = 1 | 8 | 16
	consulta.exclude = excluir
	if not espacio.intersect_shape(consulta, 1).is_empty():
		mensaje_colocacion = "Busca un lugar libre para colocarlo"
		return
	Sonidos.accion(self, Sonidos.COLOCAR)
	objeto_en_manos.reparent(padre_original, true)
	objeto_en_manos.global_transform = Transform3D(base_original, centro_destino - centro_relativo)
	padre_original = null
	jugadora.pose_transporte.active = false
	if cuerpo_en_manos:
		cuerpo_en_manos.collision_layer = capa_original
		cuerpo_en_manos.collision_mask = mascara_original
	area_en_manos.monitorable = true
	area_en_manos.input_ray_pickable = true
	objeto_en_manos = null
	area_en_manos = null
	cuerpo_en_manos = null
	mensaje_colocacion = ""

func _actualizar_indicacion(_area: Area3D = null) -> void:
	if not is_inside_tree() or not zona_interaccion.is_inside_tree():
		return
	if inspeccion.activo:
		_resaltar(null)
		guia.mostrar_inspeccion(true)
		indicacion.text = "Observando: " + inspeccion.cuadro.name
		return
	guia.mostrar_inspeccion(false)
	var detalles := PackedStringArray()
	var opciones := _objetivos_cercanos()
	if objetivo_elegido not in opciones:
		objetivo_elegido = null
	var area := objetivo_elegido
	if not area and not opciones.is_empty():
		area = opciones[0]
	_resaltar(null if is_instance_valid(objeto_en_manos) else area)
	var icono: int = guia.Iconos.MANO
	if objetivo_visible:
		var objeto := objetivo_visible.get_parent()
		if objeto.is_in_group(GRUPO_USABLE):
			icono = guia.Iconos.RADIO
			detalles.append(objeto.texto_uso())
		elif objeto.has_method("aplicar_fotografia"):
			icono = guia.Iconos.CUADRO
			detalles.append("E para observar: " + objeto.name)
		else:
			detalles.append("E o clic para recoger: " + objeto.name)
	guia.mostrar_accion(icono)
	if jugadora.sentada:
		detalles.append("F o flechas para levantarse")
	elif not is_instance_valid(objeto_en_manos):
		var asiento := _asiento_cercano()
		if asiento:
			detalles.append("F para sentarse en " + asiento.name)
	if is_instance_valid(objeto_en_manos):
		detalles.append("Llevas: " + objeto_en_manos.name)
		detalles.append("E para colocar")
		if not mensaje_colocacion.is_empty():
			detalles.append(mensaje_colocacion)
	elif detalles.is_empty():
		var cercano: Area3D
		var distancia_minima := INF
		for candidata in zona_interaccion.get_overlapping_areas():
			if not candidata.is_in_group("objetos_detectables"):
				continue
			var distancia := zona_interaccion.global_position.distance_squared_to(candidata.global_position)
			if distancia < distancia_minima:
				cercano = candidata
				distancia_minima = distancia
		if cercano:
			detalles.append("Cerca de " + str(cercano.get_parent().name))
	if not is_instance_valid(objeto_en_manos) and opciones.size() > 1:
		detalles.append("Tab para cambiar de objeto")
	indicacion.text = "\n".join(detalles).replace("Osito_Innerscene", "Osito") if not detalles.is_empty() else "Acércate a un objeto para interactuar"

func _asiento_cercano() -> Node3D:
	var cercano: Area3D
	var distancia_minima := INF
	for area in zona_interaccion.get_overlapping_areas():
		if not area.is_in_group("asientos"):
			continue
		var distancia := zona_interaccion.global_position.distance_squared_to(area.global_position)
		if distancia < distancia_minima:
			cercano = area
			distancia_minima = distancia
	return cercano.get_parent() as Node3D if cercano else null

func _alternar_asiento() -> void:
	if jugadora.sentada:
		jugadora.levantarse()
	elif not is_instance_valid(objeto_en_manos):
		var asiento := _asiento_cercano()
		if asiento:
			jugadora.sentarse(asiento)
	_actualizar_indicacion()
