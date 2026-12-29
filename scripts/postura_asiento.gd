extends RefCounted
## Los clips sit empiezan ya sentados. Interpolamos desde el reposo y fijamos
## los pies mientras la cadera baja. Los clips importados permanecen intactos.
const Articulaciones := preload("res://scripts/pose_transporte.gd")
const RETROCESO := 0.30

var esqueleto: Skeleton3D
var inicial: Array[Transform3D] = []
var pie: Array[Transform3D] = []
var sentado: Array[Transform3D] = []
var huesos := {}
var marco: Transform3D
var palmas := {}

func preparar(jugador: CharacterBody3D, altura_superficie: float) -> void:
	esqueleto = jugador.agarre_mano.get_parent()
	marco = esqueleto.global_transform.affine_inverse() * jugador.personaje.global_transform.orthonormalized()
	for lado in ["Right", "Left"]:
		for parte in ["Arm", "ForeArm", "Hand", "HandMiddle1", "HandIndex1", "HandPinky1"]:
			huesos[lado + parte] = esqueleto.find_bone("mixamorig_" + lado + parte)
		# Convertir los ejes de la palma de cada modelo al plano del muslo.
		var indice := esqueleto.get_bone_rest(huesos[lado + "HandIndex1"]).origin
		var menique := esqueleto.get_bone_rest(huesos[lado + "HandPinky1"]).origin
		var dedos := esqueleto.get_bone_rest(huesos[lado + "HandMiddle1"]).origin.normalized()
		var transversal := (indice - menique).slide(dedos).normalized()
		if lado == "Left":
			transversal = -transversal
		palmas[lado] = Basis(transversal, dedos.cross(transversal), dedos).inverse()
	for nombre in ["Hips", "Spine", "Neck", "RightUpLeg", "RightLeg", "RightFoot",
			"LeftUpLeg", "LeftLeg", "LeftFoot"]:
		huesos[nombre] = esqueleto.find_bone("mixamorig_" + nombre)
	for i in esqueleto.get_bone_count():
		inicial.append(esqueleto.get_bone_pose(i))
	jugador.quedarse_quieta()
	for i in esqueleto.get_bone_count():
		pie.append(esqueleto.get_bone_pose(i))
	jugador.animaciones.play(jugador.anim_sentarse, 0.0)
	jugador.animaciones.seek(0.0, true)
	jugador.animaciones.pause()
	for i in esqueleto.get_bone_count():
		sentado.append(esqueleto.get_bone_pose(i))
	# Altura de la pelvis por encima del cojín, en metros del escenario.
	var cadera := esqueleto.get_bone_global_pose(huesos.Hips)
	var centro := marco.affine_inverse() * cadera.origin
	cadera.origin += marco.basis.y * (altura_superficie + 0.12 - centro.y)
	esqueleto.set_bone_global_pose(huesos.Hips, cadera)
	sentado[huesos.Hips] = esqueleto.get_bone_pose(huesos.Hips)

func aplicar(t: float) -> void:
	var flexion := smoothstep(0.10, 0.91, t)
	for i in pie.size():
		esqueleto.set_bone_pose(i, pie[i].interpolate_with(sentado[i], flexion))
	var inclinacion := 0.48 * sin(PI * t)
	var eje := marco.basis.x.normalized()
	var columna := esqueleto.get_bone_global_pose(huesos.Spine)
	columna.basis = Basis(eje, inclinacion) * columna.basis
	esqueleto.set_bone_global_pose(huesos.Spine, columna)
	var cuello := esqueleto.get_bone_global_pose(huesos.Neck)
	cuello.basis = Basis(eje, -0.45 * inclinacion) * cuello.basis
	esqueleto.set_bone_global_pose(huesos.Neck, cuello)
	for lado in ["Right", "Left"]:
		var tobillo: int = huesos[lado + "Foot"]
		var signo := -1.0 if lado == "Right" else 1.0
		var destino := Vector3(signo * 0.105, 0.095, RETROCESO * flexion)
		var base := esqueleto.get_bone_global_pose(tobillo).basis.orthonormalized()
		Articulaciones.resolver(esqueleto, huesos[lado + "UpLeg"], huesos[lado + "Leg"],
				tobillo, marco * destino, marco.basis * Vector3(signo * 0.24, 0, 1), base)
		_apoyar_mano(lado, signo, smoothstep(0.0, 0.56, t))

func _apoyar_mano(lado: String, signo: float, peso: float) -> void:
	var mano: int = huesos[lado + "Hand"]
	var actual := esqueleto.get_bone_global_pose(mano)
	var cadera := esqueleto.get_bone_global_pose(huesos[lado + "UpLeg"]).origin
	var rodilla := esqueleto.get_bone_global_pose(huesos[lado + "Leg"]).origin
	var muslo := cadera.direction_to(rodilla)
	var lateral := (marco.basis.x * signo).normalized()
	var normal := marco.basis.y.slide(muslo).normalized()
	var destino := cadera.lerp(rodilla, 0.51) + (normal * 0.105 + lateral * 0.02) * marco.basis.y.length()
	var dedos := (muslo - normal * 0.10 - lateral * 0.14).normalized()
	var eje := marco.basis.x.slide(dedos).normalized()
	var base: Basis = Basis(eje, dedos.cross(eje), dedos) * palmas[lado]
	var codo := esqueleto.get_bone_global_pose(huesos[lado + "ForeArm"]).origin
	var hombro := esqueleto.get_bone_global_pose(huesos[lado + "Arm"]).origin
	var polo := (codo - hombro).normalized().lerp(lateral * 0.6 - marco.basis.z.normalized(), peso)
	Articulaciones.resolver(esqueleto, huesos[lado + "Arm"], huesos[lado + "ForeArm"], mano,
			actual.origin.lerp(destino, peso), polo, actual.basis.orthonormalized().slerp(base, peso))

func pasos(t: float, saliendo: bool) -> void:
	for i in pie.size():
		esqueleto.set_bone_pose(i, pie[i])
	var ciclo := (1.0 - t if saliendo else t) * TAU
	var peso := sin(PI * t)
	for lado in ["Right", "Left"]:
		var signo := -1.0 if lado == "Right" else 1.0
		var tobillo: int = huesos[lado + "Foot"]
		var origen := esqueleto.get_bone_global_pose(tobillo)
		var paso := Vector3(0, 0.065 * maxf(0, signo * sin(ciclo)), signo * 0.12 * cos(ciclo))
		var contacto := Vector3(signo * 0.105, 0.095, 0.0)
		var meta := origen.origin.lerp(marco * contacto, smoothstep(0.0, 1.0, t)) + marco.basis * paso * peso
		Articulaciones.resolver(esqueleto, huesos[lado + "UpLeg"], huesos[lado + "Leg"],
				tobillo, meta, marco.basis * Vector3(signo * 0.24, 0, 1), origen.basis.orthonormalized())
	if not saliendo and t < 0.35:
		for i in inicial.size():
			esqueleto.set_bone_pose(i, inicial[i].interpolate_with(esqueleto.get_bone_pose(i), smoothstep(0.0, 0.35, t)))
