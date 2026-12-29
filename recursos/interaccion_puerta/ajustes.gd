extends RefCounted
## Tiempos, límites y posturas del gesto de la puerta. Distancias en metros,
## tiempos en segundos y ángulos en radianes, salvo donde se indica.

const T_MIRADA := 0.28
const T_ALCANCE := 0.45
## Los recorridos largos tardan más para que la mano no supere esta velocidad (m/s).
const VELOCIDAD_MANO := 1.6
const T_CIERRE := 0.20
const T_SOLTAR := 0.20
const T_RETIRADA := 0.52
## Permanencia con la puerta quieta antes de soltar: al terminar el giro, ante un
## obstáculo y, como protección, si el controlador nunca mueve la hoja.
const ESPERA_FIN := 0.10
const ESPERA_BLOQUEO := 0.22
const ESPERA_SIN_AVANCE := 0.60
## Velocidad aconsejada de la hoja mientras la mano la acompaña.
const RITMO_ACOMPANADO := 0.42

## Fracción de la longitud del brazo. Nunca llega a estirarse del todo.
const ALCANCE_MAXIMO := 0.975
## Desde aquí el torso empieza a acompañar, y hasta aquí deja estirar el brazo.
const ALCANCE_COMODO := 0.78
const ALCANCE_LARGO := 0.90
const INCLINACION_MINIMA := 0.05
const INCLINACION_MAXIMA := 0.34
const GIRO_TORSO := 0.38
const GIRO_CUELLO := 0.55
## Inclinación final de la cara y cuánto puede aportar el cuello.
const BAJAR_CABEZA := 0.42
const BAJAR_CUELLO := 0.65
## Ángulo entre el antebrazo y la mano a partir del cual se suelta el pomo.
const MUNECA_MAXIMA := 1.22
## Radio del antebrazo con la manga y algo de margen, para no rozar la pared.
const GROSOR_BRAZO := 0.06
## Parte del recorrido que la mano suele acompañar.
const TRAMO_ACOMPANADO := 0.22
## Al tirar de la hoja: cuánto se acompaña y a qué ritmo va hasta apartar la mano.
const TRAMO_TIRON := 0.06
const RITMO_TIRON := 0.08
## El pomo debe quedar delante, dentro de este ángulo a cada lado.
const SECTOR := 1.25
## Separación mínima entre el eje del cuerpo y el pomo.
const CUERPO_MINIMO := 0.25

## Punto de la palma que se apoya, en ejes de la palma (hacia el índice, hacia
## los nudillos, saliendo de la palma) y largos de palma.
const APOYO := Vector3(0.05, 1.02, 0.12)
## Flexión de [nudillo, media, punta] y separación, en grados.
const ABIERTA := {
	"Index": [4, 12, 8, 9], "Middle": [5, 13, 9, 1], "Ring": [6, 14, 9, -7], "Pinky": [8, 16, 10, -15],
}
const CERRADA := {
	"Index": [58, 62, 42, 6], "Middle": [60, 62, 42, 1], "Ring": [62, 62, 42, -5], "Pinky": [64, 62, 42, -11],
}
## Dirección de las tres falanges del pulgar en ejes de la palma.
const PULGAR_ABIERTO := [Vector3(0.82, 0.50, 0.28), Vector3(0.70, 0.64, 0.32), Vector3(0.58, 0.72, 0.38)]
const PULGAR_CERRADO := [Vector3(0.10, 0.70, 0.70), Vector3(-0.20, 0.75, 0.63), Vector3(-0.50, 0.70, 0.50)]
## Distancia del hueso a la yema en cada falange, ajustada con contacto.gd sobre la
## piel real. Es mayor que el grosor del dedo porque el hueso va junto al dorso.
const RADIOS := [0.0165, 0.0150, 0.0118]
const RADIOS_PULGAR := [0.0178, 0.0149, 0.0123]
## Tramo del cierre en que se mueve cada dedo. El pulgar llega el último.
const ORDEN := {
	"Pinky": Vector2(0.0, 0.82), "Ring": Vector2(0.04, 0.86), "Middle": Vector2(0.08, 0.91),
	"Index": Vector2(0.12, 0.95), "Thumb": Vector2(0.05, 1.0),
}
