# Super Mario World Remastered Plus en Xbox — un port UWP

Cómo coger [Super Mario World Remastered Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus) 1.2, una versión panorámica
de *Super Mario World* (Super Nintendo, 1990) hecha por aficionados, para uno a cuatro jugadores, y ejecutarla **en una Xbox Series X o
Series S en modo desarrollador**.

*(English: [README.md](README.md))*

No es un emulador. El juego es un proyecto de Godot, y aquí se compila todo desde el código: el propio Godot, para que la consola lo pueda
abrir, y el juego, a partir de lo que publica su autor y con seis cambios pequeños. Va a 60 FPS, y si sales a la pantalla de inicio y vuelves,
está en pausa donde lo dejaste.

**Para compilarlo e instalarlo: [docs/INSTALL.es.md](docs/INSTALL.es.md)**, de una carpeta vacía al juego en la consola.

## En qué consola se probó

**En una Xbox Series X y en una Xbox Series S**, las dos en modo desarrollador. **Se ha jugado en las dos con un mando**, unos minutos en
cada una, y fue bien. Lo demás se hizo manejándolo desde un ordenador, con un mando simulado: abrir los 199 niveles uno por uno en cada
consola, todos los mapas, todos los menús, los castillos, los créditos, cuatro jugadores a la vez, y salir a la pantalla de inicio y volver.
Lo que eso cubre y lo que no está en [cómo se verificó](docs/HOW-IT-WORKS.es.md#cómo-se-verificó).

Si lo juegas, [di aquí cómo te ha ido](https://github.com/jajdp/smw-remastered-xbox/issues).

## Qué hay aquí

| | |
|---|---|
| `tools/` | Cuatro guiones que van de una carpeta vacía a un paquete firmado: descargan, compilan el motor, juntan el juego y empaquetan, con todo en la versión exacta con la que esto se probó. Y los que usan ellos |
| `patches/` | Lo que cambia en el motor, en dos parches —el soporte de Xbox, que es trabajo de otras personas, y lo nuestro—, y lo que cambia en el juego, en un tercero |
| `src/` | Lo que añadimos en archivos aparte: al juego, volver a donde estabas, el contador de fotogramas y dibujar solo lo que se ve; al motor, tener listos los sombreadores |
| `package/` | El manifiesto. No hay nada que editar en él |
| `docs/` | [El paso a paso](docs/INSTALL.es.md), [cómo funciona](docs/HOW-IT-WORKS.es.md), [las versiones exactas](docs/DEPENDENCIES.es.md) y [las imágenes del paquete](docs/ASSETS.es.md), en inglés y en español |

## Qué **no** hay aquí

Ni ROM, ni nada sacado de una, ni programa compilado, ni paquete, ni arte, ni certificado de firma. Tampoco el juego: lleva dibujos y música
de Nintendo, así que los guiones lo descargan en tu PC, de donde lo publica su autor, y lo que compilas es solo para ti. Mira
[`NOTICE.es.md`](NOTICE.es.md).

## Lo que hace falta antes

| | |
|---|---|
| Un PC | Con Windows 10 u 11, Git, Python 3 y Visual Studio 2022. [INSTALL.es.md](docs/INSTALL.es.md) dice qué partes de él |
| Tu propia ROM | *Super Mario World* de Super Nintendo: la americana, la japonesa o la europea. El juego no saca nada de ella: es como sus autores se aseguran de que tienes el original |
| Una Xbox | Series X o Series S, en modo desarrollador |

## Lo que hubo que resolver

Esto es lo que costó tiempo. La receta ya se ocupa de todo:

| | Síntoma | Arreglo |
|---|---|---|
| 1 | La consola solo abre aplicaciones UWP, y Godot no exporta a eso | El soporte de Xbox de [sjb9999](https://github.com/sjb9999/xbox-engine-test), pasado a Godot 4.7.2 |
| 2 | El juego se cierra un segundo después de abrirlo, con la gráfica perdida (`0x887a0020`) | Es una clase de textura, `R32G32B32_FLOAT`, en la que Godot guarda sus curvas: la consola dice que la admite, y pierde la gráfica cuando se usa. Ahora el motor la rechaza, y Godot recurre a la que lleva transparencia. **Le pasa a cualquier juego de Godot que tenga una curva** |
| 3 | El juego se cierra cuando empiezan los créditos | Su texto, `credits.txt`, no está en las versiones publicadas: Godot deja fuera los archivos de texto si no se le dice otra cosa. Aquí va dentro |
| 4 | Cada vez que se abre, se para hasta 0,8 segundos la primera vez que sale cada cosa | El controlador de la consola no guarda ningún sombreador compilado, y pedírselo pierde la gráfica. Lo que se guarda es de qué está hecho cada uno, y un hilo en segundo plano los hace otra vez en cada arranque |
| 5 | Salir a la pantalla de inicio puede terminar el juego, que solo guarda en el mapa | Dónde estás se guarda una vez por segundo, aparte de tus partidas, y el juego vuelve ahí, en pausa: el mismo sitio, monedas, vidas, tiempo, jugadores y mandos |
| 6 | Star Road 1 no llega a 60 FPS en una Series S | Tiene 2349 bloques y monedas, y el juego los dibuja todos. En la consola, solo los que están en pantalla |
| 7 | De vez en cuando, recién abierto, la imagen se congela | La consola le ha quitado la gráfica. Un hilo lo vigila, y el juego se abre otra vez solo |
| 8 | **OPTIONS** ofrece cambiar una ventana que no existe | Esas tres opciones se esconden en la consola |
| 9 | El paquete no cabe, aunque hay sitio | La primera instalación pasa por una zona pequeña de la consola. Entra primero un paquete mínimo, y el de verdad después, como actualización |
| 10 | Al volver de la pantalla de inicio, todo se ve 17 ms más tarde, y se va sumando hasta que se cierra el juego | Si la consola tardaba en avisar de que había enseñado una imagen, la siguiente se entregaba sin esperar, y se quedaba en la cola para siempre. Ahora no se dibuja hasta que llega el aviso |

[HOW-IT-WORKS.es.md](docs/HOW-IT-WORKS.es.md) tiene el detalle.

**Hay otro.** LeNoirKing publicó [un paquete para la Xbox](https://github.com/LeNoirKing/Super-Mario-World-Remastered-Plus-UWP), listo para
instalar, en mayo de 2026. Este no toma nada de él: se compila desde el código, con otra versión del motor.

## Créditos y licencia

**Casi nada de lo que hace que esto funcione es nuestro.** Este repositorio es una receta que junta el trabajo de otras personas; sin
cualquiera de estas piezas no habría port.

| Qué hace | Quién lo hizo | Licencia |
|---|---|---|
| **[Super Mario World Remastered](https://github.com/JHDev2006/Super-Mario-World-Remastered-Public)** — el juego: su código, sus niveles, sus menús | **JHDev2006** (Joe H), con las personas que nombran [los créditos del propio juego](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus/blob/1.2/credits.txt): dibujos, escenarios, música y pruebas | ISC, para el código. Los dibujos y la música son otra cosa: mira [`NOTICE.es.md`](NOTICE.es.md) |
| **[Super Mario World Remastered Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus)** — la versión que se compila aquí, con sus mejoras | **Boswer811** | ISC |
| **[Godot](https://github.com/godotengine/godot)** — el motor sobre el que se sostiene todo | **Juan Linietsky**, **Ariel Manzur** y los colaboradores de Godot | MIT, y [lo que lleva dentro](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt), cada cosa la suya |
| **[xbox-engine-test](https://github.com/sjb9999/xbox-engine-test)** — Godot en la Xbox: Direct3D 12, el sonido, la vigilancia de la gráfica | **sjb9999**, de **Littlehollow Games** | MIT |
| **[godot-xbox](https://github.com/a-zhirnov/godot-xbox)** — el port de Godot a UWP del que parte el anterior | **clemerydesign** y **a-zhirnov** | MIT |
| **[Mesa](https://www.mesa3d.org/)**, en [la compilación que publica Godot](https://github.com/godotengine/godot-nir-static) — pasa los sombreadores de Godot a los de Direct3D 12 | los colaboradores de Mesa | MIT |
| **[BetterTerrain](https://github.com/Portponky/better-terrain)** — dentro del juego: cómo se arma su terreno | **Portponky** | dominio público (Unlicense) |
| **[SCons](https://scons.org/)** — compila el motor. No va en el paquete | la SCons Foundation | MIT |

**Nuestros parches, los guiones y esta documentación** son de **Recompilaciones**, bajo la [licencia MIT](LICENSE).

Ninguna de estas personas hizo esta versión para la Xbox. Si algo falla en la consola,
[dilo aquí](https://github.com/jajdp/smw-remastered-xbox/issues), y no a ellas.

*Super Mario World* es © Nintendo. Este proyecto no está afiliado con ellos, ni con Microsoft, ni con los autores de los proyectos de
arriba. No distribuye nada de Nintendo, ni del juego; lo que sí lleva del trabajo de otras personas está medido en
[`NOTICE.es.md`](NOTICE.es.md). Los titulares de derechos pueden escribir a **jajdpmail@gmail.com**.
