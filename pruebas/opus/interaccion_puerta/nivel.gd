extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## La casa real, con muebles, paredes y luces. Opción: personaje.
## Desde muchos puntos del umbral: el lugar que aconseja aproximacion() está
## libre, se llega en línea recta y el gesto termina bien.

const CASOS := {
	"abrir desde la sala": [SALA, true], "abrir desde el pórtico": [PORTICO, true],
	"cerrar desde la sala": [SALA, false], "cerrar desde el pórtico": [PORTICO, false],
}

func probar() -> void:
	montar(opcion(1, "Abuelita"), true)
	await pasos(10)
	comprobar("la casa real carga con el módulo", is_instance_valid(puerta) and gesto.get_parent() == esqueleto, origen)
	for caso: String in CASOS:
		for con_ritmo: bool in [true, false]:
			await _caso(caso, CASOS[caso][0], CASOS[caso][1], con_ritmo)
	terminar()

func _caso(nombre: String, lado: float, abrir: bool, con_ritmo: bool) -> void:
	puerta.con_ritmo = con_ritmo
	var cuenta := {"salidas": 0, "sin lugar": 0, "detenida por el cuerpo": 0, "gestos": 0, "completos": 0}
	var vigia := Vigia.new(self)
	vigia.mirar_brazo = true
	var malas := []
	for x: float in [-1.1, -0.4, 0.3, 1.0]:
		for d: float in [0.55, 1.0, 1.45]:
			gesto.cancelar(true)
			dejar(not abrir, -1.0)
			colocar(x, 0.17 + lado * d, 180.0 if lado > 0 else 0.0)
			await pasos(2)
			if not _libre(jugadora.global_position):
				continue
			cuenta.salidas += 1
			puerta.fijar_sentido()
			var lugar: Dictionary = gesto.aproximacion(puerta, abrir, false, false, 1.3, _alcanzable)
			vigia.olvidar()
			if lugar.is_empty():
				cuenta["sin lugar"] += 1
				# Aun así la puerta debe obedecer.
				puerta.pulsar()
				if not await _acabar(vigia, abrir):
					# El cuerpo en el camino de la hoja ya la detenía antes.
					cuenta["detenida por el cuerpo"] += 1
					if not puerta.bloqueada or gesto.esta_activo():
						malas.append([x, d, "la puerta no terminó"])
				continue
			if not _alcanzable(lugar.posicion):
				malas.append([x, d, "ocupado", lugar.posicion - origen])
				continue
			jugadora.global_position = lugar.posicion
			jugadora.personaje.rotation.y = lugar.giro
			await pasos(2)
			senales.clear()
			vigia.olvidar()
			if not puerta.pulsar():
				malas.append([x, d, "no aceptó", gesto.motivo])
				continue
			cuenta.gestos += 1
			if await _acabar(vigia, abrir) and senales == [&"contacto_alcanzado", &"mano_liberada", &"gesto_finalizado"]:
				cuenta.completos += 1
			else:
				malas.append([x, d, "incompleto", senales.duplicate(), "hoja %.2f" % puerta.progreso])
	comprobar("%s%s" % [nombre, "" if con_ritmo else ", sin ritmo()"],
		malas.is_empty() and cuenta.gestos > 0 and cuenta.gestos == cuenta.completos and vigia.residuo() < 0.0005
			and vigia.brazo < 0.01 and (not con_ritmo or (vigia.en_hoja < 0.01 and vigia.suave())),
		[cuenta, malas.slice(0, 4), vigia.texto(), "brazo en la pared %.0f mm %s" % [vigia.brazo * 1000, vigia.brazo_en], "en la hoja %.0f mm" % (vigia.en_hoja * 1000)])

func _acabar(vigia: Vigia, abrir: bool) -> bool:
	for i in 300:
		await paso()
		vigia.mirar()
		if not gesto.esta_activo() and puerta.progreso == (1.0 if abrir else 0.0):
			await pasos(2)
			return true
	return false
