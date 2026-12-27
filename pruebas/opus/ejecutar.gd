extends SceneTree
## Uso: Godot --path <copia temporal> --script res://pruebas/opus/ejecutar.gd -- <prueba> [opciones]
## Se niega a trabajar con un perfil que no sea de pruebas: así no puede tocar
## las fotos, voces ni preferencias reales guardadas en user://.

func _initialize() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not "RecuerdosPruebasOpus" in OS.get_user_data_dir():
		printerr("CANCELADO: perfil real en ", OS.get_user_data_dir())
		quit(2)
		return
	if argumentos.is_empty():
		printerr("Falta el nombre de la prueba.")
		quit(2)
		return
	print("PERFIL ", OS.get_user_data_dir())
	var guion := load("res://pruebas/opus/%s.gd" % argumentos[0]) as GDScript
	if guion == null or not guion.can_instantiate():
		printerr("No se pudo cargar la prueba ", argumentos[0])
		quit(2)
		return
	var prueba: Node = guion.new()
	prueba.name = "PruebaOpus"
	root.add_child.call_deferred(prueba)
