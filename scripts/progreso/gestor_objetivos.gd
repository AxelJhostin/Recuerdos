extends Node
## Autoload «Objetivos». Sugiere actividades, reconoce las que ocurren y guarda
## el recorrido. No conoce la interfaz ni el nivel: recibe eventos y emite señales.
## El contrato completo está en pruebas/opus/CONTRATO_OBJETIVOS.md.

signal evento_registrado(evento: StringName, datos: Dictionary)
signal actividad_iniciada(id: StringName)
signal actividad_completada(id: StringName)
signal actividad_omitida(id: StringName)
signal actividad_actual_cambiada(id: StringName)
signal ayuda_solicitada(id: StringName)
signal modalidad_cambiada(modalidad: StringName)
signal mensaje_cercano(id: StringName, texto: String)
signal recorrido_finalizado
signal progreso_guardado

const Actividad := preload("res://scripts/progreso/actividad.gd")
const Progreso := preload("res://scripts/progreso/gestor_progreso.gd")
const Voz := preload("res://scripts/voz_cuadro.gd")

const ACOMPANADO := &"acompanado"
const LIBRE := &"libre"
const PENDIENTE := &"pendiente"
const ACTIVA := &"activa"
const COMPLETADA := &"completada"
const OMITIDA := &"omitida"

## Lista explícita: en un juego exportado no conviene recorrer carpetas.
const ACTIVIDADES: Array[Actividad] = [
	preload("res://recursos/actividades/entrar_casa.tres"),
	preload("res://recursos/actividades/observar_foto.tres"),
	preload("res://recursos/actividades/escuchar_recuerdo.tres"),
	preload("res://recursos/actividades/recoger_osito.tres"),
	preload("res://recursos/actividades/escuchar_radio.tres"),
	preload("res://recursos/actividades/visitar_patio.tres"),
	preload("res://recursos/actividades/cuidar_plantas.tres"),
	preload("res://recursos/actividades/descansar_banco.tres"),
]

## Evento -> dato que identifica con qué ocurrió.
const EVENTOS := {
	&"partida_iniciada": "", &"partida_continuada": "",
	&"entrada_sala": "", &"entrada_patio": "",
	&"cuadro_observado": "cuadro_id", &"cuadro_devuelto": "cuadro_id",
	&"voz_iniciada": "cuadro_id", &"voz_finalizada": "cuadro_id", &"descripcion_mostrada": "cuadro_id",
	&"objeto_recogido": "objeto_id", &"objeto_colocado": "objeto_id", &"objeto_cercano": "objeto_id",
	&"radio_encendida": "objeto_id", &"radio_apagada": "objeto_id",
	&"personaje_sentado": "asiento_id", &"personaje_levantado": "asiento_id",
}

## Escenas cuyo archivo no sirve como identificador.
const OTROS_NOMBRES := {"Osito_Innerscene": &"osito"}

var modalidad := ACOMPANADO
## Solo hay recorrido al entrar desde la pantalla inicial. Abrir el nivel por
## separado, como hacen algunas pruebas, no muestra ni guarda nada.
var activo := false
var finalizado := false
var actual := &""
var nivel_ayuda := 1
var progreso := Progreso.new()

var _actividades := {}  # id -> Actividad, por orden sugerido
var _estados := {}
var _guardado := false  # Existe un recorrido que se puede continuar.
var _cerca := false  # Ya se usó la frase de proximidad.
var _hay_recuerdos := false
var _texto_en_escena := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(&"objetivos")
	var ordenadas := ACTIVIDADES.duplicate()
	ordenadas.sort_custom(func(a, b): return a.orden < b.orden)
	for actividad: Actividad in ordenadas:
		_actividades[actividad.id] = actividad
	_vaciar()
	_guardado = progreso.cargar()
	if _guardado:
		_restaurar()
	Configuracion.descripcion_cambiada.connect(func(_clave): revisar_recuerdos())
	Configuracion.canciones.olvidadas.connect(func(): revisar_recuerdos())
	MenuConfiguracion.editor_voz.voz_cambiada.connect(func(_clave): revisar_recuerdos())
	revisar_recuerdos()

func _exit_tree() -> void:
	# Última oportunidad si una escritura anterior falló.
	if progreso.pendiente:
		progreso.guardar()

# --- Eventos -----------------------------------------------------------------

## Registra algo que ya ha ocurrido. Devuelve true si completó una actividad.
## Un evento desconocido o incompleto se ignora.
func registrar_evento(evento: StringName, datos: Variant = {}) -> bool:
	if not activo or not EVENTOS.has(evento):
		return false
	var limpios: Dictionary = datos.duplicate() if datos is Dictionary else {}
	var clave: String = EVENTOS[evento]
	var objetivo := &""
	if not clave.is_empty():
		var nodo: Variant = limpios.get("nodo")
		var dado: Variant = limpios.get(clave)
		if dado is String or dado is StringName:
			objetivo = StringName(dado)
		elif is_instance_valid(nodo) and nodo is Node:
			objetivo = id_de(nodo)
		limpios[clave] = objetivo
	limpios.erase("nodo")
	if not limpios.get("personaje") is StringName:
		limpios["personaje"] = StringName(Partida.personaje.to_lower())
	evento_registrado.emit(evento, limpios)
	if evento == &"objeto_cercano":
		_acercarse(objetivo)
		return false
	var logradas: Array[StringName] = []
	for id: StringName in _actividades:
		if _estados[id] != COMPLETADA and _actividades[id].acepta(evento, objetivo):
			_estados[id] = COMPLETADA
			logradas.append(id)
	if logradas.is_empty():
		return false
	for id in logradas:
		actividad_completada.emit(id)
	if actual in logradas:
		actual = &""
	_avanzar()
	_guardar()
	return true

## Identificador estable de un objeto: el nombre del archivo de su escena.
func id_de(nodo: Node) -> StringName:
	var base := nodo.scene_file_path.get_file().get_basename()
	return OTROS_NOMBRES.get(base, StringName(base))

func _acercarse(objetivo: StringName) -> void:
	if _cerca or modalidad != ACOMPANADO or nivel_ayuda > 1 or not _actividades.has(actual):
		return
	var actividad: Actividad = _actividades[actual]
	if objetivo in actividad.cercanos and not actividad.al_acercarse.is_empty():
		_cerca = true
		mensaje_cercano.emit(actual, actividad.al_acercarse)

# --- Recorrido ---------------------------------------------------------------

## Empieza de nuevo. Solo borra el recorrido: fotos, textos, voces, música y
## preferencias están en otros archivos.
func iniciar_recorrido(nueva_modalidad: StringName = ACOMPANADO) -> void:
	_vaciar()
	modalidad = LIBRE if nueva_modalidad == LIBRE else ACOMPANADO
	progreso.archivo.set_value("nivel", "datos", {})
	_entrar(&"partida_iniciada")

func continuar_recorrido() -> void:
	if not _guardado:
		iniciar_recorrido()
		return
	_entrar(&"partida_continuada")

func _entrar(evento: StringName) -> void:
	activo = true
	_guardado = true
	revisar_recuerdos()
	_avanzar()
	_guardar()
	registrar_evento(evento)

## Al volver a la pantalla inicial.
func cerrar_recorrido() -> void:
	if activo:
		_guardar()
	activo = false

func terminar_recorrido() -> void:
	if not activo:
		return
	_finalizar()
	_guardar()

func hay_progreso() -> bool:
	return _guardado

## Nombre que usa Partida, o "" si no se reconoce.
func personaje_guardado() -> String:
	var guardado := str(progreso.archivo.get_value("recorrido", "personaje", ""))
	for nombre: String in Partida.PERSONAJES:
		if nombre.to_lower() == guardado:
			return nombre
	return ""

## Reservado para posición, objetos, puertas y cámara.
func datos_nivel() -> Dictionary:
	var datos: Variant = progreso.archivo.get_value("nivel", "datos", {})
	return datos.duplicate(true) if datos is Dictionary else {}

func guardar_datos_nivel(datos: Dictionary) -> void:
	if activo:
		progreso.archivo.set_value("nivel", "datos", datos.duplicate(true))
		_guardar()

# --- Actividades -------------------------------------------------------------

func elegir_actividad(id: StringName) -> bool:
	if not activo or not disponible(id) or _estados[id] == COMPLETADA:
		return false
	_estados[id] = PENDIENTE
	_poner_actual(id)
	# Elegir una sugerencia y no verla resultaría confuso.
	if modalidad == LIBRE:
		cambiar_modalidad(ACOMPANADO)
	_guardar()
	return true

## Sin argumento omite la actividad actual.
func omitir_actividad(id: StringName = &"") -> bool:
	if id.is_empty():
		id = actual
	if not activo or not _actividades.has(id) or _estados[id] != PENDIENTE or not _actividades[id].se_puede_omitir:
		return false
	_estados[id] = OMITIDA
	if id == actual:
		actual = &""
	actividad_omitida.emit(id)
	_avanzar()
	_guardar()
	return true

## Muestra el siguiente nivel: invitación, lugar y tecla.
func solicitar_ayuda() -> String:
	if not activo or actual.is_empty():
		return ""
	nivel_ayuda = mini(nivel_ayuda + 1, 3)
	ayuda_solicitada.emit(actual)
	return _actividades[actual].mensaje(nivel_ayuda)

func cambiar_modalidad(nueva: StringName) -> void:
	if nueva == modalidad or nueva not in [ACOMPANADO, LIBRE]:
		return
	modalidad = nueva
	modalidad_cambiada.emit(modalidad)
	_guardar()

func obtener_actividad_actual() -> Dictionary:
	return _ficha(actual) if _actividades.has(actual) else {}

func obtener_actividades() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for id in _actividades:
		lista.append(_ficha(id))
	return lista

func reconocimiento(id: StringName) -> String:
	return _actividades[id].reconocimiento if _actividades.has(id) else ""

func disponible(id: StringName) -> bool:
	return _actividades.has(id) and (_hay_recuerdos or not _actividades[id].necesita_recuerdos)

## Comprueba si algún cuadro u objeto tiene voz o texto. Se llama al entrar y cuando
## cambian, nunca por fotograma. «cuadros» son los del nivel, que pueden traer
## un texto propio de la escena.
func revisar_recuerdos(cuadros: Array = []) -> void:
	for cuadro in cuadros:
		if cuadro.has_method("descripcion_para_lectura") and not str(cuadro.get("descripcion")).strip_edges().is_empty():
			_texto_en_escena = true
	_hay_recuerdos = _texto_en_escena or not Configuracion.descripciones.is_empty() or _hay_voces()
	if activo and not actual.is_empty() and not disponible(actual):
		actual = &""
		_avanzar()
		_guardar()

func _hay_voces() -> bool:
	if not DirAccess.dir_exists_absolute(Voz.CARPETA):
		return false
	for archivo in DirAccess.get_files_at(Voz.CARPETA):
		if archivo.ends_with(".wav") and not archivo.ends_with(".tmp.wav"):
			return true
	# Completa un reemplazo de voz interrumpido.
	return Configuracion.CUADROS.any(func(datos): return Voz.existe(datos.clave))

func _ficha(id: StringName) -> Dictionary:
	var actividad: Actividad = _actividades[id]
	var nivel := nivel_ayuda if id == actual else 1
	return {
		"id": id,
		"nombre": actividad.nombre,
		"descripcion": actividad.descripcion,
		"pictograma": actividad.pictograma,
		"estado": ACTIVA if id == actual else _estados[id],
		"disponible": disponible(id),
		"se_puede_omitir": actividad.se_puede_omitir,
		"nivel_ayuda": nivel,
		"mensaje": actividad.mensaje(nivel),
	}

## Propone la siguiente. Tras el final no se sugiere nada más, salvo que el
## jugador elija una actividad de la lista.
func _avanzar() -> void:
	if not actual.is_empty():
		return
	var siguiente := &""
	if not finalizado:
		for id: StringName in _actividades:
			if _estados[id] == PENDIENTE and disponible(id):
				siguiente = id
				break
	_poner_actual(siguiente)
	if siguiente.is_empty() and not finalizado:
		_finalizar()

func _poner_actual(id: StringName) -> void:
	actual = id
	nivel_ayuda = 1
	_cerca = false
	actividad_actual_cambiada.emit(id)
	if not id.is_empty():
		actividad_iniciada.emit(id)

func _finalizar() -> void:
	finalizado = true
	if not actual.is_empty():
		_poner_actual(&"")
	recorrido_finalizado.emit()

# --- Guardado ----------------------------------------------------------------

func _vaciar() -> void:
	finalizado = false
	actual = &""
	nivel_ayuda = 1
	_cerca = false
	for id in _actividades:
		_estados[id] = PENDIENTE

func _restaurar() -> void:
	modalidad = LIBRE if progreso.valor("modalidad") == String(LIBRE) else ACOMPANADO
	finalizado = progreso.valor("finalizado")
	for id: StringName in _actividades:
		if String(id) in progreso.valor("completadas"):
			_estados[id] = COMPLETADA
		elif String(id) in progreso.valor("omitidas"):
			_estados[id] = OMITIDA
	var guardada := StringName(progreso.valor("actual"))
	if _estados.get(guardada) == PENDIENTE:
		actual = guardada

func _guardar() -> void:
	if not activo:
		return
	var archivo := progreso.archivo
	archivo.set_value("recorrido", "personaje", Partida.personaje.to_lower())
	archivo.set_value("recorrido", "modalidad", String(modalidad))
	archivo.set_value("recorrido", "actual", String(actual))
	archivo.set_value("recorrido", "completadas", _con_estado(COMPLETADA))
	archivo.set_value("recorrido", "omitidas", _con_estado(OMITIDA))
	archivo.set_value("recorrido", "finalizado", finalizado)
	if progreso.guardar() == OK:
		progreso_guardado.emit()

func _con_estado(estado: StringName) -> Array:
	return _estados.keys().filter(func(id): return _estados[id] == estado).map(func(id): return String(id))
