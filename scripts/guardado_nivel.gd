extends Node
## Solo existe durante un recorrido activo. Objetivos gestiona el archivo,
## la copia de seguridad, el personaje elegido y el progreso de actividades.
const VERSION := 1
const INTERVALO := 5.0

var nivel: Node3D
var objetivos: Node
var jugador: Jugadora
var puerta: Node3D
var objetos := {}
var colocados := {}
var anterior := {}
var tiempo := 0.0
var listo := false

func iniciar(escena: Node3D, gestor: Node) -> void:
	nivel = escena
	objetivos = gestor
	jugador = nivel.jugadora
	puerta = nivel.get_node("CasaYPatio/Fachada")
	for objeto: Node3D in get_tree().get_nodes_in_group("objetos_transportables"):
		var id := String(objetivos.id_de(objeto))
		objetos[id] = objeto
	nivel.objeto_colocado.connect(_al_colocar)
	anterior = objetivos.datos_nivel()
	if anterior.get("version", VERSION) != VERSION:
		# No sobrescribir una partida de otra versión del escenario.
		set_process(false)
		return
	listo = true
	_restaurar()

# Conservar solo ubicaciones confirmadas. Al recoger o examinar algo,
# la pose temporal de la mano o de la cámara nunca sustituye al soporte.
func _al_colocar(objeto: Node3D) -> void:
	colocados[String(objetivos.id_de(objeto))] = objeto.global_position
	guardar.call_deferred()

func _process(delta: float) -> void:
	tiempo += delta
	if tiempo >= INTERVALO:
		tiempo = 0.0
		guardar()

func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_PAUSED or aviso == NOTIFICATION_WM_CLOSE_REQUEST:
		guardar()

func _exit_tree() -> void:
	# Este hijo sale antes de que se desmonten el escenario y sus objetos.
	guardar()

func guardar() -> void:
	if not listo or not objetivos.activo:
		return
	var camara := jugador.soporte_camara
	var datos := {
		"version": VERSION,
		"posicion": jugador.posicion_de_pie(),
		"giro": jugador.personaje.rotation.y,
		"camara": camara.rotation,
		"puerta": {"abierta": puerta.abierta, "sentido": puerta.sentido, "progreso": puerta.progreso},
		"objetos": colocados.duplicate(),
	}
	if jugador.sentada and (not jugador.transicion_asiento or jugador.subiendo):
		datos["asiento"] = String(objetivos.id_de(jugador.asiento_actual))
	if nivel.objeto_en_manos:
		datos["mano"] = String(objetivos.id_de(nivel.objeto_en_manos))
	if datos != anterior or objetivos.progreso.pendiente:
		objetivos.guardar_datos_nivel(datos)
		anterior = datos

func _restaurar() -> void:
	if anterior.is_empty():
		return
	if anterior.get("puerta") is Dictionary:
		puerta.restaurar(anterior.puerta)
	if anterior.get("objetos") is Dictionary:
		for id in objetos:
			var punto: Variant = anterior.objetos.get(id)
			if _en_mapa(punto) and punto.y >= -1.0 and punto.y <= 3.0:
				objetos[id].global_position = punto
				colocados[id] = punto
	var posicion: Variant = anterior.get("posicion")
	if not _en_mapa(posicion) or absf(posicion.y) > 0.5:
		return
	jugador.global_position = posicion
	var giro: Variant = anterior.get("giro")
	if (giro is float or giro is int) and is_finite(giro):
		jugador.personaje.rotation.y = giro
	jugador.quedarse_quieta()
	if anterior.get("asiento") is String:
		for area in get_tree().get_nodes_in_group("asientos"):
			var asiento := area.get_parent() as Node3D
			if objetivos.id_de(asiento) == anterior.asiento and asiento.global_position.distance_to(posicion) < 3.0:
				jugador.sentarse(asiento, true)
				break
	var camara := jugador.soporte_camara
	camara.global_position = jugador.global_position + Vector3.UP * (1.05 if jugador.sentada else camara.altura)
	var rotacion: Variant = anterior.get("camara")
	if rotacion is Vector3 and rotacion.is_finite() and absf(rotacion.x) < 0.5:
		camara.rotation = Vector3(rotacion.x, rotacion.y, 0)
	else:
		camara.rotation = Vector3(-0.12, jugador.personaje.global_rotation.y + PI, 0)
	var mano: Variant = anterior.get("mano")
	if not jugador.sentada and mano is String and objetos.has(mano):
		# El padre aún está en _ready y Godot no permite reparentar al osito.
		listo = false
		_recuperar_mano.call_deferred(objetos[mano])

func _recuperar_mano(objeto: Node3D) -> void:
	var area: Area3D = nivel._area_de(objeto)
	if area:
		nivel._sujetar(objeto, area, true)
	listo = true

func _en_mapa(punto: Variant) -> bool:
	if not punto is Vector3 or not punto.is_finite():
		return false
	return punto.z >= -14.0 and punto.z <= 9.1 and absf(punto.x) <= (6.1 if punto.z < -2.1 else 4.6)
