extends RefCounted
## Valor que va a su destino con aceleración continua. Se puede cambiar de
## destino a mitad de camino sin que el movimiento dé un tirón.
var valor := 0.0
var destino := 0.0
var _velocidad := 0.0
var _aceleracion := 0.0
var _coeficientes := PackedFloat64Array()
var _tiempo := 0.0
var _duracion := 0.0

func ir(nuevo: float, duracion: float) -> void:
	destino = nuevo
	_tiempo = 0.0
	_duracion = maxf(duracion, 0.001)
	var t := _duracion
	var salto := nuevo - valor
	# Polinomio de quinto grado que termina con velocidad y aceleración nulas.
	_coeficientes = PackedFloat64Array([valor, _velocidad, _aceleracion * 0.5,
		(20.0 * salto - 12.0 * _velocidad * t - 3.0 * _aceleracion * t * t) / (2.0 * pow(t, 3)),
		(-30.0 * salto + 16.0 * _velocidad * t + 3.0 * _aceleracion * t * t) / (2.0 * pow(t, 4)),
		(12.0 * salto - 6.0 * _velocidad * t - _aceleracion * t * t) / (2.0 * pow(t, 5))])

func avanzar(delta: float) -> void:
	if _coeficientes.is_empty():
		return
	_tiempo += delta
	if _tiempo >= _duracion:
		poner(destino)
		return
	var t := _tiempo
	var c := _coeficientes
	valor = clampf(c[0] + t * (c[1] + t * (c[2] + t * (c[3] + t * (c[4] + t * c[5])))), 0.0, 1.0)
	_velocidad = c[1] + t * (2.0 * c[2] + t * (3.0 * c[3] + t * (4.0 * c[4] + t * 5.0 * c[5])))
	_aceleracion = 2.0 * c[2] + t * (6.0 * c[3] + t * (12.0 * c[4] + t * 20.0 * c[5]))

func poner(nuevo: float) -> void:
	valor = nuevo
	destino = nuevo
	_velocidad = 0.0
	_aceleracion = 0.0
	_coeficientes.clear()

func quieta() -> bool:
	return _coeficientes.is_empty()
