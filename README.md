# FIBRIN

1930s Fleischer / *Cuphead* rubber-hose cartoon bloodstream 2D twin-stick bullet-hell roguelite written in **Blood** (`wasm32-unknown-unknown`) on **[Gota](https://github.com/sacenox/gota)** (`v0.6.0`), clean-room inspired by Burning Knight (MIT).

![FIBRIN — Bloodstream Gameplay Concept](docs/concepts/01-gameplay-corpuscle-pop.jpg)

## Overview

Play as the pie-cut-eyed **White Blood Cell Sheriff** blasting through 3 escalating Technicolor bloodstream floors (`01 ATRIUM PARLOR`, `02 VEIN VAULT`, `03 HEART CHAMBER`) with 6 cartoon weapons, snappy 120 Hz dodge-rolls, Greed/Scourge risk-reward bargains, and multi-phase showdowns against **Don Clot** and **The Scourge Collector**.

- **1930s Fleischer Rubber-Hose Craft:** Warm rose-pink gouache vessel walls, brass soda-fountain pipes, turquoise plasma puddles, bouncy red-blood-cell cushions, and punchy `"POP!"` / `"BANG!"` comic burst readability.
- **Greed & Scourge Risk-Reward Loop:** Claiming pedestals collapses treasure rooms and unleashes **The Scourge Collector**; stacking Scourge boosts score multipliers and unlocks `1.5x`-damage Scourged weapons while escalating curses and elite spawns.
- **100% Clean-Room Original:** Original MIT-licensed Blood simulation, 2D sprite & normal-map atlases, and pure-Blood 1930s swing jazz & cartoon Foley audio.
- **Pure Blood Runtime (`game/`):** Deterministic `caps: []` WebAssembly package compiled with `blood build --target wasm32-unknown-unknown --release --opt 3 --lto full`.

## `gota` `v0.6.0` 2D Architecture

**FIBRIN** is built directly on the reusable 2D engine pillars of `sacenox/gota` `v0.6.0` (currently pinned to `gota.math` `v0.5.0` during initial repo bootstrap, bumping to `v0.6.0` upon tag):

1. **`gota.sprite` + `web/gpu.js` 2D Sprite & Tilemap Renderer:** Batched `CMD_SPRITE_BATCH` quads with Y-layer sorting, squash-and-stretch, hit-flash, 4-bit autotiled `Tilemap2D`, `Anim2D` clips, and persistent `DecalRing2D`.
2. **`gota.camera` (`Camera2D`):** Exponential follow, bounded mouse look-ahead, trauma screen-shake, recoil punch, and world/screen transforms.
3. **2D Normal-Mapped Dynamic Point Lights (`gota.render` + `web/gpu.js`):** Paired sprite normal maps shaded by up to 32 colored 2D point lights plus emissive comic projectiles and muzzle flashes.
4. **`gota.physics` (`TileGrid2D` & `SpatialHash2D`):** Zero-alloc axis-separated AABB slide, fast bullet CCD, wall bounces, and raycast LOS/beam queries.
5. **`gota.ui` + Optical `gota.font`:** Zero-DOM WebGL2 HUD, 9-slice parchment cards, brass gauges, folded-parchment minimaps, and `"EXTRA! EXTRA!"` newspaper run-summary slips.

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

Run headless Blood tests:

```sh
cd game && blood pkg lock && blood test
```

Build the optimized release WASM module:

```sh
./scripts/build.sh
```

## License

MIT — see [LICENSE](LICENSE).
