extends RefCounted
## Posturas de la mano al sostener un objeto. Se editan aquí. Después hay que
## repetir pruebas/opus/agarre_familiar/calibrar.gd, que cierra cada dedo hasta
## tocar la malla y escribe calibracion.gd.
##
## Índice, corazón, anular y meñique: [nudillo, articulación media, punta,
## separación]. Los tres primeros son grados de flexión de cada articulación. La
## separación es positiva hacia el índice.
## Pulgar: dirección de sus tres falanges en los ejes de la palma
## (hacia el índice, hacia los nudillos, saliendo de la palma).
## «abierta» es la mano que se acerca. «cerrada» es el cierre máximo: la
## calibración se detiene antes si el dedo encuentra el objeto.
##
## Colocación de la mano derecha, en los ejes del personaje (x hacia su izquierda,
## y arriba, z al frente). La izquierda usa el reflejo.
## - hacia: dirección horizontal desde la mano hasta el centro del objeto.
## - palma: hacia dónde mira la palma. indice: hacia dónde queda el lado del índice.
## - agarre: punto que toca el objeto, en ejes de la palma y largos de palma.
## - orientacion: sustituye a «hacia» con la orientación completa del objeto, en
##   grados de Euler, para piezas que no cuelgan rectas.
## - izquierda: cambios que solo afectan a la mano izquierda.

const TIPOS := {
	# Rodea por el costado una pieza que cabe en la mano.
	&"palma": {
		"hacia": Vector3(0.9, 0, 0.45), "palma": Vector3(0.9, 0, 0.45), "indice": Vector3(0, 1, 0), "agarre": Vector3(0, 0.7, 0.17),
		"abierta": {"Index": [6, 14, 8, 7], "Middle": [8, 16, 9, 1], "Ring": [11, 19, 10, -4], "Pinky": [13, 22, 11, -10],
			"Thumb": [Vector3(0.8, 0.45, 0.4), Vector3(0.6, 0.65, 0.47), Vector3(0.5, 0.75, 0.43)]},
		"cerrada": {"Index": [50, 50, 30, 4], "Middle": [54, 52, 32, 1], "Ring": [56, 54, 32, -2], "Pinky": [58, 54, 32, -6],
			"Thumb": [Vector3(0.45, 0.3, 0.84), Vector3(0.2, 0.35, 0.92), Vector3(0.0, 0.4, 0.92)]},
	},
	# Puño alrededor de un asa vertical.
	&"asa": {
		"hacia": Vector3(1, 0, 0.1), "palma": Vector3(1, 0, 0.1), "indice": Vector3(0, 1, 0), "agarre": Vector3(0, 0.95, 0.19),
		"abierta": {"Index": [14, 26, 14, 4], "Middle": [18, 30, 16, 1], "Ring": [22, 34, 18, -2], "Pinky": [25, 37, 19, -5],
			"Thumb": [Vector3(0.75, 0.42, 0.52), Vector3(0.55, 0.62, 0.58), Vector3(0.4, 0.7, 0.6)]},
		"cerrada": {"Index": [74, 92, 55, 2], "Middle": [78, 94, 58, 0], "Ring": [80, 95, 58, -1], "Pinky": [82, 95, 58, -2],
			"Thumb": [Vector3(0.5, 0.5, 0.71), Vector3(-0.05, 0.75, 0.66), Vector3(-0.45, 0.8, 0.4)]},
	},
	# Cuello grueso y vertical: los dedos lo rodean y el pulgar sube a lo largo.
	&"cuello": {
		"hacia": Vector3(1, 0, 0.1), "palma": Vector3(1, 0, 0.1), "indice": Vector3(0, 1, 0), "agarre": Vector3(0, 0.95, 0.17),
		"abierta": {"Index": [6, 14, 8, 4], "Middle": [8, 16, 9, 1], "Ring": [11, 19, 10, -2], "Pinky": [13, 22, 11, -5],
			"Thumb": [Vector3(0.94, 0.3, 0.12), Vector3(0.93, 0.35, 0.05), Vector3(0.93, 0.35, 0.05)]},
		"cerrada": {"Index": [60, 70, 45, 2], "Middle": [62, 72, 46, 0], "Ring": [64, 73, 46, -1], "Pinky": [66, 74, 46, -2],
			"Thumb": [Vector3(0.75, 0.25, 0.6), Vector3(0.75, 0.5, 0.45), Vector3(0.7, 0.65, 0.3)]},
	},
	# Puño alrededor de una barra tomada desde arriba.
	&"barra": {
		"hacia": Vector3(-1, 0, 0.15), "palma": Vector3(0.8, -0.55, 0.3), "indice": Vector3(-0.42, 0, 0.9), "agarre": Vector3(0, 0.95, 0.05),
		"abierta": {"Index": [14, 26, 14, 4], "Middle": [18, 30, 16, 1], "Ring": [22, 34, 18, -2], "Pinky": [25, 37, 19, -5],
			"Thumb": [Vector3(0.75, 0.5, 0.45), Vector3(0.55, 0.7, 0.45), Vector3(0.4, 0.8, 0.45)]},
		"cerrada": {"Index": [74, 92, 55, 2], "Middle": [78, 94, 58, 0], "Ring": [80, 95, 58, -1], "Pinky": [82, 95, 58, -2],
			"Thumb": [Vector3(0.45, 0.45, 0.77), Vector3(-0.05, 0.65, 0.76), Vector3(-0.4, 0.75, 0.53)]},
	},
	# Dos manos: la derecha arriba y al costado, la izquierda en el lado opuesto.
	&"redondo": {
		"hacia": Vector3(0.85, 0, 0.5), "palma": Vector3(0.6, -0.7, 0.35), "indice": Vector3(0.6, 0.7, 0.35), "agarre": Vector3(0, 0.7, 0.17),
		"abierta": {"Index": [2, 8, 5, 10], "Middle": [3, 9, 6, 2], "Ring": [5, 11, 6, -6], "Pinky": [7, 13, 7, -14],
			"Thumb": [Vector3(0.88, 0.4, 0.25), Vector3(0.75, 0.6, 0.28), Vector3(0.68, 0.68, 0.27)]},
		"cerrada": {"Index": [32, 32, 20, 9], "Middle": [34, 34, 22, 2], "Ring": [36, 36, 22, -5], "Pinky": [38, 36, 22, -12],
			"Thumb": [Vector3(0.65, 0.35, 0.67), Vector3(0.5, 0.45, 0.74), Vector3(0.35, 0.5, 0.79)]},
		"izquierda": {"palma": Vector3(0.85, 0.1, 0.5), "indice": Vector3(0, 1, 0)},
	},
	# Dedos sueltos que apoyan sin apretar.
	&"suave": {
		"hacia": Vector3(0.9, 0, 0.45), "palma": Vector3(0.75, -0.5, 0.42), "indice": Vector3(0.4, 0.85, 0.3), "agarre": Vector3(0, 0.8, 0.17),
		"abierta": {"Index": [5, 12, 7, 8], "Middle": [8, 15, 8, 1], "Ring": [12, 19, 10, -5], "Pinky": [15, 23, 12, -11],
			"Thumb": [Vector3(0.85, 0.42, 0.32), Vector3(0.68, 0.62, 0.38), Vector3(0.58, 0.72, 0.38)]},
		"cerrada": {"Index": [42, 38, 22, 6], "Middle": [46, 42, 24, 1], "Ring": [50, 45, 26, -4], "Pinky": [54, 47, 27, -9],
			"Thumb": [Vector3(0.6, 0.35, 0.72), Vector3(0.4, 0.5, 0.77), Vector3(0.2, 0.6, 0.77)]},
	},
	# Costado de una pieza grande, con el pulgar cerca del borde.
	&"borde": {
		"hacia": Vector3(0.8, 0, 0.6), "palma": Vector3(0.8, 0.1, 0.6), "indice": Vector3(0, 1, 0), "agarre": Vector3(0.1, 0.7, 0.17),
		"abierta": {"Index": [2, 10, 6, 8], "Middle": [4, 12, 7, 1], "Ring": [7, 14, 8, -5], "Pinky": [9, 17, 9, -11],
			"Thumb": [Vector3(0.95, 0.25, 0.1), Vector3(0.9, 0.4, 0.1), Vector3(0.88, 0.45, 0.12)]},
		"cerrada": {"Index": [40, 34, 20, 6], "Middle": [42, 36, 22, 1], "Ring": [44, 38, 22, -4], "Pinky": [46, 38, 22, -9],
			"Thumb": [Vector3(0.8, 0.3, 0.52), Vector3(0.45, 0.35, 0.82), Vector3(0.05, 0.4, 0.92)]},
	},
	# Palma hacia arriba, debajo de la pieza, con el pulgar junto al costado.
	&"bajo": {
		"hacia": Vector3(0.95, 0, 0.3), "palma": Vector3(0.15, 1, 0), "indice": Vector3(-0.5, 0, 0.85), "agarre": Vector3(0, 0.85, 0.17),
		"abierta": {"Index": [4, 10, 6, 7], "Middle": [6, 12, 7, 1], "Ring": [9, 15, 8, -4], "Pinky": [12, 18, 9, -9],
			"Thumb": [Vector3(0.85, 0.35, 0.4), Vector3(0.7, 0.45, 0.55), Vector3(0.6, 0.5, 0.62)]},
		"cerrada": {"Index": [22, 22, 14, 6], "Middle": [24, 24, 15, 1], "Ring": [27, 26, 16, -3], "Pinky": [30, 28, 17, -8],
			"Thumb": [Vector3(0.4, 0.6, 0.7), Vector3(0.1, 0.85, 0.5), Vector3(-0.1, 0.9, 0.4)]},
	},
	# Pieza fina entre los dedos, por debajo, y el pulgar, por encima.
	&"plano": {
		"hacia": Vector3(0.9, 0, 0.45), "palma": Vector3(0.35, 0.93, 0), "indice": Vector3(-0.45, 0, 0.9), "agarre": Vector3(0, 0.95, 0.13),
		"abierta": {"Index": [2, 5, 3, 5], "Middle": [2, 5, 3, 1], "Ring": [3, 6, 3, -3], "Pinky": [4, 8, 4, -7],
			"Thumb": [Vector3(0.65, 0.5, 0.57), Vector3(0.45, 0.65, 0.61), Vector3(0.35, 0.75, 0.56)]},
		"cerrada": {"Index": [24, 24, 14, 4], "Middle": [28, 26, 15, 1], "Ring": [36, 32, 18, -2], "Pinky": [42, 36, 20, -5],
			"Thumb": [Vector3(0.4, 0.65, 0.6), Vector3(0.05, 0.98, -0.1), Vector3(-0.1, 0.85, -0.5)]},
	},
	# Yemas del pulgar y del índice. El anular y el meñique quedan recogidos.
	&"pinza": {
		"hacia": Vector3(0.9, 0, 0.45), "palma": Vector3(0.75, -0.6, 0.25), "indice": Vector3(0.5, 0.75, 0.3), "agarre": Vector3(0.36, 0.9, 0.5),
		"abierta": {"Index": [22, 24, 12, 3], "Middle": [30, 28, 14, 0], "Ring": [46, 44, 22, -2], "Pinky": [54, 48, 24, -4],
			"Thumb": [Vector3(0.6, 0.55, 0.58), Vector3(0.35, 0.75, 0.56), Vector3(0.25, 0.85, 0.47)]},
		"cerrada": {"Index": [52, 48, 30, 1], "Middle": [60, 54, 32, 0], "Ring": [72, 72, 40, -1], "Pinky": [76, 74, 42, -3],
			"Thumb": [Vector3(0.4, 0.5, 0.77), Vector3(0.0, 0.9, 0.43), Vector3(-0.1, 0.98, 0.15)]},
	},
	# Canto vertical de un marco: dedos por detrás y pulgar por delante.
	&"canto": {
		"hacia": Vector3(0.85, 0, 0.5), "palma": Vector3(0.5, 0, -0.85), "indice": Vector3(0, 1, 0), "agarre": Vector3(0, 0.95, 0.21),
		"abierta": {"Index": [2, 5, 3, 5], "Middle": [2, 5, 3, 1], "Ring": [3, 6, 3, -3], "Pinky": [4, 8, 4, -7],
			"Thumb": [Vector3(0.65, 0.5, 0.57), Vector3(0.45, 0.65, 0.61), Vector3(0.35, 0.75, 0.56)]},
		"cerrada": {"Index": [24, 24, 14, 4], "Middle": [26, 25, 15, 1], "Ring": [28, 26, 16, -2], "Pinky": [30, 28, 17, -5],
			"Thumb": [Vector3(0.45, 0.6, 0.66), Vector3(0.05, 0.98, -0.1), Vector3(-0.1, 0.85, -0.5)]},
	},
}

## Ajustes por identificador: nombre base de la escena, u «osito». Pueden cambiar
## cualquier dato del tipo. «contacto» sirve a los objetos sin ContactoMano y
## «contacto_izquierda» activa la segunda mano. Ambos en el espacio del objeto.
## «eje» es el centro de una maceta sin contar el follaje. También activa la
## segunda mano, en el punto simétrico del borde.
const OBJETOS := {
	"osito": {"tipo": &"suave", "agarre": Vector3(0, 0.8, 0.12)},
	"pelota": {"tipo": &"redondo", "contacto_izquierda": Vector3(-0.091, 0.08, 0.157)},
	"triciclo_recuerdo_de_los_hijos": {"tipo": &"barra", "agarre": Vector3(0, 0.8, 0.5)},
	"carrito_juguete_conservado": {"tipo": &"bajo", "contacto": Vector3(0, -0.043, 0.08)},
	"regadera": {"agarre": Vector3(0, 0.95, 0.24)},
	"bandeja_de_sobremesa": {"tipo": &"plano", "contacto": Vector3(0.195, 0, 0.09), "contacto_izquierda": Vector3(-0.195, 0, 0.09), "agarre": Vector3(0, 0.95, 0.29)},
	"libros_de_lectura": {"tipo": &"bajo", "contacto": Vector3(0.11, -0.05, 0.03), "contacto_izquierda": Vector3(-0.11, -0.05, 0.03)},
	"albumes_de_los_hijos": {"tipo": &"bajo", "contacto": Vector3(0.125, -0.0975, 0.03), "contacto_izquierda": Vector3(-0.125, -0.0975, 0.03)},
	"tejido_y_agujas": {"tipo": &"bajo", "contacto": Vector3(0.075, -0.186, 0.04), "contacto_izquierda": Vector3(-0.085, -0.186, 0.04), "agarre": Vector3(0, 0.95, 0.17)},
	"cesta_tejida": {"tipo": &"borde", "contacto": Vector3(0.21, 0.085, 0.07), "contacto_izquierda": Vector3(-0.21, 0.085, 0.07), "hacia": Vector3(1, 0, 0.3), "palma": Vector3(1, 0.1, 0.05)},
	"florero_ceramica_familiar": {"tipo": &"cuello", "contacto": Vector3(0.025, 0.09, 0)},
	"portarretrato_fotografia_familiar": {"tipo": &"canto", "contacto": Vector3(-0.02, 0, 0.14)},
	"carta_abierta": {"tipo": &"plano", "agarre": Vector3(0, 0.95, 0.19)},
	"album_familiar": {"tipo": &"plano", "agarre": Vector3(0, 0.95, 0.36)},
	"cartas_guardadas": {"tipo": &"plano", "agarre": Vector3(0, 0.95, 0.29)},
	"boligrafo_conservado": {"tipo": &"pinza", "orientacion": Vector3(-39, -123, 0)},
	"gafas_de_lectura": {"tipo": &"pinza", "orientacion": Vector3(39, 57, 0)},
	"maceta_fondo_derecho": {"tipo": &"borde", "eje": Vector3(-0.131, 0, 0.066)},
	"maceta_fondo_izquierdo": {"tipo": &"borde", "eje": Vector3(0.132, 0, -0.093)},
	"maceta_jardin_derecha": {"tipo": &"borde", "eje": Vector3(0.123, 0, 0.057)},
	"maceta_jardin_izquierda": {"tipo": &"borde", "eje": Vector3(-0.117, 0, -0.054)},
	"maceta_sala": {"tipo": &"borde", "eje": Vector3(0.081, 0, 0.082)},
	"maceta_terraza_derecha": {"tipo": &"borde", "eje": Vector3(0.009, 0, -0.116)},
	"maceta_terraza_izquierda": {"tipo": &"borde", "eje": Vector3(0.06, 0, 0.084)},
}
