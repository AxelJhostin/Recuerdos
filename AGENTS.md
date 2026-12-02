# Guía para trabajar en Recuerdos

Recuerdos es un prototipo 3D hecho con Godot y GDScript. Los personajes y el escenario también tienen fuentes editables en Blender. Lee el README antes de hacer cambios y adapta el trabajo al estado actual del proyecto.

Para orientarte, consulta `MAPA_TECNICO.md` y `ESTADO_PROYECTO.md`, comprueba el estado de Git y lee los archivos relacionados con la tarea. El mapa y el estado son guías, no sustitutos del código o las pruebas. Actualízalos cuando cambien la estructura, las decisiones importantes o el estado funcional; evita añadir registros de cambios rutinarios.

## Skills acordadas

Cuando estén disponibles y sean pertinentes para la tarea, consulta las instrucciones de la skill correspondiente antes de trabajar:

- `godot-gdscript-patterns`: arquitectura, scripts, señales y estado del juego.
- `godot-physics`: colisiones, detección de objetos y físicas.
- `godot-gdscript-headless-testing`: comprobaciones de Godot desde la terminal.
- `godot-animation`: animaciones y transiciones en Godot.
- `godot-3d-essentials`: escenas 3D, cámaras, luces y materiales.
- `blender-modeling`: modelado de personajes, objetos y escenarios.
- `blender-animation`: animación en Blender.
- `blender-export`: exportación de recursos desde Blender.

Estas skills se instalaron en el entorno del usuario y no forman parte del repositorio. Si alguna no está disponible, indícalo cuando sea relevante y continúa con las herramientas y la documentación disponibles; no supongas que todos los colaboradores la tienen instalada. Revisa las dependencias y requisitos de la skill antes de usar sus flujos o scripts.

No uses ni reinstales `blender-character-rigging` de `el4cteo/blender-skills`: su script de vinculación elimina modificadores de armature existentes sin advertirlo claramente. Para tareas de rigging, trabaja con las herramientas y documentación disponibles, revisando los cambios antes de guardarlos.

## Índice del proyecto

Graphify 0.9.125 se probó localmente en modo `--code-only` el 2 de diciembre de 2026. No clasificó los scripts `.gd` ni las escenas `.tscn` y no generó un grafo útil para ellos. No dependas de Graphify para localizar relaciones del proyecto Godot sin comprobar antes que la versión usada las reconoce. Consulta los scripts y escenas directamente; `graphify-out/` está excluido de Git.

## Cuidados del proyecto

- El proyecto utiliza Git LFS para los archivos grandes. Comprueba que los modelos y texturas necesarios estén descargados antes de trabajar con ellos.
- Conserva las referencias de Godot y sus archivos `.uid`, `.import` y `.gitattributes`. Evita cambios innecesarios en escenas y recursos compartidos.
- Los archivos `.blend` y `.glb` son binarios y no se fusionan como texto. Trabaja sobre las copias versionadas, conserva el trabajo existente y coordina los cambios en archivos compartidos.
- Antes de modificar esqueletos, pesos o animaciones existentes, inspecciona el recurso y trabaja con una copia o con una recuperación verificable. No sobrescribas fuentes originales sin comprobar el resultado.
- Verifica los cambios con las comprobaciones apropiadas y, cuando afecten escenas o comportamiento visual, compruébalos en Godot o Blender cuando sea posible. Indica cualquier limitación de la verificación.
