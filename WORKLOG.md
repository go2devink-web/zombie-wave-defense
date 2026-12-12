# Worklog

## 2026-12-12 — First playable prototype

Built the first version of **Zombie Wave Defense** from scratch, as a one-file
Studio place plus a Rojo-friendly source tree.

**What exists now**

- Runtime-built night map: grass arena, forest border, sandy base floor, three
  wooden barricades, crates, campfire with flickering light, lanterns, dead
  trees and rocks.
- Wave loop: 10s prep, zombie spawning with per-wave HP/speed/count scaling,
  clear bonus, 8s upgrade window, repeat forever.
- Zombie AI: blocky rigs with glowing eyes, walk to the nearest barricade point,
  chew the shared 1000 HP wall, chase players who leave the base, damage players
  in melee, die to raycast shots.
- Rifle: auto-equipped first-person tool, hold-to-fire, server-side cooldown and
  raycast damage, neon tracers, hit flash and kill pop.
- Four upgrade pads (repair, damage, fire rate, max health) with 3D signs and
  ClickDetector purchases, per-player levels.
- HUD: wave, zombies left, wall HP with colour states, player HP, coins,
  crosshair, wave messages, controls hint.
- Player lifecycle: leaderstats, respawn handling, upgrades re-applied, cleanup
  on leave.
- `build/build_rbxlx.py` packs the source into `ZombieWaveDefense.rbxlx`;
  Rojo project included for live-sync development.

**Verification**

- Both scripts compile with the official Luau compiler (`luau-compile`).
- Place XML parses cleanly.
- Not yet playtested inside Studio on this machine — needs one manual Play test.

**Published**

- https://github.com/go2devink-web/zombie-wave-defense (public)
- Place file: `ZombieWaveDefense.rbxlx` at the repo root.

**Next**

- Playtest: balance wall damage vs. wave size, check first-person aim feel.
- Add sound (gunshot, zombie groan, wave stinger).
- Add DataStore for coins + best wave.
- Add a second weapon pad and special zombie types.
