# Cómo funciona

*(English: [HOW-IT-WORKS.md](HOW-IT-WORKS.md))*

## El camino, guion por guion

| Guion | Qué hace |
|---|---|
| `preparar.ps1` | Trae el motor y el código del juego, cada uno en un commit, les pone los tres parches y nuestros archivos, y baja el editor de Godot, Mesa, las cabeceras de Microsoft para Direct3D 12 y SCons |
| `compilar.ps1` | Compila el motor para la consola con Visual C++: Godot sin su editor, que ejecuta el juego cuyos datos encuentra a su lado |
| `juntar.ps1` | Hace que el editor de Godot prepare los dibujos y los sonidos y meta el juego entero en un archivo, `game.pck`, sin abrir su ventana |
| `empaquetar.ps1` | Junta el motor y ese archivo, con el nombre de tu certificado y la versión en el manifiesto; dibuja las imágenes que falten (`imagenes.ps1`), y empaqueta y firma |

Lo que comparten está en `comun.ps1`: dónde va cada cosa, cómo se encuentran Visual Studio y Python, y cómo deja cada paso su registro.

## Dos piezas: el motor y el juego

**El motor**, `game.exe`, es Godot 4.7.2 tal como se publica, con dos parches:

- `patches/01-xbox-support.patch` le da la ventana de la consola, Direct3D 12 como ella lo quiere, el sonido con XAudio2, el mando a
  través de `Windows.Gaming.Input` y una vigilancia de la gráfica. Es trabajo de otras personas, y se hizo para Godot 4.7.1.
- `patches/02-smw-remastered.patch`, con `src/pipeline_recipes.cpp` y `.h`, es nuestro: casi todo lo que viene debajo.

**El juego**, `game.pck`, es el código que publica su autor, con dos cosas nuestras:

- `patches/03-game.patch`, doce renglones: el renderizador, una pantalla negra mientras se abre, tres opciones que en una consola no tienen
  sentido y se quitan, y una pregunta al empezar: ¿hay adónde volver?
- `src/Xbox.gd`, una parte que está siempre cargada, como otras que ya tiene el juego: el contador de fotogramas, dibujar solo lo que se
  ve, y volver a donde estabas.

Está escrito en GDScript, que Godot lee sobre la marcha: no hay nada que compilar mientras funciona, que es lo que la consola prohíbe. Y todo
lo que es solo para la consola pregunta antes si está en una (`OS.has_feature("xbox")`). En un PC, `Xbox.gd` no hace nada, salvo que el juego
se abra con `-- --como-en-xbox`, que es como se probó allí.

## La textura que tira la gráfica

La primera vez, el juego se cerró un segundo después de abrirlo: `DXGI_ERROR_DRIVER_INTERNAL_ERROR`, `0x887a0020`.

Godot guarda cada curva —las que dicen cómo encoge o se apaga una partícula— en una textura con tres números por punto, el formato
`R32G32B32_FLOAT`. Antes pregunta si la consola lo admite; la consola dice que sí, y pierde la gráfica cuando se usa. Hay curvas en 46 de los
archivos de este juego.

Godot ya tiene otro camino, para las gráficas que dicen que no: lo mismo con un cuarto número, que sí funciona. Así que ahora el motor dice
que no a ese formato por su cuenta, en `rendering_device_driver_d3d12.cpp`. **No es cosa de este juego: le pasa a cualquiera que tenga una
curva.**

## Dibujar solo lo que se ve

Cada bloque y cada moneda es una pieza aparte, con su animación, y el motor las recorre todas en cada imagen, estén o no en pantalla. Star
Road 1 tiene 2349. En una Series S, eso son 56 FPS.

En la consola, en cualquier nivel con más de 150, `Xbox.gd` las reparte en cuadros de 64 puntos y solo enseña las que rodean a lo que se ve en
pantalla. Las demás siguen ahí, y Mario se puede subir a ellas: solo que no se dibujan. Con eso, Star Road 1 va a 60 FPS en las dos
consolas.

## Los créditos

El juego lee su texto de `credits.txt` cuando empiezan. Godot deja fuera de un juego los archivos de texto si no se le dice otra cosa, y las
versiones publicadas no lo llevan: se cierran en ese punto. Aquí lo pide `src/export_presets.cfg`.

## Los sombreadores, hechos otra vez en cada arranque

Godot cuenta con que el controlador gráfico guarde los sombreadores que compila, como hace en un PC. **El de la Xbox no guarda nada.** Cada
arranque los compilaba otra vez, según hacían falta, y el juego se paraba hasta 0,8 segundos la primera vez que salía cada cosa. El motor
tampoco los puede guardar por su cuenta: pedirle al controlador lo que ha compilado pierde la gráfica (`0x887a0005`).

Lo que se guarda, entonces, no es el resultado sino de qué está hecho cada uno: su código, su firma y su descripción. Son las **recetas**,
`LocalState\recipes\recipes.bin` (`src/pipeline_recipes.cpp`). En cada arranque, un hilo de poca prioridad las compila en segundo plano, y
el juego se los encuentra hechos cuando los pide:

- Primero van los que ya ha usado mientras se jugaba. Son 90, y están listos unos 8 segundos después de abrir el juego, con el título en
  pantalla.
- Si el juego necesita uno que está a medias, el hilo sube de prioridad.
- Es un solo hilo a propósito. Con tres terminaban unos 3 segundos antes, pero el motor esperaba más por los que necesita para empezar, y
  el juego tardaba hasta 3,5 segundos más en abrirse.
- Son de una versión del paquete. Con otra empiezan de cero, y se guardan otra vez según se juega.
- El archivo solo crece. Si la consola se apaga a mitad de una escritura, se corta por la última receta entera; y si dos arranques seguidos
  no llegan hasta el final, empiezan de cero.

Lo más que se pasa sin una imagen nueva, en milisegundos. A 60 FPS, cada una dura 17:

| | Series S, sin ellas | Series S, con ellas | Series X, sin ellas | Series X, con ellas |
|---|---|---|---|---|
| La introducción | 223 | 53 | 214 | 49 |
| Al entrar en el primer dirigible | 797 | 55 | 759 | 53 |
| Jugando en él (`air_ship_factory`) | 417 | 27 | 389 | 27 |
| Su jefe (`airship_boom_boom_3`) | 248 | 19 | 232 | 19 |

**Si vas a instalar una versión nueva**, puedes ahorrarte su primera vez: con el juego cerrado, baja ese archivo con el portal, déjalo como
`package\recipes.bin`, y `empaquetar.ps1` lo mete en el paquete. ⚠ Lleva dentro código compilado del juego, y por eso Git no lo mira: es para
ti.

## Un sombreador que tumba al compilador de la consola

El compilador de sombreadores de la Xbox, `newbe_xs.dll`, se cae con cierto orden de lecturas: cuando, en un sombreador que pinta, **la
primera lectura de las constantes del dibujo está dentro de un `if` y hay otra después, fuera**. En los rectángulos bastaba con usar
`TEXTURE_PIXEL_SIZE`, y este juego lo hace en el título, en **OPTIONS** y en sus fondos, entre otros sitios.

El arreglo está en el motor, en `canvas.glsl`: se leen todas cuando empieza `main()`. Si rechazara algún otro, el juego no se cerraría: faltaría
lo que dibuja ese sombreador, y su texto estaría en `LocalState\sombreadores-rechazados`. Para probar uno, ponlo como `.gdshader` en
`LocalState\sombreadores-a-probar`: el motor lo dibuja al arrancar, de cada una de las formas en que Godot dibuja en 2D, y su registro dice
cuáles se rechazaron.

## Cuando la consola le quita la gráfica

De vez en cuando, si el juego se abre cuando se acaba de cerrar otro ejemplar suyo —al volver de la pantalla de inicio, o al actualizarlo—, la
consola le quita la gráfica unos 5 segundos después. Unas veces deja de avanzar sin más; otras, el controlador la da por perdida
(`0x887a0005` o `0x887a0007`). No se sabe la causa, y no es de este juego: se midió con otros, en las mismas dos consolas. **Con este no se
ha visto**: ni una vez en 125 aperturas en una Series S y 121 en una Series X, contando las que vuelven de la pantalla de inicio.

**Qué hace el juego.** Un hilo lo vigila. Si la gráfica se da por perdida, lo sabe al momento; si no avanza nada, en 12 segundos. Entonces se
abre otra vez solo, esperando 4 segundos antes de tocarla, y vuelve a donde estabas. Si pasara dos veces seguidas se cerraría, para no
quedarse dando vueltas.

**Qué lo hace más raro.** No empezar una imagen hasta que la consola ha enseñado la anterior. Es también lo que hace que el mando responda
antes, como cuenta el apartado siguiente.

## Una imagen esperando, y ninguna más

La consola toma una imagen cada vez que cambia la pantalla, y avisa cuando lo hace. El motor espera ese aviso antes de empezar la siguiente,
para que nunca haya más de una esperando: desde que se lee el mando hasta que se ve en la pantalla pasan 33 milisegundos, dos cambios de la
pantalla.

**En la 1.0.0, si el aviso tardaba más de 100 milisegundos, la imagen siguiente se entregaba sin él.** El aviso llegaba después, y sobraba:
desde entonces esperaban dos imágenes en vez de una, y todo se veía 17 milisegundos más tarde, hasta que se cerraba el juego. Pasaba sobre
todo al volver de la pantalla de inicio, y se iba sumando.

**Ahora una imagen no se dibuja sin su aviso.** Si en un segundo entero no llega ninguno, se entrega una de todos modos, por si el aviso se
ha perdido. Y si durante veinte imágenes seguidas sigue habiendo una de más, el motor gasta el aviso que sobra, y la cola vuelve a ser de
una.

Medido el 2027-01-01. Lo que añaden el mando y el televisor no está contado:

| Desde que se lee el mando hasta que se ve | Series S | Series X |
|---|---|---|
| Recién abierto | 33 ms | 33 ms |
| La 1.0.0, después de salir a la pantalla de inicio y volver seis veces | 50 ms | 33 ms |
| La 1.0.1, después de lo mismo | 33 ms | 33 ms |

## Volver a donde estabas

Salir a la pantalla de inicio no siempre termina el juego. Si vuelves a él por la guía —el botón **Xbox**, bajar hasta el juego y **A**—,
sigue donde estaba. Pero si lo abres otra vez desde Dev Home, o abres otro juego entre medias, la consola lo termina, sin avisarle a tiempo
de guardar, y el juego solo guarda en el mapa. Así que `Xbox.gd` apunta por dónde vas, una vez por segundo y también cuando el juego pierde
la pantalla:

1. El nivel, el último suelo firme que pisó el primer jugador, las monedas, las vidas, el tiempo, los puntos, lo que lleva puesto cada uno,
   sus Yoshis, cuántos jugadores hay y qué mando tiene cada uno.
2. Va a `xbox\seguir-0.dat` y `xbox\seguir-1.dat`, por turnos y cada uno con su suma de comprobación, para que siempre haya uno entero.
   **Tus partidas no se escriben.**
3. Al abrirlo otra vez, el juego carga ese nivel, lo deja todo en su sitio y se pone en pausa. Tú decides cuándo seguir.

**Lo que no recuperas** es el resto del nivel: los enemigos y los bloques están como cuando empieza.

**Al principio del nivel**, y no al sitio, en los que avanzan solos, en algunas peleas con jefes, y si todavía no habías pisado suelo
firme.

**Cuándo no vuelve.** Si saliste desde el título, desde **ONLINE** o desde un nivel hecho por ti; si tienes **B** apretado mientras se abre; o
si el juego se ha cerrado dos veces seguidas al intentarlo.

## Teclado, mando, contador y renderizador

- **El teclado.** Nadie rellenaba la tabla de teclas de Godot (`KeyMappingWindows::initialize()`), y sin ella no se conoce ninguna. Ahora las
  de un teclado USB llegan al juego, y en un campo de texto **A** saca el teclado de la propia consola y **B** sale de él.
- **El contador de fotogramas** enseña las imágenes por segundo y la velocidad del juego. **R3** lo quita y lo pone.
- **El renderizador** es el *Mobile* de Godot. En un PC, el juego usa el de *Compatibility*, que va sobre OpenGL, y la consola solo tiene
  Direct3D 12. Las imágenes salen iguales.

## Cómo va

Medido el 2026-12-27, a 1920×1080:

| | Xbox Series S | Xbox Series X |
|---|---|---|
| Jugando, también en Star Road 1 y con cuatro jugadores | 59,9 FPS | 59,9 FPS |
| La imagen que más tarda, en cada uno de los 199 niveles | 25 ms de mediana; la peor de todas, 47 | 24 ms de mediana; la peor de todas, 47 |
| Cargar un nivel | 0,5 s de mediana; 1,5 como mucho | 0,5 s de mediana; 1,3 como mucho |
| De abrirlo a la primera pantalla | De 7,4 a 7,8 s | 7,5 s |
| De abrirlo al sitio donde lo dejaste | 9,5 s | 9,5 s |
| Memoria | De 177 a 259 MB | De 155 a 196 MB |

La primera vez de todas, sin nada guardado todavía, tarda unos 13 segundos en enseñar la primera pantalla. El primer nivel después de abrir
el juego tarda entre 2 y 2,5 segundos, porque carga lo que es común a todos. En una Series S sale de vez en cuando una imagen de medio
segundo, casi siempre en los primeros diez segundos: es de la consola, y se midió igual con otros juegos.

## Lo que deja en la consola

En `LocalState`, que enseña el **File explorer** del portal:

| | |
|---|---|
| `SuperMarioWorldRemastered\` | Todo lo del juego: `baserom.sfc`, tus partidas en `Saves\`, con sus logros dentro, los ajustes en `settings.cfg` y los niveles hechos por ti en `CustomLevels\` |
| `SuperMarioWorldRemastered\xbox\` | Lo que necesita para volver a donde estabas |
| `recipes\` | Las recetas de los sombreadores. Se pueden quitar: se hacen otra vez según se juega |
| `uwp_boot.log` y `uwp_boot.prev.log` | Lo que dijeron el motor y el juego en el último arranque, y en el anterior. Cada diez segundos, una línea que empieza por `fps:` |
| `uwp_diag.log` | Cuándo abrió la consola el juego y cuándo lo apartó |
| `crash_trace.log` | Dónde estaba el juego si se cayó, o si se quedó parado más de 3 segundos |

## Interruptores para hacer pruebas

Son palabras en un archivo de texto, `LocalState\options.txt`, separadas por espacios. Sin él, todo está como tiene que estar:

| Palabra | Qué hace |
|---|---|
| `sin-recetas` | No usa las recetas de los sombreadores |
| `recetas=3` | Cuántos hilos las hacen. Uno, si no se dice nada |
| `sin-espera` | Empieza cada imagen sin esperar a la anterior |
| `espera=50` | Cuánto la espera antes de dejar una imagen sin dibujar, en milisegundos. 100, si no se dice nada |
| `stall=stop` o `stall=lost` | Hace que la gráfica se pare, o se pierda, una vez, para ver que el juego se abre otra vez |
| `mando-de-prueba` | Pulsa lo que diga `LocalState\mando.txt`, como en un mando: `menu:120 espera:800 derecha+b:2000 a`. Los otros tres jugadores, de `mando2.txt` a `mando4.txt` |
| Cualquiera que empiece por `--` | Se le pasa al juego, como argumento |

Y `LocalState\renderer.txt`, con la palabra `forward_plus`, cambia el renderizador.

⚠ No uses `keep`, que el soporte de Xbox tiene para guardar lo compilado: aquí el juego deja de abrirse. `nokeep` lo deshace.

## Cómo se verificó

**La receta.** El 2026-12-27, con la 1.0.0, se siguió la guía entera desde una carpeta vacía, copiando sus órdenes una por una, hasta una
partida nueva en una Series S: bajarlo todo, compilar, juntar el juego, el paquete, la semilla, instalarlo, darle la ROM, actualizarlo y
quitarlo. Lo del portal se hizo con las mismas peticiones que manda su página, no desde un navegador. El 2027-01-01, con la 1.0.1, se siguió
otra vez desde una carpeta vacía, hasta el paquete firmado, y también desde una que tenía la 1.0.0.

**El motor es el que se probó.** El que salió de la guía tiene, función por función, el mismo código que el que se probó en las dos consolas:
175.999 nombres, todos en el mismo sitio. Solo cambian direcciones de datos, porque se compiló en otra carpeta. Y de los 6.064 archivos del
juego solo cambian los números que Godot pone al azar cada vez.

**En las consolas, la 1.0.1.** En su motor solo cambia [cómo espera una imagen](#una-imagen-esperando-y-ninguna-más), y eso es lo que se ha
vuelto a probar, en las dos: abrir el juego ocho veces, salir a la pantalla de inicio y volver seis, y un aviso perdido y una imagen de más,
hechos a propósito. También actualizarlo sobre la versión anterior: las partidas y los ajustes, iguales byte a byte. Con un mando, la ha
jugado una persona en una Series S: un minuto en *Yoshi's Island 3*, a 60 FPS.

**En las consolas, la 1.0.0:**

| Qué se comprobó | Series S | Series X |
|---|---|---|
| Jugado con un mando por una persona | Sí, unos 9 minutos | Sí, unos 4 minutos |
| Con un mando simulado: partida nueva, la introducción, el mapa, jugar, la pausa, guardar y cargar | Sí | Sí |
| Entrar en los 199 niveles, uno por uno, y comparar la imagen de cada uno con la del PC | Sí | Sí |
| Todas las páginas de **OPTIONS**, **CUSTOM LEVELS** sin ninguno, entrar en **ONLINE** y salir, los créditos y el epílogo | Sí | Sí |
| Los siete mapas, las escenas de los castillos, las monedas de dragón, y los efectos al entrar y salir de un nivel | Sí | Sí |
| Cuatro jugadores, por los menús y jugando | Sí | Sí |
| Seguir una partida traída del PC | Sí | Sí |
| Salir a la pantalla de inicio y volver al mismo sitio | 14 veces: nadando, y con cuatro jugadores | 21 veces: en el mapa, en un nivel, nadando y con prisa |
| Abrirlo con **B** apretado: el título | Sí | Sí |
| La gráfica parada y perdida a propósito: se abre otra vez solo, en el mismo sitio | Sí | Sí |
| Actualizarlo: las partidas, los ajustes y la ROM, idénticos byte a byte | Sí | Sí |
| Jugar solo con las teclas de un teclado, enviadas desde el PC | Sí | Sin probar |

**Sin probar en ninguna:** terminar el juego, varios mandos de verdad, un teclado USB de verdad, niveles hechos por otros y jugar en línea.
