# Zombie Wave Defense

A Roblox co-op shooter prototype: **you and your friends hold a wooden fort while the horde gets bigger, faster and tougher every wave.**

Night map, red-eyed blocky zombies, one rifle, and four glowing upgrade pads. The barricade is the only thing between the zombies and your spawn. Repair it, upgrade your gun, and see how many waves you survive.

![genre](https://img.shields.io/badge/genre-co--op%20wave%20shooter-ff6b52)
![players](https://img.shields.io/badge/players-1--8-ff6b52)

---

## Play it right now (no coding)

1. Download **[ZombieWaveDefense.rbxlx](ZombieWaveDefense.rbxlx)** from this repo.
2. Double click it. Roblox Studio opens with the whole game inside.
3. Press **Play** (F5). That's it — the map, zombies, rifle, shop and HUD all build themselves when the game starts.

Nothing else to install. No models or assets to import.

> Studio asks you to sign in the first time. That is Roblox, not this project.

## What a run looks like

| Phase | What happens |
|---|---|
| **Prep** (~10s) | You spawn behind the barricade with a rifle and 60 coins. Buy something or get ready. |
| **Wave** | Zombies spawn at the edge of the map and walk at the fort. Shoot them before they chew through the wall. |
| **Cleared** (~8s) | Every wave pays a coin bonus, the wall gets a small patch-up, and the upgrade pads are waiting. |
| **Next wave** | More zombies, more HP, more speed. It never stops. |

The HUD keeps the score: wave number, zombies left, wall HP, your HP and your coins.

## The barricade

Three wooden walls (front and two sides) share **one health pool** — 1000 HP total.

- Every zombie hit does **4 damage**, about once per second each.
- The walls change colour as they take damage: brown → rust → red.
- At 0 HP the walls vanish and zombies walk straight into the base.
- The **Repair Wall** pad (60 coins) puts 350 HP back, or rebuilds the whole wall for free if it was destroyed.

Standing behind the wall is safe. Stepping outside is not — zombies within 20 studs will chase you instead of the wall.

## The rifle

- Given automatically on spawn and equipped for you.
- **Hold click or tap** to keep firing. Aim with the crosshair (the game is first person).
- **18 damage** per shot, about **3.5 shots per second** to start. Any zombie dies in 3 hits at wave 1.
- Shots are blocked by walls and crates — shoot over the barricade, not through it.

### Upgrades (glowing pads behind the spawn)

| Pad | Cost | What it does | Max |
|---|---|---|---|
| **Damage +6** | 60 | +6 damage per shot | 6 levels |
| **Fire Rate** | 60 | -0.03s between shots | 4 levels |
| **Max Health +25** | 50 | +25 max HP and heals you | 4 levels |
| **Repair Wall** | 60 | +350 wall HP, or rebuilds it | — |

Upgrades are **per player**, so everyone builds their own loadout. Walk up to a pad and click it.

## The zombies

| Wave | Zombies | HP each | Speed |
|---|---|---|---|
| 1 | 5 | 39 | 6.3 |
| 5 | 13 | 75 | 7.5 |
| 10 | 23 | 120 | 9.0 |
| 15 | 32 | 165 | 10.5 |

- Blocky bodies with glowing red eyes — visible at night, easy to spot.
- They walk straight at the nearest wall, or at any player who strays outside.
- They can't jump, so the barricade genuinely blocks them.
- No pathfinding, no cheap hits through walls.

## Coins

- **Start with 60** — enough for one upgrade before wave 1.
- **+6 per kill.**
- **+12 + 3 × wave** for clearing a wave (wave 5 pays 27).
- Coins are per session. There is no saving yet (see Roadmap).

## Tips that actually work

1. **Buy damage first.** Killing zombies before they reach the wall beats repairing it.
2. **Repair between waves, not during.** The pad is behind the spawn; leaving mid-wave costs you shooting time.
3. **Spread out along the wall.** Zombies attack the nearest point, so a wide firing line keeps the wall alive longer.
4. **Don't stand outside.** Zombies ignore the wall to chase you, and two of them will end you fast.
5. **Aim at the torso.** The gun is a raycast — if the crosshair is on it, it dies.

## Tuning the game

Almost every number lives in `CONFIG` at the top of
[`src/ServerScriptService/Game.server.luau`](src/ServerScriptService/Game.server.luau):
zombie HP/speed scaling, wave size, wall HP, gun damage, cooldown, upgrade costs and limits, coin payouts, spawn pacing and the starting coins.

Change a number, rebuild the place, press Play.

## Project layout

```
ZombieWaveDefense.rbxlx          the double-click-and-play place
build/build_rbxlx.py             packs the scripts into the place file
default.project.json             Rojo project (optional dev workflow)
src/ServerScriptService/Game.server.luau        all game logic + map builder
src/StarterPlayer/StarterPlayerScripts/Client.client.luau  aiming + firing input
```

### Rebuild the place file

```powershell
python build\build_rbxlx.py
```

### Rojo (optional)

If you have Rojo installed:

```powershell
rojo serve
```

...then connect from the Rojo Studio plugin. Same source, live sync, no rebuild step.

## Roadmap

- [ ] Sound: gunshots, zombie groans, wave stinger
- [ ] Save coins and best wave with a DataStore
- [ ] A second weapon (shotgun / turret) on another pad
- [ ] Special zombies (fast runner, tank) every 5th wave
- [ ] Boss wave every 10
- [ ] Mobile-friendly fire button (currently tap anywhere fires)

## Known limits

- Balanced for 1–4 players in a fresh server; it gets chaotic (in a good way) with 8.
- No data saving, no game passes, no monetisation.
- Prototype art: everything is Roblox parts, built by code at run time.
