extends "res://pruebas/opus/interaccion_puerta/banco_puerta.gd"
## Llamadas públicas, señales y motivos de rechazo. Opciones: personaje.

func probar() -> void:
	var personaje := opcion(1, "Abuelita")
	var suelto := Gesto.new()
	comprobar("sin configurar no inicia", not suelto.iniciar(null, true) and suelto.motivo == &"sin_configurar", suelto.motivo)
	suelto.cancelar()
	suelto.terminar()
	suelto.actualizar_progreso(0.5, false)
	comprobar("sin gesto la hoja no espera", not suelto.esperando_contacto() and suelto.ritmo() == 1.0 and not suelto.esta_activo())
	suelto.free()
	montar(personaje)
	dejar(false, -1.0)
	await pasos(2)
	var base := _pose()
	await _normal()
	await _repetir()
	_motivos()
	comprobar("el esqueleto base no cambia", _diferencia(base, _pose()) < 0.0001, _diferencia(base, _pose()))
	await _huesos_ausentes()
	terminar()

func _pose() -> Array[Transform3D]:
	var lista: Array[Transform3D] = []
	for i in esqueleto.get_bone_count():
		lista.append(esqueleto.get_bone_pose(i))
	return lista

func _diferencia(a: Array[Transform3D], b: Array[Transform3D]) -> float:
	var mayor := 0.0
	for i in a.size():
		mayor = maxf(mayor, a[i].origin.distance_to(b[i].origin))
		for eje in 3:
			mayor = maxf(mayor, a[i].basis[eje].distance_to(b[i].basis[eje]))
	return mayor

func _normal() -> void:
	aproximar(PORTICO, true)
	await pasos(2)
	comprobar("inicia y la hoja espera", puerta.pulsar() and gesto.esperando_contacto())
	var esperas := 0
	while gesto.esperando_contacto() and esperas < 120:
		esperas += 1
		await paso()
	comprobar("la espera es corta y la hoja no se movió antes", esperas < 45 and puerta.progreso < 0.02, "%.2f s" % (esperas / 60.0))
	comprobar("ritmo aconsejado al acompañar", gesto.ritmo() < 0.6, gesto.ritmo())
	for i in 200:
		await paso()
		if not gesto.esta_activo() and puerta.progreso == 1.0:
			break
	comprobar("la puerta termina abierta y el gesto acaba", puerta.progreso == 1.0 and not gesto.esta_activo() and not gesto.active)
	comprobar("tres señales, una vez y en orden", senales == [&"contacto_alcanzado", &"mano_liberada", &"gesto_finalizado"], senales)

func _repetir() -> void:
	dejar(false, -1.0)
	aproximar(PORTICO, true)
	await pasos(2)
	puerta.pulsar()
	await pasos(10)
	comprobar("pulsar de nuevo antes del contacto retira la mano", not puerta.pulsar() and gesto.motivo == &"sin_recorrido" and not gesto.esperando_contacto(), gesto.motivo)
	await pasos(60)
	comprobar("la puerta sigue cerrada y no hubo contacto", puerta.progreso == 0.0 and senales == [&"gesto_finalizado"], senales)

func _motivos() -> void:
	dejar(false, -1.0)
	colocar(0.6, 1.7, 180)
	comprobar("lejos", not gesto.iniciar(puerta, true) and gesto.motivo == &"lejos", gesto.motivo)
	colocar(-0.59, 0.75, 0)
	comprobar("de espaldas", not gesto.iniciar(puerta, true) and gesto.motivo == &"orientacion", gesto.motivo)
	colocar(-0.59, 0.40, 180)
	comprobar("encima del pomo", not gesto.iniciar(puerta, true) and gesto.motivo == &"cerca", gesto.motivo)
	aproximar(PORTICO, true)
	comprobar("dos manos ocupadas", not gesto.iniciar(puerta, true, true, true) and gesto.motivo == &"manos_ocupadas", gesto.motivo)
	comprobar("ya abierta", not gesto.iniciar(puerta, false) and gesto.motivo == &"sin_recorrido", gesto.motivo)
	comprobar("nodo sin pomo", not gesto.iniciar(jugadora, true) and gesto.motivo == &"sin_pomo", gesto.motivo)
	comprobar("ninguna negativa activa el gesto", not gesto.esta_activo() and not gesto.esperando_contacto())

## Un modelo sin los huesos esperados no debe dar errores ni animarse.
func _huesos_ausentes() -> void:
	var vacio := Skeleton3D.new()
	vacio.add_bone("otro")
	add_child(vacio)
	gesto.configurar(jugadora.personaje, vacio)
	comprobar("esqueleto sin manos", not gesto.iniciar(puerta, true) and gesto.motivo == &"sin_configurar", gesto.motivo)
	gesto.configurar(jugadora.personaje, esqueleto)
	aproximar(PORTICO, true)
	comprobar("vuelve a servir al configurar el modelo real", gesto.iniciar(puerta, true) and gesto.get_parent() == esqueleto)
	gesto.cancelar(true)
	vacio.free()
