# Dependencias

*(English: [DEPENDENCIES.md](DEPENDENCIES.md))*

## Lo que traen los guiones, y en qué versión

`preparar.ps1` trae el motor y el juego en esos commits exactos, y comprueba los demás archivos por su SHA-256.

| | Versión |
|---|---|
| [Godot](https://github.com/godotengine/godot), el motor | 4.7.2, commit `ed1daf0b`. MIT |
| [Super Mario World Remastered Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus), el código del juego, con sus niveles, dibujos y música | 1.2, commit `0dffd20c`. ISC, para el código |
| [El editor de Godot](https://github.com/godotengine/godot/releases/tag/4.7.1-stable), que es quien junta el juego. No va en el paquete | 4.7.1. MIT |
| [Mesa](https://github.com/godotengine/godot-nir-static/releases/tag/25.3.1-3), ya compilada por Godot. Va dentro del motor | 25.3.1-3. MIT. Viene para la biblioteca de C estática, y una aplicación lleva la dinámica: `preparar.ps1` la adapta con un guion del soporte de Xbox |
| [Agility SDK](https://www.nuget.org/packages/Microsoft.Direct3D.D3D12/1.618.5), las cabeceras de Direct3D 12 de Microsoft | 1.618.5. Ninguna de sus bibliotecas va en el paquete: la consola tiene las suyas |
| [SCons](https://scons.org/), que es quien compila el motor | 4.11.1, en una carpeta propia: tu Python no se toca. MIT |

Y lo que ya está aquí, en [`patches/`](../patches):

| | De dónde |
|---|---|
| El soporte de Xbox | [sjb9999/xbox-engine-test](https://github.com/sjb9999/xbox-engine-test), commit `b28d7768`, del 2026-12-27, que parte de [a-zhirnov/godot-xbox](https://github.com/a-zhirnov/godot-xbox), commit `f4da627c`. MIT |

**Con otra versión del juego**, o con el original del que sale, el motor es el mismo. Lo que puede no encajar es
`patches/03-game.patch`, que son doce renglones, y `src/Xbox.gd`, que llama a partes del juego por su nombre: aquí nadie lo ha probado.

## Lo que pones tú

| | |
|---|---|
| Visual Studio 2022 | Con **Desktop development with C++** y **Universal Windows Platform tools**. De ahí salen el compilador, las bibliotecas de la consola, `makeappx` y `signtool` |
| Git | Cualquier versión reciente |
| Python | 3.9 o más nuevo. No se le instala nada |
| PowerShell | La **5.1** que trae Windows. Las órdenes llevan `-ExecutionPolicy Bypass` porque un Windows recién puesto no ejecuta guiones |
| Tu propia ROM | Una de las siete de abajo |
| Una Xbox | En **modo desarrollador**, con un usuario conectado |

## Las ROM que admite

*Super Mario World* de Super Nintendo, de 524 288 bytes, o de 524 800 con la cabecera de 512 que ponen algunos copiadores. La lista es del
propio juego, y no admite ninguna otra. Para saber cuál es la tuya, en PowerShell: `Get-FileHash 'ruta de la ROM'`.

| Versión | SHA-256 |
|---|---|
| América | `0838e531fe22c077528febe14cb3ff7c492f1f5fa8de354192bdff7137c27f5b` |
| América, con cabecera | `5e3d55b019dd012e8db1498dda06b63ad1a304787625402b511e6d525946beaf` |
| América, otra que sus autores no explican | `d70c9c7716ad12c674fc7dd744736aa48d4d7b4237f58066be620fda26024872` |
| Japón | `c6808e082ab343be554d07f2b3eb157c3c5134b364a2ffb3806a67f17e0992d0` |
| Japón, con cabecera | `a6549142be41d0c9efceaaddd7010341cbac8438f612f4eda410590128a03ea5` |
| Europa | `b5be1dba3012b6811a5660fbf2981cb23cdd1e48f845a42df00f0f55b19f0392` |
| Europa, revisión 1 | `5cc54b1e5c8d3c7701a5e20514145c3b36f15f26fe0a4fe6d2e43677e4b4eda9` |
