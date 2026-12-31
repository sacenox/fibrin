# FIBRIN

Play live: [https://fibrin.xonecas.io](https://fibrin.xonecas.io)

![FIBRIN combat in the Atrium Parlor](assets/gameplay-combat.png)

A 1930s Fleischer / *Cuphead* cartoon bloodstream twin-stick bullet-hell roguelite written in Blood (`wasm32-unknown-unknown`) on [Gota](https://github.com/sacenox/gota) (`v0.7.0`), clean-room inspired by Burning Knight (MIT).

Play as the White Blood Cell Sheriff across three bloodstream floors (`01 ATRIUM PARLOR`, `02 VEIN VAULT` with bombable secret rooms, and `03 HEART CHAMBER`). Runs feature six cartoon weapons (Bubble Blunderbuss, Soda-Siphon Revolver, Cork Tommy, Doctor's Reflex Mallet, Brass Syringe Sniper, and Bugle Ray-Horn), a 0.25s i-frame dodge-roll, Apothecary Shop bargains, and boss fights against Don Clot and The Scourge Collector. Claiming Scourge pedestals raises the score multiplier and empowers Scourged weapons while stacking curses (`OF GREED`, `OF RISK`, `OF BLOOD`, `OF VEIL`, `OF RAGE`) and collapsing treasure rooms.

![FIBRIN Apothecary Shop and Scourge pedestal](assets/gameplay-shop.png)

## Technical details

The game simulation, dungeon generation, AI, and WebGL2 render command submission live in `game/` as a pure `caps: []` Blood package compiled to WebAssembly (`web/fibrin.wasm`, 301 KB / 308,678 bytes) with a deterministic 120 Hz fixed timestep and zero DOM gameplay UI. All HUD widgets, cards, minimaps, bestiary entries, and run-summary slips render through `gota.ui` and `gota.font`. Sprite batches (`gota.sprite`), 2D camera transforms (`gota.camera`), tile/spatial physics (`gota.physics`), and normal-mapped dynamic 2D point lighting run on the `sacenox/gota` `v0.7.0` WebGL2 and Web Audio browser shell in `web/`.

Audio is synthesized in Blood: `tools/music_gen` generates the 32-bar, 164 BPM swing soundtrack loop (`web/audio/soundtrack.mp3`), and `tools/sfx_gen` generates all 18 cartoon Foley WAV effects.

Current limitations: browser-only WebGL2 runtime (requires a WebGL2-capable desktop browser and keyboard/mouse or gamepad); no meta-progression save cloud or multiplayer.

## Controls

| Input | Action |
| --- | --- |
| `WASD` / Arrow Keys / Left Stick | Move |
| Mouse Aim / Right Stick | Twin-stick aim |
| `LMB` / Right Trigger | Fire weapon or swing mallet |
| `Space` / `RMB` | 0.25s i-frame dodge-roll (clears bullets and chasms; swap mid-roll to reverse) |
| `Q` / Mouse Wheel / `1`–`6` | Swap dual weapons or select arsenal slot |
| `E` | Interact with pedestals, shrines, and portals, or throw a bomb |
| `R` | Quick restart run |
| `M` | Toggle audio mute |
| `ESC` | Pause and settings (persisted to `localStorage`) |

## Run locally

Building `web/fibrin.wasm` requires the Blood compiler (`blood`). Serving locally requires any static HTTP server (such as `caddy`) and a WebGL2 browser.

Run the 46 headless Blood simulation and view tests:

```sh
cd game && blood pkg lock && blood test
```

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

- `game/`: pure `caps: []` Blood simulation, dungeon generator, 2D view renderer, atlas UVs, and 46 unit tests
- `web/`: `sacenox/gota` `v0.7.0` WebGL2 + Web Audio shell, compiled `fibrin.wasm`, 2048x2048 sprite/normal atlases, SDF font, and audio assets
- `tools/`: Blood generators for the 164 BPM swing soundtrack (`music_gen`) and 18 Foley WAVs (`sfx_gen`)
- `scripts/`: release WASM build (`build.sh`), audio generators (`build-music.sh`, `build-sfx.sh`), headless screenshot capture (`shots.sh`), and frame-time benchmark (`bench.sh`)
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
