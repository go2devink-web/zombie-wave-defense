# Zombie Wave Defense

A Roblox co-op shooter prototype with a full progression loop: **kill zombies → earn coins → buy better guns, build auto-turrets, lay barbed wire, and hold the barricade.**

Night fort on a dirt road, red-eyed blocky zombies, endless scaling waves, and a row of glowing pads behind the spawn. Every coin comes from something you killed.

![genre](https://img.shields.io/badge/genre-co--op%20wave%20shooter-ff6b52)
![players](https://img.shields.io/badge/players-1--8-ff6b52)

---

## Play it right now (no coding)

1. Download **[ZombieWaveDefense.rbxlx](ZombieWaveDefense.rbxlx)** from this repo.
2. Double click it. Roblox Studio opens with the whole game inside.
3. Press **Play** (F5). That's it — the map, zombies, guns, turrets, wire and HUD all build themselves when the game starts.

Nothing else to install. No models or assets to import.

> Studio asks you to sign in the first time. That is Roblox, not this project.

## The loop in one line

Zombies walk at the fort. You shoot them from behind the wall. Every kill drops **+8 coins** over the body. Between waves you spend those coins on the glowing pads behind you — better guns, barbed wire, turrets, or personal buffs.

## Coins

| Source | Payout |
|---|---|
| Zombie kill | **+8 coins** (floating popup) |
| Wave cleared | **15 + 4 × wave** coins |
| Turret kill | **+8 coins to the player who built the turret** |
| Barbed wire kill | **+8 coins to the player who laid that wire** |
| Start of the game | 100 coins |

Coins are per session and shown top-right, plus on the leaderboard.

## The barricade + barbed wire

The base is three wooden walls sharing **1000 HP**. Zombies do 4 damage per hit. The **REPAIR WALL** pad (60 coins) restores 350 HP or fully rebuilds it if destroyed.

**Barbed wire is the buyable fortification.** The **BARBED WIRE** pad (left of the shop row) lays one 22-stud segment at a time, covering the whole front of the base with five segments.

| Wire stat | Value |
|---|---|
| Cost per segment | 120 coins |
| HP per segment | 450 |
| Contact damage | 6 damage every 0.5s to every zombie touching it |
| Zombie attack | 8 damage per hit — they have to chew through it |
| Segments | 5 (covers the full front wall) |

- Wire is a **real obstacle**: zombies stop and smash the wire in front of them instead of walking to the wall.
- While they're pressed against it, the wire **damages every zombie touching it**.
- Destroyed segments can be rebuilt (the pad builds the next missing segment).
- With all five up, the same pad **reinforces all wire** for 220 coins: **+150 HP and +2 contact damage per level, up to level 3**, and heals every segment.
- Side attacks can still slip around the wire — the wire only covers the front.

## Guns

Walk to a weapon pad and click. If you own the gun, clicking equips it again for free.

| Pad | Cost | Damage | Fire rate | Notes |
|---|---|---|---|---|
| **Pistol** | free | 18 | 0.28s | starting gun |
| **SMG** | 150 | 14 | 0.10s | high DPS, a bit sprayy |
| **Battle Rifle** | 300 | 46 | 0.26s | hard hits, very accurate |
| **Shotgun** | 500 | 16 × 8 pellets | 0.75s | melts anything close |
| **Minigun** | 900 | 19 | 0.055s | bullet hose |
| **RPG** | 2000 | 170 splash | 1.5s | final gun — rockets, 16-stud blast |

- The **RPG** fires a real rocket that flies, explodes on impact, and damages every zombie in a 16-stud radius (less at the edge). It's the endgame buy.
- Guns are per player and persist through respawns.
- Aim with the crosshair, **hold click or tap** to fire.
- Damage and fire-rate upgrades apply to every gun, including the RPG.

### Personal upgrades (back row of pads)

| Pad | Cost | Effect | Max |
|---|---|---|---|
| **Damage +12%** | 80 | +12% damage per level | 6 levels |
| **Fire Rate** | 80 | 4% faster per level | 5 levels |
| **Max Health +25** | 60 | +25 max HP and a heal | 4 levels |
| **Repair Wall** | 60 | +350 wall HP / rebuild | — |

## Turrets

The **BUILD TURRET** pad on the right builds a team turret at one of four mounts.

- **250 coins** per turret, **4 turrets max**.
- Once all four are built, the same pad **upgrades every turret** for 300 coins, up to level 5.
- **Each level upgrades damage AND range:**

| Turret level | Damage | Range |
|---|---|---|
| 1 | 12 | 70 |
| 2 | 18 | 82 |
| 3 | 24 | 94 |
| 4 | 30 | 106 |
| 5 | 36 | 118 |

- Turrets scan, rotate, track zombies and fire neon tracers every 0.55s.
- **Turret kills pay 8 coins to the player who built that turret** — they pay for themselves.

## The map

- Night fort with fog, atmosphere, wall torches, a campfire, lanterns and a lit **FORT ZOMBIE** gate sign.
- **Watchtower** behind the shop with a climbable truss — a proper sniping perch over the wall.
- Sandbag emplacements, crates and barrels for cover inside the base.
- Dirt road leading to the gate, dead trees, bushes, rocks, and a pond out on the field.
- Barbed wire and zombie lanes are deliberately laid out in front of the main gate; flanks stay open.

## The zombies

| Wave | Zombies | HP each | Speed |
|---|---|---|---|
| 1 | 5 | 39 | 6.3 |
| 5 | 13 | 75 | 7.5 |
| 10 | 23 | 120 | 9.0 |
| 15 | 32 | 165 | 10.5 |

- Blocky bodies with glowing red eyes — visible at night, easy to spot.
- They walk straight at the nearest wire, wall, or player who strays outside.
- They cannot jump, so the barricade genuinely blocks them.
- No pathfinding tricks and no cheap hits through walls.

## Tips that actually work

1. **SMG first, wire second.** 150 coins turns early waves into income; 120 more starts the wire line.
2. **Finish the wire line.** Five segments cover the gate and make every zombie pay HP to reach the wall.
3. **Reinforce wire once it's full.** +150 HP and +2 contact damage per level is huge value.
4. **Turret upgrades are double value** — damage and range together.
5. **Save for the RPG** at 2000. One rocket into a wave-10 crowd is worth it.
6. **Repair between waves, not during.** The pad is behind the spawn.

## Tuning the game

Content and numbers live at the top of
[`src/ServerScriptService/Game.server.luau`](src/ServerScriptService/Game.server.luau):

- `CONFIG` — economy, zombie scaling, waves, upgrades, wire stats, turret stats, rocket stats.
- `WEAPONS` — every gun: cost, damage, cooldown, pellets, spread, rocket flag, look.
- `TURRET_SLOTS` — where the four turrets stand.
- `WIRE_SLOTS` — where the five wire segments go.

Change a number, rebuild, press Play.

## Project layout

```
ZombieWaveDefense.rbxlx          the double-click-and-play place
build/build_rbxlx.py             packs the scripts into the place file
default.project.json             Rojo project (optional dev workflow)
src/ServerScriptService/Game.server.luau        map, waves, AI, shop, wire, turrets
src/StarterPlayer/StarterPlayerScripts/Client.client.luau  aiming + firing input
```

### Rebuild the place file

```powershell
python build\build_rbxlx.py
```

### Rojo (optional)

```powershell
rojo serve
```

...then connect with the Rojo Studio plugin. Same source, live sync.

## Roadmap

- [ ] Sound: gunshots, RPG launch/boom, zombie groans, turret chatter, wave stinger
- [ ] Save coins, owned guns and best wave with a DataStore
- [ ] Special zombies (runner, tank) and a boss every 10 waves
- [ ] More fortifications: spike pits, oil traps, mines
- [ ] Place-your-own turret mode instead of fixed mounts
- [ ] Mobile fire button (tap anywhere already fires)

## Known limits

- Balanced for 1–4 players; chaos with 8.
- No data saving, no game passes, no monetisation.
- Prototype art: every model is Roblox parts, built by code at run time.
