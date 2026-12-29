extends "res://pruebas/opus/prueba.gd"
## Banco aislado: la Jugadora real de node_3d.tscn, la fachada real y el
## controlador de prueba. El nivel no se pone en marcha.

const Gesto := preload("res://scripts/interaccion_puerta/gesto_puerta.gd")
const Pomo := preload("res://scripts/interaccion_puerta/agarre_pomo.gd")
const Ajustes := preload("res://recursos/interaccion_puerta/ajustes.gd")
const Controlador := preload("res://pruebas/opus/interaccion_puerta/puerta_de_prueba.gd")
const FACHADA := "res://escenas/fachada_portico.tscn"
const SALA := -1.0
const PORTICO := 1.0

## Copia las poses finales. Godot descarta el resultado de los modificadores al
## acabar el fotograma, así que hay que guardarlas aquí para medirlas.
class Copia extends SkeletonModifier3D:
	var poses: Array[Transform3D] = []
	var locales: Array[Transform3D] = []
	var hoja := Transform3D.IDENTITY
	var cuerpo: Node3D
	func _process_modification() -> void:
		var s := get_skeleton()
		poses.clear()
		locales.clear()
		for hueso in s.get_bone_count():
			poses.append(s.global_transform * s.get_bone_global_pose(hueso))
			locales.append(s.get_bone_pose(hueso))
		if is_instance_valid(cuerpo):
			hoja = cuerpo.global_transform

var jugadora: Jugadora
var esqueleto: Skeleton3D
var puerta: Node3D
var gesto: Gesto
var copia: Copia
var senales: Array[StringName] = []

func montar(personaje: String) -> void:
	desmontar()
	Partida.personaje = personaje
	var sueltos := Node.get_orphan_node_ids()
	var nivel := (load(JUEGO) as PackedScene).instantiate()
	jugadora = nivel.get_node("Jugadora")
	jugadora.owner = null
	nivel.remove_child(jugadora)
	add_child(jugadora)
	nivel.free()
	for id in Node.get_orphan_node_ids():
		if id not in sueltos:
			instance_from_id(id).free()
	jugadora.set_physics_process(false)
	esqueleto = jugadora.agarre_mano.get_parent()
	puerta = (load(FACHADA) as PackedScene).instantiate()
	puerta.set_script(Controlador)
	gesto = Gesto.new()
	puerta.gesto = gesto
	puerta.cuerpo = jugadora
	add_child(puerta)
	# Las pruebas siguen activas en pausa, pero el juego no.
	jugadora.process_mode = Node.PROCESS_MODE_PAUSABLE
	puerta.process_mode = Node.PROCESS_MODE_PAUSABLE
	gesto.configurar(jugadora.personaje, esqueleto)
	copia = Copia.new()
	copia.cuerpo = puerta.puerta
	esqueleto.add_child(copia)
	for nombre: StringName in [&"contacto_alcanzado", &"mano_liberada", &"gesto_finalizado"]:
		gesto.connect(nombre, func() -> void: senales.append(nombre))
	jugadora.quedarse_quieta()

func desmontar() -> void:
	for nodo in [jugadora, puerta]:
		if is_instance_valid(nodo):
			nodo.free()
	senales.clear()

func colocar(x: float, z: float, grados: float) -> void:
	jugadora.global_position = Vector3(x, 0, z)
	jugadora.personaje.rotation.y = deg_to_rad(grados)

## Coloca donde aconseja el módulo, partiendo del centro del umbral.
func aproximar(lado: float, abriendo: bool) -> Dictionary:
	colocar(0.0, 0.17 + lado * 0.75, 180.0 if lado > 0 else 0.0)
	puerta.fijar_sentido()
	var lugar: Dictionary = gesto.aproximacion(puerta, abriendo, puerta.derecha_ocupada, puerta.izquierda_ocupada)
	if not lugar.is_empty():
		jugadora.global_position = lugar.posicion
		jugadora.personaje.rotation.y = lugar.giro
	return lugar

func dejar(abierta: bool, sentido: float, progreso := -1.0) -> void:
	puerta.restaurar({"abierta": abierta, "sentido": sentido, "progreso": (1.0 if abierta else 0.0) if progreso < 0 else progreso})
	senales.clear()

func paso() -> void:
	await get_tree().physics_frame
	await get_tree().process_frame

func pasos(cuantos: int) -> void:
	for i in cuantos:
		await paso()

func hueso(nombre: String) -> Transform3D:
	return copia.poses[esqueleto.find_bone("mixamorig_" + nombre)]

## Piel de la mano calculada con los pesos reales de la malla, en el mundo.
var _piel := {}
func piel(lado: String) -> PackedVector3Array:
	var malla: MeshInstance3D = esqueleto.find_children("*", "MeshInstance3D", true, false)[0]
	if not _piel.has(malla.get_instance_id()):
		_piel.clear()
		_piel[malla.get_instance_id()] = {}
	var datos: Dictionary = _piel[malla.get_instance_id()]
	if not datos.has(lado):
		datos[lado] = _vertices_mano(malla, lado)
	var enlaces: Array[Transform3D] = []
	var skin := malla.skin
	for i in skin.get_bind_count():
		var indice := skin.get_bind_bone(i)
		if indice < 0:
			indice = esqueleto.find_bone(skin.get_bind_name(i))
		enlaces.append(copia.poses[indice] * skin.get_bind_pose(i))
	var puntos := PackedVector3Array()
	for v: Array in datos[lado]:
		var total := Vector3.ZERO
		for par: Vector2 in v[1]:
			total += enlaces[int(par.x)] * (v[0] as Vector3) * par.y
		puntos.append(total)
	return puntos

func _vertices_mano(malla: MeshInstance3D, lado: String) -> Array:
	var lista := []
	var skin := malla.skin
	var de_mano := {}
	for i in skin.get_bind_count():
		var indice := skin.get_bind_bone(i)
		var nombre := String(skin.get_bind_name(i)) if indice < 0 else esqueleto.get_bone_name(indice)
		if nombre.begins_with("mixamorig_%sHand" % lado):
			de_mano[i] = nombre.trim_prefix("mixamorig_%sHand" % lado).rstrip("1234")
	for superficie in malla.mesh.get_surface_count():
		var arreglos := malla.mesh.surface_get_arrays(superficie)
		var vertices: PackedVector3Array = arreglos[Mesh.ARRAY_VERTEX]
		var huesos: PackedInt32Array = arreglos[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = arreglos[Mesh.ARRAY_WEIGHTS]
		var n := huesos.size() / vertices.size()
		var vistos := {}
		for v in vertices.size():
			var suma := 0.0
			var pares := []
			var reparto := {}
			for k in n:
				var peso := pesos[v * n + k]
				if peso > 0.0:
					pares.append(Vector2(huesos[v * n + k], peso))
					if de_mano.has(huesos[v * n + k]):
						suma += peso
						var dedo: String = de_mano[huesos[v * n + k]]
						reparto[dedo] = reparto.get(dedo, 0.0) + peso
			if suma > 0.6 and not vistos.has(vertices[v]):
				vistos[vertices[v]] = true
				var dueno: String = reparto.keys().reduce(func(a: String, b: String) -> String: return a if reparto[a] >= reparto[b] else b)
				lista.append([vertices[v], pares, dueno])
	return lista

## Hundimiento en el pomo y en la hoja, y separación entre cada dedo y el pomo.
func contacto_piel() -> Dictionary:
	var a_hoja := copia.hoja.affine_inverse()
	var pomo: Dictionary = gesto._pomo
	var medida := {"pomo": 0.0, "hoja": 0.0, "donde": Vector3.ZERO, "dedos": {}}
	var mano: Dictionary = gesto._manos[gesto.lado]
	var a_palma: Transform3D = Transform3D((mano.palma as Basis).transposed()) * hueso(gesto.lado + "Hand").orthonormalized().affine_inverse()
	var puntos := piel(gesto.lado)
	var duenos: Array = _piel.values()[0][gesto.lado]
	for i in puntos.size():
		var local := a_hoja * puntos[i]
		var distancia := Pomo.distancia(pomo, local)
		if -distancia > medida.pomo:
			medida.pomo = -distancia
			# En ejes de la palma y largos de palma, para ajustar APOYO.
			medida.donde = (a_palma * puntos[i] / mano.largo).snappedf(0.01)
		var dedo: String = duenos[i][2]
		medida.dedos[dedo] = minf(medida.dedos.get(dedo, INF), distancia)
		var fondo: float = (local - pomo.centro).dot(pomo.eje) + pomo.fondo
		if local.x > _borde_libre():
			medida.hoja = maxf(medida.hoja, -fondo)
	return medida

func _borde_libre() -> float:
	return -1.54

## Distancia del punto de apoyo de la palma a la superficie del pomo.
func palma_a_pomo() -> float:
	var mano: Dictionary = gesto._manos[gesto.lado]
	var pose := hueso(gesto.lado + "Hand").orthonormalized()
	var punto: Vector3 = pose * ((mano.palma as Basis) * (Ajustes.APOYO * mano.largo))
	return Pomo.distancia(gesto._pomo, copia.hoja.affine_inverse() * punto)

## Sigue el movimiento fotograma a fotograma. Un tirón aparece como un cambio
## brusco de velocidad; un hueso estirado, como un cambio de posición local.
class Vigia:
	var banco: Node
	var manos := {}
	var velocidades := {}
	var giros := {}
	var salto := 0.0
	var velocidad := 0.0
	var giro := 0.0
	var tiron_giro := 0.0
	var donde := ""
	var estiramiento := 0.0
	var muneca := 0.0
	var brazos := {}
	var reposo: Array[Transform3D] = []
	func _init(dueno: Node) -> void:
		banco = dueno
		for i in banco.esqueleto.get_bone_count():
			reposo.append(banco.esqueleto.get_bone_pose(i))
	## Tras recolocar al personaje o dejar pasar tiempo sin mirar.
	func olvidar() -> void:
		manos.clear()
		velocidades.clear()
		giros.clear()
	func mirar() -> void:
		var copia: Copia = banco.copia
		for cual: String in ["Right", "Left"]:
			var punto: Vector3 = banco.hueso(cual + "Hand").origin - banco.jugadora.global_position
			if manos.has(cual):
				var nueva: Vector3 = punto - manos[cual]
				velocidad = maxf(velocidad, nueva.length() * 60.0)
				if velocidades.has(cual):
					salto = maxf(salto, nueva.distance_to(velocidades[cual]))
				velocidades[cual] = nueva
			manos[cual] = punto
		for i in copia.locales.size():
			estiramiento = maxf(estiramiento, copia.locales[i].origin.distance_to(reposo[i].origin) + (copia.locales[i].basis.get_scale() - Vector3.ONE).length() * 0.1)
			var actual := copia.locales[i].basis.get_rotation_quaternion()
			if giros.has(i):
				var paso: Quaternion = actual * (giros[i][0] as Quaternion).inverse()
				if paso.w < 0:
					paso = -paso
				var vector := paso.get_axis() * paso.get_angle() if paso.get_angle() > 0.0005 else Vector3.ZERO
				giro = maxf(giro, rad_to_deg(vector.length()))
				if giros[i].size() > 1:
					var cambio := rad_to_deg(vector.distance_to(giros[i][1]))
					if cambio > tiron_giro:
						tiron_giro = cambio
						donde = "%s en %s, alcance %.2f" % [banco.esqueleto.get_bone_name(i), Gesto.Fase.keys()[banco.gesto.fase], banco.gesto._alcance.valor]
				giros[i] = [actual, vector]
			else:
				giros[i] = [actual]
	## Mayor diferencia con la pose de reposo, para comprobar la recuperación.
	func residuo() -> float:
		var mayor := 0.0
		for i in reposo.size():
			var local: Transform3D = banco.copia.locales[i]
			mayor = maxf(mayor, local.origin.distance_to(reposo[i].origin))
			for eje in 3:
				mayor = maxf(mayor, local.basis[eje].distance_to(reposo[i].basis[eje]))
		return mayor
	func texto() -> String:
		return "mano %.2f m/s, tirón %.1f mm, giro %.1f°, tirón de giro %.1f° (%s)" % [velocidad, salto * 1000, giro, tiron_giro, donde]
	func suave() -> bool:
		return velocidad < 2.5 and salto < 0.012 and tiron_giro < 6.0
