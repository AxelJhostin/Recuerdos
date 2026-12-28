extends RefCounted
## Textos generales del acompañamiento. Los de cada actividad están en
## recursos/actividades/. Aquí no hay lógica: se pueden cambiar con libertad.

const HECHO := 8
const AYUDA := 9

const BIENVENIDA_TITULO := "Te damos la bienvenida a Recuerdos"
const BIENVENIDA := "Puedes recorrer la casa, mirar fotografías y disfrutar de los objetos que encontrarás. Hazlo con calma y a tu propio ritmo."
const RECORRER := "Comenzar el recorrido"
const EXPLORAR := "Explorar libremente"

const NUEVA_TITULO := "Un nuevo recorrido"
const NUEVA := "¿Quieres comenzar un nuevo recorrido? Tus fotografías y grabaciones se conservarán."
const NUEVA_SI := "Comenzar de nuevo"
const NUEVA_NO := "Seguir con mi recorrido"

const FINAL_TITULO := "Gracias por compartir este momento"
const FINAL := "Puedes seguir recorriendo la casa cuando quieras."
const FINAL_SEGUIR := "Seguir explorando"
const FINAL_INICIO := "Volver al inicio"
const FINAL_OTRO := "Comenzar otro recorrido"

## Cuando se reconocen varias actividades a la vez.
const VARIAS := "Qué bien. Seguimos con calma."
const AYUDA_LIBRE := "Podemos recorrer la casa con calma. En Actividades puedes volver a las sugerencias."
const AYUDA_FINAL := "Puedes seguir recorriendo la casa. En Actividades puedes elegir algo más."

const PEDIR_AYUDA := "H · Necesito ayuda"
const ACTIVIDADES := "Actividades"
const MODO_ACOMPANADO := "Recorrido acompañado: aparecen sugerencias."
const MODO_LIBRE := "Exploración libre: sin sugerencias."
const PASAR_A_ACOMPANADO := "Volver a las sugerencias"
const SIN_RECUERDOS := "Podrás elegirla cuando algún recuerdo tenga una voz o un texto."
const SIN_GUARDAR := "Este recorrido no se está guardando en el equipo. Puedes seguir con normalidad."

static func icono(indice: int) -> AtlasTexture:
	var textura := AtlasTexture.new()
	textura.atlas = preload("res://interfaz/objetivos.svg")
	textura.region = Rect2(indice * 24, 0, 24, 24)
	return textura
