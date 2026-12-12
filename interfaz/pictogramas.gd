extends RefCounted

enum { CAMINAR, GIRAR, CORRER, MANO, COLOCAR, ASIENTO, PUERTA, CUADRO, ZOOM, VOLVER, SONIDO, RADIO }

static func icono(indice: int) -> AtlasTexture:
	var textura := AtlasTexture.new()
	textura.atlas = preload("res://interfaz/acciones.svg")
	textura.region = Rect2(indice * 24, 0, 24, 24)
	return textura
