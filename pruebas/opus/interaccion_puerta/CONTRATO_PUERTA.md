# Contrato del gesto de la puerta

Primera versión funcional. `scripts/interaccion_puerta/gesto_puerta.gd` es un `SkeletonModifier3D` que anima torso, cabeza, brazo y dedos. No lee teclas, no mueve la hoja y no guarda nada.

```gdscript
const Gesto := preload("res://scripts/interaccion_puerta/gesto_puerta.gd")
var gesto := Gesto.new()
gesto.configurar(personaje, esqueleto)   # se añade solo al esqueleto

gesto.iniciar(puerta, abriendo, derecha_ocupada, izquierda_ocupada) -> bool
gesto.esperando_contacto() -> bool       # la hoja no debe avanzar mientras sea true
gesto.ritmo() -> float                   # velocidad aconsejada de la hoja; 1.0 sin gesto
gesto.actualizar_progreso(progreso, bloqueada)
gesto.terminar()
gesto.cancelar(inmediato := false)
gesto.esta_activo() -> bool
gesto.aproximacion(puerta, abriendo, derecha_ocupada, izquierda_ocupada) -> Dictionary
gesto.motivo                             # por qué iniciar() devolvió false
```

Si `iniciar()` devuelve `false`, la puerta debe moverse como siempre. La conexión completa está en `puerta_de_prueba.gd`.
