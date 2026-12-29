extends "res://pruebas/codex/seleccion.gd"
## Ejecutar dos veces en una copia con perfil de pruebas vacío, primero con
## -- preparar y después con -- verificar. No se abre el micrófono.

class Receptor extends Node:
	var eventos: Array = []

	func registrar_evento(tipo: StringName, datos := {}) -> void:
		eventos.append([tipo, datos.get("nodo")])

var receptor: Receptor

func _probar() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.get_user_data_dir().get_file().begins_with("RecuerdosPruebasOpus") or args.size() != 1 or args[0] not in ["preparar", "verificar"]:
		quit(2)
		return
	var menu = root.get_node("MenuConfiguracion")
	var config = root.get_node("Configuracion")
	var clave: String = config.OBJETOS.keys()[0]
	if args[0] == "preparar":
		menu.abrir(3)
		var selector := menu.pestanas.find_child("ElegirObjeto", true, false) as OptionButton
		for i in selector.item_count:
			selector.select(i)
			selector.item_selected.emit(i)
			var actual := str(selector.get_item_metadata(i))
			var ficha: Dictionary = menu.fichas[actual]
			ficha.descripcion.text = "Familia · " + selector.get_item_text(i)
			ficha.descripcion.text_changed.emit()
			if i == 0:
				ficha.voz.pressed.emit()
				var editor = menu.editor_voz
				_verificar(editor.visible and editor.lectura.text == ficha.descripcion.text, "Texto para narrar")
				var audio := AudioStreamWAV.new()
				audio.format = AudioStreamWAV.FORMAT_16_BITS
				audio.mix_rate = 16000
				var muestras := PackedByteArray()
				muestras.resize(64000)
				for j in 32000:
					muestras.encode_s16(2 * j, int(sin(j * 0.1) * 4000))
				audio.data = muestras
				editor.toma = audio
				editor._guardar()
		menu._restablecer_cuadros()
		menu.cerrar()
	else:
		receptor = Receptor.new()
		root.add_child(receptor)
		receptor.add_to_group("objetivos")
		for nombre in ["Abuelita", "Abuelito"]:
			root.get_node("Partida").personaje = nombre
			change_scene_to_file("res://node_3d.tscn")
			await scene_changed
			nivel = current_scene
			jugador = nivel.jugadora
			var lectura = nivel.inspeccion.lectura
			var pendientes: Dictionary = config.OBJETOS.duplicate()
			for objeto in get_nodes_in_group("objetos_transportables"):
				if objeto.has_method("aplicar_fotografia"):
					continue
				var ruta: String = objeto.scene_file_path
				lectura.mostrar(objeto)
				_verificar(pendientes.has(ruta) and lectura.texto.text == "Familia · " + pendientes[ruta], "Texto " + ruta)
				_verificar(lectura.narracion.playing == (ruta == clave), "Voz " + ruta)
				lectura.ocultar()
				pendientes.erase(ruta)
			_verificar(pendientes.is_empty(), "Objetos sin escena " + str(pendientes))
			receptor.eventos.clear()
			await _situar(Vector3(0, 0.05, 1), PI)
			nivel.oso.global_position = Vector3(0, 0.55, -8.85)
			await _situar(Vector3(0, 0.05, -8), PI)
			_verificar(receptor.eventos.count([&"entrada_sala", null]) == 1 and receptor.eventos.count([&"entrada_patio", null]) == 1, "Entradas")
			_verificar(receptor.eventos.count([&"objeto_cercano", nivel.oso]) == 1, "Proximidad")
			await _tecla(KEY_E)
			_verificar(lectura.panel.visible and lectura.narracion.playing, "Inicio de voz")
			lectura.narracion.stop()
			await _tecla(KEY_R)
			_verificar(lectura.narracion.playing, "Repetición")
			await _tecla(KEY_Q)
			_verificar(not lectura.panel.visible and not lectura.narracion.playing, "Fin de voz")
			_par("objeto_recogido", "objeto_colocado", nivel.oso)
			var cuadro = nivel.get_node("Objetos/Cuadros").get_child(0)
			nivel.inspeccion.comenzar(cuadro)
			nivel.inspeccion.terminar()
			_par("cuadro_observado", "cuadro_devuelto", cuadro)
			var radio = nivel.get_node("Objetos/Recuerdos/Radio antigua")
			radio.usar()
			radio.apagar()
			radio.apagar()
			_par("radio_encendida", "radio_apagada", radio)
			var banco = nivel.get_node("Objetos/Patio/Banco del jardin")
			jugador.sentarse(banco)
			await _esperar_gesto()
			jugador.levantarse()
			await _esperar_gesto()
			_verificar(receptor.eventos.count([&"entrada_patio", null]) == 1, "Entrada repetida al levantarse")
			_par("personaje_sentado", "personaje_levantado", banco)
			print(nombre, " · ", config.OBJETOS.size(), " objetos y 11 eventos")
	print("Fallos de recuerdos ", fallos)
	if fallos:
		quit(1)
	else:
		root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func _par(inicio: StringName, fin: StringName, nodo: Node) -> void:
	var eventos := receptor.eventos
	_verificar(eventos.count([inicio, nodo]) == 1 and eventos.count([fin, nodo]) == 1 and eventos.find([inicio, nodo]) < eventos.find([fin, nodo]), str(inicio))
