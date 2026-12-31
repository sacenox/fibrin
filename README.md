# FIBRIN

**Play Live: [https://fibrin.xonecas.io](https://fibrin.xonecas.io)**

1930s Fleischer / *Cuphead* rubber-hose cartoon bloodstream 2D twin-stick bullet-hell roguelite written in **Blood** (`wasm32-unknown-unknown`) on **[Gota](https://github.com/sacenox/gota)** (`v0.6.0`), clean-room inspired by Burning Knight (MIT).

![FIBRIN — Bloodstream Gameplay Concept](docs/concepts/01-gameplay-corpuscle-pop.jpg)

## Overview

Play as the pie-cut-eyed **White Blood Cell Sheriff** blasting through **3 escalating Technicolor bloodstream floors** (`01 ATRIUM PARLOR`, `02 VEIN VAULT` with bombable Secret Rooms, and `03 HEART CHAMBER`) with **6 cartoon weapons**, snappy 120 Hz dodge-rolls, Greed/Scourge risk-reward bargains, and multi-phase showdowns against **Don Clot** and **The Scourge Collector**.

- **3 Escalating Bloodstream Floors:** Warm rose-pink **Atrium Parlor** (Don Clot, 2 phases), venous plum-amber **Vein Vault** (cracked-wall Secret Rooms, teleporting Plasma Phantoms, Don Clot MK.II, 3 phases), and crimson **Heart Chamber** (**The Scourge Collector** finale boss with orbiting skull shields and sweeping ray-beams).
- **6 Playable Cartoon Weapons:** **Bubble Blunderbuss** (5-pellet spread), **Soda-Siphon Revolver** (ricocheting bubbles), **Cork Tommy** (rapid-fire corks & bouncing brass casings), **Doctor's Reflex Mallet** (reflects enemy bullets at `2×` damage & `1.8×` speed), **Brass Syringe Sniper** (high-velocity multi-enemy piercing needle), and **Bugle Ray-Horn** (continuous sweeping golden sound-beam via `TileGrid2D.raycast_grid_2d`).
- **Pure-Blood 1930s Swing Soundtrack & Cartoon Foley:** Seamless 32-bar 156 BPM ragtime big-band jazz loop (`tools/music_gen`) and 18 cartoon Foley WAVs (`tools/sfx_gen`) synthesized 100% in Blood with dynamic boss pitch-up, menu/shop ducking, and instant mute.
- **Greed & Scourge Risk-Reward Loop:** Claiming pedestals collapses treasure rooms and unleashes **The Scourge Collector**; stacking Scourge scales score multipliers and unlocks `1.5×`-damage Scourged weapons while escalating curses (`OF GREED`, `OF RISK`, `OF BLOOD`, `OF VEIL`, `OF RAGE`), Apothecary Shop synergies, and Shopkeeper aggro.
- **Pure Blood Runtime (`game/`):** Deterministic `caps: []` WebAssembly package compiled with `blood build --target wasm32-unknown-unknown --release --opt 3 --lto full`, zero DOM gameplay UI, and verbatim `sacenox/gota` `v0.6.0` WebGL2 + Web Audio shell.

## Controls

| Input | Action |
| --- | --- |
| `WASD` / Arrow Keys / Left Stick | Move |
| Mouse Aim / Right Stick | Twin-stick aim |
| `LMB` / Right Trigger | Fire weapon / swing mallet |
| `Space` / `RMB` | `0.25s` i-frame dodge-roll (clears bullets & chasms; swap mid-roll to reverse) |
| `Q` / Mouse Wheel / `1`–`6` | Swap dual weapons or select arsenal slot (`1`–`6`) |
| `E` | Interact (Shop pedestals, Treasure, Greed Dice Shrine, Floor Portal) or throw Bomb |
| `R` | Quick restart run |
| `M` | Instant audio mute toggle |
| `ESC` | Pause & Settings (persisted to `localStorage`) |

## `gota` `v0.6.0` 2D Architecture

**FIBRIN** is built directly on the reusable 2D engine pillars of `sacenox/gota` `v0.6.0`:

1. **`gota.sprite` + `web/gpu.js` 2D Sprite & Tilemap Renderer:** Batched `CMD_SPRITE_BATCH` quads with Y-layer sorting, squash-and-stretch, hit-flash, `Tilemap2D`, and persistent `DecalRing2D`.
2. **`gota.camera` (`Camera2D`):** Virtual-viewport-matched exponential follow, bounded cursor look-ahead, trauma screen-shake, recoil punch, and world/screen transforms.
3. **2D Normal-Mapped Dynamic Point Lights (`gota.render` + `web/gpu.js`):** Paired sprite normal maps shaded by prioritized dynamic 2D point lights plus emissive comic projectiles, inked ray-beams, and muzzle flashes.
4. **`gota.physics` (`TileGrid2D` & `SpatialHash2D`):** Zero-alloc axis-separated AABB slide, fast bullet CCD, wall bounces, and raycast beam queries.
5. **`gota.ui` + Optical `gota.font`:** Zero-DOM WebGL2 HUD, 9-slice parchment cards, brass gauges, folded-parchment minimaps, Bestiary, Settings, and `"EXTRA! EXTRA!"` newspaper run-summary slips.

## Concept Plates & Bible

| Plate / Doc | Description |
| --- | --- |
| [`docs/bible.md`](docs/bible.md) | Full design bible & `gota` `v0.6.0` 2D engine plan |
| [`docs/concepts/style.txt`](docs/concepts/style.txt) | Locked 1930s Fleischer Technicolor palette, cast, and comic readability spec |
| [`docs/concepts/01-gameplay-corpuscle-pop.jpg`](docs/concepts/01-gameplay-corpuscle-pop.jpg) | Primary gameplay view: bloodstream arena, brass pipes, RBC cushions, Sheriff & enemies |
| [`docs/concepts/02-cast-weapons-bosses.jpg`](docs/concepts/02-cast-weapons-bosses.jpg) | Cast, 6 cartoon weapons, props, shrines, Don Clot, and The Scourge Collector |
| [`docs/concepts/03-hud-menus.jpg`](docs/concepts/03-hud-menus.jpg) | Title card, in-game HUD, Shop & Scourge Deal shrine, and `"EXTRA! EXTRA!"` Run Summary |

![FIBRIN — Cast, Weapons & Bosses](docs/concepts/02-cast-weapons-bosses.jpg)

![FIBRIN — HUD & Menus](docs/concepts/03-hud-menus.jpg)

## Quickstart

Run headless Blood unit & simulation tests:

```sh
cd game && blood pkg lock && blood test
```

Build the optimized release WASM module:

```sh
./scripts/build.sh
```

Synthesize the pure-Blood 1930s swing soundtrack and cartoon Foley SFX:

```sh
./scripts/build-music.sh && ./scripts/build-sfx.sh
```

## License

MIT — see [LICENSE](LICENSE).
