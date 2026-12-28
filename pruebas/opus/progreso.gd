extends "res://pruebas/opus/prueba.gd"
## Guardado del recorrido con eventos SIMULADOS.
## Opciones: archivos | reinicio_1 | reinicio_2 | reinicio_3 | disco (ver volumen_progreso.sh)

const Simulados := preload("res://pruebas/opus/eventos_simulados.gd")
const Progreso := preload("res://scripts/progreso/gestor_progreso.gd")
const Gestor := preload("res://scripts/progreso/gestor_objetivos.gd")

func escribir(ruta: String, texto: String) -> void:
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	archivo.store_string(texto)
	archivo.close()

func borrar() -> void:
	for ruta in [Progreso.ARCHIVO, Progreso.COPIA, Progreso.RESPALDO, Progreso.ARCHIVO + ".tmp"]:
		DirAccess.remove_absolute(ruta)

## Otro gestor lee el disco como lo haría el juego al arrancar.
func arrancar() -> Node:
	var otro: Node = Gestor.new()
	add_child(otro)
	otro.remove_from_group(&"objetivos")
	return otro

func estados(gestor: Node) -> Dictionary:
	var resultado := {}
	for ficha in gestor.obtener_actividades():
		resultado[ficha.id] = ficha.estado
	return resultado

func recuerdos() -> Dictionary:
	var huellas := {}
	for carpeta in ["user://", "user://cuadros", "user://voces"]:
		for nombre in DirAccess.get_files_at(carpeta):
			if not nombre.begins_with("progreso.cfg"):
				huellas[carpeta.path_join(nombre)] = huella(carpeta.path_join(nombre))
	return huellas

func preparar_recuerdos() -> void:
	var clave: String = Configuracion.CUADROS[2].clave
	Image.create(60, 40, false, Image.FORMAT_RGB8).save_png("user://origen.png")
	Configuracion.asignar_imagen(clave, "user://origen.png")
	Configuracion.establecer_descripcion(clave, "Texto ficticio con ñ")
	Voz.guardar_toma(clave, tono(0.5))
	tono(1.0).save_to_wav("user://origen.wav")
	Configuracion.asignar_musica("user://origen.wav")
	Configuracion.establecer_volumen_voz(0.7)

func probar() -> void:
	await call(opcion(1, "archivos"))
	terminar()

func archivos() -> void:
	preparar_recuerdos()
	borrar()
	print("— Sin archivo")
	var otro := arrancar()
	comprobar("no hay nada que continuar", not otro.hay_progreso())
	otro.free()

	print("— Guardado automático")
	var guardados := [0]
	Objetivos.progreso_guardado.connect(func(): guardados[0] += 1)
	Partida.personaje = "Abuelito"
	Objetivos.iniciar_recorrido()
	comprobar("al empezar", guardados[0] == 1, guardados[0])
	Simulados.hacer(get_tree(), &"entrar_casa")
	Simulados.hacer(get_tree(), &"escuchar_radio")
	Objetivos.omitir_actividad()
	Objetivos.elegir_actividad(&"visitar_patio")
	comprobar("una escritura por cada cambio", guardados[0] == 5, guardados[0])
	Simulados.hacer(get_tree(), &"entrar_casa")
	Simulados.emitir(get_tree(), &"cuadro_devuelto", {"cuadro_id": &"x"})
	await esperar(0.5)
	comprobar("sin cambios no se escribe", guardados[0] == 5, guardados[0])
	otro = arrancar()
	comprobar("al arrancar se recupera todo", otro.hay_progreso() and otro.personaje_guardado() == "Abuelito" and otro.actual == &"visitar_patio" and estados(otro) == estados(Objetivos), estados(otro))
	otro.free()
	Objetivos.cambiar_modalidad(&"libre")
	otro = arrancar()
	comprobar("también la modalidad", otro.modalidad == &"libre")
	otro.free()
	var texto := FileAccess.get_file_as_string(Progreso.ARCHIVO)
	comprobar("solo guarda el recorrido", not "Texto ficticio" in texto and not "cuadros" in texto, texto.length())

	print("— Extensión del formato")
	Objetivos.guardar_datos_nivel({"posicion": Vector3(1, 0, 2), "puertas": {"fachada_portico": true}})
	Objetivos.progreso.archivo.set_value("futuro", "clave", "se conserva")
	Objetivos.omitir_actividad()
	otro = arrancar()
	comprobar("los datos del nivel vuelven iguales", otro.datos_nivel() == {"posicion": Vector3(1, 0, 2), "puertas": {"fachada_portico": true}}, otro.datos_nivel())
	comprobar("una sección desconocida se conserva", otro.progreso.archivo.get_value("futuro", "clave", "") == "se conserva")
	otro.free()

	print("— Nueva partida")
	var antes := recuerdos()
	Objetivos.iniciar_recorrido()
	comprobar("vacía el recorrido y los datos del nivel", estados(Objetivos).values().count(&"pendiente") == 7 and Objetivos.datos_nivel().is_empty(), estados(Objetivos))
	comprobar("no cambia ni un byte de fotos, voces, música ni preferencias", recuerdos() == antes and antes.size() >= 5, antes.keys())

	print("— Archivos dañados")
	Simulados.hacer(get_tree(), &"entrar_casa")
	var bueno := FileAccess.get_file_as_string(Progreso.ARCHIVO)
	var esperado := estados(Objetivos)
	var malos := {
		"vacío": "", "ilegible": "\u0001\u0002 no es un cfg [[[", "cortado": bueno.left(bueno.length() / 2),
		"sin versión": bueno.replace("version=1", ""), "versión de texto": bueno.replace("version=1", "version=\"uno\""),
		"tipos cambiados": bueno.replace("finalizado=false", "finalizado=\"no\""),
	}
	for caso in malos:
		escribir(Progreso.ARCHIVO, malos[caso])
		escribir(Progreso.COPIA, bueno)
		DirAccess.remove_absolute(Progreso.RESPALDO)
		otro = arrancar()
		var apartado := FileAccess.get_file_as_string(Progreso.RESPALDO)
		comprobar("%s: se recupera la copia y se aparta el dañado" % caso, otro.hay_progreso() and estados(otro) == esperado and apartado == malos[caso] and FileAccess.get_file_as_string(Progreso.ARCHIVO) == bueno)
		otro.free()
	escribir(Progreso.ARCHIVO, malos["ilegible"])
	escribir(Progreso.COPIA, malos["cortado"])
	otro = arrancar()
	comprobar("ambos dañados: empieza sin progreso y sin bloquear", not otro.hay_progreso() and estados(otro).values().count(&"pendiente") == 8)
	otro.free()
	escribir(Progreso.ARCHIVO, bueno.replace("\"entrar_casa\"", "\"entrar_casa\", 5, \"desconocida\"").replace("personaje=\"abuelito\"", "personaje=\"otro\""))
	otro = arrancar()
	comprobar("identificadores y personaje desconocidos se ignoran", otro.hay_progreso() and otro.personaje_guardado() == "" and estados(otro) == esperado)
	otro.free()
	borrar()
	escribir(Progreso.ARCHIVO + ".tmp", bueno)
	otro = arrancar()
	comprobar("un reemplazo interrumpido se completa", otro.hay_progreso() and estados(otro) == esperado)
	otro.free()

	print("— Versión futura")
	var futuro := bueno.replace("version=1", "version=2") + "\n[nuevo]\ncosa=1\n"
	for ruta in [Progreso.ARCHIVO, Progreso.COPIA]:
		borrar()
		escribir(ruta, futuro)
		otro = arrancar()
		otro.iniciar_recorrido()
		otro.registrar_evento(&"entrada_sala")
		comprobar("%s de una versión futura: se juega y no se toca" % ruta.get_file(), otro.progreso.bloqueado and estados(otro)[&"entrar_casa"] == &"completada" and FileAccess.get_file_as_string(ruta) == futuro and DirAccess.get_files_at("user://").count("progreso.cfg") == int(ruta == Progreso.ARCHIVO))
		otro.free()

	print("— Error de escritura")
	borrar()
	Objetivos.iniciar_recorrido()
	bueno = FileAccess.get_file_as_string(Progreso.ARCHIVO)
	# Una carpeta con el nombre del temporal impide escribir.
	DirAccess.make_dir_absolute(Progreso.ARCHIVO + ".tmp")
	guardados[0] = 0
	Simulados.hacer(get_tree(), &"entrar_casa")
	comprobar("se sigue jugando y queda pendiente", Objetivos.progreso.pendiente and guardados[0] == 0 and estados(Objetivos)[&"entrar_casa"] == &"completada")
	comprobar("el archivo anterior sigue entero", FileAccess.get_file_as_string(Progreso.ARCHIVO) == bueno)
	DirAccess.remove_absolute(Progreso.ARCHIVO + ".tmp")
	Objetivos.cerrar_recorrido()
	otro = arrancar()
	comprobar("al volver al inicio se reintenta", not Objetivos.progreso.pendiente and estados(otro)[&"entrar_casa"] == &"completada")
	otro.free()

## Tres arranques reales: guardar, continuar con un fallo pendiente y comprobar.
func reinicio_1() -> void:
	borrar()
	Partida.personaje = "Abuelito"
	Objetivos.iniciar_recorrido(&"libre")
	Simulados.hacer(get_tree(), &"recoger_osito")
	Objetivos.omitir_actividad()
	comprobar("guardado", FileAccess.file_exists(Progreso.ARCHIVO))

func reinicio_2() -> void:
	comprobar("tras reiniciar continúa igual", Objetivos.hay_progreso() and Objetivos.modalidad == &"libre" and Objetivos.personaje_guardado() == "Abuelito" and estados(Objetivos)[&"recoger_osito"] == &"completada" and estados(Objetivos)[&"entrar_casa"] == &"omitida", estados(Objetivos))
	Partida.personaje = Objetivos.personaje_guardado()
	Objetivos.continuar_recorrido()
	DirAccess.make_dir_absolute(Progreso.ARCHIVO + ".tmp")
	Simulados.hacer(get_tree(), &"visitar_patio")
	comprobar("queda un cambio sin guardar", Objetivos.progreso.pendiente)
	DirAccess.remove_absolute(Progreso.ARCHIVO + ".tmp")

func reinicio_3() -> void:
	comprobar("el cierre normal guardó lo pendiente", estados(Objetivos)[&"visitar_patio"] == &"completada" and Objetivos.personaje_guardado() == "Abuelito", estados(Objetivos))
