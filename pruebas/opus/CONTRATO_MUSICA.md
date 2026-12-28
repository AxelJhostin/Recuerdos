# Contrato de la música familiar

Versión 1. Lo mantiene Opus 5.3.

## 1. Lo que conecta Codex

**No hace falta ningún cambio en archivos de Codex.** La rama funciona integrada tal cual, sin entradas nuevas en `project.godot`. Solo hay que respetar esto:

| Punto | Detalle |
| --- | --- |
| Teclas | Junto a la radio, `1` y `2` (también del teclado numérico) cambian de canción y `R` repite el recuerdo. Lejos de ella no hacen nada. No asignes 1 ni 2 a otra acción que pueda usarse junto a la radio |
| E | Llama a `radio.usar()`, como antes. Ahora solo enciende y apaga; antes también pasaba de canción |
| Objetivo de E | El panel lee `objetivo_visible` de la escena actual para saber si la radio es el objetivo. Si cambia de nombre, los mandos dejan de aparecer, pero E sigue funcionando |
| Lectura | Lee `inspeccion.lectura` para no mostrar dos textos a la vez |
| Continuar partida | La radio empieza apagada. Si se quiere guardar encendida, bastaría con guardar `radio.actual >= 0` y llamar a `radio.usar()` al restaurar |
| Bus | La radio suena por el bus nuevo `Radio`, creado al arrancar. `Musica`, `Efectos` y `Voz` conservan su nombre |

Prueba: `ejecutar.gd -- musica radio`, `ejecutar.gd -- musica recuerdos` y `recorrido_real.gd` con ambos personajes.

## 2. Qué suena en la radio

1. Si la familia agregó canciones en Configuración → Radio, **solo esas**, en su orden.
2. Si no, las del juego: las de «Canciones» en el Inspector y las de `audio/radio/`.
3. Si tampoco hay, la música de la casa (`audio/musica_fondo.mp3`).

- Una canción que no se abre se salta. Si no se abre ninguna, suenan las del juego. La búsqueda da una sola vuelta.
- Al terminar la última vuelve a la primera. Al encender, sigue por la última que sonó en esa visita.
- La canción de fondo personal (Configuración → Sonido) es otra función y no cambia. El fondo se detiene mientras suena la radio.
- `radio_encendida` y `radio_apagada` se emiten solo al encender y apagar, nunca al cambiar de canción.

## 3. Recuerdos de una canción

- El texto y la voz son opcionales. Se guardan con el identificador de la canción, igual que los de los cuadros, y usan el mismo editor y la misma protección al cerrar.
- **Regla de repetición:** se presentan la primera vez que la canción empieza con el personaje a menos de 6 m, una vez por visita a la casa. La voz empieza a los 2 s, para reconocer antes la música. `R` la repite.
- Nunca suenan dos voces: la de un cuadro u objeto detiene la de la canción, y esta no empieza si hay otra sonando.
- **Escuchar una canción con voz o texto cuenta para `escuchar_recuerdo`**, porque es un recuerdo familiar. Usa los mismos eventos, con el identificador de la canción en `cuadro_id`.

## 4. Mezcla

- «Radio» tiene volumen propio. La primera vez hereda el de «Radio y efectos», así que nada cambia de golpe. Ese deslizador se llama ahora «Efectos y ambiente».
- Con una voz, la radio baja 24 dB y después se recupera.
- El alcance del altavoz pasó de 16 a 30 m. Pico medido con un tono, según la distancia de la cámara:

| Distancia | 16 m (antes) | 30 m (ahora) |
| --- | --- | --- |
| 3,5 m | −17,1 dB | −17,1 dB |
| 6,7 m | −23,4 dB | −21,4 dB |
| 9,4 m | −29,3 dB | −24,7 dB |
| 12,2 m (fondo del patio) | −35,6 dB | −28,2 dB |

## 5. Archivos

- `user://canciones/<id>.<mp3|ogg|wav>`: copias. Los originales no se tocan.
- `user://biblioteca_musical.cfg`, con `.copia` y `.respaldo`: nombres y orden. Si se dañan los dos primeros, la lista se reconstruye con las copias, pero se pierden los nombres y el orden.
- Límites: 100 MB por canción y 1 s como mínimo. Solo se carga la que suena; un WAV de 25 MB tardó 116 ms en abrirse y ocupó 25 MB de memoria.
- Quitar y «Usar las del juego» piden confirmación y se pueden deshacer hasta cerrar Configuración. Entonces se borran la copia, el texto y la voz.
- Una nueva partida no toca la biblioteca.
