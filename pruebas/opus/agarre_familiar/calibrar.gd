extends "res://pruebas/opus/agarre_familiar/banco_comun.gd"
## Cierra cada dedo desde «abierta» hacia «cerrada» y detiene cada falange cuando
## su piel toca la malla. Lo hace por separado con cada personaje, porque el
## pulgar y los nudillos difieren, y escribe calibracion.gd.
## Opciones: <ruta absoluta de calibracion.gd>

const PASOS := 70
## Empieza algo más extendida que «abierta» por si esa postura ya tocara.
const INICIO := -0.5

func probar() -> void:
	var proporciones := {}
	var cierres := {}
	for personaje in ["Abuelita", "Abuelito"]:
		montar(personaje)
		proporciones[personaje] = Perfiles._proporcion_pulgar(esqueleto, "mixamorig_RightHand")
		cierres[personaje] = {}
		for id in objetos:
			malla_de(id)
		for i in 3:
			await get_tree().physics_frame
		for id in objetos:
			var datos := perfil_de(objetos[id])
			cierres[personaje][id] = {"derecha": _cerrar_mano(id, datos, false)}
			if datos.dos_manos:
				cierres[personaje][id]["izquierda"] = _cerrar_mano(id, datos, true)
	desmontar()
	_escribir(opcion(1), proporciones, cierres)
	terminar()

func _cerrar_mano(id: String, datos: Dictionary, izquierda: bool) -> Dictionary:
	var prefijo := "mixamorig_%sHand" % LADOS[int(izquierda)]
	var postura := Perfiles._postura(datos, izquierda)
	var ejes := Perfiles._marco_palma(esqueleto, prefijo, izquierda)
	var a_malla := mano_en_malla(id, datos, izquierda)
	var cierre := {}
	for dedo in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
		var largos := range(1, 5).map(func(tramo): return esqueleto.get_bone_rest(esqueleto.find_bone("%s%s%d" % [prefijo, dedo, tramo])).origin)
		var abierta: Array = postura.abierta[dedo]
		var tope: Array = postura.cerrada[dedo]
		var avance := [INICIO, INICIO, INICIO]
		var fijo := -1
		for paso in PASOS + 1:
			if fijo == 2:
				break
			var prueba := avance.duplicate()
			for k in range(fijo + 1, 3):
				prueba[k] = lerpf(INICIO, 1.0, paso / float(PASOS))
			var choque := _primer_choque(dedo, largos, _mezclar(dedo, abierta, tope, prueba), ejes, a_malla, fijo + 1)
			if choque < 0:
				avance = prueba
			elif paso == 0:
				print("YA TOCA ", Partida.personaje, " ", id, " ", prefijo, dedo, choque + 1)
				avance = [0.0, 0.0, 0.0]
				break
			else:
				# La falange que toca y las anteriores se quedan donde estaban.
				fijo = choque
		cierre[dedo] = _mezclar(dedo, abierta, tope, avance)
	return cierre

func _mezclar(dedo: String, abierta: Array, tope: Array, avance: Array) -> Array:
	var lista := []
	for k in 3:
		if dedo == "Thumb":
			lista.append((abierta[k] as Vector3).normalized().slerp((tope[k] as Vector3).normalized(), avance[k]))
		else:
			lista.append(lerpf(abierta[k], tope[k], avance[k]))
	if dedo != "Thumb":
		lista.append(lerpf(abierta[3], tope[3], avance[0]))
	return lista

## Primera falange desde «inicio» cuya piel toca la malla, o -1.
func _primer_choque(dedo: String, largos: Array, valores: Array, ejes: Basis, a_malla: Transform3D, inicio: int) -> int:
	var direcciones := Perfiles._direcciones(dedo, valores)
	var radios: Array = RADIOS_PULGAR if dedo == "Thumb" else RADIOS
	var punto: Vector3 = largos[0]
	for k in 3:
		var siguiente := punto + ejes * direcciones[k] * (largos[k + 1] as Vector3).length()
		if k >= inicio:
			for t in muestras(dedo, k):
				if toca(a_malla * punto.lerp(siguiente, t), radios[k]):
					return k
		punto = siguiente
	return -1

func _escribir(ruta: String, proporciones: Dictionary, cierres: Dictionary) -> void:
	var texto := "extends RefCounted\n## Generado por pruebas/opus/agarre_familiar/calibrar.gd. No editar a mano.\n## Cierre de cada dedo al tocar el objeto, con las unidades de posturas.gd.\n\n"
	texto += "## Largo del pulgar entre largo de la palma. Sirve para reconocer cada mano.\nconst PROPORCIONES := {"
	texto += ", ".join(proporciones.keys().map(func(p): return "\"%s\": %.3f" % [p, proporciones[p]])) + "}\n\nconst CIERRES := {\n"
	for personaje in cierres:
		texto += "\t\"%s\": {\n" % personaje
		for id in cierres[personaje]:
			texto += "\t\t\"%s\": {\n" % id
			for lado in cierres[personaje][id]:
				texto += "\t\t\t\"%s\": {%s},\n" % [lado, _dedos(cierres[personaje][id][lado])]
			texto += "\t\t},\n"
		texto += "\t},\n"
	texto += "}\n"
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	comprobar("escribe la calibración", archivo != null, ruta)
	if archivo:
		archivo.store_string(texto)

func _dedos(cierre: Dictionary) -> String:
	var lista := PackedStringArray()
	for dedo in cierre:
		var partes := PackedStringArray()
		for valor in cierre[dedo]:
			partes.append("Vector3(%.2f, %.2f, %.2f)" % [valor.x, valor.y, valor.z] if valor is Vector3 else "%d" % floori(valor))
		lista.append("\"%s\": [%s]" % [dedo, ", ".join(partes)])
	return ", ".join(lista)
