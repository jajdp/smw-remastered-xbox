# Notice

*(Español: [NOTICE.es.md](NOTICE.es.md))*

## Not affiliated

Unofficial, noncommercial fan project. **Not affiliated with, endorsed by or connected to** Nintendo, Microsoft, or the authors of the
projects it builds on. *Super Mario World*, *Mario*, *Super Nintendo*, *Xbox* and all related names and marks belong to their respective
owners. Nothing here is for sale.

## What this repository does not distribute

No ROM. No game. No built binary or package. No save data. No package images: the ones used on the consoles show artwork that is not
ours. No signing certificate, and no thumbprint of one. The `.gitignore` blocks all of it by extension.

⚠ The game this recipe is for does carry pictures and music that are Nintendo's, or taken from other games of theirs. Its license, the
ISC, is its authors' for what they made; it cannot cover that. So none of it is here: the scripts download the game, and the other
projects, from where their authors publish them, on your PC, when you run them. The ROM is yours, and never travels through here.

## What it does contain of other people's work

| | Lines | What it is | License |
|---|---|---|---|
| `patches/01-xbox-support.patch` | 5,665 added and 145 taken away, in 45 files, and the 1,357 around them | The support for the Xbox of [sjb9999/xbox-engine-test](https://github.com/sjb9999/xbox-engine-test), which starts from [a-zhirnov/godot-xbox](https://github.com/a-zhirnov/godot-xbox). The lines around are Godot's. Ours is only having moved it from Godot 4.7.1 to 4.7.2, and leaving out what this build does not use | MIT |
| `patches/02-smw-remastered.patch` | 13 taken away, and 461 around ours, in 10 files | Of that support and of Godot. The 1,073 it adds are ours | MIT |
| `patches/03-game.patch` | 2 taken away, and 36 around ours, in 4 files | Code and settings of the game: [Boswer811/Super-Mario-World-Remastered-Plus](https://github.com/Boswer811/Super-Mario-World-Remastered-Plus), which comes from [JHDev2006/Super-Mario-World-Remastered-Public](https://github.com/JHDev2006/Super-Mario-World-Remastered-Public). The 12 it adds are ours | ISC |
| `patches/LICENSE-Godot.txt` and `patches/LICENSE-game.txt` | 20 and 7 | The licenses of all of the above, which go wherever those patches go | — |

The rest is ours: `src/`, the scripts, the manifest and the documentation. `src/Xbox.gd` calls parts of the game by their names.

## The package you build is yours, and only yours

It has the whole game inside, Nintendo's pictures and music with it, and pieces of many others, each with its own license. Do not hand it
over to anyone.

## Takedown

Write to **jajdpmail@gmail.com** and it comes down. No argument, no delay.
