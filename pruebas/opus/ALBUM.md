# Álbum de recuerdos

Pantalla para ver los recuerdos sin recorrer la casa. Se abre con «Álbum de recuerdos», en el inicio y en la pausa. Código en `scripts/album/`: `album.gd` es la pantalla y `retrato_objeto.gd` dibuja los objetos.

Para abrirlo desde otra pantalla: `Album.abrir(nodo)`. Devuelve el álbum, que emite `cerrado` y se libera solo al salir.

## Qué muestra

| Recuerdo | Cuándo aparece | Imagen |
| --- | --- | --- |
| Los ocho cuadros | Siempre | La foto de la familia o, si no hay, la original |
| Objetos | Si tienen texto o voz | Una vista quieta de su modelo |
| Canciones | Si tienen texto o voz | La radio de la casa |

Hoy ningún cuadro tiene una canción asociada. El álbum no inventa esa relación: cada canción es un recuerdo propio.

## Decisiones

- **La voz suena solo al pulsar «Escuchar la voz» o R.** En la casa suena al examinar un cuadro, que es una elección concreta. En el álbum se pasan páginas, y una voz inesperada en cada una podría sobresaltar.
- **Un solo sonido a la vez.** La voz detiene la canción y la canción detiene la voz. Cambiar de página, abrir Configuración o salir detiene ambas. La voz atenúa la música de fondo como siempre; la canción la pausa con un motivo propio, así que la radio queda como estaba.
- **No completa actividades ni cambia el recorrido.** Las actividades invitan a moverse por la casa. Si el álbum contara, «Mirar una fotografía» podría completarse sin haberla recorrido. Para cambiarlo bastaría con llamar a `Objetivos.registrar_evento` desde `album.gd`.
- **Después del último vuelve al primero.** Ningún botón se apaga y «Anterior» y «Siguiente» no cambian de sitio.
- **Los botones actúan al pulsar** y una segunda pulsación en menos de 0,3 s se ignora, por si tiembla la mano. Mantener la flecha no hace correr las fotos.
- **Solo es para mirar.** K abre Configuración encima; al cerrarla, el álbum muestra los cambios.
- **Una foto, voz o canción que no se abre** se explica en una frase y no impide seguir.
- **Memoria.** Solo se conserva la imagen de la página actual, salvo las que la casa ya tenía cargadas.

## Propuesta para Axel

Permitir que la familia elija una canción para cada foto. Haría falta guardar esa relación en las preferencias y un selector en Configuración. No está hecho.
