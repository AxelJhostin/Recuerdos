extends RefCounted
## Generado por pruebas/opus/agarre_familiar/calibrar.gd. No editar a mano.
## Cierre de cada dedo al tocar el objeto, con las unidades de posturas.gd.

## Largo del pulgar entre largo de la palma. Sirve para reconocer cada mano.
const PROPORCIONES := {"Abuelita": 0.726, "Abuelito": 0.842}

const CIERRES := {
	"Abuelita": {
		"osito": {
			"derecha": {"Index": [42, 38, 22, 6], "Middle": [27, 28, 16, 1], "Ring": [23, 26, 14, -5], "Pinky": [21, 26, 14, -11], "Thumb": [Vector3(0.60, 0.35, 0.72), Vector3(0.40, 0.50, 0.77), Vector3(0.20, 0.60, 0.77)]},
		},
		"portarretrato_fotografia_familiar": {
			"derecha": {"Index": [5, 8, 4, 4], "Middle": [7, 9, 5, 1], "Ring": [8, 10, 5, -3], "Pinky": [9, 12, 6, -7], "Thumb": [Vector3(0.59, 0.54, 0.60), Vector3(0.34, 0.85, 0.40), Vector3(0.23, 0.95, 0.22)]},
		},
		"carrito_juguete_conservado": {
			"derecha": {"Index": [22, 22, 14, 6], "Middle": [24, 24, 15, 1], "Ring": [27, 26, 16, -3], "Pinky": [30, 28, 17, -8], "Thumb": [Vector3(0.67, 0.49, 0.56), Vector3(0.45, 0.69, 0.57), Vector3(0.30, 0.76, 0.57)]},
		},
		"pelota": {
			"derecha": {"Index": [21, 23, 14, 9], "Middle": [18, 21, 14, 2], "Ring": [20, 23, 14, -6], "Pinky": [22, 24, 14, -14], "Thumb": [Vector3(0.86, 0.40, 0.33), Vector3(0.72, 0.59, 0.37), Vector3(0.64, 0.67, 0.37)]},
			"izquierda": {"Index": [32, 32, 20, 9], "Middle": [26, 28, 18, 2], "Ring": [18, 22, 13, -6], "Pinky": [10, 15, 8, -14], "Thumb": [Vector3(0.65, 0.35, 0.67), Vector3(0.50, 0.45, 0.74), Vector3(0.35, 0.50, 0.79)]},
		},
		"triciclo_recuerdo_de_los_hijos": {
			"derecha": {"Index": [23, 36, 34, 3], "Middle": [35, 48, 44, 0], "Ring": [16, 55, 32, -3], "Pinky": [29, 41, 31, -5], "Thumb": [Vector3(0.45, 0.45, 0.77), Vector3(-0.05, 0.65, 0.76), Vector3(-0.40, 0.75, 0.53)]},
		},
		"bandeja_de_sobremesa": {
			"derecha": {"Index": [10, 12, 7, 4], "Middle": [13, 14, 8, 1], "Ring": [15, 15, 8, -3], "Pinky": [16, 17, 9, -7], "Thumb": [Vector3(0.56, 0.58, 0.60), Vector3(0.31, 0.89, 0.34), Vector3(0.19, 0.97, 0.12)]},
			"izquierda": {"Index": [5, 16, 9, 4], "Middle": [12, 13, 8, 1], "Ring": [15, 15, 8, -3], "Pinky": [15, 16, 8, -7], "Thumb": [Vector3(0.55, 0.58, 0.60), Vector3(0.30, 0.90, 0.33), Vector3(0.18, 0.98, 0.10)]},
		},
		"regadera": {
			"derecha": {"Index": [10, 69, 55, 4], "Middle": [25, 76, 58, 0], "Ring": [24, 80, 58, -2], "Pinky": [8, 72, 49, -6], "Thumb": [Vector3(0.50, 0.50, 0.71), Vector3(-0.05, 0.75, 0.66), Vector3(-0.45, 0.80, 0.40)]},
		},
		"taza_del_patio_1": {
			"derecha": {"Index": [23, 36, 20, 3], "Middle": [26, 39, 21, 0], "Ring": [27, 40, 22, -2], "Pinky": [30, 42, 22, -5], "Thumb": [Vector3(0.63, 0.46, 0.62), Vector3(0.27, 0.71, 0.65), Vector3(-0.02, 0.83, 0.56)]},
		},
		"taza_del_patio_2": {
			"derecha": {"Index": [23, 36, 20, 3], "Middle": [26, 39, 21, 0], "Ring": [27, 40, 22, -2], "Pinky": [30, 42, 22, -5], "Thumb": [Vector3(0.63, 0.46, 0.62), Vector3(0.27, 0.71, 0.65), Vector3(-0.02, 0.83, 0.56)]},
		},
		"maceta_fondo_derecho": {
			"derecha": {"Index": [24, 24, 20, 6], "Middle": [6, 13, 7, 1], "Ring": [19, 22, 12, -5], "Pinky": [24, 25, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [15, 18, 20, 7], "Middle": [6, 13, 7, 1], "Ring": [21, 23, 13, -5], "Pinky": [23, 25, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_fondo_izquierdo": {
			"derecha": {"Index": [22, 22, 20, 6], "Middle": [6, 13, 7, 1], "Ring": [18, 21, 12, -5], "Pinky": [25, 26, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [13, 17, 20, 7], "Middle": [6, 13, 7, 1], "Ring": [21, 23, 13, -5], "Pinky": [24, 25, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_jardin_derecha": {
			"derecha": {"Index": [38, 32, 20, 6], "Middle": [7, 14, 8, 1], "Ring": [20, 22, 13, -5], "Pinky": [23, 24, 13, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [22, 22, 20, 6], "Middle": [6, 13, 8, 1], "Ring": [21, 23, 13, -5], "Pinky": [20, 23, 13, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_jardin_izquierda": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [7, 14, 8, 1], "Ring": [20, 22, 13, -5], "Pinky": [22, 24, 13, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [24, 24, 20, 6], "Middle": [7, 14, 8, 1], "Ring": [21, 23, 13, -5], "Pinky": [19, 22, 12, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_sala": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [9, 15, 9, 1], "Ring": [20, 22, 13, -5], "Pinky": [19, 23, 12, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [35, 30, 20, 6], "Middle": [10, 15, 9, 1], "Ring": [22, 24, 13, -5], "Pinky": [17, 21, 11, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_terraza_derecha": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [9, 15, 9, 1], "Ring": [20, 22, 13, -5], "Pinky": [19, 23, 12, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [35, 30, 20, 6], "Middle": [9, 15, 9, 1], "Ring": [22, 24, 13, -5], "Pinky": [17, 21, 11, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_terraza_izquierda": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [11, 16, 9, 1], "Ring": [21, 23, 13, -5], "Pinky": [16, 21, 11, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [9, 15, 9, 1], "Ring": [21, 23, 13, -5], "Pinky": [11, 18, 10, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"suculenta_mesa_cultivo_1": {
			"derecha": {"Index": [50, 50, 30, 4], "Middle": [24, 28, 17, 1], "Ring": [23, 28, 15, -4], "Pinky": [23, 29, 15, -10], "Thumb": [Vector3(0.45, 0.30, 0.84), Vector3(0.20, 0.35, 0.92), Vector3(0.00, 0.40, 0.92)]},
		},
		"suculenta_mesa_cultivo_2": {
			"derecha": {"Index": [50, 50, 30, 4], "Middle": [21, 26, 15, 1], "Ring": [22, 27, 15, -4], "Pinky": [22, 28, 15, -10], "Thumb": [Vector3(0.45, 0.30, 0.84), Vector3(0.20, 0.35, 0.92), Vector3(0.00, 0.40, 0.92)]},
		},
		"suculenta_mesa_cultivo_3": {
			"derecha": {"Index": [50, 50, 30, 4], "Middle": [31, 34, 20, 1], "Ring": [30, 34, 19, -4], "Pinky": [30, 34, 18, -9], "Thumb": [Vector3(0.45, 0.30, 0.84), Vector3(0.20, 0.35, 0.92), Vector3(0.00, 0.40, 0.92)]},
		},
		"album_familiar": {
			"derecha": {"Index": [-3, 23, 13, 5], "Middle": [11, 12, 7, 1], "Ring": [13, 14, 7, -3], "Pinky": [14, 15, 8, -7], "Thumb": [Vector3(0.66, 0.50, 0.57), Vector3(0.46, 0.63, 0.63), Vector3(0.36, 0.73, 0.59)]},
		},
		"albumes_de_los_hijos": {
			"derecha": {"Index": [4, 10, 6, 6], "Middle": [5, 11, 6, 1], "Ring": [6, 13, 6, -5], "Pinky": [7, 15, 7, -10], "Thumb": [Vector3(0.65, 0.50, 0.58), Vector3(0.43, 0.71, 0.57), Vector3(0.27, 0.78, 0.56)]},
			"izquierda": {"Index": [3, 9, 5, 7], "Middle": [5, 11, 6, 1], "Ring": [6, 13, 7, -5], "Pinky": [6, 14, 6, -10], "Thumb": [Vector3(0.57, 0.54, 0.62), Vector3(0.32, 0.77, 0.55), Vector3(0.14, 0.84, 0.52)]},
		},
		"boligrafo_conservado": {
			"derecha": {"Index": [43, 40, 24, 1], "Middle": [60, 54, 32, 0], "Ring": [72, 72, 40, -1], "Pinky": [76, 74, 42, -3], "Thumb": [Vector3(0.55, 0.54, 0.64), Vector3(0.26, 0.81, 0.53), Vector3(0.16, 0.91, 0.39)]},
		},
		"cafe_de_la_tarde_1": {
			"derecha": {"Index": [25, 38, 21, 3], "Middle": [27, 40, 22, 0], "Ring": [31, 44, 24, -2], "Pinky": [36, 49, 47, -5], "Thumb": [Vector3(0.66, 0.46, 0.60), Vector3(0.32, 0.70, 0.64), Vector3(0.06, 0.82, 0.57)]},
		},
		"cafe_de_la_tarde_2": {
			"derecha": {"Index": [25, 38, 21, 3], "Middle": [27, 40, 22, 0], "Ring": [31, 44, 24, -2], "Pinky": [36, 49, 47, -5], "Thumb": [Vector3(0.66, 0.46, 0.60), Vector3(0.32, 0.70, 0.64), Vector3(0.06, 0.82, 0.57)]},
		},
		"carta_abierta": {
			"derecha": {"Index": [1, 19, 11, 5], "Middle": [11, 12, 7, 1], "Ring": [14, 14, 8, -3], "Pinky": [15, 16, 8, -7], "Thumb": [Vector3(0.52, 0.60, 0.60), Vector3(0.25, 0.94, 0.23), Vector3(0.12, 0.99, -0.05)]},
		},
		"cartas_guardadas": {
			"derecha": {"Index": [-6, 24, 14, 5], "Middle": [11, 12, 7, 1], "Ring": [13, 14, 7, -3], "Pinky": [14, 15, 8, -7], "Thumb": [Vector3(0.62, 0.53, 0.58), Vector3(0.41, 0.74, 0.53), Vector3(0.30, 0.85, 0.42)]},
		},
		"cesta_tejida": {
			"derecha": {"Index": [5, 12, 7, 7], "Middle": [6, 13, 7, 1], "Ring": [7, 14, 8, -5], "Pinky": [8, 16, 8, -12], "Thumb": [Vector3(0.95, 0.26, 0.17), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [1, 9, 5, 8], "Middle": [2, 11, 6, 1], "Ring": [4, 12, 7, -6], "Pinky": [1, 12, 6, -12], "Thumb": [Vector3(0.97, 0.25, 0.08), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"florero_ceramica_familiar": {
			"derecha": {"Index": [22, 31, 42, 3], "Middle": [31, 40, 34, 0], "Ring": [32, 40, 35, -2], "Pinky": [22, 31, 34, -5], "Thumb": [Vector3(0.92, 0.30, 0.25), Vector3(0.91, 0.40, 0.15), Vector3(0.89, 0.44, 0.12)]},
		},
		"gafas_de_lectura": {
			"derecha": {"Index": [45, 42, 26, 1], "Middle": [60, 54, 32, 0], "Ring": [72, 72, 40, -1], "Pinky": [76, 74, 42, -3], "Thumb": [Vector3(0.55, 0.54, 0.64), Vector3(0.25, 0.81, 0.53), Vector3(0.15, 0.91, 0.38)]},
		},
		"libros_de_lectura": {
			"derecha": {"Index": [4, 10, 6, 6], "Middle": [5, 11, 6, 1], "Ring": [6, 13, 6, -5], "Pinky": [7, 15, 7, -10], "Thumb": [Vector3(0.60, 0.52, 0.61), Vector3(0.36, 0.75, 0.56), Vector3(0.19, 0.82, 0.54)]},
			"izquierda": {"Index": [3, 9, 5, 7], "Middle": [5, 11, 6, 1], "Ring": [6, 13, 7, -5], "Pinky": [6, 14, 6, -10], "Thumb": [Vector3(0.59, 0.53, 0.61), Vector3(0.35, 0.76, 0.56), Vector3(0.18, 0.83, 0.53)]},
		},
		"tejido_y_agujas": {
			"derecha": {"Index": [21, 21, 13, 6], "Middle": [9, 14, 8, 1], "Ring": [15, 18, 10, -4], "Pinky": [16, 20, 10, -9], "Thumb": [Vector3(0.63, 0.51, 0.59), Vector3(0.40, 0.72, 0.56), Vector3(0.24, 0.80, 0.55)]},
			"izquierda": {"Index": [5, 10, 6, 6], "Middle": [11, 15, 9, 1], "Ring": [22, 23, 14, -4], "Pinky": [19, 22, 12, -9], "Thumb": [Vector3(0.73, 0.45, 0.51), Vector3(0.54, 0.62, 0.57), Vector3(0.41, 0.69, 0.60)]},
		},
	},
	"Abuelito": {
		"osito": {
			"derecha": {"Index": [42, 38, 22, 6], "Middle": [32, 32, 18, 1], "Ring": [26, 28, 16, -5], "Pinky": [24, 29, 15, -11], "Thumb": [Vector3(0.60, 0.35, 0.72), Vector3(0.40, 0.50, 0.77), Vector3(0.20, 0.60, 0.77)]},
		},
		"portarretrato_fotografia_familiar": {
			"derecha": {"Index": [1, 11, 6, 5], "Middle": [6, 9, 5, 1], "Ring": [8, 10, 5, -3], "Pinky": [9, 12, 6, -7], "Thumb": [Vector3(0.48, 0.59, 0.65), Vector3(0.12, 0.99, 0.02), Vector3(-0.02, 0.93, -0.35)]},
		},
		"carrito_juguete_conservado": {
			"derecha": {"Index": [22, 22, 14, 6], "Middle": [24, 24, 15, 1], "Ring": [27, 26, 16, -3], "Pinky": [30, 28, 17, -8], "Thumb": [Vector3(0.58, 0.53, 0.62), Vector3(0.33, 0.76, 0.56), Vector3(0.16, 0.84, 0.52)]},
		},
		"pelota": {
			"derecha": {"Index": [22, 24, 15, 9], "Middle": [19, 22, 14, 2], "Ring": [20, 23, 14, -6], "Pinky": [22, 24, 14, -13], "Thumb": [Vector3(0.89, 0.40, 0.24), Vector3(0.75, 0.60, 0.26), Vector3(0.64, 0.67, 0.38)]},
			"izquierda": {"Index": [32, 32, 20, 9], "Middle": [34, 34, 22, 2], "Ring": [26, 27, 16, -6], "Pinky": [17, 20, 12, -14], "Thumb": [Vector3(0.65, 0.35, 0.67), Vector3(0.50, 0.45, 0.74), Vector3(0.35, 0.50, 0.79)]},
		},
		"triciclo_recuerdo_de_los_hijos": {
			"derecha": {"Index": [22, 35, 29, 3], "Middle": [31, 44, 30, 0], "Ring": [30, 42, 52, -2], "Pinky": [14, 56, 32, -6], "Thumb": [Vector3(0.45, 0.45, 0.77), Vector3(-0.05, 0.65, 0.76), Vector3(-0.40, 0.75, 0.53)]},
		},
		"bandeja_de_sobremesa": {
			"derecha": {"Index": [9, 11, 6, 4], "Middle": [12, 13, 8, 1], "Ring": [14, 15, 8, -3], "Pinky": [16, 17, 9, -7], "Thumb": [Vector3(0.51, 0.61, 0.61), Vector3(0.24, 0.95, 0.21), Vector3(0.11, 0.99, -0.07)]},
			"izquierda": {"Index": [10, 12, 7, 4], "Middle": [13, 14, 8, 1], "Ring": [16, 16, 8, -3], "Pinky": [17, 18, 9, -7], "Thumb": [Vector3(0.52, 0.60, 0.60), Vector3(0.25, 0.94, 0.23), Vector3(0.12, 0.99, -0.05)]},
		},
		"regadera": {
			"derecha": {"Index": [10, 66, 55, 4], "Middle": [24, 63, 58, 0], "Ring": [20, 70, 58, -3], "Pinky": [8, 72, 42, -6], "Thumb": [Vector3(0.69, 0.44, 0.58), Vector3(0.39, 0.68, 0.62), Vector3(0.17, 0.79, 0.59)]},
		},
		"taza_del_patio_1": {
			"derecha": {"Index": [25, 38, 21, 3], "Middle": [25, 37, 21, 0], "Ring": [27, 40, 22, -2], "Pinky": [31, 67, 39, -5], "Thumb": [Vector3(0.60, 0.48, 0.65), Vector3(0.18, 0.73, 0.66), Vector3(-0.15, 0.84, 0.52)]},
		},
		"taza_del_patio_2": {
			"derecha": {"Index": [25, 38, 21, 3], "Middle": [25, 37, 21, 0], "Ring": [27, 40, 22, -2], "Pinky": [31, 67, 39, -5], "Thumb": [Vector3(0.60, 0.48, 0.65), Vector3(0.18, 0.73, 0.66), Vector3(-0.15, 0.84, 0.52)]},
		},
		"maceta_fondo_derecho": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [6, 13, 8, 1], "Ring": [10, 16, 9, -5], "Pinky": [26, 27, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [7, 14, 8, 1], "Ring": [13, 17, 10, -5], "Pinky": [27, 27, 15, -10], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_fondo_izquierdo": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [6, 13, 7, 1], "Ring": [10, 16, 9, -5], "Pinky": [26, 27, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [6, 13, 8, 1], "Ring": [12, 17, 10, -5], "Pinky": [27, 27, 15, -10], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_jardin_derecha": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [9, 15, 9, 1], "Ring": [11, 16, 9, -5], "Pinky": [26, 26, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [8, 14, 8, 1], "Ring": [13, 17, 10, -5], "Pinky": [26, 26, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_jardin_izquierda": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [10, 15, 9, 1], "Ring": [12, 17, 10, -5], "Pinky": [25, 26, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [9, 15, 9, 1], "Ring": [13, 18, 10, -5], "Pinky": [26, 26, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_sala": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [11, 16, 10, 1], "Ring": [13, 17, 10, -5], "Pinky": [25, 26, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [12, 17, 10, 1], "Ring": [15, 19, 11, -5], "Pinky": [26, 27, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_terraza_derecha": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [11, 16, 10, 1], "Ring": [13, 17, 10, -5], "Pinky": [25, 26, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [12, 17, 10, 1], "Ring": [15, 19, 11, -5], "Pinky": [26, 26, 15, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"maceta_terraza_izquierda": {
			"derecha": {"Index": [40, 34, 20, 6], "Middle": [14, 18, 11, 1], "Ring": [13, 18, 10, -5], "Pinky": [24, 25, 14, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [40, 34, 20, 6], "Middle": [12, 17, 10, 1], "Ring": [14, 18, 10, -5], "Pinky": [23, 24, 13, -11], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"suculenta_mesa_cultivo_1": {
			"derecha": {"Index": [50, 50, 30, 4], "Middle": [54, 52, 32, 1], "Ring": [22, 27, 15, -4], "Pinky": [23, 29, 15, -10], "Thumb": [Vector3(0.45, 0.30, 0.84), Vector3(0.20, 0.35, 0.92), Vector3(0.00, 0.40, 0.92)]},
		},
		"suculenta_mesa_cultivo_2": {
			"derecha": {"Index": [50, 50, 30, 4], "Middle": [54, 52, 32, 1], "Ring": [20, 26, 14, -4], "Pinky": [22, 28, 15, -10], "Thumb": [Vector3(0.45, 0.30, 0.84), Vector3(0.20, 0.35, 0.92), Vector3(0.00, 0.40, 0.92)]},
		},
		"suculenta_mesa_cultivo_3": {
			"derecha": {"Index": [50, 50, 30, 4], "Middle": [54, 52, 32, 1], "Ring": [28, 33, 18, -4], "Pinky": [30, 34, 19, -9], "Thumb": [Vector3(0.45, 0.30, 0.84), Vector3(0.20, 0.35, 0.92), Vector3(0.00, 0.40, 0.92)]},
		},
		"album_familiar": {
			"derecha": {"Index": [-9, 24, 14, 5], "Middle": [11, 12, 7, 1], "Ring": [12, 13, 7, -3], "Pinky": [14, 15, 8, -7], "Thumb": [Vector3(0.59, 0.55, 0.59), Vector3(0.37, 0.82, 0.45), Vector3(0.26, 0.92, 0.29)]},
		},
		"albumes_de_los_hijos": {
			"derecha": {"Index": [3, 9, 5, 7], "Middle": [5, 11, 6, 1], "Ring": [6, 13, 7, -5], "Pinky": [8, 15, 7, -10], "Thumb": [Vector3(0.64, 0.50, 0.58), Vector3(0.41, 0.71, 0.57), Vector3(0.26, 0.79, 0.56)]},
			"izquierda": {"Index": [4, 10, 6, 6], "Middle": [6, 12, 7, 1], "Ring": [7, 14, 7, -5], "Pinky": [8, 16, 7, -10], "Thumb": [Vector3(0.57, 0.54, 0.62), Vector3(0.32, 0.77, 0.55), Vector3(0.14, 0.84, 0.52)]},
		},
		"boligrafo_conservado": {
			"derecha": {"Index": [44, 41, 25, 1], "Middle": [60, 54, 32, 0], "Ring": [72, 72, 40, -1], "Pinky": [76, 74, 42, -3], "Thumb": [Vector3(0.46, 0.52, 0.72), Vector3(0.11, 0.87, 0.48), Vector3(0.01, 0.97, 0.25)]},
		},
		"cafe_de_la_tarde_1": {
			"derecha": {"Index": [25, 38, 21, 3], "Middle": [27, 40, 22, 0], "Ring": [31, 44, 24, -2], "Pinky": [23, 72, 42, -6], "Thumb": [Vector3(0.65, 0.46, 0.61), Vector3(0.29, 0.71, 0.64), Vector3(0.02, 0.82, 0.57)]},
		},
		"cafe_de_la_tarde_2": {
			"derecha": {"Index": [25, 38, 21, 3], "Middle": [27, 40, 22, 0], "Ring": [31, 44, 24, -2], "Pinky": [23, 72, 42, -6], "Thumb": [Vector3(0.65, 0.46, 0.61), Vector3(0.29, 0.71, 0.64), Vector3(0.02, 0.82, 0.57)]},
		},
		"carta_abierta": {
			"derecha": {"Index": [-7, 24, 14, 5], "Middle": [11, 12, 7, 1], "Ring": [13, 14, 7, -3], "Pinky": [14, 15, 8, -7], "Thumb": [Vector3(0.43, 0.66, 0.62), Vector3(0.09, 1.00, -0.03), Vector3(-0.06, 0.91, -0.42)]},
		},
		"cartas_guardadas": {
			"derecha": {"Index": [2, 5, 3, 5], "Middle": [10, 12, 7, 1], "Ring": [12, 13, 7, -3], "Pinky": [13, 15, 8, -7], "Thumb": [Vector3(0.54, 0.59, 0.60), Vector3(0.28, 0.92, 0.28), Vector3(0.15, 0.99, 0.03)]},
		},
		"cesta_tejida": {
			"derecha": {"Index": [18, 20, 20, 7], "Middle": [4, 12, 7, 1], "Ring": [9, 15, 8, -5], "Pinky": [7, 16, 8, -12], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
			"izquierda": {"Index": [13, 17, 20, 7], "Middle": [2, 10, 6, 1], "Ring": [7, 14, 8, -5], "Pinky": [7, 15, 8, -12], "Thumb": [Vector3(0.80, 0.30, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.40, 0.92)]},
		},
		"florero_ceramica_familiar": {
			"derecha": {"Index": [17, 36, 37, 3], "Middle": [28, 37, 36, 0], "Ring": [28, 37, 35, -2], "Pinky": [23, 32, 29, -5], "Thumb": [Vector3(0.95, 0.30, 0.09), Vector3(0.94, 0.34, 0.03), Vector3(0.70, 0.65, 0.30)]},
		},
		"gafas_de_lectura": {
			"derecha": {"Index": [46, 43, 26, 1], "Middle": [60, 54, 32, 0], "Ring": [72, 72, 40, -1], "Pinky": [76, 74, 42, -3], "Thumb": [Vector3(0.45, 0.51, 0.73), Vector3(0.08, 0.88, 0.47), Vector3(-0.02, 0.97, 0.22)]},
		},
		"libros_de_lectura": {
			"derecha": {"Index": [3, 9, 5, 7], "Middle": [5, 11, 6, 1], "Ring": [6, 13, 6, -5], "Pinky": [8, 15, 7, -10], "Thumb": [Vector3(0.62, 0.51, 0.59), Vector3(0.39, 0.73, 0.56), Vector3(0.22, 0.81, 0.55)]},
			"izquierda": {"Index": [4, 10, 6, 6], "Middle": [6, 12, 7, 1], "Ring": [7, 14, 7, -5], "Pinky": [8, 16, 7, -10], "Thumb": [Vector3(0.59, 0.53, 0.61), Vector3(0.35, 0.76, 0.56), Vector3(0.18, 0.83, 0.53)]},
		},
		"tejido_y_agujas": {
			"derecha": {"Index": [22, 22, 14, 6], "Middle": [12, 16, 9, 1], "Ring": [16, 19, 11, -4], "Pinky": [14, 19, 13, -9], "Thumb": [Vector3(0.58, 0.53, 0.62), Vector3(0.33, 0.76, 0.56), Vector3(0.16, 0.84, 0.52)]},
			"izquierda": {"Index": [5, 10, 6, 6], "Middle": [9, 14, 8, 1], "Ring": [21, 22, 13, -4], "Pinky": [19, 22, 12, -9], "Thumb": [Vector3(0.68, 0.48, 0.56), Vector3(0.47, 0.68, 0.57), Vector3(-0.00, 0.89, 0.45)]},
		},
	},
}
