# Deathtrap Native 50

Current version: **0.0.245**

<p align="center">
  <a href="https://youtu.be/U1RjdVP49TQ"><img src="https://img.shields.io/badge/Watch_the_gameplay_demo-YouTube-FF0000?style=for-the-badge&amp;logo=youtube&amp;logoColor=white" alt="Watch the gameplay demo on YouTube"></a>
  <a href="https://discord.gg/JeMdHz4Np"><img src="https://img.shields.io/badge/Join_the_community-Discord-5865F2?style=for-the-badge&amp;logo=discord&amp;logoColor=white" alt="Join the Deathtrap Native 50 Discord community"></a>
  <a href="https://ko-fi.com/utkiduck"><img src="assets/ko-fi-support.png" alt="Leave an optional tip for Deathtrap Native 50 on Ko-fi" height="28"></a>
</p>

<p align="center">
  <img src="assets/deathtrap-native50-banner-v0.0.245.png" alt="Deathtrap Native 50 v0.0.245. Red Lotus advances toward a ratman on a bridge in Inversion" width="960">
</p>

Deathtrap Native 50 is a free, unofficial modernization patch for the original
32-bit Windows release of *Ian Livingstone's Deathtrap Dungeon* (1998), now
supporting both Windows and Steam Deck. It raises the unique rendered output
from roughly 16.7 FPS to approximately 50 FPS without speeding up simulation,
and adds modern camera, input, controller, first-person and audio improvements.

The patch was developed using OpenAI Codex under human direction and was
validated through extensive manual playtesting and automated tests.

Compatible with the
[Steam release of Deathtrap Dungeon](https://store.steampowered.com/app/245010/Deathtrap_Dungeon/)
and the English, French, German and Italian GOG releases. These versions have
been tested on Windows 11.

The release already includes the Deathtrap-specific widescreen layer and the
tested graphics configuration for both platforms. Windows uses the bundled
dgVoodoo runtime; Steam Deck renders through Proton/DXVK and requires no custom
Launch Options. There is no separate graphics wrapper to download or configure.

This project is not affiliated with or endorsed by Square Enix, Eidos
Interactive, Asylum Studios, Ian Livingstone or the developers of dgVoodoo.
It includes new menu artwork and the optional E3 heroine reconstruction as a
resource delta. It does not include original game archives, game executables
or soundtrack files. The original resources are read from your own installation.
Required wrapper runtime files are redistributed under their published terms.

## Highlights

- Approximately 50 FPS native presentation while preserving the original game
  speed, AI, combat, collision, animation and audio clocks.
- Full Steam Deck support through SteamOS, Proton/DXVK and the standard Steam
  Input Gamepad layout, with automatic button mapping and Deck-tuned vibration.
- True Hor+ widescreen gameplay with correctly scaled and positioned 4:3 HUD,
  menus and movies, including the original run/stamina bar.
- DPI-correct borderless presentation by default, plus an INI-selectable
  centered window with an exact client size.
- Freely controlled modern third-person orbit camera for mouse and right stick,
  with collision handling and support for the game's authored camera shots.
- Camera-relative Xbox-compatible controller movement with faster, more
  responsive turning while retaining the original animation and collision.
- Separate left-stick zones for turning in place, walking and running, with
  cautious camera-relative movement on LB. The default **Standard** layout
  puts side-steps on RB and spellcasting on B.
- Optional [RicViper gamepad layout](docs/RICVIPER-CONTROLS.md) with a movement
  modifier on B, spellcasting on RB, quick healing and weapon recall.
- Full controller support in gameplay, menus, loading screens and movies,
  including menu navigation and a right-stick pointer.
- Radial inventory selector with the game's own icons for melee, ranged,
  spell/shield and potion/charm categories.
- Optional starting loadouts for nine levels in **New Game**. Select a level,
  then click the loadout line or press **Tab** to switch from **Original** to
  **Level preset**. Spire always uses the original starting inventory.
- Quake-style slow motion while keyboard selectors or controller radial wheels
  are open; camera control and selector input remain responsive at full rate,
  including in first person.
- Event-driven controller vibration for attacks, hits, blocking, parries,
  spells, ranged shots, healing, landing, damage, death and radial selection.
- Original Tab/R3 first-person camera plus a separate body-visible immersive
  first-person view on F10/L3.
- Full-speed lateral and diagonal movement in immersive first person on both
  keyboard and controller.
- Physical-mouse camera control, mouse attack/parry and mouse-wheel melee
  weapon selection.
- Correct soundtrack playback and routing across the Steam and supported GOG
  releases, with reliable pause/resume that preserves the current position.
- Safe saving at stable grounded positions through the original menu, slots
  and save-file format; the original authored save points remain available.
- Two-page in-game keyboard rebinding for all twenty gameplay and patch
  actions, with modern defaults and support for the function keys.
- Game-language keyboard labels and hardware captions, with the original
  accented font glyphs preserved in rendered menus and gameplay messages.
- Localized selected-item names in controller radial selectors, and a smooth
  third-person camera return behind the character with `Y`.
- A dedicated Native 50 settings book in Setup, with saved modern/tank movement,
  independent camera X/Y inversion, persistent-body and wound-visibility options.
  A second page controls selector slow motion, selection world speed and the
  gameplay interface scale (75-150%), including health, inventory, messages,
  selectors and running/status bars.
- Optional persistent enemy bodies that retain dismemberment without delaying
  item drops or encounter progression.
- A choice to load the latest save from the current level run or restart after
  death; levels without an eligible checkpoint restart automatically.
- Ordinary attacks while keyboard or controller item selectors are open.
- An optional E3 1997 heroine reconstruction with immediate model switching;
  Original is selected by default and original game archives stay untouched.
- Reworked E3 anatomy, fitted chain attachments and painted skin, leather and
  armor textures, including injury and team variants.
- Longer gameplay prompts and safe automatic per-launch support logs.

See the [user-facing changelog](CHANGELOG.md) for the complete consolidated
list of changes from the original Steam release.

## Enable the E3 heroine

Install the complete release ZIP, then open **Setup → Native 50** and set
**Heroine model → E3 1997**. The change is saved and applies immediately,
including during a level. Choose Red Lotus to play as the heroine.
**Original remains selected by default.** To switch back, select Original
on the same page. This is a reconstruction from surviving references,
rather than a recovered original E3 model file.

The installer supplies `native50-e3-model.n50p` beside `DD_CD.EXE`. The first
launch creates a small local cache using your installed game; no separate
model download or replacement of `ASYLUM/DUNGEON.BOX` is needed. If you prefer
editing settings with the game closed, set `E3Heroine=1` under `[Models]` in
`deathtrap_native.ini`; `0` restores Original. This works on Windows and
Steam Deck.

## Support the project

Deathtrap Native 50 and all of its downloads and features are completely free.
If you find this already-published patch useful, you may leave an optional tip
through [Ko-fi](https://ko-fi.com/utkiduck).

Tips do not unlock downloads, features, support, rewards, or access to future
work.

[![Support this project on Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/utkiduck)

## Compatibility

The current release supports:

- the [Steam release, App ID `245010`](https://store.steampowered.com/app/245010/Deathtrap_Dungeon/);
- the English, French, German and Italian GOG releases on Windows;
- Windows 10 or 11 x64;
- Steam Deck with SteamOS, Proton and Gaming Mode;
- the original 32-bit game process;
- the tested game binaries below, or another build with a compatible internal
  layout;
- the tested Deathtrap Dd7to9 native-canvas layer feeding the bundled,
  unmodified dgVoodoo2 2.86.2 x86 D3D9 runtime and D3D11 backend on Windows,
  or Proton/DXVK directly on Steam Deck.

| File | Release | Tested SHA-256 |
|---|---|---|
| `Dungeon.dll` | Steam / GOG English | `95FE9CE0FFF387F00704548F152E4340815213FCB3833DBE1B5C42871E7D2E56` |
| `Dungeon.dll` | GOG French | `CA58E0AF445B1EB66B7B7653D71371D81E4B03DD5BDB2F82AE01C0A2E499C0FA` |
| `Dungeon.dll` | GOG German | `83F7E98973A497358EB8E51EA844A803F9AFE3E255A3C680E12058E0679D1D3B` |
| `Dungeon.dll` | GOG Italian | `1FBF70AB094C8E767FEF5EDE13FF1FF0D94D5E887645E5F9A401F84C1C228747` |
| `DD_CD.EXE` | Steam / GOG English / GOG French / GOG Italian | `0C644A00E62652E046C5DAD2960F0F6C8C1998F4CA065780FBD7811D9908BF1F` |
| `DD_CD.EXE` | GOG German | `4CD498274D32392EA11864616C44241BE3624748B3D16E88D6DF9330A8C9497F` |

These hashes are compatibility fingerprints, not an installation lock. The
installer warns when neither tested profile matches and continues. Other
releases, fan patches and modified executables have not been verified and may
work partially, fail to activate, crash or corrupt game state. The DLL retains
a structural safety check before applying fixed-address hooks.

[dxwrapper](https://github.com/elishacloud/dxwrapper) supplies the
Deathtrap-specific Dd7to9 layer used by the widescreen renderer. Its local
D3D9 output is handled by the unmodified x86 `D3D9.dll` from
[dgVoodoo2](https://github.com/dege-diosg/dgVoodoo2) 2.86.2. dgVoodoo remains
the final D3D11 backend on Windows. The Steam Deck installer instead sends the
D3D9 output directly to Proton/DXVK.

## Download and verification

Published builds include a standalone Windows EXE installer and a complete ZIP
through GitHub Releases. Download the EXE for the recommended Windows setup,
or the ZIP for Steam Deck and the alternative Windows script installer.
The release SHA-256 file covers both downloads; the ZIP also contains
`SHA256SUMS.txt` for its individual files.

The ZIP can be extracted directly into the game directory. Runtime files are
kept in `payload` so extracting an update cannot overwrite the installed patch
before `INSTALL.cmd` creates its rollback copy:

```text
INSTALL.cmd
INSTALL-DECK.sh
install.ps1
README.txt
CHANGELOG.txt
SHA256SUMS.txt
THIRD_PARTY_NOTICES.txt
LICENSE.txt
payload/
  DINPUT.dll
  native50-e3-model.n50p      reconstructed model delta
  deathtrap_native.ini
  keys.cfg
  dxwrapper.ini
  dgVoodoo.conf
  dxwrapper/
    DDraw.dll                Deathtrap native-canvas Dd7to9 stub
    dxwrapper.dll            Deathtrap native-canvas implementation
  dgVoodoo/
    D3DImm.dll               dgVoodoo 2.86.2 x86
    D3D9.dll                 dgVoodoo 2.86.2 x86
optional/
  dgVoodoo-General.png       visual reference for the General tab
  dgVoodoo-DirectX.png       visual reference for the DirectX tab
source/
  dxwrapper/
    README.md                 exact base and reproduction instructions
    deathtrap-dxwrapper.patch Deathtrap-specific source modifications
```

`THIRD_PARTY_NOTICES.txt` is required by the licences of code statically linked
into `DINPUT.dll`; it is part of the minimal distributable package. Copying only
`payload/DINPUT.dll` is not a complete installation because the patch also
requires its configuration and additional native bindings in
`ASYLUM/keys.cfg`.

## Installation

Download `Deathtrap-Native-50-0.0.245-Setup.exe` for Windows. Close the game,
run the installer, select the folder containing `DD_CD.EXE`, and
choose **Install**. The EXE contains the complete Windows patch, preserves
current Native 50 preferences by default, and creates a rollback copy before
replacing files. It requires neither PowerShell nor .NET. Windows 7 is an
installer build target; neither the installer nor gameplay has been tested on
a real Windows 7 system, and patch operation on that OS is not guaranteed.
The ZIP and `INSTALL-DECK.sh` remain available for Steam Deck.

### Updating without losing preferences

Run Setup, INSTALL.cmd or INSTALL-DECK.sh as usual. Each installer keeps
the values of supported settings in `deathtrap_native.ini`, including the
heroine model, controls, window size and vibration. New options get release
defaults. The installer also carries over the internal resolution scale (2–4),
VSync settings, frame limit, FPS counter and logging preference in
`dxwrapper.ini`. The patch supplies the required compatibility settings.
Previous files, including custom comments, are backed up under `back`.

To restore defaults, clear **Keep my game and graphics preferences when
updating** in Setup, run `install.ps1 -ResetSettings` or use
`bash INSTALL-DECK.sh --reset-settings`. On Deck, explicit `--width` and
`--height` override the saved size even when keeping other preferences.

### Windows ZIP installation

**No separate dgVoodoo download or setup is required.** The release already
contains the tested dgVoodoo 2.86.2 x86 runtime and graphics configuration.

For the alternative Windows script installation:

1. Close the game.
2. Extract every file from the Deathtrap Native 50 release ZIP directly beside
   `DD_CD.EXE`, preserving the included `payload` directory.
3. Double-click `INSTALL.cmd` once.
4. Start Deathtrap Dungeon normally through Steam or `DD_CD.EXE`.

`INSTALL.cmd` checks the game,
backs up any existing patch, dgVoodoo, control and rendering files, and then
installs the complete tested setup.

On a fresh installation, Setup detects the current primary monitor in physical pixels (not
DPI-scaled logical pixels) and records that size in `deathtrap_native.ini`.
The default `borderless` mode uses a desktop-sized borderless window without
switching the monitor's physical video mode. The native-canvas layer creates
one aspect-correct world target, 1800 pixels high at the default internal scale
of 3, expands only 3D gameplay to the monitor aspect and keeps menus, movies
and the complete HUD in their original proportions.

dgVoodoo stays windowed and leaves resolution `Unforced`, so it does not scale
that canvas a second time. The tested profile enables 8x MSAA, 16x anisotropic
filtering, automatic mipmaps and VSync.

### Steam Deck

Steam Deck can run the complete Native 50 experience, including the modern
camera and controls, widescreen rendering, controller-aware menus and
selectors, the intended approximately 50 FPS presentation and every other
improvement included in the Windows release. For comfortable play, use the
standard Steam Input **Gamepad** layout rather than a keyboard-and-mouse
template.

1. Start Deathtrap Dungeon once through Steam, then close it. This creates the
   Proton prefix used by the installer.
2. Choose one installation layout:
   - extract the complete ZIP anywhere and run `bash INSTALL-DECK.sh`; the
     purchased Steam copy is found from App ID `245010`;
   - extract the complete ZIP directly into the directory containing
     `DD_CD.EXE` and run the same command for an in-place installation;
   - use a custom location with
     `bash INSTALL-DECK.sh --game-dir "/path/to/Deathtrap Dungeon"`.
3. In Gaming Mode, open the game's Controller Settings and select the standard
   Steam Input **Gamepad** layout. Native 50 is configured for gamepad play and
   maps the Deck buttons automatically; no manual per-button bindings are
   required.
4. Start the game normally through Steam. No custom Launch Options are needed.
   Play in Gaming Mode so the built-in controls are exposed through Steam
   Input.

The Deck installer locates Steam App ID `245010`, validates the same game and
runtime files as the Windows installer, and creates a timestamped rollback
copy before writing anything. It installs Native 50 and the Deathtrap Dd7to9
layer, then sends D3D9 directly to Proton/DXVK. It deliberately backs up and
removes local `D3D9.dll`, `D3DImm.dll` and `dgVoodoo.conf` files because the
extra dgVoodoo translation used on Windows causes hangs or black-frame
flashing under Proton. It configures only this game's Proton prefix and does
not edit Steam's user configuration or global Proton settings. The Deck path
keeps clear-on-flip enabled to erase untouched fog and portal pixels, while a
Native 50 flip policy hides only the internal page-restore presentation. This
preserves the intended ~50 FPS cadence without exposing stale scene pages.
The default vibration output gain is 300% on Deck and 100% on Windows.
Individual motor values saturate safely at XInput's maximum.

The built-in Deck display defaults to `1280x800`. For an external display
or an explicit Gamescope resolution, pass both dimensions, for example:

```sh
bash INSTALL-DECK.sh --width 1920 --height 1080
```

`--game-dir` must point to the game directory that contains the original
`DD_CD.EXE`, not to the extracted patch directory. Quote paths containing
spaces. Steam libraries registered with Steam, including normal microSD
libraries under `/run/media/deck`, are detected automatically. For a manually
copied game or another nonstandard location, use for example:

```sh
bash INSTALL-DECK.sh \
  --game-dir "/run/media/deck/GAMES/Deathtrap Dungeon"
```

Most users do not need `--compat-data`. If the App ID `245010` Proton prefix is
also stored outside every detected Steam library, pass the exact compatdata
directory whose `pfx` subdirectory already exists:

```sh
bash INSTALL-DECK.sh \
  --game-dir "/run/media/deck/GAMES/Deathtrap Dungeon" \
  --compat-data "/run/media/deck/CUSTOM/steamapps/compatdata/245010"
```

Launch the game through Steam once before using either form so the Proton
prefix and its registry have been created.

### Display mode and window size

The presentation mode is controlled only by the installed
`deathtrap_native.ini`. For example, on a 2880x1800 primary monitor the
installer uses these initial values

```ini
[Display]
Mode=borderless
WindowWidth=2880
WindowHeight=1800
```

- `Mode=borderless` is the default. It fills the current monitor without an
  exclusive-fullscreen mode switch; `WindowWidth` and `WindowHeight` do not
  limit its size.
- `Mode=windowed` creates a centered framed window whose client area is exactly
  `WindowWidth` by `WindowHeight`. For example, use `1280` by `720` for a
  720p window.

On first install the window dimensions default to the detected
primary-monitor resolution. They therefore also provide a sensible starting
size if the user later changes `Mode` to `windowed`. Restart the game after
changing any display value.

### Optional: tune advanced dgVoodoo settings

This is not required to run the patch. Display mode and window dimensions must
be changed in `deathtrap_native.ini`, as described above. To inspect or change
advanced wrapper options such as antialiasing or texture filtering:

1. Download the complete package from the
   [official dgVoodoo releases page](https://github.com/dege-diosg/dgVoodoo2/releases).
2. Copy only `dgVoodooCpl.exe` into the Deathtrap Dungeon game directory,
   beside `DD_CD.EXE` and the installed `dgVoodoo.conf`.
3. Run `dgVoodooCpl.exe`, adjust the settings and apply them to the game
   directory.

The patch already installs the required x86 runtime DLLs. Do not replace them
with x64 wrappers. Keep the General tab set to **Windowed**, keep DirectX
resolution **Unforced**, and keep `OutputAPI = d3d11_fl11_0`; other output APIs
are not supported by the native rendering path. Do not use dgVoodoo to select
fullscreen or a resolution multiplier because the Deathtrap layer owns the
final window and native canvas.

**General tab**

![Recommended dgVoodoo General settings](docs/images/dgvoodoo-general.png)

**DirectX tab**

![Recommended dgVoodoo DirectX settings](docs/images/dgvoodoo-directx.png)

`<SteamLibrary>` in examples is a placeholder. The game folder may be anywhere;
no Steam directory layout or manifest is required. The installer:

- checks `DD_CD.EXE`, `Dungeon.dll`, `ASYLUM/keys.cfg` and `ASYLUM/config.dat`
  before making changes, and warns if the game hashes differ from
  the tested build without blocking installation;
- verifies the bundled dgVoodoo runtime hashes and required D3D11 setting;
- backs up the installed patch and wrapper files, including `DINPUT.dll`,
  `DDraw.dll`, `dxwrapper.dll`, `D3D9.dll`, both wrapper configurations and
  the retail control/rendering files;
- installs the tested native-canvas layer and dgVoodoo D3D9/D3D11 backend;
- replaces `ASYLUM/keys.cfg` with the exact keyboard, mouse and joystick
  profile tested with this DLL; the previous file remains in the rollback
  directory;
- normalizes the required game rendering values, including hardware D3D,
  mipmapping and subtractive shadows;
- detects the current primary monitor in physical pixels and records it as the
  default window size;
- replaces `dgVoodoo.conf` with the tested profile after preserving the old
  file in the rollback directory.

Advanced users can run `install.ps1 -WhatIf` to validate the installation
without modifying any game file.
Detailed requirements, first-run verification and rollback instructions are in
[Running and installation](docs/RUNNING.md).

## Controls

### Mouse and keyboard

| Input | Action |
|---|---|
| Mouse movement | Rotate the modern camera; look around in first person |
| Left mouse button | Smoothly turn toward the modern camera heading and attack; hold `A` / `D` for left/right attacks or `S` for the turning attack |
| Right mouse button | Block/parry |
| Mouse wheel | Previous/next available melee weapon |
| `W` / `S` | Walk forward/backward |
| `Shift` + `W` / `S` | Run forward/backward |
| `A` / `D` | Turn left/right in normal gameplay |
| `Shift` + `A` / `D` | Fast turn left/right |
| `J` / `K` | Side-step left/right |
| `Ctrl` + `W` / `S` | Step forward/backward |
| `Ctrl` + `A` / `D` | Original side-step left/right |
| `Space` | Jump or climb |
| `Space` + direction | Directional jump |
| `F` | Ranged attack / original combat modifier |
| `F` + `W` / `A` / `D` | Original directional melee attacks |
| `F` + `A` + `D` | Original turning/back attack |
| `F` + `S` | Original parry |
| `Q` | Cast/use the selected spell |
| `E` | Operate or interact |
| `F1` / `F2` / `F3` / `F4` | Melee / ranged / spell-shield / consumable selector |
| `1`-`8` | Choose a slot in an opened retail item selector |
| `Tab` | Toggle the original retail first-person view |
| `F10` | Toggle body-visible immersive first person |
| `F11` | Toggle the higher native render rate |
| `P` | Pause gameplay |
| `Esc` | Open or leave the menu; save and load through the retail menu |

In immersive first person, `A` and `D` become full-speed pure side movement;
`W`/`S` can be combined with them for diagonal movement, and `Shift` selects
the running speed.

Modern third-person camera-relative keyboard movement is enabled by default.
The standard physical movement cluster — `WASD` on QWERTY or `ZQSD` on French
AZERTY — moves forward, backward, left and right relative to the current
orbit-camera heading. Set `CameraRelativeMovement=0` under
`[KeyboardMouse]` in `deathtrap_native.ini` to restore the original
character-relative keyboard movement. The character turns toward the selected
course through the same bounded native heading writer used by the controller,
while the retail forward action keeps ownership of root motion, animation and
collision. `Shift` still runs, and camera-relative steering remains active
while `Space` is held so the course can be adjusted during a jump. Attack
directions, `Ctrl` steps, `J`/`K` sidesteps, selectors, first-person modes and
menus retain their original input paths. A physical left-click additionally latches
the chosen attack, turns the character toward the current camera heading over
several bounded player ticks and releases the retail attack only after facing
is ready. This one-shot alignment uses a dedicated faster turn cap without
changing ordinary movement steering. Holding the button never keeps steering
an attack.

Opening any `F1`-`F4` selector slows the game world to 25% speed by default.
The selector, physical mouse, controller and camera continue updating at the
normal presentation rate. This also applies to the body-visible immersive
first-person view. The percentage can be changed under `[Selector]` in
`deathtrap_native.ini`.

Keyboard action labels follow the game's English, French, German or Italian
language, independently of the Windows keyboard layout. Original actions keep
their original translations; the added actions and first-person inversion
caption are localized too. Accented characters use the game's original fonts
and encoding, without replacing letters or changing Windows language settings.

The patch enables the retail Save command at safe grounded positions outside
the original save points. Saving and loading still use the original menu,
slot screens and save-file format.

### Xbox-compatible controller

The controls below describe **Standard**, the default gamepad layout. To try
**RicViper**, open **Setup → Native 50 → Page 2 → Gamepad layout**. The game saves
your choice and applies it immediately. See the
[RicViper gamepad guide](docs/RICVIPER-CONTROLS.md) for its button mappings and
radial menu behavior.

> [!IMPORTANT]
> **Standard gamepad controls changed in 0.0.233 on Steam Deck and Windows.** Spells
> moved from **RB to B**. **LB** is now cautious camera-relative movement;
> **RB** is native side-steps and cautious forward/backward steps without
> turning. **B** still goes back or cancels in menus and selectors.

| Input | Gameplay | Menus and selectors |
|---|---|---|
| Left stick | Small tilt turns in place; medium tilt walks; near-full tilt runs | Navigate |
| Right stick | Rotate the camera / first-person look | Move pointer or select radial slot |
| `A` | Jump or climb | Confirm; skip supported movies/screens |
| `B` | Cast/use contextual spell action | Back/cancel |
| `X` | Operate/interact | Alternate skip on supported screens |
| `Y` | Smoothly return the third-person camera behind the character | — |
| `RT` | Attack; combine with the left stick for directional attacks | — |
| `LT` | Block/parry | — |
| Hold `RB` + left stick | Original left/right side-step animations; cautious forward/backward steps without turning | — |
| Hold `LB` + left stick | Cautious steps along the full modern movement direction, including diagonals | — |
| `Start/Menu` | Open pause menu | Back/leave menu |
| `R3` | Toggle original retail first-person view | — |
| `L3` | Toggle body-visible immersive first person | — |
| `View/Back` | Pause/resume gameplay | — |
| Tap D-pad | Cycle the next item in that category | Navigate |
| Hold D-pad | Open radial selector | Keep held and choose with right stick |

D-pad categories are up for melee weapons, right for ranged items, down for
spells/shields, and left for potions/charms. Camera input is suppressed while
the radial selector owns the right stick.

The selected weapon, spell or item's original localized name appears in the
center of the radial selector. Long names use up to two lines; empty or
unavailable slots show no name.

Press `Y` to smoothly return the modern third-person camera behind the
character, slightly above head height. The character is not turned by this
action, and normal camera collision checks remain active. Right-stick or
mouse look interrupts the return. Menus, selectors, first-person views and
scripted shots do not accept it. The default duration is 420 ms; change
`RecenterTimeMs` under `[Camera]` to adjust it independently of rendering FPS.

With the modern third-person camera, the left stick turns the character toward
the selected camera-relative course before greater deflection starts walking.
`LB` uses the game's original cautious step while keeping the same complete
camera-relative course as ordinary movement, including sideways and diagonal
stick directions; full deflection while holding `LB` never runs. Immersive
first person keeps its full vector without turning the view with the stick.
`RB` keeps the character facing the same way: left/right uses the original
`J`/`K` side-step actions and up/down uses `Ctrl` + `W`/`S` cautious steps.
For diagonal stick input, `RB` selects the dominant axis rather than redirecting
a forward animation sideways. Full-direction cautious movement remains on
`LB`. `RB` takes priority if
both shoulders are held. Release a selector/menu `B` press before pressing
`B` again to cast; cancellation never triggers a spell.
The original retail/tank fallback retains `Ctrl` + `W` / `S` and `J` / `K`
steps when the modern heading/vector route is unavailable. First-person small
deflections remain stationary rather than turning the view with the left stick.
The turn, walk and run thresholds and their release thresholds are adjustable
under `[XInput]` in `deathtrap_native.ini` and are measured after the left-stick
deadzone. `MovementResponseMs` gently eases rising input; reducing or releasing
the stick remains immediate. Walk/run entry and release use separate thresholds
to avoid chatter. These input changes do not blend or retime native animations.

Keyboard bindings can be changed through the game's Keyboard Setup screen.
Use the `<<` and `>>` controls on the right to switch between its two pages;
the existing Keyboard Default control restores the complete modern profile.
All twenty actions are remappable, including `F1`-`F12`. Keyboard rebinding
does not alter the patch-owned controller layout. Controller and camera
sensitivity values remain available in `deathtrap_native.ini`.

## Building

Requirements:

- Visual Studio 2022 C++ Build Tools;
- Windows SDK;
- CMake 3.21 or newer;
- PowerShell 5.1 or newer.

Build and run the complete deterministic verification suite:

```powershell
.\scripts\build-x86.ps1
```

Create the same release package used by GitHub Actions:

```powershell
.\scripts\package-release.ps1 -OutputDirectory artifacts
```

The build must be Win32. A 64-bit DLL cannot be loaded by `DD_CD.EXE`. MinHook
1.3.4 is downloaded during the first CMake configure and linked statically; no
separate MinHook runtime DLL is needed. See [Building](docs/BUILDING.md) and
[third-party notices](THIRD_PARTY_NOTICES.md).

## Release process

`VERSION` is the single source of truth for CMake, DLL metadata, package names
and Git tags. Pushing a matching tag such as `v0.0.226` runs the Windows build,
all deterministic tests, creates a versioned ZIP and checksum, and opens a
draft GitHub Release for final human review.

See [Publishing releases](docs/RELEASING.md) for the exact procedure.

## Projects and repositories used

- [MinHook](https://github.com/TsudaKageyu/minhook) 1.3.4 — the only external
  repository whose code is compiled into `DINPUT.dll`; linked statically under
  its BSD-2-Clause licence.
- [dgVoodoo2](https://github.com/dege-diosg/dgVoodoo2) — x86
  DirectDraw/D3DImm-to-D3D11 runtime. The two required unmodified 2.86.2 DLLs
  are redistributed with this patch under dgVoodoo's published terms.
- [Unity Cinemachine](https://github.com/Unity-Technologies/com.unity.cinemachine)
  — engineering reference for orbit, follow, obstruction and de-occlusion
  camera behavior; no Cinemachine code is included.
- [UE Explorer](https://github.com/UE-Explorer/UE-Explorer) — used while
  researching the state and camera design of *Batman: Arkham Asylum*; no UE
  Explorer code is included.
- [ogg-winmm](https://github.com/bangstk/ogg-winmm) — community reference used
  to investigate the Steam music-routing problem; the project does not ship or
  require this wrapper.

## Acknowledgements

Thanks to the community members who contributed to the project and tested
public builds.

- **DustZero** — tested builds, reported bugs, and took the initiative to
  propose new features, including level-specific starting loadouts.
- **RicViper** — designed and originally implemented the
  [optional RicViper gamepad layout](docs/RICVIPER-CONTROLS.md).
- **dbdk422a** — contributed to the project.
- **517342** — tested builds and identified the directional-control problems
  fixed in version 0.0.221.

## Licence

Deathtrap Native 50 is released under the [MIT License](LICENSE). Third-party
components retain their own licences as documented in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). The MIT licence covers this
project's code and documentation only; it grants no rights to Deathtrap
Dungeon, its assets, names or trademarks.

## Technical documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Camera reverse engineering](docs/CAMERA-REVERSE-ENGINEERING.md)
- [Modern camera design](docs/MODERN-CAMERA-DESIGN.md)
- [Full camera ownership](docs/FULL-CAMERA-OWNERSHIP.md)
- [Camera stability audit](docs/CAMERA-STABILITY-AUDIT-2026-08-01.md)
- [Input roadmap](docs/INPUT-ROADMAP.md)
- [Music fix](docs/MUSIC-FIX.md)

## Support and diagnostics

For installation help and bug reports, join the
[`#help-and-bug-reports` Discord channel](https://discord.gg/JeMdHz4Np).

Every launch automatically creates one compact timestamped support log under
the game's `logs` directory. No diagnostic option needs to be enabled. The log
records the patch version, Windows display/DPI environment, relevant dgVoodoo
settings, window geometry, DirectInput mouse setup, input ownership changes and
low-rate mouse summaries. It does not contain save data or full local paths.

When reporting a problem, reproduce it once, close the game and attach the
newest `deathtrap-native-*.log` file together with a short description. The log
already contains the minimum environment and version information needed for
initial investigation.

`Diagnostics/DebugLog=0` remains the normal setting. Changing it to `1` adds
the much larger development telemetry to the same per-launch file and should
only be done when specifically requested. Heavy `CameraProbe` and
`HeadJointProbe` streams should remain disabled unless requested.

To collect extended diagnostics when asked, open `deathtrap_native.ini` and
change only `ExtendedLogs=0` to `ExtendedLogs=1` under `[Diagnostics]`.
Restart, reproduce the issue, then close the game and send the newest
`deathtrap-native-*.log` from `logs`. For an F11 issue, switch between the two
render-rate modes during that session. Afterwards restore `ExtendedLogs=0`.
No other setting, timed run, external tool or separate log file is needed.

Extended logs are off by default and independent of DebugLog. They record
two-second summaries of measured source-tick intervals (including gameplay
outside our render hook), synthetic rendering, retail rendering/waiting,
explicit pacing waits, and DXGI Present duration, sync interval, flags and
results when that Windows hook is available. F11, selector, menu and foreground
transitions split the samples so intentional selector slow motion is not mixed
with ordinary play. `source_hz` is measured, not the nominal configured rate.
`render_calls_hz` derives render-call frequency from measured source cadence;
`dxgi_ok_hz` measures intervals between successful non-test DXGI submissions,
not monitor scanouts. Fewer than one interval is insufficient for a rate.
`present_observed=0` means unavailable,
not zero FPS (for example on Proton/DXVK). Present time is included in render
time, so these durations must not be added together. With ExtendedLogs off, its
clock probes and periodic records are skipped; existing support logs remain.
