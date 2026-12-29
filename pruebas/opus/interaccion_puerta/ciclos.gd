extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Treinta aperturas y treinta cierres seguidos por personaje, alternando lado
## de llegada y mano. Opciones: personaje y número de ciclos.

func probar() -> void:
	montar(opcion(1, "Abuelita"))
	dejar(false, -1.0)
	await pasos(3)
	var ciclos := int(opcion(2, "30"))
	var vigia := Vigia.new(self)
	var nodos := 0
	var objetos := 0
	var recursos := 0
	var contactos := 0
	var peor_final := 0.0
	var palma := 0.0
	var duraciones := PackedFloat32Array()
	var primera := []
	var deriva := 0.0
	for ciclo in ciclos:
		# Cada cuatro ciclos se repite la misma combinación.
		var lado := PORTICO if ciclo % 2 == 0 else SALA
		puerta.derecha_ocupada = ciclo % 4 >= 2
		for abrir: bool in [true, false]:
			aproximar(lado, abrir)
			vigia.olvidar()
			await pasos(2)
			senales.clear()
			puerta.pulsar()
			var pasos_gesto := 0
			var huella := PackedVector3Array()
			for i in 300:
				await paso()
				vigia.mirar()
				if gesto.fase == Gesto.Fase.ACOMPANAR:
					palma = maxf(palma, absf(palma_a_pomo()))
					if huella.is_empty():
						huella = _mano()
				if gesto.esta_activo():
					pasos_gesto += 1
				elif puerta.progreso == (1.0 if abrir else 0.0):
					break
			duraciones.append(pasos_gesto / 60.0)
			contactos += 1 if senales == [&"contacto_alcanzado", &"mano_liberada", &"gesto_finalizado"] else 0
			await pasos(2)
			peor_final = maxf(peor_final, vigia.residuo())
			var turno := (ciclo % 4) * 2 + (0 if abrir else 1)
			if primera.size() <= turno:
				primera.append(huella)
			elif huella.size() == primera[turno].size():
				for i in huella.size():
					deriva = maxf(deriva, huella[i].distance_to(primera[turno][i]))
		if ciclo == 3:
			await _sin_sonidos()
			nodos = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			objetos = int(Performance.get_monitor(Performance.OBJECT_COUNT))
			recursos = int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	await _sin_sonidos()
	comprobar("contacto y señales completas en cada gesto", contactos == ciclos * 2, "%d de %d" % [contactos, ciclos * 2])
	comprobar("la pose de reposo se recupera", peor_final < 0.0005, peor_final)
	comprobar("el último ciclo repite al primero", deriva < 0.0005, "%.3f mm" % (deriva * 1000))
	comprobar("los huesos no se estiran ni cambian de escala", vigia.estiramiento < 0.0001, vigia.estiramiento)
	comprobar("la palma sigue al pomo", palma < 0.002, "%.2f mm" % (palma * 1000))
	comprobar("movimiento continuo", vigia.suave(), vigia.texto())
	var orden := Array(duraciones)
	orden.sort()
	comprobar("duración contenida", orden[-1] < 2.2, "de %.2f a %.2f s" % [orden[0], orden[-1]])
	comprobar("sin nodos, objetos ni recursos acumulados", nodos == int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			and recursos == int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
			and absi(objetos - int(Performance.get_monitor(Performance.OBJECT_COUNT))) < 5,
			[nodos, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), objetos, Performance.get_monitor(Performance.OBJECT_COUNT), recursos, Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
	terminar()

## Forma de la mano respecto a la muñeca en el primer instante de contacto.
func _mano() -> PackedVector3Array:
	var muneca := hueso(gesto.lado + "Hand").affine_inverse()
	var puntos := PackedVector3Array()
	for dedo: String in ["Thumb4", "Index4", "Middle4", "Ring4", "Pinky4"]:
		puntos.append(muneca * hueso(gesto.lado + "Hand" + dedo).origin)
	puntos.append(copia.hoja.affine_inverse() * hueso(gesto.lado + "Hand").origin)
	puntos.append(jugadora.global_transform.affine_inverse() * hueso("Head").origin)
	return puntos

## Los chirridos de la puerta se liberan solos al terminar, en tiempo real.
func _sin_sonidos() -> void:
	var limite := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < limite and not puerta.find_children("*", "AudioStreamPlayer", true, false).is_empty():
		OS.delay_msec(20)
		await paso()
