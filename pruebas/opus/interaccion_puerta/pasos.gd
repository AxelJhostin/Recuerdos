extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Secuencia completa en la casa real: pulsar G lejos del pomo, dar los pasos
## caminando de verdad y hacer el gesto. Opción: personaje.

const CASOS := {
	"abrir desde la sala": [SALA, true], "abrir desde el pórtico": [PORTICO, true],
	"cerrar desde la sala": [SALA, false], "cerrar desde el pórtico": [PORTICO, false],
}

func probar() -> void:
	montar(opcion(1, "Abuelita"), true)
	await pasos(10)
	for caso: String in CASOS:
		await _caso(caso, CASOS[caso][0], CASOS[caso][1])
	await _arrepentirse()
	terminar()

func _colocar(lado: float, x: float, d: float, abrir: bool) -> void:
	gesto.cancelar(true)
	puerta.soltar_pasos()
	dejar(not abrir, -1.0)
	colocar(x, 0.17 + lado * d, 180.0 if lado > 0 else 0.0)
	jugadora.quedarse_quieta()
	await pasos(2)
	senales.clear()

func _caso(nombre: String, lado: float, abrir: bool) -> void:
	var cuenta := {"con gesto": 0, "sin gesto": 0, "detenida por el cuerpo": 0}
	var malas := []
	var mayor := 0.0
	var desvio := 0.0
	for x: float in [-0.9, -0.3, 0.3, 0.9]:
		for d: float in [0.6, 1.1, 1.45]:
			await _colocar(lado, x, d, abrir)
			if not _libre(jugadora.global_position):
				continue
			puerta.pulsar_acercando(_alcanzable)
			var lugar: Dictionary = puerta.llegada.duplicate()
			var fin := false
			for i in 400:
				await paso()
				if puerta.llegada.is_empty() and lugar.has("posicion") and senales.is_empty() and gesto.fase == Gesto.Fase.APROXIMAR:
					desvio = maxf(desvio, Vector2(jugadora.global_position.x - lugar.posicion.x, jugadora.global_position.z - lugar.posicion.z).length())
				if not gesto.esta_activo() and puerta.llegada.is_empty() and puerta.progreso == (1.0 if abrir else 0.0):
					fin = true
					mayor = maxf(mayor, i / 60.0)
					break
			if not fin and puerta.bloqueada and lugar.is_empty():
				cuenta["detenida por el cuerpo"] += 1
				continue
			if &"contacto_alcanzado" in senales:
				cuenta["con gesto"] += 1
			else:
				cuenta["sin gesto"] += 1
			if not fin or jugadora.gesticulando or (not lugar.is_empty() and senales.size() != 3):
				malas.append([x, d, fin, lugar, senales.duplicate(), gesto.motivo])
	comprobar(nombre, malas.is_empty() and cuenta["con gesto"] > 0 and desvio < 0.03,
		[cuenta, malas.slice(0, 3), "hasta %.1f s en total, llega a %.0f mm del sitio" % [mayor, desvio * 1000]])

## Segunda pulsación durante los pasos: la puerta obedece y nada queda bloqueado.
func _arrepentirse() -> void:
	await _colocar(PORTICO, 0.5, 1.4, true)
	puerta.pulsar_acercando(_alcanzable)
	await pasos(12)
	var caminaba: bool = not puerta.llegada.is_empty() and jugadora.gesticulando
	puerta.pulsar_acercando(_alcanzable)
	await pasos(150)
	comprobar("G otra vez durante los pasos", caminaba and not jugadora.gesticulando and puerta.progreso == 1.0 and not gesto.esta_activo(), [puerta.progreso, gesto.motivo])
