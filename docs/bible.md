# Game #5 ("Corpuscle Pop") — 1930s Cartoon Bloodstream Bible & `gota` `v0.6.0` 2D Engine Plan

*Visual direction locked:* **`06-corpuscle-pop.jpg`** — Authentic 1930s Fleischer / *Cuphead* Technicolor rubber-hose cartoon inside a living bloodstream (warm rose-pink organic vessel walls, brass soda-fountain pipes, turquoise plasma puddles, bouncy red-blood-cell cushions, pie-cut-eyed White Blood Cell Sheriff, grinning germ-gangsters, virus octopi, cigar-chomping cholesterol thugs, comic `"POP!"`/`"BANG!"` bursts, vintage brass & parchment HUD).
*Behavioral oracle:* [`egordorichev/BurningKnight`](https://github.com/egordorichev/BurningKnight) (MIT License, commit `03df92ab`, 100% clean-room original Blood code & original assets — zero upstream code/art/audio).

---

## 1. Visual Craft & 2D Asset Strategy (Why 2D Shines Here!)

Unlike 3D procedural meshes, **1930s Fleischer cartoon 2D art** plays straight to our highest-craft visual pipeline:
1. **High-craft zero-halo RGBA Sprite Atlases + Paired Normal Maps** (`web/textures/`):
   - **`tiles-atlas.png` + `tiles-normal.png`:** Warm painted gouache bloodstream floor tiles, curved fleshy/coral vessel walls (4-bit autotiled!), arterial arch doors (open/locked/boss/treasure), turquoise plasma puddles, brass soda-fountain valve pipes & wall lamps.
   - **`actors-atlas.png` + `actors-normal.png`:** Crisp hand-inked 1930s rubber-hose sprites with multi-frame walk/bounce/roll/shoot animations + squash-and-stretch telegraphing:
     - **Hero:** White Blood Cell Sheriff (idle, 4-frame run bounce, mid-roll tuck, hurt, portrait).
     - **5 Enemies:** Germ Gangster (cork tommy-gunner), Virus Octopus (spiral bubble shooter), Cholesterol Thug (cigar-chomping bomb-tosser/dasher), Plague Phonograph (8-way brass sound-ring turret), Plasma Phantom (wall-piercing teleporting caster).
     - **2 Bosses:** **Don Clot** (3-phase mafia kingpin — homing clot-skulls, jump-slam dual rings, enraged cigar-ember spirals) + **The Scourge Collector** (stalking invincible top-hat phantom who hunts greedy players & possesses Don Clot!).
     - **6 Cartoon Weapons + Props:** Bubble Blunderbuss, Soda-Siphon Revolver, Cork Tommy, Brass Syringe Sniper, Bugle Ray-Horn (continuous sweeping beam!), Doctor's Reflex Mallet (melee arc that **reflects** enemy bullets at `2×` dmg!), bouncy RBC cushions, destructible plasma crates, `0.5s`-fuse nitro kegs, Greed Dice Shrine, Apothecary Shopkeeper, coins/keys/bombs/hearts.
   - **`vfx-atlas.png`:** Bright readable comic bullet sprites (marigold teardrops, turquoise orbs, cherry pearls, black/violet Scourged bullets), `"POP!"` / `"BANG!"` / `"ZAP!"` comic burst puffs, dust clouds, bouncing brass shell casings, crimson/turquoise floor splatter decals, and scorch craters.
   - **`ui-atlas.png`:** 9-slice warm vintage parchment cards, riveted brass gauge bezels, smiling blood-drop hearts (full/half/empty), Scourge skull meter, folded-parchment minimap frame, and crisp vintage buttons.
2. **Pure-Blood 1930s Upbeat Swing / Ragtime Jazz Soundtrack (`tools/music_gen`):**
   - Synthesize a snappy, seamless 32-bar **1930s Cartoon Swing / Ragtime Big-Band** track (`~156 BPM` swung eighths: walking upright acoustic bass, crisp swung ride/brush-snare drum kit, honky-tonk stride piano chords, punchy muted brass horn riffs!) + 18 pure-Blood cartoon Foley SFX (`pop`, `blunderbuss`, `mallet_reflect`, `cork_tommy`, `siphon`, `bugle_beam`, `roll_whoosh`, `shell_clink`, `crate_smash`, `keg_boom`, `coin_chime`, `scourge_laugh`, `boss_slam`, `door_slam`, `hurt_boing`, `victory_fanfare`)!

---

## 2. Core Clean-Room Gameplay Loop (Burning Knight MIT Oracle)

- **3 Escalating Bloodstream Floors** (Gate #2 Vertical Slice = Floor 1 `ATRIUM PARLOR` + Don Clot Boss; Gate #3 Full Game = 3 full floors: `01 ATRIUM PARLOR`, `02 VEIN VAULT`, `03 HEART CHAMBER` with multi-phase bosses, Shop, Treasure Collapse, Secret Cracked Walls, Greed Dice Shrine & Scourge Collector finale!).
- **Snappy 120 Hz 2D Controls:**
  - `WASD` crisp exponential movement + mouse twin-stick aim + `LMB` fire + `Space`/`RMB` **0.25s i-frame Dodge-Roll** (with `0.10s` input buffer, Z-hop clearing pits/bullets, mid-roll cancel & reverse tech!) + `Q`/Wheel dual-weapon swap + `E` bomb/interact + `ESC` Pause & Live Settings (`gota.ui`!) + `M` mute.
- **Greed / Scourge Risk-Reward Loop:**
  - Taking treasure from the Scourge Collector's pedestal collapses the room behind you and unleashes him to hunt you across combat rooms (Shop is a safe haven).
  - Accepting **Scourge Deals** / rolling the **Greed Dice Shrine** stacks `Scourge` (`0..10`), granting `+10%` score multiplier per stack and `1.5×`-damage **Scourged Weapons**, while spawning `2×`-damage elite mobs and curses (at `10` Scourge, permanent Collector hunt!).
  - Entering the Boss room triggers Collector possession of **Don Clot**; defeating him pops the exit valve!

---

## 3. `gota` `v0.6.0` Reusable 2D Engine & `gota.ui` Architecture

Build ALL 5 reusable pillars directly into **`sacenox/gota` `v0.6.0`** (`caps: []`, `@repr(C)` zero-heap, 100% backwards-compatible with `v0.5.0` 3D games!) before writing Game #5's simulation:

1. **`pkg/sprite` (`gota.sprite`) + `web/gpu.js` 2D Sprite & Tilemap Renderer:**
   - `CMD_SPRITE_BATCH` (new GPU opcode in `gota.render` + `web/gpu.js`): batched 2D textured quads with `(x, y, z_hop, w, h, rot, pivot_x, pivot_y, u0, v0, u1, v1, rgba, flash_mix, tex_id, normal_tex_id, sort_key)`, deterministic Y+layer sort, squash/stretch, white hit-flash, optional ground drop-shadow.
   - `Tilemap2D` (flat `u16` tiles, 4-bit cardinal autotile mask helper, 1-draw-call batched emission) + `Anim2D` frame clip player + persistent `DecalRing2D` (`256` floor decals).
2. **`pkg/camera` (`Camera2D`):**
   - Smooth exponential follow + bounded mouse look-ahead + player-in-bounds padding clamp + quadratic noise trauma shake + directional recoil push + zoom punch + `screen_to_world` / `world_to_screen` / `visible_aabb` + optional pixel-snap.
3. **2D Normal-Mapped Dynamic Point Lights (`pkg/render` + `web/gpu.js`):**
   - `CMD_LIGHT2D_AMBIENT` (room ambient tint/intensity + vintage film-grain/vignette toggle) + `CMD_POINT_LIGHTS_2D` (up to `32` colored 2D point lights with `(x, y, z_height, radius, r, g, b, intensity)` shading paired normal-map atlases via `dot(N, L)` + emissive flag for glowing bullets & comic muzzle flashes!).
4. **`pkg/physics` (`physics2d.blood` — `TileGrid2D` & `SpatialHash2D`):**
   - Zero-alloc `TileGrid2D` (`SOLID`, `HALF_WALL`, `CHASM`, `PLASMA_SLIP`, `HAZARD`) with axis-separated `move_and_slide_aabb` + knockback decay.
   - Fixed-capacity `SpatialHash2D` (`query_circle`, `query_aabb`, `sweep_circle_grid` for fast bullet CCD & wall bounce, `raycast_grid` for continuous laser/bugle beams & enemy LOS) + `HitstopClock`.
5. **`pkg/ui` (`gota.ui`) + Optical `gota.font` + `v0.5.1` Backlog Fixes:**
   - Bake `cap_height_ratio` into `FontAtlas` (`gota.font_gen`) + `text_y_centered(rect_y, rect_h, size)` (`±0.5px` optical alignment automatically!).
   - `UiRect` layout algebra (`inset`, `split_top/bottom/left/right`, `grid_cell`, `align_in`) + reusable widgets (`draw_nine_slice`, `draw_button`, `draw_slider`, `draw_toggle`, `draw_segmented_bar`, `draw_minimap_grid`, `draw_banner_toast`).
   - Fold in `v0.5.1` fixes: `web/shell.js` `Promise.resolve(canvas.requestPointerLock?.()).catch(() => {})` + `MeshBuilder.finish`/`finish_uv` returning `bool`.

---

## 4. Phased Delivery Plan

- **Gate #1 (Right Now):** Approve companion sheets (`06b` cast/weapons/bosses + `06c` HUD/menus) + pick repo name → initialize public MIT repo `sacenox/<name>` + launch **`gota` `v0.6.0`**.
- **Gate #2 (Vertical Slice):** Pack zero-halo RGBA + normal-map 2D atlases, synthesize 1930s Swing soundtrack & cartoon Foley SFX, build Floor 1 (`ATRIUM PARLOR`, procedural room graph, Sheriff + 4 weapons + 4 enemies + Don Clot boss + Scourge Collector + Shop/Treasure/Dice Shrine + `gota.ui` HUD/Settings) → inspect live Chromium shots + 1080p UHD 770 perf (`>= 100 FPS`).
- **Gate #3 (Full 3-Floor Game + 4-Thread Hydrogen QA + Live Deploy):** Expand to 3 floors, all 6 weapons, all 5 enemies, 2 multi-phase bosses, full Scourge/Curse synergies & `"EXTRA! EXTRA!"` Run Summary → 4-thread Hydrogen QA → fix all findings → push `main` → provision `<name>.xonecas.io` in `infra` → deploy live + feature in `sacenox/gota` README!
