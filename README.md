# Zombie Wave Defense

A Roblox co-op shooter with a **giant open looting map**. Defend the fort from endless zombie waves, then run out between waves to loot the town: a diner, abandoned houses, a gun shop, a gas station, a church, a warehouse and a military checkpoint.

Eat food to heal, grab a flashlight, crack cash stashes, and find free guns — including the RPG at the far checkpoint. Coins from kills still buy upgrades, wire and turrets at the fort.

![genre](https://img.shields.io/badge/genre-open--world%20wave%20shooter-ff6b52)
![players](https://img.shields.io/badge/players-1--8-ff6b52)
![map](https://img.shields.io/badge/map-800%20x%20800-6ffadd)

---

## Play it right now (no coding)

1. Download **[ZombieWaveDefense.rbxlx](ZombieWaveDefense.rbxlx)** from this repo.
2. Double click it. Roblox Studio opens with the whole game inside.
3. Press **Play** (F5). The whole town, fort, loot and HUD build themselves at run time.

Nothing else to install. No models or assets to import.

> Studio asks you to sign in the first time. That is Roblox, not this project.

## The loop

1. **Wave** — zombies spawn around the town and walk at the fort. Shoot them from behind the barricade. **+8 coins** per kill.
2. **Wave cleared** — 24 seconds to run out and loot. A wave bonus lands in your coins.
3. **Spend** — the fort pads sell wire, turrets and personal upgrades. Guns are not sold at the fort; they're found for free in town.
4. Repeat, with more/faster/tougher zombies every wave.

## The town map (800 × 800, 24 buildings)

| Place | Where | What's inside |
|---|---|---|
| **Diner** | East of the fort | 2 burgers, 2 sodas, lit interior |
| **Abandoned House A** | West | canned food, flashlight, 45-coin stash |
| **Abandoned House B** | Northwest | medkit, soda, flashlight, 55-coin stash |
| **Abandoned House C** | North | burger, canned food, 45-coin stash |
| **Gun Shop** | North | free SMG, Shotgun and Battle Rifle racks, 70-coin stash |
| **Gas Station** | Northwest | sodas, burger, canned food, pumps and canopy |
| **Church** | West | 2 medkits, flashlight, pews, steeple, graveyard |
| **Warehouse** | Northeast | free Minigun rack, medkit, 80-coin stash |
| **Military Checkpoint** | Far north | **free RPG rack**, medkit, tents and sandbags |

Roads connect the fort to the town, with streetlights, parked cars, a lake, dead trees, rocks and a lit signpost at the gate pointing at every district. Every shop and house has a large glowing sign over it.

### 5 new house types

| House | Where | Inside |
|---|---|---|
| **Abandoned Cabin** | Southeast | canned food, medkit, flashlight, 40-coin stash, peaked roof |
| **Two-Story House** | East | soda downstairs; medkit, soda, flashlight and 55 coins upstairs (climb the ladder) |
| **Old Trailer** | South | soda, burger, 35-coin stash, wheels |
| **Farmhouse** | Southwest | canned food, medkit, flashlight, 50-coin stash, porch columns |
| **Ruined Mansion** | Far southwest | medkit, flashlight, 60-coin stash, rubble and broken columns |

### 5 shop types

| Shop | Where | Inside |
|---|---|---|
| **Grocery Store** | Northeast | 2 burgers, soda, canned food, 60-coin stash |
| **Pharmacy** | Northwest | 3 medkits, soda, 50-coin stash |
| **Hardware Store** | Southeast | canned food, soda, medkit, 2 flashlights, 55-coin stash |
| **Liquor Store** | Southwest | 4 sodas, 45-coin stash |
| **Clothing Store** | East | soda, medkit, flashlight, 50-coin stash |

### 5 new gun shop types (plus the original Gun Shop)

| Shop | Where | Guns | Extras |
|---|---|---|---|
| **Police Station** | West | SMG, Battle Rifle | medkit, 70-coin stash |
| **Hunting Store** | Northeast | Battle Rifle, Shotgun | 50-coin stash |
| **Military Surplus** | North | Shotgun, Minigun | medkit, 60-coin stash |
| **Black Market** | Far southwest | **RPG** | 80-coin stash |
| **Pawn Shop** | South | SMG, Shotgun | 65-coin stash |

All 15 new buildings have interiors, windows, awnings or peaked roofs, a big sign over the door, and a dirt path leading to the nearest ones.

## Loot guide

### Food (click to eat)
Food is a physical item on tables, counters and altars. Walk up and click it.

| Food | Heal |
|---|---|
| Soda | +15 HP |
| Canned food | +20 HP |
| Burger | +30 HP |
| Medkit | +60 HP |

- You can't eat at full health.
- Eaten food **respawns after 45 seconds**, so the diner is worth revisiting.
- Food is per item for the whole server — first come, first served.

### Flashlights
Found in the abandoned houses and the church. Picking one up gives you a **permanent headlamp** (range 46) that survives respawns. The map is dark — this is the best quality-of-life find in the game.

### Cash stashes
Cash registers and money piles in the shops give **45–80 coins**, once per player per session. Clicking again says "already looted".

### Free guns
Gun racks in the original gun shop, the five new gun shops, the warehouse and the checkpoint unlock a weapon **for free** and equip it. They persist through respawns. There is no gun shop at the fort anymore — the town is the only place to get guns.

Once you own several, the **GUN LOCKER** pad at the fort cycles through your pistol and every gun you've found, equipping the next one each click.

## The fort

- Three wooden walls, **1,000 shared HP**, repaired at the **REPAIR WALL** pad (60 coins).
- **Barbed wire**: 5 segments, 120 coins each. Blocks zombies, 450 HP each, deals contact damage to every zombie touching it. Reinforce up to level 3.
- **Turrets**: 4 mounts, 250 coins each, then 300-coin upgrades to level 5. Each level raises **damage and range**.
- **Personal upgrades**: Damage +12%/level, Fire Rate, Max Health +25, on the back row of pads.
- **Gun Locker**: cycles through the pistol and every gun you've found in town, always free.

## The zombies

| Wave | Zombies | HP each | Speed |
|---|---|---|---|
| 1 | 5 | 39 | 10.4 |
| 5 | 13 | 75 | 12.0 |
| 10 | 23 | 120 | 14.0 |
| 15 | 32 | 165 | 16.0 |

- They spawn around the town and walk at the nearest wire or wall, or at any player outside a building within 30 studs.
- **Buildings are hiding spots**: zombies lose track of players who are inside a house or shop. Use them to wait out a wave or heal.
- They can't jump, so the barricade still stops them.
- Wire is always their first target when it's in the way.

## Coins

| Source | Payout |
|---|---|
| Zombie kill | +8 |
| Wave cleared | 15 + 4 × wave |
| Turret kill | +8 to the turret builder |
| Wire kill | +8 to the wire owner |
| Cash stash | 45–80, once per player |
| Start | 100 |

Coins are for **fort upgrades, wire, turrets and personal buffs** — never for guns.

## Tips that actually work

1. **Loot first, defend second.** The diner and houses are close; cash and a flashlight early pay off all run.
2. **Grab the free guns.** The gun shop's rifle and shotgun are big early upgrades.
3. **The warehouse minigun and checkpoint RPG are worth the run** — do them in the 24s loot window or between waves while turrets hold the line.
4. **Medkits are the best food** (+60) and the church has two.
5. **Hide in a building** if a wave catches you far from the fort — zombies won't follow inside.
6. **Upgrade wire and turrets** with the coins you don't spend on personal buffs.

## Tuning the game

Content and numbers live at the top of
[`src/ServerScriptService/Game.server.luau`](src/ServerScriptService/Game.server.luau):

- `CONFIG` — economy, waves, zombie scaling, wire, turrets, rocket, food respawn.
- `WEAPONS` - gun stats and looks (guns are found, not bought).
- `FOOD_DEFS` — food names and heal amounts.
- `buildWorld()` — every building, road, prop and loot spawn position.
- `TURRET_SLOTS` / `WIRE_SLOTS` — fort defense positions.

Change a number, rebuild, press Play.

## Project layout

```
ZombieWaveDefense.rbxlx          the double-click-and-play place
build/build_rbxlx.py             packs the scripts into the place file
default.project.json             Rojo project (optional dev workflow)
src/ServerScriptService/Game.server.luau        everything: map, waves, AI, loot, shop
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

...then connect with the Rojo Studio plugin.

## Roadmap

- [ ] Sound: gunshots, RPG boom, zombie groans, diner bell, flashlight click
- [ ] Save coins, guns, flashlight and best wave with a DataStore
- [ ] More town: hospital, school, police station, sewers
- [ ] Special zombies and a boss every 10 waves
- [ ] Place-your-own turret mode
- [ ] Mobile fire button

## Known limits

- Balanced for 1–4 players, chaotic with 8.
- No data saving (session only).
- Prototype art: everything is Roblox parts built by code.
- Food and cash do not save; respawns reset when the server restarts.
