extends "res://pruebas/opus/agarre_familiar/banco_comun.gd"
## Cambia de personaje y usa el módulo muchas veces. No debe dejar nodos ni
## recursos nuevos, ni tocar los que comparten las escenas.

const VUELTAS := 6

func probar() -> void:
	var firmas := {}
	var cuentas := []
	var distintas := 0
	for vuelta in VUELTAS:
		for personaje in ["Abuelita", "Abuelito"]:
			montar(personaje)
			await get_tree().process_frame
			var firma := _firma_compartida()
			if firmas.get_or_add(personaje, firma) != firma:
				distintas += 1
			var antes := [_objetos(), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)]
			_usar_modulo()
			cuentas.append([_objetos() - antes[0], Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT) - antes[1]])
			distintas += int(_firma_compartida() != firma)
	comprobar("el módulo no crea objetos ni recursos", cuentas.all(func(c): return c == [0.0, 0.0]), cuentas)
	comprobar("los recursos compartidos no cambian", distintas == 0, distintas)
	desmontar()
	for i in 2:
		await get_tree().process_frame
	comprobar("sin nodos huérfanos", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == 0, Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	terminar()

func _objetos() -> float:
	return Performance.get_monitor(Performance.OBJECT_COUNT)

func _usar_modulo() -> void:
	for id in objetos:
		var datos := perfil_de(objetos[id])
		for izquierda in [false, true]:
			Perfiles.apoyo_palma(esqueleto, datos, izquierda)
			var preparacion := Perfiles.preparar(esqueleto, datos, izquierda)
			for paso in 11:
				Perfiles.rotaciones(preparacion, paso / 10.0)

## Resumen de reposos, poses, animaciones y posturas de datos.
func _firma_compartida() -> int:
	var partes := [str(Perfiles.Posturas.TIPOS), str(Perfiles.Posturas.OBJETOS), str(Perfiles.Calibracion.CIERRES)]
	for hueso in esqueleto.get_bone_count():
		partes.append([esqueleto.get_bone_rest(hueso), esqueleto.get_bone_pose(hueso)])
	for id in objetos:
		partes.append(objetos[id].transform)
	for animador: AnimationPlayer in jugadora.find_children("*", "AnimationPlayer", true, false):
		for nombre in animador.get_animation_list():
			var animacion := animador.get_animation(nombre)
			for pista in animacion.get_track_count():
				partes.append([animacion.track_get_path(pista), animacion.track_get_key_count(pista)])
	return hash(partes)
