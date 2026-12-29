extends SkeletonModifier3D
## Lleva la mano al pomo, acompaña el comienzo del giro y la retira. Solo anima
## el esqueleto: no lee teclas ni mueve la puerta. El controlador llama a
## iniciar() y consulta esperando_contacto() antes de avanzar la hoja.
## La conexión está en pruebas/opus/interaccion_puerta/CONTRATO_PUERTA.md.

signal contacto_alcanzado
signal mano_liberada
signal gesto_finalizado

const Ajustes := preload("res://recursos/interaccion_puerta/ajustes.gd")
const Pomo := preload("res://scripts/interaccion_puerta/agarre_pomo.gd")
const Curva := preload("res://scripts/interaccion_puerta/curva.gd")
const Articulaciones := preload("res://scripts/pose_transporte.gd")

enum Fase { REPOSO, APROXIMAR, CERRAR, ACOMPANAR, SOLTAR, RETIRAR }
const TORSO := ["Spine", "Spine1", "Spine2"]
const BRAZO := ["Shoulder", "Arm", "ForeArm", "Hand"]

var fase := Fase.REPOSO
## Por qué iniciar() o aproximacion() dijeron que no: sin_configurar, sin_pomo,
## sin_recorrido, manos_ocupadas, en_movimiento, lejos, cerca, orientacion o
## brazo_obstruido.
var motivo: StringName = &""
## Mano del gesto actual: "Right" o "Left".
var lado := "Right"
## La hoja viene hacia el personaje y la mano la espera donde termina.
var recibiendo := false

var _personaje: Node3D
var _esqueleto: Skeleton3D
var _huesos := {}
var _manos := {}
var _brazos := {}
## Frente del personaje en los ejes del esqueleto.
var _frente_reposo := Vector3.BACK
var _puerta: Node3D
var _cuerpo: Node3D
var _pomo := {}
var _abriendo := false
var _agarre := Transform3D.IDENTITY
var _dedos := {}
var _dedos_previos := {}
var _palma_fuera := Vector3.BACK

var _mirada := Curva.new()
var _torso := Curva.new()
var _alcance := Curva.new()
var _cierre := Curva.new()
var _relevo := Curva.new()
## Mano y punto que se mira, en el espacio del personaje.
var _meta := Transform3D.IDENTITY
var _foco := Vector3.ZERO
var _meta_previa := Transform3D.IDENTITY
var _foco_previo := Vector3.ZERO
var _suelta := false
var _contacto := false
var _parada := 0.0
var _progreso := -1.0
var _bloqueada := false
var _sin_avance := 0.0

## Se tira de la hoja y viene hacia el brazo: basta un tirón corto, y la hoja va
## despacio hasta que la mano se aparta de su camino.
var _tirando := false
var _salida := 0.0
## Cuerpo físico del personaje, si lo tiene, para no meter el brazo en la pared.
var _cuerpo_personaje: CollisionObject3D
var _rid_hoja := RID()
var _caja := AABB()
var _bola := SphereShape3D.new()
var _rodeo := Quaternion.IDENTITY

func _init() -> void:
	active = false
	_bola.radius = Ajustes.GROSOR_BRAZO

## Llamar al crear el personaje y otra vez si cambia el modelo. Interrumpe
## cualquier gesto en curso y se coloca al final de los modificadores.
func configurar(personaje: Node3D, esqueleto: Skeleton3D) -> void:
	cancelar(true)
	_huesos.clear()
	_manos.clear()
	_brazos.clear()
	_personaje = personaje
	_esqueleto = esqueleto
	_cuerpo_personaje = null
	if not is_instance_valid(personaje) or not is_instance_valid(esqueleto):
		return
	if get_parent() == null:
		esqueleto.add_child(self)
	elif get_parent() != esqueleto:
		reparent(esqueleto, false)
	esqueleto.move_child(self, -1)
	for nombre: String in TORSO + ["Neck", "Head"]:
		_huesos[nombre] = esqueleto.find_bone("mixamorig_" + nombre)
	_frente_reposo = (esqueleto.global_basis.orthonormalized().inverse() * marco_personaje().basis.z).normalized()
	var nodo := personaje.get_parent()
	while nodo and not nodo is CollisionObject3D:
		nodo = nodo.get_parent()
	_cuerpo_personaje = nodo as CollisionObject3D
	var unidad := _unidad()
	for cual: String in ["Right", "Left"]:
		for parte: String in BRAZO:
			_huesos[cual + parte] = esqueleto.find_bone("mixamorig_" + cual + parte)
		var mano := Pomo.mano(esqueleto, cual, unidad)
		if mano.is_empty() or _huesos[cual + "Arm"] < 0 or _huesos[cual + "ForeArm"] < 0:
			continue
		_manos[cual] = mano
		_brazos[cual] = Vector2(esqueleto.get_bone_rest(_huesos[cual + "ForeArm"]).origin.length(),
				esqueleto.get_bone_rest(_huesos[cual + "Hand"]).origin.length()) * unidad

## Empieza el gesto o lo adapta si ya hay uno. Devuelve false, con «motivo», si
## la mano no puede participar: la puerta debe moverse igual que siempre.
func iniciar(puerta: Node3D, abriendo: bool, mano_derecha_ocupada := false, mano_izquierda_ocupada := false) -> bool:
	motivo = &""
	# Cambio de sentido con la mano ya en el pomo: seguir sujetando.
	if fase in [Fase.CERRAR, Fase.ACOMPANAR] and not recibiendo and puerta == _puerta \
			and _progreso_de(puerta) != (1.0 if abriendo else 0.0):
		_abriendo = abriendo
		_parada = 0.0
		return true
	var plan := {}
	if _manos.is_empty() or not is_instance_valid(_esqueleto) or not is_inside_tree():
		motivo = &"sin_configurar"
	else:
		plan = _planear(puerta, abriendo, mano_derecha_ocupada, mano_izquierda_ocupada)
	if plan.is_empty():
		cancelar()
		return false
	var activo := fase != Fase.REPOSO
	if activo:
		_meta_previa = _objetivo()
		_deriva = _ritmo_mano
		_foco_previo = _mirar_a()
		_dedos_previos = _dedos
		_relevo.poner(0.0)
		_relevo.ir(1.0, Ajustes.T_ALCANCE * 0.8)
	else:
		_dedos_previos = {}
		_ultima = Vector3.INF
		_relevo.poner(1.0)
		for curva: Curva in [_mirada, _torso, _alcance, _cierre]:
			curva.poner(0.0)
	_puerta = puerta
	_abriendo = abriendo
	_cuerpo = plan.cuerpo
	_pomo = plan.pomo
	_agarre = plan.agarre
	lado = plan.lado
	recibiendo = plan.recibiendo
	_palma_fuera = -(_manos[lado].palma as Basis).z
	_dedos = Pomo.dedos(_esqueleto, _manos[lado], _pomo, _agarre, _unidad())
	_suelta = false
	var liberar := _contacto
	_contacto = false
	_parada = 0.0
	_sin_avance = 0.0
	_progreso = _progreso_de(puerta)
	_salida = _progreso
	_tirando = not recibiendo and _hacia_mi(puerta, _cuerpo, _pomo, _progreso, abriendo)
	if not activo:
		var mano := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_huesos[lado + "Hand"]).origin
		_tramo = mano.distance_to(_hoja_en(puerta, _cuerpo, _progreso_final() if recibiendo else _progreso_de(puerta)) * _agarre.origin)
	fase = Fase.APROXIMAR
	_mirada.ir(1.0, Ajustes.T_MIRADA)
	_torso.ir(1.0, _duracion(Ajustes.T_ALCANCE))
	_alcance.ir(1.0, _duracion(Ajustes.T_ALCANCE))
	_cierre.ir(0.0, Ajustes.T_SOLTAR)
	active = true
	# El gesto anterior se adapta a medio soltar: su contacto también termina.
	if liberar:
		mano_liberada.emit()
	return true

## Avance real de la hoja, en cada paso de física. Puede llamarse siempre.
func actualizar_progreso(progreso: float, bloqueada: bool) -> void:
	if is_equal_approx(progreso, _progreso):
		_sin_avance += get_physics_process_delta_time()
	else:
		_sin_avance = 0.0
		_parada = 0.0
	_progreso = progreso
	_bloqueada = bloqueada

## La hoja llegó a su destino. La mano suelta con calma.
func terminar() -> void:
	if fase == Fase.ACOMPANAR and not recibiendo:
		_parada = maxf(_parada, Ajustes.ESPERA_SIN_AVANCE - Ajustes.ESPERA_FIN)
	elif fase == Fase.APROXIMAR and not recibiendo:
		cancelar()

## Interrumpe con suavidad desde cualquier fase. Con «inmediato» recupera la
## pose en el acto, para cambiar de personaje o salir del nivel.
func cancelar(inmediato := false) -> void:
	if fase == Fase.REPOSO:
		return
	if inmediato:
		_reposar()
	elif fase == Fase.APROXIMAR:
		_retirar()
	elif fase in [Fase.CERRAR, Fase.ACOMPANAR]:
		_soltar()

func esta_activo() -> bool:
	return fase != Fase.REPOSO

## Verdadero mientras la hoja debe esperar a la mano. Nunca dura más que la
## aproximación y el cierre de los dedos.
func esperando_contacto() -> bool:
	return fase in [Fase.APROXIMAR, Fase.CERRAR] and not recibiendo

## Factor aconsejado para la velocidad de la hoja. 1.0 sin gesto.
func ritmo() -> float:
	if recibiendo or fase == Fase.REPOSO:
		return 1.0
	if _tirando and fase in [Fase.SOLTAR, Fase.RETIRAR]:
		return lerpf(1.0, Ajustes.RITMO_TIRON, smoothstep(0.05, 0.4, _alcance.valor))
	return lerpf(1.0, Ajustes.RITMO_ACOMPANADO, _alcance.valor)

# --- Elección de la mano y del agarre ---------------------------------------

func _planear(puerta: Node3D, abriendo: bool, derecha_ocupada: bool, izquierda_ocupada: bool) -> Dictionary:
	var cuerpo := Pomo.cuerpo_de(puerta) if is_instance_valid(puerta) else null
	if not cuerpo:
		motivo = &"sin_pomo"
		return {}
	_rid_hoja = _rid(cuerpo)
	_caja = _caja_hoja(cuerpo)
	var progreso := _progreso_de(puerta)
	if progreso == (1.0 if abriendo else 0.0):
		motivo = &"sin_recorrido"
		return {}
	var lados := _lados_libres(derecha_ocupada, izquierda_ocupada)
	# Con el brazo ya en movimiento no se cambia de mano a mitad del gesto.
	if fase != Fase.REPOSO:
		lados = lados.filter(func(cual: String) -> bool: return cual == lado)
	if lados.is_empty():
		motivo = &"manos_ocupadas"
		return {}
	var marco := marco_personaje()
	var puntos := _medir()
	var lista := Pomo.pomos(cuerpo)
	var actual := _hoja_en(puerta, cuerpo, progreso)
	var plan := {}
	if progreso in [0.0, 1.0, -1.0] or _sin_avance > 0.1:
		plan = _mejor(marco, puntos, actual, lista, lados, false, _hoja_al_soltar(puerta, cuerpo, Pomo.elegir(lista, actual.affine_inverse() * marco.origin), progreso, abriendo))
	else:
		motivo = &"en_movimiento"
	plan["recibiendo"] = false
	if not plan.has("agarre"):
		var final := _hoja_en(puerta, cuerpo, 1.0 if abriendo else 0.0)
		if _se_acerca(marco, actual, final, lista):
			var razon := motivo
			plan = _mejor(marco, puntos, final, lista, lados)
			plan["recibiendo"] = true
			if not plan.has("agarre"):
				motivo = razon
	if not plan.has("agarre"):
		return {}
	motivo = &""
	plan["cuerpo"] = cuerpo
	return plan

func _lados_libres(derecha_ocupada: bool, izquierda_ocupada: bool) -> Array:
	var lados := []
	if _manos.has("Right") and not derecha_ocupada:
		lados.append("Right")
	if _manos.has("Left") and not izquierda_ocupada:
		lados.append("Left")
	return lados

## Esperar la hoja solo vale si termina viniendo hacia el personaje. Si se aleja,
## barrería el lugar donde aguarda la mano.
func _se_acerca(marco: Transform3D, actual: Transform3D, final: Transform3D, lista: Array[Dictionary]) -> bool:
	if actual.is_equal_approx(final):
		return false
	var pomo := Pomo.elegir(lista, final.affine_inverse() * marco.origin)
	return not pomo.is_empty() and (final * pomo.centro - actual * pomo.centro).dot(final.basis * pomo.eje) > 0.05

## Mejor mano y orientación con la hoja en «hoja». Sin solución queda «motivo».
## «luego» es dónde estará la hoja al soltarla: el brazo tampoco debe chocar allí.
func _mejor(marco: Transform3D, puntos: Dictionary, hoja: Transform3D, lista: Array[Dictionary], lados: Array, rapido := false, luego := Transform3D.IDENTITY) -> Dictionary:
	var pomo := Pomo.elegir(lista, hoja.affine_inverse() * marco.origin)
	if pomo.is_empty():
		motivo = &"sin_pomo"
		return {}
	var local := marco.affine_inverse() * hoja
	var centro: Vector3 = local * (pomo.centro as Vector3)
	var plano := Vector2(centro.x, centro.z)
	if absf(atan2(centro.x, centro.z)) > Ajustes.SECTOR:
		motivo = &"orientacion"
		return {}
	if plano.length() < Ajustes.CUERPO_MINIMO:
		motivo = &"cerca"
		return {}
	var mejor := {}
	var menor := INF
	motivo = &"lejos"
	for cual: String in lados:
		for alfa: float in ([0.65] if rapido else [0.40, 0.65, 0.90]):
			for beta: float in ([-0.45, 0.0, 0.45] if rapido else [-0.9, -0.45, 0.0, 0.45, 0.9]):
				var prueba := _evaluar(local, puntos[cual], pomo, cual, alfa, beta)
				if prueba.has("motivo"):
					if prueba.motivo != &"lejos":
						motivo = prueba.motivo
				elif prueba.coste < menor:
					var libre := _brazo_libre(marco, puntos[cual], cual, prueba.muneca, hoja)
					if libre and luego != Transform3D.IDENTITY:
						libre = _brazo_libre(marco, puntos[cual], cual, marco.affine_inverse() * luego * (prueba.agarre as Transform3D).origin, luego)
					if not libre:
						motivo = &"brazo_obstruido"
						continue
					menor = prueba.coste
					mejor = {"lado": cual, "pomo": pomo, "agarre": prueba.agarre, "coste": menor}
	return mejor

## Una orientación posible. «local» lleva del espacio de la hoja al del personaje.
func _evaluar(local: Transform3D, puntos: PackedVector3Array, pomo: Dictionary, cual: String, alfa: float, beta: float) -> Dictionary:
	var signo := -1.0 if cual == "Right" else 1.0
	var a_hoja := local.basis.inverse()
	var fuera: Vector3 = pomo.eje
	var arriba := a_hoja * Vector3.UP
	# La palma se apoya en la cara que mira al personaje, algo por encima.
	var normal := (fuera * cos(alfa) + (arriba * cos(beta) + fuera.cross(arriba) * sin(beta)) * sin(alfa)).normalized()
	var centro: Vector3 = local * (pomo.centro as Vector3)
	var avance := (centro - puntos[4]).normalized()
	var agarre := Transform3D.IDENTITY
	var postura := {}
	var codo := Vector3.ZERO
	var muneca := Vector3.ZERO
	for vuelta in 2:
		agarre = Pomo.apoyar(_manos[cual], pomo, normal, a_hoja * avance, cual == "Right")
		muneca = local * agarre.origin
		postura = _postura(puntos, cual, muneca)
		codo = _codo(postura.hombro, muneca, cual)
		avance = codo.direction_to(muneca)
	var brazo: Vector2 = _brazos[cual]
	var estirado: float = (postura.hombro as Vector3).distance_to(muneca) / (brazo.x + brazo.y)
	if estirado > Ajustes.ALCANCE_MAXIMO - 0.01:
		return {"motivo": &"lejos"}
	var palma: Basis = local.basis * agarre.basis * (_manos[cual].palma as Basis)
	var doblada := asin(clampf(avance.dot(palma.z), -1.0, 1.0))
	if absf(avance.angle_to(palma.y)) > Ajustes.MUNECA_MAXIMA - 0.1:
		return {"motivo": &"cerca"}
	# Ni la mano ni el codo pueden quedar dentro de la hoja.
	for punto: Vector3 in [agarre.origin, local.affine_inverse() * codo]:
		if (punto - pomo.centro).dot(fuera) < 0.05 - pomo.fondo:
			return {"motivo": &"cerca"}
	var coste := pow((doblada - 0.45) / 0.6, 2.0) + beta * beta * 0.15
	coste += maxf(0.0, estirado - 0.88) * 12.0 + maxf(0.0, 0.5 - estirado) * 5.0
	coste += maxf(0.0, -signo * centro.x - 0.04) * 6.0
	coste += maxf(0.0, -palma.x.y - 0.2) * 1.5
	coste += (postura.inclinacion as float) * 3.0 + (0.0 if cual == "Right" else 0.12)
	return {"coste": coste, "agarre": agarre, "muneca": muneca}

## El brazo no debe meterse en la hoja, la pared ni un mueble. Para lo demás
## solo consulta la física; el propio personaje no cuenta.
func _brazo_libre(marco: Transform3D, puntos: PackedVector3Array, cual: String, muneca: Vector3, hoja: Transform3D) -> bool:
	var hombro: Vector3 = _postura(puntos, cual, muneca).hombro
	var codo := _codo(hombro, muneca, cual)
	if _toca_hoja(hoja.affine_inverse() * marco, hombro, codo, muneca):
		return false
	if not is_instance_valid(_cuerpo_personaje) or not _cuerpo_personaje.is_inside_tree():
		return true
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _bola
	consulta.collision_mask = _cuerpo_personaje.collision_mask
	consulta.exclude = [_cuerpo_personaje.get_rid(), _rid_hoja]
	for parte: float in [0.0, 0.5, 0.9]:
		consulta.transform = Transform3D(Basis.IDENTITY, marco * codo.lerp(muneca, parte))
		if not _cuerpo_personaje.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty():
			return false
	return true

func _toca_hoja(a_hoja: Transform3D, hombro: Vector3, codo: Vector3, muneca: Vector3) -> bool:
	for punto: Vector3 in [hombro, hombro.lerp(codo, 0.5), codo, codo.lerp(muneca, 0.5), codo.lerp(muneca, 0.85)]:
		var local := a_hoja * punto
		if local.distance_to(local.clamp(_caja.position, _caja.end)) < Ajustes.GROSOR_BRAZO:
			return true
	return false

## Dónde colocarse para que el gesto alcance: {posicion, giro, lado, recibiendo},
## o vacío y «motivo». «giro» es la rotación Y del personaje. El módulo no conoce los
## muebles: «valido», si se da, recibe cada posición y devuelve si se puede usar.
func aproximacion(puerta: Node3D, abriendo: bool, mano_derecha_ocupada := false, mano_izquierda_ocupada := false, paso_maximo := 1.3, valido := Callable()) -> Dictionary:
	motivo = &""
	var cuerpo := Pomo.cuerpo_de(puerta) if is_instance_valid(puerta) else null
	if not cuerpo or _manos.is_empty():
		motivo = &"sin_pomo" if not cuerpo else &"sin_configurar"
		return {}
	var lados := _lados_libres(mano_derecha_ocupada, mano_izquierda_ocupada)
	if lados.is_empty():
		motivo = &"manos_ocupadas"
		return {}
	_rid_hoja = _rid(cuerpo)
	_caja = _caja_hoja(cuerpo)
	var marco := marco_personaje()
	var puntos := _medir()
	var lista := Pomo.pomos(cuerpo)
	var actual := _hoja_en(puerta, cuerpo, _progreso_de(puerta))
	var final := _hoja_en(puerta, cuerpo, 1.0 if abriendo else 0.0)
	var cerrada := _hoja_en(puerta, cuerpo, 0.0)
	var recorrido: Array[Transform3D] = []
	for i in 13:
		recorrido.append(_hoja_en(puerta, cuerpo, lerpf(_progreso_de(puerta), 1.0 if abriendo else 0.0, i / 12.0)))
	var medio := (lista[0].centro as Vector3).lerp(lista[-1].centro, 0.5)
	var cara: Vector3 = cerrada.basis * lista[0].eje
	var lado_actual := signf((marco.origin - cerrada * medio).dot(cara))
	var lugares: Array[Dictionary] = []
	for espera: bool in [false, true]:
		var hoja := final if espera else actual
		for pomo in lista:
			var eje: Vector3 = hoja.basis * pomo.eje
			if espera and (hoja * pomo.centro - actual * pomo.centro).dot(eje) <= 0.05:
				continue
			var luego := _hoja_al_soltar(puerta, cuerpo, pomo, _progreso_de(puerta), abriendo)
			for radio: float in [0.34, 0.40, 0.46, 0.52]:
				for angulo: float in [-1.35, -1.0, -0.6, -0.25, 0.0, 0.25, 0.6, 1.0, 1.35]:
					var lugar: Vector3 = hoja * pomo.centro + eje.rotated(Vector3.UP, angulo) * radio
					lugar.y = marco.origin.y
					var pasos := lugar.distance_to(marco.origin)
					if pasos <= paso_maximo and signf((lugar - cerrada * medio).dot(cara)) == lado_actual:
						lugares.append({"lugar": lugar, "hoja": hoja, "luego": luego, "pomo": pomo, "espera": espera, "minimo": pasos * 0.8 + (0.3 if espera else 0.0)})
	# De cerca a lejos, para dejar de buscar en cuanto ninguno pueda mejorar.
	lugares.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.minimo < b.minimo)
	var mejor := {}
	var menor := INF
	for sitio in lugares:
		if sitio.minimo > menor:
			break
		var lugar: Vector3 = sitio.lugar
		var hoja: Transform3D = sitio.hoja
		if not _despejado(lugar, recorrido, _caja) or (valido.is_valid() and not valido.call(lugar)):
			continue
		var hacia: Vector3 = hoja * sitio.pomo.centro - lugar
		for desvio: float in [-0.3, 0.0, 0.3]:
			var giro := atan2(hacia.x, hacia.z) + desvio
			var plan := _mejor(Transform3D(Basis(Vector3.UP, giro), lugar), puntos, hoja, lista, lados, true, hoja if sitio.espera else sitio.luego)
			if plan.has("coste") and plan.coste + sitio.minimo < menor:
				menor = plan.coste + sitio.minimo
				mejor = {"posicion": lugar, "giro": giro, "lado": plan.lado, "recibiendo": sitio.espera}
	motivo = &"" if not mejor.is_empty() else &"lejos"
	return mejor

## La cápsula del personaje no debe quedar en el camino de la hoja.
static func _despejado(lugar: Vector3, recorrido: Array[Transform3D], caja: AABB) -> bool:
	for hoja in recorrido:
		var punto := hoja.affine_inverse() * lugar
		var cerca := punto.clamp(caja.position, caja.end)
		if Vector2(punto.x - cerca.x, punto.z - cerca.z).length() < 0.27:
			return false
	return true

static func _caja_hoja(cuerpo: Node3D) -> AABB:
	var total := AABB()
	for malla: MeshInstance3D in cuerpo.find_children("*", "MeshInstance3D", true, false):
		if not malla.name.begins_with("Pomo"):
			var caja := Pomo._relativo(malla, cuerpo) * malla.get_aabb()
			total = total.merge(caja) if total.has_surface() else caja
	return total

## Transformación global de la hoja en otro punto de su recorrido, con el mismo
## cálculo que usa la puerta. El nodo puede ir un paso de física por detrás.
## Sin ese cálculo, se supone que la hoja no se mueve.
static func _hoja_en(puerta: Node3D, cuerpo: Node3D, progreso: float) -> Transform3D:
	if progreso < 0.0 or not puerta.has_method("_giro"):
		return cuerpo.global_transform
	return cuerpo.get_parent_node_3d().global_transform * (puerta._giro(progreso) as Transform3D)

static func _rid(cuerpo: Node3D) -> RID:
	return (cuerpo as CollisionObject3D).get_rid() if cuerpo is CollisionObject3D else RID()

static func _hacia_mi(puerta: Node3D, cuerpo: Node3D, pomo: Dictionary, progreso: float, abriendo: bool) -> bool:
	var ahora := _hoja_en(puerta, cuerpo, progreso)
	var luego := _hoja_en(puerta, cuerpo, _al_soltar(progreso, abriendo))
	return (luego * (pomo.centro as Vector3) - ahora * (pomo.centro as Vector3)).dot(ahora.basis * (pomo.eje as Vector3)) > 0.0

static func _hoja_al_soltar(puerta: Node3D, cuerpo: Node3D, pomo: Dictionary, progreso: float, abriendo: bool) -> Transform3D:
	var tira := not pomo.is_empty() and _hacia_mi(puerta, cuerpo, pomo, progreso, abriendo)
	return _hoja_en(puerta, cuerpo, _al_soltar(progreso, abriendo, Ajustes.TRAMO_TIRON * 2.0 if tira else Ajustes.TRAMO_ACOMPANADO))

## Progreso aproximado de la hoja cuando la mano termina de soltarla.
static func _al_soltar(progreso: float, abriendo: bool, tramo := Ajustes.TRAMO_ACOMPANADO) -> float:
	return progreso if progreso < 0.0 else move_toward(progreso, 1.0 if abriendo else 0.0, tramo)

static func _progreso_de(puerta: Node3D) -> float:
	var valor: Variant = puerta.get("progreso")
	return valor if valor is float else -1.0

# --- Postura ----------------------------------------------------------------

## Espacio del personaje en metros: +X su izquierda, +Y arriba, +Z al frente.
func marco_personaje() -> Transform3D:
	return Transform3D(_personaje.global_basis.orthonormalized(), _personaje.global_position)

func _unidad() -> float:
	return _esqueleto.global_basis.get_scale().x

## Columna, hombro y brazo de cada lado en el espacio del personaje.
func _medir() -> Dictionary:
	var a_marco := marco_personaje().affine_inverse() * _esqueleto.global_transform
	var medidas := {}
	for cual: String in _manos:
		var puntos := PackedVector3Array()
		for nombre: String in TORSO + [cual + "Shoulder", cual + "Arm"]:
			puntos.append(a_marco * _esqueleto.get_bone_global_pose(_huesos[nombre]).origin if _huesos[nombre] >= 0 else Vector3.UP)
		medidas[cual] = puntos
	return medidas

## Giro e inclinación del torso para que el hombro llegue a la muñeca sin
## estirar el brazo del todo. Solo se inclina lo que hace falta.
func _postura(puntos: PackedVector3Array, cual: String, muneca: Vector3) -> Dictionary:
	var signo := -1.0 if cual == "Right" else 1.0
	var giro := clampf(atan2(muneca.x, muneca.z) * 0.35 - signo * 0.10, -Ajustes.GIRO_TORSO, Ajustes.GIRO_TORSO)
	var hacia := Vector3(muneca.x, 0, maxf(muneca.z, 0.15)).normalized()
	var eje := Vector3.UP.cross(hacia)
	var brazo: Vector2 = _brazos[cual]
	var largo := brazo.x + brazo.y
	var comodo := largo * Ajustes.ALCANCE_COMODO
	var menos := Ajustes.INCLINACION_MINIMA
	var mas := Ajustes.INCLINACION_MAXIMA
	var lejos := _hombro(puntos, _torsion(giro, eje, menos), signo).distance_to(muneca)
	if lejos <= comodo:
		mas = menos
	else:
		# Repartir la distancia: primero cede el brazo y poco a poco el torso.
		var margen := largo * (Ajustes.ALCANCE_LARGO - Ajustes.ALCANCE_COMODO)
		comodo += margen * (1.0 - exp(-(lejos - comodo) / margen))
		for i in 9:
			var medio := (menos + mas) * 0.5
			if _hombro(puntos, _torsion(giro, eje, medio), signo).distance_to(muneca) > comodo:
				menos = medio
			else:
				mas = medio
	var tercio := _torsion(giro, eje, mas)
	return {"tercio": tercio, "giro": giro, "eje": eje, "inclinacion": mas, "hombro": _hombro(puntos, tercio, signo)}

## Un tercio de la rotación, para repartirla entre las tres vértebras.
static func _torsion(giro: float, eje: Vector3, inclinacion: float) -> Quaternion:
	return Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, giro) * Quaternion(eje, inclinacion), 1.0 / 3.0)

static func _hombro(puntos: PackedVector3Array, tercio: Quaternion, signo: float) -> Vector3:
	var clavicula := puntos[3]
	var hombro := puntos[4]
	var columna := [puntos[0], puntos[1], puntos[2]]
	for i in 3:
		var base: Vector3 = columna[i]
		for j in range(i + 1, 3):
			columna[j] = base + tercio * (columna[j] - base)
		clavicula = base + tercio * (clavicula - base)
		hombro = base + tercio * (hombro - base)
	return clavicula + Quaternion(Vector3.UP, -signo * 0.14) * (hombro - clavicula)

static func _polo(cual: String) -> Vector3:
	return Vector3(-0.55 if cual == "Right" else 0.55, -1.0, -0.35).normalized()

func _codo(hombro: Vector3, muneca: Vector3, cual: String) -> Vector3:
	var brazo: Vector2 = _brazos[cual]
	var eje := hombro.direction_to(muneca)
	var distancia := clampf(hombro.distance_to(muneca), absf(brazo.x - brazo.y) + 0.001, brazo.x + brazo.y - 0.001)
	var x := (distancia * distancia + brazo.x * brazo.x - brazo.y * brazo.y) / (2.0 * distancia)
	return hombro + eje * x + _polo(cual).slide(eje).normalized() * sqrt(maxf(0.0, brazo.x * brazo.x - x * x))

# --- Seguimiento del pomo ---------------------------------------------------

## Mano sobre el pomo con la hoja donde se ve ahora, en el espacio del personaje.
func _mano_viva() -> Transform3D:
	var a_marco := marco_personaje().affine_inverse()
	if not recibiendo:
		return a_marco * _cuerpo.global_transform * _agarre
	var final := _hoja_en(_puerta, _cuerpo, _progreso_final())
	var mano := a_marco * final * _agarre
	# Esperar un poco por delante y adelantarse cuando la hoja llega.
	var falta := (final * (_pomo.centro as Vector3)).distance_to(_cuerpo.global_transform * (_pomo.centro as Vector3))
	mano.origin += mano.basis * _palma_fuera * 0.07 * smoothstep(0.0, 0.25, falta)
	return mano

func _progreso_final() -> float:
	return 1.0 if _abriendo else 0.0

func _puerta_valida() -> bool:
	return is_instance_valid(_puerta) and is_instance_valid(_cuerpo) and _cuerpo.is_inside_tree()

func _objetivo() -> Transform3D:
	var mano := _meta if _suelta or not _puerta_valida() else _mano_viva()
	return mano if _relevo.valor >= 1.0 else _meta_previa.interpolate_with(mano, _relevo.valor)

func _mirar_a() -> Vector3:
	var punto := _foco
	if not _suelta and _puerta_valida():
		punto = marco_personaje().affine_inverse() * _cuerpo.global_transform * (_pomo.centro as Vector3)
		if recibiendo:
			punto = _mano_viva().origin
	return punto if _relevo.valor >= 1.0 else _foco_previo.lerp(punto, _relevo.valor)

## Cuánto se estira el brazo con el torso inclinado al máximo permitido. INF si
## la muñeca se dobla demasiado o el pomo sale del frente.
func _esfuerzo(mano: Transform3D) -> float:
	var puntos: PackedVector3Array = _medir()[lado]
	var postura := _postura(puntos, lado, mano.origin)
	var brazo: Vector2 = _brazos[lado]
	var codo := _codo(postura.hombro, mano.origin, lado)
	if codo.direction_to(mano.origin).angle_to(mano.basis * (_manos[lado].palma as Basis).y) > Ajustes.MUNECA_MAXIMA:
		return INF
	if absf(atan2(mano.origin.x, mano.origin.z)) > Ajustes.SECTOR + 0.35:
		return INF
	return (postura.hombro as Vector3).distance_to(mano.origin) / (brazo.x + brazo.y)

## La hoja está a punto de alcanzar el brazo que la sujeta.
func _estorba(mano: Transform3D) -> bool:
	var hoja := _hoja_en(_puerta, _cuerpo, _al_soltar(_progreso, _abriendo, 0.07 if _tirando else 0.1))
	var hombro: Vector3 = _postura(_medir()[lado], lado, mano.origin).hombro
	return _toca_hoja(hoja.affine_inverse() * marco_personaje(), hombro, _codo(hombro, mano.origin, lado), mano.origin)

# --- Fases ------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if fase == Fase.REPOSO:
		return
	if not is_instance_valid(_personaje):
		_reposar()
		return
	for curva: Curva in [_mirada, _torso, _alcance, _cierre, _relevo]:
		curva.avanzar(delta)
	_meta_previa.origin += _deriva * delta
	_deriva *= exp(-delta / FRENADO)
	if not _suelta and not _puerta_valida():
		_congelar()
		_retirar()
	match fase:
		Fase.APROXIMAR:
			if _esfuerzo(_mano_viva()) > Ajustes.ALCANCE_MAXIMO:
				_retirar()
			elif _alcance.quieta() and _relevo.quieta():
				if not recibiendo or is_equal_approx(_progreso, _progreso_final()):
					fase = Fase.CERRAR
					_cierre.ir(1.0, Ajustes.T_CIERRE)
				elif _sin_avance > Ajustes.ESPERA_BLOQUEO:
					_retirar()
		Fase.CERRAR:
			if _esfuerzo(_mano_viva()) > Ajustes.ALCANCE_MAXIMO:
				_soltar()
			elif _cierre.quieta():
				fase = Fase.ACOMPANAR
				_parada = 0.0
				_contacto = true
				contacto_alcanzado.emit()
		Fase.ACOMPANAR:
			_parada += delta
			# Soltar antes del límite: los dedos necesitan tiempo para abrirse.
			var mano := _seguir(delta)
			mano.origin += _inercia * Ajustes.T_SOLTAR * 0.6
			var espera := Ajustes.ESPERA_FIN if recibiendo else (Ajustes.ESPERA_BLOQUEO if _bloqueada else Ajustes.ESPERA_SIN_AVANCE)
			var bastante := _tirando and absf(_progreso - _salida) >= Ajustes.TRAMO_TIRON
			if _esfuerzo(mano) > Ajustes.ALCANCE_MAXIMO or _parada > espera or bastante or _estorba(mano):
				_soltar()
		Fase.SOLTAR:
			_frenar(delta)
			if _cierre.valor < 0.15 or _cierre.quieta():
				var liberar := _contacto
				_contacto = false
				_retirar()
				if liberar:
					mano_liberada.emit()
		Fase.RETIRAR:
			if _alcance.quieta() and _torso.quieta() and _mirada.quieta():
				_reposar()
				return
	var ahora := _objetivo().origin
	_ritmo_mano = (ahora - _ultima) / delta if _ultima.is_finite() else Vector3.ZERO
	_ultima = ahora

## Al cambiar de gesto a medias, la meta anterior sigue un poco con la velocidad
## que llevaba en vez de pararse en seco.
const FRENADO := 0.07
var _deriva := Vector3.ZERO
var _ritmo_mano := Vector3.ZERO
var _ultima := Vector3.INF

## Última posición y velocidad de la mano sobre el pomo, para frenarla sin tirón.
var _inercia := Vector3.ZERO
var _anterior := Transform3D.IDENTITY
## Metros entre la mano en reposo y el pomo.
var _tramo := 0.0

func _congelar() -> void:
	if _suelta:
		return
	if _puerta_valida():
		_foco = _mirar_a()
		_meta = _mano_viva()
	_suelta = true

func _soltar() -> void:
	fase = Fase.SOLTAR
	_congelar()
	_cierre.ir(0.0, Ajustes.T_SOLTAR)

## Mano sobre el pomo, anotando a qué velocidad se mueve.
func _seguir(delta: float) -> Transform3D:
	var mano := marco_personaje().affine_inverse() * _cuerpo.global_transform * _agarre
	_inercia = (mano.origin - _anterior.origin) / delta if _anterior != Transform3D.IDENTITY else Vector3.ZERO
	_anterior = mano
	return mano

## Acompañar la hoja cada vez menos mientras se abren los dedos.
func _frenar(delta: float) -> void:
	_meta.origin += _inercia * delta * _cierre.valor

func _retirar() -> void:
	_congelar()
	_anterior = Transform3D.IDENTITY
	_inercia = Vector3.ZERO
	fase = Fase.RETIRAR
	_cierre.ir(0.0, Ajustes.T_SOLTAR)
	var tiempo := _duracion(Ajustes.T_RETIRADA)
	_alcance.ir(0.0, tiempo)
	_torso.ir(0.0, tiempo * 1.2)
	_mirada.ir(0.0, tiempo * 1.3)

## La velocidad máxima de la curva es 1.875 veces la media.
func _duracion(minima: float) -> float:
	return clampf(_tramo * 1.875 / Ajustes.VELOCIDAD_MANO, minima, minima + 0.2)

func _reposar() -> void:
	var liberar := _contacto
	fase = Fase.REPOSO
	active = false
	recibiendo = false
	_contacto = false
	_suelta = false
	_puerta = null
	_cuerpo = null
	_pomo = {}
	_dedos = {}
	_dedos_previos = {}
	_anterior = Transform3D.IDENTITY
	_inercia = Vector3.ZERO
	_rodeo = Quaternion.IDENTITY
	_deriva = Vector3.ZERO
	_ritmo_mano = Vector3.ZERO
	_ultima = Vector3.INF
	for curva: Curva in [_mirada, _torso, _alcance, _cierre]:
		curva.poner(0.0)
	_relevo.poner(1.0)
	if liberar:
		mano_liberada.emit()
	gesto_finalizado.emit()

func _exit_tree() -> void:
	if fase != Fase.REPOSO:
		_reposar()

# --- Esqueleto --------------------------------------------------------------

func _process_modification() -> void:
	var s := get_skeleton()
	if fase == Fase.REPOSO or not s or s != _esqueleto or not is_instance_valid(_personaje):
		return
	# Del espacio del personaje, en metros, al del esqueleto.
	var espacio := s.global_transform.affine_inverse() * marco_personaje()
	var ejes := espacio.basis.orthonormalized()
	var mano := _objetivo()
	var foco := _mirar_a()
	var postura := _postura(_medir()[lado], lado, mano.origin)
	_mover_torso(s, ejes, postura)
	_mover_cabeza(s, espacio, ejes, foco)
	_mover_brazo(s, espacio, ejes, mano)
	_mover_dedos(s)

static func _girar(s: Skeleton3D, hueso: int, ejes: Basis, giro: Quaternion) -> void:
	if hueso < 0:
		return
	var pose := s.get_bone_global_pose(hueso)
	pose.basis = ejes * Basis(giro) * ejes.inverse() * pose.basis
	s.set_bone_global_pose(hueso, pose)

func _mover_torso(s: Skeleton3D, ejes: Basis, postura: Dictionary) -> void:
	var tercio := Quaternion.IDENTITY.slerp(postura.tercio, _torso.valor)
	for nombre: String in TORSO:
		_girar(s, _huesos[nombre], ejes, tercio)
	var signo := -1.0 if lado == "Right" else 1.0
	_girar(s, _huesos[lado + "Shoulder"], ejes, Quaternion(Vector3.UP, -signo * 0.14 * _torso.valor))

## El cuello compensa la inclinación del torso y dirige la mirada al pomo.
func _mover_cabeza(s: Skeleton3D, espacio: Transform3D, ejes: Basis, foco: Vector3) -> void:
	if _huesos.Head < 0 or _huesos.Neck < 0:
		return
	# Partir de hacia dónde mira ahora: el reposo del Abuelito levanta la cara.
	var cabeza := s.get_bone_global_pose(_huesos.Head)
	var de_frente := s.get_bone_global_rest(_huesos.Head).basis.orthonormalized().inverse() * _frente_reposo
	var cara := ejes.inverse() * cabeza.basis.orthonormalized() * de_frente
	var hacia := foco - (espacio.affine_inverse() * cabeza.origin + Vector3(0, 0.08, 0.05))
	var giro := clampf(atan2(hacia.x, maxf(hacia.z, 0.05)) - atan2(cara.x, cara.z), -Ajustes.GIRO_CUELLO, Ajustes.GIRO_CUELLO)
	var bajar := clampf(atan2(-hacia.y, Vector2(hacia.x, hacia.z).length()), 0.0, Ajustes.BAJAR_CABEZA)
	bajar = clampf(bajar - asin(clampf(-cara.y, -1.0, 1.0)), -Ajustes.BAJAR_CUELLO, Ajustes.BAJAR_CUELLO)
	var rumbo := atan2(cara.x, cara.z) + giro
	var eje := Vector3(cos(rumbo), 0, -sin(rumbo))
	for parte: Array in [["Neck", 0.4], ["Head", 0.6]]:
		var peso: float = parte[1] * _mirada.valor
		_girar(s, _huesos[parte[0]], ejes, Quaternion(eje, bajar * peso) * Quaternion(Vector3.UP, giro * peso))

func _mover_brazo(s: Skeleton3D, espacio: Transform3D, ejes: Basis, mano: Transform3D) -> void:
	var a: int = _huesos[lado + "Arm"]
	var b: int = _huesos[lado + "ForeArm"]
	var c: int = _huesos[lado + "Hand"]
	var u := _alcance.valor
	if u <= 0.0:
		return
	var actual := s.get_bone_global_pose(c)
	var base := actual.basis.orthonormalized()
	var destino := espacio * mano.origin
	# Entrar y salir por delante del pomo, en la dirección de la palma.
	var previo := espacio * (mano.origin + mano.basis * _palma_fuera * (0.18 if _tirando else 0.11))
	var punto := actual.origin.lerp(previo, u).lerp(previo.lerp(destino, u), u)
	var giro := _girar_mano(Quaternion(base), Quaternion((ejes * mano.basis).orthonormalized()), smoothstep(0.0, 0.92, u))
	var hombro := s.get_bone_global_pose(a).origin
	var codo := (s.get_bone_global_pose(b).origin - hombro).normalized()
	var polo := codo.slerp(ejes * _polo(lado), smoothstep(0.0, 0.8, u))
	Articulaciones.resolver(s, a, b, c, punto, polo, Basis(giro))
	_repartir_torsion(s, b, c, Basis(giro), u)

## Interpola como slerp, pero sin cambiar de rodeo a mitad del gesto: cerca de
## media vuelta, el camino más corto salta de un lado al otro.
func _girar_mano(desde: Quaternion, hasta: Quaternion, parte: float) -> Quaternion:
	var cambio := desde.inverse() * hasta
	if cambio.dot(_rodeo) < 0.0:
		cambio = -cambio
	_rodeo = cambio
	var eje := Vector3(cambio.x, cambio.y, cambio.z)
	if eje.length() < 0.00001:
		return desde
	return desde * Quaternion(eje.normalized(), 2.0 * atan2(eje.length(), cambio.w) * parte)

## Pasa la mitad de la torsión de la muñeca al antebrazo para no retorcer la piel.
func _repartir_torsion(s: Skeleton3D, b: int, c: int, base: Basis, peso: float) -> void:
	var eje := s.get_bone_rest(c).origin.normalized()
	var local := s.get_bone_rest(c).basis.get_rotation_quaternion().inverse()
	local = s.get_bone_pose_rotation(c) * local
	var torsion := 2.0 * atan2(Vector3(local.x, local.y, local.z).dot(eje), local.w)
	torsion = wrapf(torsion, -PI, PI)
	s.set_bone_pose_rotation(b, s.get_bone_pose_rotation(b) * Quaternion(eje, torsion * 0.5 * peso))
	var extremo := s.get_bone_global_pose(c)
	extremo.basis = base.scaled_local(extremo.basis.get_scale())
	s.set_bone_global_pose(c, extremo)

func _mover_dedos(s: Skeleton3D) -> void:
	var forma := smoothstep(0.05, 0.75, _alcance.valor)
	for hueso: int in _dedos:
		var giro := _dedo(s.get_bone_pose_rotation(hueso), _dedos[hueso], forma)
		if _relevo.valor < 1.0 and _dedos_previos.has(hueso):
			giro = _dedo(s.get_bone_pose_rotation(hueso), _dedos_previos[hueso], forma).slerp(giro, _relevo.valor)
		s.set_bone_pose_rotation(hueso, giro)

func _dedo(pose: Quaternion, datos: Array, forma: float) -> Quaternion:
	return pose.slerp(datos[0], forma).slerp(datos[1], smoothstep(datos[2], datos[3], _cierre.valor)).normalized()
