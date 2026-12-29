# Contrato del gesto de la puerta

`gesto_puerta.gd` anima torso, mirada, brazo y dedos para abrir y cerrar la puerta del pórtico. No lee teclas, no mueve la hoja, no guarda nada y no toca objetivos. Quien manda sigue siendo `puerta_portico.gd`.

Si `iniciar()` devuelve `false`, la puerta debe moverse exactamente como hoy. El gesto nunca es un requisito para abrir.

## Archivos

| Archivo | Función |
|---|---|
| `scripts/interaccion_puerta/gesto_puerta.gd` | Módulo principal. `SkeletonModifier3D` con las fases, la postura y la elección de la mano |
| `scripts/interaccion_puerta/agarre_pomo.gd` | Geometría: encuentra los pomos, apoya la palma y cierra los dedos hasta tocar |
| `scripts/interaccion_puerta/curva.gd` | Valor suave que puede cambiar de destino a medio camino |
| `recursos/interaccion_puerta/ajustes.gd` | Tiempos, límites y posturas. Es el único sitio que hay que tocar para afinar |
| `pruebas/opus/interaccion_puerta/puerta_de_prueba.gd` | Conexión de ejemplo, probada, incluidos los pasos previos |
| `pruebas/opus/interaccion_puerta/*.gd` | Banco y pruebas |

El módulo reutiliza `pose_transporte.gd::resolver()` sin modificarlo.

## Funciones y señales

```gdscript
configurar(personaje: Node3D, esqueleto: Skeleton3D) -> void
aproximacion(puerta, abriendo, derecha_ocupada := false, izquierda_ocupada := false,
             paso_maximo := 1.3, valido := Callable()) -> Dictionary
iniciar(puerta, abriendo, derecha_ocupada := false, izquierda_ocupada := false) -> bool
esperando_contacto() -> bool
ritmo() -> float
actualizar_progreso(progreso: float, bloqueada: bool) -> void
terminar() -> void
cancelar(inmediato := false) -> void
esta_activo() -> bool

signal contacto_alcanzado   # los dedos ya sujetan el pomo
signal mano_liberada        # exactamente una por cada contacto
signal gesto_finalizado     # pose recuperada, una vez al volver al reposo
```

Se pueden leer `fase`, `lado` (`"Right"` o `"Left"`), `recibiendo` y `motivo`.

`motivo` explica un `false` o un diccionario vacío: `sin_configurar`, `sin_pomo`, `sin_recorrido`, `manos_ocupadas`, `en_movimiento`, `lejos`, `cerca`, `orientacion` o `brazo_obstruido`.

## Orden de llamadas

1. `configurar()` una vez, y otra cada vez que cambie el modelo del personaje. El nodo se añade solo al final del esqueleto.
2. Al pulsar G, fijar primero `sentido`. Después, pedir `aproximacion()` y dar los pasos.
3. Al llegar, cambiar `abierta` y llamar a `iniciar()`.
4. En cada paso de física, no mover la hoja mientras `esperando_contacto()` sea verdadero. Dura unos 0,7 s, como mucho 0,85, y tiene límite propio.
5. Multiplicar `delta` por `ritmo()` al mover la hoja y pasar el avance real con `actualizar_progreso()`.
6. `terminar()` cuando la hoja llega a su destino.

## Los pasos previos son necesarios

El brazo mide unos 40 cm del hombro a la muñeca. Desde el centro del umbral ningún personaje alcanza el pomo, así que sin los pasos casi siempre se obtendrá `lejos`.

`aproximacion()` devuelve `{posicion, giro, lado, recibiendo}` o un diccionario vacío. No mueve a nadie. `giro` es la rotación Y del nodo `personaje`, no del cuerpo.

El módulo conoce la puerta pero no los muebles. `valido` recibe cada posición candidata y debe decir si se puede usar. En `banco_puerta.gd`, `_alcanzable()` comprueba que la cápsula cabe y que el camino recto está libre. Sin esa comprobación puede aconsejar un sitio ocupado: junto al marco y junto a la silla de escribir ocurre.

La búsqueda tarda unos 15 a 26 ms en este equipo. Debe llamarse una vez por pulsación, nunca en cada fotograma.

## Coordenadas

- Entradas y salidas públicas: espacio global, en metros y radianes.
- Interior: «espacio del personaje», con +X a su izquierda, +Y arriba y +Z al frente. No incluye la escala 1,65 del modelo.
- Agarre: guardado en el espacio del cuerpo que gira. Por eso la mano sigue al pomo en cualquier ángulo.

## Cómo identifica los pomos

Busca dentro de la puerta el cuerpo que gira y, en él, las mallas cuyo nombre empieza por `Pomo`. Hay dos: `Pomo de latón` da a la sala y `Pomo de latón_001` al pórtico. Se elige el de la cara donde está el personaje. Centro, eje y radio salen de la malla, no de números fijos. Si cambian esos nombres, el motivo será `sin_pomo` y la puerta funcionará sin gesto.

## Huesos

Usa `mixamorig_` con `Spine`, `Spine1`, `Spine2`, `Neck`, `Head` y, por lado, `Shoulder`, `Arm`, `ForeArm`, `Hand` y los cinco dedos. Los ejes de la palma se calculan con la pose de reposo de cada modelo, igual que se corrigió en la ronda 7 para no confundir palma y dorso. Solo cambia rotaciones: nunca posiciones ni escalas.

## Tres maneras de usar la puerta

- **Empujar**: la mano acompaña hasta que el brazo llega a su límite cómodo, suelta y la hoja termina sola.
- **Tirar** (cerrar desde el lado hacia el que viene la hoja): un tirón corto. `ritmo()` baja hasta 0,08 mientras la mano se aparta. Aquí `ritmo()` es obligatorio: sin él, la hoja atraviesa el brazo.
- **Recibir** (`recibiendo`): la hoja está lejos y viene hacia el personaje. No espera. La mano aguarda donde terminará y la acompaña al cerrar.

## Conexión con `puerta_portico.gd`

```gdscript
const Gesto := preload("res://scripts/interaccion_puerta/gesto_puerta.gd")
var gesto := Gesto.new()

# Al crear al personaje y después de _cambiar_personaje():
gesto.configurar(jugadora.personaje, jugadora.agarre_mano.get_parent())

# Al terminar los pasos, o en el acto si aproximacion() no dio sitio:
abierta = not abierta
gesto.iniciar(self, abierta, derecha_ocupada, izquierda_ocupada)

func _physics_process(delta: float) -> void:
	if gesto.esperando_contacto():
		return
	var antes := progreso
	_mover_hoja(delta * gesto.ritmo())   # el cuerpo actual de _physics_process
	var destino := 1.0 if abierta else 0.0
	var bloqueada := progreso == antes and progreso != destino
	gesto.actualizar_progreso(progreso, bloqueada)
	if progreso == destino and antes != destino:
		gesto.terminar()
```

`_mover_hoja()` es un nombre propuesto para el código actual, que tiene dos `return` y por eso debe quedar en su propia función. Los pasos caminando están completos en `puerta_de_prueba.gd`: `pulsar_acercando()`, `soltar_pasos()` y `_dar_pasos()`.

## Manos ocupadas

Con un objeto en la derecha, `iniciar(self, abierta, true, false)`: usa la izquierda y la derecha conserva su postura exacta. Con un objeto a dos manos, `true, true`: devuelve `false` con `manos_ocupadas` y la puerta se mueve sin gesto. El módulo nunca suelta, oculta ni duplica objetos.

## Cancelar

- `cancelar()`: suelta y retira la mano con suavidad desde cualquier fase. La puerta sigue su recorrido.
- `cancelar(true)`: recupera la pose en el acto. Para cambiar de personaje, restaurar la partida o salir al menú.
- Si el personaje se aleja, la mano suelta sola. Si se elimina la puerta o el personaje, el gesto se recoge sin errores.
- G repetida: invierte la hoja sin soltar si la mano ya sujeta, o adapta el gesto en curso.
- En pausa se detiene con el árbol y continúa donde estaba.

## Pruebas

En una copia temporal del proyecto cuyo `config/name` contenga `RecuerdosPruebasOpus`. `ejecutar.gd` se niega a usar otro perfil.

```bash
Godot --headless --fixed-fps 60 --path <copia> --script res://pruebas/opus/ejecutar.gd -- interaccion_puerta/<prueba> <Abuelita|Abuelito>
```

| Prueba | Qué mide | Por personaje |
|---|---|---|
| `contrato` | Señales, motivos, esqueletos incompletos | 19 |
| `contacto` (`Right` o `Left`) | Palma y dedos con la piel real | 4 + 4 |
| `ciclos` | 30 aperturas y 30 cierres seguidos | 8 |
| `casos` (`llegadas`, `interrupciones`, `cargas`) | 288 posiciones, cancelar, pausa, obstáculos, restaurar, menú, objetos | 37 |
| `nivel` | Casa real con muebles: sitio libre, brazo y mano contra paredes y hoja | 9 |
| `pasos` | Casa real: G, caminar, gesto y puerta | 5 |
| `galeria` (carpeta, caso, `banco` o `casa`, mano) | Láminas. Necesita ventana | — |

## Resultados

172 comprobaciones correctas y ningún fallo.

| Medida | Abuelita | Abuelito |
|---|---|---|
| Gestos completos seguidos | 60 de 60 | 60 de 60 |
| Error de la palma al seguir el pomo | 0,00 mm | 0,01 mm |
| Piel hundida en el pomo, máximo | 3,4 mm | 4,5 mm |
| Dedos a menos de 4 mm del pomo | al menos 4 de 5 | al menos 4 de 5 |
| Brazo en paredes o muebles | 0 mm | 0 mm |
| Mano o brazo en la hoja, casa real | 0 mm | 7 mm |
| Diferencia con la pose de reposo al acabar | 0 | 0 |
| Duración del gesto | 1,7 a 2,0 s | 1,7 a 2,0 s |
| Con los pasos previos, hasta | 3,0 s | 2,9 s |

No quedan nodos, objetos ni recursos acumulados, y los huesos no se estiran ni cambian de escala.

## Limitaciones

- Al cerrar desde la sala hay sitios sin gesto: la hoja abierta corta el camino recto. En la casa real, 4 de las 9 salidas probadas no tienen animación. En 3 la puerta cierra igual y en 1 la detiene el cuerpo, como ya ocurría.
- Al tirar de la hoja el acompañamiento es corto, de unos 2 a 6 cm. Más largo metería la hoja en el brazo.
- Al recibir la hoja, la mano la toca al final y no la acompaña.
- El tiempo de retirada es 0,52 s, más que los 0,25 a 0,40 de referencia. Más rápido se veía brusco. Con recorridos largos llega a 0,7 s.
- Los pies no se ajustan al suelo ni dan pasos durante el gesto.
- Las mediciones anteriores corresponden al banco de prueba aislado. La integración en `puerta_portico.gd` se comprueba con el osito y la bandeja en `pruebas/codex/puerta_agarre.gd`. Falta revisar cada carga junto al marco.
