extends RefCounted
## Emite los eventos que conectará Codex, con la misma llamada por grupo.
## Es una simulación: no demuestra que el nivel los emita.

const POR_ACTIVIDAD := {
	&"entrar_casa": [&"entrada_sala", {}],
	&"observar_foto": [&"cuadro_observado", {"cuadro_id": &"recuerdo_familiar_cuadro_01"}],
	&"escuchar_recuerdo": [&"descripcion_mostrada", {"cuadro_id": &"recuerdo_familiar_cuadro_01"}],
	&"recoger_osito": [&"objeto_recogido", {"objeto_id": &"osito", "personaje": &"abuelita"}],
	&"escuchar_radio": [&"radio_encendida", {"objeto_id": &"radio_antigua"}],
	&"visitar_patio": [&"entrada_patio", {}],
	&"cuidar_plantas": [&"objeto_recogido", {"objeto_id": &"regadera"}],
	&"descansar_banco": [&"personaje_sentado", {"asiento_id": &"banco_del_jardin"}],
}

static func emitir(arbol: SceneTree, evento: StringName, datos: Dictionary = {}) -> void:
	arbol.call_group(&"objetivos", &"registrar_evento", evento, datos)

static func hacer(arbol: SceneTree, actividad: StringName) -> void:
	emitir(arbol, POR_ACTIVIDAD[actividad][0], POR_ACTIVIDAD[actividad][1])
