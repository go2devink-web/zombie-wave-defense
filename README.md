# Zombie Town Survival

An open-world Roblox zombie survival looter. **The town is rebuilt in a new layout every server, and every building is packed with zombies.**

No waves. Zombies roam the whole 1000 Ã— 1000 map on their own, and stepping into a house, diner, gun shop or church means facing about **10 zombies inside**. Loot food, flashlights, cash and free guns, then get out alive. Coins from kills still buy fort defenses and personal upgrades.

> The place file is still called `ZombieWaveDefense.rbxlx` for continuity, but the game is now wave-free survival.

![genre](https://img.shields.io/badge/genre-open--world%20survival-ff6b52)
![players](https://img.shields.io/badge/players-1--8-ff6b52)
![map](https://img.shields.io/badge/map-1000%20x%201000-6ffadd)

---

## Play it right now (no coding)

1. Download **[ZombieWaveDefense.rbxlx](ZombieWaveDefense.rbxlx)** from this repo.
2. Double click it. Roblox Studio opens with the whole game inside.
3. Press **Play** (F5). The town, fort, zombies and loot build themselves at run time.

Nothing else to install. No models or assets to import.

> Studio asks you to sign in the first time. That is Roblox, not this project.

## The loop

1. **Pick a building.** Every building has ~10 zombies inside, activated as you get within ~120 studs.
2. **Clear the room.** Fight through the horde, use doorways, don't get surrounded.
3. **Loot it.** Food, flashlights, cash stashes and free gun racks.
4. **Spend coins at the fort.** Damage, fire rate, max health, barbed wire, turrets, wall repairs.
5. **Survive the outside.** ~55 ambient zombies roam the map and respawn forever. Some wander into the fort and attack the wire and walls.

There is no wave counter and no "wave cleared" bonus. The town is simply infested.

## The town map (1000 Ã— 1000, 24 buildings)

**Every server rolls a new town.** The nine landmarks below stay put â€” the fort, diner, gun shop, gas station, church, three abandoned houses, warehouse and checkpoint. The **15 extra buildings (5 house types, 5 shops, 5 new gun shops)**, plus every tree, bush and rock, are placed randomly at server start. The black market is never in the same place twice.

| Landmark | Where | What's inside |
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

### 5 random house types

| House | Inside |
|---|---|
| **Abandoned Cabin** | canned food, medkit, flashlight, 40-coin stash, peaked roof |
| **Two-Story House** | soda downstairs; medkit, soda, flashlight and 55 coins upstairs (climb the ladder) |
| **Old Trailer** | soda, burger, 35-coin stash, wheels |
| **Farmhouse** | canned food, medkit, flashlight, 50-coin stash, porch columns |
| **Ruined Mansion** | medkit, flashlight, 60-coin stash, rubble and broken columns |

### 5 random shop types

| Shop | Inside |
|---|---|
| **Grocery Store** | 2 burgers, soda, canned food, 60-coin stash |
| **Pharmacy** | 3 medkits, soda, 50-coin stash |
| **Hardware Store** | canned food, soda, medkit, 2 flashlights, 55-coin stash |
| **Liquor Store** | 4 sodas, 45-coin stash |
| **Clothing Store** | soda, medkit, flashlight, 50-coin stash |

### 5 random gun shop types (plus the original Gun Shop)

| Shop | Guns | Extras |
|---|---|---|
| **Police Station** | SMG, Battle Rifle | medkit, 70-coin stash |
| **Hunting Store** | Battle Rifle, Shotgun | 50-coin stash |
| **Military Surplus** | Shotgun, Minigun | medkit, 60-coin stash |
| **Black Market** | **RPG** | 80-coin stash |
| **Pawn Shop** | SMG, Shotgun | 65-coin stash |

All 15 extra buildings have interiors, windows, awnings or peaked roofs and a big sign over the door. Follow the glowing signs â€” there are no fixed roads to them.

## The zombies

**Inside buildings**

- About **10 per building**, spawned when a player is within ~120 studs. They wander inside and swarm anyone who enters.
- **34â€“48 HP**, speed 7, 9 damage per hit. Ten of them is a real fight.
- They stay inside the building. If you leave for 200+ studs, they despawn; come back and the building refills (30-second respawn cooldown while you're near).
- Fight from the doorway, clear one room at a time, and don't let them surround you.

**Outside**

- **~55 ambient zombies** roam the map, constantly respawning to keep the number up.
- **48â€“66 HP**, speed 8.5, 12 damage per hit.
- They chase any player outside a building within 32 studs, wander otherwise, and attack the fort's wire/wall if they come close.
- They **cannot enter buildings** â€” houses are safe from the outside horde, but not from the zombies already inside.

## The fort

- Three wooden walls, **1,000 shared HP**, repaired at the **REPAIR WALL** pad (60 coins).
- **Barbed wire**: 5 segments, 120 coins each. Blocks ambient zombies, 450 HP each, deals contact damage to every zombie touching it. Reinforce up to level 3.
- **Turrets**: 4 mounts, 250 coins each, then 300-coin upgrades to level 5. Each level raises **damage and range**. Turrets ignore zombies indoors.
- **Personal upgrades**: Damage +12%/level, Fire Rate, Max Health +25, on the back row of pads.
- **Gun Locker**: cycles through the pistol and every gun you've found in town, always free.

## Loot guide

### Food (click to eat)

| Food | Heal |
|---|---|
| Soda | +15 HP |
| Canned food | +20 HP |
| Burger | +30 HP |
| Medkit | +60 HP |

Food respawns after 45 seconds. You can't eat at full health.

### Flashlights
Found in the abandoned houses, hardware store, clothing store and church. A flashlight gives you a **permanent headlamp** that survives respawns â€” the best quality-of-life find in the game.

### Cash stashes
Cash registers and money piles give **45â€“80 coins**, once per player per session.

### Free guns
Gun racks in the gun shop, warehouse, checkpoint, police station, hunting store, military surplus, black market and pawn shop unlock a weapon **for free** and equip it. No gun is sold at the fort â€” the town is the only place to get guns.

## Coins

| Source | Payout |
|---|---|
| Zombie kill | +10 |
| Turret kill | +10 to the turret builder |
| Wire kill | +10 to the wire owner |
| Cash stash | 45â€“80, once per player |
| Start | 100 |

Coins are for **fort defenses and personal upgrades** â€” never for guns.

## Tips that actually work

1. **Follow the glowing signs.** The 15 extra buildings â€” and the black market RPG â€” spawn somewhere new every server.
2. **Clear buildings from the doorway.** Ten zombies in a room will surround you if you rush in.
3. **Grab the free guns early.** The original gun shop's rifle and shotgun carry the early game.
4. **Food is your health bar.** Every building has some; medkits are +60.
5. **The warehouse minigun and checkpoint RPG are worth the fight.**
6. **Hide in a building from ambient zombies** â€” but clear the residents first.
7. **Upgrade wire and turrets** with the coins you don't spend on personal buffs.
8. **Repair the fort** if a wandering horde chews through it.

## Tuning the game

Content and numbers live at the top of
[`src/ServerScriptService/Game.server.luau`](src/ServerScriptService/Game.server.luau):

- `CONFIG` â€” ambient/interior zombie counts and stats, coins, wire, turrets, rocket, food respawn.
- `WEAPONS` â€” gun stats and looks (guns are found, not bought).
- `FOOD_DEFS` â€” food names and heal amounts.
- `NEW_TOWN` / `FALLBACK_LOTS` â€” the 15 random buildings, their sizes and backup spots.
- `buildWorld()` â€” roads, fixed landmarks, random placement rules, random nature and loot.

Change a number, rebuild, press Play.

## Project layout

```
ZombieWaveDefense.rbxlx          the double-click-and-play place
build/build_rbxlx.py             packs the scripts into the place file
default.project.json             Rojo project (optional dev workflow)
src/ServerScriptService/Game.server.luau        map, zombies, loot, fort, shops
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

- [ ] Sound: gunshots, zombie groans, RPG boom, flashlight click
- [ ] Save coins, guns, flashlight and kills with a DataStore
- [ ] Special zombies: runners, tanks, screamers that call nearby rooms
- [ ] More town: hospital, school, police HQ, sewers
- [ ] Mobile fire button

## Known limits

- Balanced for 1â€“4 players; chaotic with 8.
- No data saving (session only).
- Prototype art: everything is Roblox parts built by code.
- Interior hordes refill over time; buildings are not permanently cleared.

