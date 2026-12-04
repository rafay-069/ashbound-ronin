# Asset Credits — Ashbound Ronin

## Added in the Level 7 round (2026-11-24)

- `sprites/water.png` — hue-shifted derivative of the project's own `sprites/lava.png`, made with PIL for Level 7 "The Drowned Chapel". Same licence as the source file below.
- `sprites/bg_chapel.png` — hue-shifted derivative of the project's own `sprites/bg_boss.png`, made with PIL for Level 7. Same licence as the source file below.
- No other new art was added. Level 7 and all per-level additions reuse scenes, sprites and tiles already in this project.
- Kenney CC0 audio (Interface Sounds / Impact Sounds, kenney.nl) was considered for extra SFX, but kenney.nl returns 403 to this build machine, so no Kenney files were downloaded or shipped. All SFX remain the project's existing `sfx/*.wav` set.

## Level 3–6 theme reskin (2026-11-24)

New per-level tileset atlases, backgrounds and prop sheets were composited with PIL from the
packs below (sliced/recoloured derivatives; gameplay, layouts and physics unchanged).
No AI-generated assets.

- SpritePilot "Platformer Tileset" and "Backgrounds Pack" — CC0 1.0 Universal (public domain
  dedication; licence file inside each pack). https://spritepilot.com/free-game-assets
  Used for: Level 3 stone-brick terrain (`sprites/world_l3.png`), Level 4 mossy-ruin brick set
  and Level 6 fortress brick (`sprites/castle_l4.png`, `sprites/castle_l6.png`), Level 6 lava
  (`sprites/lava_l6.png`), Level 3 background (`sprites/bg_l3.png`, snow-mountains) and
  Level 6 background (`sprites/bg_l6.png`, cave, warm-tinted).
- "SunnyLand - Forest" by Luis Zuno (@ansimuz) — public domain / CC0 (author's
  public-license.txt: free for any use, credit not required).
  https://opengameart.org/content/sunnyland-forest
  Used for: Level 4 cliff/dirt terrain and moss (`sprites/castle_l4.png`), Level 4 background
  (`sprites/bg_l4.png`, sky + middleground layers).
- "GothicVania Swamp" by Luis Zuno (@ansimuz) — public domain / CC0 (author's
  public-license.txt: free for any use, credit not required).
  https://opengameart.org/content/gotthicvania-swamp
  Used for: Level 5 swamp-rock/skull terrain (`sprites/castle_l5.png`) and Level 5 background
  (`sprites/bg_l5.png`, background + mid-layers + dead trees).
- "The Field of the Floating Islands" by Buch — CC0.
  https://opengameart.org/content/the-field-of-the-floating-islands
  Used for: Level 3 ice-block tiles (snow caps, glacial strip, smooth ice) in
  `sprites/world_l3.png`.
- Per-level prop sheets (`sprites/props_l3.png` … `props_l6.png`) are PIL colour grades of the
  project's own `sprites/castle_props.png` (same licence as the source, below). Per-level
  tileset resources `sprites/tiles_l3.tres` … `tiles_l6.tres` are copies of `sprites/tiles.tres`
  pointing at the new atlases above; tile shapes/physics are identical to the originals.

## Pre-existing project assets (from the Haven jam asset bundle)

- Castle tiles, backgrounds and props (`sprites/castle_*.png`, `sprites/bg_*.png`, `sprites/tiles.tres`, `sprites/lava.png`) — "Haunted Castle" pack by reodesuxz, plus Vol. 3 gem art (`sprites/ember_gem.png`), per the bundle licences recorded in the jam asset bundle README.
- Monster sprites (`sprites/monsters/*`, `sprites/knight.png`) — "Monsters Creatures Fantasy" pack by luizmelo, per the bundle licence.
- Slime sprite (`sprites/slime_green.png`) — Pixelsnorf slimes, CC BY 4.0 (attribution required).
- Music loops (`music/loop_*.ogg`) — ForsakenStrings / SinisterBows loops from the jam asset bundle, per the bundle licences.
- Ember-made programmatic art (PIL, not AI-generated): `sprites/halo.png`, `sprites/puff.png`, `sprites/pad.png`, `sprites/flag.png`, `sprites/cracks.png`, `sprites/orb.png`, `sprites/spitter.png`.

No AI-generated assets are used anywhere in this project.

## Black Knight + Map Interest Pass (2026-11-24)

Drawn by Ember with PIL for this project (same in-house method as spitter.png / orb.png) — no AI image generation, no external source:

- `sprites/knight_body.png`, `sprites/knight_body_gold.png` — Knight helm body (gold-trim variant for 18+ embers); recoloured to bright silver steel on 2026-11-25 for boss-room visibility, red scarf band unchanged
- `sprites/knight_sword.png` — greatsword; `sprites/slash_arc.png` — swing arc flash; `sprites/sword_wave.png` — Ember Blast sword-wave projectile
- `sprites/platform.png` — stone detour platform slab
- Landmarks: `sprites/landmark_statue.png` (L1 fallen knight), `sprites/landmark_throne_ice.png` (L3), `sprites/landmark_shrine.png` (L4, ring reuses the project's own `sprites/portal_ring.png`), `sprites/landmark_skullgate.png` (L5), `sprites/landmark_pillar.png` + `sprites/lava_fall.png` (L6), `sprites/landmark_bell.png` (L7), `sprites/landmark_throne_boss.png` (boss room)
- Dressing: `sprites/crystals.png` (L3), `sprites/brazier.png` (L5 + boss), `sprites/vent.png` (L6), `sprites/moss.png` (L4)
- Mid-ground silhouettes: `sprites/sil_towers.png`, `sprites/sil_ice.png`, `sprites/sil_rock.png`

Derived from packs already credited above (CC0):

- `sprites/tree_big.png` — SunnyLand tree.png (ansimuz, CC0), used as-is for the L2 landmark
- `sprites/sil_trees.png` — SunnyLand middleground.png recoloured to a dark silhouette
- `sprites/sil_dead.png` — GothicVania Swamp mid-layer-01.png recoloured to a dark silhouette

## Ronin form (boss fight, 2026-11-27)

Drawn programmatically with PIL by Ember (not AI-generated, no external pack):

- `sprites/ronin_hat.png`, `ronin_head.png`, `ronin_torso.png`, `ronin_torso_gold.png`, `ronin_cloak.png`, `ronin_arm.png`, `ronin_leg.png`, `ronin_swordarm.png`, `ronin_swordarm_gold.png` — part-based ronin (kasa hat, lamellar torso, tattered cloak, katana arm) that replaces the knight body in the final fight
- `sprites/ronin_sheet.png` — 256×256 ronin sprite sheet (idle + curse frames in the same row layout as the old jam knight sheet) drawn for the intro/ending story picture; intro.tscn and ending.tscn now slice this sheet instead of `sprites/knight.png` (the King and the Cursed Knight still use the original sheet)

## Dragon form (boss fight phase 2, 2026-12-03)

Drawn programmatically with PIL by Ember (not AI-generated, no external pack):

- `sprites/dragon_body.png`, `dragon_head.png`, `dragon_wing.png`, `dragon_leg.png`, `dragon_tail.png` — part-based dragon rig (segmented body, horned head, membrane wings, clawed legs, spiked tail) that the King transforms into at half HP in the final fight, built and animated in `king.gd` the same way as the Ronin rig; includes a telegraphed fire-breath attack drawn in code (layered flame cone).

## Publish build — Level 1 + 2 reskin, start screen, player profiles (2026-11-28)

Gameplay, layouts, physics and music unchanged; visual layer and save system only.

- Level 1 is now "The Dawn Castle" (golden dawn-lit royal castle): `sprites/castle_l1.png`
  (SpritePilot platformer brick set, CC0, with a golden PIL bake; bronze second set),
  `sprites/bg_l1.png` (dawn grade + sun glow of the project's own `castle_bg.png`),
  `sprites/props_l1.png` and `sprites/statue_l1.png` / `sprites/towers_l1.png` (warm PIL
  grades of the project's own prop sheet, statue landmark and tower silhouettes),
  `sprites/world_l1.png` (dawn bake, coherence), `sprites/tiles_l1.tres` (copy of
  `tiles.tres` pointing at the new atlases; tile shapes/physics identical).
- Level 2 is now "The Desert Ruins": `sprites/world_l2.png` — sand and palm art from
  GrafxKid "Super Seasonal Platformer Tiles" (CC0, https://opengameart.org — sand body
  sliced from the sheet, palm background-keyed out), sandstone movers and ruin walls from
  the SpritePilot brick set (CC0) with a sand bake, oasis water from the SpritePilot
  platformer pack (CC0), and small PIL-drawn desert decor (cactus, clay pot, dead tree,
  stones — same in-house PIL method as `spitter.png`). `sprites/props_l2.png` (sand grade
  of the project's own prop sheet), `sprites/platform_l2.png` (sandstone bake),
  `sprites/tree_l2.png` (the GrafxKid palm, background-keyed), `sprites/sil_l2.png`
  (SpritePilot "Backgrounds Pack" desert near-layer, CC0, recoloured to a dune
  silhouette), `sprites/castle_l2.png` (sandstone bake, coherence), `sprites/tiles_l2.tres`
  (copy of `tiles.tres`; tile shapes/physics identical).
- Start screen: the menu now shows the game's own ronin (`sprites/ronin_sheet.png` idle
  frames) beside the bouncing ball, over the Level 1 dawn background. No new art files.
- Player profiles: progress (stars, embers, Hard Mode, best times) is saved per player
  in `user://` (`profiles.cfg` + one `progress_<name>.cfg` per player). A pre-existing
  single `progress.cfg` is migrated into a claimable "Player 1" profile on first run;
  the old file itself is left untouched.
- The ending's "Thank you, Hack Club!" line was removed at the developer's request.

No AI-generated assets are used anywhere in this project.
