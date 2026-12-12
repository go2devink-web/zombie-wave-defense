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

## 2026-12-12 — Progression update (v2)

Turned the prototype into a full earn-and-spend loop.

**Coins**

- Kill payout raised to 8 and made visible: floating `+8` popup over every kill.
- Wave bonus is now 15 + 4 × wave; starting coins raised to 100 so the first
  purchase happens immediately.

**Better houses (fort tiers)**

- Wood (1000 HP) → Stone (2600 HP, 350 coins) → Iron Fort (6000 HP, 900 coins).
- FORTIFY pad rebuilds the wall at full HP in the new material; wall height,
  material and colour change per tier.
- Repairs scale with tier (+350 × tier), HUD tracks the current max.

**Better guns**

- Five weapons: Pistol (free), SMG (150), Battle Rifle (300), Shotgun (500,
  8 pellets), Minigun (900).
- Weapon pads buy once, then re-click to equip; guns persist across respawns.
- Damage and fire-rate upgrades now apply percentage bonuses to every gun.

**Turrets**

- BUILD TURRET pad: 250 coins per turret, 4 mounts, then 300-coin team upgrades
  up to level 5.
- Turrets scan for targets, rotate, fire tracers, deal 12 + 6/level damage, and
  pay their 8-coin kills to the builder.
- Dynamic signs update the price/state as turrets are built and upgraded.

**Verification**

- Both scripts compile with the official Luau compiler.
- Place file rebuilt and XML validated.
- Still needs a manual Studio playtest for balance.

**Next**

- Playtest the new economy curve (SMG at wave 3? fort at wave 8?).
- Save coins/weapons/best wave with DataStore.
- Sound pass, special zombie types, boss every 10 waves.
