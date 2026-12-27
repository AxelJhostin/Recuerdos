extends SceneTree
## Ejecutar con renderizador gráfico en una copia importada con perfil de prueba.
## godot --resolution 1440x810 --script res://pruebas/codex/paisaje.gd

const VISTAS := {
	"sala": [Vector3(0, 1.7, 3.65), Vector3(0, 1, -2)],
	"patio": [Vector3(0, 1.7, -6), Vector3(5, 1, -8)],
	"portico": [Vector3(0, 1.7, 7), Vector3(0, 1, 12)],
	"banco": [Vector3(0, 1.7, -10), Vector3(0, 1, -14)],
	"lago": [Vector3(0, 1.7, -6), Vector3(-6, 1, -6)],
}

func _initialize() -> void:
	_medir.call_deferred()

func _medir() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("La medición requiere una ventana con renderizado 3D.")
		quit(1)
		return
	change_scene_to_file("res://node_3d.tscn")
	await scene_changed
	var camara := Camera3D.new()
	current_scene.add_child(camara)
	camara.make_current()
	current_scene.get_node("Interfaz").hide()
	var viewport := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	print("Resolución ", root.size)
	for vista in VISTAS:
		camara.global_position = VISTAS[vista][0]
		camara.look_at(VISTAS[vista][1])
		for i in 30:
			await RenderingServer.frame_post_draw
		var tiempos: Array[float] = []
		for i in 45:
			await RenderingServer.frame_post_draw
			tiempos.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		tiempos.sort()
		print(vista, " primitivas ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				" llamadas ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				" GPU (mediana ms) ", tiempos[22] if tiempos[22] > 0.0 else "sin datos")
	RenderingServer.viewport_set_measure_render_time(viewport, false)
	var pausa = current_scene.get_children().filter(func(h): return h.get_script() == load("res://scripts/menu_pausa.gd"))[0]
	pausa._pausar()
	pausa._preguntar(true)
	pausa._confirmar()
