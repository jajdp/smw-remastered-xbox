# How it works

*(Español: [HOW-IT-WORKS.es.md](HOW-IT-WORKS.es.md))*

## The path, script by script

| Script | What it does |
|---|---|
| `preparar.ps1` | Brings the engine and the game's code, each at one commit, puts the three patches and our files in them, and fetches Godot's editor, Mesa, Microsoft's headers for Direct3D 12 and SCons |
| `compilar.ps1` | Builds the engine for the console with Visual C++: Godot without its editor, which runs the game whose data it finds next to it |
| `juntar.ps1` | Has Godot's editor get the pictures and the sounds ready and put the whole game in one file, `game.pck`, without opening its window |
| `empaquetar.ps1` | Puts the engine and that file together, with the name of your certificate and the version in the manifest; draws the images that are missing (`imagenes.ps1`), and packages and signs |

What they share is in `comun.ps1`: where each thing goes, how Visual Studio and Python are found, and how each step leaves its log.

## Two pieces: the engine and the game

**The engine**, `game.exe`, is Godot 4.7.2 as it is published, with two patches:

- `patches/01-xbox-support.patch` gives it the console's window, Direct3D 12 the way the console wants it, sound with XAudio2, the
  controller through `Windows.Gaming.Input`, and a watch over the GPU. It is other people's work, made for Godot 4.7.1.
- `patches/02-smw-remastered.patch`, with `src/pipeline_recipes.cpp` and `.h`, is ours: most of what comes below.

**The game**, `game.pck`, is the code its author publishes, with two things of ours:

- `patches/03-game.patch`, a dozen lines: the renderer, a black screen while it opens, three options that make no sense on a console
  left out, and one question when it starts: is there anywhere to go back to?
- `src/Xbox.gd`, a part that is always loaded, like others the game already has: the frame counter, drawing only what is seen, and going
  back to where you were.

It is written in GDScript, which Godot reads as it goes: there is nothing to compile while it runs, which is what the console forbids. And
everything that is only for the console asks first whether it is on one (`OS.has_feature("xbox")`). On a PC, `Xbox.gd` does nothing
unless the game is opened with `-- --como-en-xbox`, which is how it was tried there.

## The texture that loses the GPU

The first time, the game closed a second after opening it: `DXGI_ERROR_DRIVER_INTERNAL_ERROR`, `0x887a0020`.

Godot keeps each curve —the ones that say how a particle shrinks or fades— in a texture with three numbers per point, the format
`R32G32B32_FLOAT`. It first asks whether the console takes it; the console says yes, and loses the GPU when it is used. There are curves
in 46 of this game's files.

Godot already has another way, for the graphics cards that say no: the same with a fourth number, which works. So the engine now says no
to that format on its own, in `rendering_device_driver_d3d12.cpp`. **It is not a matter of this game: it happens to any that has a
curve.**

## Drawing only what is seen

Each block and each coin is a piece of its own, with its animation, and the engine goes through all of them for every image, on the screen or
not. Star Road 1 has 2,349. On a Series S that is 56 FPS.

On the console, in any level with more than 150 of them, `Xbox.gd` splits them into squares of 64 pixels and only shows the ones around
what the screen shows. The rest are still there, and Mario can stand on them: they are just not drawn. With that, Star Road 1 runs at 60 FPS
on both consoles.

## The credits

The game reads their text from `credits.txt` when they begin. Godot leaves text files out of a game unless it is told otherwise, and the
published builds do not have it: they close at that point. Here, `src/export_presets.cfg` asks for it.

## The shaders, made again on every start

Godot counts on the graphics driver to keep the shaders it compiles, as it does on a PC. **The Xbox's keeps nothing.** Every start
compiled them again as they were needed, and the game stopped for up to 0.8 seconds the first time each thing came up. Nor can the
engine keep them on its own: asking the driver for what it has compiled loses the GPU (`0x887a0005`).

So what is kept is not the result but what each one is made from: its code, its signature and its description. They are the **recipes**,
`LocalState\recipes\recipes.bin` (`src/pipeline_recipes.cpp`). On every start, a low-priority thread compiles them in the
background, and the game finds them made when it asks for them:

- The ones already used while playing go first. There are 90 of them, and they are ready some 8 seconds after opening the game, while the
  title is on the screen.
- If the game needs one that is halfway, the thread is given more priority.
- It is a single thread on purpose. With three they were all made some 3 seconds earlier, but the engine had to wait longer for the ones
  it needs to begin, and the game took up to 3.5 seconds longer to open.
- They belong to one version of the package. With another one they start from nothing, and are kept again as you play.
- The file only grows. If the console is turned off halfway through a write, it is cut at the last whole recipe; and if two starts in a row
  do not get to the end, they start from nothing.

The longest time without a new picture, in milliseconds. At 60 FPS each one lasts 17:

| | Series S, without them | Series S, with them | Series X, without them | Series X, with them |
|---|---|---|---|---|
| The introduction | 223 | 53 | 214 | 49 |
| Entering the first airship | 797 | 55 | 759 | 53 |
| Playing in it (`air_ship_factory`) | 417 | 27 | 389 | 27 |
| Its boss (`airship_boom_boom_3`) | 248 | 19 | 232 | 19 |

**If you are going to install a new version**, you can spare yourself its first time: with the game closed, download that file with the
portal, leave it as `package\recipes.bin`, and `empaquetar.ps1` puts it in the package. ⚠ It has compiled code of the game inside, so
Git ignores it: it is yours.

## A shader that brings down the console's compiler

The Xbox's shader compiler, `newbe_xs.dll`, crashes with a certain order of reads: when, in a shader that paints, **the first read of the
drawing's constants is inside an `if` and there is another one afterwards, outside**. In rectangles, using `TEXTURE_PIXEL_SIZE` was
enough, and this game does it in the title, in **OPTIONS** and in its backgrounds, among other places.

The fix is in the engine, in `canvas.glsl`: all of them are read when `main()` begins. If it refused any other, the game would not
close: what that shader draws would be missing, and its text would be in `LocalState\sombreadores-rechazados`. To try one, put it as a
`.gdshader` in `LocalState\sombreadores-a-probar`: the engine draws it on starting, in each of the ways Godot draws in 2D, and its log
says which ones were refused.

## When the console takes the GPU away

Now and then, if the game is opened when another copy of it has just been closed —coming back from Home, or updating it—, the console
takes the GPU away from it some 5 seconds later. Sometimes it just stops moving on; others, the driver gives it up for lost
(`0x887a0005` or `0x887a0007`). The cause is not known, and it is not this game's: it was measured with others on the same two consoles.
**With this one it has not been seen**: not once in 125 openings on a Series S and 121 on a Series X, counting the ones that come back from Home.

**What the game does.** A thread watches for it. If the GPU is given up for lost, it knows at once; if nothing moves, in 12 seconds. Then
it opens again by itself, waiting 4 seconds before touching the GPU, and goes back to where you were. If it happened twice in a row it
would close, so as not to go round in circles.

**What makes it rarer.** Not starting an image until the console has shown the one before. It is also what keeps the controller's
response short, as the next section tells.

## One image waiting, and no more

The console takes an image each time the screen changes, and gives a notice when it does. The engine waits for that notice before starting
the next one, so that there is never more than one waiting: from reading the controller to the screen it takes 33 milliseconds, two changes
of the screen.

**In 1.0.0, if the notice took more than 100 milliseconds, the next image went ahead without it.** The notice came later, and was one too
many: from then on two images waited instead of one, and everything was seen 17 milliseconds later, until the game was closed. It happened
above all on coming back from Home, and it added up.

**Now an image is not drawn without its notice.** If none comes in a whole second, one goes ahead all the same, in case the notice was lost.
And if there is still one too many for twenty images in a row, the engine uses up the notice that is left over, and the queue goes back to
one.

Measured on 2027-01-01. What the controller and the television add is not counted:

| From reading the controller to the screen | Series S | Series X |
|---|---|---|
| Just opened | 33 ms | 33 ms |
| 1.0.0, after going out to Home and coming back six times | 50 ms | 33 ms |
| 1.0.1, after the same | 33 ms | 33 ms |

## Going back to where you were

Going out to Home does not always end the game. If you come back to it through the guide —the **Xbox** button, down to the game, and
**A**—, it goes on where it was. But if you open it again from Dev Home, or open another game in between, the console ends it, without
warning it in time to save, and the game only saves on the map. So `Xbox.gd` keeps where you are, once a second and also when the game loses
the screen:

1. The level, the last firm ground the first player stood on, the coins, the lives, the time, the points, what each one had on, their
   Yoshis, how many players there are and which controller each one has.
2. It goes to `xbox\seguir-0.dat` and `xbox\seguir-1.dat`, in turns and each with its checksum, so that there is always a whole one.
   **Your saves are not written.**
3. On opening it again, the game loads that level, puts everything back in its place and pauses. You decide when to go on.

**What you do not get back** is the rest of the level: enemies and blocks are as when it begins.

**To the beginning of the level**, and not to the spot, in the ones that move on by themselves, in some fights against bosses, and if you
had not stood on firm ground yet.

**When it does not go back.** If you went out from the title, from **ONLINE** or from a level of your own; if you hold **B** while it
opens; or if the game has closed twice in a row while trying.

## Keyboard, controller, counter and renderer

- **The keyboard.** Nobody filled in Godot's key table (`KeyMappingWindows::initialize()`), and without it no key is known. Now the ones of a
  USB keyboard reach the game, and in a text field **A** brings up the console's own keyboard and **B** leaves it.
- **The frame counter** shows the images per second and the speed of the game. **R3** takes it away and puts it back.
- **The renderer** is Godot's *Mobile*. On a PC the game uses *Compatibility*, which goes on OpenGL, and the console only has
  Direct3D 12. The images come out the same.

## How it runs

Measured on 2026-12-27, at 1920×1080:

| | Xbox Series S | Xbox Series X |
|---|---|---|
| Playing, also in Star Road 1 and with four players | 59.9 FPS | 59.9 FPS |
| The picture that takes the longest, in each of the 199 levels | 25 ms, median; the worst of all, 47 | 24 ms, median; the worst of all, 47 |
| Loading a level | 0.5 s, median; 1.5 at most | 0.5 s, median; 1.3 at most |
| From opening it to its first screen | 7.4 to 7.8 s | 7.5 s |
| From opening it to the spot where you left it | 9.5 s | 9.5 s |
| Memory | 177 to 259 MB | 155 to 196 MB |

The first time of all, with nothing saved yet, it takes some 13 seconds to show its first screen. The first level after opening the game
takes 2 to 2.5 seconds, because it loads what all of them share. On a Series S there is now and then one picture of half a second, almost
always in the first ten seconds: it is the console's, and it was measured the same with other games.

## What it leaves on the console

In `LocalState`, which the portal's **File explorer** shows:

| | |
|---|---|
| `SuperMarioWorldRemastered\` | Everything of the game's: `baserom.sfc`, your saves in `Saves\`, with their achievements inside, the settings in `settings.cfg` and the levels of your own in `CustomLevels\` |
| `SuperMarioWorldRemastered\xbox\` | What it needs to go back to where you were |
| `recipes\` | The shaders' recipes. They can be removed: they are made again as you play |
| `uwp_boot.log` and `uwp_boot.prev.log` | What the engine and the game said on the last start, and on the one before. Every ten seconds, a line that starts with `fps:` |
| `uwp_diag.log` | When the console opened the game and when it put it away |
| `crash_trace.log` | Where the game was if it crashed, or if it stopped for more than 3 seconds |

## Switches for testing

They are words in a text file, `LocalState\options.txt`, separated by spaces. Without it, everything is as it should be:

| Word | What it does |
|---|---|
| `sin-recetas` | Does not use the shaders' recipes |
| `recetas=3` | How many threads make them. One, if nothing is said |
| `sin-espera` | Starts each image without waiting for the one before |
| `espera=50` | How long it waits for it before leaving an image without drawing, in milliseconds. 100, if nothing is said |
| `stall=stop` or `stall=lost` | Makes the GPU stop, or be lost, once, to see the game open again |
| `mando-de-prueba` | Presses what `LocalState\mando.txt` says, as on a controller: `menu:120 espera:800 derecha+b:2000 a`. The other three players, `mando2.txt` to `mando4.txt` |
| Any that starts with `--` | Is passed to the game, as an argument |

And `LocalState\renderer.txt`, with the word `forward_plus`, changes the renderer.

⚠ Do not use `keep`, which the Xbox support has for keeping what is compiled: here the game no longer opens. `nokeep` undoes it.

## How this was verified

**The recipe.** On 2026-12-27, with 1.0.0, the whole guide was followed from an empty folder, copying its commands one by one, up to a new
game on a Series S: downloading, building, putting the game together, the package, the seed, installing it, giving it the ROM, updating it
and removing it. What is done in the portal was done with the same requests its page sends, not from a browser. On 2027-01-01, with 1.0.1, it
was followed again from an empty folder, up to the signed package, and also from one that had 1.0.0.

**The engine is the one that was tried.** The engine that came out of the guide has, function by function, the same code as the one that was
tried on both consoles: 175,999 names, all of them in the same place. All that changes is the addresses of data, because the folder it was
built in is another one. And of the 6,064 files of the game, all that changes is the numbers Godot puts at random every time.

**On the consoles, 1.0.1.** Its engine only changes in [how an image waits](#one-image-waiting-and-no-more), and that is what was tried
again, on both: opening the game eight times, going out to Home and coming back six, and a notice lost and an image too many, made on purpose.
Also updating it over the version before: the saves and the settings, the same byte for byte. With a controller, one person has played it on a
Series S: a minute in *Yoshi's Island 3*, at 60 FPS.

**On the consoles, 1.0.0:**

| What was checked | Series S | Series X |
|---|---|---|
| Played with a controller by a person | Yes, for some 9 minutes | Yes, for some 4 minutes |
| With a simulated controller: a new game, the introduction, the map, playing, the pause, saving and loading | Yes | Yes |
| Entering all 199 levels, one by one, and comparing each picture with the one of the PC | Yes | Yes |
| Every page of **OPTIONS**, **CUSTOM LEVELS** with nothing in it, going into **ONLINE** and out, the credits and the epilogue | Yes | Yes |
| The seven maps, the scenes of the castles, the dragon coins, and the effects when going in and out of a level | Yes | Yes |
| Four players, through the menus and playing | Yes | Yes |
| Going on with a save brought from the PC | Yes | Yes |
| Going out to Home and coming back to the same spot | 14 times: swimming, and with four players | 21 times: in the map, in a level, swimming, and in a hurry |
| Opening it with **B** held down: the title | Yes | Yes |
| The GPU stopped and lost, on purpose: it opens again by itself, in the same spot | Yes | Yes |
| Updating it: the saves, the settings and the ROM, the same byte for byte | Yes | Yes |
| Playing with only the keys of a keyboard, sent from the PC | Yes | Not tried |

**Not tried on either:** finishing the game, several real controllers, a real USB keyboard, levels made by others, and playing online.
