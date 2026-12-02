# Estado del proyecto

Última revisión: 2 de diciembre de 2026. Mantén este documento breve y actualízalo cuando cambie el estado funcional o una decisión importante. Las notas siguientes no sustituyen una prueba del juego.

## Lo que existe

- **Confirmado por lectura de configuración y código:** selección entre Abuelita y Abuelito, movimiento y carrera, cámara de seguimiento, interacción para transportar objetos, sentarse e inspeccionar cuadros. Las escenas y scripts correspondientes están identificados en `MAPA_TECNICO.md`.
- **Según el README:** hay 21 acciones por personaje, una selección de objetos transportables y controles para explorar el entorno. El transporte todavía no tiene una animación específica para agarrar.
- **Entorno local:** se comprobó que Godot 4.7.2 portable inicia con `--headless --version`. Esto comprueba el ejecutable, no el juego. La copia clonada obtuvo los archivos Git LFS y terminó con el árbol limpio antes de añadir la documentación de trabajo.

## Pendiente de comprobar o desarrollar

- Ejecutar el proyecto en Godot y probar con ambos personajes: selección, movimiento, cámara, sentarse y levantarse, transporte y colocación de objetos, e inspección de cuadros. Registrar errores observados y pasos para reproducirlos.
- Según el README, la historia, los objetivos, diálogos, integración de la temática del Alzheimer en las mecánicas y evaluación con usuarios siguen en desarrollo. Definir prioridades con el equipo antes de implementarlos.
- Al modificar personajes o escenas, comprobar las rutas de nodos, nombres de animaciones y huesos que usan los scripts. Es un punto de atención identificado por lectura, no un fallo confirmado en ejecución.

## Decisiones de trabajo

- Las skills acordadas y los cuidados de recursos están en `AGENTS.md`. No usar la skill `blender-character-rigging` de `el4cteo/blender-skills` por su comportamiento destructivo documentado allí.
- Graphify 0.9.125 se probó en modo local `--code-only`: no clasificó los `.gd` ni las escenas `.tscn` probadas y no produjo un grafo útil. No se ha evaluado la extracción semántica. Ver `AGENTS.md` antes de reconsiderarlo.
- Las notas son una guía inicial. Comprueba el estado de Git, los archivos pertinentes y el comportamiento real antes de dar por vigente una conclusión.
