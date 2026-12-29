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

var usuario: Jugadora
const Mano := preload("res://scripts/interaccion_puerta/gesto_puerta.gd")
var animacion: Mano
var solicitud := false
var paso := {}
var tiempo := 0.0
var inicio: Vector3
var giro_inicial: float

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.physical_keycode != KEY_G:
		return
	for cuerpo in umbral.get_overlapping_bodies():
		if cuerpo is Jugadora and cuerpo.is_physics_processing() and not cuerpo.sentada and not cuerpo.gesticulando:
			# Abrir alejando la hoja del personaje. Mantener el mismo arco
			# si se invierte la marcha antes de cerrar del todo.
			if progreso == 0.0:
				sentido = -1.0 if to_local(cuerpo.global_position).z > bisagra.z else 1.0
			usuario = cuerpo
			solicitud = true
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

func _alcanzable(lugar: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = usuario.colision.shape
	consulta.collision_mask = usuario.collision_mask
	consulta.exclude = [usuario.get_rid()]
	consulta.transform = usuario.colision.global_transform
	consulta.transform.origin.y += 0.06
	var espacio := get_world_3d().direct_space_state
	consulta.motion = lugar - usuario.global_position
	if espacio.cast_motion(consulta)[0] < 1.0:
		return false
	consulta.transform.origin += consulta.motion
	consulta.motion = Vector3.ZERO
	return espacio.intersect_shape(consulta, 1).is_empty()

func _solicitar() -> void:
	solicitud = false
	if not is_instance_valid(animacion):
		animacion = Mano.new()
		animacion.configurar(usuario.personaje, usuario.agarre_mano.get_parent())
	var carga := usuario.volumen_carga != null
	var dos := carga and usuario.pose_transporte.dos_manos
	if not paso.is_empty():
		_fin_paso()
	if progreso == (1.0 if abierta else 0.0):
		animacion.cancelar()
		return
	usuario.quedarse_quieta()
	if animacion.iniciar(self, abierta, carga, dos):
		usuario.usando_puerta = true
		return
	# No desplazar automáticamente al jugador con una carga ni al invertir la hoja.
	if carga or animacion.esta_activo() or (progreso != 0.0 and progreso != 1.0):
		return
	paso = animacion.aproximacion(self, abierta, false, false, 1.3, _alcanzable)
	if paso.is_empty():
		return
	usuario.usando_puerta = true
	inicio = usuario.global_position
	giro_inicial = usuario.personaje.rotation.y
	tiempo = 0.0
	usuario.animaciones.play(usuario.anim_caminar, 0.12)

func _fin_paso() -> void:
	paso.clear()
	usuario.quedarse_quieta()
	usuario.usando_puerta = false

func _acercarse(delta: float) -> void:
	var destino: Vector3 = paso.posicion
	tiempo += delta
	var t := minf(tiempo / maxf(0.35, inicio.distance_to(destino) / usuario.velocidad), 1.0)
	var mezcla := smoothstep(0.0, 1.0, t)
	usuario.personaje.rotation.y = lerp_angle(giro_inicial, paso.giro, mezcla)
	var desplazamiento := inicio.lerp(destino, mezcla) - usuario.global_position
	if usuario.move_and_collide(desplazamiento):
		_fin_paso()
	elif t >= 1.0:
		_fin_paso()
		usuario.usando_puerta = animacion.iniciar(self, abierta)

func _physics_process(delta: float) -> void:
	if solicitud:
		_solicitar()
	if not paso.is_empty():
		_acercarse(delta)
		return
	if not is_instance_valid(animacion):
		_mover(delta)
		return
	usuario.usando_puerta = animacion.esta_activo()
	if animacion.esperando_contacto():
		return
	var anterior := progreso
	_mover(delta * animacion.ritmo())
	var destino := 1.0 if abierta else 0.0
	animacion.actualizar_progreso(progreso, anterior == progreso and progreso != destino)
	if progreso == destino and anterior != destino:
		animacion.terminar()

func _mover(delta: float) -> void:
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
