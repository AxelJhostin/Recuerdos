extends RefCounted
## Geometría de la puerta y de la mano. Sin estado: no guarda nodos y no cambia
## lo que recibe. El marco de cada pomo está en el espacio del cuerpo que gira,
## por eso sigue siendo válido con la puerta en cualquier posición.

const Ajustes := preload("res://recursos/interaccion_puerta/ajustes.gd")
const DEDOS := ["Index", "Middle", "Ring", "Pinky", "Thumb"]

## Cuerpo que gira con la hoja, o null si la puerta no tiene pomos reconocibles.
static func cuerpo_de(puerta: Node) -> Node3D:
	for malla in puerta.find_children("Pomo*", "MeshInstance3D", true, false):
		var nodo: Node = malla
		while nodo and nodo != puerta.get_parent():
			if nodo is AnimatableBody3D:
				return nodo
			nodo = nodo.get_parent()
		return malla.get_parent() as Node3D
	return null

## Un diccionario por pomo, en el espacio de «cuerpo»: centro, eje hacia fuera,
## radio, saliente (semieje a lo largo del eje) y fondo (del centro a la hoja).
static func pomos(cuerpo: Node3D) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var hoja: Array[AABB] = []
	for malla: MeshInstance3D in cuerpo.find_children("*", "MeshInstance3D", true, false):
		var caja := _relativo(malla, cuerpo) * malla.get_aabb()
		if malla.name.begins_with("Pomo"):
			lista.append({"nombre": String(malla.name), "caja": caja, "centro": caja.get_center()})
		else:
			hoja.append(caja)
	if lista.is_empty() or hoja.is_empty():
		return lista
	var medio := Vector3.ZERO
	for pomo in lista:
		medio += pomo.centro / lista.size()
	for pomo in lista:
		var eje: Vector3 = pomo.centro - medio
		if eje.length() < 0.01:
			# Un solo pomo: la cara de la hoja más cercana indica hacia dónde sale.
			var total := hoja[0]
			for caja in hoja:
				total = total.merge(caja)
			eje = Vector3(0, 0, pomo.centro.z - total.get_center().z)
		eje = eje.normalized()
		pomo.eje = eje
		var mitad: Vector3 = pomo.caja.size * 0.5
		pomo.saliente = absf(mitad.dot(eje.abs()))
		pomo.radio = mitad.y
		var cara := -INF
		for caja in hoja:
			cara = maxf(cara, caja.get_support(eje).dot(eje))
		pomo.fondo = pomo.centro.dot(eje) - cara
		pomo.erase("caja")
	return lista

static func _relativo(nodo: Node3D, base: Node3D) -> Transform3D:
	var total := Transform3D.IDENTITY
	while nodo and nodo != base:
		total = nodo.transform * total
		nodo = nodo.get_parent() as Node3D
	return total

## Pomo de la cara de la hoja donde está el personaje.
static func elegir(lista: Array[Dictionary], posicion: Vector3) -> Dictionary:
	var mejor := {}
	var mayor := -INF
	for pomo in lista:
		var lado: float = (posicion - pomo.centro).dot(pomo.eje)
		if lado > mayor:
			mayor = lado
			mejor = pomo
	return mejor

## Distancia con signo de un punto a la superficie del pomo, casi exacta para
## un elipsoide tan próximo a una esfera.
static func distancia(pomo: Dictionary, punto: Vector3) -> float:
	var desde: Vector3 = punto - pomo.centro
	var largo: float = desde.dot(pomo.eje)
	var ancho: float = (desde - pomo.eje * largo).length()
	var a := Vector2(largo / pomo.saliente, ancho / pomo.radio).length()
	if a < 0.0001:
		return -pomo.radio
	return a * (a - 1.0) / Vector2(largo / (pomo.saliente * pomo.saliente), ancho / (pomo.radio * pomo.radio)).length()

## Punto de la superficie cuya normal es «normal».
static func superficie(pomo: Dictionary, normal: Vector3) -> Vector3:
	var largo: float = normal.dot(pomo.eje)
	var ancho: Vector3 = normal - pomo.eje * largo
	var escala := sqrt(pow(largo * pomo.saliente, 2) + ancho.length_squared() * pow(pomo.radio, 2))
	return pomo.centro + (pomo.eje * largo * pow(pomo.saliente, 2) + ancho * pow(pomo.radio, 2)) / escala

## Datos fijos de una mano: ejes de la palma en el hueso (x hacia el índice, y
## hacia los nudillos, z saliendo de la palma), largo de la palma en metros y
## cadenas de los dedos. Vacío si faltan huesos esenciales.
static func mano(esqueleto: Skeleton3D, lado: String, unidad: float) -> Dictionary:
	var prefijo := "mixamorig_%sHand" % lado
	var ids := {}
	for nombre in ["", "Index1", "Middle1", "Pinky1"]:
		ids[nombre] = esqueleto.find_bone(prefijo + nombre)
		if ids[nombre] < 0:
			return {}
	var indice := esqueleto.get_bone_rest(ids.Index1).origin
	var x := (indice - esqueleto.get_bone_rest(ids.Pinky1).origin).normalized()
	var medio := esqueleto.get_bone_rest(ids.Middle1).origin
	var y := medio.slide(x).normalized()
	var datos := {
		"hueso": ids[""],
		# En la izquierda la base es reflejada: solo describe direcciones.
		"palma": Basis(x, y, x.cross(y) if lado == "Right" else y.cross(x)),
		"largo": medio.length() * unidad,
		"dedos": {},
	}
	for dedo: String in DEDOS:
		var cadena := PackedInt32Array()
		for tramo in range(1, 5):
			var hueso := esqueleto.find_bone(prefijo + dedo + str(tramo))
			if hueso >= 0:
				cadena.append(hueso)
		if cadena.size() == 4:
			datos.dedos[dedo] = cadena
	return datos

## Mano apoyada en el pomo, en el espacio del cuerpo de la puerta. La palma mira
## a la superficie y los dedos siguen «avance», la dirección del antebrazo.
static func apoyar(datos: Dictionary, pomo: Dictionary, normal: Vector3, avance: Vector3, derecha: bool) -> Transform3D:
	var z := -normal
	var y := avance.slide(z).normalized()
	var x := y.cross(z) if derecha else z.cross(y)
	var meta := Basis(x, y, z)
	var base := (meta * (datos.palma as Basis).transposed()).orthonormalized()
	return Transform3D(base, superficie(pomo, normal) - meta * (Ajustes.APOYO * datos.largo))

## Rotaciones locales absolutas de los dedos para la mano abierta y para la mano
## cerrada sobre el pomo. Cada articulación avanza hasta que su falange toca.
## Hueso -> [abierta, cerrada, inicio, fin].
static func dedos(esqueleto: Skeleton3D, datos: Dictionary, pomo: Dictionary, agarre: Transform3D, unidad: float) -> Dictionary:
	var resultado := {}
	for dedo: String in datos.dedos:
		var huesos: PackedInt32Array = datos.dedos[dedo]
		var abierta := PackedFloat32Array([0, 0, 0])
		var cerrada := PackedFloat32Array([0, 0, 0])
		for tramo in 3:
			_doblar(esqueleto, datos, pomo, agarre, unidad, dedo, tramo, abierta, 0.022, 0.45)
			_doblar(esqueleto, datos, pomo, agarre, unidad, dedo, tramo, cerrada, 0.0, 1.0)
		var a := _orientar(esqueleto, huesos, datos.palma, _direcciones(dedo, abierta))
		var b := _orientar(esqueleto, huesos, datos.palma, _direcciones(dedo, cerrada))
		var orden: Vector2 = Ajustes.ORDEN[dedo]
		for tramo in 3:
			resultado[huesos[tramo]] = [a[tramo], b[tramo], orden.x, orden.y]
	return resultado

## Mayor flexión de la articulación «tramo» que deja su falange a «margen» de la
## superficie. Bisección sobre el primer contacto.
static func _doblar(esqueleto: Skeleton3D, datos: Dictionary, pomo: Dictionary, agarre: Transform3D, unidad: float, dedo: String, tramo: int, flexion: PackedFloat32Array, margen: float, tope: float) -> void:
	const PASOS := 16
	var libre := 0.0
	for paso in range(1, PASOS + 1):
		flexion[tramo] = tope * paso / PASOS
		if _toca(esqueleto, datos, pomo, agarre, unidad, dedo, tramo, flexion, margen):
			var ocupado := flexion[tramo]
			for i in 5:
				flexion[tramo] = (libre + ocupado) * 0.5
				if _toca(esqueleto, datos, pomo, agarre, unidad, dedo, tramo, flexion, margen):
					ocupado = flexion[tramo]
				else:
					libre = flexion[tramo]
			break
		libre = flexion[tramo]
	flexion[tramo] = libre

static func _toca(esqueleto: Skeleton3D, datos: Dictionary, pomo: Dictionary, agarre: Transform3D, unidad: float, dedo: String, tramo: int, flexion: PackedFloat32Array, margen: float) -> bool:
	var puntos := falanges(esqueleto, datos, dedo, _direcciones(dedo, flexion), unidad)
	var radio: float = (Ajustes.RADIOS_PULGAR if dedo == "Thumb" else Ajustes.RADIOS)[tramo] + margen
	for u: float in [0.5, 1.0]:
		var punto := agarre * puntos[tramo].lerp(puntos[tramo + 1], u)
		if distancia(pomo, punto) < radio:
			return true
		if (punto - pomo.centro).dot(pomo.eje) < radio - pomo.fondo:
			return true
	return false

## Las cuatro articulaciones del dedo en metros, en los ejes del hueso de la mano.
static func falanges(esqueleto: Skeleton3D, datos: Dictionary, dedo: String, direcciones: Array[Vector3], unidad: float) -> PackedVector3Array:
	var huesos: PackedInt32Array = datos.dedos[dedo]
	var puntos := PackedVector3Array([esqueleto.get_bone_rest(huesos[0]).origin * unidad])
	for tramo in 3:
		var largo := esqueleto.get_bone_rest(huesos[tramo + 1]).origin.length() * unidad
		puntos.append(puntos[tramo] + (datos.palma as Basis) * direcciones[tramo] * largo)
	return puntos

## «flexion» va de 0 (extendida) a 1 (cierre máximo) en cada articulación.
static func _direcciones(dedo: String, flexion: PackedFloat32Array) -> Array[Vector3]:
	var lista: Array[Vector3] = []
	if dedo == "Thumb":
		for tramo in 3:
			var hacia: Vector3 = Ajustes.PULGAR_ABIERTO[tramo].normalized().slerp(Ajustes.PULGAR_CERRADO[tramo].normalized(), flexion[tramo])
			lista.append(hacia)
		return lista
	var abierta: Array = Ajustes.ABIERTA[dedo]
	var cerrada: Array = Ajustes.CERRADA[dedo]
	var lado := deg_to_rad(lerpf(abierta[3], cerrada[3], flexion[0]))
	var recto := Vector3(sin(lado), cos(lado), 0.0)
	var angulo := 0.0
	for tramo in 3:
		angulo += deg_to_rad(lerpf(abierta[tramo], cerrada[tramo], flexion[tramo]))
		lista.append(recto * cos(angulo) + Vector3.BACK * sin(angulo))
	return lista

## Gira cada falange lo justo para que apunte a su dirección, sin torsión.
static func _orientar(esqueleto: Skeleton3D, huesos: PackedInt32Array, palma: Basis, direcciones: Array[Vector3]) -> Array[Quaternion]:
	var lista: Array[Quaternion] = []
	var padre := Quaternion.IDENTITY
	for tramo in 3:
		var reposo := esqueleto.get_bone_rest(huesos[tramo]).basis.get_rotation_quaternion()
		var hacia := esqueleto.get_bone_rest(huesos[tramo + 1]).origin.normalized()
		var giro := Quaternion(padre * (reposo * hacia), (palma * direcciones[tramo]).normalized())
		var local := (padre.inverse() * giro * padre * reposo).normalized()
		lista.append(local)
		padre = (padre * local).normalized()
	return lista
