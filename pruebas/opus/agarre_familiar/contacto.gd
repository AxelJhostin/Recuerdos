extends "res://pruebas/opus/agarre_familiar/banco_comun.gd"
## Mide en metros la mano ya colocada: esqueleto real, escala real y malla visible.
## El brazo es el provisional del banco. Opciones: <personaje>

const FALANGES := ["Index", "Middle", "Ring", "Pinky", "Thumb"]
## Hundimiento admitido de la piel. Las mallas son facetadas y el radio es medio.
const HUNDIDO := 0.004
## Una falange «apoya» si su piel queda a menos de esto de la superficie.
const APOYO := 0.006
## El carrito no tiene fondo: la palma lo sostiene donde no hay malla que medir.
const SIN_FONDO := ["carrito_juguete_conservado"]
var peor_marcador := 0.0

func probar() -> void:
	montar(opcion(1, "Abuelita"))
	for id in objetos:
		malla_de(id)
	for i in 3:
		await get_tree().physics_frame
	var sin_apoyo := []
	var hundidos := []
	var cruzados := []
	var cortos := []
	var a_medias := []
	print("objeto | tipo | mano | dedos que apoyan | hundimiento mm | alcance que falta mm")
	for id in objetos:
		var datos := sujetar(id)
		await asentar()
		for izquierda in ([false, true] if datos.dos_manos else [false]):
			var lado: String = LADOS[int(izquierda)]
			var medida := _medir(id, datos, lado)
			var falta: float = dedos.faltante[lado] * 1000
			print("%s | %s | %s | %s | %.1f | %.0f" % [id, datos.tipo, lado, ", ".join(medida.apoyan), medida.hundido * 1000, falta])
			var clave: String = id + " " + lado
			if medida.apoyan.size() < 2 and id not in SIN_FONDO:
				sin_apoyo.append("%s (%s)" % [clave, ", ".join(medida.apoyan)])
			if medida.hundido > HUNDIDO:
				hundidos.append("%s %s %.1f mm" % [clave, medida.peor, medida.hundido * 1000])
			if not medida.cruzan.is_empty():
				cruzados.append("%s %s" % [clave, medida.cruzan])
			if falta > 0.5:
				cortos.append("%s %.0f mm" % [clave, falta])
		# Al cerrar y al abrir: ningún hueso debe pasar por dentro del objeto.
		for cierre in [0.25, 0.5, 0.75, 0.25, 0.0]:
			cerrar(datos, cierre)
			await asentar()
			for lado in dedos.manos:
				var medida := _medir(id, datos, lado)
				if not medida.cruzan.is_empty() or medida.hundido > HUNDIDO:
					a_medias.append("%s %s a %.2f: %s %.1f mm %s" % [id, lado, cierre, medida.peor, medida.hundido * 1000, medida.cruzan])
	comprobar("marcador y palma a menos de 1 cm", peor_marcador < 0.01, "%.2f mm" % (peor_marcador * 1000))
	comprobar("al menos dos dedos apoyan en cada mano", sin_apoyo.is_empty(), sin_apoyo)
	comprobar("la piel no se hunde más de 4 mm", hundidos.is_empty(), hundidos)
	comprobar("ningún hueso atraviesa la malla", cruzados.is_empty(), cruzados)
	comprobar("tampoco a 25, 50 y 75 % ni al volver", a_medias.is_empty(), a_medias)
	comprobar("los dos brazos alcanzan su contacto", cortos.is_empty(), cortos)
	desmontar()
	terminar()

func _medir(id: String, datos: Dictionary, lado: String) -> Dictionary:
	var objeto: Node3D = objetos[id]
	var origen := malla_de(id)
	# De mundo a la copia de colisión: sin giro ni posición, pero con la escala.
	var a_malla := Transform3D(Basis.IDENTITY, origen) * objeto.global_transform.orthonormalized().affine_inverse()
	var apoyo := Perfiles.apoyo_palma(esqueleto, datos, lado == "Left")
	var punto: Vector3 = (datos.derecha if lado == "Right" else datos.izquierda).origin
	if dedos.faltante[lado] < 0.0005:
		peor_marcador = maxf(peor_marcador, (hueso_global(lado + "Hand") * apoyo.origin).distance_to(objeto.global_transform * punto))
	var medida := {"apoyan": PackedStringArray(), "cruzan": [], "hundido": 0.0, "peor": ""}
	for dedo in FALANGES:
		var radios: Array = RADIOS_PULGAR if dedo == "Thumb" else RADIOS
		var cerca := 1.0
		for k in 3:
			var a := a_malla * hueso_global("%sHand%s%d" % [lado, dedo, k + 1]).origin
			var b := a_malla * hueso_global("%sHand%s%d" % [lado, dedo, k + 2]).origin
			if k > 0 and cruza(a, b):
				medida.cruzan.append(dedo + str(k + 1))
			for t in muestras(dedo, k):
				var hueco: float = distancia(a.lerp(b, t)) - radios[k]
				cerca = minf(cerca, hueco)
				if -hueco > medida.hundido:
					medida.hundido = -hueco
					medida.peor = dedo + str(k + 1)
		if cerca < APOYO:
			medida.apoyan.append(dedo)
	return medida
