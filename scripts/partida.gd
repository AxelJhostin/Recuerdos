extends Node
## Autoload «Partida». Guarda el personaje elegido en la pantalla de selección
## y describe los modelos y animaciones de cada personaje jugable.

const PERSONAJES := {
	"Abuelita": {
		"modelo": "res://modelos/personajes/abuelita/Abuelitaclase.glb",
		"descripcion": "Teje, guarda las cartas y recuerda cada fotografía.",
		"animaciones": {
			"pose_transporte": ["Armature|agree_001", "Armature|agree"],
			"correr": ["Armature|run", "Armature|run_001"],
			"caminar": ["Armature|walk_001", "Armature|walk"],
			"reposo": ["Armature|agree_001", "Armature|agree"],
			"saludo": ["Armature|greet_02_001", "Armature|greet_02"],
			"sentarse": ["Armature|sit_001", "Armature|sit"],
		},
		# La animación de sentarse de la Abuelita ya baja la cadera.
		"descenso_sentado": 0.0,
	},
	"Abuelito": {
		"modelo": "res://modelos/personajes/abuelito/Abuelito.glb",
		"descripcion": "Cuida el patio, la bicicleta y los juguetes de los hijos.",
		"animaciones": {
			"pose_transporte": ["Armature|agree_001", "Armature|agree"],
			"correr": ["Armature|run", "Armature|run_001"],
			"caminar": ["Armature|walk", "Armature|walk_001"],
			"reposo": ["Armature|wait", "Armature|agree"],
			"saludo": ["Armature|greet_04", "Armature|greet_02"],
			"sentarse": ["Armature|sit", "Armature|sit_001"],
		},
		# Las acciones del Abuelito conservan la cadera a la altura de pie
		# (0,52 en el GLB frente a 0,35 sentada). Se baja el modelo
		# (0,52 - 0,35) × escala 1,65 ≈ 0,28 m mientras está sentado.
		"descenso_sentado": 0.28,
	},
}

var personaje: String = "Abuelita"

func datos(nombre: String = personaje) -> Dictionary:
	return PERSONAJES.get(nombre, PERSONAJES["Abuelita"])

## Devuelve el nombre real de la animación «clave» en el reproductor dado.
## Prueba primero los nombres conocidos y luego busca por coincidencia parcial.
func animacion(reproductor: AnimationPlayer, clave: String, nombre: String = personaje) -> StringName:
	var candidatos: Array = datos(nombre)["animaciones"].get(clave, [])
	for candidato in candidatos:
		if reproductor.has_animation(candidato):
			return StringName(candidato)
	var base := clave
	if not candidatos.is_empty():
		base = String(candidatos[0]).get_slice("|", 1).trim_suffix("_001")
	for existente in reproductor.get_animation_list():
		if base in String(existente):
			return existente
	return &""
