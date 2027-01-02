# Changelog

All notable changes to this recipe. Dates are `YYYY-MM-DD`.

## 1.0.2 — 2027-01-01

Nothing changes in the recipe: only the documentation does. Coming from 1.0.1, there is nothing to do.

### Changed

- **1.0.1 has been played with a controller**, on a Series S: a minute in *Yoshi's Island 3*, at 60 FPS, and it goes well. The documentation used
  to say that nobody had.

## 1.0.1 — 2027-01-01

Only the engine changes. To have it, pull the recipe and build again, as in
[docs/INSTALL.md](docs/INSTALL.md#10-update-it-or-remove-it): the saves, the settings and the ROM stay.

### Fixed

- **After coming back from Home, everything was seen later until the game was closed.** If the console took more than a tenth of a second
  to say that it had shown an image, the next one went ahead without waiting, and stayed in the queue for good. On a Series S, after going
  out and coming back six times, it took 50 milliseconds from reading the controller to the screen. Now an image is not drawn until the
  console says so, and it takes 33 on both consoles: [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md#one-image-waiting-and-no-more).

### Changed

- The documentation said that going out to Home always ends the game. It does not, if you come back to it through the console's guide.
- `espera=`, one of the switches for trying things, now says how long it waits before leaving an image without drawing.

### Verified before release

- The guide, from an empty folder, up to the signed package; and updating a folder that had 1.0.0. The engine that comes out has the same
  functions, in the same places, as the one that was measured on both consoles.
- On both: opening it eight times, going out to Home and coming back six, and a notice lost and an image too many, made on purpose. It is
  always back at 33 milliseconds.
- Updating over the version before, on both: the saves and the settings, the same byte for byte.
- **Not verified:** playing it with a controller in someone's hands, and a screen at 120 Hz.

## 1.0.0 — 2026-12-27

First release, for Super Mario World Remastered Plus 1.2.

### Included

- `patches/01-xbox-support.patch`: the support for the Xbox of sjb9999/xbox-engine-test, moved from Godot 4.7.1 to 4.7.2.
- `patches/02-smw-remastered.patch`, `src/pipeline_recipes.cpp` and `.h`: what the engine needed on top of it. Refusing the kind of texture
  that loses the GPU, the shaders ready on every start, opening again if the console takes the GPU away, the keyboard, and a line in the
  log every ten seconds with how it runs.
- `patches/03-game.patch` and `src/Xbox.gd`: what the game needed. Going back to where you were, drawing only the blocks that are seen, a
  frame counter, and the text of its credits.
- `tools/`: from an empty folder to a signed package, with no path to edit.
- `package/Package.appxmanifest`, and documentation in English and Spanish.

### Verified before release

- The whole guide, from an empty folder, copying its commands one by one, up to the game on a Series S, with the seed and an update on
  the way. What is done in the console's portal was done with the same requests its page sends, not from a browser.
- The engine that comes out has the same functions, in the same places, as the one that was tried on both consoles, and the game has the
  same files.
- Played with a controller on a Series X and on a Series S, a few minutes on each.
- All 199 levels, the maps, the menus, the credits and four players, on both, with a simulated controller.
- A save brought from the PC, going out to Home and coming back to the same spot, and updating without losing the saves, the settings or
  the ROM.
- **Not verified:** see the list in [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md#how-this-was-verified).
