# Zombie Wave Defense

A Roblox co-op shooter prototype with a full progression loop: **kill zombies → earn coins → buy better guns, build auto-turrets, and upgrade your wooden barricade into a stone wall, then an iron fort.**

Night map, red-eyed blocky zombies, endless scaling waves, and a shop row of glowing pads behind the spawn. Every coin you earn comes from something you killed.

![genre](https://img.shields.io/badge/genre-co--op%20wave%20shooter-ff6b52)
![players](https://img.shields.io/badge/players-1--8-ff6b52)

---

## Play it right now (no coding)

1. Download **[ZombieWaveDefense.rbxlx](ZombieWaveDefense.rbxlx)** from this repo.
2. Double click it. Roblox Studio opens with the whole game inside.
3. Press **Play** (F5). That's it — the map, zombies, guns, shop and HUD all build themselves when the game starts.

Nothing else to install. No models or assets to import.

> Studio asks you to sign in the first time. That is Roblox, not this project.

## The loop in one line

Zombies walk at the fort. You shoot them from behind the wall. Every kill drops **+8 coins** over the body. Between waves you spend those coins on the glowing pads behind you — better guns, turrets, fort upgrades, or personal buffs.

## Coins

| Source | Payout |
|---|---|
| Zombie kill | **+8 coins** (floating popup) |
| Wave cleared | **15 + 4 × wave** coins |
| Turret kill | **+8 coins to the player who built the turret** |
| Start of the game | 100 coins |

Coins are per session and shown top-right, plus on the leaderboard.

## The fort (build a better house)

The base is three walls sharing one health pool. The **FORTIFY** pad on the left upgrades it permanently for everyone in the server:

| Tier | Wall HP | Upgrade cost | Look |
|---|---|---|---|
| **Wooden Barricade** | 1000 | — | brown planks |
| **Stone Wall** | 2600 | 350 coins | grey stone, taller |
| **Iron Fort** | 6000 | 900 coins | dark metal, tallest |

- Zombies do **4 damage per hit**, about once per second each.
- Walls change colour as they take damage and vanish at 0 HP.
- **Repair Wall** pad (60 coins): +350 HP × tier, and fully rebuilds the wall if it was destroyed.
- Each wave clear patches the wall for 120 HP automatically.
- Upgrading the fort instantly rebuilds it at full HP in the new material.

## Guns (buy better weapons)

Walk to a weapon pad and click it. If you own that gun, clicking equips it again for free.

| Pad | Cost | Damage | Fire rate | Notes |
|---|---|---|---|---|
| **Pistol** | free | 18 | 0.28s | starting gun |
| **SMG** | 150 | 14 | 0.10s | high DPS, a bit sprayy |
| **Battle Rifle** | 300 | 46 | 0.26s | hard hits, very accurate |
| **Shotgun** | 500 | 16 × 8 pellets | 0.75s | melts anything close |
| **Minigun** | 900 | 19 | 0.055s | endgame bullet hose |

- Guns are per player and persist through respawns.
- Aim with the crosshair, **hold click or tap** to fire.
- All guns use the same damage / fire-rate upgrades, so a maxed minigun is a monster.

### Personal upgrades (right row of pads)

| Pad | Cost | Effect | Max |
|---|---|---|---|
| **Damage +12%** | 80 | +12% damage per level | 6 levels |
| **Fire Rate** | 80 | 4% faster per level | 5 levels |
| **Max Health +25** | 60 | +25 max HP and a heal | 4 levels |
| **Repair Wall** | 60 | +350 HP × fort tier | — |

## Turrets

The **BUILD TURRET** pad on the right side builds a team turret at one of four mounts around the base.

- **250 coins** per turret, **4 turrets max**.
- Once all four are built, the same pad **upgrades every turret** for 300 coins, up to level 5.
- Turret damage is **12 + 6 per level**, range 75 studs, fires every 0.55 seconds.
- Turrets sweep for targets on their own, rotate to track zombies, and fire neon tracers.
- **Turret kills pay 8 coins to the player who built that turret** — they pay for themselves.

## The zombies

| Wave | Zombies | HP each | Speed |
|---|---|---|---|
| 1 | 5 | 39 | 6.3 |
| 5 | 13 | 75 | 7.5 |
| 10 | 23 | 120 | 9.0 |
| 15 | 32 | 165 | 10.5 |

- Blocky bodies with glowing red eyes — visible at night, easy to spot.
- They walk straight at the nearest wall point, or at any player who strays outside.
- They can't jump, so the barricade genuinely blocks them.
- No pathfinding tricks and no cheap hits through walls.

## Tips that actually work

1. **Buy the SMG early.** 150 coins turns wave 2–3 into easy money.
2. **A turret pays itself back.** Place it before wave 5 and let it farm while you upgrade.
3. **Fortify before wave 8.** Stone's 2600 HP is cheaper than losing the base repeatedly.
4. **Repair between waves, not during.** The repair pad is behind the spawn.
5. **Stay inside the walls** unless you want every zombie in range to chase you instead of the wall.
6. **Damage upgrade applies to every gun** — buy it before the big weapon.

## Tuning the game

Content and numbers live at the top of
[`src/ServerScriptService/Game.server.luau`](src/ServerScriptService/Game.server.luau):

- `CONFIG` — economy, zombie scaling, wave pacing, upgrade costs/limits, turret stats.
- `WEAPONS` — every gun: cost, damage, cooldown, pellets, spread, look.
- `FORT_TIERS` — wall HP, upgrade cost, material and height per fort tier.
- `TURRET_SLOTS` — where the four turrets stand.

Change a number, rebuild, press Play.

## Project layout

```
ZombieWaveDefense.rbxlx          the double-click-and-play place
build/build_rbxlx.py             packs the scripts into the place file
default.project.json             Rojo project (optional dev workflow)
src/ServerScriptService/Game.server.luau        map, waves, AI, shop, turrets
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

- [ ] Sound: gunshots, zombie groans, turret chatter, wave stinger
- [ ] Save coins, owned guns and best wave with a DataStore
- [ ] Special zombies (runner, tank) and a boss every 10 waves
- [ ] Place-your-own turret mode instead of fixed mounts
- [ ] Mobile fire button (tap anywhere already fires)

## Known limits

- Balanced for 1–4 players; chaos with 8.
- No data saving, no game passes, no monetisation.
- Prototype art: every model is Roblox parts, built by code at run time.
