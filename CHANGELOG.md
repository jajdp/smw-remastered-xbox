# Changelog

All notable changes to this recipe. Dates are `YYYY-MM-DD`.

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
