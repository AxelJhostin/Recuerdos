extends RefCounted
## Datos de agarre. Se editan aquí, sin tocar perfiles.gd.
##
## Índice, corazón, anular y meñique: [nudillo, articulación media, punta,
## separación]. Los tres primeros son grados de flexión de cada articulación. La
## separación es positiva hacia el índice.
## Pulgar: dirección de sus tres falanges en los ejes de la palma
## (hacia el índice, hacia los nudillos, saliendo de la palma).

const TIPOS := {
	&"palma": {
		"abierta": {"Index": [8, 14, 8, 6], "Middle": [10, 16, 9, 1], "Ring": [13, 19, 10, -4], "Pinky": [15, 22, 11, -9],
			"Thumb": [Vector3(0.75, 0.55, 0.35), Vector3(0.55, 0.78, 0.35), Vector3(0.45, 0.85, 0.3)]},
		"cerrada": {"Index": [26, 32, 20, 4], "Middle": [30, 34, 22, 1], "Ring": [32, 36, 22, -2], "Pinky": [34, 36, 22, -5],
			"Thumb": [Vector3(0.45, 0.35, 0.82), Vector3(0.1, 0.55, 0.83), Vector3(-0.15, 0.7, 0.7)]},
	},
	&"asa": {
		"abierta": {"Index": [16, 26, 14, 4], "Middle": [20, 30, 16, 1], "Ring": [24, 34, 18, -2], "Pinky": [27, 37, 19, -5],
			"Thumb": [Vector3(0.75, 0.5, 0.45), Vector3(0.55, 0.7, 0.45), Vector3(0.4, 0.8, 0.45)]},
		"cerrada": {"Index": [56, 70, 44, 2], "Middle": [60, 72, 46, 0], "Ring": [62, 74, 46, -1], "Pinky": [64, 74, 46, -2],
			"Thumb": [Vector3(0.45, 0.45, 0.77), Vector3(-0.1, 0.55, 0.83), Vector3(-0.5, 0.6, 0.62)]},
	},
	&"pinza": {
		"abierta": {"Index": [22, 22, 12, 3], "Middle": [27, 27, 14, 0], "Ring": [36, 38, 20, -2], "Pinky": [42, 42, 22, -5],
			"Thumb": [Vector3(0.65, 0.5, 0.57), Vector3(0.35, 0.72, 0.6), Vector3(0.2, 0.8, 0.56)]},
		"cerrada": {"Index": [46, 40, 22, 1], "Middle": [50, 44, 24, 0], "Ring": [58, 56, 30, -1], "Pinky": [62, 58, 32, -3],
			"Thumb": [Vector3(0.45, 0.45, 0.77), Vector3(0.05, 0.62, 0.78), Vector3(-0.1, 0.8, 0.6)]},
	},
}

## Ajustes por identificador: nombre base de la escena, u «osito».
const OBJETOS := {}
