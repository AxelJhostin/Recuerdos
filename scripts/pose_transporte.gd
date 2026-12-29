extends SkeletonModifier3D
## El modificador trabaja después del AnimationPlayer. Todas las posiciones
## de las cadenas se resuelven en el espacio del esqueleto, sin escalar huesos.
var alcance := 0.0
var cierre := 1.0
var objetivo := Vector3.ZERO
var palma := Vector3.ZERO
var modelo: Node3D
var huesos := {}
const Perfiles := preload("res://scripts/agarre_familiar/perfiles.gd")
var dos_manos := false
var separacion := Vector3.ZERO
var radio_izquierdo := 0.0
var base_objeto := Basis.IDENTITY
var giro := Basis.IDENTITY
var triciclo := false
var apoyo_izquierdo := Transform3D.IDENTITY
var preparaciones: Array[Dictionary] = []
var base_mano := Basis.IDENTITY

var brazo := {}

func liberar() -> void:
	active = false
	preparaciones.clear()
	dos_manos = false
	triciclo = false

func tomar_pose(perfil: Dictionary) -> void:
	liberar()
	var esqueleto := get_skeleton()
	for nombre in ["Hips", "Spine", "RightShoulder", "Neck", "RightUpLeg", "RightLeg",
			"RightFoot", "LeftArm", "LeftForeArm", "LeftHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightArm", "RightForeArm", "RightHand"]:
		huesos[nombre] = esqueleto.find_bone("mixamorig_" + nombre)
	base_mano = esqueleto.get_bone_global_pose(huesos.RightHand).basis.orthonormalized()
	alcance = 0.0
	cierre = 1.0
	for parte in ["RightShoulder", "RightArm", "RightForeArm", "RightHand"]:
		var indice: int = huesos[parte]
		brazo[indice] = esqueleto.get_bone_pose_rotation(indice)
	if not perfil.is_empty():
		var apoyo := Perfiles.apoyo_palma(esqueleto, perfil, false)
		var marco := esqueleto.global_transform.affine_inverse() * marco_personaje()
		base_mano = marco.basis.orthonormalized() * apoyo.basis.inverse()
		palma = apoyo.origin
		preparaciones.append(Perfiles.preparar(esqueleto, perfil, false))
		giro = perfil.giro
		dos_manos = perfil.dos_manos
		if dos_manos:
			radio_izquierdo = esqueleto.get_bone_rest(huesos.LeftForeArm).origin.length() + esqueleto.get_bone_rest(huesos.LeftHand).origin.length() - 0.001
			apoyo_izquierdo = Perfiles.apoyo_palma(esqueleto, perfil, true)
			preparaciones.append(Perfiles.preparar(esqueleto, perfil, true))
	active = true

func _process_modification() -> void:
	var s := get_skeleton()
	if not s or brazo.is_empty():
		return
	# El origen y los ejes del modelo pueden estar girados por la importación.
	var marco := s.global_transform.affine_inverse() * marco_personaje()
	if alcance > 0.0:
		_inclinar(s, marco)
	for indice in brazo:
		s.set_bone_pose_rotation(indice, brazo[indice])
	var hombro := s.get_bone_global_pose(huesos.RightArm).origin
	var frente := marco.basis.z
	var derecha := -marco.basis.x
	var arriba := marco.basis.y
	# Estabilizar la carga sin congelar el balanceo del brazo libre.
	var reposo := hombro + frente * 0.235 - arriba * 0.245 + derecha * 0.045
	if triciclo:
		reposo += arriba * 0.14 + derecha * 0.20
	var destino := reposo.lerp(marco * objetivo, alcance)
	destino += arriba * (0.075 * sin(PI * alcance))
	var orientacion_mano := base_mano
	# Al recoger una pieza del suelo, inclinar la pinza hacia el contacto.
	var inclinacion := alcance * (1.0 - smoothstep(0.02, 0.30, objetivo.y))
	if inclinacion > 0.0 and not palma.is_zero_approx():
		var ajuste := Quaternion((base_mano * palma).normalized(), -arriba.normalized())
		orientacion_mano = Basis(Quaternion.IDENTITY.slerp(ajuste, inclinacion * 0.75)) * base_mano
	var base := Basis.IDENTITY
	var diferencia := Vector3.ZERO
	if dos_manos:
		# Durante la zancada los hombros se alternan. Acercar la carga al
		# hombro izquierdo si su muñeca quedaría fuera de alcance.
		var orientacion := giro.slerp(base_objeto.orthonormalized(), alcance)
		base = marco.basis.orthonormalized() * apoyo_izquierdo.basis.inverse()
		diferencia = marco.basis * (orientacion.scaled_local(base_objeto.get_scale()) * separacion)
		diferencia -= base * apoyo_izquierdo.origin
		var brazo_izq := destino + diferencia - s.get_bone_global_pose(huesos.LeftArm).origin
		destino += (brazo_izq.limit_length(radio_izquierdo) - brazo_izq) * (1.0 - alcance)
	var muneca := destino - orientacion_mano * palma
	resolver(s, huesos.RightArm, huesos.RightForeArm, huesos.RightHand, muneca,
			derecha * 0.6 - arriba - frente * 0.45, orientacion_mano)

	if dos_manos:
		var contacto := s.get_bone_global_pose(huesos.RightHand) * palma
		resolver(s, huesos.LeftArm, huesos.LeftForeArm, huesos.LeftHand,
				contacto + diferencia, -derecha * 0.6 - arriba - frente * 0.45, base)
	for preparacion in preparaciones:
		var dedos := Perfiles.rotaciones(preparacion, cierre)
		for indice in dedos:
			s.set_bone_pose_rotation(indice, dedos[indice])

func marco_personaje() -> Transform3D:
	return Transform3D(modelo.global_basis.orthonormalized(), modelo.global_position)

func _inclinar(s: Skeleton3D, marco: Transform3D) -> void:
	var altura := (marco.affine_inverse() * s.get_bone_global_pose(huesos.RightArm).origin).y
	var bajo := 1.0 - smoothstep(0.12, 1.10, objetivo.y - (altura - 1.17))
	# Para piezas planas a ras del piso se necesita más recorrido que para un asa.
	var suelo := 1.0 - smoothstep(-0.03, 0.30, objetivo.y)
	var pies := [s.get_bone_global_pose(huesos.RightFoot), s.get_bone_global_pose(huesos.LeftFoot)]
	var giro := clampf(atan2(objetivo.x, objetivo.z) + 0.18, -1.25, 1.25)
	var frente := Vector3(sin(giro), 0, cos(giro))
	var cadera := s.get_bone_global_pose(huesos.Hips)
	var distancia := Vector2(objetivo.x, objetivo.z).length()
	var avance := minf(0.10 + 0.17 * bajo - suelo * 0.11, maxf(0.0, distancia - 0.43))
	cadera.origin += marco.basis * (frente * avance - Vector3.UP * (0.035 + bajo * 0.33 + suelo * 0.085)) * alcance
	s.set_bone_global_pose(huesos.Hips, cadera)
	var lado := 1.0
	for prefijo in ["Right", "Left"]:
		var pie: Transform3D = pies.pop_front()
		var polo := marco.basis * (frente - Vector3.RIGHT * lado * 0.32)
		resolver(s, huesos[prefijo+"UpLeg"], huesos[prefijo+"Leg"], huesos[prefijo+"Foot"],
				pie.origin, polo, pie.basis.orthonormalized())
		lado = -1.0
	var eje := marco.basis.orthonormalized()
	var inclinacion := (0.28 + 0.87 * bajo + suelo * 0.37) * alcance
	var rotar := Basis(Vector3.UP, giro * alcance) * Basis(Vector3.RIGHT, inclinacion)
	var columna := s.get_bone_global_pose(huesos.Spine)
	columna.basis = eje * rotar * eje.inverse() * columna.basis
	s.set_bone_global_pose(huesos.Spine, columna)
	var cuello := s.get_bone_global_pose(huesos.Neck)
	cuello.basis = Basis((eje * rotar).x, -0.34 * inclinacion) * cuello.basis
	s.set_bone_global_pose(huesos.Neck, cuello)

## Dos segmentos rígidos. El polo fija de qué lado se dobla el codo o la rodilla.
static func resolver(s: Skeleton3D, a: int, b: int, c: int, meta: Vector3, polo: Vector3, base: Basis) -> void:
	var origen := s.get_bone_global_pose(a).origin
	var medio := s.get_bone_global_pose(b).origin
	var fin := s.get_bone_global_pose(c).origin
	var largo := origen.distance_to(medio)
	var corto := medio.distance_to(fin)
	var eje := origen.direction_to(meta)
	if eje.is_zero_approx() or minf(largo, corto) < 0.001:
		return
	var distancia := clampf(origen.distance_to(meta), absf(largo - corto) + 0.0001, largo + corto - 0.0001)
	var x := (distancia * distancia + largo * largo - corto * corto) / (2.0 * distancia)
	var y := sqrt(maxf(0.0, largo * largo - x * x))
	var apoyo := polo.slide(eje).normalized()
	if apoyo.is_zero_approx():
		apoyo = (medio - origen).slide(eje).normalized()
	var articulacion := origen + eje * x + apoyo * y
	_apuntar(s, a, b, articulacion)
	_apuntar(s, b, c, origen + eje * distancia)
	var extremo := s.get_bone_global_pose(c)
	extremo.basis = base.scaled_local(extremo.basis.get_scale())
	s.set_bone_global_pose(c, extremo)

static func _apuntar(s: Skeleton3D, indice: int, hijo: int, destino: Vector3) -> void:
	var pose := s.get_bone_global_pose(indice)
	var actual := pose.origin.direction_to(s.get_bone_global_pose(hijo).origin)
	var deseada := pose.origin.direction_to(destino)
	pose.basis = Basis(Quaternion(actual, deseada)) * pose.basis
	s.set_bone_global_pose(indice, pose)
