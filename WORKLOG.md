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

## 2026-12-12 — RPG, barbed wire and map pass (v3)

Replaced the fort-tier upgrade with buyable fortifications and added the
endgame gun.

**RPG**

- New final weapon at 2,000 coins: fires a real rocket projectile that flies,
  explodes on impact, and damages every zombie in a 16-stud radius with
  distance falloff. 1.5s cooldown, 170 center damage before damage upgrades.
- Two new visual effects: rocket with a point light, and an expanding blast
  sphere with a flash.

**Fort thing removed**

- Deleted the FORTIFY pad and all fort tiers. The barricade is a fixed 1,000 HP
  wooden wall again, repairable at the green pad.

**Barbed wire (new fortification)**

- Five physical wire segments across the front of the base, 120 coins each.
- Each segment has 450 HP, blocks the zombie path (zombies stop and attack it),
  and deals 6 contact damage every 0.5s to every zombie touching it.
- Wire kills pay 8 coins to the player who laid the segment.
- Once all five are up, the same pad reinforces wire up to level 3: +150 HP and
  +2 contact damage per level, healing existing segments.
- Dynamic sign switches between BARBED WIRE, REINFORCE WIRE and WIRE MAXED.

**Turret upgrades**

- Each of the five turret levels now upgrades **both** damage (12 -> 36) and
  range (70 -> 118). Sign shows the next level's DMG and RNG.

**Map pass**

- Night lighting with Atmosphere/fog, a dirt road to the gate, a FORT ZOMBIE
  sign, four wall torches with flickering point lights, sandbag emplacements,
  barrels, extra crates and lanterns.
- New watchtower behind the shop row with a climbable TrussPart, railings and a
  lamp — a real sniping perch.
- Pond, more dead trees, bushes and rocks around the field.

**Verification**

- Both scripts compile with the official Luau compiler and analyze with no
  lint warnings.
- Place file rebuilt and XML validated (2 scripts).
- Still needs a manual Studio playtest for feel/balance.

**Next**

- Playtest wire HP/damage and the turret range curve.
- DataStore save, sound pass, special zombies, boss every 10 waves.

## 2026-12-12 — Open world, loot and shops (v4)

Turned the arena into an 800 × 800 looting map around the fort.

**Map**

- New 800 × 800 ground with forest borders, main road, crossroad, dirt paths,
  streetlights, four parked cars, a lake, extra dead trees, bushes and rocks.
- Nine points of interest, each with a large glowing sign:
  DINER, three ABANDONED HOUSEs, GUN SHOP, GAS STATION, CHURCH (plus graveyard
  and steeple), WAREHOUSE, MILITARY CHECKPOINT.
- Map signpost at the gate with directions; buildings have interiors, windows,
  porches, furniture and interior lamps.

**Food / eating**

- Clickable food items on tables/counters/altars: burger (+30), soda (+15),
  canned food (+20), medkit (+60). Can't eat at full HP. Eaten food respawns
  after 45 seconds.

**Flashlights**

- Pickups in two houses and the church grant a permanent headlamp PointLight
  (range 46) that survives respawns.

**Cash and free guns**

- Cash stashes in the diner-area houses, gun shop and warehouse give 45–80
  coins once per player per session.
- Gun racks: SMG, Shotgun and Battle Rifle in the gun shop, Minigun in the
  warehouse, RPG at the checkpoint. Found guns are unlocked free and equipped.

**Gameplay changes**

- Zombies spawn around the whole town (11 ring points), walk at 10 base speed,
  and aggro players within 30 studs while exploring.
- Players inside any building are hidden from zombie targeting, so houses work
  as safe rooms.
- Intermission raised to 24 seconds (loot window), first wave delay 15.
- HUD hint and cleared-wave text point players at looting.

**Verification**

- Server and client compile with the official Luau compiler; analyzer reports
  no lint warnings.
- Place file rebuilt and XML validated (2 scripts, 97 KB).
- Needs a Studio playtest for map feel, loot balance and wave pacing.

**Next**

- Playtest the open-world loop: is 24s enough to loot, are zombies too slow?
- DataStore save, sound pass, special zombies, boss every 10 waves.
- More town locations: hospital, school, police station.

## 2026-12-12 — Guns are found only (v5)

Removed the base gun shop; guns now come only from the world.

- Deleted the five weapon pads (SMG, Rifle, Shotgun, Minigun, RPG) and
  `buyWeapon`, so no gun can be bought with coins anymore.
- Removed the now-unused `cost` values from the `WEAPONS` table.
- Added a **GUN LOCKER** pad at the fort, front and centre behind the spawn.
  Clicking it cycles through the pistol plus every gun the player has found in
  town and equips the next one, free. If nothing has been found yet it points
  players at the gun shop, warehouse and checkpoint.
- Personal upgrades (Damage, Fire Rate, Max Health) and all defensive pads
  (wire, turret, repair) are unchanged — those are still the coin sinks.
- Removed the old "weapons for coins" section from the README and updated the
  loot/tips copy.

**Verification**

- Server compiles with the official Luau compiler; analyzer clean.
- Place rebuilt (96 KB) and XML validated.
- Needs a quick Studio check that the locker cycles correctly after finding
  multiple guns.

## 2026-12-12 — House, shop and gun-shop variety (v6)

Added 15 new buildings to the town: 5 new house types, 5 shop types and 5 new
gun-shop types.

**5 house types**

- ABANDONED CABIN (southeast) — gable roof, beans/medkit/flashlight/40 coins.
- TWO-STORY HOUSE (east) — interior platform reached by a climbable truss,
  medkit/soda/flashlight/55 coins upstairs.
- OLD TRAILER (south) — metal body, wheels, soda/burger/35 coins.
- FARMHOUSE (southwest) — gable roof, porch columns, beans/medkit/flashlight/50.
- RUINED MANSION (far southwest) — no roof, broken columns, rubble, medkit/
  flashlight/60.

**5 shop types**

- GROCERY (northeast): burgers, soda, beans, 60 coins.
- PHARMACY (northwest): 3 medkits, soda, 50 coins.
- HARDWARE (southeast): food, medkit, 2 flashlights, 55 coins.
- LIQUOR (southwest): 4 sodas, 45 coins.
- CLOTHING (east): soda, medkit, flashlight, 50 coins.
- All five get an awning, sign and interior counter.

**5 new gun shop types (plus the original Gun Shop)**

- POLICE STATION (west): SMG + Battle Rifle, medkit, 70 coins.
- HUNTING STORE (northeast): Battle Rifle + Shotgun, 50 coins.
- MILITARY SURPLUS (north): Shotgun + Minigun, medkit, 60 coins.
- BLACK MARKET (far southwest): RPG, 80 coins.
- PAWN SHOP (south): SMG + Shotgun, 65 coins.

**Supporting work**

- `buildBuilding` now takes options (`noRoof` for ruined/gable buildings).
- New helpers: gable roofs, awnings, porch columns, trailer wheels, rubble,
  upstairs platform + ladder, generic house/shop/gun-shop loot layouts.
- 6 new dirt paths to the new districts; moved one tree that spawned inside the
  hunting store.
- Map sign updated to point at the expanded town.

**Verification**

- Server compiles with the official Luau compiler; analyzer clean.
- Place rebuilt (107 KB) and XML validated (2 scripts).
- Not playtested in Studio yet — focus the first test on building entrances,
  the two-story ladder, and loot pickups in the new interiors.

## 2026-12-12 — Random town every server (v7)

The map layout is now different on every server start.

- Seeded `math.random` at boot and converted the 15 extra buildings (5 house
  types, 5 shops, 5 new gun shops) into placement functions that search for a
  free spot each run. Same content, new locations every session.
- Placement rules keep buildings clear of: the fort and wire, all nine fixed
  landmarks (+8 studs), the lake, graveyard, checkpoint, gas canopy, map sign,
  the original dirt paths, the main road, the crossroad, the map edge and every
  zombie spawn point. 9-stud gaps between random buildings.
- Fallback lots (the old fixed positions) if a search ever fails.
- Trees, bushes and rocks now scatter randomly too, avoiding roads, buildings,
  the lake, paths and each other.
- Zombies now steer around buildings (five candidate headings per step) instead
  of clipping through walls. Players still hide inside buildings.
- Map sign now says the layout changes every server and to follow the glowing
  signs.
- README updated: 15 random buildings, nine fixed landmarks, nature random.

**Verification**

- Server compiles with the official Luau compiler; analyzer clean.
- Place file rebuilt (112 KB), XML validated (2 scripts).
- Needs a multi-server check: each new server should show different building
  positions, with no overlaps and every building reachable.

## 2026-12-12 — Map expanded to 1000 × 1000 (v8)

- Ground doubled in side length from 800 to 1000 (about 56% more area).
- Forest border moved from ±395 to ±495.
- Main road lengthened to z ≈ 427; crossroad widened to ±350.
- Two more streetlights and two more parked cars on the new road section.
- Random building bounds expanded to ±415 (search rect ±480); random nature
  expanded to ±465; tree/bush/rock counts raised to 38/22/16.
- Fog extended to 850 so the far buildings stay visible.
- README map badge/heading updated.

**Verification**

- Server compiles; place rebuilt (112 KB), XML validated.
- Needs a playtest to confirm the larger map still feels populated and the fog
  doesn't hide landmarks too early.

## 2026-12-12 — No waves, zombie-packed buildings (v9)

Pivoted from wave defense to continuous survival/looting.

- Removed the wave loop, wave HUD, wave leaderstat, wave bonuses, automatic wall
  repairs and the "wave cleared" announcements.
- **Interior hordes**: every building spawns ~10 zombies when a player is within
  120 studs. 34–48 HP, speed 7, 9 damage. They are clamped inside the building,
  chase anyone inside, and can't hit through walls. They despawn when no player
  is within 200 studs; if you stay, missing zombies refill after 30 seconds.
- **Ambient zombies**: target population 55, spawning 3 at a time every 1.2s at
  random outdoor spots (biased around buildings, and away from
  players/buildings/fort/lake). 48–66 HP, speed 8.5, 12 damage. They wander,
  chase players outside within 32 studs, avoid entering buildings, and attack
  the fort's wire/wall when close.
- Turrets now ignore interior zombies; barbed-wire contact damage only applies
  to ambient zombies.
- Coins per kill raised to 10; no wave bonuses.
- HUD now reads ZOMBIE SURVIVAL / ZOMBIES ALIVE, and the leaderboard shows only
  Coins and Kills.
- README rewritten as "Zombie Town Survival" (place file keeps its old name).

**Verification**

- Server compiles; analyzer clean; place rebuilt (116 KB), XML validated.
- Needs a playtest for interior horde density, refill timing, ambient population
  and how survivable the fort feels without waves.

## 2026-12-12 — Mercy Hospital and mutants (v10)

Added a fixed mutant hospital and two mutant zombie types.

- **Mercy Hospital** at (0, -260), far south of the fort, 64 × 44 with a north-
  facing entrance and a dirt path from the base. Red cross + MERCY HOSPITAL sign.
- New `doorNorth` option in `buildBuilding` (hospital entrance faces the fort).
- Hospital interior: reception, 8 beds, operating table, blood, ward lights.
  Loot: 5 medkits, flashlight, free SMG rack, 100-coin stash.
- Building hordes now support `mutant` and `population` options; the hospital
  spawns 14 mutants instead of the normal 10.
- **4-Arm Brute**: four-arm purple rig, 150–180 HP, speed 5.2, 20 damage,
  worth 30 coins. Slow, tanky, heavy hitter.
- **3-Leg Runner**: three legs, one big yellow eye, 40–55 HP, speed 12.8,
  8 damage, worth 15 coins. Very fast.
- Mutants use the same interior AI; kills pay their own coin value.
- 60% of ambient zombies spawning within 110 studs of the hospital are mutants,
  mixing brutes and runners outside too.
- README updated with the hospital, mutant table, new coin rewards and tips.
- Interior despawn range reduced to 180 so the hospital horde doesn't stay
  active while a player is at the fort.

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a playtest for hospital difficulty (14 mutants vs. a pistol) and mutant
  speed/damage balance.

## 2026-12-12 — Sprinter, crawler and spitter (v11)

Expanded the common zombie roster. Regular stays the baseline.

- **Sprinter**: lean orange-eyed rig. 38 HP, walks at 6.5, bursts to **11** for
  1.8s every ~5s while chasing, 9 damage, 12 coins. Deliberately **slower than
  the 3-leg runner (12.8)** per the design note.
- **Crawler**: new low-profile rig (body on the floor, arms forward, legs
  dragging). 20 HP, speed 5.5, 5 damage, 5 coins. Every non-crawler death has a
  **10% chance** to spawn a crawler from the body; it inherits indoors/outdoors
  and the building it died in.
- **Spitter**: bloated green rig with a neon mouth and poison sac. 60 HP, speed
  4.5, 8 melee damage, 15 coins. Every 3.5s it spits a glowing poison ball at a
  player up to 65 studs away; impact creates an **8-stud green pool for 6s**
  that deals **4 damage every 0.5s**. Pools only hurt players.
- Normal buildings now roll **70% regular / 15% sprinter / 15% spitter**;
  ambient zombies use the same mix, except near the hospital where mutants
  still take over. Crawlers are exclusively corpse-spawned.
- Poison pools are damage-ticked in their own task and cleaned up on expiry.
- README updated with type stats, spawn mix, poison/crawler rules and the new
  coin payouts.

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a playtest to check spitter pool damage/visual size, sprinter bursts,
  crawler visibility and the 10% conversion rate.

## 2026-12-12 — 100 cap, 10s respawns, death lobby and gun skins (v12)

Reworked spawning around one global population, and added the lobby/skin loop.

**Spawning**

- Global cap: **100 zombies alive at once**, interiors and ambient combined.
- Ambient fill stops at **80** so building hordes always have room.
- **Every kill queues a replacement 10 seconds later**; the pending queue spawns
  it in the same context when possible (same building if a player is still near,
  otherwise outdoors), up to the cap.
- Buildings now spawn their horde **once per visit**; they no longer refill on a
  30s timer. Replacements come from the 10s kill queue.
- When a building horde needs space at the cap, `makeRoom()` removes the ambient
  zombies farthest from players to free slots.
- HUD shows `ZOMBIES ALIVE: N / 100`.

**Death lobby**

- Two spawns now exist: the fort and a floating lobby at (0, 250, -700).
- When you die, `RespawnLocation` switches to the lobby; you respawn there after
  the normal 4 seconds. Coins are kept.
- The lobby has SKIN SPIN, SKIN LOCKER and RETURN TO TOWN pads, neon rails/lights
  and a rotating display gun.
- RETURN TO TOWN teleports you to the fort at full health with a 2s forcefield
  and switches future respawns back to the fort.

**Gun skins**

- 8 skins: Gold, Ice, Lava, Jade, Shadow, Candy, Circuit, Rust.
- SKIN SPIN costs **500 coins** and rolls only skins you do not own yet; all
  owned means no charge.
- SKIN LOCKER cycles owned skins for free.
- Skins recolor the equipped gun handle and apply automatically to every new
  gun and after respawns.
- HUD now shows `SKIN: <name>` under the weapon.
- Skin ownership is per session; no DataStore yet.

**Verification**

- Server compiles; analyzer clean; place rebuilt (145 KB), XML validated.
- Needs a playtest of the death → lobby → return flow, the 100-population cap,
  10s replacements, spin economy and skin application on all guns.

## 2026-12-12 — Survival-scaled horde, no fixed cap (v13)

Removed the 100-zombie cap and tied the horde to how long players survive.

- **No gameplay cap.** Ambient target starts at **8** and grows by **+2 every
  25 seconds** of the longest current survival streak.
- **Building hordes** start at **4**, grow by **+1 every 45 seconds**, and cap at
  their normal 10 (14 at the hospital).
- Per-player survival timers: set on spawn/return, cleared on death. The horde
  uses the **longest active streak**, so one death in co-op doesn't reset it.
- When every player is down, the target drops back to 8 and excess ambient
  zombies are cleared (up to 6 per spawn tick).
- The 10-second kill replacement queue is unchanged; it now reserves ambient
  population slots so kills are replaced rather than instantly refilled.
- HUD: `SURVIVED m:ss - ZOMBIES: N`; lobby shows `IN THE LOBBY - SPIN OR RETURN`.
- Only a **350 technical safety ceiling** remains to protect marathon servers.
- README updated from cap language to survival scaling.

**Verification**

- Server compiles; analyzer clean; place rebuilt (146 KB), XML validated.
- Needs a playtest to judge the growth pace (8/+2 per 25s) and the 4→10 building
  ramp, plus a solo death reset and a co-op death without full reset.

## 2026-12-12 — Two-gun loadout, auto-best and floor drops (v14)

- You start with a **Pistol**; each player carries at most **2 guns**.
- Added explicit weapon ranks for "better" comparisons:
  Pistol → SMG → Shotgun → Rifle → Minigun → RPG.
- `acquireWeapon()`:
  - already carrying it → equip it;
  - one slot free → keep it, equip the better of the two;
  - both slots full → keep the better two, drop the worst of the three on the
    floor; if the new gun is worse than both, the new gun drops instead.
- Dropped guns become physical floor pickups with a billboard and ClickDetector,
  takeable by anyone, and despawn after 60 seconds. They use the dropper's skin
  color.
- Gun racks now call `acquireWeapon`; the hospital SMG rack and all others use
  the two-slot rules.
- **Q swaps** between carried guns via a new `SwapGun` RemoteEvent and client
  input; the **GUN LOCKER** pad at the fort does the same.
- HUD adds `STOWED: <other gun>` under the current gun and skin; hint line is
  now `Q SWAP GUN - HOLD CLICK / TAP TO FIRE`.
- Removed the old unlimited `State.owned` list and the old locker-cycles-everything
  behavior.

**Verification**

- Server + client compile; analyzer clean; place rebuilt, XML validated.
- Needs a playtest: pick up a third gun, confirm the worst drops as a clickable
  pickup; press Q to swap; respawn and confirm the two-gun loadout persists.

## 2026-12-12 — Coin and survival leaderboards (v15)

Added two live top-5 leaderboards and a native survival stat.

- On-screen left panel with **MOST COINS** (current balance) and **LONGEST
  SURVIVAL** (best uninterrupted streak this session), refreshed every second.
- Added `State.bestSurvival`; active streaks are folded into the best value every
  update, and finalized in the Humanoid.Died handler.
- Added a `Best Survival` StringValue to leaderstats (`m:ss`), so the normal
  Roblox player list shows Coins, Kills and Best Survival.
- Survival leaderboard uses DisplayName, truncates long names, breaks ties by
  coins; coin board breaks ties by best survival.
- HUD panels are top 5 and update for every player; leaving players disappear.
- Leaderboard values are session-only (no DataStore).

**Verification**

- Server compiles; analyzer clean; place rebuilt (161 KB), XML validated.
- Needs a multiplayer check: two players with different coin balances and
  survival streaks should rank correctly on both boards and in the player list.

## 2026-12-13 — Saved progress (v16)

- Added a DataStore (`ZombieTownSave_v1`) saving **coins, best survival, owned
  skins + selected skin, and flashlight**.
- Load happens after setupPlayer via a second PlayerAdded handler; it waits for
  `leaderstats`, applies saved values, updates `Best Survival`, restores skins
  and re-equips the current gun with the saved skin.
- Saves on PlayerRemoving (before cleanup), every 60 seconds, and in
  `BindToClose` (with a 2s wait).
- Load failures disable saving for that player instead of overwriting real data
  with defaults; DataStore unavailability falls back to a normal unsaved game.
- Carried guns/loadout, upgrades and fort defenses intentionally remain
  session-only.
- Saved coins and best survival feed the existing leaderboards for players in
  the server.
- README updated with what saves, Studio API access, and the new limits.

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a save/load test: earn coins, die with a best time, leave, rejoin, and
  confirm coins, best survival, selected skin and flashlight return. Studio API
  access must be enabled for this test.

## 2026-12-13 — Permanent lobby upgrades + day/night cycle (v17)

- Added three permanent lobby pads:
  - **PERMANENT SPEED** — 500 coins/level, +2 walk speed, 5 levels (16→26).
  - **PERMANENT HEALTH** — 500 coins/level, +25 max HP, 5 levels (100→225).
  - **EXTRA GUN SLOT** — 1,500 coins/purchase, +1 carried gun, 3 purchases
    (2→5 slots).
- Permanent levels are stored in DataStore alongside coins/best/skins/flashlight;
  `applyPermanentStats()` applies health, speed and max slots on spawn and after
  load. In-run health upgrades stack on top.
- Gun capacity now reads `State.maxSlots`; the auto-best/floor-drop logic works at
  any capacity. HUD shows `GUNS x/y` plus the other carried guns.
- Added a **5-minute day / 6-minute night** cycle:
  - Day: bright, fog end 1000.
  - Night: brightness 0.15, near-black ambient, fog end 130 — the flashlight
    only lights nearby.
  - Lighting/Atmosphere tween over 8s; zombies keep spawning/fighting.
  - HUD top-centre shows `DAY/NIGHT n` and a countdown; day number increments
    after each night.
- README updated with permanent upgrades, night planning and saved fields.

**Verification**

- Server compiles; analyzer clean; place rebuilt (167 KB), XML validated.
- Needs a playtest of permanent upgrades (buy, die, rejoin, confirm levels) and
  night visibility with/without flashlight.

## 2026-12-13 - Boss kill milestones (v18)

- Added a server-wide kill counter (`State.totalKills`) shown on the HUD as
  `KILLS x - NEXT BOSS AT y`.
- Three bosses spawn at the fort gate `(0, 0, 15)`:
  - **1,000 kills - The Abomination**: 2,500 HP, speed 6, 25 damage, 500 coins.
    Oversized red brute with two sets of arms.
  - **3,000 kills - Sprint Reaper**: 1,800 HP, speed 16, 30 damage, 750 coins.
    Oversized green sprinter, faster than any normal zombie.
  - **5,000 kills - Mutant Colossus**: 5,000 HP, speed 20 (fastest), 50 damage
    per close hit, 1,500 coins. Purple rig with exactly 3 arms and 4 legs.
- Bosses get a BillboardGui name + health bar above their heads; the bar updates
  on every hit.
- Boss aggro range is 200 studs (normal 32); they hit walls/wire for 40.
- Bosses never convert to crawlers and never queue a normal replacement.
- After 5,000, the Mutant Colossus repeats every +2,000 kills.
- Bosses are excluded from ambient trimming and bypass the 350 safety ceiling so
  a milestone can never silently fail to spawn.
- Kill counts are per-server and reset on shutdown; they are not saved.
- README updated with the boss table and tips.

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a playtest: reach 1,000 kills, confirm the boss spawns at the gate, the
  overhead bar drains, and the defeat announcement fires.

## 2026-12-13 - Teams / clans (v19)

- Added a **TEAM panel** on the top-right: username box + ASK button,
  ACCEPT / DECLINE prompt, JOIN LEADER and LEAVE buttons.
- Any player can send a request to any other player in the same server by
  username or display name. The sender becomes the leader; the accepter becomes
  the member. Teams are exactly 2 players.
- Teams are saved in a new `ZombieTownTeams_v1` DataStore; each player's save
  now stores `teamCode`. A failed team fetch keeps the code, so a temporary
  DataStore error cannot silently break a team.
- Cross-server follow:
  - `MessagingService` topics find the leader's current server and announce
    leader joins.
  - The member is teleported with `TeleportAsync` + `TeleportOptions.ServerInstanceId`
    when the leader is in a different server.
  - The member retries every 45 seconds while the leader is offline.
  - JOIN LEADER runs the lookup manually.
  - Studio skips teleporting (Roblox cannot move players between servers in
    Studio) and tells the player.
- Teleport failures clear the guard and retry later; `TeleportInitFailed` is
  handled.
- Player leave keeps the team intact so the pair can rejoin later; only LEAVE
  deletes the team record. Stale request links are cleared on leave.
- Client script wires the team buttons to a new `TeamAction` RemoteEvent; the
  server validates every action.
- README updated with the team panel, saved fields and live-game limitation.

**Verification**

- Server and client compile; analyzer clean; place rebuilt, XML validated.
- Needs a live test with two accounts: form a team in one server, have the
  leader join a different server, confirm the member is teleported in. In Studio
  only the request/accept/leave flow can be tested.

## 2026-12-16 - Boss milestones retuned for normal play (v20)

- Retuned boss milestones from 1,000 / 3,000 / 5,000 kills to
  **100 / 300 / 500 kills** (same 1:3:5 shape). The endless Mutant Colossus now
  repeats every **+200** kills (700, 900, 1,100, ...) instead of +2,000.
- Why: at 10-30 coins per kill the old thresholds sat far past the point where
  every permanent upgrade and skin is already bought; a normal 20-30 minute
  session only produces a few hundred kills, so most players would never see
  the first boss.
- Boss stats, models, spawn point, health bars and rewards are unchanged.
- The HUD `NEXT BOSS AT` text picks up the new numbers automatically.
- README updated throughout.

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a playtest: confirm the Abomination appears at 100 kills, Sprint Reaper
  at 300, Mutant Colossus at 500, and the next Colossus at 700.

## 2026-12-16 - 5 new guns, 2 new zombies, texture pass (v21)

**Guns (11 total)**
- Added **Magnum** (58 dmg heavy pistol), **Flamethrower** (short 38-stud
  cone, 4 pellets, orange jets), **Sniper** (260 dmg, pierces 4, 520 range),
  **Railgun** (190 dmg, pierces 8, thick cyan beam) and **Grenade Launcher**
  (120 blast in 12 studs, faster projectile than the RPG).
- Shooting now supports per-weapon `range`, `pierce` (hitscan continues
  through zombie models), `blastRadius`, `blastDamage`, `projectileSpeed`,
  `projectileSize`, `projectileColor`, `tracerColor` and `tracerThickness`.
- Every gun is now a multi-part model built from a per-weapon `parts` list:
  slide/barrel/muzzle/grip/trigger guard/sights, magazines, stocks, scopes with
  neon lenses, minigun barrel cluster, flamethrower fuel tanks, railgun coils,
  launcher drum and RPG warhead. Equipped tools use WeldConstraint parts; floor
  drops and gun racks use the same builder as anchored display models.
- New auto-equip order: Pistol, SMG, Magnum, Shotgun, Battle Rifle,
  Flamethrower, Sniper, Minigun, Railgun, Grenade Launcher, RPG.
- Rack placement: Gun Shop (fixed) adds Magnum + Sniper; Warehouse adds
  Flamethrower; Hardware Store adds Flamethrower; Pawn adds Magnum; Hunting adds
  Sniper; Military Surplus adds Grenade Launcher; Black Market now has Railgun
  and RPG.

**Zombies (2 new types + visual pass)**
- **Bloater**: 110-130 HP, slow (4.0), 12 melee, 25 coins. On death it bursts:
  26 damage to players within 12 studs and leaves a poison pool. Does not turn
  into a crawler. 10% of common spawns day and night.
- **Stalker**: 36-44 HP, 13.2 speed (fastest common zombie), 14 damage, 22
  coins. 6% of day spawns, 22% of night spawns; night mix now 10% sprinter,
  8% spitter, 10% bloater, 22% stalker, 50% normal.
- Rebuilt `buildZombieModel` with materials (Sand skin, Fabric clothes, Leather
  pants, Marble bone, CorrodedMetal/DiamondPlate armor, Neon glow) and extra
  geometry: clothes, wounds, ribs, jaws/teeth, hair, shoes, armor plates, spikes,
  claws, pustules and boss cores/horns. Detail parts are CanQuery=false and
  CastShadow=false to limit cost.

**Buildings (texture pass)**
- `buildBuilding` now accepts style options: wall/floor/roof/trim/foundation
  materials, window colour, shutters, railings, chimney, roof unit.
- Added foundation skirt, corner trim posts, door frame + lintel, porch lamp
  with PointLight, framed side and front windows with mullions, shutters,
  roof fascia, rooftop AC units, chimneys, porch railings.
- `addAwning` is now 5 alternating fabric stripes with a striped valance and
  two support posts; `addGableRoof` adds eave trim and a ridge beam.
- All 24 buildings got their own material styles (brick, wood, concrete,
  marble/granite, corrugated metal, diamond plate, pavement floors).

**Verification**
- Server and client compile; analyzer clean; place rebuilt (265 KB),
  XML validated.
- Needs a playtest: check gun model orientation in first person, pierce/blast
  behaviour, bloater burst fairness, stalker night pressure and building
  facade part counts/visuals.

## 2026-12-16 - Permanently first-person camera (v22)

- Locked the game to first person at every layer:
  - `build/build_rbxlx.py` now writes `StarterPlayer` defaults:
    `CameraMode = 1` (LockFirstPerson), `CameraMaxZoomDistance = 0.5`,
    `CameraMinZoomDistance = 0.5`.
  - Server `lockFirstPerson(player)` sets the camera mode and both zoom
    distances on join and again in `onCharacterAdded` (every respawn / lobby
    return / team teleport).
  - Client script calls `lockFirstPerson()` immediately, on `CharacterAdded`,
    and re-applies it if `CameraMode`, `CameraMinZoomDistance` or
    `CameraMaxZoomDistance` ever change.
- README updated with a First-person camera section.

**Verification**

- Server and client compile; analyzer clean; place rebuilt (266 KB),
  XML validated with the new StarterPlayer camera properties.
- Needs a quick Studio check: mouse wheel / pinch zoom does nothing and the
  camera stays first person after dying and returning from the lobby.

## 2026-12-16 - Third-person camera only in the death lobby (v23)

- Replaced the unconditional first-person lock with a lobby-aware camera:
  - Server `applyCameraFor(player)` checks whether the player's respawn
    location is the lobby spawn, sets a `LobbyThirdPerson` player attribute,
    and applies either:
    - **Lobby:** Classic camera, zoom clamped 8-12 studs (third person).
    - **Everywhere else:** LockFirstPerson, min/max zoom 0.5.
  - Called on join (`setupPlayer`), every respawn (`onCharacterAdded`), and in
    `returnToTown` so clicking RETURN TO TOWN switches immediately back to
    first person.
  - Client `applyCameraMode()` reads the `LobbyThirdPerson` attribute and
    re-applies the matching camera mode/zoom on attribute change, property
    change and CharacterAdded.
- StarterPlayer defaults remain LockFirstPerson, so the first frame and all
  normal play are first person.
- README updated (camera section + lobby section).

**Verification**

- Server and client compile; analyzer clean; place rebuilt, XML validated.
- Needs a playtest: die -> lobby should be third person at 8-12 studs with
  zoom working; RETURN TO TOWN should snap back to locked first person;
  dying again should return to lobby third person.

## 2026-12-16 - B7 Research Bunker + The Doctor (v24)

- Added an underground lab (floor top at y = -75) under Mercy Hospital:
  - Hospital entrance pad (`BUNKER ELEVATOR` at (0, 0.6, -242.6)) teleports
    players down with a 2-second forcefield; an `ELEVATOR UP` pad in the bunker
    returns them to the hospital.
  - Arena: 54x44 room with metal walls, concrete floor/ceiling, 6 pillars with
    light strips, 4 ceiling PointLight strips, 12 glass specimen tanks with
    glowing fluid, 2 lab tables with monitors and vials, floor guides, a
    hazard line, a glowing Doctor bay and wall/baseboard trim.
  - Bunker signs use depth-tested billboards (AlwaysOnTop=false, MaxDistance
    95) so they cannot be seen through the ground.
- New bunker zombie kind `"bunker"`:
  - Spawns relative to `BUNKER.floorY`; bypasses the 350 horde cap; never
    queues the 10-second respawn and never converts to crawlers.
  - AI: only targets players inside the bunker (checked by `isInBunker`),
    wanders inside the arena bounds, clamps movement to the room, and is
    ignored by fort turrets/wire.
  - Encounters start when a player enters and reset (Doctor + mutants
    despawn) after 4 seconds with nobody inside; 5-second re-entry cooldown.
- **The Doctor** (boss):
  - 3,000 HP, speed 8.5, 30 melee damage (6.8-stud reach), 1,000 coins.
  - Custom 48-part model: white lab coat with tails, shirt/tie, belt, badge,
    surgical mask + straps, head mirror, cap/hair, green glowing eyes,
    stethoscope, rubber gloves, giant glowing syringe and scalpel.
  - Boss bar uses MaxDistance 48 so it is only visible inside the bunker.
  - **Blinding Flash:** first at 6s, then every 14s; flashes the room with a
    neon sphere + light and calls `blindPlayer()` on every bunker player.
    HUD has a new full-screen `BlindOverlay` frame (ZIndex 50) with
    "BLINDED BY THE DOCTOR!" for 2.8s, fading out over 0.85s.
  - **Summon Mutants:** first at 2.5s, then every 11s; spawns a 3-Leg Runner
    or 4-Arm Brute at a random bunker point away from players, up to 4 alive.
  - On defeat: announces server-wide, kills all remaining summoned mutants
    (awarding their coins to the killer), sets a 90-second respawn cooldown
    and shows a notification.
- Camera stays first person in the bunker; deaths still send players to the
  third-person lobby.
- README updated (new bunker section, hospital pointer, boss note, coin table,
  tips, tuning, roadmap).

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a playtest: ride the elevator down, confirm the Doctor spawns, the
  blind overlay lasts ~2.8s and fades, mutants spawn up to 4, the Doctor's bar
  is only visible in the bunker, killing him clears the room and pays out,
  and leaving resets the fight.

## 2026-12-16 - Animations, boss slam/charge moves, Blood Moon, supply drops (v25)

- Procedural animations (all zombies, mutants, bosses, The Doctor):
  - `buildZombieModel` now returns an `anim` list of limb entries (legs/arms
    with hip/shoulder pivots); `animateZombie()` swings limbs in diagonal pairs
    while moving, relaxes to rest when idle, adds an attack swing for 0.32s on
    melee/spit hits, and applies special poses during boss moves.
  - Animations run every Heartbeat after PivotTo movement; charge moves advance
    the walk phase quickly.
- Boss special moves with ground telegraphs:
  - **Abomination**: Ground Slam - 0.9s red circle (15 radius), 35 damage,
    9s cooldown.
  - **Sprint Reaper**: Charge Dash - 0.75s red lane, speed 38 for 0.6s, 32
    contact damage, 7.5s cooldown.
  - **Mutant Colossus**: Stampede Charge - 0.85s lane, speed 34 for 0.8s,
    45 contact damage, ends in a 12-radius slam for 34, 10s cooldown.
  - **The Doctor**: Syringe Rush - 0.6s lane, speed 30 for 0.5s, 28 contact
    damage, 13s cooldown (in addition to blind + summons).
  - Telegraph parts, glow PointLights, slam shockwave rings and charge moves
    are cleaned up on recovery, death and bunker reset.
  - Charges stop at buildings/bunker bounds; each charge hits a player once.
- Blood Moon:
  - Every second night (Night 2, 4, 6...) is a Blood Moon: `State.bloodMoon`
    is true, lighting uses `BLOOD_NIGHT_LIGHTING` (dark red), Atmosphere and a
    Lighting `ColorCorrectionEffect` tint the screen red; HUD shows
    `BLOOD MOON - m:ss` in red.
  - Ambient target x2 (cap 350) with doubled spawn group; building horde
    targets x2 (up to 2x population) with a one-time top-up per building per
    night; blood moon spawn mix shifts to 30% stalker, 14% sprinter, 10%
    spitter, 10% bloater; all kill coins x2.
- Supply drops:
  - `updateSupplyDrops()` runs in Heartbeat: first drop at 90s, then every
    150s, one active drop at a time, 90s lifetime after landing.
  - Crate falls from 75 studs over 2.4s at a random outdoor point with a
    240-stud gold beacon beam, glowing crate model, billboard and ClickDetector.
  - On landing: popEffect, server announce, and per-player distance/direction
    hint (`SUPPLY DROP ~180 STUDS NORTH-EAST`).
  - Opening gives either 120-240 coins (45%) or a free gun from a weighted
    19-entry list (55%) via `acquireWeapon`.
- Refactored new helper sections into `do ... end` scopes with a few exposed
  locals because the script hit Luau's 200 top-level local register limit.
- README and worklog updated.

**Verification**

- Server and client compile; analyzer clean; place rebuilt (318.8 KB),
  XML validated.
- Needs a playtest: zombie limb animation visually lines up on all rigs
  (normal, crawler, runner, boss3 3 arms/4 legs, Doctor), boss telegraphs and
  charge/slam hits, Blood Moon on Night 2 (red sky, double zombies, double
  coins, HUD label), and a supply drop landing, hint, opening and expiry.

## 2026-12-16 - Zombie Mech super boss at 1,000 kills (v26)

- New super boss "ZOMBIE MECH" at 1,000 server kills, then every +1,000 kills
  (2,000, 3,000, ...). Only one Mech at a time: if the next mark is reached
  while one is alive, the next spawns as soon as it dies.
- Stats in BOSS_INFO: 12,000 HP, speed 6, 60 melee damage, 5,000 coins, 80
  structure damage, baseY 34 (about 55 studs tall with exhaust stacks).
- Giant silhouette rig in buildZombieModel (`variant == "mech"`): dark
  corroded/metal zombie shape with giant torso, head, long arms and legs,
  shoulder pads and spikes, chest plate with glowing core ring, vents, bolts,
  tattered cloth rags, knee/foot armour with toe claws, left claw hand, right
  cannon arm with glowing muzzle, back exhaust stacks with neon tips, brow,
  side plates, jaw grille with teeth, and big glowing red-orange eyes.
- Fog: `State.mechFog` + `MECH_FOG_BY_PHASE` (day/night/blood fog presets);
  `onMechPresenceChanged(true/false)` tweens the current phase lighting with
  FogStart 8, FogEnd 105-118, thicker atmosphere density/haze over 4 seconds.
  Day/night phase changes keep the fog while the Mech lives, using
  `applyCurrentSky()`; the fog lifts 4s after the Mech dies.
- Screen-top boss bar: new `MechBossBar` Frame in the HUD (top centre below
  the kill counter) with title "ZOMBIE MECH", HP text and orange-red fill,
  updated in `updateHUD` and hidden when no Mech is alive. Mech skips the
  floating head billboard bar.
- Move: new `BOSS_SLAMS.mech` (1.5s wind-up, 28-stud radius, 45 damage, 8s
  cooldown) with an orange shockwave ring; slam trigger now uses horizontal
  distance so giant/tall bosses slam at the right range.
- Spawn/defeat hooks: `spawnMechBoss()` and `onMechKilled()` in a scoped
  block; milestone loop in `startSurvival` checks `State.nextMechKills`;
  killZombie routes mech deaths to `onMechKilled`, which clears `State.mech`,
  lifts fog, announces and notifies the killer.
- README/WORKLOG updated (super boss section, special-moves table, tips,
  tuning, roadmap).

**Verification**

- Server compiles; analyzer clean; place rebuilt, XML validated.
- Needs a playtest: reach 1,000 kills (or temporarily lower nextMechKills),
  confirm the Mech spawns at the gate, fog closes in, the top bar reads
  ZOMBIE MECH and drains, the 28-stud slam telegraph is fair, killing it
  lifts the fog and pays 5,000 (10,000 in Blood Moon), and the next Mech
  appears at 2,000 kills.\n
## 2026-12-16 - Zombie Mech eyes, boss music, Horde Call and Poison Barrage (v27)

- Removed the endless Mutant Colossus repeats at 700, 900, 1,100, ...:
  deleted `State.nextEndlessBoss` and the +200 loop in the milestone task.
  The 100 / 300 / 500 milestones stay; after 500 the next boss is the Mech
  at 1,000, then every +1,000. HUD now shows "NEXT BOSS AT 1,000" after
  the Colossus and "ZOMBIE MECH ACTIVE" while he lives.
- Mech eyes: replaced the small orange-red eyes with oversized pure-red
  neon eyes (2.3 x 1.25), two translucent `EyeHalo` balls and a bright
  red PointLight on each eye (brightness 9, range 46) so the glow cuts
  through the fog.
- Mech boss music: `spawnMechBoss()` creates a looping Sound in workspace
  using `rbxassetid://128007000574959` ("Epic Boss Battle", public track),
  volume 0.9, and plays it for the whole server. `onMechKilled()` stops
  and destroys it (Blood Moon kill notice now shows the doubled reward).
- Mech arm details (`ForearmL/R`, `FistL/R`, `MechClaw`, `CannonBarrel`,
  `CannonMuzzle`, `CannonGlow`) are now `armDetail` animation entries that
  follow the arm bones, so raised-hand moves actually bring the hand and
  cannon with them. The animator supports separate left/right arm
  overrides (used by the poison hand raise).
- Move 1 - Giant Horde Call: new `spawnMechHorde()` in the ZOMBIE MECH
  block. First call 5-8s after spawning, then every 22-28s. A 64-stud
  orange-red portal + 42-stud core pulses for 1.7s while the Mech raises
  both arms; then up to 40 zombies spawn in a ring 13-36 studs around him
  (14 normal, 7 sprinter, 6 stalker, 5 spitter, 4 bloater, 2 brute,
  2 runner), shuffled, avoiding the fort and buildings. Cap of 96 living
  `mechHorde` zombies; they are flagged `mechHorde` so `killZombie` does
  not queue their 10s respawns. Announces "THE ZOMBIE MECH SUMMONS A
  HORDE!" and fires an orange shockwave.
- Move 2 - Hand-Tube Poison Barrage: unlocks only below 75% HP
  (`hp / maxHP < 0.75`, i.e. under 9,000 of 12,000). First barrage starts
  after a random 2-5s, then repeats every 17-23s. 3.2s wind-up: the Mech
  raises its left hand in front; `buildMechPoisonTube()` adds 4 sliding
  palm hatch plates, a frame, a glowing green 11.2-stud tube with muzzle,
  lip and four rails that slide 11.5 studs out of the hand. 18 red neon
  circles (radius 8.4 studs, 8-stud poison pool size) appear staggered
  over ~1.3s and blink at 7 toggles/s, parked on outdoor ground outside
  buildings and the fort, at least 12.5 studs apart: 6 near the nearest
  player, 4 near a second player, the rest around them/around the Mech.
  Then over ~1.3s, 18 green neon balls launch from the tube mouth every
  0.075s and arc to the circles; each landing calls `createPoisonPool`
  (same 8-stud, 6-second, 4-damage-per-0.5s pool as the Spitter) and
  plays a green splash. Circles keep blinking until their ball lands.
  Tube/circles are cleaned up in `cleanupBossSpecial`; already-launched
  balls still land and make pools if the Mech dies mid-flight.
- Ability priority while Mech is alive and off cooldown: Poison Barrage
  (if armed/due) -> Horde Call (if due) -> Mega Ground Slam. Horde and
  poison set their own next timers on completion.
- README/WORKLOG updated (removed +200 Colossus text, added eyes/music
  and both move sections, specials table, tips 28-29, tuning, roadmap).
  `ZombieWaveDefense.rbxlx` rebuilt.

**Verification**

- Server + client compile; analyzer shows no new non-global warnings.
- Needs a Studio playtest (temporarily lower `nextMechKills` or use a test
  command to reach the Mech quickly):
  1,000 kills should spawn only the Mech (no Colossus at 700/900/1,000);
  red eye glow visible in fog; boss music loops and stops on death; hordes
  of ~40 spawn every 22-28s with the portal telegraph, cap at 96 and do
  not respawn; below 9,000 HP the hand raises, hatch plates open, green
  tube extends, 18 red circles blink, 18 green balls arc out and create
  poison pools; once Mech dies the fog lifts and music stops; next boss
  waits for 2,000 kills.\n
## 2026-12-16 - Horde reduced to 10 + Crushing Stomp below 25% HP (v28)

- Horde Call is now **10 zombies** per call: `MECH_HORDE_MIX` changed from
  40 (14/7/6/5/4/2/2) to 10 -> 3 normal, 2 sprinter, 1 stalker,
  1 spitter, 1 bloater, 1 brute, 1 runner. Still shuffled around the Mech
  in a 13-36 stud ring, still capped at 96 living `mechHorde` zombies and
  still no 10s respawns. README renamed the move to "Horde Call".
- New Mech move 3 - **Crushing Stomp**, unlocked below 25% HP (under 3,000
  of 12,000): the Mech starts attacking on its own. `MECH_STOMP` constants
  in the animation/special block: windup 0.55s, 3 steps, stepInterval
  1.8s, warnTime 0.55s, speed 3.2 (very slow), foot radius 8, damage 15,
  recover 0.8s, cooldown 10-14s. Added `startMechStomp()` and a "stomp"
  branch in `updateBossSpecial`.
- Stomp behaviour: first arming is 1.5-3s after dropping below 25% (once
  `nextAbility` is free). Windup -> active: the Mech marches toward the
  nearest player at 3.2 studs/s with the same building-avoidance fan the
  normal AI uses. For each of 3 alternating footsteps (left, right, left),
  an orange 8-stud `MechStompCircle` appears 0.55s early at the predicted
  landing spot (foot lateral offset 5.5 + forward 1.6 + walk advance) and
  tweens brighter/grows; at impact it is destroyed, `slamShockwave` pops an
  orange 8-stud ring, and players on the ground within 8.5 studs of the
  ring take 15 damage. After the third step he recovers 0.8s, sets
  `nextStompAt = now + 10-14s`, then keeps mixing in slams, horde calls
  and poison barrages. `cleanupBossSpecial` destroys any pending stomp
  circle on death.
- Animations: `animateZombie` now supports separate `legLeftOverride` /
  `legRightOverride` (like the arm overrides). During Crushing Stomp the
  upcoming leg lifts forward while the other braces, arms come forward
  with a small sway, and recover eases back. Other zombies are unchanged.
- Ability priority below 25%: Poison (if due) -> Horde (if due) -> Crushing
  Stomp (if due) -> Mega Ground Slam. Hordes are 10 now, so the 40-zombie
  overlap concern is gone.
- README/WORKLOG updated: horde count and mix, move 3 section, stats table,
  special-moves table + priority, tip 30, tuning entries, roadmap.
  `ZombieWaveDefense.rbxlx` rebuilt.

**Verification**

- Server + client compile; analyzer clean except expected Roblox globals.
- Needs a Studio playtest: confirm 10 zombies appear per Horde Call; below
  25% HP the Mech starts a slow stomp march, each footstep shows an orange
  8-stud circle, left/right legs alternate, the footstep deals 15 damage
  only when you are inside the circle, and the stomps repeat every 10-14s.\n
## 2026-12-16 - Exclusive MECH CORE skin as the Zombie Mech kill reward (v29)

- Added a 9th gun skin `mech` / "MECH CORE" to `SKINS`: body color
  48,52,62 with CorrodedMetal (dark mech alloy) instead of Lava's bright
  neon; `glowColor` 255,78,36 makes all weapon glow parts a reactor
  red-orange; `labelColor` 255,122,66 for the HUD and floating text;
  `exclusive = true` keeps it out of the 500-coin SKIN SPIN. Updated
  `styleGunPart()` so `tone == "glow"` uses `skin.glowColor` when present
  (existing skins have no glowColor, so their weapons are unchanged).
- Reward: `onMechKilled()` now unlocks `State.ownedSkins[killer].mech`,
  auto-equips it (`State.skin[killer] = "mech"`), recolors the held gun
  immediately via `equipWeapon()` (now forward-declared beside the other
  early locals and assigned later), and floating-texts "MECH CORE
  UNLOCKED!" over the killer. First kill: "MECH CORE SKIN UNLOCKED AND
  EQUIPPED!"; repeat kills: "MECH CORE SKIN RE-EQUIPPED!". The server-wide
  announcement now reads "THE ZOMBIE MECH HAS BEEN DESTROYED - <killer>
  CLAIMED THE MECH CORE!" Killer still gets the normal 5,000 coins
  (10,000 Blood Moon). Reward is per-player (teammates need their own
  Mech kill), and no longer touches the destroyed Mech model.
- Persistence: ownedSkins + selected skin already save/load through the
  existing DataStore fields, so MECH CORE survives respawns/rejoins with
  no schema change. SKIN LOCKER cycles it once owned; SKIN SPIN filters
  `exclusive` skins and, when all 8 spin skins are owned, tells the player
  to defeat the Zombie Mech for MECH CORE.
- HUD skin label uses `labelColor` when present so MECH CORE shows in
  orange-red instead of the dark body color.
- README/WORKLOG updated (skin list, exclusivity, kill reward, coins
  table, saved progress, tip 27, tuning, roadmap). Place rebuilt.

**Verification**

- Server + client compile; analyzer clean apart from expected Roblox
  globals. Needs Studio playtest: kill the Mech, confirm the announcement
  names the killer, gun turns dark corroded with red-orange glow, HUD says
  SKIN: MECH CORE, the skin is not offered by the spin, it stays after
  respawn/rejoin, and a second Mech kill re-equips it.\n
## 2026-12-16 - Mech reward goes to the top-damage player (v30)

- The MECH CORE skin + 5,000-coin boss reward (10,000 in a Blood Moon)
  now go to the player who dealt the **most damage** to the Zombie Mech,
  not necessarily whoever landed the final hit.
- Tracking: `spawnZombieAt()` gives only the `mech` variant a
  `damageBy = {}` table. `damageZombie()` adds each credited player's
  real damage (capped at the HP left before the hit, so overkill past 0 HP
  is not counted). All existing damage paths already pass their owner as
  `player` (bullets/pellets/piercing, explosions, turret owner, wire
  owner), so no damage-source changes were needed.
- On the killing hit, `damageZombie()` picks the highest `damageBy` entry
  whose `Player.Parent` is still set (if the top contributor left the
  server, the highest remaining contributor wins; exact ties go to the
  final hitter; if nobody qualifies it falls back to the last hitter) and
  passes that player to `killZombie()`.
  That makes the normal boss coin payout, kill credit, `onMechKilled()`
  skin unlock/auto-equip, floating text, server announcement name and the
  private message all go to the same top-damage player.
- The private victory message now also shows `TOP DAMAGE: <n>` so the
  winner can see why they got the reward. Other zombies/bosses do not
  track `damageBy` and still credit the last hitter exactly as before.
- README/WORKLOG updated (defeat/reward bullets, MECH CORE exclusivity,
  coins table, tip 27, tuning). Place rebuilt.

**Verification**

- Server + client compile; analyzer clean apart from expected Roblox
  globals. Needs Studio playtest with 2 players: have player B chip the
  Mech and player A out-damage them but let B land the last hit; confirm
  A gets the coins, the skin, the HUD message (`TOP DAMAGE`) and the
  announcement name, while B gets nothing.\n
## 2026-12-16 - Assist payout: 1,000 coins for any damage to the Zombie Mech (v31)

- Added `MECH_ASSIST_COINS = 1000` in the ZOMBIE MECH block (first
  drafted as 500, user asked for 1,000 before commit).
- `onMechKilled()` now pays every **other** still-present player who dealt
  at least 1 point of real damage to the Mech (`mech.damageBy[contributor] > 0`,
  `contributor ~= killer`, `contributor.Parent` set): `+1,000 coins`,
  doubled to `+2,000` during a Blood Moon. Recipients get a coin popup
  over their character (if they have a root) and `showMessage`
  "ZOMBIE MECH ASSIST - +1,000 COINS" for 3s. They do not get kill credit
  and their skin is never touched, so MECH CORE remains top-damage only.
- The top-damage player (`killer` passed from `killZombie`) is excluded
  from the assist loop and keeps the bigger reward: 5,000 coins (10,000
  Blood Moon) + MECH CORE skin. A participant who owns MECH CORE from an
  earlier Mech kill only gets the 1,000 coins, no re-equip/notification
  about the skin. Departed contributors are skipped; dead-but-present
  contributors still get coins/message.
- README/WORKLOG updated (defeat/assist bullets, coins table, tip 27,
  tuning). Place rebuilt.

**Verification**

- Server + client compile; analyzer clean apart from expected Roblox
  globals. Needs Studio playtest with 3 players: top damage gets 5,000 +
  MECH CORE, the other two each get 1,000 with the assist message and no
  skin change; verify Blood Moon pays 2,000 to each helper and 10,000 to
  the top player.\n
## 2026-12-16 - Sound effects + 10 more guns (21 total) (v32)

### 10 new guns (WEAPONS + WEAPON_RANKS now 21 entries)

- `viper` VIPER SMG: 11 dmg, 0.064s, spread 0.03 (171.9 DPS); rank 3.
  Gun Shop, Police, supply drops.
- `carbine` ASSAULT CARBINE: 27 dmg, 0.115s, spread 0.018 (234.8 DPS);
  rank 7. Gun Shop, Police, supply drops.
- `autoshotgun` AUTO SHOTGUN: 7 pellets x 11, 0.40s, spread 0.115
  (192.5 DPS close); rank 8. Gun Shop, Police, supply drops.
- `crossbow` CROSSBOW: 230 dmg, 1.0s, pierce 3, range 380, green bolt;
  rank 11. Hunting Store, supply drops.
- `frostcannon` FROST CANNON: 5 pellets x 5, 0.055s, range 42, cyan
  spray, Ice body (454.5 DPS close); rank 10. Hardware Store, supply.
- `lmg` LMG: 22 dmg, 0.08s, spread 0.035, maxTracers 2, range 320
  (275 DPS); rank 13. Military Surplus, supply drops.
- `tesla` TESLA RIFLE: 64 dmg, 0.28s, pierce 5, range 360, electric
  cyan; rank 15. Black Market, supply drops.
- `plasma` PLASMA RIFLE: 90 dmg, 0.22s, pierce 3, range 420, violet
  beam (409 DPS); rank 17. Military Checkpoint, supply drops.
- `rocketpod` ROCKET POD: rocket, 0.8s, blastRadius 9, blastDamage 115,
  projectileSpeed 150; rank 20. Military Checkpoint, supply drops.
- `doomsday` DOOMSDAY LAUNCHER: rocket, 2.1s, blastRadius 22,
  blastDamage 320, speed 110, size 0.72; rank 21. Black Market, rare
  supply drop (1 of 33 entries).
- Each new gun has a 11-15 part model built from existing `parts` tones
  (body/accent/grip/glow/dark) and cylinders, so existing skin tinting,
  gun racks, floor pickups, HUD names, auto-equip, Q cycle and supply
  drops all work unchanged. Existing 11 guns' rank numbers shifted up by
  the new inserts (final order in `WEAPON_RANKS` 1..21).
- Placement edits: fixed Gun Shop now 8 racks (added viper, carbine,
  autoshotgun); Hardware Store gets a Frost Cannon rack; Police 4 racks
  {smg, rifle, carbine, autoshotgun}; Hunting 4 racks {rifle, sniper,
  shotgun, crossbow}; Surplus 4 racks {lmg, minigun, grenadelauncher,
  shotgun}; Black Market 3 racks {railgun, tesla, doomsday}; Checkpoint
  adds plasma (30,294) and rocketpod (50,294) next to the RPG; Supply
  drops list 33 entries covering all 20 non-pistol guns.

### Sound effects (new `SFX` block, 1 local table)

- `SFX` is declared once early (before `getStats`) with 26 public Roblox
  audio IDs (all checked public via the economy details API):
  guns - pistol 1583819337, revolver 846233576, smg/mp5 110566678057336,
  rifle/scar 799958673, carbine/g36c 4759267374, lmg/ak 1112730119,
  shotgun/scatter 148358346, autoshotgun 134188543, sniper/rifle sfx
  76727380063178, flame torch whoosh 83533788421264, frost ice breath
  103071991415279; energy - laser 4400449399, twins laser/tesla
  128458446710828, raygun/railgun 131340586597360; rocket launch
  12222132; explosions 134201956270955 (normal), 140615626179933
  (grenade), 138533090376585 (big); slam 91288569991875; boss roars
  80990251150303 (normal) and 79342306473387 (big); zombie growls
  186661028 + 131060145; coin 131471086248162; level-up 2686079706.
- `playAt()` creates a temporary anchored SoundAnchor Part at the
  position, 3D Sound (InverseTapered, RollOffMinDistance 10,
  RollOffMaxDistance per sound), plays, cleans up on Ended or a fallback
  delay. `GUN_SOUNDS` gives each of the 21 gun ids volume, pitch,
  minInterval throttle, maxDist and lifetime. `SFX.lastGun` is per
  player and cleared via `SFX.forget(player)` in PlayerRemoving.
- Hooks: `shoot()` -> SFX.gun(player, weapon); `explode()` ->
  SFX.explosion(position, radius) (>=20 big, >=12 normal, else grenade);
  `slamShockwave()` -> SFX.slam (used by all boss slams, the Mech horde
  burst and every Crushing Stomp footstep); `spawnBoss()` -> boss roar
  (big for Colossus); `startBunkerEncounter()` -> Doctor roar;
  `spawnMechBoss()` -> big roar + music; `startMechHorde()` and
  `startMechPoison()` -> roars; poison windup->fire -> SFX.poisonFire;
  turret fire -> SFX.turret; cash stash, supply coin, Mech assist ->
  SFX.coin; supply gun reward, skin spin, permanent upgrades, every pad
  purchase/upgrade, first MECH CORE unlock -> SFX.levelUp; gun rack
  pickups -> soft coin. New ambient growl task picks a random non-boss
  zombie within 55 studs of any player every 2-5s and plays a random
  pitched growl (volume 0.42, max 85 studs).
- README/WORKLOG updated: 21-gun table/ranks, shop tables, supply drop
  pool, tips 31-32, SFX tuning notes, roadmap. Place rebuilt.

**Verification**

- Server + client compile cleanly; analyzer clean apart from expected
  Roblox globals/shadows/types. All 26 audio IDs confirmed public via
  Roblox's economy details endpoint. Place rebuilt and XML validated.
- Needs Studio playtest: check each new gun renders and fires, sounds
  play at reasonable volume/overlap (especially Flamethrower, Frost
  Cannon and Minigun throttles), all 21 guns appear in racks/supply
  drops, auto-equip rank order feels right, ambient growls are not too
  frequent, and Doomsday Launcher's 22-stud blast is strong but fun.

## 2026-12-17 — Saved guns + boss kills, two new mutants, two landmarks, mobile buttons (v33)

### Saved progress (backwards compatible with old saves)

- `savePlayer()` now also stores `loadout` (copy of the carried gun ids),
  `weapon` (selected gun id) and `bossKills` (per-variant counts for
  boss1, boss2, boss3, doctor and mech).
- `loadPlayer()` validates saved guns against `WEAPON_BY_ID`, removes
  duplicates, trims the list to `State.maxSlots` by dropping the lowest
  `WEAPON_RANKS` entries (falls back to `{"pistol"}`), and restores the
  selected gun (saved choice if still owned, else best carried). Boss
  kills are validated against `BOSS_INFO` and clamped. Saves without the
  new keys load exactly as before.
- `killZombie()` bumps `State.bossKills[player][variant]` for the
  credited player (top-damage player for the Mech, the killer for every
  other boss) and saves that player right away. `State.bossKills` is
  cleared in `PlayerRemoving`.
- `savePlayer` was forward-declared with the other forward locals so
  `killZombie()` can call it; the old `local savePlayer` line near the
  team code was removed.

### BOSS KILLS leaderboard

- Leaderboard frame now holds three panels (MOST COINS, LONGEST
  SURVIVAL, **BOSS KILLS**). `updateLeaderboards()` totals each player's
  saved boss kills, sorts the third board by kills (ties: coins) and
  writes `hud.bossBoard`.

### New mutants

- CONFIG: `juggernautHP=520` (+0..40), speed 4.4, damage 28, coins 85,
  `juggernautArmor=0.55`, `juggernautStructureDamage=14`;
  `hiveMotherHP=420` (+0..30), speed 5.2, damage 20, coins 90,
  `hiveMotherSummonCooldown=9`, `hiveMotherBroodCount=2`,
  `hiveMotherBroodCap=4`.
- `buildZombieModel()`: new `juggernaut` (grey slate brute in bolted
  plate, orange glow strips, spiked pauldrons, helmet; pivot 2.9
  ambient / 3.2 interior, animScale 0.62) and `hivemother` (cloth torso,
  glowing green sacs, glowing mouth and lime eyes; pivot 2.8 / 3.1,
  animScale 0.8). `ZOMBIE_MODEL_NAMES`: ArmoredJuggernaut, HiveMother.
- `spawnZombieAt()`: stats branches; `armor` for Juggernauts; `brood`
  table and `nextSummon = 0` for Hive Mothers; Juggernaut structure
  damage 14 vs walls and wire.
- `damageZombie()`: multiplies incoming damage by `zombie.armor` and
  shows a throttled (1.2s) blue `ARMOR` floating text.
- Heartbeat zombie loop: a Hive Mother within 50 studs of a target
  births 2 brood zombies (alternating crawler / runner) every 9s up to
  4 alive (`popEffect` + growl, positions clamped to interior bounds or
  kept outside walls, respects the 350 horde safety limit).
- `killZombie()`: a Hive Mother always bursts into 2 crawlers on death
  and is excluded from the 10% random crawler roll.
- Spawn mix (`randomCommonVariant`): day 4% Juggernaut / 4% Hive Mother,
  night 6% / 5%, Blood Moon 7% / 6% (other odds rebalanced to fit:
  normal 60 / 47 / 37%). Hospital streets: within the 60% mutant-zone
  roll, 12% Juggernaut and 10% Hive Mother.

### New landmarks (local helpers inside `buildWorld()`)

- `placeSchool(-245, 240)`: INFECTED HIGH SCHOOL — 46×28×11 brick
  building, blue awning, population 16; two 18-stud cafeteria tables
  with 3 burgers, 3 sodas and 2 canned food; nurse's table with 2
  medkits; principal's table with a 95-coin stash + flashlight; 2 lamps.
- `placePoliceHQ(245, -235)`: POLICE HQ — 44×28×11 blue-brick building,
  dark blue awning, population 14; four free gun racks (Viper SMG,
  Assault Carbine, Auto Shotgun, LMG); front desk with a 130-coin stash
  + 2 medkits; side table with a flashlight; 2 lamps.
- Both are defined inside `buildWorld()` rather than at top level: the
  main chunk had hit Luau's 200-local register limit. They are built
  before the random-town section, so they automatically join `blockers`
  (random buildings and nature avoid them).
- Gate map sign now reads: "SCHOOL NORTH-WEST - POLICE HQ + HOSPITAL
  SOUTH - CHECKPOINT NORTH".

### Mobile touch controls (`Client.client.luau`)

- Detects touch devices (`TouchEnabled and not KeyboardEnabled`).
- Builds `PlayerGui.MobileControls` (ScreenGui, IgnoreGuiInset,
  DisplayOrder 20): round red **FIRE** button (132×132, bottom-right)
  and blue **SWAP** button (92×92, above it). Holding FIRE shoots with
  a pressed highlight; tapping SWAP fires the `SwapGun` remote. The HUD
  hint changes to "HOLD FIRE TO SHOOT - TAP SWAP TO CHANGE GUN".
- On touch devices the old tap-anywhere-to-fire service handler is
  disabled so camera drags no longer shoot; mouse + keyboard keep the
  old behaviour and Q still works everywhere.

**Verification**

- Server + client compile cleanly with `luau-compile`; place rebuilt
  (410.3 KB) and XML validated by the build script.
- Not playtested in Studio. Worth checking: saved loadout restores after
  rejoin, boss kills increment and show on the board, Juggernaut armor
  and HP feel, Hive Mother brood spacing in small interiors, School and
  Police HQ horde size + loot placement, and mobile button placement
  around Roblox's own jump button.

**Next**

- Playtest the new landmarks for horde size and loot balance.
- Sewers, ambient music packs and any balance tweaks from playtesting.

## 2026-12-17 — Run resume, death resets to pistol, timer bar, TIME SURVIVED board (v34)

Changed the run rules to match how the game should feel: leaving is safe,
dying is not.

### Dying ends the run (pistol only)

- `onCharacterAdded()`'s `humanoid.Died` handler now resets
  `State.loadout[player] = { "pistol" }` and `State.weapon[player] =
  "pistol"`, then saves immediately. Returning from the lobby starts a
  new run with only the pistol; coins, skins, boss kills and permanent
  upgrades are untouched.
- `returnToTown()` re-equips `State.weapon[player] or "pistol"` after
  healing so the new run always holds the pistol.

### Leave-and-rejoin resumes the exact run

- New `State.resume = {}` table holds a pending resume per player.
- `savePlayer()` captures `resume = { x, y, z, hp, maxHp, survived }`
  from the live character only when the player is alive in town/bunker
  (not in the lobby, not dead). Captured on every 60s autosave, on
  leaving, on boss kills, and cleared on death (dead character -> no
  resume, loadout pistol saved).
- `loadPlayer()` validates the saved resume (bounds, hp > 0, maxHp >=
  100) and stores it in `State.resume[player]`.
- `State.applyResume(player)` (a table function, not a top-level local,
  to stay under Luau's 200-local main-chunk limit) teleports the
  character back to the saved position, sets MaxHealth and the exact
  saved HP, rewinds `State.survivalStart[player]` so TIME SURVIVED
  continues from where it stopped, gives a 1.5s ForceField and shows
  "RUN RESUMED - m:ss SURVIVED". It is called from `onCharacterAdded()`
  and from `loadPlayer()` (idempotent: consumes the pending resume once;
  skipped/dropped for lobby respawns).
- `State.resume[player]` is cleaned up in `PlayerRemoving`.

### Top-middle TIME SURVIVED timer bar

- `makeHUD()` adds `SurvivalTimerBar` (AnchorPoint 0.5,0; position
  0.5,0.152; size 0.34 x 0.036) above the existing Mech bar (moved from
  0.158 to 0.2): dark rounded pill, gold stroke, gold `Fill` frame, and
  centred `TIME SURVIVED  m:ss` label (UITextSizeConstraint max 16).
- `updateHUD()` hides the bar in the lobby, otherwise shows it, sweeps
  the fill once per minute (`(seconds % 60) / 60`) and sets the label.
  The info line under the day/night timer is now just `ZOMBIES: N`.

### TIME SURVIVED leaderboard (4th board)

- Leaderboard frame grew to 0.66 height with four panels (height
  0.238, tops 0 / 0.254 / 0.508 / 0.762): MOST COINS, LONGEST SURVIVAL,
  **TIME SURVIVED** (sky-blue header, current live streak per player),
  BOSS KILLS.
- `updateLeaderboards()` adds a `survived` value per entry, sorts a new
  `survivedSorted` list (ties: coins), renders `m:ss` lines, and writes
  `hud.survivedBoard`.

### Docs

- README updated: intro, lobby death rule, gun slots, HUD timer line,
  Saved progress rewrite (live-run resume + dying ends the run), four
  leaderboards, tips 20 and 37-38, tuning save bullet, roadmap, known
  limits (server-random layout note).

**Verification**

- Server + client compile cleanly with `luau-compile`; place rebuilt
  (416.3 KB) and XML validated by the build script.
- Not playtested in Studio. Worth checking: die -> lobby -> RETURN TO
  TOWN shows only the pistol; leave alive -> rejoin -> same spot, same
  HP and timer continuing; leaving in the lobby/dead does not resume;
  timer bar position (and its spacing above the Mech bar when the
  Zombie Mech spawns); four leaderboard panels fit on small screens.

**Next**

- Playtest the death/resume flow end to end.
- Sewers, ambient music packs and balance tweaks from playtesting.

## 2026-12-17 — Polish pass: sprint, PERMANENT DAMAGE, special enemy bars, red crosshair, how-to-play board (v35)

### Sprint (Shift / mobile RUN button)

- `CONFIG.sprintMultiplier = 1.35`; `State.sprinting = {}` tracks who is
  holding sprint. `applyPermanentStats()` now computes `baseSpeed = 16 +
  permSpeed*2` and multiplies it by 1.35 while `State.sprinting[player]`
  is set, so sprint survives respawns and stacks with permanent speed.
- New `Sprint` RemoteEvent (created inside `task.spawn(function(ev) ...
  end, Instance.new("RemoteEvent"))` so it adds no top-level locals to the
  main chunk): the server validates a boolean, stores the flag, and sets
  `humanoid.WalkSpeed` to sprint/base immediately when alive.
- `State.sprinting[player]` is cleared in the Died handler and in
  PlayerRemoving.
- Client: `Shift` (LeftShift / RightShift) InputBegan/InputEnded sends
  `Sprint` true/false; touch devices get a green **RUN** button
  (96x96, left of FIRE) that does the same while held.
- HUD hint line changed to "SHIFT SPRINT  -  Q SWAP GUN  -  HOLD CLICK TO
  FIRE"; the mobile hint reads "HOLD FIRE TO SHOOT  -  TAP SWAP  -  HOLD
  RUN TO SPRINT".

### PERMANENT DAMAGE lobby upgrade

- CONFIG: `permDamageCost = 700`, `permDamagePerLevel = 0.10` (10% per
  level), `maxPermDamage = 5` (+50% at max).
- `State.permDamage = {}`; `shoot()` adds `(State.permDamage[player] or
  0) * CONFIG.permDamagePerLevel` to the damage multiplier, so rockets
  and explosions inherit the bonus too.
- `buyPermDamage` is a local function inside `buildLobby()` (not a new
  top-level local), with a new red pad at (x+24, y+0.3, z+26) — the
  front-right corner beside RETURN TO TOWN.
- Saved in `savePlayer()` as `permDamage`, restored and clamped in
  `loadPlayer()`, cleaned up in `PlayerRemoving`.

### Special enemy health bars

- `spawnZombieAt()` now tags every zombie model with
  `SetAttribute("Zombie", true)` (used by the client crosshair) and builds
  a 136x34 `SpecialHealthBar` BillboardGui on the torsos of Juggernauts
  (blue bar, "ARMORED JUGGERNAUT", offset 3.75 studs) and Hive Mothers
  (green bar, "HIVE MOTHER", offset 3.25), AlwaysOnTop, MaxDistance 80.
- `damageZombie()` updates `zombie.specialFill.Size` from hp/maxHP.

### Red target crosshair (client)

- New RenderStepped loop raycasts from the screen centre and checks the
  hit part's model for the `Zombie` attribute; the HUD `Crosshair` dot
  turns red (255, 84, 64) and grows from 5x5 to 7x7 while over a zombie.

### Fort how-to-play notice board

- Two wooden posts at (12, 2.5, -76) and (28, 2.5, -76) plus a `makeSign`
  board at (20, 5.6, -76): "HOW TO PLAY / LOOT GUNS IN TOWN - Q SWAPS -
  SHIFT SPRINTS / DIE = NEW RUN WITH ONLY THE PISTOL / LEAVE ALIVE = YOUR
  RUN RESUMES WHEN YOU REJOIN".

### Docs

- README: intro, new "Controls at a glance" table, permanent upgrades
  table (PERMANENT DAMAGE row + note), Juggernaut/Hive Mother bar notes,
  saved-progress bullet, tips 36 and 39-41, tuning bullets (CONFIG +
  polish hooks), project layout, roadmap, known limits.

**Verification**

- Server + client compile cleanly with `luau-compile`; place rebuilt
  (423.5 KB) and XML validated by the build script.
- Not playtested in Studio. Worth checking: Shift sprint on PC and RUN on
  touch (and that dying resets speed), PERMANENT DAMAGE pad position and
  cost, special health bars above Juggernaut/Hive Mother heads, red
  crosshair over zombies vs scenery, notice board posts not blocking the
  path to the pads.

**Next**

- Playtest the polish pass and the earlier run rules, then set up Robux
  purchases (Developer Products + Game Passes) once the place is published.

## 2026-12-17 — ADS aiming, XP/levels + milestone skins, daily rewards, kill-streak bonuses, daily bounties (v36)

### Aim down sights (right click / mobile AIM)

- CONFIG: `aimSpeedMultiplier = 0.55`, `aimSpreadMultiplier = 0.45`.
- `State.aiming = {}`; new `Aim` RemoteEvent (inside `task.spawn` so no
  top-level locals) stores the flag and calls `State.updateSpeed(player)`.
- `State.updateSpeed(player)` centralises walk speed: base
  `16 + permSpeed*2`, ×0.55 while aiming (wins over sprint), ×1.35 while
  sprinting. Called from the Sprint/Aim remotes and `applyPermanentStats()`.
- `shoot()`: `local spread = weapon.spread`; ×0.45 while aiming.
- `equipWeapon()` writes `player:SetAttribute("EquippedWeapon", weapon.id)`
  so the client can pick the right zoom per gun.
- Died handler clears `State.aiming`; PlayerRemoving cleans it up.
- Client: Right mouse (`MouseButton2`) InputBegan/InputEnded sends `Aim`
  (ignored in the third-person lobby); CharacterAdded resets aim + sprint.
  New `AimReticle` ScreenGui (4 white bars + red dot around centre, shown
  only while aiming, hidden in lobby); `updateAimCamera()` lerps
  `Camera.FieldOfView` from 70 toward per-gun `AIM_FOV` (sniper 26,
  railgun 30, crossbow 34, rifle 40, carbine/plasma 42, lmg/magnum/tesla 44,
  rocket launchers 42-46, pistol/smg 52, etc.); the HUD crosshair dot is
  hidden while the scope reticle is up. Touch devices get a new amber
  **AIM** hold button (84x84) above RUN; touch hint now
  "HOLD FIRE - TAP SWAP - HOLD RUN - HOLD AIM". Server hint:
  "SHIFT SPRINT - RIGHT CLICK AIM - Q SWAP GUN - HOLD CLICK TO FIRE".

### XP, levels and milestone skins (saved)

- CONFIG: `xpLevelBase = 80`, `xpLevelStep = 40`; need(level) =
  `80 + (level-1)*40`. State: `level`, `xp`.
- `State.addXP(player, amount)` adds XP, loops level-ups, pays
  `60 + 20 * newLevel` coins per level, notifies `LEVEL n! +X COINS`, plays
  `SFX.atPlayer(..., "levelUp")`, and at every 5th level calls
  `State.grantMilestoneSkin(player)`.
- `State.grantMilestoneSkin(player)` unlocks + equips a random unowned
  non-exclusive spin skin (or +300 coins if all 8 are owned).
- `killZombie()` pays XP per kill: `max(4, floor(coinValue * 0.6))` —
  regular 6, brute 18, sprinter 7, stalker 13, juggernaut 51, hive mother
  54, bosses 300-3,000.
- Saved as `level`, `xp` in `savePlayer()`; restored + clamped in
  `loadPlayer()`; defaults level 1 / xp 0 in `setupPlayer()`; cleaned up in
  PlayerRemoving. `updateHUD()` Info line now reads
  `ZOMBIES: n - LEVEL x - XP a/b`.

### Daily login reward (saved)

- CONFIG: `dailyRewards = {100, 150, 200, 300, 400, 500, 750}`.
- State: `dailyDay`, `dailyStreak`. `State.claimDaily(player)` runs at the
  end of `loadPlayer()`: skips if already claimed today
  (`floor(os.time()/86400)`), increments the streak when yesterday was
  claimed or resets to 1, pays the table value (capped at 750), shows
  `DAILY REWARD - DAY n STREAK: +X COINS`, plays a coin sound and saves.
- Saved as `dailyDay`, `dailyStreak`; restored in loadPlayer; cleaned up.

### Kill-streak bonuses (per life)

- CONFIG: `streakBonuses` = 10 kills → +50 (`KILLING SPREE`), 25 → +120
  (`RAMPAGE`), 50 → +250 (`UNSTOPPABLE`), 100 → +500 (`LEGENDARY`).
- State: `lifeKills`, `streakTier`. `killZombie()` counts kills and pays
  the next tier's bonus once each life with a toast + level-up sound.
  Died handler clears both fields so every new life starts at zero.

### Daily bounties (saved) + gold DAILY BOUNTIES pad

- CONFIG: `bountyKills=40` (+300 coins/+80 XP), `bountySpecials=4`
  (+400/+100), `bountySurvive=240` (+350/+90),
  `bountySpecialVariants` = brute, juggernaut, hivemother, boss1, boss2,
  boss3, doctor, mech.
- State: `bountyDay`, `bountyKillCount`, `bountySpecialCount`,
  `bountyBestRun`, `bountyClaimMask` (bitmask 1 kills / 2 specials /
  4 survive). `State.bountyReset` resets everything when the UTC day
  changes. `State.noteSurvival` tracks the best run of the day and toasts
  when 4:00 is crossed (called every second from `updateLeaderboards()`
  and from the Died handler). `killZombie()` bumps kills/specials and
  toasts when each target is reached.
- `State.claimBounties(player)` is the click handler for a new gold pad at
  (-20, 0.3, -76) ("DAILY BOUNTIES / CLICK TO CLAIM / 3 daily bounties -
  resets daily", created with
  `task.spawn(function(pad) ... end, makePad(...))` so no main-chunk local
  is added). It pays every finished, unclaimed bounty in one toast
  (+ coins + XP), saves, or prints current progress
  `BOUNTIES: KILLS a/40 - SPECIALS b/4 - SURVIVE m:ss/4:00`.
- Saved as `bountyDay`, `bountyKills`, `bountySpecials`, `bountyBest`,
  `bountyClaimed`; restored in loadPlayer; cleaned up in PlayerRemoving.

### Docs

- README: intro, Controls table (+Aim row + ADS / crosshair / sprint
  bullets), new "Levels, daily rewards, kill streaks and bounties" section
  with the bounty table, saved-progress bullets, tips 42-46, tuning
  (CONFIG + save fields + polish hooks + retention systems), project
  layout, roadmap, known limits.

**Verification**

- Server + client compile cleanly with `luau-compile`; place rebuilt
  (438.8 KB) and XML validated by the build script.
- Not playtested in Studio. Worth checking: right-click ADS zoom per gun
  (sniper 26° vs pistol 52°), scope reticle on/off and crosshair restore,
  mobile AIM button placement, aim walk speed vs sprint, level-up coins /
  HUD LEVEL line / level-5 milestone skin, daily reward message on first
  join (and none on a second join same day), kill-streak toasts on a 10+
  kill run, bounty progress toast + pad placement near the notice board.

**Next**

- Playtest ADS and the retention systems end to end.
- Then Robux purchases (Developer Products + Game Passes) once the place
  is published, plus sewers / ambient music if wanted.

## 2026-12-17 — Permanent lobby upgrades now start around 200 coins and get pricier each level (v36b)

- Checked the code: all four lobby pads charged a flat price every time
  (Speed 500, Health 500, Slots 1500, Damage 700). Replaced those flat
  costs with per-level price tables in CONFIG:
  - `permSpeedCosts = { 200, 350, 550, 800, 1100 }`
  - `permHealthCosts = { 200, 350, 550, 800, 1100 }`
  - `permSlotCosts = { 300, 750, 1500 }`
  - `permDamageCosts = { 200, 350, 550, 800, 1100 }`
  (the old `PERM_SPEED_COST` / `PERM_HEALTH_COST` / `PERM_SLOT_COST`
  top-level locals and `CONFIG.permDamageCost` were removed).
- `buyPermSpeed`, `buyPermHealth`, `buyPermSlots` and `buyPermDamage`
  (inside `buildLobby`) now look up `CONFIG.*Costs[level + 1]`, charge
  that amount through `tryCharge` (which still shows `NEED x COINS` when
  short), and the toast tells the player the next price
  (`... - NEXT 350 COINS`) or `... MAXED!` on the final level.
- `buyPermSpeed` now calls `State.updateSpeed(player)` instead of writing a
  flat `16 + level*2` WalkSpeed, so buying speed mid-sprint or mid-aim
  keeps the sprint/aim multipliers correct.
- Lobby pad billboards now read `200+ COINS` (slots `300+ COINS`) with
  "costs rise" in the blurb; the starting 200 coins + 100-coin Day-1 daily
  reward means a new player can afford a first upgrade right away.
- README updated: lobby upgrade table with price ladders + note, tip 14,
  CONFIG tuning line.

**Verification**

- Server compiles cleanly with `luau-compile`; place rebuilt (439.9 KB)
  and XML validated by the build script.
- Not playtested in Studio. Worth checking: first click on each lobby pad
  costs 200 (slots 300), the next-level toast shows the next price, being
  short shows `NEED x COINS`, and Speed still works while sprinting/aiming.

## 2026-12-17 — Overcast grey wasteland day sky, no sun (v37)

The default (day) sky was the stock bright-blue sunny Roblox sky (Brightness 3,
fog 200-1000, blue Atmosphere, sun + moon + stars visible). Reworked the day
lighting into an abandoned grey wasteland:

- `buildWorld()` lighting setup: `ClockTime = 13`, `Brightness = 1.6`,
  `Ambient = (100,102,104)`, `OutdoorAmbient = (124,126,128)`,
  `FogColor = (150,152,150)`, `FogStart = 70`, `FogEnd = 560`.
- New `WastelandSky` Sky under Lighting (in a pcall):
  `CelestialBodiesShown = false`, `StarCount = 0` — hides the sun, moon and
  stars so there is no visible sun disc at all.
- New `WastelandClouds` Clouds under `workspace.Terrain` (in a pcall, stored
  as `State.clouds`): `Cover = 1`, `Density = 0.95`,
  `Color = (104,108,112)`, `Speed = 2`, `Enabled = true` — a full grey
  overcast cloud deck.
- Atmosphere init: `Density = 0.5`, `Offset = 0.2`,
  `Color = (126,130,130)`, `Decay = (62,66,66)`, `Glare = 0.05`,
  `Haze = 2.8`.
- ColorCorrection init: `TintColor = (236,236,236)`, `Saturation = -0.22`,
  `Contrast = 0.04` (desaturated, slightly moody grey day).
- `DAY_LIGHTING` table updated to the same values so the day/night cycle
  tweens to them and keeps them.
- `MECH_FOG_BY_PHASE.day.FogColor` changed to `(136,140,140)` to match the
  grey day.
- `tweenLighting()`:
  - Atmosphere: day Density 0.5 / Haze 2.8 / Glare 0.05 / Color (126,130,130) /
    Decay (62,66,66); night + blood keep their dark / red values; mech fog
    still bumps Density to 0.58 and Haze to 3.4.
  - Clouds: tween `Color`/`Cover`/`Density` — day (104,108,112), night
    (12,14,20) near-black, Blood Moon (72,20,22) dark red.
  - ColorCorrection: day Tint (236,236,236) / Saturation -0.22 / Contrast
    0.04; night white / 0 / 0; Blood Moon unchanged (red tint 255,118,108,
    Sat 0.18, Contrast 0.1).
- Night and Blood Moon day/night lengths, fog distances and lighting stay as
  before — only the sky/clouds/atmosphere colours are tweened between phases.
- README updated: Day/night cycle bullets (day description, Blood Moon cloud
  deck), tuning bullet for DAY_LIGHTING / WastelandSky / WastelandClouds,
  intro line.

**Verification**

- Server compiles cleanly with `luau-compile`; place rebuilt (441.0 KB) and
  XML validated by the build script.
- Not playtested in Studio. Worth checking: day sky is fully cloudy grey with
  no visible sun/moon/stars, scene looks dim/desaturated with dusty grey fog
  at ~560 studs, night turns the clouds near-black (still dark), Blood Moon
  turns clouds dark red, and the lobby still looks fine under the grey sky.

**Next**

- Playtest the new sky and tune Brightness / fog distance if it feels too dark
  or too bright.

## 2026-12-18 - Compact town, real doors, physical leaderboard, no floating building names (v38)

Playtest feedback: building-name text flooded the arena, the screen leaderboard
covered half the screen, players and zombies could not get through doorways,
and the 1000 x 1000 map was too spread out.

- `MAP = { minX = -215, maxX = 215, minZ = -300, maxZ = 170 }` (430 x 470):
  ground, forest walls, roads, dirt paths, streetlights, cars, nature (16
  trees, 9 bushes, 7 rocks), pond (-166, -213, 54 x 34) and all landmarks
  rebuilt around the fort and hospital. Day haze raised to FogStart 110 /
  FogEnd 720 (Atmosphere Density 0.42, Haze 2.2) so the whole town is visible.
- Landmark moves: diner (88, 12), House A (-88, 10), House B (-92, 96),
  House C (88, 140), Gun Shop (92, 96), Gas Station (-70, 140, forecourt at
  z 117), Church (-150, -165, now doorNorth, altar/steeple moved to south
  end, graveyard to its west), Warehouse (165, 138), Checkpoint (36, 138),
  School (-178, 140), Police HQ (150, -160, doorNorth + north awning, desks
  moved to south wall). Hospital/bunker/Doctor stay at (0, -260).
- Random town: 15 buildings now fill 15 of 16 fixed non-overlapping lots
  (`TOWN_LOTS`); biggest footprints pick first so the mansion, farmhouse,
  police station and surplus always fit; layout verified offline for zero
  overlap/out-of-bounds and 5000/5000 successful placements.
- Fort: front wall split into two pieces with an open 16-stud gate; sign
  posts/FORT ZOMBIE sign raised; added `buildLeaderboardBoard()` - a wooden
  16 x 10 stud board with posts and a SurfaceGui (2 x 2 panels: MOST COINS,
  LONGEST SURVIVAL, TIME SURVIVED, BOSS KILLS) at (36, -86). Removed the
  four-panel leaderboard from the HUD; `updateLeaderboards()` writes to
  `State.leaderboard`.
- Signs: `makeSign()` now only draws floating text when passed `withText =
  true` (FORT ZOMBIE, HOW TO PLAY, TOWN MAP, lobby sign). All building name
  boards remain as plain wooden boards with no floating text.
- Doors: `buildBuilding()` door opening 5 x 4.2 -> 7 x 7 studs (avatars are
  about 5.3 tall, so the wall above the old 4.2-stud doorway blocked the
  player's head); porch lamp raised; cabin height 7 -> 9 and blackmarket
  7 -> 8 (lintel wall), trailer 6 -> 8; building records carry
  `doorX` / `doorZ` / `doorOut`.
- Zombies: ambient zombies no longer ignore players inside buildings (except
  bosses and spitters) and no longer refuse to enter building rectangles.
  Heartbeat movement now routes through doorways: enter mode (approach the
  door from outside, step through the corridor), exit mode (interior zombies
  walk out to chase), inside mode (clamp to the room, smooth doorway
  crossing). Attacking requires attacker and target in the same space. Bunker
  movement is unchanged.
- Outdoor navigation: `State.routeGoal()` / `State.segmentHitsBox()` (added
  next to `State.buildingAt`) send a zombie around any building that blocks
  the straight line to its goal, corner by corner (cached `routeX/routeZ` for
  2.5s so it does not dither at corners). Simulated in Python: enter/exit
  through south and north doors and walking around buildings all converge.
- Map-dependent code updated: isOutdoorClear/randomOutdoorPoint ranges, mech
  horde + poison placement bounds, boss charge bounds, resume position
  validation, interiorActivateRange 80 / interiorDespawnRange 120, mutant
  ambient bias radius 85, supply drop player clearance 26.
- Luau register limit: kept new top-level locals to a minimum (TOWN_LOTS and
  buildLeaderboardBoard nested inside buildWorld, buildingAt stored as
  State.buildingAt, aliased inside the Heartbeat callback).

**Verification**

- Server and client compile cleanly with `luau-compile`; `luau-analyze` shows
  no accidental globals (only Roblox built-ins).
- Offline layout check: 0 lot/blocker overlaps, 0 out-of-bounds lots, 0
  placement failures in 5000 shuffled trials.
- Place rebuilt: ZombieWaveDefense.rbxlx (450.4 KB).
- Not playtested in Studio. Worth checking: walk through every doorway and
  the fort gate, open a shop and let zombies follow you in, read the physical
  leaderboard at the fort, and check landmark spacing/visibility.

**Next**

- Playtest v38 in Studio and report anything that feels off (door widths,
  zombie flow through doors, lot density, fog clarity).

## 2026-12-18 - Classic smooth green zombies, Nightstalker fully black (v39)

Feedback: zombie models looked too pixelated and colourful. Wanted a smooth
regular zombie with only green skin and torn clothes for every normal zombie
(3-legged runner, 4-armed brute, crawlers with crawler animation + low HP, the
tank) and a fully black Nightstalker; reference: classic "survive zombie arena"
zombie skin.

- `buildZombieModel()` rewritten for the common variants (`brute`, `runner`,
  `crawler`, `sprinter`, `spitter`, `bloater`, `stalker`, `juggernaut`,
  `hivemother` and the `normal` else branch):
  - Single palette: smooth green skin (`Z_SKIN` 104/164/88 plus two darker
    greens), torn grey-blue shirt (`Z_SHIRT` 98/104/114), dark torn trousers
    (`Z_PANTS` 58/60/70), dark shoes, dark eyes/mouth. All parts use
    `Enum.Material.SmoothPlastic` (no Sand/Slate/Fabric/Neon noise).
  - Sleek torn-cloth detailing only: short ragged sleeves, skin "rips" on the
    shirt front/back, ragged hem tatters, a knee rip, plain shoes, simple
    dark eyes + mouth line. Removed all armour plates, glowing sacs, neon
    eyes, bone spikes/claws, hoods/capes, belts/buckles, ribs, fangs, etc.
  - Shapes kept so animation/baseY still fit: brute keeps 4 arms (ArmL/R +
    ArmL2/R2), runner keeps 3 legs (LegL/R + LegBack), crawler keeps the
    horizontal rig + crawler animation and 20 HP, sprinter stays lanky,
    spitter stays bulky, bloater has a big green belly + open torn shirt
    panels, juggernaut stays huge (no armour), hivemother keeps her size with
    dark-green smooth brood sacs instead of glowing ones.
  - `eye()` helper gained an optional `material` parameter (defaults to Neon
    so boss eyes stay glowing); simplified zombies pass SmoothPlastic.
- Nightstalker (`stalker`): normal zombie proportions with every part black
  (skin 26/26/28, clothes 12/12/14, eyes/mouth near-black) — no glow, no
  hood/cape/claws.
- Unchanged: bosses (boss1 Abomination, boss2 Sprint Reaper, boss3 Mutant
  Colossus), The Doctor and the Zombie Mech keep their special models.
- README appearance bullets/table updated (Zombie look, Mutant table,
  Bloater, Stalker, Armored Juggernaut, Hive Mother).

**Verification**

- Server compiles cleanly with `luau-compile`; place rebuilt
  (`ZombieWaveDefense.rbxlx`, 440.1 KB).
- Not playtested in Studio. Worth checking: all common zombies look smooth
  green with torn clothes, brute has 4 arms, runner 3 legs, crawler crawls,
  tank is huge, Nightstalker is fully black, bosses unchanged.

**Next**

- Playtest v39 in Studio; tweak greens/clothes shades or add torn-cloth
  details if anything looks off.

## 2026-12-18 - Zombie colour pass: yellow runner, red regular-sized sprinter (v40)

Feedback: brute, runner, crawler and tank must not be black; crawler green like
the regular zombie, 3-legged runner yellow, 4-arm brute green with 4 arms, only
the Nightstalker black; sprinter the same size as the regular zombie but red.

- Added skin palettes in `buildZombieModel()`: `Y_SKIN` / `Y_SKIN_DARK` (yellow
  232/200/66 + 188/156/48) and `R_SKIN` / `R_SKIN_DARK` (red 200/60/52 +
  150/40/38).
- `runner` (3 legs): head, arms, shirt tears and knee rips now yellow (`Y_SKIN`
  replaced for the whole branch); clothes stay torn grey-blue shirt / dark
  trousers.
- `sprinter`: rewritten to the exact geometry and torn-cloth details of the
  regular zombie (torso 1.8x1.8x0.9, head 1.15 at y 1.5, arms 0.5x1.7x0.5 at
  +/-1.15, legs 0.7x1.7x0.7 at +/-0.5) with red skin (`R_SKIN`) and darker red
  hands (`R_SKIN_DARK`); no longer lanky.
- Checked the rest: `brute` (4 arms), `crawler`, `juggernaut` (tank),
  `spitter`, `bloater`, `hivemother` and `normal` all use `Z_SKIN` green skin
  with the same torn clothes; only `stalker` (Nightstalker) uses the
  `ZB_*` black palette. Bosses unchanged.
- README appearance bullet + tables updated (colours by type, sprinter row,
  runner row).

**Verification**

- Server compiles cleanly with `luau-compile`; place rebuilt
  (`ZombieWaveDefense.rbxlx`).
- Not playtested in Studio. Worth checking: runner is yellow, sprinter is
  regular-sized and red, brute/crawler/tank are green, Nightstalker is the
  only all-black zombie.

**Next**

- Playtest v40 in Studio; tweak the yellow/red shades if needed.

## 2026-12-18 - Neighbourhood layout, bigger clean buildings, bloodstains (v41)

Feedback: make houses/buildings/hospital bigger everywhere; lay the town out
like a neighbourhood with a road and houses instead of buildings scattered all
over, less long and only two rows deep with good fighting space; make buildings
clean and less pixelated; add a few bloodstains everywhere.

- `MAP = { minX = -240, maxX = 240, minZ = -300, maxZ = 196 }` (480 x 496).
  New street grid: **Main Street** (z 32..48), **Second Street** (z 132..148)
  and **Fort Road** (x -10..10, from the fort gate to the north edge), with
  flat light-grey sidewalks, dashed centre lines, 18 streetlights and 5 clean
  parked cars. Sidewalk + park paths are flat `SmoothPlastic` strips
  (`CanCollide = false`) so they never trip movement.
- Three building rows, every door facing a street:
  - **Row A** (south of Main Street, `doorNorth`, front wall z = 22) holds all
    the big fixed landmarks: Warehouse (-202,1) 60x42 h15, Church (-142,-4)
    40x52 h17 (graveyard moved south of it), Diner (-90,7) 44x30 h10, House A
    (-41,9) 34x26 h10, School (46,4) 60x36 h13, Police HQ (115,4) 58x36 h13,
    Gas Station (170,-6) 32x24 h10 (building set back to z=6 with a paved
    forecourt, canopy at z=19 and pumps in front), House B (214,8) 36x28 h10.
  - **Row B** (north of Main Street, facing south, front wall z = 58): fixed
    House C (-115,71) 34x26 and Gun Shop (96,73) 42x30, plus 7 random slots.
  - **Park** z 94..126: open fighting space with paved paths, trees/rocks and
    the Military Checkpoint on the west side (-150,106; tent, 3 gun racks,
    sandbags, ammo crates, medkit).
  - **Row C** (north of Second Street, facing south, front wall z = 158):
    8 random slots.
- Random town: 15 random buildings now fill 15 lots (`slotDefs` in
  `buildWorld`) sized to their intended building; every server runs 300 random
  valid swaps (both buildings must fit both lots) then places each at its
  slot's x and `front + depth/2`. Offline simulation over 3000 seeds: zero
  overlaps / out-of-bounds and good variety (buildings move among 3-7 lots).
- All buildings enlarged and interiors re-furnished to match:
  - Fixed: Diner 44x30, House A 34x26, House B 36x28, House C 34x26, Gun Shop
    42x30, Gas 32x24, Church 40x52, Warehouse 60x42, School 60x36, Police HQ
    58x36.
  - Random: Cabin 28x24, Two-Story 34x28, Trailer 32x16, Farmhouse 40x32,
    Mansion 50x36, Grocery 42x30, Pharmacy 34x26, Hardware 42x30, Liquor
    34x24, Clothing 36x26, Police Station 44x30, Hunting 38x30, Surplus
    44x30, Black Market 32x24, Pawn 34x26.
  - **Mercy Hospital** enlarged 64x44 -> **84x56, height 17** (desk moved to
    z+10 so the elevator pad stays clear, 6 blood pools, bigger beds/operating
    table, new cross/sign positions). Bunker/Doctor untouched.
  - `furnishHouse` / `furnishShop` / `furnishGunShop` / `addUpstairs` rewritten
    for the bigger rooms (wider tables at cz+3 / cz+d*0.16 / cz-3, racks
    spaced across the back wall, ladder + upstairs platform at y 7).
  - Door openings widened to **8 x 7.2 studs**; side windows now repeat along
    the wall (`max(2, floor(depth / 13))`).
- Clean look: `buildBuilding` defaults are now SmoothPlastic walls/floors/
  roofs/trim, Concrete foundations, Glass windows, white frames, grey porch;
  `addGableRoof`, `addAwning`, `addPorchColumns` (raised to 8.2/8.45 so they
  clear the taller door), `addTrailerWheels`, `makeSign`, `makeTable`,
  `makeStreetlight`, `makeCar`, `makeTree` (trunk + round crown), `makeBush`,
  `makeRock`, `makeTombstone`, `makeTent`, gun racks and turrets switched to
  clean smooth-plastic colours. Ground, roads, park and lake use flat
  SmoothPlastic colours; no noisy plank/slate/corrugated/cobblestone/grass
  textures remain in the environment. Every builder passes clean pastel wall
  colours and dark roofs.
- Bloodstains:
  - `buildBuilding()` adds a deterministic blood pool + drop on the floor of
    every building (y 0.32).
  - `stain()` helper in `buildWorld()` adds ~45 flat dark-red pools + drops on
    roads (y 0.16), sidewalks (y 0.12), park/yards (y 0.03), fort floor (y 0.10)
    and the gas forecourt (y 0.14).
  - Hospital keeps extra random blood pools (now 6).
- Day fog end 720 -> 760 (same soft grey wasteland look, whole map visible).
- Spawn points and nature blockers updated for the new layout; nature counts
  30 trees / 16 bushes / 10 rocks.

**Verification**

- Server and client compile cleanly with `luau-compile`; `luau-analyze` shows
  no accidental globals.
- Offline layout simulation (`check_layout3.py`) over 3000 shuffled seeds:
  0 building/building overlaps, 0 out-of-bounds, 0 road/fort/hospital/graveyard/
  checkpoint/gas-forecourt conflicts.
- Place rebuilt: `ZombieWaveDefense.rbxlx` (441.1 KB).
- Not playtested in Studio. Worth checking: view from spawn up Fort Road, walk
  through every row, interiors of the school/police HQ/gun shop/hospital,
  random shuffles, bloodstains and overall brightness.

**Next**

- Playtest v41 in Studio and report anything that feels off (building spacing,
  interiors, brightness, bloodstain density).

## 2026-12-18 - Broken streetlights, jeeps as storage, hunger & thirst bars, water (v42)

Requests: broken street lights that randomly flicker at night; cars like jeeps
you can put excess food or guns on + regular cars; a hunger and thirst mechanic
(slowly drains, at 0 you lose health, shown as bars, not numbers); water to
drink for thirst.

- **Hunger + thirst bars** (no numbers):
  - `State.hunger` / `State.thirst` per player (0..100, default 100, saved as
    `data.hunger` / `data.thirst` in savePlayer/loadPlayer and initialised in
    setupPlayer; cleared on leave).
  - HUD: two `makeStatBar` bars top-left under WIRE - "HUNGER" (orange fill)
    and "THIRST" (blue fill), fill width = value/100, colours shift to yellow
    <=50 and red <=25. `updateHUD()` writes the fill sizes/colours.
  - Drain loop (new `task.spawn` beside updateHUD): while alive and not in the
    lobby, hunger -1/`CONFIG.hungerDrainSeconds` (8s) and thirst
    -1/`CONFIG.thirstDrainSeconds` (5s) per second. At <=25 a one-time warning
    toast; at 0 health drains 2 HP (hunger) / 3 HP (thirst) every
    `CONFIG.starveDamageEvery` (2s), clamped at `CONFIG.starveMinHealth` (1 HP).
- **Food + water:**
  - `FOOD_DEFS` gained `hunger` / `thirst` values:
    burger 30 HP / +30 hunger; soda 15 HP / +5 hunger / +22 thirst; beans 20 HP
    / +30 hunger; medkit 60 HP; new `water` = +5 HP / +45 thirst.
  - `makeFood`: new blue water-bottle model (body + label band + cap); billboard
    text lists actual effects (HP / FOOD / THIRST, "CLICK TO DRINK" for water).
  - Food click: consumes only when it helps (hurt, hungry or thirsty) and
    applies HP + hunger + thirst; when full it tries to stash the item on the
    nearest jeep within 24 studs (else "no jeep nearby").
  - Water bottles added to every house (`furnishHouse`), shop (`furnishShop`)
    and gun shop (`furnishGunShop`), plus the diner (2), gas station, school
    (2), warehouse and hospital reception (2).
  - Fort **WATER COOLER** at (14, -58): clean cooler + blue water jug with
    click detector - sets thirst to 100 ("DRANK WATER - THIRST FULL").
- **Jeeps = storage + regular cars:**
  - `State.jeeps`, `State.refreshJeepCargo(jeep)`, `State.nearestJeep(pos, r)`
    are set up in `buildWorld`; nested `makeJeep(x, z, angle, color)` builds a
    boxy 4x4 (body, cabin, glass band, roof, bumpers, cargo box, spare tire,
    4 wheels) and a "JEEP STORAGE" BillboardGui showing GUNS n/4 FOOD n/10.
  - Clicking a jeep: (1) if hurt/hungry/thirsty and cargo has food, eats/drinks
    the best stored item; (2) with >1 gun carried, stores the equipped gun;
    (3) with a free gun slot and stored guns, takes the best one back.
    `CONFIG.jeepGunCap = 4`, `CONFIG.jeepFoodCap = 10`.
  - 4 jeeps parked: (-6.3, 24) Fort Road, (205, 35.2) and (-30, 45.2) Main
    Street, (170, 135.2) Second Street. The 5 existing regular cars stay as
    clean scenery.
- **Broken street lights:**
  - `makeStreetlight(x, z, broken)` now builds the post + bulb + PointLight
    and registers it in `State.streetLights` (broken flag, on state,
    nextChange timer, seed).
  - 6 of the 18 lights are broken: (-40, 27), (120, 53), (-150, 127),
    (30, 153), (-13.5, 72), (13.5, 104).
  - Heartbeat loop: at day all streetlights are off (brightness 0, dim bulb);
    at night working lights are steady at 2.2 brightness while broken ones
    randomly switch on for 0.03-0.15s bursts and stay dark for 0.04-0.42s
    with brightness noise while on.
- README updated: food/water table, new "Hunger, thirst, water and jeeps"
  section, night streetlight note, tips, tuning bullets. CONFIG also gained
  `hungerDrainSeconds`, `thirstDrainSeconds`, `starveDamageEvery`,
  `starveMinHealth`, `jeepGunCap`, `jeepFoodCap`.

**Verification**

- Server and client compile cleanly with `luau-compile`; `luau-analyze` shows
  no accidental globals.
- Place rebuilt: `ZombieWaveDefense.rbxlx`.
- Not playtested in Studio. Worth checking: bars drain slowly and turn
  yellow/red; health drops at zero; water bottles + cooler refill thirst;
  clicking a full-health food pickup near a jeep stores it; jeep click stores/
  takes guns; broken streetlights flicker at night and steady ones don't.

**Next**

- Playtest v42 in Studio; tune drain rates / starvation damage / flicker
  frequency if needed.

## 2026-12-18 - Fuel, wood, custom barricade building, zombie door/barricade smashing, drivable vehicles (v43)

Requested: fuel containers + refuelling + vehicles burn fuel and stop when
empty; wood pickups stored in inventory; free-form wood barricade/building
with anti-overlap and easy controls; zombies gradually smash wooden barricades
and doors with clear damage visuals; consistent respawning resources,
multiplayer-safe and integrated with inventory/HUD.

- **Config**: `woodRespawn 40`, `fuelRespawn 45`, `woodPerPickup 2`, `maxWood 60`,
  `maxFuelCans 6`, `fuelPerCan 40`, `fuelTankMax 100`, `fuelUsePerSecond 1.5`,
  `plankHP 100`, `doorHP 160`, `doorRespawnSeconds 120`, `maxBarricades 450`,
  `maxBarricadesPerPlayer 70`, `buildRange 20`. State: `wood`, `fuelCans`,
  `barricades`, `barricadeGrid`, `barricadeCount`, `barricadeTotal`,
  `buildCooldown`, `doors`, `vehicles`, `streetLights` already there.
  `wood` / `fuelCans` save + load in DataStore, init in setupPlayer, cleared on
  leave.
- **Drivable vehicles** (replaced the static car/jeep builders inside
  `buildWorld` with nested `makeVehicle(kind, x, z, angle, color)`):
  - Both cars (5) and jeeps (4) are now Models with a body, glass, bumpers,
    lights, cylinder wheels, and an invisible anchored `VehicleSeat`.
  - Clicking the body seats the player (`VehicleSeat:Sit`); Heartbeat reads
    `seat.Throttle` / `seat.Steer` to accelerate (14/s²), brake (28/s²), turn
    (yaw) and move with raycast collision against solid parts (ignores
    characters/zombies), clamped to MAP bounds.
  - Fuel: starts 30-64%, burns ~1.5/s scaled by speed while moving; at 0 HP
    the engine refuses throttle until refuelled. Label `CAR/JEEP - FUEL n%`
    updates live. Red `FuelTank` part on each vehicle + ClickDetector ->
    `State.refuelVehicle` consumes 1 fuel can for +40 fuel.
  - Jeeps keep storage (now on the cargo box ClickDetector): eat/drink stored
    food, store equipped excess gun, take best stored gun; labels show
    `CARGO: GUNS n/4 - FOOD n/10` + control hints.
- **Fuel cans + wood pickups** (`State.makePickup` inside buildWorld):
  - Red jerry can model -> +1 fuel can (max 6); wood plank bundle -> +2 wood
    (max 60); click billboards; both hide on collect and respawn (45s / 40s).
  - Fuel cans placed: gas forecourt x2, gas station inside, checkpoint x2,
    warehouse, fort yard, outside fort near map sign, House A, House B
    (10 total). Wood: 1 in every house via `furnishHouse`, 2 in Hardware Store,
    1 in Warehouse, 1 at Checkpoint, 1 fort yard, 2 at the park construction
    spot (100/112, 118).
- **Free-form building system**:
  - Shared helpers placed before `-- BOOT`: `State.gridKey`, `addBarricade`,
    `removeBarricade`, `damageBarricade`, `barricadeBlock` (OBB point test over
    3x3 grid cells of 12 studs), `nearestBarricade`, `placePlank`,
    `attachHealthBar` / `updateHealthBar` (in-world billboard bar, appears when
    damaged, green/yellow/red).
  - `PlaceWood` RemoteEvent (task.spawn pattern, no new top-level locals).
  - Server `State.placePlank`: validates Vector3s, range <= 24, wood >= 1,
    cooldown 0.22s, caps 70/player & 450 total, inside map, normal sane (no
    ceilings), rebuilds the plank CFrame itself (wall vs floor branch +
    45-degree rotation steps), rejects via `GetPartBoundsInBox` (shrunken box)
    if anything CanCollide or a DoorPart is in the way, rejects overlaps with
    any player, then spends 1 wood and spawns an anchored 6 x 1.3 x 0.45
    SmoothPlastic WoodBarricade with 100 HP, health bar and grid registration.
  - Client (`Client.client.luau`): `B` toggles build mode, `R` rotates 45 deg
    (8 steps), translucent ghost plank follows camera centre raycast (wall or
    floor orientation matching the server), left click fires PlaceWood;
    shooting is suppressed in build mode. Mobile: BUILD button toggles,
    FIRE places, SWAP rotates. HUD materials line shows wood + fuel cans.
- **Doors + zombie destruction**:
  - `buildBuilding` adds a wooden door panel (doorWidth-0.35 x doorHeight-0.35
    x 0.35) in every doorway (`Door` attribute `DoorPart`), stored in
    `State.doors` and `building.door` (HP 160, closedCF, slide = 8.3,
    health bar at +4.2).
  - Heartbeat: doors slide sideways into the wall when a player is within
    ~6.5 studs (CanCollide off once open > 0.45) and slide back when clear;
    dead doors respawn after 120s with full HP.
  - `State.damageDoor`: HP loss, color darkens toward dark brown, health bar
    updates; at 0 HP door hides (dead), popEffect, respawn timer.
  - Zombie AI (Heartbeat): enter/exit routing is blocked while the building
    door is alive (candidate rules check `door.dead`); zombies within ~5 studs
    of the door slam it every 1.2s for max(6, zombie.damage); interior zombies
    bash the door from inside to get out. Barricades: each frame an aim probe
    (`State.barricadeBlock` 1.9 studs ahead + stuck fallback) makes zombies
    attack a blocking plank every 1.2s for max(5, zombie.damage); movement
    candidates (outside + inside modes) reject positions inside a barricade so
    zombies never walk through planks; planks darken + health bar, break with
    popEffect.
  - `hidden` logic unchanged (bosses/spitters ignore indoor players, regular
    zombies now walk to the door and smash it).
- **HUD**: HUNGER/THIRST bars + `WOOD n - FUEL CANS n - BUILD: TAP B` line;
  desktop hint line now mentions B BUILD / R ROTATE.
- README: controls table rows, new "Vehicles, fuel, wood, building and doors"
  section, tuning bullet; CONFIG docs updated.
- **Self-review fixes (same pass):**
  - Plank placement now takes its 0.22s cooldown *before* validation, so
    rejected/spammed requests never run overlap queries; added NaN/inf and
    rotation guards, "TOO FAR" / "CAN'T BUILD ON CEILINGS" notices; client
    waits 0.25s between requests so jitter never eats a valid click.
  - Zombie barricade probes now test at waist height (`floorY + 0.9`) instead
    of the model pivot height (`zombie.baseY`, which is +2.6 for normal
    zombies and +5.7..+34 for bosses). Floor planks and tall vertical planks
    block zombies; boards high on a wall can be walked under.
  - Health bars: `attachHealthBar` accepts `alwaysOnTop`. Building doors use
    an AlwaysOnTop bar above the doorway (visible from inside and outside the
    wall); plank bars sit clear of the plank silhouette (camera-space
    StudsOffset 2.2 for flat floor planks, 3.9 for wall planks) and stay
    occluded by the world.
  - Pickup heights fixed on the checkpoint park path (topY 0.1) and a nature
    blocker added around the two east-park wood piles so trees/rocks cannot
    spawn on them.

**Verification**

- Server and client compile cleanly with `luau-compile`; `luau-analyze` shows
  no accidental globals.
- Place rebuilt: `ZombieWaveDefense.rbxlx` (~498 KB).
- Not playtested in Studio. Worth checking: sit in a car (W/S/A/D, Space to
  exit), tank drains and engine dies at 0, refuel at the red tank with a
  jerry can; collect wood (B, R, click) and confirm overlapping placements are
  rejected; watch zombies smash a door / planks with visible damage bars;
  pickups respawn; wood/fuel counts persist after rejoin.

**Next**

- Playtest v43 in Studio; tune fuel burn, door/plank HP, vehicle handling or
  build limits if needed.

## 2026-12-18 - Weapon mods: lootable scopes, muzzles, grips and rounds for any gun (v44)

Requested: weapon modification like scopes and similar attachments that can be
found in places around the map and attached to any weapon.

- **Mods (`State.MOD_LIST` / `State.MOD_BY_ID`, defined right after the `State`
  table):** 12 attachments in 4 slots - SIGHT, MUZZLE, GRIP, ROUNDS. One mod
  per slot per weapon, any mod fits any gun (all 21, including rocket weapons
  where damage/range fold into blast damage and rocket speed):
  - Sight: `reddot` (zoom x0.82, aim spread x0.72), `holo` (x0.70, x0.58),
    `scope` (x0.50, x0.40).
  - Muzzle: `compensator` (spread x0.70), `longbarrel` (damage x1.18,
    range x1.30), `muzzlebrake` (cooldown x0.86, spread x0.85).
  - Grip: `foregrip` (spread x0.72), `laser` (spread x0.62, red tracer colour),
    `lighttrigger` (cooldown x0.84).
  - Rounds: `hollow` (damage x1.22), `ap` (pierce +1, damage x1.05,
    blast x1.08), `incendiary` (burn 7 dps for 3s, blast x1.05).
- **Per-player data:** `State.modBag[player]` (array of mod ids, max 8) and
  `State.weaponMods[player][weaponId][slot] = modId`; `State.modCooldown`
  rate-limits the panel remote. All three cleared in PlayerRemoving; defaulted
  in setupPlayer; saved in savePlayer (`modBag`, `weaponMods`) and validated on
  load in loadPlayer. Mods stay bound to a weapon type, so dying (which only
  keeps the pistol) or storing a gun in a jeep never loses them.
- **Mod pickups (`State.addModPickup`, 17 cases placed in buildWorld):** a
  small glowing weapon case (body + lid + latch + category strip + a little
  icon on the lid, billboard with mod name, slot and effect). Clicking adds the
  mod to the bag (notifies "PRESS M TO ATTACH"), hides the case and respawns it
  after `CONFIG.modRespawn = 70`s. Locations: fort yard (Red Dot starter), Gun
  Shop x3 (Red Dot, Sniper Scope, Compensator), Police HQ x2 (Holo Sight,
  Armor Piercing), School (Light Trigger), Hospital x2 (Hollow Point,
  Foregrip), Warehouse x2 (Long Barrel, Incendiary), Checkpoint (Muzzle Brake),
  Diner (Laser Sight), House A (Hollow Point), House B (Foregrip), House C
  (Compensator), Gas Station (Holo Sight).
- **Mod panel + HUD:** a `MODS (n/4): names [M]` TextButton under the materials
  line (click or press **M** toggles the panel; works on phones) and a
  `ModPanel` frame with the held gun's 4 slots (coloured mod name + REMOVE
  button) and 8 carried-mod rows (name, slot, effect - click to attach).
  `State.attachMod` swaps the old mod back into the same bag index if the slot
  is occupied; `State.removeMod` returns a slot's mod to the bag (needs space).
  `State.refreshModUi` redraws both the line and the panel; called from
  `equipWeapon` (which now also runs for cycle/acquire/load/death) and from
  every attach/remove/pickup. Hint lines mention M MODS.
- **`ModAction` RemoteEvent:** client sends only `("attach", bagIndex)` or
  `("remove", slot)`; server validates slot names, bag membership, size limits
  and a 0.12s cooldown, picks the weapon from `State.weapon[player]` itself.
- **Shooting integration:** `shoot()` now builds `weapon` from
  `State.effectiveWeapon(player, baseWeapon)` (a `table.clone` of the base
  weapon with mods folded in, or the base table untouched with no mods), so
  cooldown, damage, range, pierce, spread, rocket blastDamage/projectileSpeed,
  tracers and SFX all use the modded stats automatically. Aim spread is
  multiplied by `CONFIG.aimSpreadMultiplier * weapon.aimSpreadMult`. Hitscan
  and blast hits call `State.igniteZombie` when the weapon has `burn`; the
  zombie heartbeat ticks burning zombies for `burnDps * 0.5` every 0.5s until
  `burnUntil` (weak-keyed `State.burningAttackers` credits kill/coins to the
  igniter, and a burn kill uses the existing `continue` cleanup path).
- **Scope zoom:** `equipWeapon` sets the `ScopeZoom` player attribute (the
  sight mod's `zoomMult`, else 1); the client's `updateAimCamera` now uses
  `clamp(baseFOV * ScopeZoom, 12, 75)` instead of the flat `AIM_FOV` table.
- **Gun visuals (`State.addModVisuals`):** welded, non-colliding parts added to
  the Tool when `equipWeapon` builds it - red dot / holo box + glowing lens /
  scope tube + lenses + mounts on top (lifted above the weapon's tallest
  part), compensator box / long barrel cylinder + tip / muzzle brake + glow at
  the front-most part, foregrip / laser box + red tip / gold trigger chip
  underneath, and a coloured ammo band wrapped around the grip (copper, steel
  blue, or neon orange for incendiary).
- **Client (`Client.client.luau`):** waits for `ModAction`, toggles the panel on
  **M** or the `ModsLine` button, wires the 4 `Remove_<slot>` buttons and 8
  `Bag_<n>` buttons to `ModAction:FireServer`, updates the mobile hint.
- **Fixes during the pass:** pickup cases set `CanQuery = true` on the body
  part only (ClickDetector targeting), slot rows are `Active` so clicks on the
  open panel do not leak through as gunfire, two case positions nudged off
  doorway paths (Police HQ 121.5, 14; School 52.5, 15), mods line shortened to
  `MODS (n/4): ... [M]`.
- README: controls rows for the mod panel, new "Weapon mods" section (table of
  all 12 mods, how to use, all 17 case spots, saving/server notes), saved
  progress + tuning + roadmap + known limits updated.

**Verification**

- Server and client compile cleanly with `luau-compile`; `luau-analyze` shows
  no accidental globals.
- Place rebuilt: `ZombieWaveDefense.rbxlx` (~532 KB).
- Not playtested in Studio. Worth checking: pick up the fort Red Dot case, press
  M, attach it, aim and confirm the zoom; attach a scope to a sniper; attach
  Incendiary to a rifle/SMG and watch burning zombies tick down; attach rounds
  to a rocket launcher; remove and swap mods across two carried guns; verify
  mods and the bag persist after rejoin and after dying; check the panel rows
  on phone size.

**Next**

- Playtest v44 in Studio; tune mod numbers (`State.MOD_LIST`), case spawn spots
  and `modRespawn` if needed. Possible follow-ups: more mod types (ammo
  capacity, ricochet), mod rarities or a lobby mod-locker.

## 2026-12-18 - UNKNOWN mystery: north forest, tree peeking, window peeker, teleporting shadow, footprints, 2% hidden cave, notes (v45)

Requested: a secret supernatural mystery system - rare 16-stud black shadow
with red eyes (5% per eligible spawn check, night-preferred), stands still and
watches, vanishes when looked at, never attacks, unkillable, no health bar or
name tag; huge strange footprints that appear occasionally, lead to abandoned
buildings or woods, or stop suddenly; collectible handwritten notes (some
contradicting, never explaining); a hidden cave (0.7% -> **2%** per eligible
footprint-following event, per follow-up) with markings, prints and extra
notes, no marker; a cave-exit watcher between the trees; fog/darkness/ambient
wind; no loud scares; multiplayer-safe, no duplicate caves, optimized.
Follow-ups folded in: make the map longer + add a forest where UNKNOWN stalks
behind trees looking around them at you; sometimes spawn near abandoned-house
windows and add real windows if missing; it does not walk - it teleports to
random spots and teleports away when looked at; a smile that stretches too
wide that only appears sometimes.

- **Map extension (480 x 496 -> 480 x 672):** `MAP.maxZ` 196 -> 372; ground,
  perimeter walls, bounds checks and the random-nature blocker all use `MAP`
  (added a blocker for z 196..372 so random nature skips the forest).
- **North Forest (`State.buildNorthernForest`, called from `buildWorld` right
  after the random nature loop):** dirt trail parts winding from Fort Road's
  end (z 188..364, `State.forestPathX`), ~180 thick-trunked trees on staggered
  rows (3 parts each, Model "ForestTree", trunk CanCollide + CanQuery so it
  really blocks shots and the look-ray), bushes and rocks; trees recorded in
  `State.forestTrees` for peeking, cave clearing and spot checks. Trailhead
  sign is the updated NEIGHBOURHOOD MAP board ("... - FOREST NORTH").
- **House windows are real openings:** `buildBuilding` now computes shared
  `sideWindowZ` (fixing the old mis-placed side windows), and for buildings
  tagged `house = true` (Cabin, Two-Story, Trailer, Farmhouse, Mansion via
  the 5 random-town builders, plus fixed Houses A/B/C = 8 houses) it splits
  the side walls and the front wall segments around each window (under/over
  strips + pillars). `addWindowX/addWindowZ` record `{x,y,z,nx,nz}` into
  `building.box.windows` and `box.house = true`. Other buildings keep solid
  walls. Players can hop through house windows; zombies still only use doors.
- **The figure (`State.buildUnknownFigure(baseCF, pose, showSmile)`):** pitch
  black parts (3,3,5), two Neon red eyes with PointLights, plain ball head
  named "Head" (client look target), no face, no Humanoid/health bar/name tag.
  `pose = "stand"` is 16.2 studs tall with arms reaching the knees;
  `pose = "peek"` bends double at the hips (torso folded -124 deg) so the
  head sits at y ~3.7 in a house window opening with hands on the ground
  outside. Invisible "Root" PrimaryPart + `WorldPivot = baseCF` so `PivotTo`
  slides the whole figure sideways for tree peeking. Five `Smile1..5` Neon
  parts form a pale crescent **2.2 studs wide on a 1.2 stud head** ("stretches
  too wide"), hidden (Transparency 1) unless shown.
- **Smile:** `State.setUnknownSmile`; 30% chance showing at spawn/teleport,
  otherwise rolls every 2.4-5.0s with a 22% chance to appear for 2.6-5.2s;
  simulation: visible ~19% of a 55s watch ("sometimes only").
- **Eligible spawn check (`State.updateUnknownSpawnCheck`):** night only;
  every 22s (18s settle after nightfall); only with an eligible target (alive,
  not lobby/bunker/fort, not in a non-house interior, not inside the cave);
  never while one is already out; `math.random() < 0.05` (5%); 75-150s
  cooldown after it leaves; night stalkers vanish at dawn. Only one UNKNOWN
  at a time (`State.unknownEntity`).
- **Stalk placement (`State.pickStalkPlacement`):**
  - inside a house -> 82% window peeker at a valid window (nearest 50% / any
    other valid window 50%), bent pose, origin 6.0 studs outside the wall so
    eyes sit ~0.1 inside the window opening; torso stays >1.5 studs outside;
  - otherwise a **forest tree peeker** (`findTreePeekPlacement`): best tree
    9-46 studs in the player's view, hides on the far side of the trunk;
  - otherwise an open-ground watcher 42-74 studs behind/beside the player with
    a clear line of sight (`findWatchSpot`, 18 candidates).
- **Tree peeking (`updateUnknownEntity`):** slides `peek` 0 -> +-1 at 2.6/s;
  hidden 1.2-3.0s -> peeks one side 1.3-3.2s -> hides -> peeks (random side)
  -> ...; root moves sideways by `peek * (tree.half + 0.75)` around the
  trunk; hidden when centered (arms 1.83 < trunk half >= 1.95), head fully
  outside the trunk when peeked (2.1..3.3 vs edge 1.95).
- **Teleporting, never walking:** while not looked at, `State.teleportUnknown`
  destroys the old model and builds a new figure (new `UnknownId` so the
  client can report looks again) at a fresh placement every 4.5-9.5s; a
  never-noticed stalker vanishes after ~55s; cave watchers do not teleport
  (30s lifetime).
- **Looking straight at it:** client `checkUnknownLook` fires
  `UnknownAction("look", id)` when the camera centre is within ~5.4 deg of
  the "Head" part, 1.5-165 studs away, with a clear raycast (excluding the
  player and the figure). Forest trunks (CanQuery=true) block the ray while
  it hides, so it can only be blinked away once it actually peeks out.
  Reports are re-sent every 0.3s while still staring (fixes the spawn-grace
  edge case). Server `State.onUnknownLook` re-checks id, 0.45s grace, liveness,
  range <= 150 and that the player is facing roughly that way (dot >= 0.3),
  then `vanishUnknown` destroys the figure silently and starts the cooldown.
- **Footprints (`State.makeFootprint`, `planTrail`, `spawnFootprintTrail`):**
  six parts per print (scorch, 1.12 x 2.0 pad, ember-red heel core, three
  long claw toes; Slate charcoal + SmoothPlastic heel), ~3 studs long with
  claws, alternating left/right offset 0.74. Trails of 5-9 prints, new trail
  every 26-48s, max 4 active, each lasts 175s. Kinds: 40% building (ends 6.5
  studs outside a random non-hospital building), 32% woods (ends at a tree
  spot or a North Forest edge tree), 28% sudden stop. Points validated (in
  bounds, not inside/near buildings, not over the lake); all-or-nothing line
  generation so follow sequences never have gaps. Flat prints use
  `State.mysteryGroundY` (fort mat, forecourt, paths, sidewalks, curbs,
  hospital walkway, forest dirt trail).
- **Eligible footprint-following event + cave roll:** the 0.15s loop calls
  `updateUnknownTrails`, which checks each alive player's position against
  the trail's next print (radius 4.4, progress resets after 30s without
  progress). Stepping on every print in order = one event; `trail.rolled`
  limits it to once per player per trail. `onTrailFollowed`: 2% chance
  (`State.UNKNOWN.footprintChance = 0.02`, per user follow-up), skipped if a
  cave already exists. Never rolled per frame.
- **Hidden cave (`findCavePlacement`, `buildUnknownCave`):** one per server
  (`State.unknownCave`). Candidates: ahead of the followed trail's end (30
  tries, 36-108 studs), else 90 tries across the North Forest (z 220-344,
  off the trail corridor) / NW woods / NE woods. Validated samples for the
  shell, mouth and watching spot (bounds, no buildings/fort/roads/park/
  lake/checkpoint/gas forecourt, away from players, watcher off the trail).
  Rock layout (Slate, 5 greys): dirt floor slab, tunnel (interior ~6 x 6.9
  studs), chamber (~14 x 9.9 x 10.5), lintel, roof slabs, 9 high boulders on
  top, flank boulders, mouth boulders; removes forest trees inside the shell
  / exit corridor / watching spot and adds 12 new thick trees around the
  mouth and the watching spot (two flank the watcher). Interior: dull-red
  eye glyph with 7 rays on the back wall, pale tally marks (9 + slash, 7 +
  slash) on the left wall, red spiral wheel on the right wall, claw
  scratches in the tunnel, faint red PointLight (range 11) behind the glyph,
  6 giant prints on the floor, 4 cave notes (`note_cave_1..4`). Attributes
  `UnknownCave`, `CaveX/Z/DirX/DirZ`, `CaveDepth` 21, `CaveHalfWidth` 8.3 for
  the client. No sign, light outside, notify or announce.
- **Cave exit encounter (`updateUnknownCave`):** `cave.wasInside[player]`
  is set inside; when that player steps out (inward < -0.6) and is in the
  exit zone, with a 30s per-player cooldown, UNKNOWN spawns in `cave` mode at
  the watching spot between the trees facing the player (replacing a far-away
  night stalker if one is out). Nothing is shown or played; it vanishes when
  directly looked at or after 30s.
- **Notes (`State.NOTE_LIST`, `addNote`, `readNote`, `showNote`, `closeNote`):**
  22 notes (18 world + 4 cave). Physical model: paper + torn sheet + fold +
  5 ink lines + red-brown smudge, ClickDetector (9 studs) and a small
  "A SCRAP OF PAPER / CLICK TO READ" billboard. Clicking fills the new HUD
  `NoteOverlay` (dim TextButton + paper Frame, PatrickHand body, ruled lines,
  `NOTES FOUND n / 22 - CLICK TO PUT IT AWAY`) for 20s or until clicked
  (`UnknownAction("closeNote")`). NotesFound saved (`notesFound` in
  DataStore, validated on load), defaulted in setupPlayer, cleaned up on
  leave. World positions: House A/B/C, Diner, Police HQ, School, Gas Station,
  Gun Shop, Warehouse, Hospital, Church aisle, Graveyard, Checkpoint, Park
  path, lake side, Fort (2), Gas forecourt.
- **Atmosphere (client):** looping `UnknownAmbientWind` Sound in SoundService
  using verified public-domain audio `rbxassetid://687874741` ("Wind Loop",
  checked via Roblox's public asset details endpoint), volume 0.22 (0.11 in
  the cave); local `UnknownMood` ColorCorrectionEffect (cave: brightness
  -0.2, contrast +0.14, saturation -0.5, cold tint; entity within 95 studs:
  extra cold/desaturated tint), lerped locally without touching the server's
  day/night, Blood Moon or Mech fog lighting.
- **Remote/limits:** `UnknownAction` RemoteEvent (task.spawn pattern, no new
  top-level locals), 0.04s per-player rate limit; `State.unknownActionAt`
  cleared on leave. Look reports are harmless to spam (they only make it
  vanish early).
- **Optimization:** single 0.15s loop; follow checks are per-trail x per-player
  position tests throttled to the loop rate (not per frame); trail plans are
  event-driven; entity placement loops are small; client look check exits
  immediately when no figure exists; cave work happens once.

**Testing performed**

- `luau-compile` clean for server and client; `luau-analyze` reports only the
  standard Roblox globals (no accidental globals).
- Luau logic simulation (`tools/luau/luau.exe`): 200/200 walk and 200/200
  sprint trail traversals produced exactly one eligible follow event each;
  standing still produced 0; 2% cave roll measured 0.0203 over 200,000
  events; 5% spawn check measured 0.0499 over 200,000 checks (16 checks/night
  -> ~56% of nights have >= 1 appearance, 0.80 expected); smile visible
  ~19% of a 55s watch; peek cycle exposes/hides and peeks both sides evenly.
- Python geometry checks: window peeker head (y 2.87-4.57, eyes y 3.99,
  z 0.1 inside the window opening), smile 2.22 studs wide inside the 3.44
  opening, chest stays >= 1.58 studs outside the wall; tree silhouette fully
  hidden when centred (1.83 < 1.95) and head fully clear when peeked;
  conservative tilted-AABB cave clearance: 0 blockers in the player corridor
  (|x| <= 2, y <= 5.2, z -8..19.4), chamber walk box, tunnel headroom;
  worst-case boulders stay above the ceiling (y 11.3) and the tunnel roof
  underside is >= 6.9.
- Static audit: 22 unique notes all placed, all 5 requested example lines
  present, remote actions/attributes/HUD fields match between server and
  client, 8 houses tagged, window pillar widths positive for every house size.
- Place rebuilt: `ZombieWaveDefense.rbxlx` (~612 KB).
- NOT playtested in Roblox Studio (cannot run it here). Worth checking in
  Studio: walk north past Second Street into the forest; wait for night and
  watch for the figure peeking around a trunk (it teleports between trees if
  you don't stare at its head); stand inside a house at night for the window
  peeker; follow a footprint trail to the end several times (2% cave chance
  per followed trail - use the config value temporarily if you want to see the
  cave quickly); walk out of the cave and look at the watcher; read a few
  notes; check the wind volume and the cave darkness grade.

**Next**

- Playtest v45 in Studio; tune `State.UNKNOWN` (spawnCheck, footprintChance,
  timing, smile rate) and the wind volume if needed. Possible follow-ups:
  more note texts, cave markings detail, a photo-mode / sighting log.

### 2026-12-18 - v45 follow-up: near-forest stalking

Clarified that UNKNOWN should still stalk players who are merely near the
forest, not only deep inside the woods.

- Added `State.isNearForest(position)`: true for `z > 178` (from the backs of
  the last row of houses / Row C northwards) or within 52 studs of any live
  forest tree (including the trees around the hidden cave).
- `State.findTreePeekPlacement` now uses `treeNearDist = 52` and accepts trees
  in any direction when near the forest (in-front trees still score much
  higher, so it prefers visible trunks; behind/side trees are used when those
  are all that is nearby). Away from the forest the old in-view-only rule and
  46-stud reach are unchanged.
- `State.pickStalkPlacement` raises the tree-peek chance to 90% when
  `isNearForest` (was 86% only at `z > 188`), so near-forest players get the
  peeking-around-a-trunk stalker by default; house-window peeking still wins
  when they are inside an abandoned house, and open-ground watcher remains the
  fallback.
- Verified with `luau-compile` (clean) and a quick simulation of the scoring:
  facing the forest picks in-view trees, facing away still finds the nearest
  behind/side trunk within 52 studs. Place rebuilt; docs updated.

### 2026-12-18 - v45.2: "IT'S BEHIND YOU." note, 80% behind-you glimpse (once per session), 10% spawn checks

Follow-up requests: add an "it's behind you" note; if you turn around you see
it for a tiny glimpse and then it disappears; 80% chance of spawning if the
UNKNOWN actually spawned, 0% if it didn't; it can only happen once per server
session ("zombie town"); and raise the UNKNOWN spawn chance to 10%.

- **Spawn chance:** `State.UNKNOWN.spawnCheck` 0.05 -> **0.10** (10% per
  eligible night check, still every 22s, night only, one at a time, 75-150s
  cooldown after it leaves). 16 checks per night -> ~81% of full nights see at
  least one appearance before cooldowns.
- **New note:** `note_behind_you` with text `"IT'S BEHIND YOU."`, placed on
  the west park path at (-70, 0.125, 109.5) in open space (park path top
  0.1). Total notes 22 -> **23** (19 world + 4 cave); overlay counters use
  `#State.NOTE_LIST` so they update automatically.
- **Behind-you logic (`State.tryBehindYouGlimpse` / `State.placeUnknownBehind`,
  called from `State.readNote` when `noteId == "note_behind_you"`):**
  - Gate: only runs when `State.unknownEntity` exists with `source == "check"`
    (a night stalker has actually spawned and is out right now) and its mode
    is not already "behind"; a cave watcher or no entity -> **0%**, nothing
    happens. Player must also pass `State.isUnknownPlayerEligible` (not in
    the fort safe zone, lobby, bunker, cave or a non-house interior).
  - Roll: `math.random() < State.UNKNOWN.behindYouChance` (0.8). A miss (20%)
    does nothing and does not consume the one-time flag.
  - Once per server session: `State.unknownBehindUsed` (added to `State`
    table) is set only when the figure has actually been placed behind the
    reader; after that the note never triggers it again until a new server.
  - Placement: the bent "peek" figure is rebuilt facing the player with its
    head level (y ~3.72) about 5-8 studs directly behind them (tries
    headBack 4.8, 5.8, 6.8, 8.0; root = head + 5.55 further back). Rejects
    spots outside the map / inside buildings, a wall/car/barricade on the
    ray straight behind the player, or collidable overlap at the root; if
    every distance is blocked it returns false (flag stays unused). New
    `UnknownId`, old model destroyed, entity switches to `mode = "behind"`,
    `pose = "peek"`, `expireAt = now + 9` (`behindLifetime`),
    `lookableAt = now + 0.45` (`lookGrace`), smile rolls continue.
  - Glimpse + vanish: `mode == "behind"` never teleports
    (`teleportUnknown` and `updateUnknownEntity` both skip it). The first
    valid `onUnknownLook` report (after the look grace) does not destroy it
    immediately: it sets `ent.glimpseAt = now + 0.35`
    (`behindGlimpseSeconds`) and the update loop calls `vanishUnknown(
    "glimpsed")` once that time passes -> the player sees it held at eye
    level for ~0.35s after their crosshair lands on it, then it is gone. If
    the player never turns around it silently expires after 9s.
- **Tests (`test_behind_you.luau`, Luau):** spawn check measured 0.0991 over
  200k trials (want 0.10); no entity -> 0 behind-you events in 100k reads;
  entity out -> 0.8017 on first read in 50k sessions, and a second read in the
  same session never triggers; ineligible player or cave watcher -> 0 events;
  glimpse simulation: looked at t=2.0 -> vanished t=2.55 (0.35s window +
  loop tick), never looked -> vanished t=9.00; placement geometry verified
  for 5 headings (head 4.8 behind, root 10.35 behind, facing the player).
  `luau-compile` clean; place rebuilt (~613 KB).
- README updated: 10% spawn text, the "IT'S BEHIND YOU." bullet (80% / 0% /
  once per session / 0.35s glimpse / 9s timeout), 23 notes everywhere,
  tuning numbers, roadmap line; WORKLOG this entry.

**Next**

- Playtest the note in Studio: start a night, wait for UNKNOWN to be out
  (temporarily raise `spawnCheck` if needed), read the park-path note, turn
  around. Check that it appears once per server only.

## 2026-12-19 - Dynamic weather: fog, rain, thunderstorms with lightning, ash fall + special effects (v46)

Requested: dynamic weather like rain plus more kinds and some special effects.

- **Five weather states, server-owned and shared by all players:**
  `State.WEATHER_DEFS` (placed right after `MECH_FOG_BY_PHASE`): `clear`,
  `overcast`, `rain`, `thunderstorm`, `ashfall`. Each non-clear entry has fog
  start/end/color for day, night and Blood Moon, brightness/ambient/outdoor
  multipliers, Atmosphere Density/Haze/Glare/Color/Decay, Clouds color/density,
  ColorCorrection tint/saturation and a contrast add. `State.WEATHER_ORDER`
  and `State.WEATHER_WEIGHTS` (overcast 0.30, rain 0.36, thunderstorm 0.18,
  ashfall 0.16) drive the cycle.
- **Lighting integration:** `tweenLighting` and `currentSkySettings` now layer
  the active weather on top of the day/night/Blood Moon tables and Mech fog
  (fog: weather values, or the thicker of weather vs Mech when both are on;
  brightness/ambient scaled; Atmosphere/Clouds/ColorCorrection values use the
  weather tables, keeping Blood Moon's red tint). Mech fog toggles and
  day/night changes re-apply through `applyCurrentSky`, so weather survives
  phase changes. Weather does not touch zombies, damage, loot, drops or
  UNKNOWN.
- **Cycle:** new `State.setWeather(kind, duration, silent)` updates
  `State.weather`, `weatherEndsAt`, bumps `weatherSeq`, sets the workspace
  `Weather` attribute, calls `applyCurrentSky(6)` and announces (FOG ROLLS IN
  OVER TOWN / RAIN MOVES IN / A THUNDERSTORM ROLLS IN - WATCH THE SKIES / ASH
  DRIFTS DOWN OVER TOWN / THE WEATHER CLEARS). `State.pickNextWeather`: 55%
  return to clear after a spell, else weighted pick of a different non-clear
  kind. A `task.spawn` loop right after `startDayNight()` starts with a silent
  38s clear spell, then clear 55-125s, thunderstorm 50-105s, others 65-140s.
- **Special effects (server):** `State.strikeLightning` during thunderstorms
  (timer loop every 1s, strike every 5.5-14s): picks a random alive town
  player, finds an open outdoor spot 30-76 studs away (`isOutdoorClear`, not
  fort, inside map), builds a 5-segment jagged Neon bolt (196,220,255) 65
  studs tall with a blue-white PointLight (brightness 9, range 70, fades in
  0.35s), a fading ground glow pad and transparency fades, destroys it after
  0.6s, then bumps `LightningSeq` on `workspace` so every client flashes and
  rumbles together. Purely visual - no damage.
- **Client effects (`Client.client.luau` weather section):**
  - **Pooled local parts** (client-only, created once, parented to workspace
    only while active): 80 rain streaks (Neon pale-blue, 0.05 x 2.6-3.2,
    fall 62-86 + wind up to ~20 studs/s, tilted along velocity, recycled in a
    box around the camera), 10 big translucent mist wisps for overcast fog
    (12x0.6x12, transparency 0.9, drifting 1.2-2.8 studs/s + bob), 52 grey ash
    flakes + 12 glowing embers for ash fall (slow fall, sway, tumbling,
    embers pulse transparency).
  - **Sounds (verified public-domain Roblox audio via the economy API):**
    `rbxassetid://132152136` "Rain Loop" (looped, volume target 0.30 rain /
    0.40 storm, x0.4 when sheltered) and `rbxassetid://167060276`
    "ThunderCloseDist" (volume 0.32-0.48, x0.55 when sheltered, playback speed
    0.72-1.02, 0.25-1.25s after the flash). Ambient wind still plays under.
  - **Lightning:** `LightningSeq` attribute change -> white-blue full-screen
    Frame pulse (0.42 opacity, 0.28s fade, 45% chance of a second smaller
    pulse) + delayed thunder; subtler (x0.45) when sheltered. Flash overlay
    is non-interactive (Active=false).
  - **Rooftop shelter check:** every 0.2s a 36-stud upward raycast from the
    camera (excluding the character) plus `insideHiddenCave`; under a roof or
    in the cave rain/ash streaks are hidden and rain/thunder are quieter.
    Under the gas canopy counts as sheltered (CanopyRoof is solid/queryable).
  - **Attribute sync:** client follows `workspace` "Weather" (defaults
    "clear") and "LightningSeq" via GetAttributeChangedSignal.
- **Tests / checks:**
  - `luau-compile` clean for server and client; `luau-analyze` shows only the
    standard Roblox globals (no stray globals).
  - Weather-cycle simulation in `tools/luau/luau.exe`: 200k transitions gave
    clear 33.6%, overcast 20.5%, rain 23.5%, thunderstorm 10.2%, ash fall 12.1%
    (wet 33.8% of the time), zero back-to-back repeats of the same non-clear
    weather; durations match the loop code.
  - Static audit: all four non-clear weather tables have every required field;
    server sets `Weather` / `LightningSeq`; client listens to both and uses the
    verified audio ids; no placeholder ids remain.
  - Place rebuilt: `ZombieWaveDefense.rbxlx` (~630 KB).
  - NOT playtested in Roblox Studio (cannot run it here). Worth checking:
    weather announcements and 6s transitions, rain visibility and sound at
    day/night, going indoors (streaks stop, sound muffles), thunderstorm
    flashes + bolts + thunder timing, ash fall in the forest, Blood Moon +
    weather tint, Mech fog + weather.
- README updated: intro line, new "## Dynamic weather" section, tuning
  bullet, roadmap, known limits, project layout; WORKLOG this entry.

**Next**

- Playtest v46 in Studio; tune `State.WEATHER_WEIGHTS`, spell durations, fog
  values, rain streak count/sizes and audio volumes if needed.

## 2026-12-19 - Melee + throwables: fire axe, baseball bat, spiked bat, shuriken, throwing knives, molotov (v47)

Requested: shurikens, daggers and molotovs as throwables; axe, bat and spiked
bat as melee (escape goal is planned next).

- **Six new weapons in `WEAPONS` (now 27 entries), all using the existing Tool /
  loadout / rack / jeep / save system:**
  - Melee (`kind = "melee"`): `axe` FIRE AXE (60 dmg, 0.62s, 8 studs, 60 deg
    arc, up to 3 targets, glowing hot edge), `bat` BASEBALL BAT (34 dmg, 0.42s,
    7 studs, 55 deg, up to 2), `spikedbat` SPIKED BAT (48 dmg, 0.52s, 7.4
    studs, 56 deg, up to 3). Each has a custom wood/metal model built from
    `parts` (the handle is the shaft; axe head/blade/poll, bat barrel/knob,
    spiked barrel with 10 spike blocks).
  - Throwables (`kind = "throw"`): `shuriken` (x12 bundle, 28 dmg, 0.22s,
    96 studs/s straight, pierces 2), `dagger` THROWING KNIVES (x5, 92 dmg,
    0.5s, 116 studs/s straight), `molotov` (x4, 22 impact dmg, 0.85s, lobbed
    at 46 studs/s with gravity 34, 7.5-stud pool, 16 dps for 5s).
  - Models: shuriken = grip block + two crossed 1.0-stud blades (new optional
    6th `parts` spec = extra {rx, ry, rz} rotation; `gunPartOffset` gained
    `extra` and `cyly` kind, `addGunDetailParts` passes it through) + hub;
    daggers = leather grip, blade, tip, guard, butt; molotov = green glass
    bottle, neck, rag, glowing rag flame, red fuel label.
  - `WEAPON_RANKS` 22-27 (shuriken, dagger, molotov, bat, spikedbat, axe);
    `GUN_SOUNDS` entries reuse verified SFX ids at tweaked speed/volume
    (melee whooshes from shotgun/slam, throw swishes from frost/flame).
- **Fire logic (`shoot()` in Game.server.luau):** after the cooldown/damage
  multiplier setup, `weapon.kind == "melee"` plays the swing sound and calls
  `State.meleeAttack(player, weapon, headPos, dir, dmgMult)`; `kind ==
  "throw"` calls `State.throwWeapon(...)`; both return before the hitscan /
  rocket code. Because `shoot()` already runs `State.effectiveWeapon`, mods
  apply naturally (long barrel/hollow point boost melee + thrown damage,
  light trigger/muzzle brake speed swings/throws, AP adds pierce, incendiary
  adds burn).
- **Melee block (just before `-- BOOT`):**
  - `State.meleeAttack`: collects live zombies within `range + 1.2` and
    `|dz.y - head.y| < 7.5` (so bosses above ~12 studs pivot height cannot be
    chopped, Mech stays out), inside `arcDeg` half-angle of the flat aim
    direction (or the root look if aiming straight down/up), sorts by
    distance, hits up to `maxTargets` with `weapon.damage * dmgMult`, applies
    burn if any, and spawns a 3-bar pale Neon crescent in front of the player
    that fades and shrinks over 0.16s (shared visual, removed after 0.2s).
  - No ammo; holding fire keeps swinging at the weapon cooldown.
- **Throwable block:**
  - `State.throwAmmo[player][weaponId]` (initialised in `State` table,
    setupPlayer, cleared on PlayerRemoving / death / drop / jeep store) with
    helpers `State.getThrowAmmo` / `setThrowAmmo` / `clearThrowAmmo`.
  - `State.throwWeapon`: spends one charge, plays the throw sound, builds the
    projectile part (spinning neon shuriken, slim neon knife, or green glass
    bottle with orange PointLight for molotov). Straight throws use
    `dir * speed`; molotov computes a launch velocity to land on the aimed
    spot: distance clamped 8-52, flight = flatDist / speed, vy = (dy + 0.5 g
    flight^2) / flight. A `task.spawn` loop steps every 0.035s with raycasts
    (character excluded): zombies take `damage * dmgMult` (shuriken pierces 2
    and keeps flying with the hit zombie excluded; daggers stop on first
    hit), walls/ground get a small expanding white flash and stop the
    projectile, molotovs shatter on first contact into `State.spawnMolotovFire`
    (+ direct hit damage to the zombie they hit). Max flight 2s (4s molotov),
    removed after.
  - When the last charge is thrown: "LAST ... THROWN" + `State.removeEmptyThrowable`
    (removes from loadout, clears ammo, switches to `bestCarried` or adds
    pistol if nothing left); a `throwWeapon` call with 0 charges notifies
    "OUT OF ..." and removes it.
  - `State.spawnMolotovFire` / fire loop: finds ground height by raycast,
    builds a "MolotovFire" model (flattened orange Neon glow disc, 9 flickering
    flame tongues, PointLight 2.6/22), `SFX.explosion(pos, 4)` for the glass
    pop, adds to `State.molotovFires` (max 6, oldest removed). A 0.25s loop
    ticks every 0.5s: zombies within `radius` (flat) and |dy| < 8 take
    `dps * 0.5` (16 dps at dmgMult 1) and get a 1.2s smoulder via
    `State.igniteZombie`; flames bob/flicker, fade out in the last 0.9s, model
    destroyed at the end. Pools never damage players.
- **Inventory / HUD / UI wiring:**
  - `acquireWeapon`: taking a throwable gives a full bundle; re-taking a
    carried throwable refills it ("REFILLED ... xN"); replacing a thrown item
    clears its ammo. Jeep cargo: storing clears ammo, taking gives a fresh
    bundle. Died handler clears `throwAmmo`.
  - `updateHUD`: throwable weapon label shows `NAME  xN`.
  - `makeGunRack`: sub-label shows "FREE - CLICK TO TAKE - MELEE" or "-
    xN THROWS".
  - New racks: Diner `bat` (-106.5, 0, 16); Hardware Store `axe`
    (cx + 16.4, 0, cz - 11); Pawn Shop `spikedbat` (cx + 11.5, 0, cz - 10.4);
    Hunting Store `dagger` (cx + 13, 0, cz - 11.3); Military Surplus
    `shuriken` (cx + 16, 0, cz - 12.3); Liquor Store `molotov`
    (cx + 11.5, 0, cz - 9.3); Gun Shop `shuriken` (80.5, 0, 62) and
    `spikedbat` (111.5, 0, 62.5). Positions checked against each interior,
    furniture/table footprints, back racks, mod pickups and notes.
  - Save/load: `throwAmmo` saved (validated per weapon, clamped 0..ammo),
    restored before loadout, carried throwables topped up to full ammo when
    the save has none.
  - Client (`Client.client.luau`): `THROW_WEAPONS` set + `throwConsumed`
    flag so throwables fire once per click/tap (reset on press and on
    EquippedWeapon change); holding fire with a throwable no longer dumps the
    bundle. Melee still auto-swings while held.
- **Tests performed:**
  - `luau-compile` clean for server and client; `luau-analyze` shows only the
    standard Roblox globals.
  - Luau logic simulation (`tools/luau/luau.exe`): melee cone selects
    `front4, angledL, angledR` for the axe (closest first, capped at 3, edge
    at 9 studs is candidate #4, behind/far/wide zombies excluded); spiked bat
    and bat pick correctly (bat capped at 2); molotov ballistics land within
    0.4-0.8 studs of the aimed spot at 9.7, 9.2, 38 and 55 stud aim distances
    (0.21-1.12s flight); throwable ammo flow (12 shuriken thrown -> removed,
    pistol equipped; rack re-take refills; refill from 7 -> 12; mixed loadout
    falls back to dagger when shuriken empties); fire pool ticks 10 times in
    5s = 80 damage at 16 dps.
  - Python static audit: 27 weapons defined (21 gun ids + 6 new), melee/throw
    kinds match, `WEAPON_RANKS` + `GUN_SOUNDS` entries for all six, all 28
    `makeGunRack` ids resolve, server wiring checks (14) pass, client
    `THROW_WEAPONS` matches the server's throw ids.
  - Place rebuilt: `ZombieWaveDefense.rbxlx` (~660 KB).
  - NOT playtested in Roblox Studio. Worth checking: taking each rack and
    seeing its model on the rack/held (handle orientation is shared with the
    guns); axe/bat/spiked bat swings hitting 2-3 zombies and the crescent
    visual; throwing shuriken/knives (single shot per click, HUD count down,
    auto-switch at 0, refill by re-clicking the rack); molotov arc and fire
    pool damage/flicker; jeep storage and saving throwable counts.
- README: intro mention, new "## Melee & throwables" section with stats and
  rack locations, saved progress, tuning, roadmap, known limits, project
  layout; WORKLOG this entry.

**Next**

- Playtest v47, then move on to the escape goal (rescue / evacuation finale)
  the user planned after this.

### 2026-12-19 - v47 follow-up: manual weapon switching (no more auto-equip "best" gun)

Requested: let the player switch which carried weapon they are holding
instead of automatically equipping the best one.

- **`acquireWeapon` no longer changes the held weapon:**
  - Free slot: the new weapon is appended to `State.loadout` and the current
    weapon stays in hand. Notice: "ADDED <name> IN SLOT n (Q OR n TO SWITCH)".
  - Already carried: non-throwables just report "ALREADY CARRY <name> (SLOT n)
    - PRESS Q OR n TO SWITCH"; carried throwables still refill the bundle to
    full ammo, without equipping them.
  - Slots full: a weaker new weapon is left behind (the held weapon stays);
    otherwise the lowest-rank carried weapon is still replaced by the new one
    in the last slot, but if the held weapon is still carried it stays in
    hand; only when the held weapon was the one dropped, the player is put on
    whichever weapon slid into that slot (never `bestCarried`).
- **Manual selection:**
  - `State.equipSlot(player, slotIndex)` validates 1..#loadout and equips that
    slot ("EQUIPPED <name> (n/total)").
  - `cycleWeapon` (Q / SWAP / GUN LOCKER pad) now includes the slot position
    in its notice.
  - `SwapGun` remote handler now takes an argument: a number = equip that
    loadout slot; `"drop"` = drop held weapon; anything else = cycle.
  - Client: `SLOT_KEYS` maps Enum.KeyCode.One..Nine to 1..9 and fires
    `swapEvent:FireServer(n)`; **G** fires `"drop"`.
- **Drop held weapon (`State.dropEquippedWeapon`, G / mobile DROP):** refuses
  when it is your only weapon ("CAN'T DROP YOUR ONLY WEAPON"); otherwise
  clears throwable ammo for it, removes it from the loadout, spawns the usual
  `dropWeaponPickup` on the ground and holds the weapon in the neighbouring
  slot (`loadout[min(index, #loadout)]`). Mobile gets a new round **DROP**
  button (76x76, left of BUILD) and updated hint text; desktop hint now reads
  "Q / 1-9 SWITCH WEAPON - G DROP - ...".
- **Throwables running out:** `State.removeEmptyThrowable` now falls back to
  the neighbouring slot instead of `bestCarried`; `State.weapon` always stays
  valid (empty loadout gets the pistol).
- **HUD:** weapon label now shows the active slot, e.g. `[2] SMG` or
  `[2] SHURIKEN  x12`; the "Stowed" line became a numbered loadout strip with
  the active weapon in brackets, e.g. `LOADOUT 3/4  -  1 PISTOL  [2 SMG]  3
  FIRE AXE`.
- **Tests (Luau simulation, mirrors the new functions):** pickups of smg + axe
  left the pistol in hand; 1-9 selection (incl. invalid slots 0/-3 rejected
  and fractional slots floored); Q cycles pistol -> smg -> axe -> pistol;
  full-slot pickup while holding pistol replaced the pistol with axe and slid
  the player onto smg (not the best); full-slot pickup while holding axe kept
  the axe in hand; weaker pickup with full slots stayed behind; G drop moved
  to the neighbour slot and refused dropping the last weapon; shuriken running
  out held the pistol (slot 1 neighbour), not the bat; refilling a carried
  throwable while holding the bat kept the bat. All passed.
  `luau-compile` clean for server and client; place rebuilt (~674 KB).
- README: controls table, rewritten "Gun slots" section (no auto-equip, Q /
  1-9 / G / DROP, full-slot rules, HUD strip), throwables section tweaks,
  tuning bullet, roadmap, layout; WORKLOG this entry.

**Next**

- Playtest v47 + this change in Studio, then start on the escape goal.

### 2026-12-19 - v49: End the Infection finale (the endgame goal)

Requested: "add the end all infection goal at the end".

- **Unlock:** every Zombie Mech kill now calls `State.finaleOnMechKilled`
  (hooked at the end of `onMechKilled`). On the first kill it drops a glowing
  **Cure Core** pickup (light beam, click to take) at the fort gate forecourt
  (0, 0, 12) and turns on the new HUD tracker. A Mech killed while the finale
  or calm spell is already running is queued (`finale.queuedCore`) and its
  core appears when the next strain starts.
- **Stage flow** (`State.finale.stage`): `locked` -> `core` -> `defend_lab`
  (70s) -> `serum` -> `defend_fort` (85s) -> `cooldown` (45s) -> `locked`
  (next strain).
  - **core:** click the Cure Core to carry it (weld orb aura on the carrier,
    PointLight). Click the new **Cure Synthesizer** in Mercy Hospital
    (14, 0.3, -265): machine cabinet + neon tank + screen + glowing floor pad,
    billboards, ClickDetectors, world health bar.
  - **defend_lab:** 70 seconds, synthesizer HP 1500 solo (+45% per extra
    living player in town). The hospital's interior horde is cleared on start
    (`hordePopulated = true`). Waves spawn in a 24-46 stud ring outside the
    hospital; ~80% are `finaleRush` zombies that ignore players and beeline
    for the machine (`State.finaleZombieTarget` hooked into the zombie target
    loop) and pound it every 1.2s (`State.finaleHitObjective` hooked into the
    attack branch: `zombie.damage * 0.55`, 7 for a normal zombie). ~20% are
    chasers from `CHASER_MIX`. Up to 14 rushers alive; ambient cap 10; HP bar
    on HUD + over the machine; signs update live. Overwhelmed -> stage back
    to `core`, core survives in front of the machine, rushers purged, full
    HP on retry.
  - **serum:** Cure Serum pickup spawns in front of the machine; click to
    carry it to the fort gate.
  - **defend_fort:** click the new **Cure Broadcast Beacon** outside the fort
    gate (0, 0, -24): base, plinth, mast, 3 neon rings, big orb + light,
    glowing road pad, billboards, ClickDetectors, health bar. 85 seconds,
    beacon HP 2000 solo (+45% per extra player), up to 18 rushers alive,
    spawn ring 23-44 studs, 3 per wave after 60% progress, heavier mix
    (`FORT_MIX`: more brutes/juggernauts/hive mothers). Beacon at 0 -> serum
    ejected beside the beacon, stage back to `serum`, retry at full HP.
  - **Victory (`finishVictory`):** purifies every zombie outside the bunker
    (pop effects, no kill credit), clears pending respawns, forces clear
    weather for the calm spell, bumps workspace attributes `CurePulseX` /
    `CurePulseZ` / `CurePulseSeq`, announces `THE INFECTION IS OVER! ...` and
    pays every player in the server **+3,000 coins**, **+800 XP**, +1 saved
    `State.cures[player]` and the new exclusive **CUREBORN** skin (10th skin,
    `cure`, mint neon, `exclusive = true`, auto-equipped, first unlock vs
    re-equip message), then saves.
  - **Calm spell + New Strain:** 45s with no spawns (`State.finaleSpawnBlocked`
    in `interiorTargetFor` and the pending-respawn loop; `State.finaleAmbientCap`
    returns 0 in cooldown and 10 during a defense; `trimAmbientToTarget` skips
    `finaleRush` / `finaleChaser`). Then `beginNextStrain` increments
    `finale.cycle`, restores clear sky and announces `STRAIN II...` with the
    next Mech kill target (next 1,000-kill mark). `State.finaleStrainMul`
    gives regular zombies +30% HP per strain (cap 2.8x) in `spawnZombieAt`;
    bosses/Doctor/Mech unchanged.
- **Carrying / dropping:** `State.finaleTakePickup`, aura orb destroyed on
  hand-over / death / disconnect. `State.finaleOnPlayerDied` (hooked at the
  top of the Died handler) and `State.finaleOnPlayerLeft` (hooked in
  `Players.PlayerRemoving`) drop the core/serum where the carrier fell; a
  0.2s safety net respawns a missing pickup for `core`/`serum`.
- **HUD:** `makeHUD` gains two top-centre labels under the timer, `Objective`
  and `ObjectiveSub` (hidden until unlocked); `updateHUD` fills them from
  `State.finaleHudLines(player)` - stage title, countdown, machine HP,
  carrier name, calm-spell countdown, colour shifts to red under 30% HP.
- **Client:** new cure pulse block at the end of `Client.client.luau` listens
  to `CurePulseSeq` and tweens two expanding cyan-green neon domes (580
  studs) from (CurePulseX, CurePulseZ) plus a soft screen flash.
- **Saving:** `cures` added to `savePlayer` / `loadPlayer` and cleaned up in
  `PlayerRemoving`. `buySkinSpin` "all spin skins owned" message now points
  at both exclusives.
- **Studio-only test pad:** `FINALE TEST - STUDIO ONLY` pad created at
  (20, 0.3, -88) only when `RunService:IsStudio()`. `State.finaleTestAdvance`:
  locked -> unlock; core/serum -> hand pickup to the clicker; defend_* -> set
  `endsAt = now - 1` (finish the current timer); cooldown -> skip the calm
  spell. Never exists in the live game.
- **Tuning (`FINALE` table before `-- BOOT`):** labSeconds 70, fortSeconds
  85, labHP 1500, fortHP 2000, hpPerExtraPlayer 0.45, labRushers 14,
  fortRushers 18, labSpawnEvery 1.7, fortSpawnEvery 1.4, hitScale 0.55,
  attack window 1.2s / reach 1.3 studs, cooldown 45, rewardCoins 3000,
  rewardXP 800, strainHPStep 0.3, strainHPCap 2.8. The whole block is wrapped
  in `task.spawn(function() ... end)` (runs immediately) because a plain
  `do` block ran the main chunk out of Luau's 200 registers.
- **Tests:** `luau-compile` clean for server and client; `luau-analyze` only
  the usual Roblox globals; Luau logic simulation (15 checks) passed: Mech
  unlock + core drop, pickup / death drop / re-pickup, lab start HP, lab
  failure (core survives, stage core), 70s lab success -> serum, beacon fail
  (serum ejected), 85s fort success -> victory (cooldown, +3000 coins, +800
  XP, cures=1, CUREBORN), 45s calm -> Strain II, HP scaling 60 -> 78 (cap 2.8,
  bosses unchanged), second Mech re-unlock, 3-alive-player scaling (lab 2850,
  fort 3800, dead player ignored), queued Mech core across the calm spell, and
  objective hit damage (normal 7, juggernaut 17 -> 8 rushers need ~32s to
  break 1500 HP). Place rebuilt (~722 KB).
- README: top summary, controls row, Mech defeat bullets (finale unlocked,
  exclusives wording), new "End the Infection (the finale)" section, fort gun
  slots wording, skins section (CUREBORN), saved progress, tuning bullets
  (finale + WEAPON_RANKS wording), project layout client line, roadmap,
  known limits, WORKLOG this entry.

**Next**

- Playtest v49 in Studio (use the green FINALE TEST pad at the fort to step
  through the finale: unlock -> core -> click synthesizer -> skip timer ->
  serum -> click beacon -> skip timer -> victory).
- Remaining roadmap ideas: custom audio packs, sewers, custom textures/meshes.

### 2026-12-19 - v50: playability pass (compass + finale waypoint, hit / kill markers)

After deciding to keep building the game before adding Robux passes, this pass
closes the two biggest "feel" gaps: you could not tell which way anything was
(random town, no compass), and shooting zombies gave no per-hit feedback.

- **Compass strip (client, `CompassGui`, DisplayOrder 18):** slim rounded strip
  above the bottom hint line (470 px wide x 40, 330 px on touch and placed
  higher at bottom -306 so it clears the mobile buttons). Shows N / NE / E /
  SE / S / SW / W / NW across a 136-degree window (`SPAN_HALF = 68`), a centre
  notch for where the camera points, and the fixed landmarks `FORT (0, -34)`
  orange, `HOSPITAL (0, -260)` red, `FOREST (0, 286)` green with distance in
  studs (e.g. `HOSPITAL  200`). Bearings use `atan2(dx, dz)` with north = +Z
  (same as the map), camera heading from `LookVector` (last heading kept when
  looking straight up/down). Markers beyond the window clamp to the strip edge
  and get `< ` / ` >` arrows; text widths measured with
  `TextService:GetTextSize` and cached. Hidden in the lobby
  (`LobbyThirdPerson`) and below y -20 (B7 bunker), or when dead.
- **Finale waypoint:** `State.finaleWaypoint(player)` in the finale block
  returns x, z, label per stage: core -> `CURE CORE` pickup / `CURE LAB` if you
  carry it / `CORE CARRIER` if someone else does; defend_lab -> `SYNTHESIZER`;
  serum -> `CURE SERUM` / `BEACON` if you carry it / `SERUM CARRIER`; defend_fort
  -> `BEACON`; locked/cooldown -> none. `updateHUD` copies it onto the
  `ObjectiveX` / `ObjectiveZ` (rounded ints, only set when changed) and
  `ObjectiveLabel` player attributes (cleared to nil when inactive). Client
  draws it as a pulsing mint marker on top of the landmarks.
- **Hit / kill markers:** `damageZombie(zombie, amount, player, quiet)` now
  bumps `HitSeq` on the player for every direct hit and `KillSeq` when that hit
  kills; `quiet = true` is passed from the four indirect sources (molotov fire
  pool, turret, barbed wire, incendiary burn tick) so they don't flash the
  marker. Client `HitFeedback` ScreenGui (DisplayOrder 26) draws a 4-bar X
  around the crosshair: white, 0.24s, slight inward punch on hit; red-orange,
  bigger, 0.42s on kill (a kill arriving within 0.08s of its hit bump keeps the
  red marker). Hidden between hits.
- **Tests:** `luau-compile` clean for server and client; `luau-analyze` only the
  usual Roblox globals. Luau logic simulation (7 checks) passed: heading
  convention (+Z=0 N, +X=90 E, -Z=180 S, -X=W), landmark bearings/distances
  from fort spawn, wrap180 edge cases, strip placement/clamping/arrows,
  waypoint rules for every stage + carrier vs follower, hit gating (direct vs
  quiet vs no player), and the kill-overrides-hit client state. Place rebuilt
  (~730 KB). Existing finale and loadout simulations still pass.
- README: controls notes (compass, hit marker), finale section (compass
  waypoint bullet), tuning bullet, project layout, roadmap, known limits;
  WORKLOG this entry.

**Next**

- Playtest v50 in Studio: check compass readability and marker overlap, hit
  marker feel with each weapon type, and the cyan waypoint through the finale
  with the FINALE TEST pad.
- More polish ideas: damage numbers / low-HP vignette, small map overlay, more
  guns or a new area (sewers).

### 2026-12-19 - v50 declared feature-complete (docs + tag only, no code changes)

The project is considered done by the owner. No game code changed in this
pass.

- Added a "Status - feature-complete at v50" note at the top of README.
- Tagged the final commit `v1.0` (a permanent bookmark on the finished
  version) and pushed it.
- Final state: commit on `main` with a clean working tree; place
  `ZombieWaveDefense.rbxlx` (~733 KB) rebuilt from the same sources; 50 logged
  version passes from the first survival prototype through the End the
  Infection finale and the compass / hit-marker pass.
- Open items if the game is ever picked back up: human Studio playtest of
  v48-v50 (manual weapon switching, finale, compass + hit markers), Robux
  passes / purchases (VIP pass, coin packs, skin bundles) once ready, and the
  parked polish ideas (overhead map overlay, damage numbers, low-HP vignette,
  sewers, custom audio / textures).

**Next**

- Playtest and publish in Roblox Studio; nothing else planned.

### 2026-12-19 - v51: downed + revive, infected crows & dogs, Rotten Roost Farm + K9 Kennel

Requested: co-op downed + revive, new enemy types (infected crows that fly
and swoop down, infected dogs that sprint and bite) and more landmarks.

- **Downed + revive** (new "DOWNED + REVIVE" block before BOOT):
  - Every player damage source now goes through `State.hurtPlayer(player,
    amount)`: zombie bite, boss slam, boss charge, Mech stomp, bloater burst,
    poison pools and crow pecks. It respects ForceFields; a lethal hit calls
    `State.downPlayer` instead of killing.
  - Downed: Health pinned at 1, attribute `Downed = true`, JumpHeight 0,
    tools unequipped, crawl speed 4 (`State.updateSpeed`), zombies and crows
    ignore downed players, `shoot()` refuses to fire. A `DownedBillboard` above
    the head shows `<NAME> IS DOWN`, the state and a progress bar.
  - **Second wind (solo-friendly):** the first knockdown of every life auto-
    revives after **6s** at 40% HP (min 30) with a 1.6s invisible ForceField
    (consumes `State.secondWind[player]`; reset to true in
    `onCharacterAdded`).
  - **Teammate revive:** any standing, non-lobby player within **9 studs**
    fills the revive bar; at **2.6s** the downed player gets up at 50% HP (min
    35) with the 1.6s ForceField, gun re-equipped, WITHOUT using their second
    wind. Progress decays 0.35/s when nobody is near.
  - **Bleed-out:** with second wind spent and nobody near, 24s after going
    down the state is cleared and `humanoid.Health = 0` runs the normal death
    flow (Died handler -> lobby -> fresh pistol run). The Died handler,
    `onCharacterAdded` and PlayerRemoving all call `State.clearDowned`.
  - A downed player can still crawl onto the bunker elevator; vehicles simply
    stop because the seat occupant becomes nil.
  - Client: `thirdPersonActive()` = LobbyThirdPerson OR Downed drives the
    camera mode, aim checks and compass hide; `tryFire` returns and the
    crosshair hides while downed; new `DownedOverlay` ScreenGui pulses red
    screen edges and flashes green for 0.55s when revived.
- **Infected crows** (variant `crow`, ambient outdoor only):
  - Model: black carrion bird - Body, Head, Beak, red neon eyes, WingL/WingR,
    Tail, Talons, neck ruff. Spawns at height 18. Pivot height 18.
  - AI `State.updateCrow`: circles the nearest eligible outdoor player (or its
    home spot) at 11-17 studs radius, 16-20 studs up, 0.8 rad/s; every 3-5.2s,
    if within 28 studs, screeches (`SFX.crowScreech`) and dives at 30 studs/s
    for up to 2.3s, pecking for `crowDamage` 10 on contact (within 3.4 studs)
    then climbing at 15 studs/s for ~2.4s. Dives abort when the target goes
    indoors / downed / gone. Wings flap and fold in dives; banks while
    circling. Runs from the zombie heartbeat's `if zombie.crow then ...
    continue` branch after wire/burn ticks.
  - Stats: HP 24-32, 17 flying, 10 dmg, 12 coins; flocks of 1-3 spawn.
- **Infected dogs** (variant `dog`, ambient outdoor only):
  - Model: mangy quadruped - Torso, Head, Snout, Nose, Teeth, Fangs, Ears,
    red eyes, torn red Collar + Tag, exposed Ribs, Sore patches, 4 legs + 4
    paws, Tail. Pivot height 1.55 (paws rest ~0.05 above ground).
  - Reuses the normal zombie chase loop (doors, barricades, walls, target
    scan). Lunge block in the movement section: when 6-24 studs from a player
    and off cooldown (3.2-5.0s) it snarls (`SFX.dogSnarl`) and lunges at 1.6x
    speed (24.8 studs/s) for 0.55s. Bites for 14 (standard 1.2s cooldown).
    `State.animateDog` replaces `animateZombie` at the bottom of the loop:
    bounding gallop (front/back leg pairs, offset paws), stretched leap pose
    while lunging, snapping front legs when biting, wagging tail.
  - Stats: HP 52-64, 15.5 speed, 14 dmg, 14 coins; 35% chance of a second dog.
- **Spawn mix:** `spawnAmbientZombie` now rolls animals before the normal
  variant roll: 6% dog / 7% crow by day, 9% / 10% at night, +3% / +4% during a
  Blood Moon, +24% dog near the kennel and +22% crow near the farm (all
  outdoor points only; interior spawns never get animals).
- **New landmarks** (inside `buildWorld()` right after House B):
  - **ROTTEN ROOST FARM** at (150, -176), 54x36, population 10, barn-red
    walls: free Auto Shotgun + Shotgun racks, medkit/beans/soda table, burger
    and soda on the floor, water, 70-coin stash table, Light Trigger mod case,
    two lamps, a big silo with red dome, hay bales (some stacked) and a crow
    weather vane on the roof. Sets `State.crowFarm`.
  - **K9 KENNEL** at (-158, -142), 46x30, population 9: 8 metal wall cages
    (4 per side: back, sides, top, pad), free Throwing Knives + Spiked Bat
    racks, 2 medkit + water table, 75-coin stash table, Foregrip mod case, two
    lamps, two doghouses and two water bowls outside. Sets `State.dogKennel`.
- **SFX:** `SFX.dogSnarl` (zombie growl ID at 1.38x speed) and
  `SFX.crowScreech` (second growl ID at 1.8x).
- **Tests:** `luau-compile` clean for server and client; `luau-analyze` only
  the usual Roblox globals. New Luau simulation (10 groups) passed: solo
  hurt -> down -> second wind at 6s (40 HP) -> forcefield -> second down ->
  bleed out at 24s; co-op revive in 2.6s at 50 HP keeping second wind;
  9-stud range + 0.35/s decay when the helper steps out; 200 max HP -> 100 /
  80 and 40 max HP -> 30 floor; third knockdown needs the team; crow orbit ->
  dive -> peck -> climb -> circle; dive abort when target hides; 20-stud dive
  pecks in 0.72s; dog lunge window / speed / length / cooldown; paw geometry;
  spawn odds stay under 100%. Earlier finale / loadout / compass-hit sims
  still pass. Place rebuilt (~760 KB).
- README: status note, summary, controls (downed + revive), map landmark list
  + two landmark table rows, common-types rows + animal spawn paragraph,
  new "Infected crows & dogs" subsection, known limits, tuning bullets
  (animals + downed), savePlayer line, project layout, roadmap; WORKLOG this
  entry.

**Next**

- Playtest v51 in Studio: get downed solo (6s second wind) and with a
  teammate (stand within 9 studs), fight crows at Rotten Roost Farm and dogs
  at K9 Kennel, check the new buildings for blocked doors or floating loot.

### 2026-12-19 - v52: ammo system (six shared pools + 45 ammo crates)

Requested: an ammo system where you find ammo for different weapons around
the map.

- **Six shared ammo pools** (new "AMMO SYSTEM" block before BOOT, wrapped in
  `task.spawn` so its locals stay off the main chunk):
  - `light` LIGHT AMMO (yellow): pistol, smg, magnum, viper - start **60**,
    cap 300, crate +30
  - `rifle` RIFLE AMMO (orange): rifle, carbine, lmg, sniper, crossbow - start
    0, cap 180, crate +24
  - `shell` SHOTGUN SHELLS (red): shotgun, autoshotgun - start 0, cap 80,
    crate +10
  - `heavy` HEAVY AMMO (steel blue): minigun, flamethrower - start 0, cap
    300, crate +50
  - `energy` ENERGY CELLS (cyan): railgun, tesla, plasma, frostcannon - start
    0, cap 150, crate +18
  - `explosive` ROCKETS + GRENADES (purple): grenadelauncher, rpg, rocketpod,
    doomsday - start 0, cap 20, crate +3
  - `State.AMMO_TYPES`, `State.AMMO_ORDER`, `State.AMMO_BY_WEAPON` (all 21
    guns mapped; melee + throwables use no gun ammo).
- **Firing:** `shoot()` now calls `State.trySpendAmmo(player, baseWeapon.id)`
  right before `State.shotCooldown[player] = now` for guns only (one round per
  trigger pull; shotguns spend one shell per blast, rocket launchers one
  rocket). A dry gun returns false, does not start the cooldown and calls
  `State.notifyOutOfAmmo` (throttled to once per 2.5s): "OUT OF LIGHT AMMO -
  FIND LIGHT AMMO BOXES OR SWITCH TO <weapon>".
- **Ammo crates (`State.addAmmoBox(ammoType, x, z, topY)`, 45 placed in
  `buildWorld()` right after the mod pickups):** small military crate model
  (dark-metal body, lid, handle, coloured neon band, two glowing rounds on
  top) + BillboardGui (`LIGHT AMMO  +30 - CLICK TO TAKE`) + ClickDetector.
  Click adds up to `def.pickup` clamped at the cap (full pools leave the crate
  on the floor), hides the parts and respawns after `CONFIG.ammoRespawn` 55s.
  - Fort yard 5 (light x2, shell, rifle, heavy); Gun Shop 6 (light x2, rifle,
    shell x2, heavy); Police HQ 5 (rifle x2, light, shell, explosive); High
    School 3 (light x2, energy); Hospital 3 (light, shell, energy); Warehouse
    3 (heavy x2, rifle); Military Checkpoint 4 (explosive x2, energy, rifle);
    Gas Station 3 (light, shell, energy); Church 2 (light, shell); Diner 2
    (light x2); Rotten Roost Farm 4 (shell x2, light, rifle); K9 Kennel 3
    (light, rifle, shell); outdoors: North Forest trail mouth (rifle) and
    graveyard lane (light).
- **Starter ammo:** first time a gun is picked up in a life
  (`State.grantStarterAmmo` from `acquireWeapon`, tracked per player per weapon
  in `State.ammoGranted`) grants one crate's worth of its ammo and folds
  " +N TYPE AMMO" into the ADDED / DROPPED notice. Re-taking or dropping and
  re-taking the same gun gives nothing extra. On load, carried guns are marked
  granted so rejoining never re-grants.
- **New life / death:** `State.resetAmmoForNewLife` (Died handler) resets the
  pools to starting (60 LIGHT) and `ammoGranted` to `{ pistol = true }`.
  `onCharacterAdded` fills defaults if nothing is loaded yet.
- **Scavenging fallback:** a 0.5s loop checks `State.usableAmmo(player)` (only
  ammo types of guns currently carried). If it is 0, every 3s (`State.scavengeAt`)
  the player gets 2 loose rounds for the held gun's type (1 for explosive), or
  the first carried gun if holding melee/throwables, else light - with a
  `SCAVENGED ...` notice. Nobody can be soft-locked.
- **HUD:** `updateHUD` weapon line now reads `[1] PISTOL  54 LIGHT` (YELLOW at
  or below one crate's worth, RED `[2] SHOTGUN  NO SHELL AMMO` at zero); the
  loadout strip lists each slot with its rounds, e.g.
  `LOADOUT 2/3 - 1 PISTOL 24  [2 SMG 36]  3 FIRE AXE` (throwables keep xN).
- **Saving:** `ammo` table (clamped per cap, zero pools omitted) added to
  `savePlayer`; `loadPlayer` restores it (old saves without `ammo` get the
  starting 60 light) and rebuilds `ammoGranted` from the restored loadout.
  `State.ammo` / `ammoGranted` / `outOfAmmoAt` / `scavengeAt` cleaned in
  `PlayerRemoving`. `State.ammo`, `ammoGranted`, `outOfAmmoAt`, `scavengeAt`
  fields added to the State table; `CONFIG.ammoRespawn = 55`.
- **Tests:** `luau-compile` clean for server and client; `luau-analyze` only
  the usual Roblox globals. Source check script verified all 45 `addAmmoBox`
  calls: light 15, rifle 9, shell 10, heavy 4, energy 4, explosive 3; all
  inside map bounds; no two crates closer than 2.6 studs. Luau simulation
  passed: 21-gun mapping, pool start/cap/clamp rules, dry-gun refusal,
  melee/throwables free, starter ammo once per weapon (re-take 0), usableAmmo
  ignores leftover rockets without a launcher, scavenger 3s cooldown / 1
  rocket / held-melee fallback, dry-fire notify throttle + fallback weapon
  suggestion, HUD strings, save/load clamping, and a balance printout (full
  pool 8-260s of continuous fire; one crate 1-28s depending on the gun).
  Finale, loadout, compass/hit and v51 simulations still pass. Place rebuilt
  (~790 KB).
- README: status note, summary, controls (Ammo bullet), new "Ammo (find ammo
  boxes around the map)" section with the six-type table, saved progress,
  death wording, tuning bullet, savePlayer shape mention, roadmap, known
  limits; WORKLOG this entry.

**Next**

- Playtest v52 in Studio: check crate reachability in Mercy Hospital / the
  Gun Shop / K9 Kennel, HUD ammo colours, the dry-fire message, scavenging
  when broke, and ammo restore after leaving and rejoining.

### 2026-12-19 - v52 follow-up: starting pistol gets a full ammo pool

Owner feedback: melee weapons exist as an ammo-free fallback, and the starting
pistol should begin with maximum bullets.

- `State.AMMO_TYPES.light.start` changed from 60 to **300** (the pool cap), so
  every new life and every death reset (`State.resetAmmoForNewLife` ->
  `State.startingAmmo`) starts with a full 300 LIGHT pool and the pistol never
  begins short. Old saves without an `ammo` table also load 300 LIGHT now via
  `State.startingAmmo()`. Caps, crate amounts, starter grants and scavenging
  are unchanged.
- Tests: `test_ammo.luau` updated (fresh pool asserts `light == 300 == cap`,
  after 5 pistol shots 295) and passes; other simulations unchanged. Server
  compiles clean; place rebuilt (~793 KB).
- README: ammo table (LIGHT start 300 full), starter-ammo / saving-and-death /
  dying bullets, new "Starting full" bullet, tuning numbers. WORKLOG this entry.

### 2026-12-19 - balance: The Doctor respawn cooldown raised from 90s to 10 minutes

Owner feedback: bosses like The Doctor should have a 10-minute spawn cooldown -
1.5 minutes is far too fast; The Doctor is the only boss that spawns naturally
(repeatedly).

- Checked every boss spawn path first: the Abomination (100 kills), Sprint
  Reaper (300) and Mutant Colossus (500) are one-time kill-count milestones,
  and the Zombie Mech returns only every 1,000 kills (`nextMechKills += 1000`).
  None of them run on a timer. The only timed boss respawn is The Doctor in B7
  (`BUNKER.respawnDelay`, used by `onDoctorKilled` -> `bunker.cooldownUntil =
  os.clock() + BUNKER.respawnDelay`, checked in `updateBunkerEncounter`).
- `BUNKER.respawnDelay` changed **90 -> 600 seconds (10 minutes)** with a
  comment explaining the other bosses are one-shot milestones. Leaving the
  bunker mid-fight still only resets the fight (`stopBunkerEncounter(5)`), the
  10-minute timer is set when the Doctor is actually defeated.
- README: Doctor stat table ("Respawn: 10 minutes after defeat"), Respawn
  bullet (10 minutes + note that he is the only timed boss while milestones /
  Mech are kill-gated), a note about leaving mid-fight, and the `BUNKER`
  tuning bullet (`respawnDelay` 600 = 10 minutes).
- Checks: server compiles clean, BUNKER.respawnDelay = 600 verified from the
  source, no `respawnDelay = 90` left, spawn call sites reviewed; place rebuilt
  (~793 KB). WORKLOG this entry.

### 2026-12-19 - v53: Challenge Board - daily + weekly challenges, 25 achievements, 24 titles

Requested: daily challenges, weekly challenges, achievements for retention,
plus titles (like THE UNKNOWN SURVIVOR, ZOMBIE SLAYER, CUREBORN and more).

- **Replaced the old fixed 3 daily bounties** with a full "CHALLENGES +
  ACHIEVEMENTS + TITLES" block before BOOT (`task.spawn` wrapper; removed the
  old bounty block, `bounty*` CONFIG numbers/State fields/save fields; CONFIG
  `bountySpecialVariants` renamed `specialKillVariants`).
- **Daily challenges:** pool of 10, 3 picked per UTC day by a deterministic
  LCG shuffle (same 3 for everyone on the server that day): ZOMBIE HUNTER (40
  kills, 300c/80xp), MUTANT CULL (4 specials, 400c/100xp), SURVIVOR (4:00,
  350c/90xp), BIRD CONTROL (8 crows, 320c/85xp), DOG CATCHER (6 dogs,
  320c/85xp), CLOSE QUARTERS (12 melee kills, 350c/90xp), THROW DOWN (10
  throwable kills, 350c/90xp), SCRAP RUN (6 crates, 260c/70xp), BOARD UP (8
  planks, 300c/80xp), PAPER TRAIL (1 note, 300c/80xp). Reset 00:00 UTC.
- **Weekly challenges:** pool of 10, 3 picked per Monday-based UTC week:
  WEEKLY EXTERMINATOR (350 kills, 1500c/300xp), WEEKLY MUTANT CULL (25
  specials, 1800c/350xp), BOSS HUNTER (5 bosses, 2000c/400xp), WEEKLY BIRD
  CONTROL (40 crows), WEEKLY DOG CATCHER (30 dogs), WEEKLY SCRAP RUN (35
  crates), WEEKLY CLOSE QUARTERS (60 melee kills), CURE THE TOWN (1 cure,
  2500c/500xp), WEEKLY MARATHON (6:00), WEEKLY BUILDER (40 planks). Reset
  Monday 00:00 UTC (`math.floor((day + 3) / 7)`).
- **25 permanent achievements** (auto-paid the moment they unlock, with a
  notification + save): FIRST BLOOD, CENTURY, THE THOUSAND, APOCALYPSE LEGEND,
  MUTANT HUNTER, SKY FALL, KENNEL BREAKER, UP CLOSE, DEADLY ARM, GIANT SLAYER,
  BOSS COLLECTOR, MALPRACTICE (Doctor), MECHANIC (Mech), CUREBRINGER,
  STRAIN BREAKER (3 cures), NOTE KEEPER (10 notes), UNEXPLAINED (all 23 ->
  title THE UNKNOWN SURVIVOR), SURVIVOR (5:00), UNTOUCHABLE (8:00), HANDYMAN,
  GUARDIAN ANGEL (3 revives), SUPPLY LINE (50 crates), DOWN THE HOLE (cave),
  SEASONED (level 10), VETERAN (level 25). Progress uses lifetime counters plus
  existing saved sources (bossKills, notesFound, cures, bestSurvival, level)
  so older saves get credit.
- **24 titles** (one per achievement that has a `title`, NO TITLE = unequip):
  ZOMBIE HUNTER, ZOMBIE SLAYER, APOCALYPSE LEGEND, MUTANT BREAKER, CROW
  SCARER, PACK BREAKER, BRAWLER, LETHAL ARM, GIANT SLAYER, BOSS COLLECTOR,
  DOCTOR'S NIGHTMARE, MECH WRECKER, CUREBORN, STRAIN BREAKER, NOTE KEEPER,
  THE UNKNOWN SURVIVOR, SURVIVOR, UNTOUCHABLE, FORT BUILDER, GUARDIAN ANGEL,
  SUPPLY RUNNER, CAVE DIVER, SEASONED, VETERAN. Equipped title draws a gold
  `PlayerTitle` BillboardGui above the character's head (all players see it,
  lobby included); `State.equipTitle` validates the unlock, saves, and
  `State.refreshPlayerTitle` re-attaches on respawn and after load.
- **UI:** the gold pad at (-20, 0.3, -76) is now the CHALLENGE BOARD and opens
  `ChallengePanel` (built in makeHUD via `State.createChallengePanel`):
  title, 4 tabs (DAILY / WEEKLY / ACHIEVEMENTS / TITLES), 10 reusable row
  buttons (title / desc+progress / reward / state), CLAIM ALL COMPLETED,
  PREV / NEXT pager, page or reset-countdown label, hint line, X close.
  Rows: click a completed daily/weekly to claim; on ACHIEVEMENTS nothing is
  clickable (auto-paid); on TITLES click an unlocked title to equip (or NO
  TITLE). 25 achievements / 25 title rows = 3 pages of 10. Client wires every
  button to the new `ChallengeAction` RemoteEvent ("tab", "claimRow",
  "claimAll", "page", "equipTitle", "close"), and `challengePanelOpen()` stops
  mouse/touch firing while the panel is open.
- **Tracking hooks:** `State.trackStat(player, key, n)` (daily + weekly +
  lifetime, completion toast once via `*Notified`, then checkAchievements) and
  `State.trackBestStat` (max-of; used by `State.noteSurvival` = "survive").
  `State.trackKill(player, zombie)` is called from killZombie and counts kills,
  specials (`CONFIG.specialKillVariants`), bosses, crows, dogs, and melee /
  throwable kills via `zombie.lastHitKind` - `damageZombie` gained a 5th `kind`
  parameter set to "melee" in `State.meleeAttack`, "throw" for thrown weapon
  hits and molotov fire-pool ticks, cleared by other player damage. Other
  hooks: planks (`placePlank`), notes (`readNote`, new finds only), cave entry
  (`updateUnknownCave` transition), revives (downed loop records
  `entry.helper`; the helper gets the credit), crates (`addAmmoBox`), cures
  (`finishVictory`).
- **Saving:** savePlayer now writes `challengeDaily = { day, stats, claimed }`,
  `challengeWeekly = { week, stats, claimed }`, `lifetimeStats`,
  `achievements`, `title` (replacing bountyDay/bountyKills/bountySpecials/
  bountyBest/bountyClaimed). loadPlayer validates everything against the
  current defs; PlayerRemoving cleans the new State tables; a 0.5s loop calls
  `ensurePeriods` + `checkAchievements` for every player, handles midnight /
  Monday rollovers and refreshes an open panel (progress + countdowns).
- **Tests:** `luau-compile` clean for server and client; `luau-analyze` only
  the usual Roblox globals. New `check_challenges.py` parsed the real source:
  daily pool 10, weekly pool 10, achievements 25 (unique ids/stats), titles 24
  (+ NO TITLE = 25 rows = 3 pages); all server hooks present; old bounty
  references gone; all 6 ChallengeAction actions handled; client wiring for 4
  tabs + close + claim-all + prev/next + 10 rows present. New Luau simulation
  (12 groups) passed: calendar (Sat 13:30 -> daily 10h30m / weekly 1d 10h;
  Monday/Sunday boundaries; week index flips on Monday), pickThree (40
  different daily sets in 41 days, deterministic, distinct), FIRST BLOOD on
  first kill, melee/throw/crow/special counters, daily ZOMBIE HUNTER completes
  once at 40 and claim pays 300 / double + unfinished claims refused, 4
  specials -> MUTANT CULL, first boss -> GIANT SLAYER title, best-of survival
  (5:00 SURVIVOR title, daily 4:00 + weekly 6:00 claims), saved-source
  achievements (notes 10/23, cures, level 10, bossKills), title equip gating +
  NO TITLE, daily/weekly rollover isolation, claimAll (+3800 coins test) and
  pagination. Earlier ammo / v51 / finale / loadout / compass-hit sims still
  pass. Place rebuilt (~830 KB).
- README: status note, summary, heading, replaced the bounty block with a
  pointer, new big "Challenges, achievements and titles" section (daily table,
  weekly table, rules, achievements table with rewards + titles, titles
  paragraph, panel controls), saved progress, tips 44 + 46, tuning bullets
  (CONFIG specialKillVariants + retention + new challenges bullet), savePlayer
  shape, roadmap, known limits; WORKLOG this entry.

**Next**

- Playtest v53 in Studio: open the CHALLENGE BOARD pad, check all four tabs
  and paging, claim a completed daily, confirm achievement toast + payout,
  equip a title and see the gold tag above your character (also after
  respawn), and rejoin to confirm challenges / achievements / title persist.

### 2026-12-19 - v54: Zombie Index tab (lifetime kills for every zombie + personal records)

Requested: a zombie index that indexes all the zombies you have killed, plus
personal records of time survived and boss kills.

- **New 5th tab "ZOMBIE INDEX"** on the Challenge Board panel (tabs resized
  to five: DAILY, WEEKLY, ACHIEVEMENTS, TITLES, ZOMBIE INDEX; new button
  `ChallengeTabIndex` wired in the client to `ChallengeAction("tab", "index")`,
  server accepts "index"; `pageCount("index")` = 1 + ceil(17 / 10) = 3 pages).
- **Lifetime per-variant kill tracking:** `State.indexKills[player][variant]`
  is incremented in `State.trackKill` for every kill credited to the player
  (all 17 spawnable variants: normal, sprinter, crawler, spitter, bloater,
  stalker, brute, runner, juggernaut, hivemother, crow, dog, boss1, boss2,
  boss3, doctor, mech). `State.indexKillCount(player, variant)` returns the
  count and, for the five bosses, merges the older `State.bossKills` table
  with max() so kills from before the index existed still count.
- **INDEX_ZOMBIES** (17 defs with variant / name / desc / boss flag) +
  `State.INDEX_VARIANT_SET` (variant set derived from ZOMBIE_MODEL_NAMES +
  default "normal"). `INDEX_ZOMBIES` order puts the 10 common/mutant zombies
  on page 2 (Regular, Sprinter, Crawler, Spitter, Bloater, Stalker, Brute,
  3-Leg Runner, Armored Juggernaut, Hive Mother) and Crow, Dog + the 5 bosses
  on page 3.
- **Page 1 - RECORDS (10 rows):** BEST SURVIVAL TIME
  (`formatDuration(max(bestSurvival, lifetime survive))`), BOSS KILLS total,
  THE ABOMINATION, SPRINT REAPER, MUTANT COLOSSUS, THE DOCTOR, ZOMBIE MECH
  (each with its own count), INFECTIONS ENDED (cures), TOTAL ZOMBIES KILLED
  (`max(lifetime kills, sum of index counts)`), MOST-KILLED ZOMBIE (highest
  non-boss index count). Page label reads `RECORDS 1 / 3` or
  `ZOMBIE INDEX 2 / 3` / `3 / 3`; hint lines explain the pages.
- **Index rows (pages 2-3):** name (+ `[BOSS]`), short description,
  `KILLS  xN` and state: killed at least once -> `INDEXED` (green) or
  `BOSS SLAIN` (warm, row tinted); never killed -> greyed out `NOT YET SLAIN`.
- **Saving:** `indexKills` written by savePlayer (variant keys validated via
  `State.INDEX_VARIANT_SET`, counts floored), restored by loadPlayer, and
  `State.indexKills[player]` cleaned in PlayerRemoving; initialised in
  `ensurePeriods`. New State field `indexKills = {}`.
- **Tests:** server + client compile clean, globals unchanged. New
  `check_index.py`: parsed the real source - 17 index entries (12 + 5 bosses),
  unique variants/names, exactly the same set as every `ZOMBIE_MODEL_NAMES`
  variant plus the default "normal"; 5 tab buttons created in order
  (Daily / Weekly / Achievements / Titles / Index) with the client wired to
  ChallengeTabIndex; trackKill counter, save, load and cleanup hooks present.
  New Luau simulation `test_index.luau` passed: fresh records all zero, 3
  pages (RECORDS + 10 + 7), per-variant counters + most-killed + total, boss
  counts merging old bossKills (saved 5 + 2 + 4 = 11, old-only saves credit),
  best-time from max(bestSurvival, lifetime) (5:12 -> 6:40), cures max, save
  validation (unknown variants dropped, fractions floored), unseen variants
  staying at 0. Earlier challenges, ammo, v51, finale, loadout and compass
  sims still pass. Place rebuilt (~855 KB).
- README: status note, summary, 5-tab sentence, new "Zombie Index & personal
  records" subsection (records list + the 17 types + INDEXED / NOT YET SLAIN),
  panel controls, saved progress, tuning bullet, savePlayer shape, roadmap,
  known limits; WORKLOG this entry.

**Next**

- Playtest v54 in Studio: open the CHALLENGE BOARD pad, switch to ZOMBIE
  INDEX, check RECORDS page 1 and pages 2-3, kill a few zombie types and watch
  counts appear, then rejoin to confirm the index and records persist.

### 2026-12-19 - v54 follow-up balance: explosive launchers weakened

Owner concern: the Doomsday Launcher doing 320 blast damage in a 22-stud radius
could deal ~3.2k damage in one shot (`explode()` really does hit every zombie
inside the radius with falloff 1 - 0.45 * distance/radius = 100% centre, 55%
edge). Rebalanced all four rocket launchers down and steepened the falloff:

| Launcher | Old dmg / radius / cd | New dmg / radius / cd | New centre -> edge | Single-target DPS |
|---|---|---|---|---|
| Rocket Pod | 115 / 9 / 0.8s | **70 / 8 / 0.8s** | 70 -> 24.5 | 88 (was 144) |
| Grenade Launcher | 120 / 12 / 0.9s | **85 / 10 / 0.9s** | 85 -> 29.8 | 94 (was 133) |
| RPG | 170 / 16 / 1.5s | **110 / 13 / 1.5s** | 110 -> 38.5 | 73 (was 113) |
| Doomsday Launcher | 320 / 22 / 2.1s | **170 / 16 / 2.1s** | 170 -> 59.5 | 81 (was 152) |

- `explode()` falloff changed from `1 - 0.45 * t` (55% edge) to
  `1 - 0.65 * t` (35% edge). CONFIG fallbacks `rocketRadius` 16 -> 12,
  `rocketDamage` 170 -> 90 (not used by the four launchers, which all define
  their own blast values).
- Effect: centre damage drops 29-47%, radii shrink by 1-6 studs, and the edge
  of every blast is much weaker (Doomsday edge 176 -> 59.5). A Juggernaut
  (540 HP, 45% armor) now needs ~4-6 centre rockets instead of 2-3; a regular
  60 HP zombie still dies to a centre hit from every launcher but only the
  RPG and Doomsday kill it at the very edge; Rocket Pod / Grenade Launcher
  edge hits (24.5 / 29.8) only finish weak zombies (crawlers, crows). A
  10-zombie cluster spread across the blast takes ~46% of what it used to
  from a Doomsday. Mods / damage upgrades still scale blast damage as before.
- Tests: added `test_explosives.luau` (old vs new table, centre/edge kills,
  Juggernaut rocket counts, Doomsday cluster total, boss DPS drop) - passes.
  Server + client compile clean; other simulations unchanged. Place rebuilt.
- README: launcher rows in "The 21 guns" (damage + radius), explosive
  falloff bullet, tip 33 reworded to save rockets for crowds, WEAPONS tuning
  bullet with the new numbers and falloff formula; WORKLOG this entry.

### 2026-12-19 - v54 follow-up: Doomsday Launcher blast 170 -> 200

Owner request: make the Doomsday Launcher a tiny bit better for its rarity
(200 damage instead of 170).

- `WEAPONS.doomsday.blastDamage` 170 -> **200** (blast radius stays 16 studs,
  cooldown 2.1s), so centre hit 200 / edge hit 70 (with the v54 falloff
  1 - 0.65 * distance / radius). It is now clearly the top launcher again:
  Rocket Pod 70, Grenade Launcher 85, RPG 110, Doomsday 200. Single-target
  boss DPS 95/s. Regular zombies die anywhere inside; Brutes die to a centre
  hit; Armored Juggernauts (540 HP, 45% armor) take 5 centre rockets (was 6
  at 170 and 3 before the rebalance). A 10-zombie cluster at 75% radius takes
  ~1,350 total (old 320-damage Doomsday did ~2,480).
- Tests: `test_explosives.luau` updated (Doomsday 200, Juggernaut 5 rockets,
  cluster total under 60% of the old one) - passes; `check_explosives.py`
  verifies blastDamage 200 / radius 16 in the doomsday block and no old
  values left. Server compiles clean; place rebuilt (~848 KB).
- README: Doomsday row in "The 21 guns" (200 blast), explosive falloff bullet
  (200 centre / 70 edge, 5 Juggernaut rockets vs 9-15 for the others), tuning
  bullet (Doomsday Launcher 200 / 16); WORKLOG this entry.

### 2026-12-19 - v54 follow-up balance: Flamethrower gets a light trim

Audit of the Flamethrower (7 dmg x 4 pellets, 0.06s cooldown, +-8 deg, 38
range): no per-target damage cooldown at all - `damageZombie` has no i-frames,
so all 4 pellets of one shot can hit the same zombie at once, and every shot
14.3-16.7 times a second can hit it again (server cooldown only, clamped at
CONFIG.minCooldown 0.045 with fire-rate upgrades / Light Trigger + Muzzle
Brake). That made its close-range single-target DPS 467 (top boss DPS in the
game: above Plasma 409, Minigun 345, LMG 275).

Owner asked for only a little nerf (an initial bigger trim of 6 dmg / 0.07s,
-27%, was reverted straight away before anything was committed):
- `WEAPONS.flamethrower.cooldown` 0.06 -> **0.066** (damage stays 7 x 4 =
  28/shot, spread/range/pellets unchanged). DPS 466.7 -> **424.2 (-9.1%)**;
  shots/s 16.67 -> 15.15; pellet hits/s 66.7 -> 60.6; heavy pool life 18.0s ->
  19.8s (one +50 crate 3.3s). Shots-to-kill are unchanged (a 60 HP regular
  zombie still drops in 2 full hits). With maxed Fire Rate pad 530 DPS;
  Light Trigger + Muzzle Brake 587; the 0.045 cap still tops out at 622.
  Effective single-target DPS by distance, hip-fire: 8 studs 424, 12 studs
  352, 16 studs 252, 20 studs 168, 26 studs 99, 32 studs 66, 38 studs 47;
  aiming (spread x0.45): 424 out to ~20 studs, 362 at 26, 295 at 32, 229 at 38.
  Armored Juggernaut (55% taken): 233 DPS.
- README: Flamethrower row in "The 21 guns" now shows 0.066s and 424 max DPS.
  Server + client compile clean; place rebuilt (~848 KB).


### 2026-12-19 - v55: Low-HP warning + hit-direction arrows, and Weather That Matters

Owner picked two additions from the "what else do we add" menu: **low hp warning**
and **weather that matters**. Both are in, tested, and pushed.

**1. Low-HP warning + hit-direction arrows**
- Server: `State.hurtPlayer(player, amount, sourcePos)` now records a landed hit as
  `hurt = before - humanoid.Health`; when `hurt > 0` it sets `HurtFromX` /
  `HurtFromZ` (source rounded to 0.1, or nil when no source), `HurtAmt`, and bumps
  `HurtSeq` last so the client never reads a half-updated set. Lethal hits that
  trigger `State.downPlayer` still count (downed at 1 HP) before returning as
  before; ForceField-blocked hits record nothing; a later sourceless hit clears the
  old coordinates so no stale arrow appears. All 7 `hurtPlayer` call sites now pass
  a source: zombie/dog/boss melee (zombie position), `performBossSlam` (slam
  centre), Mech stomp (`pending.position`), boss charge lane
  (`Vector3.new(newX, 0, newZ)`), `bloaterBurst` (burst point), poison pools
  (`pool.position`) and crow dives (crow position).
- Client `LowHealthWarning` ScreenGui (DisplayOrder 25): 4 edge frames with
  UIGradient fade to transparent, pulsed by a double-beat Gaussian heartbeat
  (peaks at phase 0.08 and 0.27; rate 1.0 Hz -> 1.7 Hz as HP falls). Starts below
  **35% HP** and turns deeper crimson below **15%**. Warning text sits below the
  crosshair, 44 px outside the arrow ring: `LOW HEALTH` /
  "EAT FOOD OR GRAB A MEDKIT TO HEAL", or `CRITICAL HEALTH` /
  "FIND A MEDKIT NOW - ONE MORE HIT MAY DOWN YOU". Every landed hit also
  flashes the edges (0.45 alpha decaying over ~0.3s). Hidden while downed, dead,
  in the lobby (`LobbyThirdPerson`) or with no living humanoid.
- Client `IncomingDamageArrows` ScreenGui (DisplayOrder 28): 4 pooled red chevrons
  (two 5x21 bars rotated +-42 degrees) on a ring of radius
  `clamp(min(viewport) * 0.155, 52, 112)` around the crosshair. Each hit stores the
  source world X/Z; every frame the arrow points along
  `atan2(rightDot, forwardDot)` using the camera's flattened RightVector /
  LookVector, so it keeps tracking the attacker as you turn. 0.95s life: punches
  in, drifts outward (0.82x -> 1.08x ring), fades; bigger for heavier hits. Up to 4
  at once, refreshed round-robin.
- `updateHUD` HP line now turns red below **35%** (was 30%) to match.
- No new player HUD text / audio; no extra network remotes (player attributes only).
  `HurtSeq` / `HurtFromX` / `HurtFromZ` / `HurtAmt` join the existing player
  attributes (13 total, under the 32 attribute limit).

**2. Weather that matters**
- Server `State.WEATHER_EFFECTS` (right after `State.WEATHER_WEIGHTS`):
  clear 1.00/1.00, overcast **0.65**/1.00, rain **0.80**/**0.65**, thunderstorm
  **0.75**/**0.65**, ashfall 1.00/1.00 (`sightMul` / `fireLifeMul`).
  `State.STORM_CHARGE = { seconds = 10, energyMul = 1.35, weapons = { tesla,
  railgun, plasma, frostcannon } }`. Helpers: `State.weatherSightMul()`,
  `State.weatherFireLifeMul()`, `State.weatherEnergyCharged(now)`,
  `State.weatherDamageMul(weaponId, now)`. All are plain `State.*` assignments
  (no new top-level locals on the server main chunk).
- **Sight range:** the zombie heartbeat multiplies `aggroRange` by
  `State.weatherSightMul()` only when `zombie.kind == "ambient"` and
  `not zombie.isBoss` (infected dogs included). Base 32 studs -> overcast
  **20.8** (35% closer), rain **25.6** (20% closer), thunderstorm **24.0** (25%
  closer); clear / ash fall 32. Bosses stay 200, interior zombies 30, B7 zombies
  60, crows 96. Bunker / building rules unchanged.
- **Wet Molotovs:** `State.spawnMolotovFire` computes `poolLife = poolSeconds (5)`
  and, only when the pool lands above y -10 (outdoors), multiplies by
  `State.weatherFireLifeMul()`: 5s -> **3.25s** in rain / thunderstorm (10 ticks ->
  6 ticks at 0.5s); clear / fog / ash fall and underground pools stay 5s.
- **STORM CHARGE:** `State.strikeLightning(now)` (still no damage) sets
  `stormChargeUntil = now + 10`, bumps `StormChargeSeq` (workspace attribute) and
  announces `LIGHTNING STRIKE - STORM CHARGE: ENERGY WEAPONS +35%` once per storm.
  Every strike refreshes to a full 10s. `State.setWeather` clears
  `stormChargeUntil`, the announcement flag and the `StormCharge` attribute when
  leaving a thunderstorm. The lightning timer loop now ticks every 0.5s and mirrors
  the remaining charge to the workspace `StormCharge` attribute in 0.5s steps.
  `shoot()` multiplies `damageMultiplier` by `State.weatherDamageMul(baseWeapon.id,
  now)` before the melee/throw branch: only tesla / railgun / plasma / frostcannon
  get 1.35x while charged. Charged max DPS: Tesla 228.6 -> **308.6**, Railgun
  211.1 -> **285.0**, Plasma 409.1 -> **552.3**, Frost Cannon 454.5 -> **613.6**;
  rockets, other guns, melee and throwables unchanged. Temporary + storm-only,
  refreshable.
- **Ash fall compass blackout (client):** compass block reads the `Weather`
  workspace attribute; in ashfall all 3 landmark labels hide, the strip stroke
  turns ashen and shows `ASH FALL  -  COMPASS LANDMARKS LOST` centered on the
  strip. A finale objective waypoint still shows (label suppressed if it would
  collide); everything restores automatically when ash fall ends.
- **Client weather badge** (`WeatherInfoGui`, DisplayOrder 17, badge under the
  MODS line at (0.015, 0.388), 31% width / 36% on touch, 62 px tall or 84 px in
  storms): shows weather title + effect (fog "ZOMBIES SPOT YOU AT 35% CLOSER
  RANGE"; rain "ZOMBIES SPOT YOU AT 20% CLOSER RANGE / FIRES BURN OUT 35% FASTER";
  ash "COMPASS LANDMARKS ARE HIDDEN / NO FORT / HOSPITAL / FOREST MARKERS";
  thunderstorm "LIGHTNING CHARGES ENERGY WEAPONS +35%"). In storms a charge line
  + 5px bar shows `STORM CHARGE  Ns  -  ENERGY WEAPONS +35%` (smooth local
  countdown between server 0.5s updates, `WAITING FOR A LIGHTNING STRIKE...` when
  uncharged), the outline flashes cyan on each `StormChargeSeq` bump and keeps an
  electric tint while charged. Hidden in clear weather, lobby, downed and below
  y -20 (same rules as compass).
- **Charged hit marker:** `HitFeedback` turns hits electric cyan
  (132, 238, 255), slightly larger, when the equipped gun is an ENERGY gun and
  `StormCharge > 0`; kill markers stay red.
- **Announcements updated:** "FOG ROLLS IN - ZOMBIES SPOT YOU 35% CLOSER", "RAIN
  MOVES IN - STEALTH UP, MOLOTOVS BURN OUT FASTER", "THUNDERSTORM ROLLS IN -
  LIGHTNING CHARGES ENERGY WEAPONS", "ASH DRIFTS DOWN - COMPASS LANDMARKS LOST",
  "THE WEATHER CLEARS" (starting clear spell silent), plus the first-strike
  STORM CHARGE message above.

**Tests / verification**
- `luau-compile` clean for `Game.server.luau` and `Client.client.luau`.
  `luau-analyze` (no definitions file) reports only standard Roblox globals as
  unknown; no new top-level `local` lines in the server diff.
- `test_weather_hp.luau`: **72 checks pass** (sight range values / boss / interior
  / bunker exemptions, STORM CHARGE timing / refresh / clear / expiry, half-second
  countdown rounding, charged DPS for 4 energy guns, Molotov pool life + tick
  counts 10 vs 6, hurt-attribute rules (rounding, no-loss ignored, stale source
  cleared, knockdown hit counted), low-HP thresholds / intensity / heartbeat
  double beat / rate increase, arrow direction math for ahead / behind / left /
  right).
- `check_weather_hp.py`: all source checks pass (effect tables, announcements,
  setWeather reset, strikeLightning charge order, timer mirror, shoot multiplier
  order, Molotov gate + poolLife, ambient-only sight multiplier, hurtPlayer
  attributes + ordering + all 7 call sites with sources, HUD 0.35 threshold, all
  client tokens for low-HP UI, arrows, weather badge, compass ashfall and cyan hit
  marker).
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (~875 KB).
- README: v55 status blockquote, intro, controls bullets (compass ash fall, cyan
  charged hit marker, low-HP + hit direction, weather badge), rewritten Dynamic
  weather section with gameplay-effect table and exact scope, tips 47-48, tuning
  bullets for weather effects + low-HP block, project layout, roadmap, known
  limits. Also fixed a stale old tip that still called the Doomsday Launcher a
  22-stud / 320-damage blast (now 16-stud / 200).
- Not playtested in Studio (no Roblox Studio here) - visual tuning of the
  vignette opacity, heartbeat speed and badge text fit needs a quick human look.


### 2026-12-19 - v56: Overhead map, roadkill, craftable trap kit + metal/copper/silver crafting on C

Owner picked four additions from the menu: **overhead map**, **roadkill**, a
**trap kit**, and a **crafting system** with findable metal / copper / silver
etc., opened with **C**. All four are in, tested and pushed.

**1. Overhead map (N or click / tap the compass strip)**
- Server `State.buildMapData()` (called in BOOT after buildWorld / buildBunker /
  finaleBuildWorld) packs `State.mapData`: `roads` (Main Street z 40, Second
  Street z 140, Fort Road, both park paths, hospital walkway), `areas` (fort
  yard, North Forest, park band, graveyard, lake), `buildings` (from
  `State.buildings`, trimmed to real w/d, kinds house / shop / hospital /
  school / police / farm / kennel / diner / gas / warehouse) and 18 fixed
  `labels` (FORT, HOSPITAL, SCHOOL, POLICE, FARM, KENNEL, DINER, GAS,
  WAREHOUSE, GRAVEYARD, LAKE, CHECKPOINT, PARK, MAIN STREET, SECOND STREET,
  FORT RD, NORTH FOREST, plus the `B7 BUNKER: ELEVATOR INSIDE HOSPITAL` note).
- `MapAction` RemoteEvent (created in BOOT): client fires `"request"`, server
  replies `FireClient(player, "data", State.mapData)`. Payload is plain nested
  tables of numbers/strings only.
- Client final `do` block "OVERHEAD MAP (client, v56)": `OverheadMap` ScreenGui
  (ResetOnSpawn false, IgnoreGuiInset, DisplayOrder 24, Enabled false). Dark
  backdrop TextButton + 500 x 740 `MapHolder` with `UIScale` =
  clamp(min(vw * 0.94 / 500, vh * 0.94 / 740), 0.38, 1.08) updated while open
  (92% of viewport fit). Panel with "TOWN MAP" header, X close button, 440 x
  616 canvas (clips content) and footer.
- Uniform projection **0.9167 px per stud** on both axes: canvas covers world X
  -240..240 and Z -330..342 with north (+Z) at the top. `worldToPx(wx, wz)` maps
  u = (wx + 240) / 480, v = (342 - wz) / 672. Static layer draws a dark grass
  base, areas by kind, roads, buildings by kind (rounded 2px) and labels with
  palette colours + stroke. 17 labels, building counts = whatever the server
  registered that round (fixed + 15 random).
- Live markers on a separate marker layer: **gold player arrow** (pulsing ring
  + 4x16 needle, moves each frame, rotation = `math.deg(math.atan2(look.X,
  look.Z))` so 0 deg = north/up, +90 = east/right; hidden when off-map / dead /
  lobby) and **mint finale diamond + goal label** from the `ObjectiveX` /
  `ObjectiveZ` / `ObjectiveLabel` player attributes (pulsing 12-15 px, hidden
  when no goal or outside bounds).
- Toggle: `N` key; transparent `MapLink` TextButton covering the compass strip
  (`toggleOverheadMap` assigned via top-level `mapToggleRef` so the compass
  block loads before the map block). Close with N, the X button, or clicking
  the backdrop. Opening the map pauses firing (`overheadMapOpen()` checked in
  `tryFire` and the MouseButton1 handler), closes the crafting bench (firing
  CraftAction `"close"`) and closes the challenge board if open.
- First `request` is sent when the map block loads; if the map is opened before
  data arrives, it re-requests every 2s; shows `MAP LOADING...` until then.

**2. Roadkill**
- `State.roadkillCheck(vehicle, driver)` called from the vehicle heartbeat right
  after the `PivotTo` when `moved` (only when a driver is seated; early return
  for lobby drivers). Speed gate **12** (`CONFIG.roadkillMinSpeed`); oriented
  box half-length `frontHalf + 0.8` (5.3 jeep / 4.7 car) and half-width 3.0,
  using forward (cos yaw, -sin yaw) and lateral (sin yaw, cos yaw).
- Only `zombie.kind == "ambient"` non-crow zombies whose `floorY` is within 2.5
  of the vehicle's floor (so bosses with tall pivots still count, interior / B7
  zombies never do). Damage `clamp(speed * 3.2, 40, 110)` = 40 at 12 speed, 64
  at 20, 96 at 30, 108.8 at 34; bosses x **0.35** (`CONFIG.roadkillBossMul`);
  Armored Juggernauts keep their 0.55 armor in damageZombie (~59.8 at top
  speed). Per-zombie 0.55s re-hit cooldown (`zombie.lastRoadkillAt`);
  non-boss survivors get `stunUntil = now + 0.5`; crunch sound (`SFX.slam`
  radius 4, throttled 0.45s per vehicle); a kill pops `ROADKILL!` gold floating
  text, bumps `State.roadkillCount[driver]` and tracks lifetime stat `roadkills`.
- Damage goes through `damageZombie(zombie, dmg, driver)` (not quiet) so hit /
  kill markers flash for the driver, coins/XP/challenges pay out normally via
  killZombie, and material drop rolls apply.
- New zombie stun branch in the heartbeat (after crows, before targeting):
  `zombie.stunUntil and now < zombie.stunUntil` -> `animateZombie(..., false)`
  and `continue` (no chasing, attacks or boss specials; bosses are never
  rooted/stunned by design).

**3. Crafting + trap kit (press C / click the CRAFT line under MODS)**
- Materials: `metal` SCRAP METAL, `copper` COPPER WIRE, `silver` SILVER INGOT,
  cap **99** each, respawn 70 / 85 / 110s. 47 world pickups placed in buildWorld
  right after the wood/fuel pickups: **15 metal, 15 copper, 17 silver** (fort
  yard starter pile: metal at 22,-66 and -24,-68; copper at 24,-58; plus roads,
  gas forecourt, checkpoint, parks, graveyard, lake shore, walkway, forest edge
  and inside gun shop, police HQ, school, hospital, diner, warehouse, farm,
  kennel and Houses A/B/C). Pickups: unique little part models (plates+pipe /
  copper spool / 3 silver bars), BillboardGui with name + "+1 - CLICK TO
  COLLECT", ClickDetector 11 studs, hide parts + respawn timer.
- Zombie drops in killZombie -> `State.craftingOnZombieKilled(zombie, player,
  position)`: regular/mutant kills roll one material: <1.5% silver, <6% copper,
  <15% metal (so 1.5 / 4.5 / 9%, 15% total; measured over 200k rolls: 1.50 /
  4.46 / 8.90); bosses always add 3 metal + 2 copper + 2 silver. Floating
  "+N METAL/COPPER/SILVER" text at the kill position.
- Recipes (`State.TRAP_DEFS` / `State.TRAP_ORDER`, costs in wood / fuel cans /
  metals, per-recipe carry caps):
  - **Bear Trap** - 2 wood + 2 metal, max 5, 42 damage + 2.6s root on first
    zombie within 2.6 studs (floor check 2.5), arms 0.5s, life 75s; bosses take
    42 and are not rooted. Jaws snap shut and trigger pad turns red, 1s cleanup.
  - **Landmine** - 2 metal + 1 copper + 1 fuel, max 5, arms 1.5s, triggers at
    2.9 studs, 90s life; reuses `explode(owner, pos + 0.5, 1, { blastRadius = 9,
    blastDamage = 150, projectileColor = ... })` -> 150 centre / 52.5 edge,
    every zombie in 9 studs, never players; blinking red bulb + prongs.
  - **Tesla Coil** - 2 metal + 2 copper + 1 silver, max 3, arms 1s, life 25s,
    every 0.9s zaps up to 3 nearest zombies within 15 studs (floor 3) for 30
    each, cyan `fireTracer` arcs twice per target + `SFX.poisonFire` hum; base,
    pole, 3 copper rings, neon orb + PointLight.
  - **Sentry Turret** - 3 metal + 2 copper + 2 silver + 1 fuel, max 2, arms
    0.8s, life 30s, tracks nearest zombie within 34 studs (floor 3), fires
    every 0.36s for 24 damage (66.7 DPS) with tracer + `SFX.turret`, idles with
    a slow scan; base, post, head, red eye, twin barrels.
  - Bear / Tesla / Sentry use `damageZombie(..., owner, true)` (quiet hit
    markers, kills still credited); Landmine uses explode (normal feedback).
    `State.trackStat(owner, "trapsTriggered", 1)` on bear/mine triggers and
    `"crafted"` on each craft (no challenge definitions reference them yet, so
    they simply accumulate in lifetime stats; `crafted`, `roadkills` also saved
    as counters).
- Placement: client PLACE row sends `("place", trapId, lookVecXZ)` using the
  camera's flattened LookVector; server `State.trapPlacementPoint(player,
  direction)` uses that direction (falls back to character facing), raycasts a
  wall 3.4 studs at chest height (wall shortens reach), then raycasts down from
  6 studs up at 3.7 studs ahead, requires ground within 6 Y, normal.Y >= 0.55,
  inside map bounds, not lobby, not downed. `State.placeTrap` checks the
  per-player kit count, **5 active traps max per player**, a separate 0.6s
  `State.placeCooldown`, and 2.4-stud minimum spacing from other live traps,
  then spawns the entity via `State.spawnTrapEntity` and decrements the kit.
- One 0.1s trap loop owns `State.activeTraps`: removes dead entries, pops and
  notifies `<NAME> EXPIRED` on lifetime expiry, otherwise calls `trap.update`
  (arming, trigger scans, tesla zaps, sentry aim/shots, pulses). Bear trap
  marks dead and destroys its model after 1s; Landmine/Tesla/Sentry trigger
  or expire immediately. PlayerRemoving destroys owned live traps and clears
  all new per-player state.
- Crafting bench UI built by `State.createCraftPanel(gui)` inside makeHUD (saved
  as `State.hud[player].craft`): 0.62 x 0.86 panel, ZIndex 30, header
  "CRAFTING BENCH", X (`CraftClose`), material summary line
  `WOOD n  FUEL n  METAL n  COPPER n  SILVER n`, 4 recipe buttons
  `CraftRow_<id>` (title "NAME (owned/max)", state CRAFT / NEED n X / FULL,
  description, cost right-aligned), 4 `PlaceRow_<id>` buttons ("NAME xN",
  PLACE / CRAFT ONE), footer hint. Refresh via `State.refreshCraftUi(player)`
  on open/craft/place/pickups/load and a 0.4s loop while the server-side
  `State.craftOpen[player]` flag is true (set by CraftAction `open`/`close`/
  `place`; closing the panel, placing, or opening the map sends close so the
  loop never refreshes stale panels).
- HUD: materials label now reads `WOOD n  FUEL n  METAL n  COPPER n  SILVER n`;
  new clickable `CraftLine` directly under MODS ("CRAFT [C] - TRAPS, MINES,
  COILS & TURRETS"); bottom hint line adds `C CRAFT - N MAP`; mobile hint
  updated (`TAP CRAFT LINE = CRAFT - TAP COMPASS = MAP`). WeatherInfo badge
  moved down to y 0.414 and now hides while the map, craft panel, challenge
  board or mod panel is open.
- Client controls: top-level refs `overheadMapActive`, `mapToggleRef`,
  `craftPanelRef` + `overheadMapOpen()`, `craftPanelOpen()`,
  `toggleCraftPanel()`; guards in `tryFire` and the MouseButton1 InputBegan
  (plus existing Downed guard); C toggles crafting (closes map / challenge
  panel / mod panel when opening), N toggles the map. Craft wiring block waits
  for `CraftAction` / `CraftPanel` / `CraftLine` and connects `CraftClose`,
  4 craft rows, 4 place rows.
- Persistence: `materials` (metal/copper/silver clamped 0..99), `traps`
  (clamped to each recipe max), `crafted`, `roadkills` saved in savePlayer and
  validated in loadPlayer. Materials and crafted traps survive death (only the
  gun loadout / ammo reset on death); old saves without the fields start empty.
  Live placed traps and pickup respawn timers are session-only.

**Balance notes**
- Roadkill: 12+ speed for 40-110 damage (bosses 38 max, juggernaut ~60 max,
  regular zombie 60 HP dies at 19+ speed); one hit per zombie per 0.55s; fuel
  burn unchanged.
- Traps: Bear Trap 42 + 2.6s root (2 wood + 2 metal, max 5) - a cheap chokepoint
  tool; Landmine 150/9 is rocket-scale but static, single-use and needs copper +
  fuel (max 5); Tesla Coil 33.3 DPS per target up to 100 DPS for 25s (max 3);
  Sentry 66.7 DPS for 30s (max 2, most expensive recipe). Only 5 active traps
  per player prevents minefield spam. Starter fort pile + wood pile already
  funds one Bear Trap to teach the loop.
- Materials: metals cap at 99; world pickups respawn 70-110s; kill drops 15%
  total; boss bundle 3/2/2.

**Tests / verification**
- `luau-compile` clean for server + client. `luau-analyze` (no definitions)
  reports only the usual standard Roblox globals; zero new top-level `local`
  lines in the server diff (everything new lives in one `task.spawn(function()
  ... end)` block before BOOT).
- `test_v56.luau`: **95 checks pass** (recipe costs / cap limits / material cap
  99, cost text, trap constants + timings, bear boss no-root, tesla 3-nearest
  range/interval picks, landmine edge 52.5, sentry DPS 66.7, 5-active trap cap,
  roadkill damage curve + boss + armor math, oriented box at yaw 0 and 90,
  speed gate, 0.55s cooldown, 200k-roll drop distribution, map worldToPx
  transform / uniform scale / label bounds / arrow heading, save clamps for
  materials + traps including old saves).
- `check_v56.py`: all source checks pass (CONFIG / State fields, killZombie
  drop hook, vehicle roadkill hook, stun branch ordering, BOOT map build +
  remotes, HUD CraftLine / materials / hints, save-load-cleanup-setup, 47
  pickup calls counted 15/15/17 with bounds + allowed topY + no duplicates,
  recipe/trap/roadkill/map-data block tokens, floorY checks, client refs /
  keys / guards, craft panel wiring names, compass MapLink, badge y 0.414,
  map block tokens). All older sims (`test_*` v48-v55 + weather/explosives) and
  source checks (`check_ammo_boxes`, `check_challenges`, `check_index`,
  `check_explosives`, `check_weather_hp`) still pass.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**~954 KB**).
- README: v56 status, intro, 7 new controls-table rows, 5 new controls bullets,
  badge moved under CRAFT line, three new sections (Overhead map; Crafting,
  materials & traps; Roadkill), saved-progress fields, tips 49-51, tuning
  bullet, project layout, roadmap, known limits.

**Not playtested in Studio** - things a human should eyeball first: map label
readability at small phone sizes, panel button clicks while the first-person
mouse is locked, trap placement distance/height (3.7 studs ahead), pickup
positions inside buildings (some sit 1.5-3 studs from walls), and roadkill feel
(12 speed gate, crunch frequency, kill pop-up).


### 2026-12-19 - v57: Weapon tiers + restocking gun racks (no more flamethrower in the first 5 minutes)

Owner asked to make guns a bit harder to find ("in the first 5 minutes you
could prob find a flamethrower") and for guns to be able to spawn over time.
Read as: strong guns gated behind surviving in the current run, gun racks
finite with a timed respawn (countdown on the billboard), and supply-drop gun
rolls limited to the opener's unlocked tiers.

**1. Weapon tiers (server block "WEAPON TIERS + GUN RACK RESTOCK (v57)" right
before BOOT, inside one `task.spawn(function() ... end)` so no new top-level
locals)**
- `TIER_TIMES = { 0, 180, 360, 600, 900 }` (0:00 / 3:00 / 6:00 / 10:00 / 15:00)
  and `TIER_NAMES = { "SCAVENGER", "SURVIVOR", "HUNTER", "VETERAN", "LEGEND" }`.
- `WEAPON_TIER` maps all **27** weapons (21 guns + 3 melee + 3 throwables):
  - **T1 Scavenger (0:00, free):** pistol, smg, magnum, shotgun, axe, bat,
    spikedbat, shuriken, dagger (9).
  - **T2 Survivor (3:00):** rifle (Battle Rifle), viper, autoshotgun, molotov (4).
  - **T3 Hunter (6:00):** sniper, carbine, crossbow, lmg (4).
  - **T4 Veteran (10:00):** flamethrower, minigun, frostcannon, grenadelauncher,
    tesla (5).
  - **T5 Legend (15:00):** railgun, rpg, plasma, rocketpod, doomsday (5).
- Unlock source is the **current run's survival timer** (`State.survivalStart`,
  the same clock as `TIME SURVIVED`), so dying or sitting in the lobby returns
  you to tier 1; leaving mid-run and rejoining resumes the timer and tier.
- Helpers: `State.weaponTierOf(id)`, `State.currentWeaponTier(player)` (returns
  tier + seconds), `State.weaponTierCheck(player, weaponId)` (allowed, or reason
  "TIER 4 - SURVIVE 10:00 IN ONE RUN (YOU: 2:14)") and
  `State.gunTierLabel(weaponId)` ("FREE - CLICK TO TAKE" for tier 1,
  "TIER n - SURVIVE m:ss IN ONE RUN" for tiers 2-5).
- Result: in the **first 5 minutes** (0:00-4:59) only tiers 1-2 can be taken;
  the earliest a Flamethrower can be taken is **10:00 survived** (and only if a
  flamethrower rack is stocked); Railgun / RPG / Plasma / Rocket Pod / Doomsday
  need 15:00. Each new tier is announced once per run:
  `TIER 4 VETERAN UNLOCKED (10:00 SURVIVED) - NEW GUNS IN RACKS & DROPS` + a
  jingle (`SFX.atPlayer(player, "levelUp", 0.55)`), tracked in
  `State.weaponTierNotified[player]` (reset when the tier drops; a resumed run
  at 10:05 announces tier 4 straight away; cleanup in PlayerRemoving).

**2. Finite gun racks with timed restock ("guns spawn")**
- `makeGunRack` now keeps a record per rack in `State.gunRacks`: weapon id /
  name, billboard `sub`, display model from `buildGunDisplay`, `baseText`,
  `baseColor`, `ready`, `readyAt`, `lastWait` / `lastLock` throttle tables.
- Billboard base text comes from `State.gunTierLabel` (tier 1 racks unchanged
  "FREE - CLICK TO TAKE"; tier 2+ racks show their requirement).
- Clicking a rack now:
  1. If `not rack.ready`: shows `<NAME> RESTOCKING - m:ss LEFT` (throttled 1.2s
     per player) and returns.
  2. Runs `State.weaponTierCheck`; if locked, shows
     `<NAME> LOCKED - TIER n - SURVIVE m:ss IN ONE RUN (YOU: m:ss)` (throttled
     0.8s per player) and leaves the rack alone.
  3. Calls `acquireWeapon(player, weaponId, true)` (`noDrop = true`).
  4. Only if that returns **true** (gun added, weaker slot replaced, or a
     throwable bundle refilled) does the rack empty: `ready = false`,
     `readyAt = now + CONFIG.gunRackRespawn` (**150s = 2:30**), display hidden
     via `rack.display.Parent = nil`, label becomes grey
     `TAKEN - RESTOCKS IN 2:30`, small coin SFX.
- A 0.25s restock loop counts the label down (`TAKEN - RESTOCKS IN 2:29` ...)
  and at `readyAt` re-parents the display to workspace, restores `baseText` /
  `baseColor` and marks the rack ready again. Racks are independent.
- `acquireWeapon(player, weaponId, noDrop)` now returns a boolean: `false` for
  invalid id, "ALREADY CARRY ..." (non-throwable) and "SLOTS FULL - LEFT ...
  (WEAKER ...)"; `true` for ADDED, DROPPED ... ADDED, and throwable REFILLED.
  The refused-weaker branch only spawns a loose pickup when `noDrop` is false
  (supply drop / dropped gun pickups keep old behavior); rack clicks leave the
  weaker gun on the rack with no duplicated pickup.
- 32 gun racks are built in the world, all mapped to valid tiers.

**3. Supply drops respect tiers**
- `openSupplyDrop` (55% gun branch) now computes `tier = State.currentWeaponTier(player)`
  and builds a `pool` from `SUPPLY_GUNS` where `State.weaponTierOf(id) <= tier`
  (fallback smg/magnum/shotgun), then rolls `pool[math.random(#pool)]`.
- Pool sizes by tier: **7 / 14 / 21 / 28 / 33** of the 33 entries. Tier 1 pool =
  smg x2, magnum x2, shotgun x3 (so the first drop at 1:30 and any drop before
  3:00 can give only those); tier 2 adds rifle x3, viper x2, autoshotgun x2;
  tier 3 adds sniper x2, carbine x2, crossbow, lmg x2; tier 4 adds
  flamethrower x2, minigun x2, grenadelauncher, frostcannon, tesla; tier 5
  adds railgun, rpg, plasma, rocketpod, doomsday. Flamethrower chance is 0
  through tier 3, 2/28 at tier 4, 2/33 at tier 5; Doomsday only appears at
  tier 5 (1/33).
- Player-dropped guns (G / slot replacement), teammate hand-offs and jeep cargo
  stay un-gated so co-op sharing still works.

**Balance summary**
- 0:00-2:59: only tier 1 (SMG, Magnum, Shotgun, melee T1, Shuriken, Throwing
  Knives) from racks/drops + pistol start.
- 3:00-5:59: tier 2 joins (Battle Rifle, Viper SMG, Auto Shotgun, Molotov).
- 6:00-9:59: tier 3 joins (Sniper, Assault Carbine, Crossbow, LMG).
- 10:00-14:59: tier 4 joins (Flamethrower, Minigun, Frost Cannon, Grenade
  Launcher, Tesla Rifle).
- 15:00+: tier 5 joins (Railgun, RPG, Plasma Rifle, Rocket Pod, Doomsday Launcher).
- Every successful rack take costs that rack 2:30 of stock; early racks have no
  permanent supply - the player who grabs an SMG leaves it empty for others
  until it restocks.

**Tests / verification**
- `luau-compile` clean for server + client; `luau-analyze` only the usual
  standard Roblox globals; zero new top-level `local` lines in the server diff
  (tier helpers/loops live inside one `task.spawn` block; `makeGunRack` /
  `acquireWeapon` / `openSupplyDrop` edits are inside existing functions).
- `test_weapon_tiers.luau`: **325 checks pass** (27 weapons mapped; tier counts
  9/4/4/5/5; boundary times 179.9/180, 359.9/360, 599.9/600, 899.9/900;
  flamethrower and every T3+ gun locked for all 0..300s; death reset; lock
  reason + billboard label strings; SUPPLY_GUNS 33 entries and pool sizes
  7/14/21/28/33; flamethrower 0/0/0/2/2 in pools; 60,000-roll Monte Carlo at
  tiers 1 and 4 never exceeding the unlocked tier; rack restock state machine
  at 100s -> 250s -> second take 410s, independent racks, refused takes leaving
  racks ready, countdown text format; acquire outcome -> rack consume mapping;
  unlock notification once per tier per run, lobby reset, resumed 10:05 run
  announcing tier 4 once).
- `check_weapon_tiers.py`: all source checks pass (CONFIG `gunRackRespawn = 150`,
  State `gunRacks` / `weaponTierNotified` + cleanup, acquireWeapon returns and
  `noDrop`, makeGunRack tokens, openSupplyDrop filter, no old unfiltered
  `SUPPLY_GUNS[math.random(#SUPPLY_GUNS)]`, tier block values and loops, all 32
  world rack weapon ids mapped, supply pool counts). All older sims (v48-v56 +
  weather/explosives) and source checks still pass.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**~962 KB**).
- README: v57 status / intro / controls bullet, new **Weapon tiers & gun racks
  (v57)** section (tier table, rules, supply pools, co-op sharing), supply
  drops bullet, rewritten **Gun racks** list with tier tags + restock, melee note,
  tips 3/26/31/32/35 updated + new tip 52, tuning bullet, supply-drop tuning
  note, roadmap, known limits.

**Not playtested in Studio** - human check list: rack billboard text fits and is
readable at distance, `TIER 4 - SURVIVE 10:00 IN ONE RUN` lock message on a real
click, restock countdown + display reappearing after 2:30, tier unlock message
timing at 3:00, and supply drop rolls before/after 3:00.


### 2026-12-20 - v58: 2-slot Food & Water Pouch (Z / X or click the slots)

Owner asked for "an extra 2 slots for food and water". Before this, clicking
any food/water pickup consumed it on the spot (or stashed it on a jeep when
full). Now there is a **2-slot provisions pouch** under the hunger/thirst bars.

**What it does**
- **Slots:** two HUD buttons `FoodSlot1` / `FoodSlot2` at the top-left, at
  y 0.274 (x 0.015 and 0.18, 0.155 x 0.032), labelled `[Z] EMPTY` / `[X] EMPTY`
  when empty; filled slots show `[Z] BURGER - EAT`, `[X] WATER - DRINK`, etc.
  (gold text/stroke for food, blue for drinks/soda, grey empty).
- **Storing:** clicking a **burger, canned food, soda or water bottle** in the
  world now puts it in the first empty pouch slot (no longer eats immediately)
  with message `STORED WATER IN FOOD SLOT 2 - PRESS X OR CLICK THE SLOT TO
  DRINK` + a floating "STORED - SLOT 2" tag. Medkits are **not** pouch items -
  they keep the old instant-heal / jeep behavior.
- **Using:** press **Z** (slot 1) or **X** (slot 2), or click / tap the two
  slot buttons; `FoodAction` RemoteEvent -> `State.useFoodSlot(player, 1|2)`.
  Eating/drinking applies the item's normal heal/hunger/thirst, clears that
  slot, floats the gain above the head (`+30 HP  +30 FOOD`) and notifies.
- **Never wasted:** `State.applyFoodItem` checks usefulness first (hurt,
  hungry or thirsty for what the item provides). If full, the item stays in
  the slot (`YOU'RE FULL - KEEPING BURGER IN FOOD SLOT 1`). A refused attempt
  still starts the 0.25s `State.foodUseAt` guard; empty slots answer `FOOD SLOT
  1 IS EMPTY - CLICK FOOD OR WATER IN THE WORLD TO STORE IT`; downed players
  get `YOU ARE DOWN - WAIT FOR A REVIVE` and can't consume.
- **When both slots are full:** clicking a world food/water pickup you need
  right now still eats/drinks it immediately (old behavior); if you don't need
  it, it tries the nearby jeep stash (24 studs, 10 item cap) as before; with no
  jeep you get `FOOD POUCH IS FULL - PRESS Z / X OR CLICK A SLOT TO EAT OR
  DRINK FIRST` (medkits still say `YOU'RE FULL - NO JEEP NEARBY TO STORE IT`).
- **Jeep cargo is unchanged:** clicking a jeep while hurt/hungry/thirsty still
  feeds you the most useful stored item; storing extra world food on the jeep
  now happens once the pouch is full and you don't need the item.
- **Saving:** `foodSlots = { id or "", id or "" }` added to `savePlayer` /
  `loadPlayer` (only burger / soda / beans / water accepted; old saves without
  the field start empty). The pouch survives death like materials/traps; only
  the run's guns/ammo reset.

**Code layout**
- Server block "FOOD & WATER POUCH (v58)" just before BOOT: wrapped in
  `task.spawn(function(foodEvent) ... end, Instance.new("RemoteEvent"))` so
  there are no new top-level locals. `State.FOOD_SLOT_ITEMS = { burger, soda,
  beans, water }`, `State.FOOD_SLOT_COUNT = 2`; `State.foodSlotTable`,
  `State.storeFoodSlot`, `State.applyFoodItem`, `State.useFoodSlot`,
  `State.foodHandleAction`; RemoteEvent `FoodAction` ("use", 1|2). State gains
  `foodSlots = {}` and `foodUseAt = {}` (cleaned in PlayerRemoving; tables
  created in setupPlayer).
- `makeFood` click handler: calls `State.storeFoodSlot` first; when it returns
  nil, runs the old eat/drink path plus the pouch-full message.
- `makeHUD`: two slot TextButtons; left column shifted down to make room -
  Materials y 0.296 -> **0.316**, ModsLine 0.338 -> **0.356**, CraftLine
  0.372 -> **0.390**; client `WeatherInfoGui` badge 0.414 -> **0.428**; bottom
  HUD hint adds `Z / X EAT & DRINK`; `State.hud[player].foodSlots` stores the
  two slot UI records and `updateHUD` redraws labels/colors from
  `State.foodSlots[player]` every 0.2s.
- Client: `foodEvent` upvalue; HUD wiring block waits for `FoodAction`, wires
  `FoodSlot1` / `FoodSlot2` Activated to `use` 1 / 2; `InputBegan` handles
  `Enum.KeyCode.Z` -> `use 1` and `Enum.KeyCode.X` -> `use 2`; mobile hint
  updated to mention `TAP FOOD SLOTS = EAT / DRINK`.

**Tests / verification**
- `luau-compile` clean for server + client; `luau-analyze` only the usual
  standard Roblox globals; zero new top-level `local` lines in the server diff.
- `test_food_pouch.luau`: **44 checks pass** (2-slot capacity, first-empty
  order, medkit/non-food rejected, full pouch keeps contents; effects for
  burger/soda/beans/water incl. heal caps, hunger/thirst clamps, full refusal,
  water refused when only hunger is low, dead players blocked; `useFoodSlot`
  clears only on useful use, keeps item when full, 0.25s cooldown incl. after
  refused attempt, empty-slot handling; save/load clamps for both slots, old
  saves empty, medkit/junk/extra slots rejected).
- `check_food_pouch.py`: all source checks pass (State fields + cleanup,
  save/load/setup, food handler order + pouch messages, HUD button names /
  positions / shifted column / no old y values, updateHUD labels, pouch block
  tokens including 0.25s cooldown and excluded medkit, client `foodEvent`, Z/X
  key handlers, FoodSlot1/2 wiring, mobile hint, badge y 0.428). Updated
  `check_v56.py` badge-y assertion to 0.428. All older sims (v48-v57 +
  weather/explosives) and source checks still pass.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**~972 KB**).
- README: v58 status/intro/controls table + bullet, rewritten **Food and
  water** section with pouch column + rules, Hunger section note, saved
  progress (`foodSlots`), tip 5 + new tip 53, tuning bullet, roadmap, project
  layout, known limits (2 slots, 4 allowed items, downed block, full-pouch
  behavior).

**Not playtested in Studio** - quick human checks: click a burger and water
pickup (slots should fill with `[Z] BURGER - EAT` / `[X] WATER - DRINK` and
the pickups hide/respawn in 45s), press Z/X while hurt or hungry (item used,
gain floats above head), press Z at full bars (item stays), and confirm the
left HUD column + weather badge still line up without overlap on phone/desktop.

### 2026-12-20 - v59: Car seat + steering fix, quieter world text with smaller building signs, house loot cap + lootable closets (guns / medkits / bandages)

**From playtest feedback**
- The avatar looked like it was standing on the car instead of sitting, and driving controls felt reversed (S forward, A acting like D, W like S).
- Remove floating text from items (everything that is not a building) and make the building text smaller.
- Reduce loose loot to roughly 3 items per house.
- Add closets to houses that mostly contain guns, or medkits / bandages.

**Car seat + steering fix**
- Root cause: a Roblox `Seat` / `VehicleSeat` sitter faces its local **-Z** (`LookVector`), while the car model's nose is local **+X** (front bumper, headlights and windshield at +X, cargo box and spare tyre at -X). The old seat was square with the car, so the driver sat sideways across the cabin (reading as standing) and every driving input felt turned 90 degrees. Steering also subtracted `steer`, while `VehicleSeat.Steer` is +1 for A (left) and -1 for D (right) and positive yaw turns the nose left.
- `makeVehicle` seat CFrame is now rotated `CFrame.Angles(0, -math.rad(90), 0)` so the sitter faces the car nose (+X), and lowered into the cabin: jeep `CFrame.new(-0.15, 2.15, 0.45)` (was `(0.45, 2.45, 0.45)`), car `CFrame.new(-0.15, 1.95, 0.50)` (was `(0.15, 2.35, 0.55)`). Everything else about the vehicle body / wheels / seat size is unchanged.
- `driveClick` re-applies `hum.Sit = true` right after `vehicle.seat:Sit(hum)` so the seated pose sticks. Entering now shows the tank: `DRIVING - TANK 42% - W/S GO + REVERSE, A/D STEER, SPACE TO HOP OUT`; out-of-fuel enter message unchanged.
- Vehicle heartbeat in the main loop: steering is now `vehicle.yaw += steer * vehicle.turnRate * delta * math.min(1, math.abs(vehicle.speed) / 12) * (vehicle.speed >= 0 and 1 or -1)`. Confirmed `forward = (cos yaw, 0, -sin yaw)` is +X at yaw 0 and +yaw turns it toward -Z (left); reversing flips the steering factor like a real car. W/S throttle logic was already correct (+1 forward, -1 reverse at half speed) and is untouched - it only felt wrong because the driver faced sideways.
- Because the floating fuel label is gone, the heartbeat now tells the driver `OUT OF FUEL - REFUEL AT THE FUEL TANK WITH A FUEL CAN` when the tank crosses to 0 while driving.

**Quieter world text (items unlabelled, smaller building text)**
- `makeSign` (all town building boards + info boards):
  - Building names are shown again, small: billboard `150-220 x 36` (width = `clamp(width * 9 + 40, 150, 220)`), `MaxTextSize = 19`, `MaxDistance = 150` (old labels were `300 x 70`, max 34 px, 320 studs; building names had been hidden entirely since the earlier clutter pass).
  - The four info boards (`withText = true`: FORT ZOMBIE, HOW TO PLAY, NEIGHBOURHOOD MAP, lobby "YOU DIED" sign) now wrap text in a compact `280`-wide card, `46` tall for a short single line or `100` tall for multi-line / long text (`#text > 40`), `TextWrapped = true`, `MaxTextSize = 18` (down from 34 px).
- Bunker wall signs (`bunkerSign` in `buildBunker`) shrunk from `width * 34 x 62`, max 28 px to `clamp(width * 22, 90, 230) x 42`, max 17 px.
- Detached 13 item / loot / station / vehicle `BillboardGui`s by removing their `Parent = ...` line (the GUI + labels are still built and populated, so existing `sub.Text` / `Enabled` updates in rack restock and ammo respawn timers do not break - they are simply never parented, so nothing renders):
  1. dropped guns (`dropWeaponPickup`), 2. supply drop (`spawnSupplyDrop`), 3. food / water / medkit pickups (`makeFood`), 4. flashlights (`makeFlashlightPickup`), 5. cash stashes (`makeCashStash`), 6. gun racks (`makeGunRack`), 7. fort water cooler (in `buildWorld`), 8. vehicle fuel / cargo label (`makeVehicle`), 9. wood / fuel pickups (`State.makePickup`), 10. mod cases (`State.addModPickup`), 11. mystery notes (`State.addNote`), 12. ammo boxes (`State.addAmmoBox`), 13. Scrap Metal / Copper / Silver pickups (`State.makeMaterialPickup`).
- Still lettered / visible: building signs + 4 info boards, lobby shop pads, bunker wall signs, the physical leaderboard, health bars (doors, planks, bosses, machines, downed, revive), player titles, finale world signs, and short floating pop-ups (`floatingText` / `popEffect`).
- Click feedback kept as messages: `acquireWeapon` (already carry / slots full), locked rack reason, rack restocking countdown, ammo +N / full, cash, pop-up gains, etc. No click handlers were removed.

**House loot cap (roughly max 3 loose items per house)**
- `furnishHouse` now places at most **2 food / water items** on the table (original `foods` first, falling back to `water` then `beans` until 2 picks, spaced 3.2 studs apart) plus the cash stash when `cashAmount > 0` = **2-3 loose pickups per house**. Removed: the extra water duplicate, the flashlight side table + pickup, and the wood pickup that used to spawn in every house.
- `addUpstairs` no longer spawns the medkit, soda, cash stash or flashlight on the Two-Story House landing (decor only; signature kept for the existing call).
- Moved 11 extra pickups that sat inside Houses A / B / C just outside their front yards / fronts (all still within normal reach; House A/B items sit at z 27.5, 1.5 studs past their north porch edge at 26; House C items sit at z 52, 2 studs south of its porch front at 54 so they are NOT buried under the porch deck):
  - Mod cases: Hollow Point `(-47.5, 27.5)`, Foregrip `(219.5, 27.5)`, Compensator `(-121, 52)`.
  - Fuel cans: `(-64, 27.5)`, `(236, 27.5)`.
  - Materials: metal `(206, 27.5)` and `(-35, 27.5)` (clear of the streetlight at `(-40, 27)`), copper `(-126, 52)`, silver `(-32, 27.5)`, `(228, 27.5)`, `(-104, 52)`.
- Counts unchanged: 47 material pickups, 17 mod cases, 10 fuel cans, 7 fixed / Hardware Store wood pickups, 45 ammo boxes. Houses now hold at most 3 loose pickups each (8 houses: Cabin 3, Two-Story 2, Trailer 3, Farmhouse 3, Mansion 3, House A 3, House B 3, House C 3).

**House closets + bandages**
- `CONFIG.closetRespawn = 150` (2:30), `CONFIG.bandageHeal = 25`; `State.closets = {}` holds every closet.
- New `task.spawn(function() ... end)` block "HOUSE CLOSETS + BANDAGES (v59)" just before BOOT (no new top-level locals): `State.makeCloset`, `State.closetClick`, `State.buildClosets`, plus local helpers `pickGunForTier`, `lootName`, `clearLootVisual`, `makeLootVisual`, `setDoorAngle`, `swingDoors`.
- **Model:** anchored dark-wood wardrobe (`ClosetPlinth`, `ClosetBack`, `ClosetSideL/R`, `ClosetShelf` at y 4.15, `ClosetRod`, `ClosetTop`, `ClosetCornice`), two hinged doors with brass handles, 5 `ClickDetector`s (distance 9) on doors, plinth, back panel and shelf. No BillboardGui / label. 5.8 studs wide, ~7.2 tall, 2.1 deep.
- **Placement:** `State.buildClosets()` runs in BOOT right after `buildWorld()`, loops `State.buildings` with `house == true` (8 per server: 5 random house types + Houses A / B / C). Stands against the inside of the door wall (no side windows there), in the corner to the left of the 8-stud doorway: x centred between the west wall inner face (`box.innerMinX - 1.1`) and `centreX - 4`; z 0.02 off the inner face of `box.doorZ`; rotated +90 degrees on Y for a north door (House A / B) so it faces into the room, -90 for south doors. Clear of the table (3 studs behind centre), doorway, cash stash and the UNKNOWN's window peeks.
- **Reveal (click 1):** doors swing open 1.95 rad over 8 steps of 0.025s and one loot appears on the shelf + gold `FOUND: ...` popup + notify:
  - **60% gun** - `pickGunForTier(player)` picks from `CLOSET_GUNS` (the 20 non-pistol guns) filtered by `State.weaponTierOf(id) <= State.currentWeaponTier(player)` (pool 3 / 6 / 10 / 15 / 20 at tiers 1-5). Gun display is `buildGunDisplay` at local `(1.05, 5.0, 0)` with **no** 90-degree turn (guns are modelled along local Z, which is the 5-stud shelf width) and `model:ScaleTo(0.5)` so even the 6.27-stud sniper and 3.3-stud-wide crossbow fit inside the 1.7-deep cubby without poking through the doors.
  - **25% medkit** - box + red cross model. Click 2 heals +60 HP (capped at max).
  - **15% bandage** - rolled bandage model. Click 2 heals `CONFIG.bandageHeal` (+25 HP, capped at max).
- **Taking (click 2):**
  - Medkit / bandage stay in the closet when the player is at full health (`YOU'RE NOT HURT - ... STAYS IN THE CLOSET`); downed players cannot click.
  - Gun -> `acquireWeapon(player, loot.id, true)` (no ground drop for a weaker refused gun): added, replaces weakest when full, or stays in the closet when refused. If the opener already carries the revealed gun, it never soft-locks: `pickGunForTier(player, exclude)` rerolls from unlocked guns not carried (message `ALREADY CARRY X - CLOSET NOW HOLDS Y! CLICK AGAIN TO TAKE IT`) or swaps to a medkit when every unlocked gun is carried.
  - On success: loot visual cleared, state `empty`, `restockAt = now + CONFIG.closetRespawn`, doors swing shut, coin SFX. Empty clicks report `CLOSET EMPTY - RESTOCKS IN m:ss` via `formatDuration`.
- Session-only: no save fields added; restock uses `os.clock()` and resolves lazily on click.
- `bandage` is not an inventory item: it is a closet heal (+25 HP) represented by the bandage shelf model and message.

**Tests / verification**
- `luau-compile` clean for server + client.
- `luau-analyze`: server + client only the standard Roblox globals (`CFrame`, `Vector3`, `Color3`, `Enum`, `Instance`, `UDim2`, `workspace`, etc.) plus the existing "code too complex / inference failed" downstream type noise from untyped Roblox globals; no new unknown globals.
- Zero new top-level `local` lines on the server (closet logic + constants inside `task.spawn(function() ... end)`; CONFIG / State fields only; `makeSign`, `furnishHouse`, `addUpstairs`, `makeVehicle`, `bunkerSign`, pickups and the Heartbeat vehicle block edited in place).
- `test_v59.luau`: **451 checks pass** - seat LookVector matches nose at yaw 0 and arbitrary yaw (old seat 90 degrees off), A=-Z(left) / D=+Z(right) with new `+=` steering (old `-=` turned A right), reverse steering flip, W forward / S reverse half speed; 8-house loot budget (2-3 loose items, exact picks); closet distribution 60 / 25 / 15 over 200k rolls (60.07 / 25.04 / 14.89), gun pool sizes 3 / 6 / 10 / 15 / 20 with tier ceilings, state machine (open -> take / keep -> empty -> restock at 150s, countdown text), medkit +60 cap, bandage +25 cap, full-HP keeps, doors swing; sign boxes (building 150-220 x 36 / 19 px, short info 280 x 46, multi-line / long 280 x 100 / 18 px, bunker 230 x 42 / 17 px); closet fit math for every house width; gun cubby fit at 0.5 scale; duplicate reroll exclusions and medkit fallback.
- `check_v59.py`: all source checks pass - seat/steering/messages, makeSign sizes + only 4 visible billboard parent sites (floatingText, makeSign, makePad, bunkerSign), 13 detached item labels with expected owners, 8 residential houses, 124 material / mod / fuel / wood / ammo calls none inside Houses A / B / C, moved pickup coordinates + old lines gone, closet block tokens + no billboard, no 90-degree gun rotation + single `ScaleTo(0.5)`, duplicate reroll, BOOT hook.
- Older suites still pass: `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72; `check_food_pouch.py`, `check_weapon_tiers.py`, `check_v56.py`, `check_weather_hp.py` all pass unchanged.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**988.9 KB / 1,012,617 bytes**); the .rbxlx source contains the closet block, `ScaleTo(0.5)`, `vehicle.yaw += steer`, duplicate reroll and detached label code.
- README: v59 status + intro, controls table, highlight bullets, weapon-tier / rack wording, landmark + random house tables, new **House closets, quieter world text & the v59 car fix** section, water / jeep / vehicle / fuel / wood / flashlight / rack / mod-case / melee / ammo sections, saved-progress session-only note, 4 new tips (54-56), tuning (CONFIG, buildBuilding makeSign, vehicles, full v59 block), roadmap + 3 known-limits bullets.

**Not playtested in Studio** - quick human checks:
1. Click a car and a jeep: the avatar should sit inside facing forward through the windshield. W drives forward, S reverses, A turns left, D turns right; entering shows `DRIVING - TANK n% ...`.
2. Glance around town: no text over food, ammo crates, mod cases, materials, cash, fuel, racks, vehicles, supply drops or notes; building signs above doors show small names (and FORT ZOMBIE / HOW TO PLAY / NEIGHBOURHOOD MAP stay readable).
3. Enter Houses A / B / C and one random house: only the table foods (+ cash) remain, and a wardrobe stands against the door wall left of the doorway. Click it twice: doors open, loot appears (gun model on the shelf / medkit / bandage), second click takes it and the doors close; click again to see the restock countdown.
4. Check the closet does not overlap the doorway path, table, cash or house windows, and that the gun model sits neatly on the shelf (not sticking through the doors).

### 2026-12-20 - v60: Overall audio trim (0.75x master gain - about 25% quieter)

**From playtest feedback**
- "Make the volume abit lower." No specific sound named, so the whole mix was lowered evenly with one master gain per script - relative balance between gunshots, explosions, growls, music, wind, rain and thunder is unchanged.

**What changed**
- **Server SFX + boss music (0.75x):** `local MASTER_GAIN = 0.75` added at the top of the `SFX` `do` block and exported as `SFX.masterGain = MASTER_GAIN`. `playAt` now sets `sound.Volume = (volume or 0.7) * MASTER_GAIN`, so every positional sound effect - all 27 gun/melee/throw sounds, explosions (big/mid/grenade), slams, boss and big roars, zombie growls, dog snarls, crow screeches, coins, level-up jingle, turret fire, poison fire - is scaled once at playback. `spawnMechBoss` sets `music.Volume = 0.9 * SFX.masterGain` = **0.675** (was 0.9).
- **Client ambience + weather (0.75x):** `local MASTER_AUDIO_GAIN = 0.75` added just before `windSound` in `Client.client.luau`:
  - Wind: `0.22 * gain` = **0.165** (cave target `0.11 * gain` = **0.0825**).
  - Rain: `(storm and 0.40 or 0.30) * shelter * gain` = **0.225** in rain / **0.30** in a storm, still 40% under a roof or in the cave.
  - Thunder: initial `0.4 * gain` = **0.30**; per-strike `(0.32 + math.random() * 0.16) * shelter * gain` = **0.24-0.36**, still 55% when sheltered.
- **Effective levels:** loudest SFX (sniper, doomsday, big explosion, big slam/roar at source 1.0) now peak at **0.75** instead of 1.0; default `playAt` fallback 0.7 -> **0.525**; ratio new/old = 0.75 for everything. `20 * log10(0.75)` = **-2.50 dB**, a modest, clearly audible drop rather than a drastic cut.
- **No new systems:** no volume slider, no SoundGroup routing, no client input changes and no save shape changes. Tuning is two constants: `SFX` `MASTER_GAIN` (server) and `MASTER_AUDIO_GAIN` (client); setting both to `1` restores v59 levels.

**Tests / verification**
- `luau-compile` clean for server + client.
- `luau-analyze`: server + client only the standard Roblox globals plus the existing generic type-inference noise (no new unknown globals). Server diff adds zero new top-level `local` lines (`MASTER_GAIN` lives inside the existing `SFX` `do ... end` block and is exposed as `SFX.masterGain`); client adds one top-level `MASTER_AUDIO_GAIN` constant.
- `test_audio.luau`: **94 checks pass** - every gun volume scaled to 0.75x, fallback 0.7 -> 0.525, loudest capped at 0.75, ratio preserved for all SFX source volumes, music 0.9 -> 0.675, wind 0.22 -> 0.165 / cave 0.11 -> 0.0825 (still half), rain 0.225 / 0.30 with 40% shelter, thunder 0.24-0.36 with 55% shelter, initial thunder 0.30, gain 1.0 restores old levels, 0.75x = -2.50 dB.
- `check_audio.py`: verifies both source files, every scaling usage, old unscaled lines are gone, exactly two Sound creations on the server (`playAt` + boss music) and three on the client (wind / rain / thunder) all covered, docs updated.
- Older suites still pass: `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, `test_v59` 451; source checks `check_food_pouch.py`, `check_weapon_tiers.py`, `check_v56.py`, `check_weather_hp.py`, `check_v59.py` all pass.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**989.5 KB / 1,013,282 bytes**); place source contains both gain constants and all scaled volume lines.
- README: status + intro (v60), highlight bullet "Audio trimmed (v60)", Mech boss music volume 0.675, weather rain/thunder volumes, wind volume, `SFX` tuning note + new "Audio trim (v60)" tuning bullet, roadmap checked item, known-limits audio bullet; playtest range updated to v48-v60.

**Not playtested in Studio** - quick human check: gunshots, explosions, growls, pickups and the Mech music should all feel about a quarter quieter but still clear; rain/thunder/wind should be softer without disappearing. If it is still too loud (or now too quiet), tell me the direction and I'll nudge `MASTER_GAIN` / `MASTER_AUDIO_GAIN` (for example 0.65 for quieter, 0.85 to go back toward the old level).

### 2026-12-20 - v61: Graphics pass (textured world + Bloom, old-growth forest, detailed zombies, hooded/cloaked UNKNOWN)

**From playtest feedback**
- "Can make the graphics for everything like zombies the woods and unknown with better graphics please." No uploaded textures, meshes or audio were added; the upgrade uses Roblox's built-in textured materials (`Grass`, `Asphalt`, `Concrete`, `Glass`, `Wood`, `Ground`, `LeafyGrass`, `Granite`, `Sand`, `Fabric`, `Leather`, `Slate`, `Marble`) plus more shape/detail parts and a gentle Bloom. Gameplay numbers, hitboxes, collision footprints, loot and spawn rules are unchanged.

**World surfaces + lighting**
- In `buildWorld`: Ground is now `Grass` (68, 96, 62); the three roads (MainStreet, SecondStreet, FortRoad) are `Asphalt` (70, 72, 78); Sidewalk strips, BaseFloor and Barriers are `Concrete` (sidewalk colour lightened to 172, 174, 176); the lake is reflective `Glass` (Reflectance 0.22, Transparency 0.1, raised to y 0.17) over a 55 x 0.06 x 35 dark `Slate` `LakeBed` at y 0.01 so no green ground shows through.
- Added `WastelandBloom` (`BloomEffect`, Intensity 0.28, Size 22, Threshold 0.92, stored as `State.bloom`) next to the existing `BloodMoonTint` ColorCorrection - neon eyes, glowing pustules, muzzle flashes, fire, lightning and signs get a soft glow without changing the grey wasteland palette.

**Town nature + North Forest**
- `makeTree`: round `Wood` cylinder trunk (`TreeTrunk`, Shape Cylinder) + four `LeafyGrass` Ball canopy lobes (`TreeCrown` casting shadow, `TreeCrownSideL`, `TreeCrownSideR`, `TreeCrownTop` with colour variation). 5 parts vs the old 2.
- `makeBush`: three overlapping `LeafyGrass` Ball lobes (`Bush`, `BushSideL`, `BushSideR`). `makeRock`: tilted `Granite` boulder (`Rock`, still collides) plus a smaller companion `RockChip` 75% of the time.
- `State.makeForestTree` (North Forest): lower collider trunk `ForestTrunk` is a `Wood` Cylinder (height 0.74 * trunkH, diameter trunkW * 1.04, centre y lowH/2 - 0.3, rooted 0.3 below ground), `ForestTrunkUpper` is a narrower `Wood` Cylinder reaching `trunkH`, and the old two crown boxes became three `LeafyGrass` Ball lobes (`ForestCrown` casting shadows, `ForestCrownSide`, `ForestCrownTop`, random sidelong/top growth, wider layered silhouette). 5 parts vs 3 (+2 per tree). `entry.half = trunkW * 0.5`, `entry.height = trunkH`, model name `ForestTree` and `ForestTrunk` primary part are unchanged, so UNKNOWN trunk-peeking, cave tree clearing and slot avoidance keep working.
- `State.buildNorthernForest`: trail is now `Ground` material (dirt, 88, 72, 54); added flattened `Slate` trail-edge stones (~16), 10 `Wood` Cylinder `FallenLog`s with `LeafyGrass` moss caps, and 12 mushroom clusters (2-3 SmoothPlastic stems + Ball caps, 35% red-capped, the rest tan) in gaps away from the trail. Underbrush raised from 30 to 38 bushes and rocks from 14 to 18.

**Zombies (classic palette kept, textured + detailed)**
- Inside `buildZombieModel`, after the variant branches, a material pass skips boss1/boss2/boss3/doctor/mech/dog/crow and remaps classic parts by colour: `Z_SKIN*` / `Y_SKIN*` / `R_SKIN*` -> `Sand` (grainy organic skin), `ZB_SKIN*` -> `Slate`, `Z_SHIRT` / `ZB_CLOTH` / `Z_PANTS` -> `Fabric`, `Z_SHOE` / `ZB_DETAIL` shoes -> `Leather`, `Eye` and `Mouth` -> `SmoothPlastic`. Existing palette tokens/colours are unchanged.
- New in-function helpers `tilted`, `addEyeGlints` and `dressClassicHumanoid`; new detail palette locals `Z_BLOOD`, `Z_BLOOD_DARK`, `Z_HAIR`, `Z_BELT`, `Z_BRASS`, `Z_COLLAR`, `Z_EYE_GLINT`, `Z_BOIL`, `Z_BOIL_DARK` (all inside `buildZombieModel`, no top-level locals).
- Extras per classic variant (all `detail`-style, CanCollide false, CanQuery false, CastShadow false, registered in `parts`/`colors` so hit-flash still restores their colours):
  - **Normal + Sprinter** share `dressClassicHumanoid`: collar, belt, brass buckle, `HairTop`, `HairBack`, `BrowL/R`, `BloodMouth` smear, `BloodChest` smear, two ribs showing through the front tear, two tiny Neon eye glints (13 parts).
  - **Brute** (12): collar, belt, buckle, hair x2, brows x2, blood smear, two ribs, eye glints.
  - **Runner** (9): collar, belt, buckle, hair x2, brows x2, blood smear, one rib, eye glints.
  - **Crawler** (12): three bone spine ridges, collar rag, blood smear, brows x2, eye glints, four bone claws.
  - **Spitter** (12): collar, belt, buckle, hair x2, brows x2, blood smear, glowing green `AcidDrool`, two ribs, eye glints.
  - **Bloater** (12): four `Boil` balls (Sand), three dark veins, collar, hair, brows x2, blood smear, eye glints.
  - **Stalker** (8): dark Fabric collar/belt + metal buckle, hair x2, two Slate ribs, dim red eye pinpricks (120, 28, 24).
  - **Juggernaut** (15): collar, belt, buckle, hair x2, brows x2, blood smear, three ribs, two bone knuckle plates, eye glints.
  - **Hive Mother** (10): three glowing translucent `BroodGlow` pustules (Neon), collar, brows x2, blood smear, glowing `BroodDrool`, two ribs, eye glints.
  - Total 116 detail definitions across the 10 classic variants (including the shared helper once).
- **Dog**: fur is now `Fabric` (warm browns), nose/collar/paws `Leather`, teeth/fangs/ribs `Marble`; added 2 neck ruffs + 3 back fur tufts and pale eye glints to the existing Neon red eyes. Legs/paws/tail names and geometry used by `State.animateDog` are unchanged.
- **Crow**: feathers are `Fabric` (22-34 blue-black), added `Mantle` + `BreastFeather` layers, a hooked `BeakTip`, Marble talons and eye glints. `Body` / `WingL` / `WingR` / `Tail` names used by `State.updateCrow` are unchanged.
- Bosses (Abomination, Sprint Reaper, Mutant Colossus), The Doctor and the Zombie Mech are untouched apart from picking up Bloom on their neon parts.

**UNKNOWN figure**
- `State.buildUnknownFigure` rebuilt visually while preserving `Root`, `Head` (1.2 x 1.7 x 1.1 Ball), `EyeL/EyeR` (0.34 x 0.15 x 0.1 at the old CFrames), `Smile1-5` (same 5 specs, 2.22-stud crescent), `PrimaryPart = root` and `WorldPivot = baseCF`. Default material is now `Slate` (textured dark shadow) with `Fabric` cloth layers in `clothBlack` (10, 10, 14) and `edgeBlack` (20, 20, 26) details.
- Both poses: `Hood` ball wrapped around the back/top of the head (head face still protrudes 0.165 studs in front), `EyeHaloL/R` (translucent red Neon behind the eye front), `EyeCoreL/R` (pale hot centre in front), and a thin non-colliding `Slate` `ShadowPad` on the ground.
- Stand pose: 8 long fingers hanging from the hands to just above knee level, `CloakBack` + `CloakShredL/R`, `MantleL/R`, four `Spine1-4` ridges on the back, `ShroudL/C/R` strips across the chest.
- Peek pose: 8 splayed fingers pressed forward on the ground, `Shroud1-3` strips hanging under the bowed torso, `ShoulderTuftL/R`, three `BackRidge` plates along the hunched back.
- Existing red PointLights (Brightness 2.4, Range 15) stay on both eyes; the halos/cores and Bloom make them read as two burning red points with brighter centres.
- `State.setUnknownSmile`, the client look check (`FindFirstChild("Head")`), spawn/teleport/peek logic and footprint/cave builders are untouched. `check_variant_colors.py` still matches all palette tokens.

**Tests / verification**
- `luau-compile` clean for server + client.
- `luau-analyze`: server + client only the standard Roblox globals (`CFrame`, `Vector3`, `Color3`, `Enum`, `Instance`, `workspace`, etc.; non-standard unknown globals = 0) plus the usual downstream type-inference noise. Zero new top-level `local` lines on the server (all helpers live inside existing `buildWorld`, `makeTree`/`makeBush`/`makeRock`, `State.makeForestTree`, `State.buildNorthernForest`, `buildZombieModel` and `State.buildUnknownFigure`).
- `test_graphics_v61.luau`: **352 checks pass** - world materials + Bloom range + lake/bed layering, town tree/bush canopy overlap and trunk span, forest trunk overlap / canopy knit / collision radius / shortest-tree canopy clearing UNKNOWN's peeking head (canopy lobes sit at trunkH + 3.3 / 5.25 / 7.1), UNKNOWN hood-vs-face protrusion, halo/core depths, unchanged 2.22-stud smile, stand/peek finger contact, shadow pad, classic material mapping, eye-glint placement on eye faces, blood smear depth ordering, collar/belt fit (including every variant's collar protruding past its torso/head so it is visible), per-variant added part counts, dog collar/tuft checks, crow glint placement, Spitter acid drool touching the mouth, and Hive Mother brood pustules sitting on the outer sac surface rather than buried inside.
- `check_graphics_v61.py`: all source checks pass (materials, Bloom, nature/forest builders, UNKNOWN parts + preserved smile/eye/head specs, zombie helper/material pass/variant details/dog+crow, only valid Roblox material names, docs).
- Older suites still pass unchanged: `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, `test_v59` 451, plus `test_index`, `test_challenges`, `test_finale`, `test_behind_you`, `test_ammo`, `test_unknown_logic`, `check_food_pouch.py`, `check_weapon_tiers.py`, `check_v56.py`, `check_weather_hp.py`, `check_v59.py`, `check_challenges.py`, `check_index.py`, `check_ammo_boxes.py`, `check_explosives.py` (status-line tokens in `check_audio.py` and `check_v59.py` were bumped from v60 to v61).
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1020.2 KB / 1,044,729 bytes**); the .rbxlx source contains Grass/Asphalt/Concrete/Glass/Granite/Wood/LeafyGrass materials, `WastelandBloom`, the three-lobe forest canopy, zombie detail helpers + material pass, and the hood/cloak UNKNOWN parts.
- README: status + intro (v61), highlight bullet, North Forest + Surfaces + Zombies + Nature props bullets, UNKNOWN figure description, new "Graphics pass (v61)" tuning bullet, roadmap checked item, known-limits graphics bullet; playtest range v48-v61.

**Not playtested in Studio** - quick human checks:
1. Day, night and Blood Moon: grass/asphalt/concrete look textured (not noisy), lake reflects softly, and Bloom makes eyes/neon glow without washing out the HUD view.
2. North Forest: canopy looks dense with layered leaves, trunks read as bark; walk the trail past fallen logs and mushrooms; confirm UNKNOWN still peeks cleanly around trunks (collider footprint is the same).
3. Zombies: skin/shirt/trousers/shoes look textured; hair, brows, belts, blood, ribs and eye glints sit on the models (no floating/detached bits); dog/crow still animate properly.
4. UNKNOWN standing, peeking around a tree, at a house window and behind you: hood frames the face, eyes glow red with bright cores, smile appears as before, and it still vanishes when looked straight at.
5. Laptop frame rate: if Bloom or the extra parts feel heavy, say so - Bloom can be lowered/removed in `buildWorld`, and detail counts per variant are easy to trim.

### 2026-12-23 - v62: Item detail pass (every loot pickup rebuilt with layered, textured models)

**From playtest feedback**
- "Make all the items look better" / "with more detail." Every world pickup was rebuilt from a couple of plain blocks into a small multi-part model using Roblox's built-in materials and shapes. No uploaded meshes/textures, no values, costs, timers, save fields, hitboxes or pickup coordinates changed.

**Click / hide logic**
- `makeFood`, `makeCashStash`, `State.makePickup`, `State.addModPickup`, `State.addAmmoBox`, `State.makeMaterialPickup`, `spawnSupplyDrop` and `dropWeaponPickup` now parent their `ClickDetector` to the pickup's **Model** (Roblox's documented Model-level ClickDetector behaviour), so clicking any part of the item collects/opens it. `State.addNote` keeps its detector on `Paper` (all decorations are `CanQuery=false`, so clicks pass straight to the paper).
- Every builder still routes new parts through its `parts` list, so hide-on-collect / restore-on-respawn covers all detail parts. `makeFood` now records `baseAlpha[part]` on creation and restores it on respawn so the Glass water bottle's translucency returns instead of turning opaque.

**Per-item models**
- **Burger** (`makeFood`, 18 parts): Sand bottom bun + top bun + sesame dome, 5 sesame seeds on the dome surface, Slate patty (lowered to overlap the bottom bun and lettuce), 5-lobe LeafyGrass lettuce ring ruffle, tomato slice, melted cheese slice at 0.55 rad with two cheese drips. Ground contact stays -0.475 (`FOOD_LIFT.burger`).
- **Soda** (10): red Metal CanBody, bottom rim, tapered silver neck + top rim, white LabelBand + LabelRing, front red badge + gold `LabelDot`, pull tab + dark tab hole. Contact -0.125.
- **Canned food / beans** (13): silver tin, bottom rim, green label with cream stripes top/bottom, lid + stamped recess, ring pull + tab hole, cream `BeanPlate` with 3 painted beans. Contact -0.075.
- **Medkit** (15): white box, dark-red base band, lid + red trim, raised red cross, metal handle posts + rubber grip, two metal latches, back hinge, front label plate + mini cross. Contact 0; top handle at 1.26.
- **Water** (14): clear Glass shell (Transparency 0.24) with blue Glass `WaterFill` core (0.1), two Glass ribs (0.3), shoulder/neck, cap collar + blue cap + cap top, wrap label with trims, droplet logo + glint. Contact ~0.025; top 1.59.
- **Flashlight** (`makeFlashlightPickup`, 11 + lens PointLight): yellow Metal barrel, flared head, dark bezel, Neon lens at z -1.39 with soft `PointLight` (Brightness 0.55, Range 5.5, Shadows off), tail cap/ring, rubber grip band + 2 yellow ribs, red top switch, side belt clip.
- **Cash stash** (`makeCashStash`, now a `CashStash` Model, 19 parts): three stacked banknote bundles (green / light green) each with two dark note-edge grooves and a cream band, loose top bill with a flattened gold Ball seal, and five gold Metal coins (scatter + one stacked at y 0.13) on the ground beside the pile.
- **Wood pile** (`State.makePickup("wood")`, 14): four stacked Wood / WoodPlanks planks, two cut end-grain pads protruding from the plank ends (x ±1.665), two Fabric rope bands with metal buckles, four nail heads on the top/front planks.
- **Fuel can** (17): red Metal jerry body + base + shoulder, four pressed X-rib bars (front/back), metal handle posts + rubber grip, angled spout (62°) with cap aligned exactly to the spout tip at (-0.25, +1.77), layered front hazard label (plate, mark, droplet) and rear plate + mark.
- **Mod case** (`State.addModPickup`, 29-31 parts): rubber skid + 4 corner bumpers, dark metal body, lid + rear ridge (moved to the back z 0.21..0.51 so it does not bury the holo pad), 4 lid screws, front + side neon slot stripes, 2 latch plates + 2 metal clasps, rear carry handle, holo pad + neon ring, and a 3D slot icon: scope tube + 2 Neon lenses + upright knob (29 total); muzzle tube + 3 baffles + bore tip (30); tilted rubber grip + cap + 2 rings (29); or 3 vertical neon casings + brass Ball tips (31).
- **Note** (`State.addNote`, 27): full sheet with 4 aged border strips, 2 crease lines, curled corner, 2 torn-off pieces, 7 ink lines with a punctuation dot + 2-stroke signature, 2 smudges, fingerprint, yellowed tape, and a 3-part steel paper clip hooked over the top-right edge.
- **Ammo crate** (`State.addAmmoBox`, 21): ribbed olive body (ribs at x ±0.64, outboard of the latch plate), lid + 2 dark straps, neon band wrapping front + sides, latch plate + 2 steel clasps, rubber-grip handle at the rear, and 3 vertical neon cartridges + brass Ball tips on the lid.
- **Scrap Metal** (`State.makeMaterialPickup("metal")`, 14): four tilted plates (Metal, CorrodedMetal, tread DiamondPlate, dark CorrodedMetal) in continuous contact, bent pipe, 2 hex bolt heads, flat 6-tooth cog beside the stack.
- **Copper Wire** (16): two Wood spool ends, five 0.123-thick copper coils (slight overlap) between them, steel hub + axle bolt, 4 rim bolts on the top face, 2 loose wire tails on the ground.
- **Silver Ingot** (11): five Metal bars stacked 2 + 2 + 1, each with a bright bevel strip, Reflectance 0.12/0.18, and a front mint stamp on the top bar.
- **Supply drop** (`spawnSupplyDrop`, 27 parts built from `body.CFrame` so they fall / PivotTo / clean up with the crate): gold DiamondPlate body, reinforced lid, 4 corner guards, mid band, 2 vertical side bands, 2 skid rails ending at -2.05 (matching resting `endY`), 6 side carry-handle parts, front lock housing + Neon latch + 2 lock lights + hazard bar + 2 bolts, rooftop Neon ring + gold core, wrapping gold glow band.
- **Dropped gun**: existing multi-part gun display + new non-querying `DroppedGunHalo` (GOLD Neon Cylinder disc, 2.3 across, 0.03 thick, Transparency 0.72, at groundY + 0.035); ClickDetector parented to the model.
- **Closet loot** (`makeLootVisual`): medkit upgraded to 11 parts (base band, lid, red trim, handle posts + rubber grip, 2 latches, raised cross); bandage roll upgraded to 7 parts (2 Fabric wrap seams, red mark, metal clip, 2 gauze tails).

**Tests / verification**
- `luau-compile` clean for server + client.
- `luau-analyze`: server + client only standard Roblox globals (non-standard unknown globals = 0) plus the usual downstream type-inference noise. Zero new top-level `local` lines on the server (34 helpers live inside the existing item builder functions).
- `test_items_v62.luau`: **188 checks pass** - food contact heights (`FOOD_LIFT`), burger layer order / lettuce-cheese protrusion / sesame positions on the dome, soda/beans/medkit/water stack continuity and label layering, flashlight segment chain + lens/grip/switch/clip fit, cash bundle + coin stacking and ground contact, supply crate lid/corner/skid/lock/handle/marker fit, wood plank stack + rope/buckle/nail/end-grain placement, fuel can body/handle/spout/cap alignment (cap base within 0.01 of spout tip), mod case lid/ridge/holo-pad clearance and all four slot icon stacks, ammo crate body/lid/straps/cartridges/ribs/handles, scrap plate stack + cog teeth mesh, copper spool coil packing between ends, silver 2-2-1 stack + bevel/stamp, note ink above paper / border / clip edge, closet medkit + bandage fit under the 6.28 rod and on the 4.23 shelf, dropped-gun halo thickness/width/transparency.
- `check_items_v62.py`: all source checks pass (helper/part tokens for every item builder, click parents, `baseAlpha` restore, valid Roblox materials only, docs).
- Older suites still pass unchanged: `test_graphics_v61` 352, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, `test_v59` 451, `test_index`, `test_challenges`, `test_finale`, `test_behind_you`, `test_ammo`, `test_unknown_logic`, plus all source checks (`check_food_pouch.py`, `check_weapon_tiers.py`, `check_v56.py`, `check_weather_hp.py`, `check_v59.py`, `check_graphics_v61.py`, `check_audio.py`, `check_challenges.py`, `check_index.py`, `check_ammo_boxes.py`, `check_explosives.py`; status-line tokens in the older checks bumped from v61 to v62).
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1058.0 KB / 1,083,438 bytes**); the .rbxlx source contains all new item builders, Model-parented ClickDetectors and the dropped-gun halo.
- README: status + intro (v62), highlight bullet, new **Item models (v62 detail pass)** table under the Loot guide, materials "Look" column, flashlight / cash / mod case / note / ammo crate descriptions, new tuning bullet "Item detail pass (v62)", roadmap checked item, known-limits item bullet; playtest range v48-v62.

**Not playtested in Studio** - quick human checks:
1. Pickups are clickable anywhere on the model (bun, lid, handle, coin, gear, cartridge, paper) and still store/eat/collect with the same messages; after ~45-70s respawn the water bottle is still see-through blue (not opaque).
2. Food on tables sits on the surface (no floating/sinking): burgers look stacked, cans/bottles stand upright with labels facing forward, medkits sit flat with the handle on top.
3. Dropped guns show a soft gold halo; supply drops still fall and open; mod cases show the 3D slot icon above the front holo pad and the rear handle stays behind it.
4. Notes are readable as paper notes (ink lines, clip, tape, torn corner) and clicking anywhere on the paper opens the overlay.
5. Laptop frame rate: if the extra item parts feel heavy, the easiest trims are per-item loops (e.g. sesame seeds, coin count, note ink/edge strips).

### 2026-12-23 - v63: Round zombie heads + shamble walk (Ball heads, limb-following hands/shoes/weapons, hunched lurching gait)

**What changed**
- **Round heads:** every humanoid zombie - normal, sprinter, stalker, spitter, bloater, brute, runner, crawler, Armored Juggernaut, Hive Mother, the three bosses (Abomination, Sprint Reaper, Mutant Colossus) and The Doctor - now uses a Roblox `Ball` head (`roundHead` helper sets `part.Shape = Enum.PartType.Ball`) with the same diameter and centre as the old cube. Mech (armoured cube helmet), infected dog and crow keep block heads.
- **Face details seated on the sphere:** new inside-function helpers in `buildZombieModel`: `headSurface(headPos, radius, dx, dy, lift, roll)` builds a tangent `CFrame.lookAt(p, p + n)` at the face offset, `faceDetail` / `faceEye` place eyes, brows, mouths, blood smears, the boss scar, Doctor mask/straps/brows on the curve, and `addFaceGlints` places the two tiny Neon glints on the eye fronts (lift 0.108, 0.05 thick). Eyes are 0.16 deep, half-buried at lift 0.012; glint backs sit 0.009 inside the eye front and front pokes 0.041 proud.
- **Hair / hoods / caps as Ball blobs:** `HairTop` + `HairBack` slabs replaced by `HairCap` + `HairTuft` Ball details (normal/sprinter 1.12 + 0.38, stalker 1.14 + 0.36, spitter 1.07 + 0.36, brute 1.22 + 0.42, runner 0.98 + 0.3, bloater 0.86 + 0.28, juggernaut 1.32 + 0.44) that sit up/back of the head centre, clear the face pole by 0.07-0.135 studs and still hug the skull if rendered as min-axis spheres. Boss2: `Hood` (2.12 × 2.0 × 2.05 blob at (0, 3.14, 0.2)) + `HoodPeak`. Doctor: `Hair` (1.74 × 1.66 × 1.76 at (0, 2.5, 0.13)), `HairBack`, `Cap` (1.76 × 1.5 × 1.78 at (0, 2.74, 0.04)), `Mask` + `MaskStrapL/R` tangent on the lower face, `MirrorRim` 0.62 / `HeadMirror` 0.5 / `MirrorGlint` 0.17 on the forehead; brows and eyes stay in front of the cap at their x/y positions.
- **Boss maws / horns re-seated:** boss1 jaw `1.9 × 0.6 × 0.6` at (0, 2.86, -0.92) (front -1.22), mouth `1.7 × 0.42 × 0.2` at (0, 2.94, -1.29) (front -1.39, back -1.19 inside jaw), teeth at z -1.44/-1.46, tilted tusks `0.38 × 1.05 × 0.38` at (±0.98, 3.02, -0.86) roll ±0.14, tilted horns `0.44 × 1.0 × 0.44` at (±0.82, 4.72, -0.1) roll ±0.3. Boss2 jaw `1.45 × 0.5 × 0.55` at (0, 2.5, -0.72), mouth `1.1 × 0.34 × 0.16` at (0, 2.54, -1.06), teeth at (±0.36, 2.62, -1.16), eyes at dx ±0.42. Boss3 jaw `2.0 × 0.62 × 0.7` at (0, 2.98, -0.98), glowing mouth `1.6 × 0.4 × 0.2` at (0, 3.06, -1.4), teeth at z -1.46/-1.48, tilted horns `0.55 × 0.9 × 0.55` at (±0.92, 5.25, -0.1) roll ±0.28, three tangent eyes at dx -0.72 / 0 / 0.72, dy 0.15 / 0.2 / 0.15. All bosses keep their part counts, eyes and neon colours.
- **Limb-following details:** `registerLimb` now records each limb in `limbEntries`; new `attach(limbName, part)` registers a decoration in `anim` with the parent limb's `pivot`, `phase`, `swing`, `side` and `kind = "armDetail"/"legDetail"`, `link = partOffset - pivot` and `rot = part.CFrame - offset` so the rest pose is unchanged. 73 static `attach(...)` calls cover hands, shoes, knee rips, feet, claws, knuckles, gloves, cuffs, the Doctor's scalpel + 5 syringe parts and boss hands/claws/feet/shins; the crawler claw loop adds 4 claw tips, Mech's `armDetail` helper now ends with `return attach(side < 0 and "ArmL" or "ArmR", part)` (10 arm attachments incl. forearms, fists, 3 claws, cannon barrel/muzzle/glow), and Mech's leg loop attaches `Knee`, `Foot` and 3 `ToeClaw`s per leg on `LegL`/`LegR` (10 parts) - 97 attached parts at runtime. `State.animateDog` already moved paws with legs; dog/crow untouched.
- **Gait profiles + shamble:** inside the animation `do` block, `State.zombieGait` holds 15 humanoid profiles (`hunch`, `roll`, `reach`, `stride`, `twist`, `bounce`) plus a no-op `dog` entry (`stride = 0.55` for stunned dogs): normal .17/.105/1.05/.5/.12/.08, sprinter .15/.12/1.0/.54/.14/.1, runner .14/.13/.92/.56/.16/.1, crawler .03/.14/.14/.5/0/.04 (`crawl = true`), brute .2/.1/1.08/.48/.14/.09, spitter .15/.09/1.0/.46/.12/.07, bloater .12/.13/.78/.42/.26/.09, stalker .16/.07/1.15/.5/.08/.06, juggernaut .18/.11/.85/.42/.16/.1, hivemother .12/.11/1.0/.46/.13/.08, boss1 .16/.09/.9/.48/.14/.1, boss2 .14/.11/1.0/.5/.12/.09, boss3 .15/.1/.95/.46/.15/.1, doctor .16/.09/.95/.5/.12/.08, mech .045/.03/.42/.5/.05/.05.
- **Body lurch:** `State.zombieShamble(zombie, blend)` = `CFrame.new(0, -legs + bounce, 0) * CFrame.Angles(-hunch, 0, roll) * CFrame.new(0, legs, 0)` with `legs = max(1, baseY - floorY)`, `hunch = profile.hunch * blend`, `roll = sin(walkPhase + gaitSeed) * profile.roll * blend`, `bounce = abs(sin(walkPhase + gaitSeed * 0.5)) * profile.bounce * blend` - the feet stay planted, the torso/head lean forward and sway side to side, bounce peaks once per step; returns `CFrame.identity` at blend 0. `spawnZombieAt` adds `gaitReach = math.random() < 0.5 and -1 or 1` and `gaitSeed = math.random() * 6.28`, so some zombies reach with the left arm and drag the right leg and vice versa.
- **Chase loop + stand-upright:** the move step builds `targetCF = CFrame.lookAt(basePos, basePos + moveDirection)`, multiplies by `State.zombieShamble(zombie, walkBlend)` for non-dog zombies, sets `zombie.shambleLean = true` and `PivotTo(targetCF)`. When a walker stops (no newPosition), is stunned, or enters `updateBossSpecial`, `State.zombieStandUpright(zombie)` rebuilds an upright `CFrame.lookAt` at the old X/Z and `zombie.baseY` with the LookVector flattened to a unit horizontal vector and clears the flag, so a mid-stride tilt never freezes. Bob (`sin(now * 7 + bobSeed) * 0.12`) is unchanged.
- **animateZombie gait math:** `baseKind` maps `armDetail` -> arm and `legDetail` -> leg, so attachments share overrides, angle and twist. Boss special overrides still win (`angle = override * scale`, tiny `sin(now * 2.2 + limb.phase) * 0.02` arm wobble, `twist = 0`). Otherwise:
  - reach arm (side == `gaitReach`): `raw = (profile.reach + sin(phase * 0.5 + seed + limbPhase) * 0.11 + sin(phase + seed) * 0.07) * blend`, `twist = side * (profile.twist + sin(phase * 0.5 + seed) * 0.04) * blend`;
  - trailing arm: `raw = (-0.16 + sin(phase + limbPhase + 0.4) * 0.26 + sin(now * 1.5 + seed) * 0.05) * blend`, `twist = side * (profile.twist * 0.8 + sin(phase + limbPhase) * 0.03) * blend`;
  - crawler: both forelimbs `raw = (sin(phase + limbPhase) * limb.swing + profile.reach) * blend`, `twist = side * (0.08 + sin(phase + limbPhase) * 0.04) * blend`;
  - normal leg: `raw = sin(phase + limbPhase) * profile.stride * blend`, stance `twist = side * profile.twist * 0.35 * blend`;
  - dragging leg (side == -`gaitReach`): `raw = (sin(phase + limbPhase) * profile.stride * 0.42 - 0.13 + sin(phase * 0.5 + seed) * 0.05) * blend`, outward `twist = side * (profile.twist + 0.16 + sin(phase + limbPhase + 0.7) * 0.05) * blend`;
  - `angle = raw * scale`; arms then add the old `attackSwing * 0.9` lunge (1.125 rad at peak) during bites/swings - legs never get it. CFrames: `pivotCF * CFrame.new(limb.pivot) * CFrame.Angles(angle, 0, twist) * CFrame.new(limb.link)` then `* limb.rot` when present. Removed the old Mech-only `armDetail` phase/swing hardcode.

**Why it looks better**
- Circle/side profiles now read as skulls instead of boxes; every eye, brow, mouth, blood smear and glint tilts with the sphere instead of hovering in front of a flat face, and hair/hood pieces wrap the crown.
- Walking zombies finally look undead: leaning in, swaying with a limp, one hand grasping ahead while the other arm hangs, one foot dragging toe-out - and hands, shoes, claws, weapons and Mech feet no longer stay frozen in the model origin while their limbs swing.

**Tests / verification**
- `luau-compile`: server + client compile clean. `luau-analyze`: only the standard Roblox globals (`non-standard: {}`).
- Zero new top-level `local` lines on the server (still 252 `^local` lines); new helpers/fields live inside `buildZombieModel`, `spawnZombieAt`, `animateZombie` and `State.*` assignments. Client file unchanged since v60.
- `test_zombies_v63.luau`: **16432 checks pass** - 14 round-head configs (diameter = 2r, skull join / neck clearance), sphere seating for every eye/brow/mouth/blood smear/glint/scar/mask (q < 0.9, back buried, front proud, glints anchored 0.009 inside eye front), hair caps + tufts / hood + peak / Doctor hair + cap + mirror (face clearance, back/top bulge, cap stays behind eyes & brows at their x/y, min-axis ball fallback), boss maw chains (jaw back inside skull, mouth proud of jaw & overlapping, teeth proud of mouth & overlapping, tusks/horns rooted + tips out, 3 boss3 eyes), limb-attachment rest overlap + rigid-glue checks over 5 poses for 36 representative attachments, Doctor syringe chain, gait bounds for all profiles, reach-vs-trailing arm asymmetry, half-cadence wave, dragging leg shorter/trailing/toe-out, stance mirroring, attack lunge on arms only, override priority for limbs + attachments, blend ramp/decay, 240-frame continuity for normal/runner/boss3/mech, shamble geometry (feet planted, head forward lean, side sway, bounce 0..profile.bounce, half-blend scaling, all non-crawler humanoids lean > 0.15 and sway > 0.2 studs, Mech heavy sway < 2 studs), and upright LookVector flattening.
- `check_zombies_v63.py`: all source checks pass - 252 top-level locals, 14 `roundHead` calls, 3 remaining block `add("Head",` calls (Mech/dog/crow), no flat-face leftovers, per-branch face helper counts/tokens + direct source surface audit (every eye/detail/glint call in the real source parses onto the front of its sphere, q < 0.9), 73 static `attach("Limb", detail("Part"...` calls + crawler claw + Mech armDetail + 3 Mech leg attach calls = 78 attach sites (97 runtime attachments), every attach target limb exists in its branch, Mech armDetail/leg code moved to `attach`, gait table values match the Luau test table, `zombieShamble` / `zombieStandUpright` / `animateZombie` / spawn / chase-loop / stun / boss-special tokens, dog/crow/UNKNOWN unchanged, README + WORKLOG docs.
- Older suites updated only where they hard-coded old tokens: `check_v56.py` stun-branch token now includes the upright reset; `test_graphics_v61.luau` / `check_graphics_v61.py` zombie numbers/tokens updated to v63 round heads + attachments (same material/section checks otherwise); README status-line tokens bumped from v62 to v63 in `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`.
- Older suites still pass: `test_graphics_v61.luau` 356, `test_items_v62.luau` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, `test_v59` 451, `test_index`, `test_challenges`, `test_finale`, `test_behind_you`, `test_ammo`, `test_unknown_logic`, plus `check_graphics_v61.py`, `check_audio.py`, `check_food_pouch.py`, `check_weapon_tiers.py`, `check_v56.py`, `check_weather_hp.py`, `check_v59.py`, `check_items_v62.py`, `check_challenges.py`, `check_index.py`, `check_ammo_boxes.py`, `check_explosives.py`.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1070.3 KB / 1,095,969 bytes**); XML re-validated and the source contains the v63 helper/gait/attach tokens.
- README: status (v63, playtest range v48-v63), intro sentence, new v63 highlight bullet, "Zombies (v61 look, v63 round heads + shamble)" section, two new code-map bullets (Zombie look + walk, Zombie gait), roadmap checked item, known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. Walk up to a crowd: every humanoid zombie (regular, mutants, bosses, The Doctor) has a round head; eyes, brows and mouths sit on the curve (no floating boxes), hair/hood/caps wrap the crown without covering the face, boss jaws/tusks/horns/mirror still read clearly. Mech still has its box helmet; dog/crow look unchanged.
2. Watch zombies walk: they lean forward, sway side to side, one arm reaches ahead and waves slowly while the other hangs behind, one foot drags turned outward; some zombies mirror left/right. When they stop, get trapped or start a boss move they stand upright again. No hands, shoes, claws, syringe or Mech feet left floating behind.
3. Boss fights (Abomination slam, Sprint Reaper charge, Colossus charge/slam, Doctor, Mech horde/poison/stomp): special poses still read correctly, poison tube still sits in the Mech's raised hand, no limbs detach.
4. Attacked zombies still lunge both arms, including attached hands and the Doctor's syringe; crawler scuttles low on all fours; stunned dog still twitches legs instead of freezing.
5. Laptop frame rate in big hordes: 97 limb attachments now update every frame (about 5-12 extra moving parts per common zombie). If it feels heavy, remove `attach(...)` from non-essential decorations first (hair, claws, knee rips, body spikes).

### 2026-12-23 - v64: HUD shrink + bottom-left hunger/thirst + team finder

**Playtest feedback that started this pass**
- The HUD text was "way way way too big".
- Thirst and hunger should sit in the **bottom-left corner**.
- Team finding should be "a place where you can actually search for teammates instead of it being on the side".

**What changed**
- **Every HUD text size cut (roughly a third smaller overall; main labels 30-60% smaller):**
  - Top centre: Wave 40 -> 24 px (box 0.06 -> 0.036 tall), Info 19 -> 12, Boss 15 -> 10, timer label 16 -> 11 (bar 0.34 x 0.036 -> 0.24 x 0.024, y 0.152 -> 0.112), Objective 19 -> 12, ObjectiveSub 15 -> 10. Stack positions: Wave y 0.012, Info 0.055, Boss 0.083, timer 0.112, Objective 0.146, ObjectiveSub 0.172.
  - Top left: Wall 20 -> 12 px (0.32 x 0.05 -> 0.2 x 0.032 at y 0.015), HP 17 -> 11 (y 0.055, 0.2 x 0.026), Wire 16 -> 10 (y 0.085, 0.2 x 0.024), Materials 15 -> 9 (y 0.118, 0.28 x 0.024), ModsLine 14 -> 9 (y 0.147, 0.28 x 0.022), CraftLine 13 -> 9 (y 0.174, 0.28 x 0.02).
  - Top right: Coins 22 -> 12 px (y 0.015, 0.22 x 0.032), Weapon 17 -> 10 (y 0.055), Skin 15 -> 9 (y 0.087), Stowed 15 -> 9 (y 0.114, 0.26 x 0.022), new TEAM button 9 px (y 0.146).
  - Centre / bottom: Message 46 -> 24 px (0.9 x 0.085 -> 0.8 x 0.06); Hint 15 -> 8 px (0.9 x 0.035 -> 0.64 x 0.02 at y 0.992) and now lists "T TEAM".
  - Boss / overlays: Mech bar 0.42 x 0.078 -> 0.32 x 0.062 at y 0.205, title 26 -> 18, HP 16 -> 11; Blind 52 -> 36; Note title 16 -> 12, body 30 -> 22, count 12 -> 9.
  - Panels: ModPanel moved to y 0.21 (ends 0.73, clear of the bottom-left cluster), title 16 -> 12, help 11 -> 9, slot 13 -> 10, remove 12 -> 9, bag rows 12 -> 9. ChallengePanel title 30 -> 22, subtitle 13 -> 10, default button 16 -> 12, close 20 -> 14, tabs 16 -> 11, row title 17 -> 12, row desc/reward/state 14 -> 10, claim-all 15 -> 11, prev/next 14 -> 10, page 15 -> 11, hint 12 -> 9. CraftPanel title 30 -> 22, subtitle 13 -> 10, close 20 -> 14, material line 16 -> 11, craft header 13 -> 10, craft row title 17 -> 12 / state 15 -> 11 / desc + cost 12 -> 9, place header 13 -> 10, place row title 15 -> 11 / desc 11 -> 9 / state 16 -> 11, hint 12 -> 9. Client weather badge labels 15/12/11 -> 11/9/8.
- **Hunger + thirst bars in the bottom-left corner:** `makeStatBar(name, yFromBottom, fillColor)` now uses `AnchorPoint = Vector2.new(0, 1)` at `UDim2.fromScale(0.015, yFromBottom)` (HUNGER yFromBottom 0.968, THIRST 0.922), size 0.2 x 0.024 -> **0.15 x 0.016**, corner radius 6, stroke thickness 1, tag at `(0, 4, 0, -13)` size `0.6 x 11`, max text 12 -> 8. Because they anchor to the bottom edge they stay glued to the bottom-left corner at every screen size. THIRST (blue) sits above HUNGER (orange), 0.046 of screen apart so each 11 px tag clears the bar above. Fill colours / thresholds / drain logic untouched.
- **Food pouch slots follow the bars:** both `FoodSlot` buttons are now `AnchorPoint (0, 1)` at `x 0.015 / 0.097, y 0.872`, size 0.155 x 0.032 -> **0.075 x 0.022**, corner 6, max text 12 -> 8. They sit right above the THIRST tag, stay narrower than the hint (hint starts at x 0.18), and keep the same names (`FoodSlot1/2`), click behaviour and updateHUD labels.
- **Old side TeamPanel removed, replaced by a TEAM FINDER:**
  - Small top-right **TEAM [T]** button (name `TeamButton`, anchored right at (0.985, 0.146), 0.11 x 0.026, 9 px). Text changes with state: `TEAM [T]` solo, `TEAM [!]` gold on incoming request, `TEAM *` green in a team, `TEAM [..]` while waiting for a reply.
  - Hidden centered **TeamPanel** (AnchorPoint/Position (0.5, 0.5), size 0.32 x 0.44, ZIndex 20, gold stroke, padding 10/8) built inside a nested `local teamUi = (function() ... end)()` so its ~50 local names do not touch `makeHUD`'s register budget. Contains: `Title` "TEAM FINDER" (12 px), `TeamClose` X button (10 px), `Status` (9 px wrapped, e.g. "SOLO - SEARCH FOR PLAYERS BELOW AND PRESS INVITE", "TEAM LEADER / ... IS ON YOUR TEAM", "TEAM MEMBER / YOU JOINED ...", "<name> WANTS TO TEAM / ACCEPT OR DECLINE BELOW", "REQUEST SENT TO <name> / WAITING FOR A REPLY..."), `SearchBox` (TextBox at y 0.19, 0.078 tall, 10 px, placeholder "SEARCH PLAYERS BY USERNAME...", `ClearTextOnFocus = false`, 8 px side padding), `PlayerList` frame (y 0.285, 0.52 tall) holding `TeamEmpty` (9 px) and 7 `PlayerRow1..7` rows (0.132 tall, step 0.142; each row has `Name` 9 px, `Info` 8 px, `Invite` 8 px button, all ZIndex 22-23), and bottom action buttons `Accept` (green), `Decline` (red), `Follow` "JOIN LEADER" (teal), `Leave` (muted red) at y 0.83, 10 px, same show/hide rules as before (leader: full-width `LEAVE TEAM`; member: `JOIN LEADER` + `LEAVE`; incoming: `ACCEPT` + `DECLINE`).
  - `refreshTeamUi(player)` now fills rows from `Players:GetPlayers()` excluding self and players without `State.hud`, sorted case-insensitively by `Name`. Each row frame stores attributes: `Used` (bool), `TargetName` (username), `SearchKey` (`lower(name .. " " .. displayName)`), `Action` (`"invite"` / `"accept"` / `""`). Row looks: READY -> blue `INVITE` with `action = "invite"`; incoming requester -> GOLD `WANTS TO TEAM` + green `ACCEPT` with `action = "accept"`; outgoing target -> `REQUEST SENT` + dim `SENT`; other player in a team -> `IN A TEAM` + dim `IN TEAM`; still loading -> `STILL LOADING` + dim `WAIT`; if the viewer is already in a team or busy with a request, `INVITE` is dimmed and `Action = ""`.
  - Incoming requests auto-open the panel once per requester (`ui.autoOpenFor` remembers who already popped it open, so closing it with X keeps it closed through unrelated refreshes until a new request arrives) and the requester's row also carries a green ACCEPT. Every refresh bumps the panel's `RefreshSeq` attribute; `makeHUD` refreshes other players' HUDs when someone joins, the `PlayerRemoving` handler refreshes the remaining HUDs after clearing `State.hud[player]`, and `TeamAction` accepts a new `"refresh"` action (sent when the finder opens). `sendTeamRequest`'s empty-name notice is now "PICK A PLAYER TO INVITE".
- **Client wiring (team finder):** moved `local teamEvent = ReplicatedStorage:WaitForChild("TeamAction")` up with the other remotes; `local teamPanelRef` sits beside `modPanelRef` (so `toggleCraftPanel` can close the finder). New `teamPanelOpen()` and `toggleTeamPanel()` (T key or `TeamButton`); opening closes the overhead map, challenge board, mod panel and crafting bench and asks the server for a fresh list; `toggleCraftPanel` and the overhead-map toggle hide the finder; `tryFire`, the MouseButton1 guard and the weather-badge visibility check pause while it is open. The old `NameBox` / `Send` wiring is gone. New `do` block wires `TeamClose`, `Accept`, `Decline`, `Leave`, `Follow`, 7 `PlayerRow{i}/Invite` buttons (read `Action` + `TargetName`; `invite` -> `TeamAction "send"` target, `accept` -> `"accept"`), live search (`GetPropertyChangedSignal("Text")` -> trimmed lowercased plain substring `string.find(key, query, 1, true)` over `SearchKey`; unused rows stay hidden; `TeamEmpty` switches between "NO PLAYERS MATCH YOUR SEARCH" and "NO OTHER PLAYERS IN THIS SERVER YET"), `FocusLost` Enter shortcut (invites the first visible row with `Action == "invite"`), and `GetAttributeChangedSignal("RefreshSeq")` to re-apply the filter after server refreshes. Added "T TEAM" to the hint line.
- **No gameplay / save / balance changes:** hunger/thirst rates, food values, team rules (2 players, leader = requester, 45s server retry, saved team code, same-server invite checks) and all remotes (plus the new harmless `"refresh"` read-only action) are unchanged. No new server top-level locals (still 252 `^local` lines); client went from 110 to 111 top-level locals (+1 `teamPanelRef`, with `nameBox` removed). Server `makeHUD` gained one local (`teamUi`), replacing the ~25 old team-panel locals.

**Tests / verification**
- `luau-compile`: server + client compile clean. `luau-analyze`: server non-standard unknown globals = 0; client only standard Roblox globals (NumberSequence/NumberSequenceKeypoint included in the standard set). Zero new top-level `local` lines on the server.
- `test_hud_v64.luau`: **325 checks pass** - 44 HUD text roles compared to v63 (all smaller, labels above 12 px at least 20% smaller, overall text-limit ratio ~0.67), slimmer label boxes, top-centre stack ordering, bottom-left bar geometry (AnchorPoint (0,1), y 0.968 / 0.922, 15% x 1.6%, tags above bars, food slots at y 0.872 above the THIRST tag), no overlap with the left text stack / ModPanel / bottom hint / mobile buttons, TEAM button and centered finder geometry (status -> search -> 7 rows -> action buttons; row columns; 7-row packing), team-search logic (sorting, READY/INVITE, IN A TEAM/IN TEAM, STILL LOADING/WAIT, REQUEST SENT/SENT, incoming ACCEPT + WANTS TO TEAM, outgoing disables invites, team disables invites, 7-player full server), client filter (substring, case-insensitive, trimmed, display-name match, literal `%`, no-match + empty-server messages), Enter invites first invitable match and skips blocked rows, and the client panel state machine (T toggle, firing guard, open/close cross-panel rules, auto-open blocking fire).
- `check_hud_v64.py`: all source checks pass - 252 server top-level locals, exact shrunken HUD label/box tokens, absence of old big sizes and old side-panel tokens, bottom-left bar / food slot / ModPanel tokens, nested `teamUi` builder tokens, `refreshTeamUi` row attribute + status + button tokens, join/leave/refresh hooks, challenge + craft shrunken size tokens, client T key / guards / team wiring / live filter / Enter shortcut / weather badge sizes.
- Older checks updated only where they hard-coded changed tokens: `check_food_pouch.py` (FoodSlot/Materials/ModsLine/CraftLine positions and sizes for the bottom-left cluster), `check_v56.py` (firing guard strings now include `teamPanelOpen()`), README status-line tokens bumped v63 -> v64 in `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`, `check_zombies_v63.py`. All other tests unchanged and passing (`test_zombies_v63` 16432, `test_graphics_v61` 356, `test_items_v62` 188, every `check_*.py`).
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1083.7 KB / 1,109,744 bytes**); XML re-validated and contains the v64 HUD / team finder tokens.
- README: status (v64, playtest range v48-v64), intro sentence, controls-table rows for the team finder + pouch slot wording, new v64 highlight bullet, food pouch + hunger/thirst wording, rewritten **Teams / clans** section, new code-map bullet, roadmap checked item, known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. In game, the HUD text should look much smaller (top title, counters, hint, centre pop-ups, challenge/craft panels). HUNGER (orange) and THIRST (blue) should sit in the **bottom-left corner**, with the two `[Z]` / `[X]` pouch slots right above them; nothing should overlap the bottom hint or the ModPanel when open.
2. Press **T** (or click **TEAM [T]** top-right): a centered TEAM FINDER opens with a search box. Type part of a player name (use 2 players in Studio or the published game) - the list filters as you type; clear it to see everyone; a nonsense search shows "NO PLAYERS MATCH YOUR SEARCH".
3. Click **INVITE** (or press Enter) on a player: their row flips to SENT, they get the finder popped open with ACCEPT / DECLINE (their row also shows ACCEPT), and your TEAM button shows `[..]`. Accepting forms the team, both buttons show green `*`, and LEAVE / JOIN LEADER work as before.
4. While the finder is open, clicking should not fire your gun; closing it (X, T or TEAM button) returns to normal. Craft/map/mod panels should close it and vice-versa.
5. Laptop screen sizes: if any label feels too tiny or gets clipped at 1366x768 or 100% scale, the `MaxTextSize` numbers in `makeHUD` are the single place to nudge.

### 2026-12-23 - v65: All text smaller (world signs, boards, pads, boss bars, map, compass, warnings, weather badge)

**Feedback that started this pass**
- "all text not just HUD text including the infected town" - v64 only shrank the HUD, so this pass shrinks every remaining text element in the game: town building signs, fort info boards, lobby / fort pads, bunker signs, the fort leaderboard, boss / mutant health bars, downed / revive bars, player titles, finale world signs, floating pop-ups, every detached pickup label, the overhead map, the compass strip, the low-health warning, the blind flash, the note body, mobile button labels and the weather badge.

**Server world text changes**
- `makeSign`: billboards `280 x (46/100)` -> `230 x (40/84)` for info boards and `clamp(w*9+40, 150, 220) x (36/50)` -> `clamp(w*8+32, 120, 170) x (26/38)` for building names; text cap `infoBoard and 18 or 19` -> `infoBoard and 11 or 12`. So town signs read at 12 px on 120-170 x 26 cards and FORT ZOMBIE / HOW TO PLAY / NEIGHBOURHOOD MAP / lobby boards at 11 px on 230 px cards (wrapped text still fits; HOW TO PLAY scales a touch under 11 if needed).
- `makePad` (lobby skin / upgrade / return pads, fort CHALLENGE BOARD, damage / fire / health / repair pads, finale test pad, bunker elevator pads): billboard `210 x 100` -> `156 x 78`, StudsOffset y 3.4 -> 2.9, corner 10 -> 8, stroke 2 -> 1.5, title 22 -> 14 px, price 20 -> 12 px, blurb 13 -> 9 px (title nudged to y offset 4).
- `bunkerSign`: billboard `clamp(width*22, 90, 230) x 42` -> `clamp(width*16, 70, 170) x 28`, text 17 -> 11 px.
- Fort leaderboard `SurfaceGui`: headers 36 -> 22 px, value rows 27 -> 15 px.
- `floatingText` pop-ups: billboard 120 x 40 -> 88 x 28, text 22 -> 14 px.
- `attachBossBar`: billboard 300 x 58 -> 190 x 38, StudsOffset y 6.2 -> 5.0, boss name 22 -> 14 px.
- `SpecialHealthBar` (Juggernaut / Hive Mother): 136 x 34 -> 104 x 26, offsets y 3.75 / 3.25 -> 3.0 / 2.6, name 13 -> 9 px.
- `DownedBillboard` (DOWN! + revive timer): 240 x 64 -> 168 x 44, StudsOffset y 2.7 -> 2.4, title 16 -> 11 px, status 13 -> 9 px.
- `PlayerTitle` nameplate: 260 x 34 -> 184 x 24, StudsOffset y 2.35 -> 2.2, title 20 -> 13 px.
- Finale `makeWorldSign`: 330 x 92 -> 228 x 64, title 22 -> 14 px, status 15 -> 10 px.
- The 13 v59-detached billboards (still built but unparented, so invisible) were trimmed so no big cap remains in the script: dropped gun 18/12 -> 12/8, supply drop 20/13 -> 13/9, food 18/13 -> 12/9, flashlight 17 -> 11, cash 18/12 -> 12/8, gun racks 20/13 -> 13/9, water cooler 16/12 -> 11/8, vehicles 16/12/11 -> 11/8/8, wood / fuel 15/11 -> 10/8, mod cases 16/11 -> 11/8, note pickup 18/11 -> 12/8, ammo 15/11 -> 10/8, materials 15/11 -> 10/8.
- v64 HUD trims pushed a little further: blind flash 36 -> 30 px, note body 22 -> 18 px (MinTextSize 10 -> 9). Every literal `MaxTextSize` in the server script is now <= 30, and the only values above 15 are Mech bar title 18, note body 18, leaderboard header 22, challenge panel title 22, blind 30.

**Client overlay changes**
- Weather badge: width 0.31 -> 0.24 (touch 0.36 -> 0.28), height 62 -> 44 (storm 84 -> 64), corner 8 -> 6, accent 4 -> 3 px, labels at y 4/23/56 -> 3/17/43 with heights 13/25/11 (storm effect height 13) and fonts 11/9/8; charge bar y 73 -> 56, height 5 -> 4; badge Position (0.015, 0.428) unchanged.
- Low-health warning: title 26 -> 18 px (min 14 -> 10), subtitle 14 -> 10 px (min 9 -> 7).
- Overhead map: title 24 -> 16 px, subtitle 12 -> 9, close 18 -> 12, loading 18 -> 12, footer 11 -> 8, goal label 12 -> 9 (box 140 x 14 -> 108 x 12); `LABEL_SIZES` big `{132, 20, 15}` -> `{108, 15, 11}`, mid `{96, 15, 12}` -> `{80, 12, 9}`, small `{100, 12, 10}` -> `{84, 10, 8}`, road `{104, 10, 9}` -> `{86, 9, 7}`, tiny `{270, 11, 9}` -> `{210, 9, 7}` (the 500 x 740 map holder is unchanged).
- Compass strip: `STRIP_W` 470 -> 340 (touch 330 -> 250), `STRIP_H` 40 -> 28, bottom offset 84 -> 54 px (touch 306 -> 284, still above the mobile buttons), corner 12 -> 8, notch 2 x 9 -> 2 x 6, default label font 13 -> 9 with 8 x 13 boxes, CARDINALS 14/10 -> 10/8, landmark / waypoint / ash labels 12 -> 9, `textWidth` calls 12 -> 9, strip label y 19 -> 12 and heights 18 -> 13, usable half-width -44 -> -32 for landmarks and -18 -> -14 for cardinals, main cardinal row test `info.size >= 14` -> `>= 10` (y 1 else 3, height 17 -> 12), ash label `aw + 6` x 18 -> `aw + 4` x 13 at y 12.
- Mobile control button labels: `makeRoundButton` cap 24 -> 16 px (button circles unchanged so touch targets stay big).
- Every literal `MaxTextSize` in the client script is now <= 18 (only mobile buttons 16 and the low-health title 18 exceed 12).

**Tests / verification**
- `luau-compile`: server + client compile clean. `luau-analyze`: server non-standard unknown globals = 0. Top-level `local` lines unchanged (server 252, client 111) - zero new locals this pass.
- `test_text_v65.luau`: **327 checks pass** - 63 text roles compared to their v59/v64 values (all smaller; labels above 12 px at least ~25-30% smaller, overall ratio ~0.69; nothing below 7 px; nothing world-facing above 22 px), sign box math for every building width (120-170 x 26 / 12 px), info board 230 x 40-84 / 11 px with wrapped long boards, pad / bunker / boss / mutant / downed / title / finale / popup box area shrink checks and text-fit checks, map LABEL_SIZES shrink and fit, compass strip area / label rows inside 28 px / touch strip above mobile buttons / desktop strip above hint / longest landmark fits beside the notch, weather badge row stacking (title -> effect -> charge -> bar <= 44 normal / 64 storm), low-health and mobile font shrink, and literal cap ceilings.
- `check_text_v65.py`: all source checks pass - literal cap audit (server 8-30, only 18/22/30 left; client 8-18, only 16/18 left), `makeSign` / `floatingText` / `attachBossBar` / `SpecialHealthBar` / `makePad` / `bunkerSign` / leaderboard / `DownedBillboard` / `PlayerTitle` / `FinaleSign` tokens with old big tokens absent, all 13 detached label limits by anchor, HUD trims (blind 30, note body 18), client map / compass / low-health / mobile / weather badge tokens with old tokens absent, README + WORKLOG docs.
- Older checks updated for the changed sign numbers: `test_v59.luau` `signBox` / `bunkerSignSize` mirrors now expect 120-170 x 26 / 12 px, 230 x 40-84 / 11 px and 170 x 28 / 11 px (451 checks still pass); `check_v59.py` makeSign + bunkerSign tokens updated; `check_hud_v64.py` updated for the further-trimmed blind 30 / note body 18 and the new weather badge row tokens; README status-line tokens bumped v64 -> v65 in `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`, `check_zombies_v63.py`, `check_hud_v64.py`.
- All older Luau tests pass (`test_hud_v64` 325, `test_zombies_v63` 16432, `test_v59` 451, `test_graphics_v61` 356, `test_items_v62` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, plus `test_index`, `test_challenges`, `test_finale`, `test_behind_you`, `test_ammo`, `test_unknown_logic`, `test_v51`, `test_compass_hit`, etc.) and every `check_*.py` passes.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1083.7 KB / 1,109,694 bytes**); XML re-validated and contains the v65 tokens (`230, tallInfo and 84 or 40`, `clamp((width or 10) * 8 + 32, 120, 170)`, `STRIP_H = 28`, `w = 108, h = 15, fs = 11`, etc.).
- README: status (v65, playtest range v48-v65), intro sentence, v65 highlight bullet, updated "Quieter world text" and "Small building signs" numbers, updated `makeSign` / `SpecialHealthBar` code-map lines, new "World + overlay text (v65)" code-map bullet, roadmap checked item, updated world-text known-limits bullet and new v65 known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. In town: building names should be much smaller (12 px) and fit on their boards; FORT ZOMBIE / HOW TO PLAY / NEIGHBOURHOOD MAP / lobby signs should be compact 230 px cards, wrapped text fully visible.
2. Lobby / fort pads: SKIN SPIN, RETURN TO TOWN, CHALLENGE BOARD, permanent upgrade pads and damage pads should read as small 156 x 78 cards; the fort leaderboard header / rows should look about a third smaller.
3. Fight a boss / Juggernaut / Hive Mother and get downed once: boss name bar, special health bar and DOWN! / revive bar should be smaller and still sit neatly above the target.
4. Open the map (N) and look at the compass strip: TOWN MAP title, labels and compass 8-10 px text should be small and still readable; the strip should sit just above the hint line, not overlap the compass landmarks, mobile buttons or the bottom-left hunger bars.
5. Trigger a weather event / drop below 35% HP / play on a phone: weather badge, LOW HEALTH warning and mobile labels should be noticeably smaller; if any tiny map road label is too hard to read on the laptop, bump `LABEL_SIZES.road.fs` / `tiny.fs` from 7 back to 8.


### 2026-12-23 - v66: Lobby UI (skin buttons top-right, UPGRADES menu top-left, PLAY bottom-middle; lobby pads removed)

**Feedback that started this pass**
- "instead of the options like skin selecter and skin picker or whatever put skin picker and skin selecter as a UI in the top right in the shape of a rectangle with no corners both near each other and the upgrades like speed , damage , gun slots and all of those things should be in a upgrades menu in the top left corner where if you click upgrades it pops up a menu with all the upgrades in order and if you click one you upgrade the clicked option and a play button on the below middle and all of these ui's should not appear if your in the infected town"

**What changed (server, zero new top-level locals - still 252)**
- `makeHUD` builds `local lobbyUi = (function() ... end)()`: a full-screen transparent `LobbyUI` Frame inside the HUD (`Visible = false`, ZIndex 8) with a `makeFlatButton(name, accent, labelText, maxSize)` helper (dark rectangle, `BorderSizePixel = 0`, coloured UIStroke, 4 px horizontal padding, text cap; **no UICorner anywhere in the layer**, so every button, the menu and its rows are sharp-cornered rectangles).
- Top-right: `SkinSpin` (text `"SKIN SPIN - " .. CONFIG.skinCost .. " COINS"`, 10 px cap) and `SkinLocker` (`"SKIN LOCKER - FREE"`, 10 px cap) are both `AnchorPoint = Vector2.new(1, 0)`, `Size = UDim2.new(0.11, 0, 0.038, 0)` at `UDim2.fromScale(0.869, 0.015)` (left) and `UDim2.fromScale(0.985, 0.015)` (right) - side by side, 0.006 apart, hugging the top-right corner.
- Top-left: `UpgradeToggle` at `UDim2.fromScale(0.015, 0.015)`, `Size = UDim2.new(0.13, 0, 0.038, 0)`, text `UPGRADES` (12 px). Clicking it opens / closes `UpgradeMenu` (`Position = UDim2.fromScale(0.015, 0.058)`, `Size = UDim2.new(0.32, 0, 0.36, 0)`, hidden by default, ZIndex 10, sharp corners, gold stroke): title `UPGRADES` 13 px, help line `CLICK ONE TO UPGRADE  -  COINS n` 8 px, and four full-width 10 px row buttons built by `for index, key in ipairs({ "speed", "health", "slots", "damage" }) do` named `Upgrade_speed` / `Upgrade_health` / `Upgrade_slots` / `Upgrade_damage`, at `UDim2.fromScale(0, 0.2 + (index - 1) * 0.195)` with size `UDim2.new(1, 0, 0.165, 0)`. Rows are in order: Speed, Health, Gun Slots, Damage.
- Bottom-middle: `PlayButton` (`AnchorPoint = Vector2.new(0.5, 1)`, `Position = UDim2.fromScale(0.5, 0.958)`, `Size = UDim2.new(0.2, 0, 0.05, 0)`, text `PLAY`, 14 px, green) - bottom edge 0.958, above the hint line (0.972-0.992).
- `makeHUD` stores `lobbyUi = lobbyUi` and `townStack = townStack` on `State.hud[player]`. `townStack` remembers the base x/y of the 11 town-stack labels (`wall, hp, wire, materials, modsLine, craftLine` on the left; `coins, weaponLabel, skinLabel, stowedLabel, teamUi.button` on the right).
- `State.refreshLobbyUi = function(player)` gates on `player:GetAttribute("LobbyThirdPerson") == true` (in lobby only). When `ui.root.Visible ~= inLobby` it sets `ui.root.Visible = inLobby`, closes `ui.upgradeMenu` when leaving, and slides every `townStack` label to `UDim2.fromScale(entry.x, entry.y + shift)` with `shift = inLobby and 0.045 or 0` (so the corner buttons have the corners; labels start at y 0.060 in the lobby and return to their exact base positions in town). While in the lobby it refreshes the help line and all four rows: `SPEED  LV n/5  -  +2 WALK  -  cost COINS`, `HEALTH  LV n/5  -  +25 HP  -  cost COINS`, `GUN SLOTS  LV n/3  -  NOW (2 + slotLevel)  -  cost COINS`, `DAMAGE  LV n/5  -  +10%  -  cost COINS`; at cap the row turns green and reads `... - LV max/max - MAXED`; white when coins >= cost, dim (160, 166, 180) when not.
- `State.refreshLobbyUi` is called at the end of `makeHUD`, at the end of `applyCameraFor` (every lobby enter / return-to-town switch), from the `updateHUD` loop every 0.2 s, and after every handled lobby action.
- New `LobbyAction` RemoteEvent created inside `task.spawn(function(lobbyEvent) ... end, Instance.new("RemoteEvent"))` (no new top-level local): handler returns immediately unless `playerInLobby(player)`; routes `spin` -> `buySkinSpin`, `cycle` -> `cycleSkin`, `upgrade` with `speed` / `health` / `slots` / `damage` -> `buyPermSpeed` / `buyPermHealth` / `buyPermSlots` / `State.buyPermDamage`, `play` -> `returnToTown`, then calls `State.refreshLobbyUi(player)`.
- `State.buyPermDamage = function(clickPlayer) ... end` replaces the old nested `buyPermDamage` local inside `buildLobby` (same cost, cap, notify and SFX) so `LobbyAction` can call it without adding a top-level local.
- Removed all seven lobby pads from `buildLobby` (SKIN SPIN, SKIN LOCKER, RETURN TO TOWN, PERMANENT SPEED, PERMANENT HEALTH, EXTRA GUN SLOT, PERMANENT DAMAGE). The lobby floor keeps its spawn, welcome sign, lamps, rotating `SkinDisplay` model and `State.spinPadPosition` (spin reward floating-text anchor). Fort / bunker / challenge pads are untouched.
- Texts: lobby info line is now `IN THE LOBBY - UPGRADE, SPIN OR PRESS PLAY` (was `IN THE LOBBY - SPIN OR RETURN`); death toast is `YOU DIED - UPGRADE, SPIN OR PRESS PLAY`. No save shape, balance or gameplay changes.

**What changed (client, zero new top-level locals - still 111)**
- A top-level `do` block after the team-finder wiring waits for `LobbyAction` and `LobbyUI`, then wires: `SkinSpin.Activated` -> `FireServer("spin")`; `SkinLocker.Activated` -> `FireServer("cycle")`; `UpgradeToggle.Activated` -> flips `upgradeMenu.Visible`; each `Upgrade_<key>` row -> `FireServer("upgrade", key)`; `PlayButton.Activated` -> hides the menu and `FireServer("play")`; `lobbyUi:GetPropertyChangedSignal("Visible")` closes the upgrades menu whenever the lobby UI hides (so the menu always starts closed on the next lobby visit).
- No client camera / input changes: clicking a GUI button is already `processed`, so lobby clicks do not fire the gun; the lobby stays third person and the compass / aim stay hidden there as before.

**Tests / verification**
- `luau-compile`: server + client compile clean. Global audit (`analyze_globals_v61.py`): server `non-standard: {}`. Top-level `local` lines unchanged (server 252, client 111).
- `test_lobby_ui_v66.luau`: **264 checks pass** - skin buttons same size / row / 0.006 gap / top-right / clear of Wave; UPGRADES top-left, same height, clears Wave and skin buttons; upgrade menu under the toggle with 4 non-overlapping rows in speed -> health -> slots -> damage order inside the panel; PLAY centred, bottom-middle, above the hint, clear of food / hunger / menu; 1366 px text-fit estimates for every lobby label at its cap; 11-label town stack shifts +0.045 in lobby, clears all lobby buttons, stays in the top quarter and returns to base in town; row text + colour for levels 0-5 / 0-3 across affordable, unaffordable and MAXED cases with unchanged cost tables; click routing and lobby gating (town ignores all actions; spin 500 coins, never exclusives, refuses under 500 / when all owned; cycle free; each upgrade row buys only that upgrade, follows its cost ladder, refuses when maxed or short; play leaves the lobby and locks further actions; unknown key does nothing; refresh called after actions); visibility state machine (hidden in town, shown + shifted in lobby, no double-shift, leaving closes menu and restores stack, re-entry starts with menu closed); lobby text caps 8-14 px.
- `check_lobby_v66.py`: all source checks pass - lobbyUi builder tokens, no `UICorner` in the layer, exact positions/sizes/anchors/caps, row order, `State.refreshLobbyUi` tokens, `applyCameraFor` / `makeHUD` / `updateHUD` hooks, `LobbyAction` gating + action routes + `State.buyPermDamage`, no `makePad(` / old pad locals in `buildLobby`, `townStack` 11 labels, client wiring + menu-close hook, literal text caps still server 8-30 (only 18/22/30 above 15) / client 8-18, README + WORKLOG v66 docs, stale `IN THE LOBBY - SPIN OR RETURN` / lobby-pad docs removed.
- Older tests updated only for the README status line bump (v65 -> v66, playtest range v48-v66): `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`, `check_zombies_v63.py`, `check_hud_v64.py`, `check_text_v65.py`. All older Luau tests pass (`test_text_v65` 327, `test_hud_v64` 325, `test_zombies_v63` 16432, `test_v59` 451, `test_graphics_v61` 356, `test_items_v62` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, plus the rest) and every `check_*.py` passes.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1095.3 KB / 1,121,550 bytes**); XML re-validated and contains the v66 tokens (`root.Name = "LobbyUI"`, `skinSpin.Position = UDim2.fromScale(0.869, 0.015)`, `skinLocker.Position = UDim2.fromScale(0.985, 0.015)`, `upgradeMenu.Name = "UpgradeMenu"`, `row.Name = "Upgrade_" .. key`, `playButton.Position = UDim2.fromScale(0.5, 0.958)`, `lobbyEvent.Name = "LobbyAction"`, `State.buyPermDamage = function(clickPlayer)`, `IN THE LOBBY - UPGRADE, SPIN OR PRESS PLAY`).
- README: status v66 / playtest range v48-v66, intro sentence, v66 highlight bullet, camera section PLAY wording + attribute note, rewrote the Death lobby section (UI buttons + HUD shift + server checks + tables), updated world-text "what still shows" and small-signs lines, updated tips 14 / 19 / 20 / 40 (also fixed tip 40's old "700 coins a level" to the real 200 -> 350 -> 550 -> 800 -> 1100 ladder), new "Lobby UI (v66)" code-map bullet, roadmap checked item, updated v65 known-limits pad line and new v66 known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. Die once (or join and walk into the lobby). Top-right should show two sharp rectangular buttons side by side, **SKIN SPIN - 500 COINS** and **SKIN LOCKER - FREE**; clicking SPIN with 500+ coins unlocks a skin and clicking LOCKER cycles owned skins. The COINS / WEAPON / SKIN / STOWED / TEAM labels should sit just below them, not behind them.
2. Top-left should show **UPGRADES**; clicking it opens the four-row menu under it (Speed, Health, Gun Slots, Damage in that order). Click a row with enough coins - only that upgrade should level up, the row should show the new level and next cost, and it should turn green at MAXED; with too few coins you should only see `NEED n COINS`.
3. Bottom-middle should show the green **PLAY** button; clicking it should put you back at the fort in first person with only the pistol, and the whole lobby UI (skin buttons, UPGRADES button/menu, PLAY) should disappear. The top-left and top-right HUD stacks should slide back up to their town positions.
4. While in the infected town, none of the lobby UI should ever appear; the old lobby pads should be gone (the spinning gun display, sign and empty floor stay).
5. Open the UPGRADES menu, then press PLAY: it should close and start closed the next time you enter the lobby. Optional: on the laptop, check the four row labels and the two skin button labels are comfortably readable at 1366x768 (caps are 10-14 px; raise the `limit.MaxTextSize` values in `lobbyUi` if you want them larger).


### 2026-12-23 - v67: Crows at 5:00 + crow nerf, 20% slower zombies, step-on lobby pads, lobby leaderboard board

**Feedback that started this pass**
- "and zombie crows should not spawn immiedtly they should spawn around at like minute 5 and if you step on a upgrade or skins or going to the fort button again it should do it instead of it only being click to do and nerf the crows and make all zombies slower and put the leaderboards as a physical object in the lobby"

**Crows: delayed to minute 5 + nerfed**
- `CONFIG.crowStartSeconds = 300` (5 minutes). New `State.crowSpawnUnlocked()` (assigned before `spawnAmbientZombie`, no top-level local) walks `Players:GetPlayers()` and returns true once any `State.survivalStart[player]` is at least 300s old; lobby/dead players have `survivalStart == nil`, so they never unlock crows. A resumed run's restored timer counts, so a saved 6-minute run unlocks crows straight away.
- `spawnAmbientZombie`: the Roost Farm +0.22 bonus and the crow roll only apply when `State.crowSpawnUnlocked()` is true; otherwise `crowChance = 0`, so crows never roll in the first 5 minutes (day, night, Blood Moon or at the farm). Crow flocks are now `math.random(1, 2)` (1-2 crows, was 1-3).
- The ambient loop in `startSurvival` (runs every `CONFIG.ambientSpawnEvery = 1.2s`) now clears leftover crows (`oldCrow.crow` entries) from `State.zombies` / `zombieByModel` / workspace whenever `not State.crowSpawnUnlocked()` - so after everyone dies or sits in the lobby, a new run starts with zero crows and its own 5-minute clock. Dogs and all other zombies are untouched by that cleanup.
- Crow stats: `crowHP` 24 -> 16, `crowHPBonus` 8 -> 4 (16-20 HP, was 24-32), `crowSpeed` 17 -> 12, `crowDamage` 10 -> 6 (40% less); `crowCoins` stays 12.
- `zombie.nextDiveAt` initial delay: `os.clock() + 2.6 + math.random() * 3` -> `os.clock() + 4.5 + math.random() * 4.5` (first dive waits 4.5-9.0s, was 2.6-5.6s).
- `CROW` table: `aggroRange` 96 -> 72, `orbitSpeed` 17 -> 12, `climbSpeed` 15 -> 11, `diveSpeed` 30 -> 22, `turnSpeed` 0.8 -> 0.6, `diveHitRange` 3.4 -> 2.8, `diveMaxTime` 2.3 -> 2.0, `climbTime` 2.4 -> 2.8, `diveCooldownMin` 3.0 -> 6.0, `diveCooldownMax` 5.2 -> 9.0, `diveStartRange` 28 -> 22.
- Fixed the unused crow cooldown: when a dive starts, `zombie.nextDiveAt = now + CROW.diveCooldownMin + math.random() * (CROW.diveCooldownMax - CROW.diveCooldownMin)` is now written (the old table had cooldown fields but never applied them, so crows could dive again right after climbing back). New cadence is one dive every 6-9s + 2.8s climb-back recovery. A 60s simulation with mid rolls gives 8 dives instead of 23 in 60s.

**All zombies 20% slower**
- New `CONFIG.zombieSpeedMultiplier = 0.8`. `spawnZombieAt` applies `speed *= CONFIG.zombieSpeedMultiplier` after the variant / boss stat branch, so every ground zombie type scales from one number: regular/ambient 7 / 8.5 -> 5.6 / 6.8, brute 5.2 -> 4.16, runner 12.8 -> 10.24, crawler 5.5 -> 4.4, sprinter 6.5 -> 5.2, spitter 4.5 -> 3.6, bloater 4.0 -> 3.2, stalker 13.2 -> 10.56, Juggernaut 4.4 -> 3.52, Hive Mother 5.2 -> 4.16, dog 15.5 -> 12.4 (19.84 lunge), bosses 6 / 16 / 20 -> 4.8 / 12.8 / 16, Doctor 8.5 -> 6.8, Mech 6 -> 4.8.
- Sprinter burst also scales: `sprintSpeed = variant == "sprinter" and CONFIG.sprinterBurstSpeed * CONFIG.zombieSpeedMultiplier or nil` (11 -> 8.8, so the burst keeps the same ratio over its 5.2 walk).
- `BOSS_CHARGES` dash speeds trimmed ~20%: boss2 38 -> 30, boss3 34 -> 27, Doctor 30 -> 24 (telegraph reach `speed * duration` shrinks with them: 22.8 -> 18, 27.2 -> 21.6, 15 -> 12). Attack cooldowns, damage, special timings (Mech stomp etc.) and player speed are unchanged.

**Lobby step-on pads (click + corner UI still work)**
- New shared `State.lobbyAction = function(player, action, arg)` just before `buildLobby`: returns unless `player`, `player.Parent` and `playerInLobby(player)` are all valid; routes `spin` -> `buySkinSpin`, `cycle` -> `cycleSkin`, `upgrade` `speed` / `health` / `slots` / `damage` -> `buyPermSpeed` / `buyPermHealth` / `buyPermSlots` / `State.buyPermDamage`, `play` -> `returnToTown`, then calls `State.refreshLobbyUi(player)`. The `LobbyAction` RemoteEvent now just forwards to `State.lobbyAction` (still created inside `task.spawn(function(lobbyEvent) ... end, Instance.new("RemoteEvent"))`).
- Inside `buildLobby`, `local stepPads = {}` and `local function addStepPad(px, pz, color, title, price, blurb, action, arg)` reuse `makePad(Vector3.new(px, y + 0.12, pz), color, ...)` (so the cards keep the v65 156 x 78 text: title 14 / price 12 / blurb 9 px, and the ClickDetector still triggers the same action), then set `padUi.pad.Size = Vector3.new(7, 0.24, 7)`, `CanCollide = false`, `CanTouch = true`. The tile spans y 250.0-250.24, flush with the lobby floor (floor top y = 250), so walking over it is smooth and `Touched` fires as legs/feet overlap it.
- `padUi.pad.Touched` resolves the player via `hit:FindFirstAncestorOfClass("Model")` + `Players:GetPlayerFromCharacter(model)`, ignores non-players, players outside the lobby, dead characters and anyone already marked inside; otherwise sets `marker.inside[player] = true` and calls `State.lobbyAction(player, action, arg)`.
- Seven tiles: `SKIN SPIN` (x +14, z, gold; under the spinning display), `SKIN LOCKER` (x -14, z, blue), `PLAY - GO TO FORT` (x, z +26, green; bottom-middle of the room), `SPEED UPGRADE` (x -24, z -26, orange), `HEALTH UPGRADE` (x, z -26, green), `GUN SLOT UPGRADE` (x +24, z -26, blue), `DAMAGE UPGRADE` (x +24, z +26, red). The four upgrade tiles are in the same order as the UPGRADES menu.
- A `task.spawn` manager loop every 0.15s clears `entry.inside[player]` once the player is not in the lobby, has no HumanoidRootPart, is more than `entry.half + 0.9` (4.4) studs from the tile centre in X or Z, or is more than 7 studs away vertically - so one entry triggers once, standing still never repeats, and stepping off and back on triggers again. Tile positions leave the spawn pad (12 x 12 at centre), skin display, rails, leaderboard board and each other clear (pairwise gaps at least 10 studs).
- v66 corner UI is unchanged: two sharp-cornered skin buttons top-right, UPGRADES menu top-left, PLAY bottom-middle; everything is still hidden in the infected town via `LobbyThirdPerson` and every action (UI, step, click) is gated by `playerInLobby`.

**Physical leaderboard board in the lobby**
- `State.leaderboards = {}` added next to `State.leaderboard`.
- `buildWorld`'s `buildLeaderboardBoard` now takes `(origin, slot)`: posts at `origin * CFrame.new(dx, -1.0, -0.12)` (dx -7 / 7), board 16 x 10 x 0.5 at `origin`, frame 16.6 x 10.6 x 0.3 at `origin * CFrame.new(0, 0, -0.16)`; the SurfaceGui `LeaderboardSurface` (Back face, 880 x 550 canvas, 4 panels, headers 22 px, body 15 px) is unchanged. It stores `State.leaderboards[slot or "fort"] = labels` and `State.leaderboard = labels` and is exposed as `State.buildLeaderboardBoard = buildLeaderboardBoard`.
- Fort call is now `buildLeaderboardBoard(CFrame.new(36, 5.9, -86), "fort")` - same world coordinates as before.
- `buildLobby` calls `State.buildLeaderboardBoard(CFrame.new(x - 30, y + 5.9, z) * CFrame.Angles(0, math.rad(90), 0), "lobby")`: board centre (-30, 255.9, -700), rotated +90 degrees so its visible Back face (+Z local) points +X toward the spawn; posts land at (-30.12, 254.9, -693) and (-30.12, 254.9, -707), frame at (-30.16, 255.9, -700). It sits inside the x -36 rail, z -708..-692, clear of the locker tile (-14, z) and every other tile, and the skin display is opposite at x +14.
- `updateLeaderboards()` now loops `for _, board in pairs(State.leaderboards or {}) do` and writes the same `coins` / `time` / `survived` / `boss` text to both boards every second; the old single `State.leaderboard` paint is kept as a fallback when the map is empty.

**Tests / verification**
- `luau-compile`: server + client compile clean. Global audit: server `non-standard: {}`. Top-level `local` lines unchanged (server 252, client 111) - zero new locals, and **no client script changes** this pass.
- `test_v67.luau`: **383 checks pass** - crow gate (zero crow chance at 0-299.9s in day/night/Blood Moon/farm combinations, unlocked at exactly 300s, day/night/blood/farm odds 7/10/14/29% etc., lobby/dead players never unlock, longest active run unlocks even with fresh runs, death resets the clock, deterministic 10,000-roll check gives 0 crows before 300s and the expected share after, leftover-crow cleanup removes only crows while locked, flocks 1-2); crow nerf numbers (HP/damage/speeds/ranges/cooldowns/timings all reduced, coins stay 12, 10 -> 17 pecks to kill 100 HP, first-dive delay 4.5-9s, 6-9s cooldown actually applied, 60s simulation ~7 dives vs 13-14 old); zombie slow-down (all 18 ground/boss/dog speeds x0.8 with exact expected values, sprinter burst 8.8, player walk 16 vs regular walkers, boss3 exactly 16, Doctor/Mech 6.8/4.8, charge speeds 30/27/24 and shorter ranges); step pads (7 tiles fit on the floor, clear of spawn/board/rails and each other, 0.24 thick flush at y 250; touch state machine: one trigger per entry, second body part ignored, standing still for 10 loop ticks no repeat, 4.3 studs still inside, 4.5 studs clears, stepping on again re-triggers, Z exit, jump clears, small hop stays, town/dead/non-player ignored, PLAY leaves lobby and clears, each tile routes its own action, click and remote share `State.lobbyAction` with identical routes); lobby leaderboard (fort coordinates identical to v65, lobby board origin/yaw/post/frame positions, 16 x 10 size, inside rails, clear of pads/spawn, faces the spawn, both boards painted with the same four texts, fallback and panel caps).
- `check_v67.py`: all source checks pass - crow gate function + spawn roll + cleanup + flock size, crow CONFIG/table/cooldown tokens with old values absent, zombie speed multiplier + sprinter burst + BOSS_CHARGES tokens, lobbyAction routing + LobbyAction forwarding, addStepPad helper + Touched + 7 tile calls + manager loop, leaderboard builder origin/slot + fort/lobby calls + updateLeaderboards loop, editor-level scope counts, client untouched, README + WORKLOG v67 docs.
- Older checks updated for the new README status line (v66 -> v67, playtest range v48-v67): `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`, `check_zombies_v63.py`, `check_hud_v64.py`, `check_text_v65.py`, `check_lobby_v66.py`; `check_lobby_v66.py` also now expects the v67 `State.lobbyAction` refactor and the step-on pad helper instead of the v66 "no lobby pads" state. All older Luau tests pass (`test_lobby_ui_v66` 264, `test_text_v65` 327, `test_hud_v64` 325, `test_zombies_v63` 16432, `test_v59` 451, `test_graphics_v61` 356, `test_items_v62` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, plus the rest) and every `check_*.py` passes.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1102.7 KB / 1,129,183 bytes**); XML re-validated and contains the v67 tokens (`CONFIG.zombieSpeedMultiplier` / `zombieSpeedMultiplier = 0.8`, `crowStartSeconds = 300`, `State.crowSpawnUnlocked = function()`, `speed *= CONFIG.zombieSpeedMultiplier`, `orbitSpeed = 12`, `diveCooldownMin = 6.0`, `zombie.nextDiveAt = now + CROW.diveCooldownMin`, `State.lobbyAction = function(player, action, arg)`, `local function addStepPad(`, `padUi.pad.Touched:Connect`, `State.buildLeaderboardBoard(`, `State.leaderboards[slot or "fort"] = labels`).
- README: status v67 / playtest range v48-v67, intro sentence, v67 highlight bullet + v66 note, leaderboards section (two physical boards), death-lobby section (step-on tiles + lobby leaderboard board + shared action checks + tables with tile positions), zombie/mutant/boss stat tables and spawn-mix notes, infected crows & dogs section, Stalker section, tip 11, weather sight range for crows (96 -> 72), known-limits crows + v66 wording + new v67 known-limits bullet, new v67 code-map bullet and refreshed infected-animals code-map line, roadmap v67 checked item.

**Not playtested in Studio** - quick human checks:
1. Fresh server / new run: play for the first 2-3 minutes and confirm no crows appear (check the sky and Rotten Roost Farm). After the run timer passes 5:00, crows should start showing up (most often around the farm), in flocks of 1-2, and they should feel much easier: 1-2 pistol hits, 6 damage per peck, slower dives with clear gaps between them.
2. Let yourself die in the lobby: leftover crows should be gone, and a new run should again be crow-free for its first 5 minutes.
3. Compare zombie speed in town: regular zombies, sprinters, stalkers, dogs and bosses should all move noticeably slower than before (about 20%); a Stalker should still outrun a walking player but not a sprinting one.
4. In the lobby, walk onto each floor tile: SKIN SPIN, SKIN LOCKER, PLAY - GO TO FORT, SPEED, HEALTH, GUN SLOT and DAMAGE should trigger as soon as you step on them (no click needed). Step off and back on to trigger again; standing still should not repeat. Clicking a tile and using the top-right / top-left / bottom-middle UI buttons should still work, and none of it should work in town.
5. Look left in the lobby: the physical leaderboard board should hang on two posts, face the spawn and show the same four live panels as the fort board. In town, the fort board should still be there and both should update each second.
6. If crows feel too weak/bothersome, tune `CONFIG.crowDamage`, `CONFIG.crowStartSeconds` or `CROW.diveCooldownMin/Max`; if zombies feel too slow, raise `CONFIG.zombieSpeedMultiplier` toward 1.


### 2026-12-23 - v68: Hide the mouse pointer - just the centre dot

**Feedback that started this pass**
- "and the bullets usually dont go exactly go where your mouse points and you know the mouse thats in the middle of the screen not the dot but the mouse is also in the middle could you make the mouse invisible just the dot"

**What changed (client only - `Client.client.luau`, zero new top-level locals, server untouched)**
- New top-level `do ... end` block right after the `applyCameraMode` bindings. It defines `local function mousePointerNeeded()` and drives `UserInputService.MouseIconEnabled` from `RunService.RenderStepped`: `local show = isTouchDevice or mousePointerNeeded()`, and the property is only written when it differs from `show` (plus one immediate assignment at load). Camera mode, mouse-look and firing inputs are not touched.
- `mousePointerNeeded()` returns `true` when any of these is true:
  - `thirdPersonActive()` - i.e. the death lobby (`LobbyThirdPerson` attribute) or while downed (`Downed` attribute);
  - the character has no living `Humanoid` (dead, respawning, or before the first spawn);
  - `challengePanelOpen() or craftPanelOpen() or teamPanelOpen() or overheadMapOpen()`;
  - `modPanelRef ~= nil and modPanelRef.Visible`.
  Otherwise it returns `false`, so normal first-person town play hides the OS mouse arrow and only the centre dot crosshair remains.
- Touch-only devices (`isTouchDevice`) short-circuit to `show = true`, so their `MouseIconEnabled` stays at the default true (no mouse icon exists there anyway).
- `refreshCrosshair` now computes `local humanoid = character:FindFirstChildOfClass("Humanoid")` / `local showDot = humanoid ~= nil and humanoid.Health > 0 and not thirdPersonActive()` and sets `crosshair.BackgroundTransparency = (scopeGui.Enabled or not showDot) and 1 or 0.2`; when there is no camera or character it also sets `crosshair.BackgroundTransparency = 1`. So the dot is visible only in living first-person play (not scoped) and is hidden in the lobby, downed, dead and scoped states; the white scope reticle still replaces it while aiming.
- Result: normal town gameplay shows **only the dot**; the lobby / downed / dead view and open panels show **only the mouse pointer** (except the small ModPanel, where firing is still allowed, so both show then).
- Aiming: bullet direction code was already centre-based and is **not changed**. `aimPoint()` and the crosshair raycast both call `camera:ScreenPointToRay(viewport.X * 0.5, viewport.Y * 0.5)` (the exact dot centre, independent of cursor position), `tryFire()` sends that world point to `Shoot`, and server `shoot()` builds `baseDirection = (aimPoint - head.Position).Unit`. The only thing that moves a bullet off the dot is the weapon's own random spread / shotgun pellet cone (unchanged).

**Tests / verification**
- `luau-compile`: client + server compile clean. Server global audit unchanged (`non-standard: {}`). Top-level `local` lines unchanged (server 252, client 111); git diff for this pass touches only `Client.client.luau` plus docs/place.
- `test_mouse_v68.luau`: **100 checks pass** - dot centre equals the aim-ray point on 7 viewport sizes (1366x768, 1920x1080, 1280x720, 800x600, 1367x769, 2560x1440, 1024x768); 8 look directions confirm centre-ray -> aimPoint -> server baseDirection stays exact and a zero-spread shot hits a zombie centred on the dot (and not one 3 studs off); cursor + dot visibility state machine (town alive = mouse hidden / dot shown; scoped = dot hidden, mouse hidden, scope reticle only; each of challenge / craft / team / map / mod panels shows the pointer and closes back to hidden; lobby / downed / dead / no-character = mouse shown + dot hidden; lobby + map / downed / dead cases; respawn back to town; touch devices untouched with dot rules still applied); RenderStepped property-write simulation (9 writes across a full town -> map -> mod -> challenge -> lobby -> downed -> town -> dead -> lobby -> town sequence, no redundant writes while state is unchanged).
- `check_mouse_v68.py`: all source checks pass - mouse loop tokens, `mousePointerNeeded` condition tokens including `modPanelRef ~= nil and modPanelRef.Visible`, `isTouchDevice or mousePointerNeeded()`, single write-on-change pattern, crosshair `showDot` + transparency tokens, old `Downed == true` crosshair transparency removed, exact-centre aim tokens in `aimPoint()` / crosshair raycast / `tryFire()`, no `GetMouseLocation` / `Mouse.Hit` / `Mouse.Target` / `MouseBehavior` edits, client-only diff scope, scope counts, text-cap audit, README + WORKLOG v68 docs.
- Older checks updated only for the README status line (v67 -> v68, playtest range v48-v68): `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`, `check_zombies_v63.py`, `check_hud_v64.py`, `check_text_v65.py`, `check_lobby_v66.py`, `check_v67.py` (v67's `check_hud_v64` guard count still expects exactly 2 matching `if challengePanelOpen() ...` lines, so the new helper lists them in the order `challengePanelOpen() or craftPanelOpen() or teamPanelOpen() or overheadMapOpen()`). All Luau tests pass (`test_mouse_v68` 100, `test_v67` 383, `test_lobby_ui_v66` 264, `test_text_v65` 327, `test_hud_v64` 325, `test_zombies_v63` 16432, `test_v59` 451, `test_graphics_v61` 356, `test_items_v62` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, plus the rest) and every `check_*.py` passes.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1104.5 KB / 1,130,973 bytes**); XML re-validated and contains the v68 client tokens (`v68: hide the OS mouse pointer during first-person play`, `local function mousePointerNeeded()`, `UserInputService.MouseIconEnabled`, `local showDot = humanoid ~= nil and humanoid.Health > 0 and not thirdPersonActive()`, `crosshair.BackgroundTransparency = (scopeGui.Enabled or not showDot) and 1 or 0.2`).
- README: status v68 / playtest range v48-v68, intro sentence, v68 highlight bullet, crosshair bullet (mouse hidden in first person, dot hidden in third person, scope reticle unchanged), death-lobby mouse-pointer note, new v68 code-map bullet, roadmap checked item, new v68 known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. Spawn into town, move the mouse to look around and fire a few guns: the arrow cursor should be gone and the only pointer should be the white centre dot (red and bigger over a zombie). Bullets should land on/around the dot according to the gun's spread; shotguns still spray a cone.
2. While alive in town, hold right-click / AIM: the dot is replaced by the white scope reticle as before, and no mouse arrow appears.
3. Open a panel in town (M mods, C craft, T team, N map, or click the Challenge Board pad at the fort): the mouse arrow should appear while the panel is open, then disappear again when you close it.
4. Die once: in the lobby the mouse arrow should be visible (for the skin/upgrade/PLAY UI and step tiles) and the centre dot should be gone. While downed waiting for a revive, the arrow should also be visible and the dot hidden. Back in town first person, arrow gone, dot back.
5. Optional: if you use a phone/tablet nothing should change; if Roblox on your laptop ever still shows its arrow after step 1, tell me and I can also try setting `MouseBehavior` explicitly.


### 2026-12-23 - v69: Lag-reduction pass (throttled UI loops, weather LOD, zombie animation LOD)

**Feedback that started this pass**
- "also its kinda laggy so could you optimize and make it abit laggier please" - read as "optimize it / make it a bit less laggy" (the opposite of adding lag). No gameplay, balance, camera, input or save values changed.

**Client changes (`Client.client.luau`, top-level locals 111 -> 114; +3: `crosshairRayParams`, `crosshairNextRayAt`, `weatherFxAccum`)**
- **Crosshair dot raycast throttled 60 Hz -> ~10 Hz:** `refreshCrosshair` now reuses one `local crosshairRayParams = RaycastParams.new()` (FilterType Exclude) and tracks `local crosshairNextRayAt = 0`. It computes `showDot` / `dotVisible = showDot and not scopeGui.Enabled` every frame (cheap), but returns before any raycast when the dot is hidden (lobby, downed, dead, scope up), only writes `BackgroundTransparency` when it changes (`~= 1` / `~= 0.2`), and runs the centre `ScreenPointToRay` + `workspace:Raycast` + `FindFirstAncestorOfClass("Model")` check at most every 0.09s (`crosshairNextRayAt = now + 0.09`). Colour and size are written only from those ticks. In 60s at 60 fps: 3600 raycasts -> 600 (-83%); reset `crosshairNextRayAt = 0` when hidden so showing the dot again raycasts on the next frame.
- **Compass strip 60 Hz -> 20 Hz + cached label widths:** precomputes `local cardinalWidths = {}` once for all 8 CARDINALS (`textWidth(info.text, info.size)`), adds `local compassAccum = 0`, primes it to 0.05 when the strip is enabled so the first visible frame updates immediately, resets on hide, and returns unless `compassAccum >= 0.05` (20 Hz). The cardinal loop uses `local w = cardinalWidths[index]`; old code called `textWidth` 8x per frame (28,800 calls in 60s) for cardinals vs 8 total now. Landmarks / waypoint / ash positions still update at 20 Hz.
- **Weather badge 60 Hz -> 20 Hz:** `local badgeAccum = 0`; visibility is still checked every frame (badge appears/disappears immediately with panels/lobby/downed), but the charge label, charge bar, stroke colour/thickness/transparency writes only run when `badgeAccum >= 0.05` (reset to 1 when visibility flips so it paints at once). `chargeFlash` still decays every frame.
- **Weather particles: smaller pools + 30 Hz updates:** rain `for _ = 1, 80` -> `for _ = 1, 56` (80 -> 56 streaks, -30%); ash `for index = 1, 64` with `isEmber = index > 52` -> `for index = 1, 50` with `isEmber = index > 40` (52 flakes + 12 embers -> 40 flakes + 10 embers, -22%); mist stays 10. `local weatherFxAccum = 0` batches `updateRain` / `updateMist` / `updateAsh` at `1 / 30` with `local fxDelta = weatherFxAccum` (accumulated dt keeps fall/drift speeds mathematically identical). At 60 fps: rain CFrame writes 4800 -> 1680/s, ash 3840 -> 1500/s, mist 600 -> 300/s; total 9,240 -> 3,480/s (-62%).
- **Low-HP / heartbeat overlay fast path:** `local lowHpFxActive = false` plus an `anyArrow` scan. When no arrow is active and (`not alive` or `smoothed < 0.001 and textShown < 0.02 and hitFlash < 0.001`), the loop clears edges / warning / arrows once if `lowHpFxActive` was set and returns before the double-beat `exp` maths, edge colour/transparency writes, warning text layout and arrow geometry. Old loop wrote 4 edge colour/transparency values + 2 warning positions every frame even at full health (21,600 property writes in 60s); now 0 while healthy. A hit at full health still runs the hit flash and its 0.95s red arrow (about 60 frames of work), then skips again; below 35% HP the pulse/warning runs every frame as before.
- **Downed overlay early return:** `if not downed and now >= reviveFlashUntil and not wasDowned and not downGui.Enabled then return end` at the top of its RenderStepped loop - no per-frame work while not downed.

**Server changes (`Game.server.luau`, top-level locals stay 252)**
- **Zombie animation level-of-detail (biggest win):** Heartbeat caches `local playerRootPositions = {}` once per frame from each character's HumanoidRootPart. At the bottom of the zombie loop, bosses (`zombie.isBoss`) and zombies with an active `zombie.special` still animate every frame. Ordinary zombies pick an interval from the nearest cached player root (3D squared distance): > 16900 (130 studs) -> `0.25s` (4 Hz), > 4900 (70 studs) -> `1 / 15` (15 Hz), > 784 (28 studs) -> `1 / 30` (30 Hz), otherwise every frame. `zombie.animAccum` accumulates skipped delta; skipped frames pass `animDelta = nil` (no `animateZombie` / `animateDog` call, so all per-limb CFrame writes and trig are skipped), update frames pass the accumulated dt, and coming back near flushes any leftover into the next frame. Accumulated time keeps `walkPhase` and `walkBlend` mathematically identical (verified in tests). Movement/PivotTo, targeting, attacks, shamble-on-move, stun handling and `State.zombieShamble` are unchanged. A mixed 100-zombie sample (20 near, 30 at 45 studs, 30 at 100 studs, 20 at 200 studs) drops from 100 animation calls/frame to ~43.8 (-56%), with a bigger cut when most of the horde is far away (ambient horde can grow to 350).
- **Door loop uses the cached roots:** the `State.doors` loop no longer calls `Players:GetPlayers()` + character lookup for every door every frame; it iterates `playerRootPositions`. Same squared-distance threshold 42 (unchanged). For 30 doors this cuts root lookups from 30/frame to 1/frame (solo) or 120/frame to 4/frame (4 players); the same list feeds the zombie LOD distance check.

**Tests / verification**
- `luau-compile`: client + server compile clean. Server global audit unchanged (`non-standard: {}`). Top-level `local` lines: server 252 (zero added), client 114 (+3 new v69 locals: `crosshairRayParams`, `crosshairNextRayAt`, `weatherFxAccum`, well under the 200-local cap).
- `test_perf_v69.luau`: **77 checks pass** - crosshair 3600 -> 600 raycasts/60s (-83%), zero while hidden, max gap <= 0.11s, immediate refresh on re-show; compass 3600 -> ~1200 updates/60s (-67%), cardinal `textWidth` calls 28,800 -> 8, max gap <= 0.067s, immediate first frame; low-HP overlay 0 writes / all frames skipped at full health (old 21,600 writes), hit flash + 0.95s arrow still runs (~805 writes for under a second, then skips), low health still runs every frame, dead frames skipped; weather pools 80 -> 56 rain, 64 -> 50 ash (40 + 10), CFrame writes 9,240 -> 3,480/s (-62%), 30 Hz ticks ~1800/60s with accumulated dt = elapsed and rain falling exactly 70 studs/s / 4200 studs in 60s; weather badge 3600 -> ~1200 updates; downed overlay idle when not downed and still pulses while downed; zombie LOD 3600 calls near 28 studs, 1800 mid (30 Hz), ~900 far (15 Hz), ~225-240 very far (~4 Hz), bosses/specials 3600, phases and walkBlend identical at every LOD, boundary thresholds 27.9/28.1/69.9/70.1/129.9/130.1 verified, mixed 100-zombie horde ~44 calls/frame (-56%), all-near horde stays 100/frame; door root reads 30 -> 1 (1 player), 120 -> 4 (4 players), door threshold 42 unchanged.
- `check_v69.py`: all source checks pass - client crosshair throttle / hidden reset / guarded transparency / reused params tokens, compass accumulator + cached widths tokens, weather pool counts + 30 Hz accumulator + `fxDelta` calls, badge accumulator, low-HP fast path tokens, downed early return, server `playerRootPositions` cache + door loop + zombie LOD intervals/accumulator/animDelta call tokens, old every-frame calls absent, top-level local counts 252 / 114, text-cap audit, README + WORKLOG v69 docs.
- Older checks updated for intentional changes: README status line v68 -> v69 (playtest range v48-v69) in `check_audio.py`, `check_v59.py`, `check_items_v62.py`, `check_graphics_v61.py`, `check_zombies_v63.py`, `check_hud_v64.py`, `check_text_v65.py`, `check_lobby_v66.py`, `check_v67.py`, `check_mouse_v68.py`; client top-level local count 111 -> 114 in `check_hud_v64.py`, `check_lobby_v66.py`, `check_text_v65.py`, `check_v67.py`, `check_mouse_v68.py`; `check_mouse_v68.py` crosshair token updated for the throttled dot (showDot + dotVisible + guarded transparency); `check_zombies_v63.py` dog call token updated from `delta` to `animDelta`. All older Luau tests pass (`test_mouse_v68` 100, `test_v67` 383, `test_lobby_ui_v66` 264, `test_text_v65` 327, `test_hud_v64` 325, `test_zombies_v63` 16432, `test_v59` 451, `test_graphics_v61` 356, `test_items_v62` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, plus the rest) and every `check_*.py` passes.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1108.6 KB / 1,135,212 bytes**); XML re-validated and contains the v69 tokens (`crosshairNextRayAt = now + 0.09`, `cardinalWidths[index]`, `compassAccum < 0.05`, `weatherFxAccum >= 1 / 30`, `for _ = 1, 56 do`, `for index = 1, 50 do`, `badgeAccum < 0.05`, `local lowHpFxActive = false`, `local playerRootPositions = {}`, `zombie.animAccum = acc`, `interval = 1 / 30`).
- README: status v69 / playtest range v48-v69, intro sentence, v69 highlight bullet, new v69 code-map bullet, roadmap checked item, new v69 performance-notes known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. Play a normal run in town: the crosshair dot should still turn red and grow over zombies (with at most ~0.1s delay), the compass strip should still feel smooth, and shooting/aiming should be unchanged.
2. Let the horde grow (5-15+ minutes) and fight around buildings: far/background zombies should still walk, lurch and attack exactly as before; only their limb swing is stepped down when they are 28+ studs away, and bosses/specials should look fully smooth.
3. Try a thunderstorm / ash fall: rain streaks and ash flakes should look similar (slightly fewer parts) and still fall at the same speed.
4. Get to low HP, get hit, and die once: the red pulse, hit flash, arrows, warning text, downed overlay and lobby should all behave as before.
5. If it is still laggy, tell me where/when (town start vs big horde vs thunderstorm vs lobby/bunker) and roughly what the CPU/GPU looks like; the next easy trims are the Bloom effect, further weather pool/LOD tuning or lowering distant zombie updates.


### 2026-12-23 - v70: Remove the physical lobby step tiles (lobby actions are corner UI only)

**Feedback that started this pass**
- Asked whether the lobby actions should still be on the floor tiles after the v66 UI buttons existed; recommended dropping the tiles (accidental coin spends when walking over an upgrade tile, extra billboards/clutter, duplicate code paths to maintain). Reply: "yeah delete it".

**What changed (server only - `Game.server.luau`, zero new top-level locals, client untouched)**
- Inside `buildLobby()`, deleted the whole v67 step-on pad block: `local stepPads = {}`, `local function addStepPad(px, pz, color, title, price, blurb, action, arg)` (its inner `makePad` call, 7 x 0.24 x 7 resized tile, `CanCollide = false`, `CanTouch = true`, `padUi.pad.Touched:Connect` handler and `table.insert(stepPads, marker)`), all seven `addStepPad(...)` calls (SKIN SPIN, SKIN LOCKER, PLAY - GO TO FORT, SPEED UPGRADE, HEALTH UPGRADE, GUN SLOT UPGRADE, DAMAGE UPGRADE), and the `task.spawn` manager loop (`task.wait(0.15)`, `entry.inside[player]` cleanup).
- `buildLobby()` now creates **no `makePad` parts and no `Touched` connections** at all; the lobby floor holds only the spawn, welcome sign, lamps, spinning `SkinDisplay` model and the v67 lobby `LeaderboardBoard` (at -30, 255.9, -700 facing the spawn).
- Kept `State.lobbyAction = function(player, action, arg)` and the `LobbyAction` RemoteEvent wiring exactly as they were: the corner UI buttons remain the only way to spin (`SkinSpin`), cycle skins (`SkinLocker`), buy upgrades (`Upgrade_speed` / `Upgrade_health` / `Upgrade_slots` / `Upgrade_damage` in the top-left UPGRADES menu) and return to town (`PlayButton`, bottom-middle). Every action is still ignored unless `playerInLobby(player)` is true.
- Kept `State.spinPadPosition` (spin-reward pop-up anchor above the display), `State.spinDisplay`, `State.buyPermDamage`, all fort / challenge / bunker `makePad` pads, both leaderboard boards and all balance values from v67-v69.
- Updated comments in `buildLobby`, `State.lobbyAction` and the `LobbyAction` remote block to say the step pads were removed in v70.

**Tests / verification**
- `luau-compile`: server + client compile clean. Server global audit unchanged (`non-standard: {}`). Top-level `local` lines unchanged (server 252, client 114); git diff for this pass touches only `Game.server.luau` plus docs/place.
- `test_v70.luau`: **103 checks pass** - seven corner UI buttons cover spin / cycle / play / speed / health / slots / damage and keep their places (top-right skins, top-left menu rows in order, bottom-middle PLAY); every lobby click routes once, refreshes the UI, buys only its own upgrade and PLAY leaves the lobby; every button is ignored in town; all seven former tile spots in the lobby are dead (walking over them fires 0 actions, buys nothing, does not teleport, and the old 0.15s manager loop does zero work across 600 simulated frames); lobby leaderboard board stays at (-30, 255.9, -700) with its 16 x 0.5 x 10 footprint clear of spawn and inside the left floor; skin display stays at (14, 256, -700), welcome sign at (0, 259, -700), lamps 8 above the floor; both leaderboard boards still receive identical live text.
- `check_v70.py`: all source checks pass - absence of `stepPads`, `addStepPad`, seven tile calls, `Touched` and `marker.inside` tokens; `buildLobby` has no `makePad(` or `Touched`; `State.lobbyAction` + `LobbyAction` forwarding intact with exactly one `State.lobbyAction(player, action, arg)` call (from the remote); lobby leaderboard board, display, spawn, sign, lamps, fort/challenge/bunker pads still present; scope counts 252 / 114, text-cap audit, client untouched, README + WORKLOG v70 docs.
- Older checks updated: README status line v69 -> v70 (playtest range v48-v70) in all check scripts; `check_lobby_v66.py` now expects the v70 no-tile state again (no `addStepPad`, no `makePad(`, no `Touched` in `buildLobby`; v66 UI tests unchanged); `check_v67.py` section 4 now asserts the step tiles were removed while crow gating/nerf, zombie slowdown, boss charge trim, both leaderboard boards and the shared `State.lobbyAction` / `LobbyAction` path remain, and its README token list reflects the v70 docs. All Luau tests pass (`test_v70` 103, `test_perf_v69` 77, `test_mouse_v68` 100, `test_v67` 383, `test_lobby_ui_v66` 264, `test_text_v65` 327, `test_hud_v64` 325, `test_zombies_v63` 16432, `test_v59` 451, `test_graphics_v61` 356, `test_items_v62` 188, `test_audio` 94, `test_food_pouch` 44, `test_weapon_tiers` 325, `test_v56` 95, `test_weather_hp` 72, plus the rest) and every `check_*.py` passes.
- `python build\build_rbxlx.py` rebuilt `ZombieWaveDefense.rbxlx` (**1105.2 KB / 1,131,703 bytes**); XML re-validated and contains the v70 markers (`v70: the lobby UI`, `The v67 step-on floor tiles were removed (accidental purchases + clutter)`, `physical step pads from v67 were removed again in v70`) and none of the deleted tile tokens (`local stepPads = {}`, `addStepPad(`, `padUi.pad.Touched:Connect`, `marker.inside[player] = true`).
- README: status v70 / playtest range v48-v70, intro sentence, v66 note + v67 update notes, new v70 highlight bullet, death-lobby section (removed step-on pads bullet replaced by "No floor tiles (v70)", mouse/server bullet wording, upgrade and skins tables lose the Step-on tile column, one-action sentence), v67 code-map line + new v70 code-map bullet, roadmap v70 checked item, v66/v67 known-limits notes and new v70 known-limits bullet.

**Not playtested in Studio** - quick human checks:
1. Die once and walk around the lobby floor: there should be no glowing step tiles or floor labels, and walking over the old spots must not buy upgrades, spin skins or send you to town.
2. Click the top-right **SKIN SPIN - 500 COINS** and **SKIN LOCKER - FREE**, top-left **UPGRADES** (menu rows Speed / Health / Gun Slots / Damage) and bottom-middle **PLAY**: they should work exactly as before.
3. The lobby leaderboard board should still be on the left wall, with the spinning gun display, welcome sign and lamps unchanged.
4. In town, fort / challenge / bunker pads should still work by click, and none of the lobby UI should show.
