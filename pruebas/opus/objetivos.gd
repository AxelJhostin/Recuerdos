extends "res://pruebas/opus/prueba.gd"
## Estados, eventos, ayuda y modalidad con eventos SIMULADOS.

const Simulados := preload("res://pruebas/opus/eventos_simulados.gd")
var senales: Array = []
var ids: Array

func hacer(id: StringName) -> void:
	Simulados.hacer(get_tree(), id)

func estado(id: StringName) -> StringName:
	return Objetivos.obtener_actividades().filter(func(a): return a.id == id)[0].estado

func cuenta(nombre: String) -> int:
	return senales.filter(func(s): return s[0] == nombre).size()

func empezar(modalidad := &"acompanado") -> void:
	Objetivos.iniciar_recorrido(modalidad)
	senales.clear()

func probar() -> void:
	var clave: String = Configuracion.CUADROS[1].clave
	Configuracion.establecer_descripcion(clave, "")
	Objetivos.actividad_completada.connect(func(id): senales.append(["completada", id]))
	Objetivos.actividad_omitida.connect(func(id): senales.append(["omitida", id]))
	Objetivos.actividad_iniciada.connect(func(id): senales.append(["iniciada", id]))
	Objetivos.actividad_actual_cambiada.connect(func(id): senales.append(["actual", id]))
	Objetivos.ayuda_solicitada.connect(func(id): senales.append(["ayuda", id]))
	Objetivos.mensaje_cercano.connect(func(id, texto): senales.append(["cerca", id, texto]))
	Objetivos.recorrido_finalizado.connect(func(): senales.append(["final"]))

	print("— Sin recorrido")
	comprobar("los eventos no hacen nada fuera de un recorrido", not Objetivos.registrar_evento(&"entrada_sala") and Objetivos.obtener_actividad_actual().is_empty())

	print("— Datos de las actividades")
	Configuracion.establecer_descripcion(clave, "Texto ficticio")
	empezar()
	var fichas := Objetivos.obtener_actividades()
	ids = fichas.map(func(a): return a.id)
	comprobar("hay ocho con identificador único", ids.size() == 8 and ids.all(func(id): return ids.count(id) == 1), ids)
	var vacias := []
	var feas := []
	for actividad in Objetivos.ACTIVIDADES:
		for texto in [actividad.nombre, actividad.descripcion, actividad.invitacion, actividad.lugar, actividad.accion, actividad.reconocimiento]:
			if texto.is_empty():
				vacias.append(actividad.id)
			for prohibido in ["deberías", "recuerdas", "equivoc", "inténtalo", "fallado", "falta", "misión", "no puedes", "error"]:
				if prohibido in texto.to_lower():
					feas.append(texto)
		for evento in actividad.eventos:
			if not Objetivos.EVENTOS.has(evento):
				vacias.append(evento)
	comprobar("todas tienen textos y eventos conocidos", vacias.is_empty(), vacias)
	comprobar("ningún texto presiona ni evalúa", feas.is_empty(), feas)

	print("— En el orden sugerido")
	for i in ids.size():
		comprobar("se sugiere %s y se reconoce" % ids[i], Objetivos.actual == ids[i] and estado(ids[i]) == &"activa", Objetivos.actual)
		hacer(ids[i])
	comprobar("ocho reconocimientos y un final", cuenta("completada") == 8 and cuenta("final") == 1 and Objetivos.finalizado, senales.size())
	for id in ids:
		hacer(id)
	comprobar("repetir todo no completa ni finaliza de nuevo", cuenta("completada") == 8 and cuenta("final") == 1)

	print("— En desorden")
	empezar()
	var desorden := ids.duplicate()
	desorden.reverse()
	for id in desorden:
		hacer(id)
		if id != ids[0]:
			comprobar("%s antes de tiempo cuenta y no cambia la sugerencia" % id, estado(id) == &"completada" and Objetivos.actual == ids[0])
	comprobar("termina una sola vez", cuenta("completada") == 8 and cuenta("final") == 1)

	print("— Eventos repetidos, desconocidos y mal formados")
	empezar()
	hacer(ids[0])
	hacer(ids[0])
	comprobar("la misma acción dos veces completa una", cuenta("completada") == 1 and Objetivos.actual == ids[1])
	var antes := str(Objetivos.obtener_actividades())
	Simulados.emitir(get_tree(), &"evento_inventado", {"x": 1})
	Simulados.emitir(get_tree(), &"")
	Simulados.emitir(get_tree(), &"objeto_recogido")
	Simulados.emitir(get_tree(), &"objeto_recogido", {"objeto_id": 7})
	Simulados.emitir(get_tree(), &"objeto_recogido", {"objeto_id": null, "nodo": null})
	Simulados.emitir(get_tree(), &"objeto_recogido", {"nodo": "texto"})
	Simulados.emitir(get_tree(), &"objeto_recogido", {"objeto_id": &"inexistente", "personaje": 3})
	Simulados.emitir(get_tree(), &"personaje_sentado", {"asiento_id": &"sofa_mostaza"})
	var suelto := Node.new()
	Simulados.emitir(get_tree(), &"objeto_recogido", {"nodo": suelto})
	suelto.free()
	Simulados.emitir(get_tree(), &"objeto_recogido", {"nodo": suelto})
	Objetivos.registrar_evento(&"objeto_recogido", null)
	Objetivos.registrar_evento(&"objeto_recogido", "texto")
	comprobar("nada de eso cambia el recorrido", str(Objetivos.obtener_actividades()) == antes)
	var vistos := []
	var anotar := func(evento, datos): vistos.append([evento, datos])
	Objetivos.evento_registrado.connect(anotar)
	Simulados.emitir(get_tree(), &"objeto_recogido", {"objeto_id": "osito"})
	Objetivos.evento_registrado.disconnect(anotar)
	comprobar("un identificador como texto vale y se añade el personaje", vistos.size() == 1 and vistos[0][1] == {"objeto_id": &"osito", "personaje": StringName(Partida.personaje.to_lower())} and estado(&"recoger_osito") == &"completada", vistos)

	print("— Omitir, elegir y retomar")
	empezar()
	comprobar("omitir pasa a la siguiente", Objetivos.omitir_actividad() and estado(ids[0]) == &"omitida" and Objetivos.actual == ids[1])
	comprobar("no se omite dos veces", not Objetivos.omitir_actividad(ids[0]) and cuenta("omitida") == 1)
	comprobar("elegir una omitida la retoma", Objetivos.elegir_actividad(ids[0]) and estado(ids[0]) == &"activa" and estado(ids[1]) == &"pendiente")
	comprobar("elegir otra pendiente cambia la sugerencia", Objetivos.elegir_actividad(ids[4]) and Objetivos.actual == ids[4])
	Objetivos.omitir_actividad(ids[2])
	hacer(ids[2])
	comprobar("hacer una omitida la reconoce", estado(ids[2]) == &"completada")
	comprobar("una completada no se elige ni se omite", not Objetivos.elegir_actividad(ids[2]) and not Objetivos.omitir_actividad(ids[2]))
	comprobar("un identificador inexistente se ignora", not Objetivos.elegir_actividad(&"nada") and not Objetivos.omitir_actividad(&"nada"))
	empezar()
	for i in 8:
		Objetivos.omitir_actividad()
	comprobar("omitir todas llega al final sin bloquear", cuenta("omitida") == 8 and cuenta("final") == 1 and Objetivos.actual == &"")
	Objetivos.elegir_actividad(ids[3])
	hacer(ids[3])
	comprobar("retomar después del final no lo repite ni sugiere otra", estado(ids[3]) == &"completada" and cuenta("final") == 1 and Objetivos.actual == &"")

	print("— Final pedido por el jugador")
	empezar()
	hacer(ids[1])
	Objetivos.terminar_recorrido()
	comprobar("termina y conserva las pendientes", cuenta("final") == 1 and Objetivos.actual == &"" and estado(ids[0]) == &"pendiente")
	hacer(ids[0])
	comprobar("lo que ocurra después se reconoce sin otro final", estado(ids[0]) == &"completada" and cuenta("final") == 1 and Objetivos.actual == &"")

	print("— Ayuda")
	empezar()
	var ficha := Objetivos.obtener_actividad_actual()
	var recurso = Objetivos.ACTIVIDADES[0]
	comprobar("empieza con la invitación", ficha.nivel_ayuda == 1 and ficha.mensaje == recurso.invitacion)
	comprobar("primero dice dónde", Objetivos.solicitar_ayuda() == recurso.lugar)
	comprobar("después dice cómo", Objetivos.solicitar_ayuda() == recurso.accion)
	comprobar("y ahí se queda", Objetivos.solicitar_ayuda() == recurso.accion and Objetivos.nivel_ayuda == 3)
	hacer(ids[0])
	comprobar("la siguiente vuelve a empezar en la invitación", Objetivos.obtener_actividad_actual().nivel_ayuda == 1)
	Simulados.emitir(get_tree(), &"objeto_cercano", {"objeto_id": &"osito"})
	comprobar("estar cerca de otra cosa no dice nada", cuenta("cerca") == 0)
	Simulados.emitir(get_tree(), &"objeto_cercano", {"objeto_id": &"recuerdo_familiar_cuadro_03"})
	Simulados.emitir(get_tree(), &"objeto_cercano", {"objeto_id": &"recuerdo_familiar_cuadro_04"})
	comprobar("la frase de proximidad aparece una sola vez", cuenta("cerca") == 1 and estado(ids[1]) == &"activa")

	print("— Modalidad")
	empezar(&"libre")
	hacer(ids[0])
	comprobar("la exploración libre reconoce igual", Objetivos.modalidad == &"libre" and estado(ids[0]) == &"completada")
	Simulados.emitir(get_tree(), &"objeto_cercano", {"objeto_id": &"recuerdo_familiar_cuadro_03"})
	comprobar("sin frases de proximidad", cuenta("cerca") == 0)
	Objetivos.cambiar_modalidad(&"acompanado")
	comprobar("cambiar no reinicia nada", estado(ids[0]) == &"completada" and Objetivos.actual == ids[1])
	Objetivos.cambiar_modalidad(&"otra")
	comprobar("una modalidad desconocida se ignora", Objetivos.modalidad == &"acompanado")
	Objetivos.cambiar_modalidad(&"libre")
	Objetivos.elegir_actividad(ids[5])
	comprobar("elegir una actividad reactiva el acompañamiento", Objetivos.modalidad == &"acompanado" and Objetivos.actual == ids[5])

	print("— Sin voces ni textos")
	Configuracion.establecer_descripcion(clave, "")
	empezar()
	comprobar("escuchar un recuerdo no está disponible", not Objetivos.disponible(&"escuchar_recuerdo") and not Objetivos.elegir_actividad(&"escuchar_recuerdo"))
	hacer(ids[0])
	hacer(ids[1])
	comprobar("se pasa a la siguiente", Objetivos.actual == ids[3], Objetivos.actual)
	Voz.guardar_toma(clave, tono(0.5))
	MenuConfiguracion.editor_voz.voz_cambiada.emit(clave)
	comprobar("al añadir una voz queda pendiente sin interrumpir", Objetivos.disponible(&"escuchar_recuerdo") and Objetivos.actual == ids[3])
	hacer(ids[3])
	comprobar("y se propone a continuación", Objetivos.actual == &"escuchar_recuerdo")
	Voz.eliminar(clave)
	MenuConfiguracion.editor_voz.voz_cambiada.emit(clave)
	comprobar("si se borra mientras se sugiere, se pasa a otra", Objetivos.actual == ids[4], Objetivos.actual)
	for i in range(4, 8):
		hacer(ids[i])
	comprobar("se puede terminar sin ella", cuenta("final") == 1 and estado(&"escuchar_recuerdo") == &"pendiente")
	Configuracion.establecer_descripcion(clave, "Añadida al final")
	comprobar("añadirla después no reabre el final", Objetivos.disponible(&"escuchar_recuerdo") and Objetivos.actual == &"" and cuenta("final") == 1)
	Configuracion.establecer_descripcion(clave, "")
	terminar()
