extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Mide el agarre con la piel real de la malla mientras la hoja se mueve.
## Opciones: personaje y, si se quiere, una mano (Right o Left).

const CASOS := {
	"abrir desde la sala": [SALA, true], "abrir desde el pórtico": [PORTICO, true],
	"cerrar desde la sala": [SALA, false], "cerrar desde el pórtico": [PORTICO, false],
}

func probar() -> void:
	var personaje := opcion(1, "Abuelita")
	for cual: String in ["Right", "Left"]:
		if opcion(2, cual) != cual:
			continue
		for caso: String in CASOS:
			montar(personaje)
			dejar(not CASOS[caso][1], -1.0)
			puerta.derecha_ocupada = cual == "Left"
			puerta.izquierda_ocupada = cual == "Right"
			await pasos(2)
			var lugar := aproximar(CASOS[caso][0], CASOS[caso][1], false)
			await pasos(2)
			var etiqueta := "%s, %s, %s" % [personaje, caso, "derecha" if cual == "Right" else "izquierda"]
			if not puerta.pulsar():
				comprobar(etiqueta, false, [lugar, gesto.motivo])
				continue
			await _medir_gesto(etiqueta)
	terminar()

func _medir_gesto(etiqueta: String) -> void:
	var peor := {"pomo": 0.0, "hoja": 0.0, "palma": 0.0, "recorrido": 0.0}
	var dedos := {}
	var donde := Vector3.ZERO
	var fotogramas := 0
	var inicio: Vector3 = Vector3.ZERO
	for i in 240:
		await paso()
		if gesto.fase == Gesto.Fase.ACOMPANAR:
			var medida := contacto_piel()
			if medida.pomo > peor.pomo:
				donde = medida.donde
			for clave: String in ["pomo", "hoja"]:
				peor[clave] = maxf(peor[clave], medida[clave])
			peor.palma = maxf(peor.palma, absf(palma_a_pomo()))
			for dedo: String in medida.dedos:
				dedos[dedo] = maxf(dedos.get(dedo, 0.0), medida.dedos[dedo])
			var centro: Vector3 = copia.hoja * gesto._pomo.centro
			inicio = centro if fotogramas == 0 else inicio
			peor.recorrido = maxf(peor.recorrido, centro.distance_to(inicio))
			fotogramas += 1
		elif not gesto.esta_activo():
			break
	var tocan := 0
	var separacion := ""
	for dedo: String in dedos:
		tocan += 1 if dedo and dedos[dedo] < 0.004 else 0
		separacion += "%s %.1f " % [dedo if dedo else "palma", dedos[dedo] * 1000]
	comprobar(etiqueta, fotogramas > 0 and peor.palma < 0.01 and peor.pomo < 0.006 and peor.hoja < 0.004 and tocan >= 4 and dedos[""] < 0.004,
		"palma %.1f mm, hundida %.1f mm en %s, en la hoja %.1f mm, %d dedos tocan, acompaña %.0f cm en %.2f s" % [
			peor.palma * 1000, peor.pomo * 1000, donde, peor.hoja * 1000, tocan, peor.recorrido * 100, fotogramas / 60.0])
	print("        separación en mm: ", separacion)
