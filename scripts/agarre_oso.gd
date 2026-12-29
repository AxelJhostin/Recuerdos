extends Node3D

signal objeto_colocado(objeto: Node3D)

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
var zona_actual: StringName

enum Gesto { LIBRE, ALCANZAR, ELEVAR, BAJAR, RETIRAR }
var gesto := Gesto.LIBRE
var tiempo_gesto := 0.0
var duracion := 0.0
var area_pendiente: Area3D
var pose_apoyo := Transform3D.IDENTITY
var en_mano := Transform3D.IDENTITY
var perfil := {}
var contacto_local := Vector3.ZERO
var centro_apoyo := Vector3.ZERO

func _ready() -> void:
	add_child(preload("res://scripts/menu_pausa.gd").new())
	Sonidos.ambiente(self)
	$EntradaSala.body_entered.connect(_entrar_zona.bind(&"entrada_sala"))
	$EntradaPatio.body_entered.connect(_entrar_zona.bind(&"entrada_patio"))
	$EntradaSala.body_exited.connect(_salir_zona.bind(&"entrada_sala"))
	$EntradaPatio.body_exited.connect(_salir_zona.bind(&"entrada_patio"))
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
	var objetivos := get_node_or_null("/root/Objetivos")
	if objetivos and objetivos.activo:
		var guardado := preload("res://scripts/guardado_nivel.gd").new()
		add_child(guardado)
		guardado.iniciar(self, objetivos)
	_actualizar_indicacion()

func _entrar_zona(cuerpo: Node3D, evento: StringName) -> void:
	if cuerpo == jugadora and zona_actual != evento:
		zona_actual = evento
		get_tree().call_group(&"objetivos", &"registrar_evento", evento)

func _salir_zona(cuerpo: Node3D, evento: StringName) -> void:
	# Sentarse desactiva la cápsula. Al levantarse seguimos en la misma zona.
	if cuerpo == jugadora and not jugadora.sentada and zona_actual == evento:
		zona_actual = &""

func _unhandled_key_input(event: InputEvent) -> void:
	if inspeccion.activo or gesto != Gesto.LIBRE or jugadora.transicion_asiento or jugadora.usando_puerta:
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
				if is_instance_valid(objeto_en_manos): _interactuar.call_deferred(null)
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
			if _al_alcance(area):
				opciones.append(area)
	# La altura del florero y del cuadro puede diferir aunque ambos estén enfrente.
	var frente := _direccion_frente()
	opciones.sort_custom(func(a: Area3D, b: Area3D):
		return _prioridad(a, frente) < _prioridad(b, frente))
	return opciones

func _al_alcance(area: Area3D) -> bool:
	# Una esfera de proximidad puede alcanzar el otro lado de un muro.
	var origen := jugadora.global_position + Vector3.UP * 1.25
	var forma := area.get_node_or_null("CollisionShape3D") as CollisionShape3D
	var destino := forma.global_position if forma else area.global_position
	# Comprobar a la altura del pecho para poder alcanzar objetos sobre muebles bajos.
	destino.y = origen.y
	var rayo := PhysicsRayQueryParameters3D.create(origen, destino, 1 | 16, [jugadora.get_rid()])
	var golpe := get_world_3d().direct_space_state.intersect_ray(rayo)
	return golpe.is_empty() or area.get_parent().is_ancestor_of(golpe.collider)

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
		get_tree().call_group(&"objetivos", &"registrar_evento", &"objeto_cercano", {"nodo": area.get_parent()})
		for malla: MeshInstance3D in area.get_parent().find_children("*", "MeshInstance3D", true, false):
			superposiciones[malla] = malla.material_overlay
			malla.material_overlay = contorno

func _interactuar(area: Area3D) -> void:
	if inspeccion.activo or gesto != Gesto.LIBRE or jugadora.transicion_asiento or jugadora.usando_puerta:
		return
	if is_instance_valid(objeto_en_manos):
		if not jugadora.sentada:
			_colocar_objeto()
	elif is_instance_valid(area) and zona_interaccion.overlaps_area(area) and _al_alcance(area):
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
	if gesto != Gesto.LIBRE or jugadora.usando_puerta or jugadora.sentada or is_instance_valid(objeto_en_manos) or not is_instance_valid(area) or not zona_interaccion.overlaps_area(area):
		return
	if inspeccion.activo or not _al_alcance(area):
		return
	var objeto := area.get_parent() as Node3D
	if not objeto or not objeto.is_in_group(GRUPO_TRANSPORTABLE):
		return
	area_pendiente = area
	pose_apoyo = objeto.global_transform
	_preparar_gesto(objeto)
	_empezar(Gesto.ALCANZAR)

func _preparar_gesto(objeto: Node3D) -> void:
	var limites := _limites_visibles(objeto, objeto.global_transform.affine_inverse())
	perfil = preload("res://scripts/agarre_familiar/perfiles.gd").perfil(objeto, limites)
	contacto_local = perfil.derecha.origin
	jugadora.preparar_transporte(objeto.is_in_group("con_asa"), limites.size.y < 0.06, perfil)
	var pose := jugadora.pose_transporte
	pose.base_objeto = pose.marco_personaje().basis.inverse() * objeto.global_basis
	pose.separacion = perfil.izquierda.origin - contacto_local
	pose.triciclo = perfil.objeto == &"triciclo_recuerdo_de_los_hijos"

func _empezar(fase: Gesto) -> void:
	gesto = fase
	tiempo_gesto = 0.0
	jugadora.gesticulando = fase != Gesto.LIBRE
	if fase == Gesto.LIBRE:
		area_pendiente = null
		if not objeto_en_manos:
			jugadora.pose_transporte.liberar()
			perfil = {}
			jugadora.pose_transporte.influence = 1.0
			jugadora.quedarse_quieta()
		_actualizar_indicacion()
		return
	var pose := jugadora.pose_transporte
	pose.base_objeto = pose.marco_personaje().basis.inverse() * pose_apoyo.basis
	pose.objetivo = pose.marco_personaje().affine_inverse() * (pose_apoyo * contacto_local)
	var bajo := 1.0 - smoothstep(0.15, 1.0, pose.objetivo.y)
	duracion = (0.32 if fase == Gesto.RETIRAR else 0.40) + 0.15 * bajo
	_animar(0.0)

func _animar(t: float) -> void:
	var pose := jugadora.pose_transporte
	match gesto:
		Gesto.ALCANZAR:
			pose.influence = smoothstep(0.0, 0.68, t)
			pose.alcance = smoothstep(0.0, 0.84, t)
			pose.cierre = smoothstep(0.76, 1.0, t)
		Gesto.RETIRAR:
			pose.cierre = 1.0 - smoothstep(0.0, 0.24, t)
			pose.alcance = 1.0 - smoothstep(0.16, 1.0, t)
			pose.influence = 1.0 - smoothstep(0.32, 1.0, t)
		Gesto.ELEVAR, Gesto.BAJAR:
			pose.alcance = smoothstep(0.0, 1.0, t if gesto == Gesto.BAJAR else 1.0 - t)
			# Girar alrededor del contacto, sin interpolar la escala del modelo.
			var mano := jugadora.soporte_objeto.global_transform * en_mano
			var u := pose.alcance
			var giro := mano.basis.orthonormalized().slerp(pose_apoyo.basis.orthonormalized(), u)
			var base := giro.scaled_local(base_original.get_scale())
			# Seguir la palma durante el arco. Corregir solo al llegar al límite del brazo.
			var punto := (mano * contacto_local).lerp(pose_apoyo * contacto_local, smoothstep(0.84, 1.0, u))
			objeto_en_manos.global_transform = Transform3D(base, punto - base * contacto_local)

func _physics_process(delta: float) -> void:
	if gesto == Gesto.LIBRE:
		return
	tiempo_gesto += delta
	_animar(minf(1.0, tiempo_gesto / duracion))
	if tiempo_gesto < duracion:
		return
	match gesto:
		Gesto.ALCANZAR:
			if not is_instance_valid(area_pendiente) or not zona_interaccion.overlaps_area(area_pendiente) \
					or not area_pendiente.get_parent().global_transform.is_equal_approx(pose_apoyo) \
					or not _al_alcance(area_pendiente):
				_empezar(Gesto.RETIRAR)
				return
			_sujetar(area_pendiente.get_parent(), area_pendiente)
			_empezar(Gesto.ELEVAR if objeto_en_manos else Gesto.RETIRAR)
		Gesto.BAJAR:
			var confirmado := _buscar_apoyo(get_world_3d().direct_space_state, centro_apoyo)
			if not confirmado.is_equal_approx(centro_apoyo):
				_empezar(Gesto.ELEVAR)
				return
			_soltar()
			_empezar(Gesto.RETIRAR)
		_:
			_empezar(Gesto.LIBRE)

## Al continuar ya se validó el objeto en el catálogo del nivel. No repetir
## sonido, narración ni actividades por reconstruir el agarre.
func _sujetar(objeto: Node3D, area: Area3D, restaurando := false) -> void:
	var forma := area.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if not forma or not forma.shape:
		return
	limites_objeto = _limites_visibles(objeto)
	if not limites_objeto.has_surface():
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
	if restaurando:
		_preparar_gesto(objeto)
	objeto.reparent(jugadora.soporte_objeto, true)
	# Mantener la vertical al caminar. El marcador orienta el asa hacia la palma.
	var orientacion: Basis = perfil.giro
	objeto.global_basis = (personaje.global_basis.orthonormalized() * orientacion).scaled_local(base_original.get_scale())
	objeto.global_position = jugadora.soporte_objeto.global_position - objeto.global_basis * contacto_local
	en_mano = objeto.transform
	var marco := Transform3D(personaje.global_basis.orthonormalized(), jugadora.soporte_objeto.global_position)
	jugadora.medir_carga(_limites_visibles(objeto, marco.inverse()))
	if not restaurando:
		Sonidos.accion(self, Sonidos.RECOGER)
		get_tree().call_group(&"objetivos", &"registrar_evento", &"objeto_recogido", {"nodo": objeto})
	inspeccion.lectura.mostrar(objeto, not restaurando)
	_actualizar_indicacion()

func _direccion_frente() -> Vector3:
	var frente := personaje.global_basis.z
	frente.y = 0.0
	return frente.normalized() if frente.length_squared() > 0.001 else Vector3.FORWARD

func _limites_visibles(objeto: Node3D, espacio := Transform3D.IDENTITY) -> AABB:
	var limites := AABB()
	for malla: MeshInstance3D in objeto.find_children("*", "MeshInstance3D", true, false):
		if malla.mesh and malla.is_visible_in_tree():
			var caja := espacio * malla.global_transform * malla.get_aabb()
			limites = limites.merge(caja) if limites.has_surface() else caja
	return limites

func _ocupado_por_otro(destino: AABB) -> bool:
	# Las tazas y otros recuerdos solo tienen Area3D. Su zona de detección
	# es más grande que el modelo y no sirve para medir el espacio ocupado.
	for otro: Node3D in get_tree().get_nodes_in_group(GRUPO_TRANSPORTABLE):
		if otro != objeto_en_manos and destino.intersects(_limites_visibles(otro)):
			return true
	return false

func _colocar_objeto() -> void:
	if gesto != Gesto.LIBRE or not is_instance_valid(objeto_en_manos):
		return
	var espacio := get_world_3d().direct_space_state
	var ancho := maxf(limites_objeto.size.x, limites_objeto.size.z)
	var frente := _direccion_frente()
	var destino := jugadora.global_position + frente * (0.55 + ancho * 0.5)
	var centro_destino := _buscar_apoyo(espacio, destino)
	# Una taza puede coincidir con la junta entre dos baldosas.
	if not centro_destino.is_finite() and ancho < 0.3:
		var lateral := frente.cross(Vector3.UP) * 0.12
		for ajuste in [-lateral, lateral]:
			centro_destino = _buscar_apoyo(espacio, destino + ajuste)
			if centro_destino.is_finite():
				break
	elif not centro_destino.is_finite() and ancho > 0.7:
		centro_destino = _buscar_apoyo(espacio, destino - frente * 0.22)
	if not centro_destino.is_finite():
		_actualizar_indicacion()
		return
	centro_apoyo = centro_destino
	pose_apoyo = Transform3D(base_original, centro_destino - centro_relativo)
	_empezar(Gesto.BAJAR)

func _soltar() -> void:
	inspeccion.lectura.ocultar()
	Sonidos.accion(self, Sonidos.COLOCAR)
	objeto_en_manos.reparent(padre_original, true)
	objeto_en_manos.global_transform = pose_apoyo
	padre_original = null
	jugadora.volumen_carga = null
	if cuerpo_en_manos:
		cuerpo_en_manos.collision_layer = capa_original
		cuerpo_en_manos.collision_mask = mascara_original
	area_en_manos.monitorable = true
	area_en_manos.input_ray_pickable = true
	objeto_colocado.emit(objeto_en_manos)
	get_tree().call_group(&"objetivos", &"registrar_evento", &"objeto_colocado", {"nodo": objeto_en_manos})
	objeto_en_manos = null
	area_en_manos = null
	cuerpo_en_manos = null
	mensaje_colocacion = ""

func _buscar_apoyo(espacio: PhysicsDirectSpaceState3D, centro: Vector3) -> Vector3:
	var excluir: Array[RID] = [jugadora.get_rid()]
	if cuerpo_en_manos:
		excluir.append(cuerpo_en_manos.get_rid())
	# Evita colocar un objeto a través de una pared o de la cerca.
	var inicio := jugadora.global_position + Vector3.UP * 1.4
	var fin := Vector3(centro.x, inicio.y, centro.z)
	var paso := PhysicsRayQueryParameters3D.create(inicio, fin, 17, excluir)
	if not espacio.intersect_ray(paso).is_empty():
		mensaje_colocacion = "Busca un lugar libre para colocarlo"
		return Vector3.INF
	var hasta := Vector3(centro.x, jugadora.global_position.y - 1.5, centro.z)
	var suelo := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(fin, hasta, 1, excluir))
	if suelo.is_empty() or suelo.normal.y < 0.95:
		mensaje_colocacion = "Busca una superficie para colocarlo"
		return Vector3.INF
	if suelo.collider.get_parent().is_in_group(GRUPO_TRANSPORTABLE):
		mensaje_colocacion = "Ya hay un objeto en ese lugar"
		return Vector3.INF
	# Verificar el apoyo alrededor del centro antes de soltar el objeto.
	var radio := limites_objeto.size * 0.38
	for esquina in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
		var punto: Vector3 = suelo.position + esquina * radio
		var margen := Vector3.UP * 0.025
		var apoyo := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(punto + margen, punto - margen, 1, excluir))
		if apoyo.is_empty() or apoyo.normal.y < 0.95 or apoyo.collider.get_parent().is_in_group(GRUPO_TRANSPORTABLE):
			mensaje_colocacion = "Busca una superficie plana con más espacio"
			return Vector3.INF
	var centro_destino := Vector3(centro.x, suelo.position.y + limites_objeto.size.y * 0.5, centro.z)
	var caja := BoxShape3D.new()
	caja.size = (limites_objeto.size - Vector3.ONE * 0.004).max(Vector3.ONE * 0.01)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = caja
	# La caja mínima de un recuerdo fino puede ser más alta que la malla.
	# Mantener la comprobación sobre el apoyo sin elevar el objeto visible.
	var centro_consulta := centro_destino
	centro_consulta.y = maxf(centro_consulta.y, suelo.position.y + caja.size.y * 0.5 + 0.002)
	consulta.transform = Transform3D(Basis.IDENTITY, centro_consulta)
	consulta.collision_mask = 1 | 8 | 16
	consulta.exclude = [cuerpo_en_manos.get_rid()] if cuerpo_en_manos else []
	if not espacio.intersect_shape(consulta, 1).is_empty():
		mensaje_colocacion = "Busca un lugar libre para colocarlo"
		return Vector3.INF
	if _ocupado_por_otro(AABB(centro_destino - limites_objeto.size * 0.5, limites_objeto.size)):
		mensaje_colocacion = "Ya hay un objeto en ese lugar"
		return Vector3.INF
	return centro_destino

func _nombre_visible(objeto: Node) -> String:
	for ficha in Configuracion.CUADROS:
		if ficha.clave == objeto.scene_file_path:
			return ficha.nombre
	return Configuracion.OBJETOS.get(objeto.scene_file_path, str(objeto.name))

func _actualizar_indicacion(_area: Area3D = null) -> void:
	if not is_inside_tree() or not zona_interaccion.is_inside_tree():
		return
	if inspeccion.activo:
		_resaltar(null)
		guia.mostrar_inspeccion(true)
		indicacion.text = "Observando: " + _nombre_visible(inspeccion.cuadro)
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
			detalles.append("E para observar: " + _nombre_visible(objeto))
		else:
			detalles.append("E o clic para recoger: " + _nombre_visible(objeto))
	guia.mostrar_accion(icono)
	if jugadora.sentada:
		detalles.append("F o flechas para levantarse")
	elif not is_instance_valid(objeto_en_manos):
		var asiento := _asiento_cercano()
		if asiento:
			detalles.append("F para sentarse en " + asiento.name)
	if is_instance_valid(objeto_en_manos):
		detalles.append("Llevas: " + _nombre_visible(objeto_en_manos))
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
			detalles.append("Cerca de " + _nombre_visible(cercano.get_parent()))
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
	if gesto != Gesto.LIBRE:
		return
	if jugadora.sentada:
		jugadora.levantarse()
	elif not is_instance_valid(objeto_en_manos):
		var asiento := _asiento_cercano()
		if asiento:
			jugadora.sentarse(asiento)
	_actualizar_indicacion()
