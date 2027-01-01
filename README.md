# Super Mario World Remastered Plus on Xbox — a UWP port

How to take [Super Mario World Remastered Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus) 1.2, a fan-made
widescreen remake of *Super Mario World* (Super Nintendo, 1990) for one to four players, and run it **on an Xbox Series X or Series S in
Developer Mode**.

*(Español: [README.es.md](README.es.md))*

It is not an emulator. The game is a Godot project, and everything here is built from source: Godot itself, so that the console can open
it, and the game, from its author's code with six small changes. It runs at 60 FPS, and if you go out to Home and come back it is paused
where you left it.

**To build it and install it: [docs/INSTALL.md](docs/INSTALL.md)**, from an empty folder to the game on the console.

## Which console this was tested on

**An Xbox Series X and an Xbox Series S**, both in Developer Mode. **It has been played on both with a controller**, a few minutes on each,
and it went well. The rest was done by driving it from a computer, with a simulated controller: all 199 levels opened one by one on each
console, every world map, every menu, the castles, the credits, four players at once, and going out to Home and coming back. What that
covers and what it does not is in [how it was checked](docs/HOW-IT-WORKS.md#how-this-was-verified).

If you play it, [say how it went here](https://github.com/jajdp/smw-remastered-xbox/issues).

## What is here

| | |
|---|---|
| `tools/` | Four scripts that go from an empty folder to a signed package: they download, build the engine, put the game together, and package, with everything in the exact version this was tested with. And the ones they lean on |
| `patches/` | What changes in the engine, in two patches —the support for the Xbox, which is other people's work, and ours—, and what changes in the game, in a third |
| `src/` | What we add in files of its own: to the game, going back to where you were, the frame counter and drawing only what is seen; to the engine, having the shaders ready |
| `package/` | The manifest. There is nothing to edit in it |
| `docs/` | [The step-by-step](docs/INSTALL.md), [how it works](docs/HOW-IT-WORKS.md), [the exact versions](docs/DEPENDENCIES.md) and [the package's images](docs/ASSETS.md), in English and Spanish |

## What is **not** here

No ROM, nothing taken out of one, no built program, no package, no artwork and no signing certificate. Nor the game: it carries
Nintendo's pictures and music, so the scripts download it on your PC, from where its author publishes it, and what you build is for you
alone. See [`NOTICE.md`](NOTICE.md).

## What you need first

| | |
|---|---|
| A PC | With Windows 10 or 11, Git, Python 3 and Visual Studio 2022. [INSTALL.md](docs/INSTALL.md) says which parts of it |
| Your own ROM | *Super Mario World* for the Super Nintendo: the American, the Japanese or the European one. The game takes nothing out of it: it is how its authors make sure that you own the original |
| An Xbox | Series X or Series S, in Developer Mode |

## What it had to solve

These are the things that cost time. The recipe already deals with all of them:

| | Symptom | Fix |
|---|---|---|
| 1 | The console only opens UWP apps, and Godot does not export to that | The support for the Xbox by [sjb9999](https://github.com/sjb9999/xbox-engine-test), moved to Godot 4.7.2 |
| 2 | The game closes a second after opening it, with the GPU lost (`0x887a0020`) | It is one kind of texture, `R32G32B32_FLOAT`, the one Godot keeps its curves in: the console says it takes it, and loses the GPU when it is used. The engine now refuses it, and Godot falls back on the one with alpha. **It happens to any Godot game with a curve in it** |
| 3 | The game closes when the credits begin | Their text, `credits.txt`, is not in the published builds: Godot leaves text files out unless it is told otherwise. Here it goes in |
| 4 | Every time it is opened, it stops for up to 0.8 seconds the first time each thing comes up | The console's driver keeps no compiled shader, and asking it for one loses the GPU. What is kept is what each one is made from, and a thread in the background makes them again on every start |
| 5 | Going out to Home can end the game, which only saves on the map | Where you are is kept once a second, apart from your saves, and the game goes back there, paused: the same spot, coins, lives, time, players and controllers |
| 6 | Star Road 1 does not get to 60 FPS on a Series S | It has 2,349 blocks and coins, and the game draws them all. On the console only the ones on the screen are |
| 7 | Now and then, just after opening it, the picture freezes | The console has taken the GPU away from it. A thread watches for that, and the game opens again by itself |
| 8 | **OPTIONS** offers to change a window that is not there | Those three options are hidden on the console |
| 9 | The package does not fit, though there is room | A first installation goes through a small part of the console. A minimal package goes in first, and the real one as an update |
| 10 | After coming back from Home everything is seen 17 ms later, and it adds up until the game is closed | If the console took long to say that it had shown an image, the next one went ahead without waiting, and stayed in the queue for good. Now it is not drawn until the console says so |

[HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md) has the detail.

**There is another one.** LeNoirKing published [a package for the Xbox](https://github.com/LeNoirKing/Super-Mario-World-Remastered-Plus-UWP),
ready to install, in May 2026. This one takes nothing from it: it is built from source, on another version of the engine.

## Credits and license

**Almost none of what makes this work is ours.** This repository is a recipe that glues together other people's work; without any one
of these pieces there would be no port at all.

| What it does | Who made it | License |
|---|---|---|
| **[Super Mario World Remastered](https://github.com/JHDev2006/Super-Mario-World-Remastered-Public)** — the remake: its code, its levels, its menus | **JHDev2006** (Joe H), with the people in [the game's own credits](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus/blob/1.2/credits.txt): sprites, tilesets, music and tests | ISC, for the code. The pictures and the music are other matter: see [`NOTICE.md`](NOTICE.md) |
| **[Super Mario World Remastered Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus)** — the version built here, with its improvements | **Boswer811** | ISC |
| **[Godot](https://github.com/godotengine/godot)** — the engine all of it stands on | **Juan Linietsky**, **Ariel Manzur** and the Godot contributors | MIT, and [what it carries](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt), each with its own |
| **[xbox-engine-test](https://github.com/sjb9999/xbox-engine-test)** — Godot on the Xbox: Direct3D 12, the sound, the watch over the GPU | **sjb9999**, of **Littlehollow Games** | MIT |
| **[godot-xbox](https://github.com/a-zhirnov/godot-xbox)** — the port of Godot to UWP that one starts from | **clemerydesign** and **a-zhirnov** | MIT |
| **[Mesa](https://www.mesa3d.org/)**, in [the build Godot publishes](https://github.com/godotengine/godot-nir-static) — turns Godot's shaders into Direct3D 12's | the Mesa contributors | MIT |
| **[BetterTerrain](https://github.com/Portponky/better-terrain)** — inside the game: how its ground is put together | **Portponky** | public domain (Unlicense) |
| **[SCons](https://scons.org/)** — builds the engine. It is not in the package | the SCons Foundation | MIT |

**Our patches, the scripts and this documentation** are by **Recompilaciones**, under the [MIT License](LICENSE).

None of these people made this version for the Xbox. If something fails on the console,
[say so here](https://github.com/jajdp/smw-remastered-xbox/issues), and not to them.

*Super Mario World* is © Nintendo. This project is not affiliated with them, with Microsoft or with the authors of the projects above. It
distributes nothing of Nintendo's, nor the game; what it does carry of other people's work is measured in
[`NOTICE.md`](NOTICE.md). Rights holders can write to **jajdpmail@gmail.com**.
