extends Resource
## Una actividad sugerida. Los textos se cambian en recursos/actividades/*.tres.
## El estado no se guarda aquí: lo lleva Objetivos.

## Identificador estable. Aparece en el progreso guardado: no cambiarlo.
@export var id: StringName
@export var orden := 0
@export var nombre := ""
@export var descripcion := ""
## Posición en interfaz/objetivos.svg.
@export var pictograma := 0
@export var se_puede_omitir := true

@export_group("Acompañamiento")
## Nivel 1. Es lo que se ve sin pedir ayuda.
@export var invitacion := ""
## Nivel 2: dónde está.
@export var lugar := ""
## Nivel 3: qué tecla usar.
@export var accion := ""
## Sustituye a la invitación al acercarse (evento objeto_cercano).
@export var al_acercarse := ""
@export var reconocimiento := ""

@export_group("Condición")
## Cualquiera de estos eventos la completa.
@export var eventos: Array[StringName] = []
## Identificadores aceptados. Vacío acepta cualquiera.
@export var objetivos: Array[StringName] = []
## Identificadores que activan «al_acercarse».
@export var cercanos: Array[StringName] = []
## Solo se propone si algún cuadro tiene voz o texto.
@export var necesita_recuerdos := false

func acepta(evento: StringName, objetivo: StringName) -> bool:
	return evento in eventos and (objetivos.is_empty() or objetivo in objetivos)

func mensaje(nivel: int) -> String:
	return [invitacion, lugar, accion][clampi(nivel, 1, 3) - 1]
