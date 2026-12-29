extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Situaciones especiales. Opciones: personaje y grupo (llegadas, interrupciones
## o cargas). Sin grupo, todas.

func probar() -> void:
	var grupos := {"llegadas": _llegadas, "interrupciones": _interrupciones, "cargas": _cargas}
	for grupo: String in grupos:
		if opcion(2, grupo) == grupo:
			montar(opcion(1, "Abuelita"))
			dejar(false, -1.0)
			await pasos(3)
			await grupos[grupo].call()
	terminar()

## Espera a que acaben el gesto y la puerta. Devuelve si lo consiguieron.
func _acabar(vigia: Vigia = null, tope := 420) -> bool:
	for i in tope:
		await paso()
		if vigia:
			vigia.mirar()
		if not gesto.esta_activo() and puerta.progreso == (1.0 if puerta.abierta else 0.0):
			await pasos(2)
			return true
	return false

func _preparar(lado := PORTICO, abrir := true) -> Vigia:
	gesto.cancelar(true)
	dejar(not abrir, -1.0)
	await pasos(2)
	aproximar(lado, abrir)
	jugadora.quedarse_quieta()
	await pasos(2)
	senales.clear()
	return Vigia.new(self)

func _hasta(fase: Gesto.Fase, vigia: Vigia, tope := 200) -> bool:
	for i in tope:
		if gesto.fase == fase:
			return true
		await paso()
		vigia.mirar()
	return false

# --- Llegadas ---------------------------------------------------------------

## Rejilla de posiciones y ángulos en todo el umbral. Con gesto o sin él, la
## puerta siempre debe completar su recorrido.
func _llegadas() -> void:
	for lado: float in [PORTICO, SALA]:
		for abrir: bool in [true, false]:
			var cuenta := {}
			var malas := []
			var peor := Vigia.new(self)
			for x: float in [-1.2, -0.9, -0.6, -0.3, 0.0, 0.5]:
				for d: float in [0.42, 0.55, 0.8, 1.3]:
					for desvio: float in [-40.0, 0.0, 40.0]:
						gesto.cancelar(true)
						dejar(not abrir, -1.0)
						colocar(x, 0.17 + lado * d, (180.0 if lado > 0 else 0.0) + desvio)
						await paso()
						senales.clear()
						var acepta: bool = puerta.pulsar()
						var clave := "gesto" if acepta else String(gesto.motivo)
						cuenta[clave] = cuenta.get(clave, 0) + 1
						if not acepta:
							if gesto.esta_activo() or gesto.esperando_contacto():
								malas.append([x, d, desvio, "quedó activo"])
							continue
						peor.olvidar()
						# La cápsula puede cortar el paso de la hoja: eso ya ocurría.
						var fin := await _acabar(peor, 240)
						if not fin and (gesto.esta_activo() or not puerta.bloqueada):
							malas.append([x, d, desvio, gesto.fase])
						if not fin:
							cuenta["hoja detenida por el cuerpo"] = cuenta.get("hoja detenida por el cuerpo", 0) + 1
						if peor.residuo() > 0.0005:
							malas.append([x, d, desvio, "residuo"])
			comprobar("%s desde %s, 72 llegadas" % ["abrir" if abrir else "cerrar", "el pórtico" if lado > 0 else "la sala"],
				malas.is_empty() and peor.suave(), [cuenta, malas.slice(0, 4), peor.texto()])

# --- Interrupciones ---------------------------------------------------------

func _interrupciones() -> void:
	var nombres := Gesto.Fase.keys()
	for fase in [Gesto.Fase.APROXIMAR, Gesto.Fase.CERRAR, Gesto.Fase.ACOMPANAR, Gesto.Fase.SOLTAR, Gesto.Fase.RETIRAR]:
		var vigia := await _preparar()
		puerta.pulsar()
		var llego := await _hasta(fase, vigia)
		await pasos(4)
		vigia.olvidar()
		gesto.cancelar()
		var fin := await _acabar(vigia)
		comprobar("cancelar en " + nombres[fase], llego and fin and vigia.residuo() < 0.0005 and vigia.suave() and puerta.progreso == 1.0
				and senales.count(&"gesto_finalizado") == 1 and senales.count(&"contacto_alcanzado") == senales.count(&"mano_liberada"), [vigia.texto(), senales])
	for fase in [Gesto.Fase.APROXIMAR, Gesto.Fase.ACOMPANAR, Gesto.Fase.RETIRAR]:
		var vigia := await _preparar()
		puerta.pulsar()
		await _hasta(fase, vigia)
		vigia.olvidar()
		get_tree().paused = true
		await pasos(2)
		var mano := hueso("RightHand")
		var avance: float = puerta.progreso
		await pasos(30)
		var quieta: bool = hueso("RightHand").is_equal_approx(mano) and puerta.progreso == avance and gesto.fase == fase
		get_tree().paused = false
		var fin := await _acabar(vigia)
		comprobar("pausar y reanudar en " + nombres[fase], quieta and fin and vigia.suave() and senales.size() == 3, [quieta, vigia.texto()])
	await _obstaculo()
	await _inversiones()
	await _teclas_repetidas()
	await _caminar()
	await _restauradas()
	await _inmediato()

func _obstaculo() -> void:
	var vigia := await _preparar()
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = puerta.umbral.collision_mask
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(0.3, 1.6, 0.3)
	cuerpo.add_child(forma)
	cuerpo.position = Vector3(-0.6, 0.9, -0.28)
	add_child(cuerpo)
	await pasos(2)
	puerta.pulsar()
	var espera := 0
	for i in 240:
		await paso()
		vigia.mirar()
		espera += 1 if puerta.bloqueada and gesto.esta_activo() else 0
		if puerta.bloqueada and not gesto.esta_activo():
			break
	comprobar("obstáculo: la mano suelta y la hoja se queda", puerta.bloqueada and not gesto.esta_activo() and puerta.progreso > 0.0 and puerta.progreso < 0.5 and vigia.suave(),
			[puerta.progreso, "%.2f s hasta el reposo" % (espera / 60.0), vigia.texto()])
	# Con la hoja quieta a medio camino se puede volver a pulsar.
	senales.clear()
	var acepta: bool = puerta.pulsar()
	var fin := await _acabar(vigia)
	comprobar("obstáculo: cerrar desde media apertura", fin and puerta.progreso == 0.0, [acepta, gesto.motivo, senales])
	cuerpo.free()
	await pasos(2)
	puerta.pulsar()
	comprobar("obstáculo retirado: abre del todo", await _acabar(vigia) and puerta.progreso == 1.0)

func _inversiones() -> void:
	for fase in [Gesto.Fase.ACOMPANAR, Gesto.Fase.RETIRAR]:
		var vigia := await _preparar()
		puerta.pulsar()
		await _hasta(fase, vigia)
		for i in 6:
			await paso()
			vigia.mirar()
		var avance: float = puerta.progreso
		var acepta: bool = puerta.pulsar()
		var espera: bool = gesto.esperando_contacto()
		var fin := await _acabar(vigia)
		comprobar("invertir en " + Gesto.Fase.keys()[fase], not espera and fin and puerta.progreso == 0.0 and vigia.suave() and vigia.residuo() < 0.0005,
				["desde %.2f" % avance, "sigue sujeta" if acepta and fase == Gesto.Fase.ACOMPANAR else String(gesto.motivo), vigia.texto()])

func _teclas_repetidas() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 8
	var vigia := await _preparar()
	var pulsaciones := 0
	for i in 60:
		puerta.pulsar()
		pulsaciones += 1
		for j in azar.randi_range(0, 40):
			await paso()
			vigia.mirar()
	var fin := await _acabar(vigia)
	comprobar("60 pulsaciones seguidas de G", fin and vigia.residuo() < 0.0005 and vigia.suave() and puerta.progreso == (1.0 if puerta.abierta else 0.0)
			and senales.count(&"contacto_alcanzado") == senales.count(&"mano_liberada"), ["fin" if fin else "sin acabar", "residuo %.5f" % vigia.residuo(), "hoja %.2f" % puerta.progreso, vigia.texto(), senales])

## Si el controlador deja andar durante el gesto, la mano suelta sola.
func _caminar() -> void:
	var vigia := await _preparar()
	puerta.pulsar()
	await _hasta(Gesto.Fase.ACOMPANAR, vigia)
	jugadora.animaciones.play(jugadora.anim_caminar, 0.12)
	var atras: Vector3 = -jugadora.personaje.global_basis.z.normalized()
	for i in 90:
		jugadora.global_position += atras * 1.8 / 60.0
		await paso()
	jugadora.quedarse_quieta()
	comprobar("alejarse caminando", await _acabar() and vigia.residuo() < 0.0005 and senales.size() == 3, senales)

func _restauradas() -> void:
	for datos: Array in [[true, -1.0, 1.0], [true, 1.0, 1.0], [true, -1.0, 0.4], [false, -1.0, 0.6], [true, -1.0, 0.0]]:
		var vigia := await _preparar()
		colocar(-0.6, 2.4, 180)
		dejar(datos[0], datos[1], datos[2])
		await pasos(2)
		var fin := await _acabar(vigia)
		var destino := 1.0 if datos[0] else 0.0
		var sola: bool = puerta.progreso == destino and not gesto.esta_activo()
		aproximar(PORTICO, not datos[0])
		await pasos(2)
		var acepta: bool = puerta.pulsar()
		var luego := await _acabar(vigia)
		comprobar("restaurar abierta=%s sentido=%d progreso=%.1f" % datos, fin and sola and luego and puerta.progreso == 1.0 - destino, ["gesto" if acepta else String(gesto.motivo)])

## Cambio de personaje y regreso al menú a mitad de cada fase.
func _inmediato() -> void:
	var otro := "Abuelito" if opcion(1, "Abuelita") == "Abuelita" else "Abuelita"
	for fase in [Gesto.Fase.APROXIMAR, Gesto.Fase.ACOMPANAR, Gesto.Fase.RETIRAR]:
		var vigia := await _preparar()
		puerta.pulsar()
		await _hasta(fase, vigia)
		jugadora._cambiar_personaje(otro)
		Partida.personaje = otro
		esqueleto = jugadora.agarre_mano.get_parent()
		gesto.configurar(jugadora.personaje, esqueleto)
		var limpio: bool = not gesto.esta_activo() and gesto.get_parent() == esqueleto
		copia = Copia.new()
		copia.cuerpo = puerta.puerta
		esqueleto.add_child(copia)
		for clave: String in ["anim_caminar", "anim_reposo"]:
			jugadora.set(clave, Partida.animacion(jugadora.animaciones, clave.trim_prefix("anim_")))
		await _acabar()
		vigia = await _preparar()
		var acepta: bool = puerta.pulsar()
		var fin := await _acabar(vigia)
		comprobar("cambiar a %s en %s" % [otro, Gesto.Fase.keys()[fase]], limpio and acepta and fin and vigia.suave() and senales.size() == 3, vigia.texto())
		otro = "Abuelito" if otro == "Abuelita" else "Abuelita"
	for fase in [Gesto.Fase.APROXIMAR, Gesto.Fase.ACOMPANAR, Gesto.Fase.RETIRAR]:
		var vigia := await _preparar()
		puerta.pulsar()
		await _hasta(fase, vigia)
		var antes := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
		var personaje: String = Partida.personaje
		desmontar()
		await pasos(3)
		comprobar("volver al menú en " + Gesto.Fase.keys()[fase], Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= antes and not is_instance_valid(gesto))
		montar(personaje)
		await pasos(2)

# --- Cargas -----------------------------------------------------------------

## Con pose_transporte.gd en marcha, como cuando se lleva un recuerdo.
func _cargas() -> void:
	var vigia := await _preparar()
	jugadora.pose_transporte.influence = 1.0
	jugadora.preparar_transporte(false, false)
	var objeto := Node3D.new()
	jugadora.soporte_objeto.add_child(objeto)
	puerta.derecha_ocupada = true
	aproximar(PORTICO, true)
	await pasos(4)
	var hombro := hueso("RightArm").affine_inverse()
	var relativa := hombro * hueso("RightHand").origin
	var palma: Vector3 = hueso("RightHand") * jugadora.punto_agarre.position
	var error_objeto := jugadora.soporte_objeto.global_position.distance_to(palma)
	var altura := jugadora.soporte_objeto.global_position
	vigia = Vigia.new(self)
	senales.clear()
	comprobar("con la derecha ocupada usa la izquierda", puerta.pulsar() and gesto.lado == "Left", [gesto.lado, gesto.motivo])
	var mueve := 0.0
	var soltura := 0.0
	var desplaza := 0.0
	for i in 300:
		await paso()
		vigia.mirar()
		mueve = maxf(mueve, relativa.distance_to(hueso("RightArm").affine_inverse() * hueso("RightHand").origin) * 1.65)
		soltura = maxf(soltura, jugadora.soporte_objeto.global_position.distance_to(hueso("RightHand") * jugadora.punto_agarre.position))
		desplaza = maxf(desplaza, altura.distance_to(jugadora.soporte_objeto.global_position))
		if not gesto.esta_activo():
			break
	await pasos(2)
	comprobar("la mano cargada conserva su postura", mueve < 0.001, "%.2f mm" % (mueve * 1000))
	comprobar("el objeto no se separa de la palma", soltura < error_objeto + 0.03, "%.1f mm en reposo, %.1f mm como máximo" % [error_objeto * 1000, soltura * 1000])
	comprobar("el objeto acompaña al torso sin perderse", desplaza < 0.20 and is_instance_valid(objeto) and objeto.get_parent() == jugadora.soporte_objeto, "%.0f mm" % (desplaza * 1000))
	comprobar("señales con carga", senales.size() == 3 and vigia.suave(), [senales.size(), vigia.texto()])
	comprobar("el transporte sigue activo al terminar", jugadora.pose_transporte.active and not gesto.active)
	await _acabar()
	puerta.izquierda_ocupada = true
	dejar(false, -1.0)
	await pasos(2)
	var acepta: bool = puerta.pulsar()
	comprobar("con las dos manos ocupadas la puerta abre igual", not acepta and gesto.motivo == &"manos_ocupadas" and await _acabar() and puerta.progreso == 1.0, gesto.motivo)
	jugadora.pose_transporte.active = false
