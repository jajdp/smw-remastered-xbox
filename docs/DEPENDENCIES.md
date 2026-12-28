# Dependencies

*(Español: [DEPENDENCIES.es.md](DEPENDENCIES.es.md))*

## What the scripts bring, and in which version

`preparar.ps1` fetches the engine and the game at those exact commits, and checks every other file by its SHA-256.

| | Version |
|---|---|
| [Godot](https://github.com/godotengine/godot), the engine | 4.7.2, commit `ed1daf0b`. MIT |
| [Super Mario World Remastered Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus), the game's code, with its levels, pictures and music | 1.2, commit `0dffd20c`. ISC, for the code |
| [Godot's editor](https://github.com/godotengine/godot/releases/tag/4.7.1-stable), what puts the game together. It is not in the package | 4.7.1. MIT |
| [Mesa](https://github.com/godotengine/godot-nir-static/releases/tag/25.3.1-3), already built by Godot. It is inside the engine | 25.3.1-3. MIT. It comes for the static C library, and an app has the dynamic one: `preparar.ps1` adapts it with a script of the Xbox support's |
| [Agility SDK](https://www.nuget.org/packages/Microsoft.Direct3D.D3D12/1.618.5), Microsoft's headers for Direct3D 12 | 1.618.5. None of its libraries goes in the package: the console has its own |
| [SCons](https://scons.org/), what builds the engine | 4.11.1, in a folder of its own: your Python is not touched. MIT |

And what is already here, in [`patches/`](../patches):

| | From |
|---|---|
| The support for the Xbox | [sjb9999/xbox-engine-test](https://github.com/sjb9999/xbox-engine-test), commit `b28d7768`, of 2026-12-27, which starts from [a-zhirnov/godot-xbox](https://github.com/a-zhirnov/godot-xbox), commit `f4da627c`. MIT |

**With another version of the game**, or with the original it comes from, the engine is the same. What may not fit is
`patches/03-game.patch`, which is a dozen lines, and `src/Xbox.gd`, which calls the game's own parts by their names: nobody has tried it
here.

## What you put

| | |
|---|---|
| Visual Studio 2022 | With **Desktop development with C++** and **Universal Windows Platform tools**. From it come the compiler, the console's libraries, and `makeappx` and `signtool` |
| Git | Any recent version |
| Python | 3.9 or newer. Nothing is installed in it |
| PowerShell | The **5.1** that Windows ships. The commands carry `-ExecutionPolicy Bypass` because a Windows as it comes does not run scripts |
| Your own ROM | One of the seven below |
| An Xbox | In **Developer Mode**, with a user signed in |

## The ROMs it takes

*Super Mario World* for the Super Nintendo, 524,288 bytes long, or 524,800 with the 512-byte header that some copiers put in front. The
list is the game's own, and it does not take any other. To see which one yours is, in PowerShell: `Get-FileHash 'path of the ROM'`.

| Version | SHA-256 |
|---|---|
| America | `0838e531fe22c077528febe14cb3ff7c492f1f5fa8de354192bdff7137c27f5b` |
| America, with a header | `5e3d55b019dd012e8db1498dda06b63ad1a304787625402b511e6d525946beaf` |
| America, another one its authors do not explain | `d70c9c7716ad12c674fc7dd744736aa48d4d7b4237f58066be620fda26024872` |
| Japan | `c6808e082ab343be554d07f2b3eb157c3c5134b364a2ffb3806a67f17e0992d0` |
| Japan, with a header | `a6549142be41d0c9efceaaddd7010341cbac8438f612f4eda410590128a03ea5` |
| Europe | `b5be1dba3012b6811a5660fbf2981cb23cdd1e48f845a42df00f0f55b19f0392` |
| Europe, revision 1 | `5cc54b1e5c8d3c7701a5e20514145c3b36f15f26fe0a4fe6d2e43677e4b4eda9` |
