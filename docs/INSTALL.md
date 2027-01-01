# Building and installing it

*(Español: [INSTALL.es.md](INSTALL.es.md))*

From an empty folder to the game on the console. It was followed that way, with the commands on this page, before publishing it.
Steps 2, 3, 4 and 6 take about 12 minutes on a 24-thread PC, and most of that needs nobody in front.

## 1. What the PC needs

| | |
|---|---|
| **Windows** | 10 or 11, 64-bit, and some 4 GB free on the drive you build on |
| **[Git](https://git-scm.com/downloads/win)** | Any recent version |
| **[Python](https://www.python.org/downloads/windows/)** | 3.9 or newer |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Community is enough, and free. In its installer: the **Desktop development with C++** workload, and under **Individual components**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), which its search box finds by name |
| **Your own ROM** | *Super Mario World* for the Super Nintendo, not the one inside *Super Mario All-Stars*. Any of [these](DEPENDENCIES.md#the-roms-it-takes) |

If something is missing, the scripts stop at once and say what.

**Every command on this page goes in the same place:**

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From the folder made for this, `C:\smwr`.

## 2. Download everything

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. These lines make the folder, `C:\smwr`, and go into it.

```powershell
mkdir C:\smwr
cd C:\smwr
git clone https://github.com/jajdp/smw-remastered-xbox
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\preparar.ps1
```

The folder can be another one, as long as its path is short and **has no spaces or accented letters**.

`preparar.ps1` brings the engine and the game's code, puts the Xbox support and our changes in them, and downloads Godot's editor, which
is what puts the game together, and what it takes to build the engine. It takes about 4 minutes: it is some 250 MB.

**It worked if** it ends with a green line, `todo listo en C:\smwr`. If it is cut halfway, run it again: what is already there is
left alone.

## 3. Build the engine

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smwr` (type `cd C:\smwr` first).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\compilar.ps1
```

It takes about 6 minutes on a 24-thread PC, and longer the fewer it has. It runs at low priority, so the PC stays usable.
What it is building shows up in `registros\compilar.log`. If it is cut, run it again: it goes on from where it was.

**It worked if** the last line is `listo: C:\smwr\motor\bin\godot.windows.template_release.x86_64.exe`.

## 4. Put the game together

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smwr` (type `cd C:\smwr` first).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\juntar.ps1
```

Godot's editor gets the pictures and the sounds ready and puts it all in one file, without opening any window. It takes about 2 minutes.

**It worked if** it ends with `listo: C:\smwr\paquetes\game.pck`, some 61 MB.

## 5. The certificate

A console only installs signed packages, and the signature is yours. **Once and never again**, create a certificate:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

It stays in your Windows user, and the console does not need a copy.

## 6. The package

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smwr` (type `cd C:\smwr` first).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**It worked if** it ends with `listo: C:\smwr\paquetes\SMWRemasteredPlus_1.0.0.0_x64.msix`, some 71 MB. Next to it, it
leaves `Microsoft.VCLibs.x64.14.00.appx`, Microsoft's C++ libraries, which the console asks for. If you already had certificates of
your own it stops and lists them: pick one with `-Certificado 'CN=My Xbox packages'`.

⚠ That package has the game inside, with Nintendo's pictures and music: it is for your consoles, not for sharing.

The package comes out with plain images: the letters SMW on a blue background. To use your own, see [ASSETS.md](ASSETS.md).

## 7. Install it

The console has to be in **Developer Mode** ([how to turn it on](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**with a profile signed in**, and with its portal enabled: in **Dev Home**, on the **Home** tab, **Remote Access Settings**,
tick **Enable Xbox Device Portal** and set a user name and a password. Dev Home shows the address there.

1. On the PC, open that address in a browser: `https://`, the console's numbers and `:11443` at the end. The browser warns that
   the site is not trusted, because the certificate is the console's own: go on anyway, and type that user name and password.
2. On **Home**, under **My games & apps**, press **Add**.
3. Choose `C:\smwr\paquetes\SMWRemasteredPlus_1.0.0.0_x64.msix` and press **Next**.
4. As a dependency, choose `C:\smwr\paquetes\Microsoft.VCLibs.x64.14.00.appx`, and press **Start**.

**It worked if** **Super Mario World Remastered Plus** shows up in that list. If the console says there is no room, see
[that section](#if-the-console-says-there-is-no-room).

## 8. Give it your ROM

The game takes nothing out of it: it only checks that you have it. Without it, it does not start.

1. On the PC, make a copy of your ROM and call it `baserom.sfc`.
2. On the console, open **Super Mario World Remastered Plus**. The first time the screen stays black for some 13 seconds, and then it asks
   for that file. Leave it open: opening it is what creates its folder.
3. In the portal, **File explorer** → **LocalAppData** → the folder that starts with `SMWRemasteredPlus` → `LocalState` →
   `SuperMarioWorldRemastered`. Choose `baserom.sfc` there and press **Upload**.
4. On the console, press **A**.

**It worked if** it says so and the title comes up. The ROM stays there: updating the game does not ask for it again.

## 9. Play

| What | Xbox controller |
|---|---|
| Move, crouch and look up | The D-pad or the left stick |
| Jump, and accept in the menus | **A** |
| Run, grab, use the flower or the cape | **X** or **Y** |
| Spin jump | **RB** or **RT** |
| Dive, if you turn it on in **OPTIONS** | **LT** |
| Drop the reserve item | **View** |
| Pause | **Menu** |
| Go back in the menus | **B** |
| In **OPTIONS**: change page, and apply | **LB** and **RB**, and **Menu**. ⚠ Going out with **B** without applying keeps nothing |
| (the port's own) Frame counter | Click the right stick, **R3**. It starts turned on, at the bottom left |

- **Saving:** the game saves by itself on finishing a level, and on the map with **Menu** → **SAVE GAME**.
- **Two to four players:** **PLAY GAME** asks **HOW MANY PLAYERS?**, and then each one presses a button on their own controller. With the
  game already begun, on the map, **Menu** → **PLAYER SETUP**.
- **ONLINE** is made for a mouse: with a controller you can open it and leave it with **B**, but not get to its fields.
- **Going out with the Xbox button:** the game waits, and if you come back to it through the guide —the **Xbox** button again, down to the
  game, and **A**— it goes on where it was. If you open it again from Dev Home, or open another game in between, the console closes it. But
  then it goes back by itself, in some 10 seconds, **to where you were, and paused**: the same level and the same spot, with your coins,
  lives, time and points, what you had on, and the other players with their controllers. Holding **B** as it opens takes you to the title.
  In a level that moves on by itself, it goes back to the beginning of that level.
- **Your saves** are the game's own, and nothing of the above touches them. The ones from the PC work here too: they are the files in
  `%APPDATA%\SuperMarioWorldRemastered\Saves\Super Mario World`, and they go in the same place inside the folder of step 8, with the game
  closed.

## 10. Update it, or remove it

**A new package**, with new images or because this recipe has changed: `git -C smw-remastered-xbox pull`, then steps 2 (only its
last line), 3, 4 and 6 again, with the version one higher each time — the console refuses a different package with the same number, and a
lower one. Close the game and install it on top, as in step 7: the saves, the settings and the ROM stay.

**Remove it from the console**: in Dev Home, on the game, the **View** button and **Uninstall**. ⚠ It takes **your saves** with it:
they are in `LocalState\SuperMarioWorldRemastered\Saves`, and the portal's **File explorer** lets you download them first, one file at a
time. The settings are `settings.cfg`, next to it.

**From the PC**: delete `C:\smwr`. And the certificate, if you do not want it for anything else: in `certmgr.msc`,
under **Personal**, and the copy Windows leaves under **Intermediate Certification Authorities**.

## If the console says there is no room

A program's first installation goes through a part of the console of only 5 GB, which everything you install shares. When it is almost
full it answers `There is not enough space on the disk` (`0x80070070`), however much is free elsewhere. Updates go somewhere else. So a
minimal package goes in first, the **seed**, and then the real one, which by then is an update:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smwr` (type `cd C:\smwr` first).

```powershell
powershell -ExecutionPolicy Bypass -File smw-remastered-xbox\tools\empaquetar.ps1 -Version 0.9.0.0 -Semilla
```

Install `C:\smwr\paquetes\SMWRemasteredPlus_0.9.0.0_x64-semilla.msix` as in step 7, do not open it, and do step 7 again with the
real package.

## When it goes wrong

| What you see | What it is |
|---|---|
| `A Visual Studio 2022 le falta: …` | That component is not installed: add it with the Visual Studio Installer |
| `Falta Python 3.9 o más nuevo` | There is no Python, or it is an old one. A new Windows has a `python` that only opens the Store: that is not it |
| `La carpeta … lleva espacios, eñes o acentos` | The engine cannot be built from such a path, with spaces or accented letters: use another folder, such as `C:\smwr` |
| A step that starts with `preparar-` fails, or `No se ha podido bajar …` | There is no connection, or it was cut. Run it again |
| `compilar` fails, and its log speaks of memory (`C1060`, `C1002`) | The PC has run out of it: do step 3 again with `-Hilos 4` at the end |
| `juntar-` fails | The file it names, in `registros`, says why. If the antivirus has removed something, do step 2 again |
| The console rejects the package, or installs it and it is still the old one | The version did not go up: step 6 with a higher `-Version` |
| The game is installed, and opening it does nothing | Nobody is signed in on the console: it happens after every restart |
| It keeps asking for the ROM | The file is not called `baserom.sfc` —Windows hides the last letters of the names: look out for `baserom.sfc.sfc`—, it is not in `SuperMarioWorldRemastered`, or it is a version the game does not know: [these are the ones it does](DEPENDENCIES.md#the-roms-it-takes) |
| The picture freezes a few seconds after opening it, or the game opens twice | The console has taken the GPU away from it. Wait without touching anything: it notices in some 12 seconds and opens again by itself ([why](HOW-IT-WORKS.md#when-the-console-takes-the-gpu-away)) |

What the game says about itself is in `LocalState\uwp_boot.log`, and what it said the time before, in `uwp_boot.prev.log`.
