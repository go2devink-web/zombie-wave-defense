# Zombie Town Survival

An open-world Roblox zombie survival looter. **The town is rebuilt in a new layout every server, every building is packed with zombies, and a mutant hospital waits to the south.**

No waves. The horde starts small and **grows the longer you survive without dying**. Every building holds 4–10 zombies depending on your streak, and a mutant hospital waits to the south. Start with a pistol, loot food, flashlights, cash and free guns, then use coins in the lobby to buy **permanent speed, health and extra gun slots**. A 5-minute day / 6-minute night cycle keeps the map changing, and **server kills summon bosses at 1,000 / 3,000 / 5,000**. Team up with a friend: the leader's server becomes the team's server.

> The place file is still called `ZombieWaveDefense.rbxlx` for continuity, but the game is wave-free survival.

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
>
> **Team follow across servers only works after you publish the place to Roblox.** Studio can form and test teams, but Roblox does not allow server-to-server teleports from Studio.

## The loop

1. **Pick a building.** Every building has 4–10 zombies inside (14 at the hospital), scaled to how long you've survived.
2. **Clear the room.** Fight through the horde, use doorways, don't get surrounded.
3. **Loot it.** Food, flashlights, cash stashes and free gun racks.
4. **Spend coins at the fort.** Damage, fire rate, max health, barbed wire, turrets, wall repairs.
5. **Survive the outside.** The horde grows with your streak, and every kill is replaced **10 seconds later**.
6. **Watch the kill counter.** At 1,000 / 3,000 / 5,000 server kills, a boss walks to the fort gate. After 5,000, the Colossus returns every +2,000.

There is no wave counter and no "wave cleared" bonus. The town is simply infested.

## The town map (1000 × 1000, 25 buildings)

**Every server rolls a new town.** The ten landmarks below stay put — the fort, diner, gun shop, gas station, church, three abandoned houses, warehouse, checkpoint and the mutant hospital. The **15 extra buildings (5 house types, 5 shops, 5 new gun shops)**, plus every tree, bush and rock, are placed randomly at server start. The black market is never in the same place twice.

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
| **Mercy Hospital** | Far south | **14 mutants**, 5 medkits, flashlight, free SMG, 100 coins |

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

All 15 extra buildings have interiors, windows, awnings or peaked roofs and a big sign over the door. Follow the glowing signs — there are no fixed roads to them.

## Mercy Hospital (the mutant zone)

A huge fixed hospital **south of the fort**, reached by the dirt path running south from the base. Its door faces north, and the red cross is visible from the road.

- **14 mutants guard the interior** instead of normal zombies.
- Loot: **5 medkits**, a flashlight, a **free SMG rack**, and a **100-coin cash stash**.
- Beds, an operating table, blood stains and flickering ward lights set the scene.
- The horde is a mix of the two mutant types below. Kills are replaced on the same 10-second timer as other buildings, and a new visit spawns a fresh horde.
- A few **ambient mutants also roam outside the hospital**, so the approach isn't safe either.

### Mutant types

| Mutant | Look | HP | Speed | Damage | Coins |
|---|---|---|---|---|---|
| **4-Arm Brute** | four arms, purple body, 2 red eyes | 150–180 | 5.2 (slow) | **20** | **30** |
| **3-Leg Runner** | three legs, one big yellow eye, pale green | 40–55 | **12.8 (fast)** | 8 | **15** |

- The brute's four arms are not cosmetic: it hits almost twice as hard as a normal zombie and takes a lot of bullets.
- The runner moves faster than any **normal** zombie (12.8) and is hard to outrun in a straight line; use doors and corners. Bosses are faster still.
- Normal buildings do **not** spawn mutants — only the hospital and its surroundings.

## The zombies

### Common types

| Zombie | HP | Speed | Damage | Coins | Notes |
|---|---|---|---|---|---|
| **Regular** | 34–48 inside / 48–66 outside | 7 inside / 8.5 outside | 9 / 12 | 10 | the standard shambler |
| **Sprinter** | 38 | 6.5 walk, **11 sprint burst** | 9 | 12 | bursts for 1.8s every ~5s while chasing |
| **Crawler** | 20 | 5.5 | 5 | 5 | low to the ground; **10% chance to rise from any non-crawler corpse** |
| **Spitter** | 60 | 4.5 | 8 melee + poison | 15 | spits poison from up to 65 studs |

**Spawn mix:** normal buildings roll roughly **70% regular, 15% sprinter, 15% spitter**; ambient zombies use a similar mix. Crawlers are never placed directly — they come from deaths.

> Normal zombies top out at the hospital's **3-Leg Runner (12.8 speed)**. The 1,000 and 3,000 kill bosses are faster, and the 5,000-kill boss is the fastest thing in the game.

### Spitter poison

- Spits a glowing green ball at players up to 65 studs away (3.5s cooldown).
- On impact it leaves a **green poison pool 8 studs across for 6 seconds**.
- Standing in it does **4 damage every 0.5s** (8 damage per second) — get out.
- Poison only hurts players; other zombies can stand in it safely.

### Crawlers

- When **any non-crawler zombie dies**, there is a **10% chance** a crawler rises from the body.
- They are low to the ground, hard to spot, and can appear indoors or outdoors depending on where the zombie died.
- 20 HP, speed 5.5, 5 damage, 5 coins — easy to finish if you see them.

### Inside buildings

- Every building holds **4–10 zombies**, spawned when a player is within ~120 studs. The number grows with your survival streak (14 at the hospital).
- They stay inside the building. If you leave for 180+ studs, they despawn; come back and the building spawns a fresh horde at the current streak level.
- Fight from the doorway, clear one room at a time, and don't let them surround you.

### Outside

- The ambient horde starts at **8** and grows by **+2 every 25 seconds** of the longest current survival streak.
- They chase any player outside a building within 32 studs, wander otherwise, and attack the fort's wire/wall if they come close.
- They **cannot enter buildings** — houses are safe from the outside horde, but not from the zombies already inside.

### Survival scaling (no fixed cap)

- You start with **~8 ambient zombies and 4 per building**.
- Ambient target grows **+2 every 25s**; building hordes grow **+1 per 45s**, up to 10 (hospital 14).
- **Every kill queues one replacement 10 seconds later**, no matter what the target is.
- **If you die, your streak resets.** If nobody else is still alive, the target drops back to the starting size and excess ambient zombies are cleared.
- In co-op the horde follows the **longest streak among players still in town**, so one death doesn't reset the whole server.
- The HUD shows your own `SURVIVED m:ss` timer and the live zombie count.
- There is no gameplay cap; a **350 technical safety ceiling** exists only to protect the server in marathon sessions.

## Bosses (kill milestones)

Kills are counted **server-wide**: solo they are your kills, with teammates in the same server they are the team's total. The HUD under the day/night timer shows `KILLS x - NEXT BOSS AT y`.

| At kills | Boss | Look | HP | Speed | Close damage | Coins |
|---|---|---|---|---|---|---|
| **1,000** | **The Abomination** | huge red brute with two sets of arms | 2,500 | 6 | 25 | 500 |
| **3,000** | **Sprint Reaper** | oversized green sprinter | 1,800 | **16** | 30 | 750 |
| **5,000** | **Mutant Colossus** | purple mutant, **4 legs and 3 arms** | 5,000 | **20 (fastest)** | **50** | 1,500 |

- Every boss spawns at the **fort gate** `(0, 0, 15)` with a glowing name and a **health bar above its head**.
- Bosses see players from **200 studs** away (normal zombies: 32) and smash walls/wire for **40 damage per hit**.
- The 5,000 boss is the **fastest zombie in the game** and hits for **50 per close hit** — do not let it corner you.
- A boss does **not** spawn a replacement and cannot turn into a crawler when it dies. It just drops its coins and announces its defeat.
- After 5,000, the **Mutant Colossus returns every +2,000 kills** (7,000, 9,000, 11,000, ...) so long runs keep escalating.
- Kill counts reset when the server shuts down; they are not saved.

## The fort

- Three wooden walls, **1,000 shared HP**, repaired at the **REPAIR WALL** pad (60 coins).
- **Barbed wire**: 5 segments, 120 coins each. Blocks ambient zombies, 450 HP each, deals contact damage to every zombie touching it. Reinforce up to level 3.
- **Turrets**: 4 mounts, 250 coins each, then 300-coin upgrades to level 5. Each level raises **damage and range**. Turrets ignore zombies indoors.
- **Personal upgrades**: Damage +12%/level, Fire Rate, Max Health +25, on the back row of pads.
- **Gun slots**: start with 2 and permanently buy up to 5 in the lobby. Picking up a gun beyond your slots keeps the best ones and drops the worst on the floor. **Q swaps** through carried guns.
- **Gun Locker**: cycles through the guns you're carrying, always free.

## Death lobby: permanent upgrades, skins and return

When you die, you respawn in a floating **lobby** after 4 seconds instead of at the fort. **Coins are kept.**

### Permanent upgrades (saved forever)

| Lobby pad | Cost | Effect | Max |
|---|---|---|---|
| **PERMANENT SPEED** | 500 | +2 walk speed per level | 5 levels (16 → 26) |
| **PERMANENT HEALTH** | 500 | +25 max HP per level | 5 levels (100 → 225) |
| **EXTRA GUN SLOT** | 1500 | +1 carried gun per purchase | 3 purchases (2 → 5 slots) |

- Permanent levels are saved with your coins and apply on every spawn.
- Buy them with coins in the lobby — this is what makes coins matter long-term.

### Skins and return

| Lobby pad | What it does |
|---|---|
| **SKIN SPIN** | 500 coins → a random gun skin you don't own yet |
| **SKIN LOCKER** | Free — cycles through the skins you own |
| **RETURN TO TOWN** | Teleports you back to the fort at full health with a 2-second forcefield |

- **8 skins**: Gold, Ice, Lava, Jade, Shadow, Candy, Circuit and Rust.
- A skin recolors the gun you're holding and every gun you pick up afterwards. It survives respawns.
- Skins and your selected skin are now **saved** between sessions.
- Once you own all 8, the spin pad refuses to charge you.
- The HUD top-right shows your current gun, gun slots and skin.

## Day / night cycle

- **Day lasts 5 minutes, night lasts 6 minutes**, forever.
- **Day:** bright, long fog distance, normal visibility.
- **Night:** near-black ambient light and fog closing in to ~130 studs. Your flashlight lights the area around you, but beyond that you can barely see. Torches, streetlights and the lobby stay lit.
- **Zombies keep spawning and fighting at night** — darkness is atmosphere, not a pause.
- The HUD top-centre shows `DAY 1 - 4:32` / `NIGHT 1 - 5:59` and counts down.
- The day number goes up after every night.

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
Found in the abandoned houses, hardware store, clothing store, church and hospital. A flashlight gives you a **permanent headlamp** that survives respawns — the best quality-of-life find in the game.

### Cash stashes
Cash registers and money piles give **45–100 coins**, once per player per session.

### Free guns
Gun racks in the gun shop, warehouse, checkpoint, police station, hunting store, military surplus, black market, pawn shop and hospital give a weapon **for free**. No gun is sold at the fort — the town is the only place to get guns.

## Gun slots

- You start with a **Pistol** and **2 gun slots**; the lobby can permanently raise that to **5**.
- Better order: **Pistol → SMG → Shotgun → Rifle → Minigun → RPG**.
- With a free slot, the new gun is kept and the best carried gun auto-equips.
- When every slot is full, the **worst gun among your carried guns plus the new one is dropped on the floor** — unless the new gun is the worst, in which case the new one drops.
- The better gun always auto-equips after a pickup.
- **Q swaps** through all carried guns. The **GUN LOCKER** pad at the fort does the same.
- Dropped guns become physical floor pickups anyone can grab. They despawn after 60 seconds.
- The HUD shows `GUNS x/y`, the equipped gun, the other carried guns, and your skin.

## Teams / clans

The **TEAM** panel sits on the top-right of the screen.

- Type a player's **username** (or display name) into the box and press **INVITE** or Enter. They get an **ACCEPT / DECLINE** prompt.
- **The player who sends the request is the leader.** The player who accepts is the member.
- A team is exactly **2 players**.
- You can invite anyone in the same server. If either player is already in a team, the request is refused.
- **LEAVE** ends the team for both players.

### Playing together across servers

- The team link is **saved**, so it survives leaving and rejoining.
- When the **leader joins a game**, the member is pulled into the leader's server automatically (if the member is online).
- If the member joins first, they look for the leader and join the leader's server.
- **JOIN LEADER** re-runs the lookup manually.
- If the leader isn't in a game right now, the member stays put and retries every 45 seconds.
- Teleporting between servers is a Roblox **live game** feature. It works in the published experience, not in Studio. In Studio you can still form and leave a team with 2 test players.
- The member follows the leader — the leader never gets pulled to the member.

## Coins

| Source | Payout |
|---|---|
| Regular zombie kill | +10 |
| Sprinter kill | +12 |
| Crawler kill | +5 |
| Spitter kill | +15 |
| 3-Leg Runner kill | +15 |
| 4-Arm Brute kill | +30 |
| Turret kill | same reward to the turret builder |
| Wire kill | same reward to the wire owner |
| Cash stash | 45–100, once per player |
| Start | 100 |

Coins are for **fort defenses, personal upgrades and lobby skin spins** — never for guns.

Lobby **SKIN SPIN** costs **500 coins**. The **SKIN LOCKER** is free.

## Saved progress

Saved with Roblox DataStore:

- **Coins balance**
- **Best survival time**
- **Owned skins + your selected skin**
- **Flashlight**
- **Permanent speed, health and gun-slot levels**
- **Team link (leader, member and team code)**

Not saved (session-only): carried guns/loadout, damage/fire/health upgrades, fort wire and turrets.

- Autosaves every 60 seconds and when you leave.
- First-time players start with 100 coins; returning players keep their saved balance.
- In Studio you must enable **Game Settings → Security → Enable Studio Access to API Services**, or saving is skipped. The game still runs normally without it.

## Leaderboards

Two live top-5 boards sit on the left side of the screen:

| Board | Ranks players by |
|---|---|
| **MOST COINS** | current coin balance |
| **LONGEST SURVIVAL** | best uninterrupted survival streak this session |

- Both refresh every second.
- The normal Roblox player list also shows a **Best Survival** column next to Coins.
- Best survival is your longest streak, so dying doesn't erase it — only being overtaken does.
- Leaderboards show players currently in the server. Loaded coins and best survival appear for those players; offline players aren't listed.

## Tips that actually work

1. **Follow the glowing signs.** The 15 extra buildings — and the black market RPG — spawn somewhere new every server.
2. **Clear buildings from the doorway.** Ten zombies in a room will surround you if you rush in.
3. **Grab the free guns early.** You start with a pistol and 2 slots — an SMG or shotgun is a big step up.
4. **Q swaps your carried guns.** The best one auto-equips on pickup; if every slot is full, the worst drops.
5. **Food is your health bar.** Every building has some; medkits are +60.
6. **Don't visit the hospital with a pistol.** Bring the shotgun, rifle or minigun; the brutes are bullet sponges and hit for 20.
7. **Runners are faster than they look.** Back into a doorway so only one can reach you at a time.
8. **Watch for spitter pools.** The green circle hurts; sidestep it instead of fighting in it.
9. **Finish crawlers.** They're tiny and easy to miss after a big fight.
10. **Plan around night.** It's 6 minutes of near-black fog — do long loot runs during the 5-minute day.
11. **Buy permanent upgrades in the lobby.** Speed, health and extra gun slots save forever.
12. **Watch the kill counter.** At 1,000 / 3,000 / 5,000 kills a boss walks to the fort gate — fight it in the open, never in a corner.
13. **Hide in a building from ambient zombies** — but clear the residents first.
14. **Upgrade wire and turrets** with the coins you don't spend on permanent upgrades.
15. **Repair the fort** if a wandering horde chews through it.
16. **Save 500 coins for a lobby skin spin.** A new skin applies to every gun you use afterwards.
17. **Death sends you to the lobby**, but you keep your coins — buy an upgrade, spin, or click RETURN TO TOWN.
18. **Team up.** The player who sends the request is the leader; the member follows them into their server automatically.

## Tuning the game

Content and numbers live at the top of
[`src/ServerScriptService/Game.server.luau`](src/ServerScriptService/Game.server.luau):

- `CONFIG` — ambient/interior zombie counts and stats, coins, wire, turrets, rocket, food respawn.
- `WEAPONS` — gun stats and looks (guns are found, not bought).
- `FOOD_DEFS` — food names and heal amounts.
- `NEW_TOWN` / `FALLBACK_LOTS` — the 15 random buildings, their sizes and backup spots.
- `buildWorld()` — roads, fixed landmarks, the hospital, random placement rules, random nature and loot.
- `spawnZombieAt()` — normal/brute/runner stats and coin values.
- `BOSS_MILESTONES` / `BOSS_INFO` — when bosses spawn and their HP, speed, damage and coin drops.

Change a number, rebuild, press Play.

## Project layout

```
ZombieWaveDefense.rbxlx          the double-click-and-play place
build/build_rbxlx.py             packs the scripts into the place file
default.project.json             Rojo project (optional dev workflow)
src/ServerScriptService/Game.server.luau        map, zombies, loot, fort, shops, hospital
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

- [ ] Sound: gunshots, zombie groans, mutant roars, boss stomps, RPG boom
- [ ] Save boss kill counts and carried guns between sessions
- [ ] More mutants: spitters, crawlers, exploders
- [ ] More town: school, police HQ, sewers
- [ ] Mobile fire button

## Known limits

- Balanced for 1–4 players; chaotic with 8.
- Saved: coins, best survival, owned skins, flashlight, and permanent speed/health/gun-slot levels. Session-only: carried guns, in-run upgrades, fort defenses and boss kill counts.
- DataStore saving needs API access; in Studio enable Game Settings → Security → Enable Studio Access to API Services.
- Team follow across servers needs the **published game** (Roblox teleport). Studio can form teams but cannot move players between servers.
- A 350-zombie technical safety ceiling protects the server in marathon sessions; normal play never reaches it.
- Prototype art: everything is Roblox parts built by code.
- Interior hordes refill via the 10-second kill queue and fresh visits; buildings are not permanently cleared.
