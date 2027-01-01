# FIBRIN

Play live: [https://fibrin.xonecas.io](https://fibrin.xonecas.io)

![FIBRIN combat in the Atrium Parlor](assets/gameplay-combat.png)

A 1930s Fleischer / *Cuphead* cartoon bloodstream twin-stick bullet-hell roguelite written in Blood on [Gota](https://github.com/sacenox/gota) (`4e469a6`), clean-room inspired by Burning Knight (MIT). Runs in the browser (WASM + WebGL2), as a native Linux desktop window (Wayland, X11, and headless GLES 3.0), and as a native Windows 11 executable (`build\fibrin.exe`, Win32/WGL and WASAPI).

Play as the White Blood Cell Sheriff across three bloodstream floors (`01 ATRIUM PARLOR`, `02 VEIN VAULT` with bombable secret rooms, and `03 HEART CHAMBER`). Runs feature six cartoon weapons (Bubble Blunderbuss, Soda-Siphon Revolver, Cork Tommy, Doctor's Reflex Mallet, Brass Syringe Sniper, and Bugle Ray-Horn), a 0.25s i-frame dodge-roll, Apothecary Shop bargains, and boss fights against Don Clot and The Scourge Collector. Claiming Scourge pedestals raises the score multiplier and empowers Scourged weapons while stacking curses (`OF GREED`, `OF RISK`, `OF BLOOD`, `OF VEIL`, `OF RAGE`) and collapsing treasure rooms.

![FIBRIN Apothecary Shop and Scourge pedestal](assets/gameplay-shop.png)

## Technical details

The game simulation, dungeon generation, AI, and 2D/UI/audio render command submission live in `game/` as a pure `caps: []` Blood package with a deterministic 120 Hz fixed timestep and zero DOM gameplay UI. All HUD widgets, cards, minimaps, bestiary entries, and run-summary slips render through `gota.ui` and `gota.font`. Sprite batches (`gota.sprite`), 2D camera transforms (`gota.camera`), tile/spatial physics (`gota.physics`), and normal-mapped dynamic 2D point lighting run on `sacenox/gota` (`4e469a6`) across all three targets:

- Web (`web/`): `game/` compiled to WebAssembly (`web/fibrin.wasm`, 303 KB / 310,301 bytes) on the verbatim `sacenox/gota` (`4e469a6`) WebGL2 and Web Audio shell, with settings and best score persisted to `localStorage`.
- Native Linux (`native/`): `fibrin_native` calls `game/` in-process on `gota.native_host.Renderer2D`, dynamically loading Wayland, X11, EGL/GLES 3.0, and PulseAudio/ALSA at runtime (linking only `libc.so.6` and `ld-linux`), with settings and best score persisted under `~/.local/state/fibrin/save.json` (or `$XDG_STATE_HOME/fibrin/save.json`).
- Native Windows (`native/`): `fibrin_native` builds to `build\fibrin.exe` via `scripts\build-windows.ps1`, dynamically loading Win32, WGL/OpenGL, and WASAPI at runtime, with settings and best score persisted under `%LOCALAPPDATA%\fibrin\save.json`.

Audio is synthesized in Blood: `tools/music_gen` generates the 32-bar, 164 BPM swing soundtrack loop (`web/audio/soundtrack.mp3`), `native/soundtrack.blood` synthesizes the same 164 BPM stereo loop in-process for native runs, and `tools/sfx_gen` generates all 18 cartoon Foley WAV effects.

Current limitations: desktop WebGL2 browser, Linux (Wayland/X11/headless GLES 3.0), or Windows 11 (`x86_64`) only; no cloud saves or multiplayer.

## Controls

| Input | Action |
| --- | --- |
| `WASD` / Arrow Keys / Left Stick | Move |
| Mouse Aim / Right Stick | Twin-stick aim |
| `LMB` / Right Trigger | Fire weapon or swing mallet |
| `Space` / `RMB` | 0.25s i-frame dodge-roll (clears bullets and chasms; swap mid-roll to reverse) |
| `Q` / Mouse Wheel / `1`-`6` | Swap dual weapons or select arsenal slot |
| `E` | Interact with pedestals, shrines, and portals, or throw a bomb |
| `R` | Quick restart run |
| `M` | Toggle audio mute |
| `ESC` | Pause and settings |

## Run locally

Building requires the Blood compiler (`blood`). Serving the web build locally requires any static HTTP server (such as `caddy`) and a WebGL2 browser.

Run all Blood checks, linter, and unit tests (`53` in `game/`, `8` in `native/`):

```sh
blood pkg lock && blood check && blood lint fibrin && blood lint fibrin_native && blood test
```

### Native Windows 11 desktop

Build the release native Windows executable (`build\fibrin.exe`):

```powershell
pwsh -File scripts\build-windows.ps1
```

Run interactively (auto-selects Win32/WGL and WASAPI) or with explicit window mode and shot capture:

```powershell
.\build\fibrin.exe
.\build\fibrin.exe --borderless --width 1920 --height 1080
.\build\fibrin.exe --shot combat --frames 60 --dump-png build\win11-fibrin-combat.png
```

### Native Linux desktop

Build the release native Linux binary (`build/fibrin-native`):

```sh
./scripts/build-native.sh
```

Run interactively (auto-detects Wayland, X11, or headless GLES 3.0, and PulseAudio/ALSA):

```sh
./build/fibrin-native
```

Run with explicit backend, window mode, shot preset, or headless PNG capture:

```sh
./build/fibrin-native --display wayland --borderless --audio auto --width 1920 --height 1080
./build/fibrin-native --display x11 --shot combat --width 1920 --height 1080
./build/fibrin-native --display headless --audio null --shot combat --width 1920 --height 1080 --frames 4 --dump-png build/native-fibrin-combat.png
```

### Web (WASM + WebGL2)

Build the release WebAssembly module:

```sh
./scripts/build.sh
```

Regenerate the 164 BPM swing soundtrack and 18 Foley WAVs:

```sh
./scripts/build-music.sh && ./scripts/build-sfx.sh
```

Serve `web/` locally:

```sh
caddy file-server --root web --listen 127.0.0.1:4197
```

## Layout

- `game/`: pure `caps: []` Blood simulation, dungeon generator, 2D view renderer, atlas UVs, and 53 unit tests
- `native/`: cross-platform Linux (Wayland/X11/headless GLES 3.0, PulseAudio/ALSA) and Windows (Win32/WGL, WASAPI) launcher, save persistence, in-process 164 BPM swing synth, 8 unit tests, and verbatim vendored `gota` (`4e469a6`) native FFI packages (`native/vendor/gota/`)
- `web/`: `sacenox/gota` (`4e469a6`) WebGL2 + Web Audio shell, compiled `fibrin.wasm`, 2048x2048 sprite/normal atlases, SDF font, and audio assets
- `tools/`: Blood generators for the 164 BPM swing soundtrack (`music_gen`) and 18 Foley WAVs (`sfx_gen`)
- `scripts/`: release WASM build (`build.sh`), native Linux build (`build-native.sh`), native Windows build (`build-windows.ps1`), audio generators (`build-music.sh`, `build-sfx.sh`), headless screenshot capture (`shots.sh`), and frame-time benchmark (`bench.sh`)
- `docs/`: design bible (`bible.md`) and pre-production concept art (`docs/concepts/`)

<details>
<summary>Pre-production concept art</summary>

Early visual targets used to lock palette, cast silhouettes, and HUD layout in [`docs/concepts/style.txt`](docs/concepts/style.txt) and [`docs/bible.md`](docs/bible.md):

- [Gameplay concept](docs/concepts/01-gameplay-corpuscle-pop.jpg)
- [Cast, weapons, and bosses](docs/concepts/02-cast-weapons-bosses.jpg)
- [HUD and menus](docs/concepts/03-hud-menus.jpg)

</details>

## License

MIT. See [LICENSE](LICENSE).
