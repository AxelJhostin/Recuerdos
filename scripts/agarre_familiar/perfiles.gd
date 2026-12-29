extends RefCounted
## Postura de los dedos y puntos de contacto al sostener un objeto. No tiene
## estado: no guarda esqueletos ni nodos y nunca modifica lo que recibe.
## Las posturas están en recursos/agarre_familiar/posturas.gd y el modo de uso en
## pruebas/opus/agarre_familiar/CONTRATO_AGARRE.md.

const Posturas := preload("res://recursos/agarre_familiar/posturas.gd")
const DEDOS := ["Index", "Middle", "Ring", "Pinky"]
## Tramo del cierre en que se mueve cada dedo. El meñique empieza y el pulgar
## termina, así la mano no se cierra como una pinza mecánica.
const TIEMPOS := {
	"Pinky": Vector2(0.0, 0.82), "Ring": Vector2(0.03, 0.86), "Middle": Vector2(0.07, 0.91),
	"Index": Vector2(0.12, 0.96), "Thumb": Vector2(0.18, 1.0),
}

## «limites_locales» es la caja visible en el espacio de la raíz del objeto, sin
## su escala. Las transformaciones devueltas están en ese mismo espacio.
static func perfil(objeto: Node3D, limites_locales: AABB) -> Dictionary:
	var ajuste: Dictionary = Posturas.OBJETOS.get(_identificador(objeto), {})
	var escala := (objeto.global_basis if objeto.is_inside_tree() else objeto.basis).get_scale()
	var tamano := limites_locales.size * escala
	var datos := {
		"tipo": ajuste.get("tipo", _tipo_por_forma(objeto, tamano)),
		"derecha": _contacto(objeto, limites_locales, escala),
		"dos_manos": ajuste.has("izquierda"),
		"izquierda": Transform3D.IDENTITY,
	}
	if datos.dos_manos:
		datos.izquierda = ajuste.izquierda
	return datos

static func _identificador(objeto: Node) -> String:
	return objeto.scene_file_path.get_file().get_basename().trim_suffix("_Innerscene").to_lower()

static func _tipo_por_forma(objeto: Node3D, tamano: Vector3) -> StringName:
	if objeto.is_in_group("con_asa"):
		return &"asa"
	return &"pinza" if tamano.y < 0.06 else &"palma"

static func _contacto(objeto: Node3D, caja: AABB, escala: Vector3) -> Transform3D:
	var marcador := objeto.get_node_or_null("ContactoMano") as Node3D
	if marcador:
		return marcador.transform.orthonormalized()
	# Costado derecho, por encima del centro y 1,5 cm hacia dentro.
	var dentro := maxf(0.0, caja.size.x * 0.5 - 0.015 / maxf(absf(escala.x), 0.001))
	return Transform3D(Basis.IDENTITY, caja.get_center() + Vector3(dentro, caja.size.y * 0.25, 0.0))

## Calcula una vez las rotaciones de la mano abierta y cerrada. Parte de las
## orientaciones de reposo del modelo, que difieren entre personajes y lados.
static func preparar(esqueleto: Skeleton3D, datos: Dictionary, izquierda: bool) -> Dictionary:
	if not is_instance_valid(esqueleto):
		return {}
	var prefijo := "mixamorig_%sHand" % ("Left" if izquierda else "Right")
	var palma := _marco_palma(esqueleto, prefijo, izquierda)
	if palma == Basis.IDENTITY:
		return {}
	var postura: Dictionary = Posturas.TIPOS.get(datos.get("tipo", &"palma"), Posturas.TIPOS.palma)
	var preparacion := {}
	for dedo in DEDOS + ["Thumb"]:
		var huesos := _cadena(esqueleto, prefijo + dedo)
		if huesos.is_empty():
			continue
		var tiempo: Vector2 = TIEMPOS[dedo]
		var abierta := _orientar(esqueleto, huesos, palma, _direcciones(dedo, postura.abierta[dedo]))
		var cerrada := _orientar(esqueleto, huesos, palma, _direcciones(dedo, postura.cerrada[dedo]))
		for tramo in 3:
			preparacion[huesos[tramo]] = [abierta[tramo], cerrada[tramo], tiempo.x, tiempo.y]
	return preparacion

## Rotación local absoluta de cada hueso de los dedos. 0.0 es la mano relajada
## que se acerca y 1.0 el agarre completo.
static func rotaciones(preparacion: Dictionary, cierre: float) -> Dictionary:
	var valor := clampf(cierre, 0.0, 1.0) if is_finite(cierre) else 0.0
	var giros := {}
	for hueso: int in preparacion:
		var datos: Array = preparacion[hueso]
		giros[hueso] = (datos[0] as Quaternion).slerp(datos[1], smoothstep(datos[2], datos[3], valor)).normalized()
	return giros

## Ejes de la palma en el espacio del hueso de la mano: x hacia el índice,
## y hacia los nudillos, z saliendo de la palma. En la izquierda la base es
## reflejada, por eso solo se usa para describir direcciones.
static func _marco_palma(esqueleto: Skeleton3D, prefijo: String, izquierda: bool) -> Basis:
	if esqueleto.find_bone(prefijo) < 0:
		return Basis.IDENTITY
	var nudillos: Array[Vector3] = []
	for dedo in DEDOS:
		var hueso := esqueleto.find_bone(prefijo + dedo + "1")
		if hueso >= 0:
			nudillos.append(esqueleto.get_bone_rest(hueso).origin)
	if nudillos.size() < 2:
		return Basis.IDENTITY
	var x := (nudillos[0] - nudillos[-1]).normalized()
	var centro := esqueleto.find_bone(prefijo + "Middle1")
	var y := (esqueleto.get_bone_rest(centro).origin if centro >= 0 else nudillos[0].lerp(nudillos[-1], 0.5)).slide(x).normalized()
	if x.is_zero_approx() or y.is_zero_approx():
		return Basis.IDENTITY
	return Basis(x, y, y.cross(x) if izquierda else x.cross(y))

## Los tres huesos móviles y la punta, o vacío si falta alguno.
static func _cadena(esqueleto: Skeleton3D, nombre: String) -> PackedInt32Array:
	var huesos := PackedInt32Array()
	for tramo in range(1, 5):
		var hueso := esqueleto.find_bone(nombre + str(tramo))
		if hueso < 0:
			return PackedInt32Array()
		huesos.append(hueso)
	return huesos

## Dirección de cada falange en los ejes de la palma.
static func _direcciones(dedo: String, valores: Array) -> Array[Vector3]:
	var lista: Array[Vector3] = []
	if dedo == "Thumb":
		for valor: Vector3 in valores:
			lista.append(valor.normalized())
		return lista
	# Flexión de cada articulación y separación lateral hacia el índice, en grados.
	var separacion := deg_to_rad(valores[3])
	var recto := Vector3(sin(separacion), cos(separacion), 0.0)
	var flexion := 0.0
	for tramo in 3:
		flexion += deg_to_rad(valores[tramo])
		lista.append(recto * cos(flexion) + Vector3.BACK * sin(flexion))
	return lista

## Gira cada falange lo justo para que apunte a su dirección, sin torsión añadida.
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
