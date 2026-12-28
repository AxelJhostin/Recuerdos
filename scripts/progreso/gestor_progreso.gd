extends RefCounted
## Lee y escribe user://progreso.cfg. Está separado de las fotos, las voces y
## las preferencias: aquí solo se guarda por dónde va el recorrido.

const Seguro := preload("res://scripts/configuracion.gd")
const ARCHIVO := "user://progreso.cfg"
const COPIA := ARCHIVO + ".copia"
const RESPALDO := ARCHIVO + ".respaldo"
const VERSION := 1
const CLAVES := {
	"personaje": TYPE_STRING, "modalidad": TYPE_STRING, "actual": TYPE_STRING,
	"completadas": TYPE_ARRAY, "omitidas": TYPE_ARRAY, "finalizado": TYPE_BOOL,
}

enum { AUSENTE, DANADO, VALIDO, FUTURO }

## Conserva también las secciones que añadan otras versiones.
var archivo := ConfigFile.new()
## Hay un archivo de una versión posterior: no se toca.
var bloqueado := false
## El último cambio todavía no está en disco.
var pendiente := false

## Devuelve true si hay un recorrido que se pueda continuar.
func cargar() -> bool:
	Seguro._completar_reemplazo(ARCHIVO)
	var principal := ConfigFile.new()
	var copia := ConfigFile.new()
	var estado := _leer(ARCHIVO, principal)
	var estado_copia := _leer(COPIA, copia)
	bloqueado = estado == FUTURO or estado_copia == FUTURO
	if estado == VALIDO:
		archivo = principal
		return true
	if bloqueado:
		return false
	if estado == DANADO and not FileAccess.get_file_as_bytes(ARCHIVO).is_empty():
		# El próximo guardado lo reemplazaría; se aparta para poder recuperarlo.
		DirAccess.copy_absolute(ARCHIVO, RESPALDO)
	if estado_copia == VALIDO:
		archivo = copia
		guardar()
		return true
	return false

func guardar() -> Error:
	if bloqueado:
		return ERR_UNAVAILABLE
	archivo.set_value("formato", "version", VERSION)
	var datos := archivo.encode_to_text().to_utf8_buffer()
	var error := Seguro._escribir_seguro(ARCHIVO, datos)
	pendiente = error != OK
	if error == OK:
		Seguro._escribir_seguro(COPIA, datos)
	else:
		push_warning("No se pudo guardar el progreso: " + error_string(error))
	return error

func valor(clave: String) -> Variant:
	return archivo.get_value("recorrido", clave)

func _leer(ruta: String, destino: ConfigFile) -> int:
	if not FileAccess.file_exists(ruta):
		return AUSENTE
	if destino.load(ruta) != OK:
		return DANADO
	var version: Variant = destino.get_value("formato", "version", 0)
	if not (version is int or version is float) or version < 1:
		return DANADO
	if version > VERSION:
		return FUTURO
	# Un archivo cortado puede leerse sin error, pero le faltan datos.
	for clave in CLAVES:
		if typeof(destino.get_value("recorrido", clave, null)) != CLAVES[clave]:
			return DANADO
	return VALIDO
