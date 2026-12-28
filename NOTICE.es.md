# Aviso

*(English: [NOTICE.md](NOTICE.md))*

## Sin afiliación

Proyecto de aficionados, no oficial y sin ánimo de lucro. **No está afiliado, respaldado ni relacionado con** Nintendo, Microsoft ni los
autores de los proyectos en los que se apoya. *Super Mario World*, *Mario*, *Super Nintendo*, *Xbox* y los demás nombres y marcas son de
sus respectivos dueños. Aquí no se vende nada.

## Lo que este repositorio no distribuye

Ni ROM. Ni el juego. Ni programa ni paquete compilados. Ni partidas guardadas. Ni imágenes para el paquete: las que se usan en las
consolas llevan arte que no es nuestro. Ni certificado de firma, ni la huella de ninguno. El `.gitignore` lo bloquea todo por extensión.

⚠ El juego para el que es esta receta sí lleva dibujos y música que son de Nintendo, o que vienen de otros juegos suyos. Su licencia, la
ISC, es de sus autores y vale para lo que han hecho ellos; eso no lo puede cubrir. Por eso aquí no hay nada de él: los guiones descargan el
juego, y los demás proyectos, de donde los publican sus autores, en tu PC, cuando los ejecutas. La ROM es tuya, y nunca pasa por aquí.

## Lo que sí contiene del trabajo de otras personas

| | Líneas | Qué es | Licencia |
|---|---|---|---|
| `patches/01-xbox-support.patch` | 5665 añadidas y 145 quitadas, en 45 archivos, y las 1357 de alrededor | El soporte de Xbox de [sjb9999/xbox-engine-test](https://github.com/sjb9999/xbox-engine-test), que parte de [a-zhirnov/godot-xbox](https://github.com/a-zhirnov/godot-xbox). Las de alrededor son de Godot. Nuestro solo es haberlo pasado de Godot 4.7.1 a 4.7.2 y dejar fuera lo que esta compilación no usa | MIT |
| `patches/02-smw-remastered.patch` | 13 quitadas, y 455 alrededor de las nuestras, en 10 archivos | De ese soporte y de Godot. Las 1008 que añade son nuestras | MIT |
| `patches/03-game.patch` | 2 quitadas, y 36 alrededor de las nuestras, en 4 archivos | Código y ajustes del juego: [Boswer811/Super-Mario-World-Remastered-Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus), que sale de [JHDev2006/Super-Mario-World-Remastered-Public](https://github.com/JHDev2006/Super-Mario-World-Remastered-Public). Las 12 que añade son nuestras | ISC |
| `patches/LICENSE-Godot.txt` y `patches/LICENSE-game.txt` | 20 y 7 | Las licencias de todo lo de arriba, que van a donde vayan esos parches | — |

Lo demás es nuestro: `src/`, los guiones, el manifiesto y la documentación. `src/Xbox.gd` llama a partes del juego por su nombre.

## El paquete que compilas es tuyo, y solo tuyo

Lleva dentro el juego entero, con sus dibujos y su música de Nintendo, y piezas de muchas otras personas, cada una con su licencia. No se
lo pases a nadie.

## Retirada

Escribe a **jajdpmail@gmail.com** y se retira. Sin discusión y sin demora.
