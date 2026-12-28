# tools/

*(Español: [README.es.md](README.es.md))*

Run them in this order, as [`../docs/INSTALL.md`](../docs/INSTALL.md) says:

| | |
|---|---|
| `preparar.ps1` | Downloads the engine, the game's code, Godot's editor and what the engine is built with, and puts our changes in the engine and in the game |
| `compilar.ps1` | Builds the engine. If it is cut, or you change something, it goes on from where it was. `-Hilos 4`, if the PC runs out of memory |
| `juntar.ps1` | Puts the game together in one file, `game.pck` |
| `empaquetar.ps1 -Version 1.0.0.0` | Packages it and signs it with your certificate. With `-Semilla`, a minimal package, for a console that says there is no room |

These are the ones they use, and they are not run on their own:

| | |
|---|---|
| `comun.ps1` | What the other four share |
| `imagenes.ps1` | Draws the images that are missing from the package |

There is no path to edit: everything goes in the folder that contains this repository. Each step leaves everything it says in
`registros\`, next to it.

⚠ What you change by hand in `motor\` or in `juego\` is lost when this recipe changes: `preparar.ps1` puts them back as they come.

`-Version` has to go up with every package. The console will not replace an installed package with
another one carrying the same version, and the failure looks like the new build is broken.
