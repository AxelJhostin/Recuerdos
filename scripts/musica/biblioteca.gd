extends RefCounted
## Canciones que la familia añade a la radio. Cada una se copia en
## user://canciones con un identificador propio, que no depende de su nombre ni
## de su orden. El texto y la voz usan ese identificador en los mismos lugares
## que los cuadros y los objetos. Se accede con Configuracion.canciones.

signal cambiada
## Se borraron de verdad los textos y las voces de las canciones quitadas.
signal olvidadas

const Voz := preload("res://scripts/voz_cuadro.gd")
const ARCHIVO := "user://biblioteca_musical.cfg"
const COPIA := ARCHIVO + ".copia"
const RESPALDO := ARCHIVO + ".respaldo"
const CARPETA := "user://canciones"
const PREFIJO := "cancion_"
const VERSION := 1
const LARGO_NOMBRE := 60
## La canción que suena se carga entera en memoria.
const MEGAS_MAXIMOS := 100
const DURACION_MINIMA := 1.0

enum { AUSENTE, DANADO, VALIDO, FUTURO }

## En orden de reproducción: {"id", "archivo", "nombre", "huella"}.
var canciones: Array[Dictionary] = []
## El archivo es de una versión posterior del juego: se respeta sin tocarlo.
var bloqueada := false
## Las quitadas siguen en disco hasta olvidar_retiradas(), para poder deshacer.
var _antes_de_quitar: Array[Dictionary] = []
var _retiradas: Array[Dictionary] = []

# --- Consulta ----------------------------------------------------------------

func indice(id: String) -> int:
	for i in canciones.size():
		if canciones[i].id == id:
			return i
	return -1

func nombre(id: String) -> String:
	var i := indice(id)
	return canciones[i].nombre if i >= 0 else ""

func ruta(id: String) -> String:
	var i := indice(id)
	return CARPETA.path_join(canciones[i].archivo) if i >= 0 else ""

## Null si el archivo falta o no contiene sonido.
func cargar_audio(id: String) -> AudioStream:
	return _abrir(ruta(id))

func falta_archivo(id: String) -> bool:
	return not FileAccess.file_exists(ruta(id))

static func es_cancion(id: String) -> bool:
	return id.begins_with(PREFIJO) and id.trim_prefix(PREFIJO).is_valid_hex_number()

# --- Cambios -----------------------------------------------------------------
# Todos devuelven "" o el motivo por el que no se hicieron. Si no se puede
# guardar, la lista vuelve a quedar como estaba.

## Copia una canción. El archivo original nunca se modifica.
func agregar(origen: String) -> String:
	if bloqueada:
		return _motivo_bloqueo()
	var extension := origen.get_extension().to_lower()
	if extension not in Configuracion.EXTENSIONES_MUSICA:
		return "no es MP3, OGG ni WAV"
	var archivo := FileAccess.open(origen, FileAccess.READ)
	if archivo == null:
		return "no se pudo abrir"
	var megas := archivo.get_length() / 1048576.0
	archivo.close()
	if megas > MEGAS_MAXIMOS:
		return "ocupa más de %d MB" % MEGAS_MAXIMOS
	var huella := FileAccess.get_md5(origen)
	for cancion in canciones:
		if cancion.huella == huella:
			return "ya estaba en la lista"
	for cancion in _retiradas:
		if cancion.huella == huella and FileAccess.file_exists(CARPETA.path_join(cancion.archivo)):
			return _recuperar(cancion)
	var audio := _abrir(origen)
	if audio == null:
		return "no se pudo abrir"
	if audio.get_length() < DURACION_MINIMA:
		return "dura menos de un segundo"
	audio = null
	DirAccess.make_dir_recursive_absolute(CARPETA)
	var id := _id_nuevo()
	var destino := CARPETA.path_join(id + "." + extension)
	var error := DirAccess.copy_absolute(origen, destino + ".tmp")
	if error == OK and FileAccess.get_md5(destino + ".tmp") != huella:
		error = ERR_FILE_CANT_WRITE
	if error == OK:
		error = DirAccess.rename_absolute(destino + ".tmp", destino)
	if error != OK:
		Configuracion._retirar(destino)
		return "no se pudo copiar. Revisa si queda espacio"
	var anterior := canciones.duplicate(true)
	canciones.append({"id": id, "archivo": destino.get_file(), "huella": huella,
		"nombre": _nombre_libre(origen.get_file().get_basename().replace("_", " "), id)})
	var motivo := _confirmar(anterior)
	if not motivo.is_empty():
		Configuracion._retirar(destino)
	return motivo

## Quitada hace un momento y elegida otra vez: vuelve con su texto y su voz.
func _recuperar(cancion: Dictionary) -> String:
	var anterior := canciones.duplicate(true)
	canciones.append(_con_nombre_libre(cancion))
	var motivo := _confirmar(anterior, false)
	if motivo.is_empty():
		_retiradas.erase(cancion)
		cambiada.emit()
	return motivo

func _con_nombre_libre(cancion: Dictionary) -> Dictionary:
	var copia := cancion.duplicate()
	copia.nombre = _nombre_libre(cancion.nombre, cancion.id)
	return copia

func renombrar(id: String, texto: String) -> String:
	var i := indice(id)
	if i < 0 or limpiar_nombre(texto).is_empty():
		return "Escribe un nombre para la canción."
	var anterior := canciones.duplicate(true)
	canciones[i].nombre = _nombre_libre(texto, id)
	return _confirmar(anterior)

func mover(id: String, pasos: int) -> String:
	var i := indice(id)
	var destino := i + pasos
	if i < 0 or destino < 0 or destino >= canciones.size():
		return ""
	var anterior := canciones.duplicate(true)
	canciones.insert(destino, canciones.pop_at(i))
	return _confirmar(anterior)

func quitar(id: String) -> String:
	return _quitar(canciones.filter(func(c): return c.id == id))

## Vuelve a la música del juego. Se puede deshacer, como quitar una canción.
func restablecer() -> String:
	return _quitar(canciones.duplicate())

func se_puede_deshacer() -> bool:
	return not _retiradas.is_empty()

func deshacer() -> String:
	if _retiradas.is_empty():
		return ""
	var anterior := canciones.duplicate(true)
	# Las demás conservan los cambios hechos después; las nuevas quedan al final.
	var recuperadas: Array[Dictionary] = []
	for cancion in _antes_de_quitar:
		var i := indice(cancion.id)
		if i >= 0:
			recuperadas.append(canciones[i])
		elif cancion in _retiradas:
			recuperadas.append(_con_nombre_libre(cancion))
	for cancion in canciones:
		if cancion not in recuperadas:
			recuperadas.append(cancion)
	canciones = recuperadas
	var motivo := _confirmar(anterior, false)
	if motivo.is_empty():
		_retiradas.clear()
		cambiada.emit()
	return motivo

## Borra de verdad los archivos, el texto y la voz de las canciones quitadas.
func olvidar_retiradas() -> void:
	if _retiradas.is_empty():
		return
	for cancion in _retiradas:
		_borrar_datos(cancion.id, cancion.archivo)
	_retiradas.clear()
	olvidadas.emit()

func _quitar(cuales: Array) -> String:
	if cuales.is_empty():
		return ""
	var anterior := canciones.duplicate(true)
	canciones.assign(canciones.filter(func(c): return c not in cuales))
	var motivo := _confirmar(anterior, false)
	if motivo.is_empty():
		olvidar_retiradas()
		_antes_de_quitar.assign(anterior)
		_retiradas.assign(cuales)
		cambiada.emit()
	return motivo

func _confirmar(anterior: Array, avisar := true) -> String:
	if bloqueada:
		canciones.assign(anterior)
		return _motivo_bloqueo()
	if _guardar() != OK:
		canciones.assign(anterior)
		return "no se pudo guardar. Revisa si queda espacio"
	if avisar:
		cambiada.emit()
	return ""

func _motivo_bloqueo() -> String:
	return "esta lista es de una versión más nueva del juego"

func _borrar_datos(id: String, archivo: String) -> void:
	Configuracion._retirar(CARPETA.path_join(archivo))
	Voz.eliminar(id)
	if Configuracion.descripciones.has(id):
		Configuracion.establecer_descripcion(id, "")

func _id_nuevo() -> String:
	while true:
		var id := PREFIJO + Crypto.new().generate_random_bytes(6).hex_encode()
		if indice(id) < 0:
			return id
	return ""

static func limpiar_nombre(texto: String) -> String:
	var limpio := ""
	for letra in texto:
		limpio += letra if letra.unicode_at(0) >= 32 else " "
	return " ".join(limpio.split(" ", false)).left(LARGO_NOMBRE).strip_edges()

## Dos canciones no se muestran con el mismo nombre: la segunda añade «(2)».
func _nombre_libre(texto: String, id: String) -> String:
	var base := limpiar_nombre(texto)
	if base.is_empty():
		base = "Canción"
	var libre := base
	var numero := 2
	while canciones.any(func(c): return c.id != id and c.nombre.to_lower() == libre.to_lower()):
		var final := " (%d)" % numero
		libre = base.left(LARGO_NOMBRE - final.length()) + final
		numero += 1
	return libre

static func _abrir(origen: String) -> AudioStream:
	var audio: AudioStream = Configuracion._cargar_audio(origen)
	if audio is AudioStreamWAV:
		# Un WAV puede traer un bucle propio y no terminaría nunca.
		audio.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return audio

# --- Archivo -----------------------------------------------------------------

func cargar() -> void:
	Configuracion._completar_reemplazo(ARCHIVO)
	var principal: Array[Dictionary] = []
	var copia: Array[Dictionary] = []
	var estado := _leer(ARCHIVO, principal)
	var estado_copia := _leer(COPIA, copia)
	bloqueada = estado == FUTURO or (estado != VALIDO and estado_copia == FUTURO)
	if bloqueada:
		push_warning("La biblioteca musical es de una versión posterior; no se modifica.")
		return
	if estado == VALIDO:
		canciones = principal
	else:
		if estado == DANADO and not FileAccess.get_file_as_bytes(ARCHIVO).is_empty():
			DirAccess.copy_absolute(ARCHIVO, RESPALDO)
		canciones = copia
		if estado_copia != VALIDO:
			_recuperar_archivos()
	for cancion in canciones:
		Configuracion._completar_reemplazo(CARPETA.path_join(cancion.archivo))
	if estado == VALIDO:
		_limpiar_sobrantes()
	if estado != VALIDO and not canciones.is_empty() or estado == VALIDO and estado_copia != VALIDO:
		_guardar()

func _guardar() -> Error:
	var archivo := ConfigFile.new()
	archivo.set_value("formato", "version", VERSION)
	archivo.set_value("biblioteca", "canciones", canciones)
	var datos := archivo.encode_to_text().to_utf8_buffer()
	var error: Error = Configuracion._escribir_seguro(ARCHIVO, datos)
	if error == OK:
		Configuracion._escribir_seguro(COPIA, datos)
	else:
		push_warning("No se pudo guardar la biblioteca musical: " + error_string(error))
	return error

func _leer(origen: String, destino: Array[Dictionary]) -> int:
	if not FileAccess.file_exists(origen):
		return AUSENTE
	var archivo := ConfigFile.new()
	if archivo.load(origen) != OK:
		return DANADO
	var version: Variant = archivo.get_value("formato", "version", 0)
	if not (version is int or version is float) or version < 1:
		return DANADO
	if version > VERSION:
		return FUTURO
	var lista: Variant = archivo.get_value("biblioteca", "canciones", null)
	if not lista is Array:
		return DANADO
	var vistos := {}
	for dato in lista:
		if not _es_valida(dato) or vistos.has(dato.id):
			return DANADO
		vistos[dato.id] = true
		destino.append(dato)
	return VALIDO

func _es_valida(dato: Variant) -> bool:
	if not dato is Dictionary:
		return false
	for clave in ["id", "archivo", "nombre", "huella"]:
		if not dato.get(clave) is String:
			return false
	# El nombre del archivo sale del identificador: nunca apunta a otra carpeta.
	return es_cancion(dato.id) and dato.archivo.get_basename() == dato.id and dato.archivo.get_extension() in Configuracion.EXTENSIONES_MUSICA

## Sin lista legible, las canciones copiadas siguen en disco. Se pierden los
## nombres y el orden, pero no la música, los textos ni las voces.
func _recuperar_archivos() -> void:
	canciones = []
	for archivo in _archivos(CARPETA):
		var id := archivo.get_basename()
		if es_cancion(id) and archivo.get_extension() in Configuracion.EXTENSIONES_MUSICA:
			canciones.append({"id": id, "archivo": archivo, "nombre": "Canción recuperada %d" % (canciones.size() + 1),
				"huella": FileAccess.get_md5(CARPETA.path_join(archivo))})

## Un cierre inesperado puede dejar copias a medias o canciones ya quitadas.
## Solo se llama cuando la lista se leyó entera.
func _limpiar_sobrantes() -> void:
	for archivo in _archivos(CARPETA):
		var id := archivo.get_slice(".", 0)
		if es_cancion(id) and (indice(id) < 0 or archivo.ends_with(".tmp")):
			DirAccess.remove_absolute(CARPETA.path_join(archivo))
	for archivo in _archivos(Voz.CARPETA):
		var id := archivo.get_slice(".", 0)
		if es_cancion(id) and indice(id) < 0:
			DirAccess.remove_absolute(Voz.CARPETA.path_join(archivo))
	for clave: String in Configuracion.descripciones.keys():
		if es_cancion(clave) and indice(clave) < 0:
			Configuracion.establecer_descripcion(clave, "")

static func _archivos(carpeta: String) -> PackedStringArray:
	return DirAccess.get_files_at(carpeta) if DirAccess.dir_exists_absolute(carpeta) else PackedStringArray()
