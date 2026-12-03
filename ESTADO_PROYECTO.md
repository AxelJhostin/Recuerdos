# Estado del proyecto

Última revisión: 2 de diciembre de 2026. Mantén este documento breve y actualízalo cuando cambie el estado funcional o una decisión importante. Las notas siguientes no sustituyen una prueba del juego.

## Lo que existe

- **Confirmado por lectura de configuración y código:** selección entre Abuelita y Abuelito, movimiento y carrera, cámara de seguimiento, interacción para transportar objetos, sentarse e inspeccionar cuadros. Las escenas y scripts correspondientes están identificados en `MAPA_TECNICO.md`.
- **Según el README:** hay 21 acciones por personaje, una selección de objetos transportables y controles para explorar el entorno. El transporte todavía no tiene una animación específica para agarrar.
- **Entorno local:** se comprobó que Godot 4.7.2 portable inicia con `--headless --version`. Esto comprueba el ejecutable, no el juego. La copia clonada obtuvo los archivos Git LFS y terminó con el árbol limpio antes de añadir la documentación de trabajo.
- **Prueba del 2 de diciembre de 2026:** se importó y abrió el proyecto en Godot 4.7.2; ambos personajes pudieron seleccionarse con el ratón y cargaron en la casa. Una prueba interna sin interfaz confirmó desplazamiento, recogida y colocación del osito, sentarse y levantarse, y entrada y salida de inspección para ambos personajes. La prueba invocó algunas funciones directamente, así que no valida todos los controles ni su aspecto visual.

## Pendiente de comprobar o desarrollar

- **Observación del usuario:** al elegir uno de los dos personajes y entrar al juego apareció la Abuelita. No se ha precisado cuál personaje se eligió ni se ha reproducido esa observación; contrastarla con la selección y las condiciones de entrada cuando se trabaje en el problema.
- **Error confirmado:** en la pantalla de selección, pulsar Intro para comenzar provoca `Cannot call method 'set_input_as_handled' on a null value` en `scripts/seleccion_personaje.gd:41`; en el depurador se detiene la ejecución. Usar el botón Comenzar permite entrar. Revisar la transición y el tratamiento del evento.
- Queda pendiente validar manualmente con ambos personajes las teclas de movimiento y carrera, el giro de cámara, los controles de sentarse, transporte e inspección y su presentación visual. En la prueba automatizada las pulsaciones durante la partida no se observaron de forma fiable; la prueba interna no sustituye esa revisión. El Abuelito apareció inicialmente con los brazos extendidos: comprobar si es una pose transitoria o un problema persistente.
- Según el README, la historia, los objetivos, diálogos, integración de la temática del Alzheimer en las mecánicas y evaluación con usuarios siguen en desarrollo. Definir prioridades con el equipo antes de implementarlos.
- Al modificar personajes o escenas, comprobar las rutas de nodos, nombres de animaciones y huesos que usan los scripts. Es un punto de atención identificado por lectura, no un fallo confirmado en ejecución.

## Decisiones de trabajo

- Las skills acordadas y los cuidados de recursos están en `AGENTS.md`. No usar la skill `blender-character-rigging` de `el4cteo/blender-skills` por su comportamiento destructivo documentado allí.
- Graphify 0.9.125 se probó en modo local `--code-only`: no clasificó los `.gd` ni las escenas `.tscn` probadas y no produjo un grafo útil. No se ha evaluado la extracción semántica. Ver `AGENTS.md` antes de reconsiderarlo.
- Las notas son una guía inicial. Comprueba el estado de Git, los archivos pertinentes y el comportamiento real antes de dar por vigente una conclusión.
