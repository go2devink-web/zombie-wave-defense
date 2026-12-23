--[[
	ZOMBIE TOWN SURVIVAL - OPEN WORLD UPDATE
	One server script that builds the whole game, then runs it.

	The fort is the safehouse, and the whole town is infested: every building
	spawns a horde of about ten zombies when a player gets close, while ambient
	zombies roam the map and respawn forever. Loot food, flashlights, cash and
	free guns, then survive.

	Everything worth tuning lives in CONFIG / WEAPONS / NEW_TOWN below.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local MessagingService = game:GetService("MessagingService")

Players.RespawnTime = 4
Players.CharacterAutoLoads = true

-- Different town layout on every server.
math.randomseed(os.time())

----------------------------------------------------------------
-- CONFIG
----------------------------------------------------------------
local CONFIG = {
	startingCoins = 100,
	coinsPerKill = 10,
	sprintMultiplier = 1.35,

	-- Permanent lobby upgrades get more expensive with every level.
	permSpeedCosts = { 200, 350, 550, 800, 1100 },
	permHealthCosts = { 200, 350, 550, 800, 1100 },
	permSlotCosts = { 300, 750, 1500 },
	permDamageCosts = { 200, 350, 550, 800, 1100 },
	permDamagePerLevel = 0.10,
	maxPermDamage = 5,

	aimSpeedMultiplier = 0.55,
	aimSpreadMultiplier = 0.45,

	xpLevelBase = 80,
	xpLevelStep = 40,
	dailyRewards = { 100, 150, 200, 300, 400, 500, 750 },
	streakBonuses = {
		{ kills = 10, coins = 50, name = "KILLING SPREE" },
		{ kills = 25, coins = 120, name = "RAMPAGE" },
		{ kills = 50, coins = 250, name = "UNSTOPPABLE" },
		{ kills = 100, coins = 500, name = "LEGENDARY" },
	},
	-- Variants that count as "special" mutants for challenges / achievements.
	specialKillVariants = {
		brute = true, juggernaut = true, hivemother = true,
		boss1 = true, boss2 = true, boss3 = true, doctor = true, mech = true,
	},

	hordeSafetyLimit = 350,
	ambientStart = 8,
	ambientGrowthInterval = 25,
	ambientGrowthAmount = 2,
	ambientSpawnEvery = 1.2,
	ambientSpawnGroup = 3,
	interiorStart = 4,
	interiorGrowthInterval = 45,
	respawnDelay = 10,
	skinCost = 500,

	-- v67: every ground zombie, dog, boss and boss chase speed is multiplied
	-- by this one number inside spawnZombieAt (sprinter bursts too).
	zombieSpeedMultiplier = 0.8,

	interiorPerBuilding = 10,
	interiorActivateRange = 80,
	interiorDespawnRange = 120,
	interiorHP = 34,
	interiorHPBonus = 14,
	interiorSpeed = 7,
	interiorDamage = 9,

	ambientHP = 48,
	ambientHPBonus = 18,
	ambientSpeed = 8.5,
	ambientDamage = 12,

	crawlerChance = 0.10,
	crawlerHP = 20,
	crawlerSpeed = 5.5,
	crawlerDamage = 5,
	crawlerCoins = 5,

	sprinterHP = 38,
	sprinterSpeed = 6.5,
	sprinterBurstSpeed = 11,
	sprinterDamage = 9,
	sprinterCoins = 12,

	spitterHP = 60,
	spitterSpeed = 4.5,
	spitterDamage = 8,
	spitterCoins = 15,
	spitterRange = 65,
	spitterCooldown = 3.5,
	poisonDamage = 4,
	poisonDuration = 6,
	poisonRadius = 8,

	bloaterHP = 110,
	bloaterSpeed = 4.0,
	bloaterDamage = 12,
	bloaterCoins = 25,
	bloaterBurstDamage = 26,
	bloaterBurstRadius = 12,

	stalkerHP = 36,
	stalkerSpeed = 13.2,
	stalkerDamage = 14,
	stalkerCoins = 22,

	juggernautHP = 520,
	juggernautSpeed = 4.4,
	juggernautDamage = 28,
	juggernautCoins = 85,
	juggernautArmor = 0.55,
	juggernautStructureDamage = 14,

	hiveMotherHP = 420,
	hiveMotherSpeed = 5.2,
	hiveMotherDamage = 20,
	hiveMotherCoins = 90,
	hiveMotherSummonCooldown = 9,
	hiveMotherBroodCount = 2,
	hiveMotherBroodCap = 4,

	-- Infected animals: dogs sprint, lunge and bite; crows circle overhead and
	-- swoop down to peck. See the "INFECTED ANIMALS" block before BOOT.
	-- v67: crows only start spawning once the longest active run reaches
	-- crowStartSeconds (5 minutes), and they now have less HP, hit softer,
	-- fly slower and dive far less often.
	dogHP = 52,
	dogHPBonus = 12,
	dogSpeed = 15.5,
	dogDamage = 14,
	dogCoins = 14,
	crowStartSeconds = 300,
	crowHP = 16,
	crowHPBonus = 4,
	crowSpeed = 12,
	crowDamage = 6,
	crowCoins = 12,

	zombieWallDamage = 4,
	zombieWireDamage = 8,
	zombieAggroRange = 32,

	wallMaxHP = 1000,
	wallRepairAmount = 350,

	gunRange = 300,
	minCooldown = 0.045,
	damagePerLevel = 0.12,
	firePerLevel = 0.04,

	damageCost = 80,
	fireCost = 80,
	healthCost = 60,
	repairCost = 60,
	maxDamageLevel = 6,
	maxFireLevel = 5,
	maxHealthLevel = 4,

	wireCost = 120,
	wireUpgradeCost = 220,
	maxWireLevel = 3,
	wireHP = 450,
	wireHPPerLevel = 150,
	wireContactDamage = 6,
	wireContactDamagePerLevel = 2,
	wireContactRadius = 4.5,

	turretCost = 250,
	turretUpgradeCost = 300,
	maxTurretLevel = 5,
	turretBaseDamage = 12,
	turretDamagePerLevel = 6,
	turretRange = 70,
	turretRangePerLevel = 12,
	turretCooldown = 0.55,

	rocketSpeed = 120,
	rocketRange = 300,
	-- Fallback blast for any rocket weapon without blast fields (all four
	-- launchers set their own blastRadius / blastDamage in WEAPONS).
	rocketRadius = 12,
	rocketDamage = 90,

	foodRespawn = 45,
	ammoRespawn = 55,

	-- Survival: hunger + thirst slowly drain while alive in town.
	hungerDrainSeconds = 8,
	thirstDrainSeconds = 5,
	starveDamageEvery = 2,
	starveMinHealth = 1,
	jeepGunCap = 4,
	jeepFoodCap = 10,

	-- Building, resources and vehicles.
	woodRespawn = 40,
	fuelRespawn = 45,
	woodPerPickup = 2,
	maxWood = 60,
	maxFuelCans = 6,
	fuelPerCan = 40,
	fuelTankMax = 100,
	fuelUsePerSecond = 1.5,
	plankHP = 100,
	doorHP = 160,
	doorRespawnSeconds = 120,
	maxBarricades = 450,
	maxBarricadesPerPlayer = 70,
	buildRange = 20,

	-- Weapon mods (lootable attachments; any mod fits any gun, one per slot).
	maxModBag = 8,
	modRespawn = 70,
	modActionCooldown = 0.12,

	-- Weapon tiers + gun racks (v57): tier 2-5 guns unlock by surviving in the
	-- current run; a taken gun rack restocks after gunRackRespawn seconds.
	gunRackRespawn = 150,

	-- House closets + bandages (v59): one lootable closet per residential
	-- house; 60% gun / 25% medkit / 15% bandage, restocks after 150s.
	closetRespawn = 150,
	bandageHeal = 25,

	-- Crafting, traps and roadkill (v56). Materials (scrap metal, copper,
	-- silver) come from world pickups and zombie drops; the crafting bench
	-- (C) turns them plus wood / fuel cans into placeable traps.
	maxMaterial = 99,
	metalRespawn = 70,
	copperRespawn = 85,
	silverRespawn = 110,
	maxActiveTraps = 5,
	trapPlaceCooldown = 0.6,
	roadkillMinSpeed = 12,
	roadkillDamagePerSpeed = 3.2,
	roadkillMinDamage = 40,
	roadkillMaxDamage = 110,
	roadkillBossMul = 0.35,
}

-- Compact town bounds: 430 x 470 studs (was 1000 x 1000) so almost every
-- landmark is in view from the fort. X runs west-east, Z runs south-north.
local MAP = { minX = -240, maxX = 240, minZ = -300, maxZ = 372 }

----------------------------------------------------------------
-- CONTENT
----------------------------------------------------------------
local WEAPONS = {
	{
		id = "pistol",
		name = "PISTOL",
		damage = 18,
		cooldown = 0.28,
		pellets = 1,
		spread = 0,
		handleSize = Vector3.new(0.3, 0.3, 1.4),
		color = Color3.fromRGB(48, 50, 58),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(150, 155, 168),
		gripColor = Color3.fromRGB(46, 34, 28),
		gripMaterial = Enum.Material.Leather,
		parts = {
			{ "Slide", Vector3.new(0.34, 0.14, 1.3), Vector3.new(0, 0.21, 0), "body" },
			{ "Barrel", Vector3.new(0.18, 0.18, 0.4), Vector3.new(0, 0.05, -0.82), "dark" },
			{ "Muzzle", Vector3.new(0.24, 0.24, 0.12), Vector3.new(0, 0.05, -1.04), "accent" },
			{ "Grip", Vector3.new(0.28, 0.72, 0.34), Vector3.new(0, -0.48, 0.48), "grip" },
			{ "TriggerGuard", Vector3.new(0.08, 0.22, 0.4), Vector3.new(0, -0.24, -0.02), "dark" },
			{ "SightFront", Vector3.new(0.08, 0.1, 0.1), Vector3.new(0, 0.32, -0.58), "accent" },
			{ "SightRear", Vector3.new(0.14, 0.1, 0.1), Vector3.new(0, 0.32, 0.52), "accent" },
			{ "Ejector", Vector3.new(0.36, 0.06, 0.3), Vector3.new(0, 0.2, 0.12), "accent" },
		},
	},
	{
		id = "smg",
		name = "SMG",
		damage = 14,
		cooldown = 0.10,
		pellets = 1,
		spread = 0.025,
		handleSize = Vector3.new(0.28, 0.34, 1.9),
		color = Color3.fromRGB(58, 62, 72),
		accentColor = Color3.fromRGB(110, 118, 134),
		gripColor = Color3.fromRGB(38, 40, 46),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "Barrel", Vector3.new(0.16, 0.16, 0.55), Vector3.new(0, 0.06, -1.2), "dark" },
			{ "Muzzle", Vector3.new(0.24, 0.24, 0.14), Vector3.new(0, 0.06, -1.52), "dark" },
			{ "Stock", Vector3.new(0.16, 0.42, 0.7), Vector3.new(0, -0.02, 1.25), "dark" },
			{ "StockPad", Vector3.new(0.24, 0.5, 0.14), Vector3.new(0, -0.02, 1.64), "accent" },
			{ "Magazine", Vector3.new(0.2, 0.72, 0.34), Vector3.new(0, -0.55, -0.15), "dark" },
			{ "MagBase", Vector3.new(0.24, 0.1, 0.38), Vector3.new(0, -0.94, -0.15), "accent" },
			{ "Foregrip", Vector3.new(0.18, 0.3, 0.2), Vector3.new(0, -0.32, -0.68), "grip" },
			{ "TopRail", Vector3.new(0.12, 0.1, 0.9), Vector3.new(0, 0.27, 0), "accent" },
			{ "Sight", Vector3.new(0.08, 0.14, 0.12), Vector3.new(0, 0.36, -0.55), "dark" },
		},
	},
	{
		id = "magnum",
		name = "MAGNUM",
		damage = 58,
		cooldown = 0.40,
		pellets = 1,
		spread = 0.004,
		handleSize = Vector3.new(0.3, 0.34, 1.6),
		color = Color3.fromRGB(46, 46, 54),
		accentColor = Color3.fromRGB(205, 170, 90),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(122, 82, 48),
		gripMaterial = Enum.Material.Wood,
		parts = {
			{ "Barrel", Vector3.new(0.2, 0.2, 1.25), Vector3.new(0, 0.12, -1.05), "body" },
			{ "BarrelRib", Vector3.new(0.08, 0.1, 1.2), Vector3.new(0, 0.25, -1.05), "accent" },
			{ "Muzzle", Vector3.new(0.26, 0.26, 0.12), Vector3.new(0, 0.12, -1.72), "dark" },
			{ "Cylinder", Vector3.new(0.52, 0.48, 0.48), Vector3.new(0, 0.08, -0.08), "accent", "cyl" },
			{ "CylinderPin", Vector3.new(0.58, 0.14, 0.14), Vector3.new(0, 0.08, -0.08), "dark", "cyl" },
			{ "Grip", Vector3.new(0.28, 0.85, 0.36), Vector3.new(0, -0.5, 0.56), "grip" },
			{ "TriggerGuard", Vector3.new(0.08, 0.22, 0.42), Vector3.new(0, -0.24, 0.04), "dark" },
			{ "Hammer", Vector3.new(0.12, 0.26, 0.16), Vector3.new(0, 0.28, 0.72), "dark" },
			{ "SightFront", Vector3.new(0.08, 0.1, 0.1), Vector3.new(0, 0.32, -1.55), "accent" },
		},
	},
	{
		id = "shotgun",
		name = "SHOTGUN",
		damage = 16,
		cooldown = 0.75,
		pellets = 8,
		spread = 0.10,
		handleSize = Vector3.new(0.36, 0.36, 2.2),
		color = Color3.fromRGB(96, 74, 50),
		bodyMaterial = Enum.Material.Wood,
		accentColor = Color3.fromRGB(70, 74, 82),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(106, 72, 42),
		gripMaterial = Enum.Material.Wood,
		glowColor = Color3.fromRGB(255, 200, 90),
		parts = {
			{ "Barrel", Vector3.new(0.3, 0.24, 1.4), Vector3.new(0, 0.14, -1.5), "dark" },
			{ "Tube", Vector3.new(0.2, 0.2, 1.2), Vector3.new(0, -0.12, -1.45), "dark" },
			{ "Pump", Vector3.new(0.46, 0.3, 0.6), Vector3.new(0, -0.3, -0.62), "grip" },
			{ "Receiver", Vector3.new(0.4, 0.42, 0.6), Vector3.new(0, 0, 0.2), "accent" },
			{ "Stock", Vector3.new(0.32, 0.56, 1.0), Vector3.new(0, -0.22, 1.45), "grip" },
			{ "StockPad", Vector3.new(0.3, 0.62, 0.16), Vector3.new(0, -0.22, 2.0), "dark" },
			{ "Bead", Vector3.new(0.08, 0.08, 0.08), Vector3.new(0, 0.3, -2.15), "glow" },
			{ "TriggerGuard", Vector3.new(0.08, 0.22, 0.4), Vector3.new(0, -0.28, 0.15), "dark" },
		},
	},
	{
		id = "rifle",
		name = "BATTLE RIFLE",
		damage = 46,
		cooldown = 0.26,
		pellets = 1,
		spread = 0.006,
		handleSize = Vector3.new(0.32, 0.32, 2.4),
		color = Color3.fromRGB(38, 44, 52),
		accentColor = Color3.fromRGB(190, 160, 86),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(34, 36, 42),
		gripMaterial = Enum.Material.Leather,
		glowColor = Color3.fromRGB(90, 190, 255),
		parts = {
			{ "Barrel", Vector3.new(0.16, 0.16, 0.95), Vector3.new(0, 0.04, -1.75), "dark" },
			{ "Muzzle", Vector3.new(0.26, 0.26, 0.18), Vector3.new(0, 0.04, -2.28), "accent" },
			{ "Handguard", Vector3.new(0.4, 0.36, 0.9), Vector3.new(0, 0.02, -1.05), "accent" },
			{ "Stock", Vector3.new(0.24, 0.5, 0.95), Vector3.new(0, -0.08, 1.65), "body" },
			{ "StockPad", Vector3.new(0.26, 0.56, 0.16), Vector3.new(0, -0.08, 2.16), "dark" },
			{ "Magazine", Vector3.new(0.22, 0.62, 0.4), Vector3.new(0, -0.5, 0.15), "dark" },
			{ "MagBase", Vector3.new(0.26, 0.08, 0.44), Vector3.new(0, -0.85, 0.15), "accent" },
			{ "Scope", Vector3.new(0.24, 0.24, 0.9), Vector3.new(0, 0.4, 0), "dark" },
			{ "ScopeLens", Vector3.new(0.2, 0.2, 0.08), Vector3.new(0, 0.4, -0.48), "glow" },
			{ "ScopeLensBack", Vector3.new(0.2, 0.2, 0.08), Vector3.new(0, 0.4, 0.48), "glow" },
			{ "ScopeMountF", Vector3.new(0.12, 0.14, 0.14), Vector3.new(0, 0.32, -0.35), "dark" },
			{ "ScopeMountB", Vector3.new(0.12, 0.14, 0.14), Vector3.new(0, 0.32, 0.35), "dark" },
			{ "Grip", Vector3.new(0.2, 0.5, 0.24), Vector3.new(0, -0.42, 0.7), "grip" },
		},
	},
	{
		id = "flamethrower",
		name = "FLAMETHROWER",
		-- v54 balance: 7 dmg / 0.06s gave 467 DPS in its sweet spot - the top
		-- boss DPS in the game. A light trim only: cooldown 0.06s -> 0.066s
		-- (424 DPS, about -9%), so shots-to-kill are unchanged and it still
		-- melts crowds up close.
		damage = 7,
		cooldown = 0.066,
		pellets = 4,
		spread = 0.14,
		range = 38,
		maxTracers = 4,
		tracerColor = Color3.fromRGB(255, 150, 50),
		tracerThickness = 0.3,
		handleSize = Vector3.new(0.4, 0.4, 2.2),
		color = Color3.fromRGB(98, 66, 46),
		bodyMaterial = Enum.Material.CorrodedMetal,
		accentColor = Color3.fromRGB(188, 68, 46),
		accentMaterial = Enum.Material.CorrodedMetal,
		gripColor = Color3.fromRGB(42, 38, 36),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(255, 170, 60),
		parts = {
			{ "Nozzle", Vector3.new(0.26, 0.26, 0.9), Vector3.new(0, 0.04, -1.5), "dark" },
			{ "NozzleRing", Vector3.new(0.42, 0.42, 0.16), Vector3.new(0, 0.04, -1.98), "accent" },
			{ "Pilot", Vector3.new(0.12, 0.12, 0.12), Vector3.new(0, 0.04, -2.1), "glow" },
			{ "HeatShield", Vector3.new(0.58, 0.58, 0.5), Vector3.new(0, 0.04, -0.9), "dark" },
			{ "TankL", Vector3.new(1.2, 0.5, 0.5), Vector3.new(-0.48, -0.08, 0.35), "accent", "cyl" },
			{ "TankR", Vector3.new(1.2, 0.5, 0.5), Vector3.new(0.48, -0.08, 0.35), "accent", "cyl" },
			{ "TankBandL", Vector3.new(0.12, 0.56, 0.56), Vector3.new(-0.48, -0.08, 0.1), "dark" },
			{ "TankBandR", Vector3.new(0.12, 0.56, 0.56), Vector3.new(0.48, -0.08, 0.1), "dark" },
			{ "Hose", Vector3.new(0.14, 0.14, 1.0), Vector3.new(0, -0.36, 0.9), "dark" },
			{ "RearGrip", Vector3.new(0.2, 0.5, 0.24), Vector3.new(0, -0.45, 0.75), "grip" },
			{ "Gauge", Vector3.new(0.14, 0.14, 0.14), Vector3.new(-0.48, 0.22, 0.35), "glow" },
			{ "CarryBar", Vector3.new(0.5, 0.12, 0.12), Vector3.new(0, 0.42, 0.2), "dark" },
		},
	},
	{
		id = "sniper",
		name = "SNIPER",
		damage = 260,
		cooldown = 1.15,
		pellets = 1,
		spread = 0.001,
		pierce = 4,
		range = 520,
		tracerColor = Color3.fromRGB(190, 235, 255),
		tracerThickness = 0.16,
		handleSize = Vector3.new(0.32, 0.32, 2.8),
		color = Color3.fromRGB(50, 62, 50),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(92, 98, 102),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(80, 62, 44),
		gripMaterial = Enum.Material.Wood,
		glowColor = Color3.fromRGB(140, 230, 255),
		parts = {
			{ "Barrel", Vector3.new(0.12, 0.12, 1.9), Vector3.new(0, 0.06, -2.3), "dark" },
			{ "MuzzleBrake", Vector3.new(0.28, 0.28, 0.34), Vector3.new(0, 0.06, -3.32), "accent" },
			{ "Handguard", Vector3.new(0.36, 0.34, 0.9), Vector3.new(0, 0.02, -1.3), "grip" },
			{ "Stock", Vector3.new(0.26, 0.56, 1.3), Vector3.new(0, -0.1, 2.0), "body" },
			{ "StockPad", Vector3.new(0.28, 0.62, 0.16), Vector3.new(0, -0.1, 2.7), "dark" },
			{ "CheekRest", Vector3.new(0.24, 0.16, 0.7), Vector3.new(0, 0.3, 2.1), "grip" },
			{ "Scope", Vector3.new(0.26, 0.26, 1.15), Vector3.new(0, 0.44, 0), "dark" },
			{ "ScopeLensF", Vector3.new(0.22, 0.22, 0.08), Vector3.new(0, 0.44, -0.6), "glow" },
			{ "ScopeLensB", Vector3.new(0.22, 0.22, 0.08), Vector3.new(0, 0.44, 0.6), "glow" },
			{ "ScopeMountF", Vector3.new(0.12, 0.16, 0.14), Vector3.new(0, 0.34, -0.4), "dark" },
			{ "ScopeMountB", Vector3.new(0.12, 0.16, 0.14), Vector3.new(0, 0.34, 0.4), "dark" },
			{ "Bolt", Vector3.new(0.34, 0.08, 0.08), Vector3.new(0.2, 0.14, 0.85), "accent" },
			{ "Magazine", Vector3.new(0.2, 0.4, 0.3), Vector3.new(0, -0.38, 0.1), "dark" },
		},
	},
	{
		id = "minigun",
		name = "MINIGUN",
		damage = 19,
		cooldown = 0.055,
		pellets = 1,
		spread = 0.035,
		handleSize = Vector3.new(0.55, 0.55, 2.8),
		color = Color3.fromRGB(66, 70, 80),
		accentColor = Color3.fromRGB(148, 144, 112),
		accentMaterial = Enum.Material.CorrodedMetal,
		gripColor = Color3.fromRGB(36, 38, 44),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "Barrel1", Vector3.new(0.14, 0.14, 1.5), Vector3.new(0.19, 0, -2.05), "dark" },
			{ "Barrel2", Vector3.new(0.14, 0.14, 1.5), Vector3.new(-0.19, 0, -2.05), "dark" },
			{ "Barrel3", Vector3.new(0.14, 0.14, 1.5), Vector3.new(0, 0.19, -2.05), "dark" },
			{ "Barrel4", Vector3.new(0.14, 0.14, 1.5), Vector3.new(0, -0.19, -2.05), "dark" },
			{ "Barrel5", Vector3.new(0.14, 0.14, 1.5), Vector3.new(0.135, 0.135, -2.05), "dark" },
			{ "Barrel6", Vector3.new(0.14, 0.14, 1.5), Vector3.new(-0.135, -0.135, -2.05), "dark" },
			{ "RingFront", Vector3.new(0.62, 0.62, 0.16), Vector3.new(0, 0, -1.55), "accent" },
			{ "RingBack", Vector3.new(0.62, 0.62, 0.16), Vector3.new(0, 0, -2.6), "accent" },
			{ "AmmoBox", Vector3.new(0.66, 0.62, 0.95), Vector3.new(0, -0.62, 0.1), "accent" },
			{ "AmmoFeed", Vector3.new(0.2, 0.4, 0.3), Vector3.new(0, -0.35, 0.2), "dark" },
			{ "TopHandle", Vector3.new(0.14, 0.16, 1.1), Vector3.new(0, 0.46, 0.3), "grip" },
			{ "RearGrip", Vector3.new(0.24, 0.5, 0.24), Vector3.new(0, -0.45, 1.15), "grip" },
			{ "Motor", Vector3.new(0.6, 0.6, 0.5), Vector3.new(0, 0, 1.3), "dark" },
		},
	},
	{
		id = "railgun",
		name = "RAILGUN",
		damage = 190,
		cooldown = 0.9,
		pellets = 1,
		spread = 0,
		pierce = 8,
		range = 480,
		tracerColor = Color3.fromRGB(110, 240, 255),
		tracerThickness = 0.38,
		handleSize = Vector3.new(0.45, 0.45, 2.8),
		color = Color3.fromRGB(40, 48, 66),
		accentColor = Color3.fromRGB(190, 200, 220),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(30, 32, 38),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(110, 240, 255),
		parts = {
			{ "RailL", Vector3.new(0.14, 0.2, 1.9), Vector3.new(-0.22, 0.05, -2.0), "dark" },
			{ "RailR", Vector3.new(0.14, 0.2, 1.9), Vector3.new(0.22, 0.05, -2.0), "dark" },
			{ "Core", Vector3.new(0.18, 0.12, 1.7), Vector3.new(0, 0.05, -2.0), "glow" },
			{ "Coil1", Vector3.new(0.74, 0.74, 0.16), Vector3.new(0, 0.05, -1.5), "accent" },
			{ "Coil2", Vector3.new(0.74, 0.74, 0.16), Vector3.new(0, 0.05, -2.15), "accent" },
			{ "Coil3", Vector3.new(0.74, 0.74, 0.16), Vector3.new(0, 0.05, -2.8), "accent" },
			{ "Stock", Vector3.new(0.38, 0.52, 1.0), Vector3.new(0, -0.04, 1.75), "body" },
			{ "StockPad", Vector3.new(0.4, 0.58, 0.16), Vector3.new(0, -0.04, 2.3), "dark" },
			{ "Battery", Vector3.new(0.34, 0.5, 0.7), Vector3.new(0, -0.48, 0.35), "accent" },
			{ "BatteryCore", Vector3.new(0.2, 0.3, 0.2), Vector3.new(0, -0.48, -0.05), "glow" },
			{ "TopFin", Vector3.new(0.1, 0.3, 0.9), Vector3.new(0, 0.48, 0.2), "accent" },
			{ "RearGrip", Vector3.new(0.22, 0.48, 0.26), Vector3.new(0, -0.42, 0.95), "grip" },
			{ "ChargingHandle", Vector3.new(0.12, 0.12, 0.5), Vector3.new(0.35, 0.16, 0.6), "dark" },
		},
	},
	{
		id = "grenadelauncher",
		name = "GRENADE LAUNCHER",
		damage = 0,
		cooldown = 0.9,
		pellets = 1,
		spread = 0,
		rocket = true,
		blastRadius = 10,
		blastDamage = 85,
		projectileSpeed = 95,
		projectileSize = 0.42,
		projectileColor = Color3.fromRGB(255, 190, 70),
		tracerColor = Color3.fromRGB(255, 190, 70),
		handleSize = Vector3.new(0.5, 0.5, 2.4),
		color = Color3.fromRGB(60, 68, 50),
		accentColor = Color3.fromRGB(130, 120, 80),
		accentMaterial = Enum.Material.CorrodedMetal,
		gripColor = Color3.fromRGB(36, 38, 40),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "Barrel", Vector3.new(0.5, 0.5, 1.1), Vector3.new(0, 0.08, -1.6), "dark" },
			{ "MuzzleRing", Vector3.new(0.64, 0.64, 0.18), Vector3.new(0, 0.08, -2.2), "accent" },
			{ "Drum", Vector3.new(0.6, 0.74, 0.74), Vector3.new(0, -0.18, 0.05), "accent", "cyl" },
			{ "DrumHub", Vector3.new(0.68, 0.2, 0.2), Vector3.new(0, -0.18, 0.05), "dark", "cyl" },
			{ "Stock", Vector3.new(0.3, 0.52, 0.85), Vector3.new(0, -0.1, 1.55), "body" },
			{ "StockPad", Vector3.new(0.32, 0.58, 0.16), Vector3.new(0, -0.1, 2.02), "dark" },
			{ "SightLadder", Vector3.new(0.14, 0.5, 0.12), Vector3.new(0, 0.5, 0.35), "dark" },
			{ "SightTop", Vector3.new(0.2, 0.12, 0.2), Vector3.new(0, 0.78, 0.35), "accent" },
			{ "TopRail", Vector3.new(0.12, 0.12, 0.8), Vector3.new(0, 0.36, 0.1), "accent" },
			{ "RearGrip", Vector3.new(0.22, 0.5, 0.26), Vector3.new(0, -0.44, 1.05), "grip" },
		},
	},
	{
		id = "rpg",
		name = "RPG",
		damage = 0,
		cooldown = 1.5,
		pellets = 1,
		spread = 0,
		rocket = true,
		blastRadius = 13,
		blastDamage = 110,
		projectileSpeed = 120,
		projectileSize = 0.5,
		projectileColor = Color3.fromRGB(255, 150, 50),
		handleSize = Vector3.new(0.75, 0.75, 3.2),
		color = Color3.fromRGB(78, 92, 52),
		accentColor = Color3.fromRGB(190, 70, 50),
		gripColor = Color3.fromRGB(36, 38, 40),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(255, 170, 70),
		parts = {
			{ "RingFront", Vector3.new(0.84, 0.84, 0.16), Vector3.new(0, 0, -1.4), "dark" },
			{ "RingBack", Vector3.new(0.84, 0.84, 0.16), Vector3.new(0, 0, 1.4), "dark" },
			{ "Warhead", Vector3.new(0.72, 0.72, 0.75), Vector3.new(0, 0, -2.0), "body" },
			{ "WarheadTip", Vector3.new(0.4, 0.4, 0.35), Vector3.new(0, 0, -2.52), "accent" },
			{ "Exhaust", Vector3.new(0.5, 0.5, 0.4), Vector3.new(0, 0, 1.85), "dark" },
			{ "Sight", Vector3.new(0.18, 0.5, 0.18), Vector3.new(0, 0.55, 0.15), "dark" },
			{ "SightLens", Vector3.new(0.14, 0.14, 0.06), Vector3.new(0, 0.6, 0.0), "glow" },
			{ "GripFront", Vector3.new(0.22, 0.52, 0.22), Vector3.new(0, -0.52, -0.3), "grip" },
			{ "GripRear", Vector3.new(0.22, 0.52, 0.22), Vector3.new(0, -0.52, 0.65), "grip" },
			{ "ShoulderPad", Vector3.new(0.3, 0.28, 0.7), Vector3.new(0, 0.5, 0.95), "grip" },
		},
	},
	{
		id = "viper",
		name = "VIPER SMG",
		damage = 11,
		cooldown = 0.064,
		pellets = 1,
		spread = 0.03,
		tracerColor = Color3.fromRGB(170, 255, 140),
		tracerThickness = 0.08,
		handleSize = Vector3.new(0.26, 0.34, 1.8),
		color = Color3.fromRGB(38, 60, 56),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(122, 235, 150),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(28, 32, 36),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(150, 255, 120),
		parts = {
			{ "Barrel", Vector3.new(0.16, 0.16, 0.7), Vector3.new(0, 0.05, -1.25), "dark" },
			{ "Suppressor", Vector3.new(0.85, 0.26, 0.26), Vector3.new(0, 0.05, -1.72), "accent", "cyl" },
			{ "Muzzle", Vector3.new(0.2, 0.2, 0.1), Vector3.new(0, 0.05, -2.17), "glow" },
			{ "Stock", Vector3.new(0.16, 0.4, 0.7), Vector3.new(0, -0.02, 1.2), "dark" },
			{ "StockPad", Vector3.new(0.24, 0.5, 0.14), Vector3.new(0, -0.02, 1.6), "accent" },
			{ "Magazine", Vector3.new(0.2, 0.92, 0.32), Vector3.new(0, -0.58, -0.15), "dark" },
			{ "MagGlow", Vector3.new(0.08, 0.66, 0.06), Vector3.new(0, -0.58, -0.34), "glow" },
			{ "Foregrip", Vector3.new(0.18, 0.34, 0.22), Vector3.new(0, -0.36, -0.72), "grip" },
			{ "TopRail", Vector3.new(0.12, 0.1, 1.0), Vector3.new(0, 0.26, 0.05), "accent" },
			{ "Sight", Vector3.new(0.1, 0.16, 0.16), Vector3.new(0, 0.37, -0.52), "dark" },
			{ "SightDot", Vector3.new(0.08, 0.08, 0.08), Vector3.new(0, 0.4, -0.64), "glow" },
		},
	},
	{
		id = "carbine",
		name = "ASSAULT CARBINE",
		damage = 27,
		cooldown = 0.115,
		pellets = 1,
		spread = 0.018,
		tracerColor = Color3.fromRGB(255, 214, 130),
		tracerThickness = 0.09,
		handleSize = Vector3.new(0.32, 0.34, 2.5),
		color = Color3.fromRGB(44, 50, 62),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(188, 148, 82),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(36, 36, 40),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(120, 220, 255),
		parts = {
			{ "Barrel", Vector3.new(0.16, 0.16, 0.95), Vector3.new(0, 0.05, -1.75), "dark" },
			{ "MuzzleBrake", Vector3.new(0.28, 0.28, 0.3), Vector3.new(0, 0.05, -2.33), "accent" },
			{ "Handguard", Vector3.new(0.38, 0.36, 0.95), Vector3.new(0, 0.02, -1.05), "accent" },
			{ "TopRail", Vector3.new(0.14, 0.1, 1.15), Vector3.new(0, 0.27, -0.9), "dark" },
			{ "Stock", Vector3.new(0.28, 0.5, 1.0), Vector3.new(0, -0.06, 1.78), "body" },
			{ "StockPad", Vector3.new(0.3, 0.56, 0.16), Vector3.new(0, -0.06, 2.33), "dark" },
			{ "Magazine", Vector3.new(0.22, 0.74, 0.38), Vector3.new(0, -0.55, 0.15), "dark" },
			{ "MagBase", Vector3.new(0.26, 0.09, 0.42), Vector3.new(0, -0.96, 0.15), "accent" },
			{ "Optic", Vector3.new(0.26, 0.24, 0.7), Vector3.new(0, 0.43, -0.35), "dark" },
			{ "OpticLens", Vector3.new(0.2, 0.18, 0.08), Vector3.new(0, 0.43, -0.73), "glow" },
			{ "Grip", Vector3.new(0.2, 0.5, 0.24), Vector3.new(0, -0.42, 0.7), "grip" },
			{ "Foregrip", Vector3.new(0.18, 0.38, 0.2), Vector3.new(0, -0.35, -1.05), "grip" },
			{ "ChargingHandle", Vector3.new(0.14, 0.12, 0.4), Vector3.new(0.3, 0.14, 0.45), "accent" },
		},
	},
	{
		id = "autoshotgun",
		name = "AUTO SHOTGUN",
		damage = 11,
		cooldown = 0.40,
		pellets = 7,
		spread = 0.115,
		maxTracers = 4,
		tracerColor = Color3.fromRGB(255, 190, 110),
		tracerThickness = 0.12,
		handleSize = Vector3.new(0.42, 0.42, 2.3),
		color = Color3.fromRGB(58, 60, 68),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(186, 66, 52),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(50, 38, 30),
		gripMaterial = Enum.Material.Leather,
		glowColor = Color3.fromRGB(255, 150, 80),
		parts = {
			{ "Barrel", Vector3.new(0.3, 0.24, 1.5), Vector3.new(0, 0.15, -1.5), "dark" },
			{ "Tube", Vector3.new(0.22, 0.22, 1.3), Vector3.new(0, -0.12, -1.45), "dark" },
			{ "HeatShield", Vector3.new(0.5, 0.46, 0.8), Vector3.new(0, 0.05, -1.05), "accent" },
			{ "Muzzle", Vector3.new(0.5, 0.26, 0.2), Vector3.new(0, 0.15, -2.28), "accent" },
			{ "Drum", Vector3.new(0.62, 0.66, 0.66), Vector3.new(0, -0.36, -0.05), "accent", "cyl" },
			{ "DrumHub", Vector3.new(0.7, 0.2, 0.2), Vector3.new(0, -0.36, -0.05), "dark", "cyl" },
			{ "Stock", Vector3.new(0.34, 0.56, 1.0), Vector3.new(0, -0.2, 1.5), "grip" },
			{ "StockPad", Vector3.new(0.32, 0.62, 0.16), Vector3.new(0, -0.2, 2.04), "dark" },
			{ "TopRail", Vector3.new(0.14, 0.1, 1.25), Vector3.new(0, 0.37, 0.15), "accent" },
			{ "Sight", Vector3.new(0.1, 0.18, 0.2), Vector3.new(0, 0.48, -0.45), "dark" },
			{ "GlowDot", Vector3.new(0.08, 0.08, 0.08), Vector3.new(0, 0.5, -0.56), "glow" },
			{ "Foregrip", Vector3.new(0.22, 0.36, 0.42), Vector3.new(0, -0.33, -0.68), "dark" },
		},
	},
	{
		id = "crossbow",
		name = "CROSSBOW",
		damage = 230,
		cooldown = 1.0,
		pellets = 1,
		spread = 0.001,
		pierce = 3,
		range = 380,
		tracerColor = Color3.fromRGB(175, 255, 120),
		tracerThickness = 0.16,
		handleSize = Vector3.new(0.34, 0.32, 2.4),
		color = Color3.fromRGB(92, 66, 42),
		bodyMaterial = Enum.Material.Wood,
		accentColor = Color3.fromRGB(150, 158, 168),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(64, 46, 32),
		gripMaterial = Enum.Material.Leather,
		glowColor = Color3.fromRGB(170, 255, 110),
		parts = {
			{ "Stock", Vector3.new(0.32, 0.48, 0.9), Vector3.new(0, -0.06, 1.65), "body" },
			{ "StockPad", Vector3.new(0.34, 0.56, 0.16), Vector3.new(0, -0.06, 2.14), "dark" },
			{ "Rail", Vector3.new(0.2, 0.16, 2.0), Vector3.new(0, 0.18, -0.8), "dark" },
			{ "BowL", Vector3.new(1.2, 0.14, 0.24), Vector3.new(-1.05, 0.22, -1.45), "accent" },
			{ "BowR", Vector3.new(1.2, 0.14, 0.24), Vector3.new(1.05, 0.22, -1.45), "accent" },
			{ "StringL", Vector3.new(0.06, 0.06, 1.0), Vector3.new(-0.55, 0.22, -0.95), "glow" },
			{ "StringR", Vector3.new(0.06, 0.06, 1.0), Vector3.new(0.55, 0.22, -0.95), "glow" },
			{ "Trigger", Vector3.new(0.1, 0.3, 0.2), Vector3.new(0, -0.26, 0.45), "dark" },
			{ "Grip", Vector3.new(0.24, 0.52, 0.28), Vector3.new(0, -0.42, 0.68), "grip" },
			{ "Crank", Vector3.new(0.42, 0.18, 0.18), Vector3.new(0, 0.05, 0.72), "accent" },
			{ "Scope", Vector3.new(0.26, 0.14, 0.62), Vector3.new(0, 0.38, -0.1), "dark" },
			{ "ScopeLens", Vector3.new(0.18, 0.1, 0.08), Vector3.new(0, 0.38, -0.45), "glow" },
			{ "BoltTip", Vector3.new(0.1, 0.1, 0.36), Vector3.new(0, 0.22, -1.98), "glow" },
		},
	},
	{
		id = "frostcannon",
		name = "FROST CANNON",
		damage = 5,
		cooldown = 0.055,
		pellets = 5,
		spread = 0.11,
		range = 42,
		maxTracers = 5,
		tracerColor = Color3.fromRGB(165, 235, 255),
		tracerThickness = 0.26,
		handleSize = Vector3.new(0.44, 0.44, 2.3),
		color = Color3.fromRGB(196, 222, 236),
		bodyMaterial = Enum.Material.Ice,
		accentColor = Color3.fromRGB(70, 150, 222),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(36, 46, 60),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(165, 240, 255),
		parts = {
			{ "Nozzle", Vector3.new(0.3, 0.3, 0.95), Vector3.new(0, 0.04, -1.55), "dark" },
			{ "NozzleRing", Vector3.new(0.48, 0.48, 0.2), Vector3.new(0, 0.04, -2.05), "accent" },
			{ "CryoCore", Vector3.new(0.26, 0.26, 0.26), Vector3.new(0, 0.04, -2.2), "glow" },
			{ "CryoChamber", Vector3.new(0.68, 0.68, 0.62), Vector3.new(0, 0.04, -0.85), "glow" },
			{ "TankL", Vector3.new(1.25, 0.5, 0.5), Vector3.new(-0.5, -0.08, 0.35), "accent", "cyl" },
			{ "TankR", Vector3.new(1.25, 0.5, 0.5), Vector3.new(0.5, -0.08, 0.35), "accent", "cyl" },
			{ "TankBandL", Vector3.new(0.12, 0.56, 0.56), Vector3.new(-0.5, -0.08, 0.1), "dark" },
			{ "TankBandR", Vector3.new(0.12, 0.56, 0.56), Vector3.new(0.5, -0.08, 0.1), "dark" },
			{ "FrostFinL", Vector3.new(0.1, 0.44, 0.7), Vector3.new(-0.32, 0.36, -0.45), "accent" },
			{ "FrostFinR", Vector3.new(0.1, 0.44, 0.7), Vector3.new(0.32, 0.36, -0.45), "accent" },
			{ "Hose", Vector3.new(0.14, 0.14, 1.0), Vector3.new(0, -0.36, 0.9), "dark" },
			{ "RearGrip", Vector3.new(0.2, 0.52, 0.24), Vector3.new(0, -0.45, 0.78), "grip" },
			{ "Gauge", Vector3.new(0.14, 0.14, 0.14), Vector3.new(-0.5, 0.22, 0.35), "glow" },
		},
	},
	{
		id = "lmg",
		name = "LMG",
		damage = 22,
		cooldown = 0.08,
		pellets = 1,
		spread = 0.035,
		maxTracers = 2,
		range = 320,
		tracerColor = Color3.fromRGB(255, 205, 120),
		tracerThickness = 0.1,
		handleSize = Vector3.new(0.5, 0.5, 2.8),
		color = Color3.fromRGB(58, 68, 52),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(132, 126, 98),
		accentMaterial = Enum.Material.CorrodedMetal,
		gripColor = Color3.fromRGB(36, 38, 34),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "Barrel", Vector3.new(0.18, 0.18, 1.7), Vector3.new(0, 0.05, -2.1), "dark" },
			{ "MuzzleBrake", Vector3.new(0.32, 0.32, 0.36), Vector3.new(0, 0.05, -3.05), "accent" },
			{ "Shroud", Vector3.new(0.36, 0.36, 1.1), Vector3.new(0, 0.05, -1.45), "accent" },
			{ "BipodL", Vector3.new(0.12, 0.7, 0.14), Vector3.new(-0.34, -0.34, -1.95), "dark" },
			{ "BipodR", Vector3.new(0.12, 0.7, 0.14), Vector3.new(0.34, -0.34, -1.95), "dark" },
			{ "CarryHandle", Vector3.new(0.16, 0.22, 0.7), Vector3.new(0, 0.46, -0.85), "grip" },
			{ "Stock", Vector3.new(0.34, 0.52, 1.1), Vector3.new(0, -0.06, 1.85), "body" },
			{ "StockPad", Vector3.new(0.36, 0.6, 0.16), Vector3.new(0, -0.06, 2.45), "dark" },
			{ "AmmoBox", Vector3.new(0.62, 0.56, 0.86), Vector3.new(0, -0.54, 0.2), "accent" },
			{ "AmmoBelt", Vector3.new(0.16, 0.5, 0.34), Vector3.new(0, -0.36, -0.28), "dark" },
			{ "TopRail", Vector3.new(0.14, 0.1, 1.0), Vector3.new(0, 0.33, 0.05), "dark" },
			{ "RearGrip", Vector3.new(0.22, 0.52, 0.26), Vector3.new(0, -0.44, 1.05), "grip" },
			{ "Foregrip", Vector3.new(0.22, 0.4, 0.24), Vector3.new(0, -0.38, -1.05), "grip" },
		},
	},
	{
		id = "tesla",
		name = "TESLA RIFLE",
		damage = 64,
		cooldown = 0.28,
		pellets = 1,
		spread = 0.006,
		pierce = 5,
		range = 360,
		tracerColor = Color3.fromRGB(125, 225, 255),
		tracerThickness = 0.22,
		handleSize = Vector3.new(0.38, 0.4, 2.6),
		color = Color3.fromRGB(36, 46, 64),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(206, 142, 72),
		accentMaterial = Enum.Material.CorrodedMetal,
		gripColor = Color3.fromRGB(28, 32, 40),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(120, 225, 255),
		parts = {
			{ "BarrelCore", Vector3.new(0.2, 0.2, 1.5), Vector3.new(0, 0.08, -1.8), "glow" },
			{ "Coil1", Vector3.new(0.22, 0.6, 0.6), Vector3.new(0, 0.08, -1.25), "accent", "cyl" },
			{ "Coil2", Vector3.new(0.22, 0.56, 0.56), Vector3.new(0, 0.08, -1.65), "accent", "cyl" },
			{ "Coil3", Vector3.new(0.2, 0.52, 0.52), Vector3.new(0, 0.08, -2.02), "accent", "cyl" },
			{ "Coil4", Vector3.new(0.18, 0.48, 0.48), Vector3.new(0, 0.08, -2.36), "accent", "cyl" },
			{ "ProngL", Vector3.new(0.1, 0.1, 0.5), Vector3.new(-0.22, 0.08, -2.72), "accent" },
			{ "ProngR", Vector3.new(0.1, 0.1, 0.5), Vector3.new(0.22, 0.08, -2.72), "accent" },
			{ "Capacitor", Vector3.new(0.52, 0.62, 0.72), Vector3.new(0, -0.42, 0.15), "dark" },
			{ "CapacitorCore", Vector3.new(0.32, 0.44, 0.5), Vector3.new(0, -0.42, 0.15), "glow" },
			{ "Stock", Vector3.new(0.32, 0.5, 1.0), Vector3.new(0, -0.04, 1.72), "body" },
			{ "StockPad", Vector3.new(0.34, 0.56, 0.16), Vector3.new(0, -0.04, 2.26), "dark" },
			{ "RearGrip", Vector3.new(0.22, 0.54, 0.26), Vector3.new(0, -0.44, 0.9), "grip" },
			{ "Meter", Vector3.new(0.2, 0.16, 0.5), Vector3.new(0.28, 0.3, 0.35), "glow" },
			{ "TopHandle", Vector3.new(0.14, 0.18, 0.7), Vector3.new(0, 0.44, -0.35), "dark" },
		},
	},
	{
		id = "plasma",
		name = "PLASMA RIFLE",
		damage = 90,
		cooldown = 0.22,
		pellets = 1,
		spread = 0.003,
		pierce = 3,
		range = 420,
		tracerColor = Color3.fromRGB(225, 130, 255),
		tracerThickness = 0.24,
		handleSize = Vector3.new(0.42, 0.42, 2.8),
		color = Color3.fromRGB(52, 44, 72),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(190, 172, 226),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(32, 30, 44),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(230, 110, 255),
		parts = {
			{ "Barrel", Vector3.new(0.26, 0.26, 1.0), Vector3.new(0, 0.08, -2.05), "dark" },
			{ "Emitter1", Vector3.new(0.24, 0.56, 0.56), Vector3.new(0, 0.08, -1.5), "accent", "cyl" },
			{ "Emitter2", Vector3.new(0.24, 0.5, 0.5), Vector3.new(0, 0.08, -1.95), "glow", "cyl" },
			{ "Emitter3", Vector3.new(0.24, 0.64, 0.64), Vector3.new(0, 0.08, -2.55), "accent", "cyl" },
			{ "CoreLens", Vector3.new(0.16, 0.36, 0.36), Vector3.new(0, 0.08, -2.76), "glow", "cyl" },
			{ "PlasmaCell", Vector3.new(0.42, 0.46, 0.9), Vector3.new(0, 0.38, 0.35), "glow" },
			{ "CellFrameF", Vector3.new(0.52, 0.56, 0.14), Vector3.new(0, 0.38, -0.12), "accent" },
			{ "CellFrameB", Vector3.new(0.52, 0.56, 0.14), Vector3.new(0, 0.38, 0.82), "accent" },
			{ "Stock", Vector3.new(0.32, 0.5, 1.0), Vector3.new(0, -0.06, 1.75), "body" },
			{ "StockPad", Vector3.new(0.34, 0.58, 0.16), Vector3.new(0, -0.06, 2.3), "dark" },
			{ "VentL", Vector3.new(0.08, 0.18, 0.9), Vector3.new(-0.25, 0.06, -0.55), "glow" },
			{ "VentR", Vector3.new(0.08, 0.18, 0.9), Vector3.new(0.25, 0.06, -0.55), "glow" },
			{ "RearGrip", Vector3.new(0.22, 0.54, 0.26), Vector3.new(0, -0.44, 0.92), "grip" },
			{ "TopFin", Vector3.new(0.12, 0.34, 0.8), Vector3.new(0, 0.52, 1.2), "accent" },
		},
	},
	{
		id = "rocketpod",
		name = "ROCKET POD",
		damage = 0,
		cooldown = 0.8,
		pellets = 1,
		spread = 0,
		rocket = true,
		blastRadius = 8,
		blastDamage = 70,
		projectileSpeed = 150,
		projectileSize = 0.34,
		projectileColor = Color3.fromRGB(255, 170, 70),
		handleSize = Vector3.new(0.62, 0.56, 2.6),
		color = Color3.fromRGB(68, 74, 58),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(150, 148, 128),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(36, 38, 40),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(255, 160, 70),
		parts = {
			{ "Tube1", Vector3.new(1.6, 0.4, 0.4), Vector3.new(-0.22, 0.3, -1.65), "dark", "cyl" },
			{ "Tube2", Vector3.new(1.6, 0.4, 0.4), Vector3.new(0.22, 0.3, -1.65), "dark", "cyl" },
			{ "Tube3", Vector3.new(1.6, 0.4, 0.4), Vector3.new(-0.22, -0.12, -1.65), "dark", "cyl" },
			{ "Tube4", Vector3.new(1.6, 0.4, 0.4), Vector3.new(0.22, -0.12, -1.65), "dark", "cyl" },
			{ "Tip1", Vector3.new(0.14, 0.3, 0.3), Vector3.new(-0.22, 0.3, -2.48), "glow", "cyl" },
			{ "Tip2", Vector3.new(0.14, 0.3, 0.3), Vector3.new(0.22, 0.3, -2.48), "glow", "cyl" },
			{ "Tip3", Vector3.new(0.14, 0.3, 0.3), Vector3.new(-0.22, -0.12, -2.48), "glow", "cyl" },
			{ "Tip4", Vector3.new(0.14, 0.3, 0.3), Vector3.new(0.22, -0.12, -2.48), "glow", "cyl" },
			{ "PodRing", Vector3.new(0.28, 1.15, 1.15), Vector3.new(0, 0.09, -0.85), "accent", "cyl" },
			{ "Stock", Vector3.new(0.34, 0.52, 0.9), Vector3.new(0, -0.08, 1.55), "body" },
			{ "StockPad", Vector3.new(0.36, 0.6, 0.16), Vector3.new(0, -0.08, 2.03), "dark" },
			{ "Sight", Vector3.new(0.16, 0.46, 0.16), Vector3.new(0, 0.62, 0.3), "dark" },
			{ "SightLens", Vector3.new(0.12, 0.12, 0.08), Vector3.new(0, 0.68, 0.2), "glow" },
			{ "GripFront", Vector3.new(0.2, 0.5, 0.24), Vector3.new(0, -0.48, 0.15), "grip" },
			{ "GripRear", Vector3.new(0.22, 0.54, 0.26), Vector3.new(0, -0.48, 0.95), "grip" },
		},
	},
	{
		id = "doomsday",
		name = "DOOMSDAY LAUNCHER",
		damage = 0,
		cooldown = 2.1,
		pellets = 1,
		spread = 0,
		rocket = true,
		blastRadius = 16,
		blastDamage = 200,
		projectileSpeed = 110,
		projectileSize = 0.72,
		projectileColor = Color3.fromRGB(255, 65, 35),
		handleSize = Vector3.new(0.9, 0.9, 3.6),
		color = Color3.fromRGB(54, 42, 42),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(196, 58, 46),
		accentMaterial = Enum.Material.DiamondPlate,
		gripColor = Color3.fromRGB(34, 32, 34),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(255, 80, 40),
		parts = {
			{ "RingFront", Vector3.new(0.5, 1.32, 1.32), Vector3.new(0, 0, -1.65), "accent", "cyl" },
			{ "RingMid", Vector3.new(0.34, 1.24, 1.24), Vector3.new(0, 0, -0.2), "dark", "cyl" },
			{ "RingBack", Vector3.new(0.5, 1.32, 1.32), Vector3.new(0, 0, 1.45), "accent", "cyl" },
			{ "Warhead", Vector3.new(0.9, 0.72, 0.72), Vector3.new(0, 0, -2.35), "body", "cyl" },
			{ "WarheadTip", Vector3.new(0.55, 0.44, 0.44), Vector3.new(0, 0, -2.82), "glow", "cyl" },
			{ "WarningBand", Vector3.new(0.22, 1.02, 1.02), Vector3.new(0, 0, -1.05), "glow", "cyl" },
			{ "Exhaust", Vector3.new(0.4, 0.82, 0.82), Vector3.new(0, 0, 2.05), "dark", "cyl" },
			{ "Sight", Vector3.new(0.22, 0.56, 0.22), Vector3.new(0, 0.74, 0.3), "dark" },
			{ "SightLens", Vector3.new(0.16, 0.16, 0.08), Vector3.new(0, 0.82, 0.19), "glow" },
			{ "GripFront", Vector3.new(0.24, 0.56, 0.26), Vector3.new(0, -0.64, -0.45), "grip" },
			{ "GripRear", Vector3.new(0.24, 0.56, 0.26), Vector3.new(0, -0.64, 0.75), "grip" },
			{ "ShoulderPad", Vector3.new(0.38, 0.34, 0.9), Vector3.new(0, 0.68, 1.05), "grip" },
			{ "VentTop", Vector3.new(0.42, 0.2, 0.8), Vector3.new(0, 0.62, -0.55), "dark" },
		},
	},
	-- MELEE (kind = "melee"): short-range swings that can hit several zombies in
	-- an arc in front of you. No ammo, no reload - just swing cooldown. Used by
	-- the special branch in shoot() -> State.meleeAttack.
	{
		id = "axe",
		name = "FIRE AXE",
		kind = "melee",
		damage = 60,
		cooldown = 0.62,
		range = 8,
		arcDeg = 60,
		maxTargets = 3,
		pellets = 1,
		spread = 0,
		handleSize = Vector3.new(0.2, 0.2, 3.0),
		color = Color3.fromRGB(126, 96, 64),
		bodyMaterial = Enum.Material.Wood,
		accentColor = Color3.fromRGB(196, 200, 208),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(48, 40, 36),
		gripMaterial = Enum.Material.Rubber,
		glowColor = Color3.fromRGB(255, 126, 64),
		parts = {
			{ "AxeGrip", Vector3.new(0.25, 0.25, 0.9), Vector3.new(0, 0, 0.85), "grip" },
			{ "AxePommel", Vector3.new(0.28, 0.28, 0.18), Vector3.new(0, 0, 1.55), "accent" },
			{ "AxeHead", Vector3.new(0.16, 1.5, 0.95), Vector3.new(0, 0.36, -1.2), "accent" },
			{ "AxeBlade", Vector3.new(0.08, 1.74, 0.26), Vector3.new(0, 0.36, -1.76), "glow" },
			{ "AxePoll", Vector3.new(0.22, 0.46, 0.42), Vector3.new(0, 0.36, -0.66), "dark" },
			{ "AxeCollar", Vector3.new(0.3, 0.34, 0.24), Vector3.new(0, 0.04, -0.92), "dark" },
		},
	},
	{
		id = "bat",
		name = "BASEBALL BAT",
		kind = "melee",
		damage = 34,
		cooldown = 0.42,
		range = 7,
		arcDeg = 55,
		maxTargets = 2,
		pellets = 1,
		spread = 0,
		handleSize = Vector3.new(0.22, 0.22, 2.6),
		color = Color3.fromRGB(168, 122, 76),
		bodyMaterial = Enum.Material.Wood,
		accentColor = Color3.fromRGB(196, 156, 104),
		accentMaterial = Enum.Material.Wood,
		gripColor = Color3.fromRGB(44, 38, 36),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "BatGrip", Vector3.new(0.25, 0.25, 0.85), Vector3.new(0, 0, 0.78), "grip" },
			{ "BatKnob", Vector3.new(0.32, 0.32, 0.16), Vector3.new(0, 0, 1.26), "grip" },
			{ "BatBarrel", Vector3.new(0.44, 0.44, 1.95), Vector3.new(0, 0, -0.82), "accent" },
			{ "BatBand", Vector3.new(0.46, 0.46, 0.1), Vector3.new(0, 0, -0.15), "dark" },
		},
	},
	{
		id = "spikedbat",
		name = "SPIKED BAT",
		kind = "melee",
		damage = 48,
		cooldown = 0.52,
		range = 7.4,
		arcDeg = 56,
		maxTargets = 3,
		pellets = 1,
		spread = 0,
		handleSize = Vector3.new(0.22, 0.22, 2.6),
		color = Color3.fromRGB(112, 102, 94),
		bodyMaterial = Enum.Material.Wood,
		accentColor = Color3.fromRGB(206, 212, 222),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(40, 36, 34),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "SpikedGrip", Vector3.new(0.25, 0.25, 0.85), Vector3.new(0, 0, 0.78), "grip" },
			{ "SpikedKnob", Vector3.new(0.32, 0.32, 0.16), Vector3.new(0, 0, 1.26), "grip" },
			{ "SpikedBarrel", Vector3.new(0.44, 0.44, 1.95), Vector3.new(0, 0, -0.82), "body" },
			{ "SpikeUpA", Vector3.new(0.13, 0.36, 0.13), Vector3.new(0, 0.36, -1.25), "accent" },
			{ "SpikeDownA", Vector3.new(0.13, 0.36, 0.13), Vector3.new(0, -0.36, -1.25), "accent" },
			{ "SpikeUpB", Vector3.new(0.13, 0.36, 0.13), Vector3.new(0, 0.36, -0.7), "accent" },
			{ "SpikeDownB", Vector3.new(0.13, 0.36, 0.13), Vector3.new(0, -0.36, -0.7), "accent" },
			{ "SpikeUpC", Vector3.new(0.13, 0.36, 0.13), Vector3.new(0, 0.38, -1.55), "accent" },
			{ "SpikeDownC", Vector3.new(0.13, 0.36, 0.13), Vector3.new(0, -0.38, -1.55), "accent" },
			{ "SpikeSideL", Vector3.new(0.34, 0.13, 0.13), Vector3.new(-0.34, 0, -0.95), "accent" },
			{ "SpikeSideR", Vector3.new(0.34, 0.13, 0.13), Vector3.new(0.34, 0, -0.95), "accent" },
			{ "SpikeSideL2", Vector3.new(0.34, 0.13, 0.13), Vector3.new(-0.34, 0, -1.5), "accent" },
			{ "SpikeSideR2", Vector3.new(0.34, 0.13, 0.13), Vector3.new(0.34, 0, -1.5), "accent" },
		},
	},
	-- THROWABLES (kind = "throw"): limited ammo per pickup (State.throwAmmo);
	-- re-taking one from a rack refills it. Thrown by shoot() -> State.throwWeapon.
	{
		id = "shuriken",
		name = "SHURIKEN",
		kind = "throw",
		throwType = "shuriken",
		ammo = 12,
		damage = 28,
		cooldown = 0.22,
		pellets = 1,
		spread = 0,
		projectileSpeed = 96,
		pierce = 2,
		gravity = 0,
		handleSize = Vector3.new(0.34, 0.14, 0.34),
		color = Color3.fromRGB(140, 146, 158),
		bodyMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(206, 214, 226),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(42, 44, 50),
		gripMaterial = Enum.Material.Rubber,
		parts = {
			{ "StarBladeA", Vector3.new(1.0, 0.045, 0.16), Vector3.new(0, 0.12, -0.2), "accent", nil, { 0, math.rad(45), 0 } },
			{ "StarBladeB", Vector3.new(1.0, 0.045, 0.16), Vector3.new(0, 0.12, -0.2), "accent", nil, { 0, math.rad(-45), 0 } },
			{ "StarHub", Vector3.new(0.24, 0.2, 0.24), Vector3.new(0, 0.12, -0.2), "dark" },
		},
	},
	{
		id = "dagger",
		name = "THROWING KNIVES",
		kind = "throw",
		throwType = "dagger",
		ammo = 5,
		damage = 92,
		cooldown = 0.5,
		pellets = 1,
		spread = 0,
		projectileSpeed = 116,
		pierce = 1,
		gravity = 0,
		handleSize = Vector3.new(0.12, 0.2, 0.55),
		color = Color3.fromRGB(86, 82, 78),
		bodyMaterial = Enum.Material.Leather,
		accentColor = Color3.fromRGB(208, 214, 224),
		accentMaterial = Enum.Material.Metal,
		gripColor = Color3.fromRGB(60, 52, 46),
		gripMaterial = Enum.Material.Leather,
		parts = {
			{ "KnifeBlade", Vector3.new(0.06, 0.28, 1.15), Vector3.new(0, 0.02, -0.82), "accent" },
			{ "KnifeTip", Vector3.new(0.045, 0.17, 0.34), Vector3.new(0, 0.03, -1.52), "accent" },
			{ "KnifeGuard", Vector3.new(0.12, 0.46, 0.09), Vector3.new(0, 0.02, -0.22), "dark" },
			{ "KnifeButt", Vector3.new(0.14, 0.22, 0.1), Vector3.new(0, 0, 0.3), "accent" },
		},
	},
	{
		id = "molotov",
		name = "MOLOTOV",
		kind = "throw",
		throwType = "molotov",
		ammo = 4,
		damage = 22,
		cooldown = 0.85,
		pellets = 1,
		spread = 0,
		projectileSpeed = 46,
		gravity = 34,
		pierce = 1,
		blastRadius = 7.5,
		poolDps = 16,
		poolSeconds = 5,
		handleSize = Vector3.new(0.4, 0.44, 0.95),
		color = Color3.fromRGB(96, 128, 98),
		bodyMaterial = Enum.Material.Glass,
		accentColor = Color3.fromRGB(210, 96, 60),
		accentMaterial = Enum.Material.SmoothPlastic,
		gripColor = Color3.fromRGB(196, 188, 170),
		gripMaterial = Enum.Material.Fabric,
		glowColor = Color3.fromRGB(255, 148, 48),
		parts = {
			{ "BottleNeck", Vector3.new(0.2, 0.2, 0.5), Vector3.new(0, 0.16, 0.66), "body" },
			{ "Rag", Vector3.new(0.16, 0.16, 0.5), Vector3.new(0, 0.16, 1.05), "grip" },
			{ "RagFlame", Vector3.new(0.2, 0.2, 0.26), Vector3.new(0, 0.16, 1.36), "glow" },
			{ "FuelLabel", Vector3.new(0.43, 0.46, 0.36), Vector3.new(0, 0, -0.08), "accent" },
		},
	},
}

local WEAPON_BY_ID = {}
for _, weapon in ipairs(WEAPONS) do
	WEAPON_BY_ID[weapon.id] = weapon
end

local WEAPON_RANKS = {
	pistol = 1,
	smg = 2,
	viper = 3,
	magnum = 4,
	shotgun = 5,
	rifle = 6,
	carbine = 7,
	autoshotgun = 8,
	flamethrower = 9,
	frostcannon = 10,
	crossbow = 11,
	sniper = 12,
	lmg = 13,
	minigun = 14,
	tesla = 15,
	railgun = 16,
	plasma = 17,
	grenadelauncher = 18,
	rpg = 19,
	rocketpod = 20,
	doomsday = 21,
	shuriken = 22,
	dagger = 23,
	molotov = 24,
	bat = 25,
	spikedbat = 26,
	axe = 27,
}

local BOSS_MILESTONES = {
	{ kills = 100, variant = "boss1" },
	{ kills = 300, variant = "boss2" },
	{ kills = 500, variant = "boss3" },
}

local BOSS_INFO = {
	boss1 = { name = "THE ABOMINATION", hp = 2500, speed = 6, damage = 25, coins = 500, baseY = 5.7 },
	boss2 = { name = "SPRINT REAPER", hp = 1800, speed = 16, damage = 30, coins = 750, baseY = 6.1 },
	boss3 = { name = "MUTANT COLOSSUS", hp = 5000, speed = 20, damage = 50, coins = 1500, baseY = 6.1 },
	doctor = { name = "THE DOCTOR", hp = 3000, speed = 8.5, damage = 30, coins = 1000, baseY = 4.1 },
	mech = { name = "ZOMBIE MECH", hp = 12000, speed = 6, damage = 60, coins = 5000, baseY = 34 },
}

-- Underground research bunker directly below Mercy Hospital.
local BUNKER = {
	cx = 0,
	cz = -260,
	floorY = -75,
	halfX = 27,
	halfZ = 22,
	minX = -24,
	maxX = 24,
	minZ = -279,
	maxZ = -241,
	arrival = Vector3.new(4, -71.8, -243),
	hospitalExit = Vector3.new(6, 3.3, -243.5),
	doctorSpawn = Vector3.new(0, 0, -268),
	-- The Doctor is the only boss that respawns on a timer: 10 minutes after
	-- each defeat (B7 can no longer be farmed every 90 seconds). The kill
	-- milestone bosses (100 / 300 / 500) and the Mech (every 1,000 kills) are
	-- one-shot milestones and do not use this timer.
	respawnDelay = 600,
	maxMinions = 4,
	blindInterval = 14,
	blindDuration = 2.8,
	summonInterval = 11,
	firstBlind = 6,
	firstSummon = 2.5,
}

local FOOD_DEFS = {
	burger = { name = "BURGER", heal = 30, hunger = 30, thirst = 0 },
	soda = { name = "SODA", heal = 15, hunger = 5, thirst = 22 },
	beans = { name = "CANNED FOOD", heal = 20, hunger = 30, thirst = 0 },
	medkit = { name = "MEDKIT", heal = 60, hunger = 0, thirst = 0 },
	water = { name = "WATER", heal = 5, hunger = 0, thirst = 45 },
}

local SKINS = {
	{ id = "gold", name = "GOLD", color = Color3.fromRGB(255, 205, 60), material = Enum.Material.Neon },
	{ id = "ice", name = "ICE", color = Color3.fromRGB(140, 225, 255), material = Enum.Material.Metal },
	{ id = "lava", name = "LAVA", color = Color3.fromRGB(255, 90, 40), material = Enum.Material.Neon },
	{ id = "jade", name = "JADE", color = Color3.fromRGB(70, 225, 150), material = Enum.Material.Marble },
	{ id = "shadow", name = "SHADOW", color = Color3.fromRGB(95, 70, 160), material = Enum.Material.Metal },
	{ id = "candy", name = "CANDY", color = Color3.fromRGB(255, 125, 200), material = Enum.Material.SmoothPlastic },
	{ id = "circuit", name = "CIRCUIT", color = Color3.fromRGB(80, 255, 220), material = Enum.Material.Neon },
	{ id = "rust", name = "RUST", color = Color3.fromRGB(160, 95, 55), material = Enum.Material.CorrodedMetal },
	-- Exclusive drop from destroying the Zombie Mech. Never appears in the 500-coin skin spin.
	{
		id = "mech",
		name = "MECH CORE",
		color = Color3.fromRGB(48, 52, 62),
		material = Enum.Material.CorrodedMetal,
		glowColor = Color3.fromRGB(255, 78, 36),
		labelColor = Color3.fromRGB(255, 122, 66),
		exclusive = true,
	},
	-- Exclusive trophy for ending the infection (finishing the finale): not in
	-- the spin, unlocked for everyone present when the cure is broadcast.
	{
		id = "cure",
		name = "CUREBORN",
		color = Color3.fromRGB(170, 250, 222),
		material = Enum.Material.Neon,
		glowColor = Color3.fromRGB(90, 255, 190),
		labelColor = Color3.fromRGB(140, 245, 205),
		exclusive = true,
	},
}

local SKIN_BY_ID = {}
for _, skin in ipairs(SKINS) do
	SKIN_BY_ID[skin.id] = skin
end

local MAX_PERM_SPEED = 5
local MAX_PERM_HEALTH = 5
local MAX_PERM_SLOTS = 3

local TURRET_SLOTS = {
	Vector3.new(-46, 0, -46),
	Vector3.new(46, 0, -46),
	Vector3.new(-46, 0, -70),
	Vector3.new(46, 0, -70),
}

local WIRE_SLOTS = {
	Vector3.new(-44, 0, -30),
	Vector3.new(-22, 0, -30),
	Vector3.new(0, 0, -30),
	Vector3.new(22, 0, -30),
	Vector3.new(44, 0, -30),
}

local GOLD = Color3.fromRGB(255, 214, 110)
local WHITE = Color3.fromRGB(240, 240, 240)
local GREEN = Color3.fromRGB(110, 230, 130)
local YELLOW = Color3.fromRGB(250, 210, 90)
local RED = Color3.fromRGB(255, 95, 85)
local WOOD = Color3.fromRGB(104, 78, 50)

local State = {
	wallHP = CONFIG.wallMaxHP,
	wallMaxHP = CONFIG.wallMaxHP,
	wallAlive = true,

	zombies = {},
	zombieByModel = {},
	spawnPoints = {},
	barriers = {},
	fireLights = {},
	turrets = {},
	turretLevel = 1,
	wires = {},
	wireLevel = 1,
	buildings = {},
	hospitalCenter = nil,
	poisonPools = {},
	pendingRespawns = {},
	hordePopulated = {},
	survivalStart = {},
	bestSurvival = {},
	loading = {},
	loaded = {},
	permSpeed = {},
	permHealth = {},
	permSlots = {},
	permDamage = {},
	maxSlots = {},
	sprinting = {},
	aiming = {},
	-- Downed + revive system (see the "DOWNED + REVIVE" block before BOOT).
	downed = {},
	secondWind = {},
	reviveCount = {},
	level = {},
	xp = {},
	dailyDay = {},
	dailyStreak = {},
	lifeKills = {},
	streakTier = {},
	-- Challenges + achievements + titles (see the block of the same name before BOOT).
	dailyDay = {},
	dailyStats = {},
	dailyClaimed = {},
	dailyNotified = {},
	weeklyWeek = {},
	weeklyStats = {},
	weeklyClaimed = {},
	weeklyNotified = {},
	lifetimeStats = {},
	indexKills = {},
	achievements = {},
	selectedTitle = {},
	challengeTab = {},
	challengePage = {},
	phase = "day",
	dayNumber = 1,
	phaseEndsAt = 0,
	atmosphere = nil,
	colorCorrection = nil,
	clouds = nil,
	bloodMoon = false,
	weather = "clear",
	weatherEndsAt = 0,
	weatherSeq = 0,
	lightningSeq = 0,
	stormChargeUntil = 0,
	stormChargeSeq = 0,
	stormChargeAnnouncedWeather = 0,
	supplyDrop = nil,
	nextSupplyAt = nil,
	mech = nil,
	mechFog = false,
	nextMechKills = 1000,
	totalKills = 0,
	nextBossMilestone = 1,
	bunker = { active = false, doctor = nil, cooldownUntil = 0, lastPlayerSeen = 0 },
	baseSpawn = nil,
	lobbySpawn = nil,
	spinDisplay = nil,
	spinPadPosition = nil,
	skin = {},
	ownedSkins = {},
	bossKills = {},
	cures = {},
	resume = {},
	hunger = {},
	thirst = {},
	hungerWarned = {},
	thirstWarned = {},
	starveTick = {},
	streetLights = {},
	jeeps = {},
	vehicles = {},
	doors = {},
	wood = {},
	fuelCans = {},
	-- Crafting (v56): material inventories, crafted trap kits, rate limits,
	-- lifetime counters and the list of live traps in the world.
	materials = {},
	trapKit = {},
	craftCooldown = {},
	placeCooldown = {},
	craftOpen = {},
	craftCount = {},
	roadkillCount = {},
	activeTraps = {},
	mapData = nil,
	-- Weapon tiers + rack restock state (v57).
	gunRacks = {},
	weaponTierNotified = {},
	-- Food & water pouch (v58): two carried consumable slots per player.
	foodSlots = {},
	foodUseAt = {},
	-- House closets (v59): server-wide list of live wardrobe closets.
	closets = {},
	barricades = {},
	barricadeGrid = {},
	barricadeCount = {},
	barricadeTotal = 0,
	buildCooldown = {},

	-- Weapon mods.
	modBag = {},
	weaponMods = {},
	modCooldown = {},
	throwAmmo = {},
	molotovFires = {},
	-- Ammo system (see the "AMMO SYSTEM" block before BOOT).
	ammo = {},
	ammoGranted = {},
	outOfAmmoAt = {},
	scavengeAt = {},

	-- UNKNOWN mystery system (see the block just before BOOT).
	treeSpots = {},
	forestTrees = {},
	trails = {},
	nextTrailAt = 0,
	unknownEntity = nil,
	unknownNextId = 0,
	unknownNextCheckAt = 0,
	unknownWasNight = false,
	unknownCave = nil,
	unknownBehindUsed = false,
	notesFound = {},
	unknownActionAt = {},

	loadout = {},
	weapon = {},
	damageLevel = {},
	fireLevel = {},
	hpLevel = {},
	shotCooldown = {},
	buyCooldown = {},
	flashlight = {},
	looted = {},

	wireSign = nil,
	turretSign = nil,
	hud = {},
	leaderboard = nil,
	-- v67: every physical leaderboard board (fort + lobby) keyed by slot.
	leaderboards = {},

	team = {},
	teamCode = {},
	teamIncoming = {},
	teamOutgoing = {},
	teamTeleporting = {},
	saveDisabled = {},
}

----------------------------------------------------------------
-- WEAPON MODS: lootable attachments that fit any gun.
-- Four slots per weapon (SIGHT / MUZZLE / GRIP / ROUNDS); each mod is found
-- as a case in the world, carried in a mod bag (8 slots) and attached from the
-- in-game mod panel. Attached mods stay bound to that weapon type for you.
----------------------------------------------------------------
State.MOD_SLOT_ORDER = { "sight", "muzzle", "grip", "rounds" }
State.MOD_SLOT_NAMES = { sight = "SIGHT", muzzle = "MUZZLE", grip = "GRIP", rounds = "ROUNDS" }
State.MOD_LIST = {
	-- SIGHTS: extra zoom and tighter spread while aiming (right click / AIM).
	{ id = "reddot", name = "RED DOT", slot = "sight", color = Color3.fromRGB(255, 96, 80), desc = "+ZOOM, +AIM ACCURACY",
		zoomMult = 0.82, aimSpreadMult = 0.72 },
	{ id = "holo", name = "HOLO SIGHT", slot = "sight", color = Color3.fromRGB(96, 200, 255), desc = "++ZOOM, ++AIM ACCURACY",
		zoomMult = 0.70, aimSpreadMult = 0.58 },
	{ id = "scope", name = "SNIPER SCOPE", slot = "sight", color = Color3.fromRGB(200, 160, 255), desc = "HUGE ZOOM, +++AIM ACCURACY",
		zoomMult = 0.50, aimSpreadMult = 0.40 },
	-- MUZZLES: spread, damage/range or fire rate.
	{ id = "compensator", name = "COMPENSATOR", slot = "muzzle", color = Color3.fromRGB(156, 166, 180), desc = "-30% SPREAD",
		spreadMult = 0.70 },
	{ id = "longbarrel", name = "LONG BARREL", slot = "muzzle", color = Color3.fromRGB(214, 174, 104), desc = "+18% DMG, +30% RANGE",
		damageMult = 1.18, rangeMult = 1.30 },
	{ id = "muzzlebrake", name = "MUZZLE BRAKE", slot = "muzzle", color = Color3.fromRGB(255, 150, 80), desc = "+16% FIRE RATE, -15% SPREAD",
		cooldownMult = 0.86, spreadMult = 0.85 },
	-- GRIPS: handling, spread or fire rate.
	{ id = "foregrip", name = "FOREGRIP", slot = "grip", color = Color3.fromRGB(120, 200, 140), desc = "-28% SPREAD",
		spreadMult = 0.72 },
	{ id = "laser", name = "LASER SIGHT", slot = "grip", color = Color3.fromRGB(255, 70, 70), desc = "-38% SPREAD, RED TRACERS",
		spreadMult = 0.62, tracerColor = Color3.fromRGB(255, 84, 70) },
	{ id = "lighttrigger", name = "LIGHT TRIGGER", slot = "grip", color = Color3.fromRGB(250, 210, 90), desc = "+19% FIRE RATE",
		cooldownMult = 0.84 },
	-- ROUNDS: damage, piercing or burning.
	{ id = "hollow", name = "HOLLOW POINT", slot = "rounds", color = Color3.fromRGB(255, 130, 70), desc = "+22% DAMAGE",
		damageMult = 1.22 },
	{ id = "ap", name = "ARMOR PIERCING", slot = "rounds", color = Color3.fromRGB(130, 180, 255), desc = "PIERCE +1, +5% DAMAGE",
		pierceAdd = 1, damageMult = 1.05, blastMult = 1.08 },
	{ id = "incendiary", name = "INCENDIARY", slot = "rounds", color = Color3.fromRGB(255, 96, 44), desc = "HITS SET ZOMBIES BURNING",
		burn = 7, burnSeconds = 3, blastMult = 1.05 },
}
State.MOD_BY_ID = {}
for _, def in ipairs(State.MOD_LIST) do
	State.MOD_BY_ID[def.id] = def
end

local function newPart(props, parent)
	local part = Instance.new("Part")
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in pairs(props) do
		part[key] = value
	end
	if parent then
		part.Parent = parent
	end
	return part
end

----------------------------------------------------------------
-- SOUND EFFECTS (public, working Roblox audio IDs)
----------------------------------------------------------------
local SFX = {}
do
	-- v60: overall audio trim. Every positional sound effect (guns, explosions,
	-- growls, roars, pickups, level-ups, turrets, slams) and the Mech boss
	-- music are scaled by this one gain so the whole game sits about 25%
	-- quieter. Raise (1 = old level) or lower it here to re-tune.
	local MASTER_GAIN = 0.75
	SFX.masterGain = MASTER_GAIN

	local IDS = {
		pistol = "rbxassetid://1583819337",
		revolver = "rbxassetid://846233576",
		smg = "rbxassetid://110566678057336",
		rifle = "rbxassetid://799958673",
		carbine = "rbxassetid://4759267374",
		lmg = "rbxassetid://1112730119",
		shotgun = "rbxassetid://148358346",
		autoshotgun = "rbxassetid://134188543",
		sniper = "rbxassetid://76727380063178",
		flame = "rbxassetid://83533788421264",
		frost = "rbxassetid://103071991415279",
		laser = "rbxassetid://4400449399",
		tesla = "rbxassetid://128458446710828",
		railgun = "rbxassetid://131340586597360",
		rocket = "rbxassetid://12222132",
		explosion = "rbxassetid://134201956270955",
		grenadeExplosion = "rbxassetid://140615626179933",
		bigExplosion = "rbxassetid://138533090376585",
		slam = "rbxassetid://91288569991875",
		bossRoar = "rbxassetid://80990251150303",
		bigRoar = "rbxassetid://79342306473387",
		zombieGrowl = "rbxassetid://186661028",
		zombieGrowl2 = "rbxassetid://131060145",
		coin = "rbxassetid://131471086248162",
		levelUp = "rbxassetid://2686079706",
	}

	local function playAt(id, position, volume, speed, maxDistance, lifetime)
		local anchor = Instance.new("Part")
		anchor.Name = "SoundAnchor"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CastShadow = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.CFrame = CFrame.new(position)
		anchor.Parent = workspace

		local sound = Instance.new("Sound")
		sound.Name = "SFX"
		sound.SoundId = id
		sound.Volume = (volume or 0.7) * MASTER_GAIN
		sound.PlaybackSpeed = speed or 1
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 10
		sound.RollOffMaxDistance = maxDistance or 180
		sound.Parent = anchor
		sound:Play()

		local cleaned = false
		local function cleanup()
			if cleaned then
				return
			end
			cleaned = true
			if anchor.Parent then
				anchor:Destroy()
			end
		end
		sound.Ended:Connect(cleanup)
		task.delay(lifetime or 4, cleanup)
	end

	local GUN_SOUNDS = {
		pistol = { id = IDS.pistol, volume = 0.75, speed = 1.0, minInterval = 0.05, life = 2 },
		smg = { id = IDS.smg, volume = 0.6, speed = 1.05, minInterval = 0.055, life = 2 },
		viper = { id = IDS.smg, volume = 0.56, speed = 1.22, minInterval = 0.055, life = 2 },
		magnum = { id = IDS.revolver, volume = 0.9, speed = 0.95, minInterval = 0.2, life = 2 },
		shotgun = { id = IDS.shotgun, volume = 0.9, speed = 1.0, minInterval = 0.25, life = 2.5 },
		rifle = { id = IDS.rifle, volume = 0.72, speed = 1.0, minInterval = 0.09, life = 2.5 },
		carbine = { id = IDS.carbine, volume = 0.68, speed = 1.08, minInterval = 0.07, life = 2.5 },
		autoshotgun = { id = IDS.autoshotgun, volume = 0.8, speed = 1.08, minInterval = 0.22, life = 2.5 },
		flamethrower = { id = IDS.flame, volume = 0.42, speed = 1.28, minInterval = 0.18, maxDist = 110, life = 2 },
		frostcannon = { id = IDS.frost, volume = 0.32, speed = 1.38, minInterval = 0.35, maxDist = 110, life = 5.5 },
		crossbow = { id = IDS.shotgun, volume = 0.42, speed = 1.5, minInterval = 0.3, maxDist = 140, life = 2.5 },
		sniper = { id = IDS.sniper, volume = 1.0, speed = 0.85, minInterval = 0.45, maxDist = 320, life = 2.5 },
		lmg = { id = IDS.lmg, volume = 0.7, speed = 1.0, minInterval = 0.09, life = 2.5 },
		minigun = { id = IDS.smg, volume = 0.48, speed = 1.3, minInterval = 0.11, life = 2 },
		tesla = { id = IDS.tesla, volume = 0.66, speed = 1.05, minInterval = 0.12, life = 2 },
		railgun = { id = IDS.railgun, volume = 0.9, speed = 0.8, minInterval = 0.35, maxDist = 320, life = 2.5 },
		plasma = { id = IDS.laser, volume = 0.7, speed = 0.86, minInterval = 0.12, life = 2 },
		grenadelauncher = { id = IDS.rocket, volume = 0.8, speed = 1.12, minInterval = 0.25, maxDist = 240, life = 2.5 },
		rpg = { id = IDS.rocket, volume = 0.95, speed = 0.95, minInterval = 0.25, maxDist = 260, life = 2.5 },
		rocketpod = { id = IDS.rocket, volume = 0.7, speed = 1.3, minInterval = 0.2, maxDist = 240, life = 2.5 },
		doomsday = { id = IDS.rocket, volume = 1.0, speed = 0.72, minInterval = 0.4, maxDist = 320, life = 3 },
		-- melee swings (short whooshes) and throwables (light swishes / rag fire)
		bat = { id = IDS.shotgun, volume = 0.3, speed = 1.7, minInterval = 0.2, maxDist = 70, life = 1.2 },
		spikedbat = { id = IDS.shotgun, volume = 0.36, speed = 1.55, minInterval = 0.2, maxDist = 80, life = 1.2 },
		axe = { id = IDS.slam, volume = 0.32, speed = 1.75, minInterval = 0.25, maxDist = 80, life = 1.2 },
		shuriken = { id = IDS.frost, volume = 0.3, speed = 2.0, minInterval = 0.12, maxDist = 70, life = 1.2 },
		dagger = { id = IDS.frost, volume = 0.36, speed = 1.6, minInterval = 0.2, maxDist = 70, life = 1.2 },
		molotov = { id = IDS.flame, volume = 0.42, speed = 0.85, minInterval = 0.3, maxDist = 90, life = 1.8 },
	}

	SFX.lastGun = {}

	SFX.gun = function(player, weapon)
		local character = player.Character
		local head = character and character:FindFirstChild("Head")
		if not head then
			return
		end
		local def = GUN_SOUNDS[weapon.id] or GUN_SOUNDS.pistol
		local now = os.clock()
		if now - (SFX.lastGun[player] or -100) < def.minInterval then
			return
		end
		SFX.lastGun[player] = now
		playAt(
			def.id,
			head.Position,
			def.volume,
			(def.speed or 1) * (0.95 + math.random() * 0.1),
			def.maxDist or 200,
			def.life or 2.5
		)
	end

	SFX.explosion = function(position, radius)
		if radius >= 20 then
			playAt(IDS.bigExplosion, position, 1, 0.88, 340, 4.5)
			playAt(IDS.explosion, position, 0.75, 0.7, 340, 3.5)
		elseif radius >= 12 then
			playAt(IDS.explosion, position, 0.95, 1.0, 280, 3.2)
		else
			playAt(IDS.grenadeExplosion, position, 0.85, 1.05, 230, 2.5)
		end
	end

	SFX.slam = function(x, floorY, z, radius)
		local volume = 0.7
		local speed = 1.1
		local maxDistance = 200
		if radius >= 26 then
			volume = 1.0
			speed = 0.78
			maxDistance = 320
		elseif radius >= 12 then
			volume = 0.85
			speed = 0.95
			maxDistance = 240
		end
		playAt(IDS.slam, Vector3.new(x, (floorY or 0) + 1.5, z), volume, speed, maxDistance, 5.5)
	end

	SFX.bossRoar = function(position, big)
		if big then
			playAt(IDS.bigRoar, position + Vector3.new(0, 8, 0), 1, 0.88, 380, 6)
		else
			playAt(IDS.bossRoar, position + Vector3.new(0, 4, 0), 0.95, 1.0, 300, 3.5)
		end
	end

	SFX.zombieGrowl = function(position)
		local id = math.random() < 0.65 and IDS.zombieGrowl or IDS.zombieGrowl2
		playAt(id, position + Vector3.new(0, 2.6, 0), 0.42, 0.78 + math.random() * 0.38, 85, 3)
	end

	-- Infected dog snarl (a gruffer, higher-pitched growl) and a short sharp
	-- crow screech for when a crow starts its dive.
	SFX.dogSnarl = function(position)
		playAt(IDS.zombieGrowl, position + Vector3.new(0, 1.2, 0), 0.5, 1.38 + math.random() * 0.14, 70, 1.2)
	end

	SFX.crowScreech = function(position)
		playAt(IDS.zombieGrowl2, position, 0.34, 1.8 + math.random() * 0.18, 85, 1.4)
	end

	SFX.coin = function(position, volume)
		playAt(IDS.coin, position, volume or 0.55, 0.96 + math.random() * 0.14, 75, 1.8)
	end

	SFX.levelUp = function(position)
		playAt(IDS.levelUp, position, 0.72, 1.0, 140, 3)
	end

	SFX.turret = function(position)
		playAt(IDS.smg, position, 0.42, 1.1, 150, 1.6)
	end

	SFX.poisonFire = function(position)
		playAt(IDS.laser, position, 0.55, 0.65, 180, 2)
	end

	SFX.atPlayer = function(player, kind, volume)
		local character = player.Character
		local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
		if not head then
			return
		end
		if kind == "coin" then
			SFX.coin(head.Position, volume or 0.5)
		elseif kind == "levelUp" then
			SFX.levelUp(head.Position)
		end
	end

	SFX.forget = function(player)
		SFX.lastGun[player] = nil
	end
end

local function getStats(player)
	local folder = player:FindFirstChild("leaderstats")
	if folder and folder:FindFirstChild("Coins") then
		return folder
	end
	return nil
end

local function countAliveZombies()
	local count = 0
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead then
			count += 1
		end
	end
	return count
end

local function countAliveWires()
	local count = 0
	for _, wire in ipairs(State.wires) do
		if not wire.dead then
			count += 1
		end
	end
	return count
end

local function insideBase(position)
	return position.Z < -33 and position.Z > -105 and math.abs(position.X) < 62
end

local function insideBuilding(position)
	for _, box in ipairs(State.buildings) do
		if position.X > box.minX and position.X < box.maxX
			and position.Z > box.minZ and position.Z < box.maxZ then
			return true
		end
	end
	return false
end

-- Building whose actual footprint (inside the walls, without the 1-stud pad that
-- insideBuilding adds) contains position, or nil. Used to route zombies through
-- doorways instead of blocking them at the building rectangle. Stored on State
-- so the main chunk does not need another top-level local.
State.buildingAt = function(position)
	for _, box in ipairs(State.buildings) do
		if position.X > box.minX + 1 and position.X < box.maxX - 1
			and position.Z > box.minZ + 1 and position.Z < box.maxZ - 1 then
			return box
		end
	end
	return nil
end

-- True when the flat segment (ax, az) -> (bx, bz) touches the given rectangle.
State.segmentHitsBox = function(ax, az, bx, bz, minX, maxX, minZ, maxZ)
	local dx, dz = bx - ax, bz - az
	local t0, t1 = 0, 1
	local function clip(p, q)
		if p == 0 then
			return q >= 0
		end
		local r = q / p
		if p < 0 then
			if r > t1 then
				return false
			end
			if r > t0 then
				t0 = r
			end
		else
			if r < t0 then
				return false
			end
			if r < t1 then
				t1 = r
			end
		end
		return true
	end
	return clip(-dx, ax - minX) and clip(dx, maxX - ax) and clip(-dz, az - minZ) and clip(dz, maxZ - az)
end

-- Returns the point a zombie should walk toward to reach goal without cutting
-- through a building: the goal itself when the way is clear, otherwise the
-- best outside corner of the blocking building. The chosen corner is kept for
-- a couple of seconds so the zombie walks all the way around the building
-- instead of dithering at its corner.
State.routeGoal = function(zombie, position, goal, now)
	local ax, az = position.X, position.Z
	local bx, bz = goal.X, goal.Z
	local hits = State.segmentHitsBox
	local blocker = nil
	for _, box in ipairs(State.buildings) do
		if hits(ax, az, bx, bz, box.minX + 0.8, box.maxX - 0.8, box.minZ + 0.8, box.maxZ - 0.8) then
			blocker = box
			break
		end
	end
	if not blocker then
		zombie.routeX = nil
		zombie.routeZ = nil
		return goal
	end
	local rx, rz = zombie.routeX, zombie.routeZ
	if rx and now < (zombie.routeUntil or 0) then
		local d = math.sqrt((rx - ax) * (rx - ax) + (rz - az) * (rz - az))
		if d > 0.9 and not insideBuilding(Vector3.new(rx, 0, rz)) then
			return Vector3.new(rx, 0, rz)
		end
	end
	zombie.routeX = nil
	zombie.routeZ = nil
	local pad = 1.6
	local fMinX, fMaxX = blocker.minX + 1, blocker.maxX - 1
	local fMinZ, fMaxZ = blocker.minZ + 1, blocker.maxZ - 1
	local corners = {
		{ fMinX - pad, fMinZ - pad },
		{ fMaxX + pad, fMinZ - pad },
		{ fMinX - pad, fMaxZ + pad },
		{ fMaxX + pad, fMaxZ + pad },
	}
	local bestX, bestZ, bestScore = nil, nil, math.huge
	local eps = 0.05
	for _, corner in ipairs(corners) do
		local cx, cz = corner[1], corner[2]
		local d = math.sqrt((cx - ax) * (cx - ax) + (cz - az) * (cz - az))
		if d >= 1.2
			and not insideBuilding(Vector3.new(cx, 0, cz))
			and not hits(ax, az, cx, cz, fMinX + eps, fMaxX - eps, fMinZ + eps, fMaxZ - eps) then
			local gx, gz = bx - cx, bz - cz
			local score = d + math.sqrt(gx * gx + gz * gz)
			if score < bestScore then
				bestX, bestZ, bestScore = cx, cz, score
			end
		end
	end
	if not bestX then
		return goal
	end
	zombie.routeX = bestX
	zombie.routeZ = bestZ
	zombie.routeUntil = now + 2.5
	return Vector3.new(bestX, 0, bestZ)
end

-- Small in-world health bar used on barricades and doors. Hidden while the
-- object is at full health; appears and shifts green -> yellow -> red as it
-- takes damage so destruction is easy to read.
State.attachHealthBar = function(part, maxHP, yOffset, alwaysOnTop)
	local gui = Instance.new("BillboardGui")
	gui.Name = "HealthBar"
	gui.Size = UDim2.fromOffset(130, 20)
	-- StudsOffset is camera-relative, so the bar always sits on screen above
	-- the object's centre whatever way a plank is rotated.
	gui.StudsOffset = Vector3.new(0, yOffset or 3.4, 0)
	gui.AlwaysOnTop = alwaysOnTop == true
	gui.MaxDistance = alwaysOnTop and 60 or 55
	gui.Enabled = false
	gui.Parent = part
	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	back.BackgroundTransparency = 0.2
	back.BorderSizePixel = 0
	back.Parent = gui
	local backCorner = Instance.new("UICorner")
	backCorner.CornerRadius = UDim.new(0, 4)
	backCorner.Parent = back
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(110, 220, 120)
	fill.BorderSizePixel = 0
	fill.Parent = back
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 4)
	fillCorner.Parent = fill
	return { gui = gui, fill = fill }
end

State.updateHealthBar = function(entry, hp, maxHP)
	if not entry or not entry.gui then
		return
	end
	local fraction = math.clamp(hp / maxHP, 0, 1)
	if fraction < 0.999 then
		entry.gui.Enabled = true
		entry.fill.Size = UDim2.fromScale(fraction, 1)
		if fraction > 0.6 then
			entry.fill.BackgroundColor3 = Color3.fromRGB(110, 220, 120)
		elseif fraction > 0.3 then
			entry.fill.BackgroundColor3 = Color3.fromRGB(240, 200, 90)
		else
			entry.fill.BackgroundColor3 = Color3.fromRGB(240, 96, 80)
		end
	else
		entry.gui.Enabled = false
		entry.fill.Size = UDim2.fromScale(1, 1)
	end
end

local function rotateFlat(direction, angle)
	local cos, sin = math.cos(angle), math.sin(angle)
	return Vector3.new(direction.X * cos - direction.Z * sin, 0, direction.X * sin + direction.Z * cos)
end

local function wireMaxHP()
	return CONFIG.wireHP + (State.wireLevel - 1) * CONFIG.wireHPPerLevel
end

local function wireContactDamage()
	return CONFIG.wireContactDamage + (State.wireLevel - 1) * CONFIG.wireContactDamagePerLevel
end

local function turretDamage()
	return CONFIG.turretBaseDamage + (State.turretLevel - 1) * CONFIG.turretDamagePerLevel
end

local function turretRange()
	return CONFIG.turretRange + (State.turretLevel - 1) * CONFIG.turretRangePerLevel
end

----------------------------------------------------------------
-- HUD
----------------------------------------------------------------
local function makeHUDLabel(gui, name, position, size, maxTextSize, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 0.38
	label.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = WHITE
	label.TextXAlignment = alignment or Enum.TextXAlignment.Center
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.55
	label.Text = ""
	label.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.Parent = label

	if maxTextSize then
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = maxTextSize
		limit.Parent = label
	end

	return label
end

local function refreshTeamUi(player)
	local hud = State.hud[player]
	local ui = hud and hud.teamUi
	if not ui then
		return
	end

	local team = State.team[player]
	local incoming = State.teamIncoming[player]
	local outgoing = State.teamOutgoing[player]

	ui.accept.Visible = false
	ui.decline.Visible = false
	ui.follow.Visible = false
	ui.leave.Visible = false

	if team then
		if team.isLeader then
			ui.status.Text = string.format("TEAM LEADER\n%s IS ON YOUR TEAM", team.memberName or "?")
			ui.leave.Position = UDim2.fromScale(0, 0.83)
			ui.leave.Size = UDim2.new(1, 0, 0.13, 0)
			ui.leave.Text = "LEAVE TEAM"
		else
			ui.status.Text = string.format("TEAM MEMBER\nYOU JOINED %s", team.leaderName or "?")
			ui.follow.Visible = true
			ui.leave.Position = UDim2.fromScale(0.61, 0.83)
			ui.leave.Size = UDim2.new(0.39, 0, 0.13, 0)
			ui.leave.Text = "LEAVE"
		end
		ui.status.TextColor3 = GREEN
		ui.leave.Visible = true
	elseif incoming then
		ui.status.Text = string.format("%s WANTS TO TEAM\nACCEPT OR DECLINE BELOW", incoming.from.Name)
		ui.status.TextColor3 = GOLD
		ui.accept.Visible = true
		ui.decline.Visible = true
	elseif outgoing then
		ui.status.Text = string.format("REQUEST SENT TO %s\nWAITING FOR A REPLY...", outgoing.to.Name)
		ui.status.TextColor3 = Color3.fromRGB(170, 176, 190)
	else
		ui.status.Text = "SOLO - SEARCH FOR PLAYERS BELOW AND PRESS INVITE"
		ui.status.TextColor3 = Color3.fromRGB(205, 210, 220)
	end

	-- Incoming requests pop the finder open ONCE so ACCEPT / DECLINE are never
	-- missed; closing it with X keeps it closed for that requester until a new
	-- request arrives (ui.autoOpenFor remembers who already popped it open).
	if incoming and not team then
		if ui.autoOpenFor ~= incoming.from then
			ui.autoOpenFor = incoming.from
			ui.panel.Visible = true
		end
	else
		ui.autoOpenFor = nil
	end

	-- Small always-visible TEAM button (top-right) reflects the team state.
	if ui.button then
		if incoming and not team then
			ui.button.Text = "TEAM [!]"
			ui.button.TextColor3 = GOLD
		elseif team then
			ui.button.Text = "TEAM *"
			ui.button.TextColor3 = GREEN
		elseif outgoing then
			ui.button.Text = "TEAM [..]"
			ui.button.TextColor3 = Color3.fromRGB(170, 176, 190)
		else
			ui.button.Text = "TEAM [T]"
			ui.button.TextColor3 = Color3.fromRGB(214, 220, 230)
		end
	end

	-- Live player-search list: everyone else in the server, sorted by username.
	local list = {}
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and State.hud[other] then
			table.insert(list, other)
		end
	end
	table.sort(list, function(a, b)
		return string.lower(a.Name) < string.lower(b.Name)
	end)
	local canInvite = not team and not incoming and not outgoing
	for index, row in ipairs(ui.rows) do
		local other = list[index]
		if other then
			row.frame.Visible = true
			row.frame:SetAttribute("Used", true)
			row.frame:SetAttribute("TargetName", other.Name)
			row.frame:SetAttribute("SearchKey", string.lower(other.Name .. " " .. other.DisplayName))
			row.name.Text = other.Name
			local action = ""
			local info = "ONLINE"
			local buttonText = "INVITE"
			local buttonColor = Color3.fromRGB(70, 120, 200)
			local infoColor = Color3.fromRGB(150, 160, 176)
			if incoming and incoming.from == other then
				action = "accept"
				info = "WANTS TO TEAM"
				buttonText = "ACCEPT"
				buttonColor = Color3.fromRGB(60, 160, 90)
				infoColor = GOLD
			elseif outgoing and outgoing.to == other then
				info = "REQUEST SENT"
				buttonText = "SENT"
				buttonColor = Color3.fromRGB(54, 60, 74)
			elseif State.team[other] then
				info = "IN A TEAM"
				buttonText = "IN TEAM"
				buttonColor = Color3.fromRGB(54, 60, 74)
			elseif not State.loaded[other] then
				info = "STILL LOADING"
				buttonText = "WAIT"
				buttonColor = Color3.fromRGB(54, 60, 74)
			elseif canInvite then
				action = "invite"
				info = "READY"
			else
				buttonColor = Color3.fromRGB(54, 60, 74)
			end
			row.frame:SetAttribute("Action", action)
			row.info.Text = info
			row.info.TextColor3 = infoColor
			row.button.Text = buttonText
			row.button.BackgroundColor3 = buttonColor
			row.button.TextColor3 = action ~= "" and WHITE or Color3.fromRGB(150, 156, 170)
		else
			row.frame.Visible = false
			row.frame:SetAttribute("Used", false)
			row.frame:SetAttribute("Action", "")
			row.frame:SetAttribute("TargetName", "")
			row.frame:SetAttribute("SearchKey", "")
		end
	end
	ui.panel:SetAttribute("RefreshSeq", (ui.panel:GetAttribute("RefreshSeq") or 0) + 1)
end

local function makeHUD(player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "ZombieWaveHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	-- v64 HUD text pass: every in-game label is much smaller than before.
	local wave = makeHUDLabel(
		gui, "Wave",
		UDim2.fromScale(0.5, 0.012), UDim2.new(0.5, 0, 0.036, 0),
		24, Enum.TextXAlignment.Center
	)
	wave.AnchorPoint = Vector2.new(0.5, 0)
	wave.BackgroundTransparency = 1
	wave.TextColor3 = Color3.fromRGB(255, 236, 200)

	local info = makeHUDLabel(
		gui, "Info",
		UDim2.fromScale(0.5, 0.055), UDim2.new(0.62, 0, 0.024, 0),
		12, Enum.TextXAlignment.Center
	)
	info.AnchorPoint = Vector2.new(0.5, 0)
	info.BackgroundTransparency = 1
	info.TextColor3 = Color3.fromRGB(214, 220, 230)

	local boss = makeHUDLabel(
		gui, "Boss",
		UDim2.fromScale(0.5, 0.083), UDim2.new(0.5, 0, 0.02, 0),
		10, Enum.TextXAlignment.Center
	)
	boss.AnchorPoint = Vector2.new(0.5, 0)
	boss.BackgroundTransparency = 1
	boss.TextColor3 = Color3.fromRGB(255, 156, 96)
	boss.Text = "KILLS 0"

	-- "END THE INFECTION" finale tracker: shown under the timer once the first
	-- Zombie Mech has fallen (see the finale block before BOOT).
	local objective = makeHUDLabel(
		gui, "Objective",
		UDim2.fromScale(0.5, 0.146), UDim2.new(0.62, 0, 0.022, 0),
		12, Enum.TextXAlignment.Center
	)
	objective.AnchorPoint = Vector2.new(0.5, 0)
	objective.BackgroundTransparency = 1
	objective.TextColor3 = Color3.fromRGB(140, 245, 205)
	objective.Visible = false
	objective.Text = ""

	local objectiveSub = makeHUDLabel(
		gui, "ObjectiveSub",
		UDim2.fromScale(0.5, 0.172), UDim2.new(0.62, 0, 0.02, 0),
		10, Enum.TextXAlignment.Center
	)
	objectiveSub.AnchorPoint = Vector2.new(0.5, 0)
	objectiveSub.BackgroundTransparency = 1
	objectiveSub.TextColor3 = Color3.fromRGB(214, 236, 226)
	objectiveSub.Visible = false
	objectiveSub.Text = ""

	-- Top-middle survival timer bar: "TIME SURVIVED m:ss" with a fill that
	-- sweeps once per minute. Hidden while you are in the lobby.
	local timerBar = Instance.new("Frame")
	timerBar.Name = "SurvivalTimerBar"
	timerBar.AnchorPoint = Vector2.new(0.5, 0)
	timerBar.Position = UDim2.fromScale(0.5, 0.112)
	timerBar.Size = UDim2.new(0.24, 0, 0.024, 0)
	timerBar.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
	timerBar.BackgroundTransparency = 0.25
	timerBar.BorderSizePixel = 0
	timerBar.Parent = gui

	local timerCorner = Instance.new("UICorner")
	timerCorner.CornerRadius = UDim.new(0, 8)
	timerCorner.Parent = timerBar

	local timerStroke = Instance.new("UIStroke")
	timerStroke.Color = Color3.fromRGB(255, 214, 110)
	timerStroke.Thickness = 1.5
	timerStroke.Transparency = 0.45
	timerStroke.Parent = timerBar

	local timerFill = Instance.new("Frame")
	timerFill.Name = "Fill"
	timerFill.Size = UDim2.fromScale(0, 1)
	timerFill.BackgroundColor3 = Color3.fromRGB(255, 196, 80)
	timerFill.BackgroundTransparency = 0.15
	timerFill.BorderSizePixel = 0
	timerFill.Parent = timerBar

	local timerFillCorner = Instance.new("UICorner")
	timerFillCorner.CornerRadius = UDim.new(0, 8)
	timerFillCorner.Parent = timerFill

	local timerLabel = Instance.new("TextLabel")
	timerLabel.Name = "Label"
	timerLabel.Size = UDim2.fromScale(1, 1)
	timerLabel.BackgroundTransparency = 1
	timerLabel.Font = Enum.Font.GothamBlack
	timerLabel.TextScaled = true
	timerLabel.TextColor3 = Color3.fromRGB(255, 246, 220)
	timerLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	timerLabel.TextStrokeTransparency = 0.3
	timerLabel.Text = "TIME SURVIVED  0:00"
	timerLabel.Parent = timerBar

	local timerLimit = Instance.new("UITextSizeConstraint")
	timerLimit.MaxTextSize = 11
	timerLimit.Parent = timerLabel

	local wall = makeHUDLabel(
		gui, "Wall",
		UDim2.fromScale(0.015, 0.015), UDim2.new(0.2, 0, 0.032, 0),
		12, Enum.TextXAlignment.Left
	)
	wall.Text = "WALL 1000 / 1000"

	local hp = makeHUDLabel(
		gui, "HP",
		UDim2.fromScale(0.015, 0.055), UDim2.new(0.2, 0, 0.026, 0),
		11, Enum.TextXAlignment.Left
	)
	hp.BackgroundTransparency = 1
	hp.Text = "HP 100 / 100"

	local wire = makeHUDLabel(
		gui, "Wire",
		UDim2.fromScale(0.015, 0.085), UDim2.new(0.2, 0, 0.024, 0),
		10, Enum.TextXAlignment.Left
	)
	wire.BackgroundTransparency = 1
	wire.Text = "WIRE 0 / 5"

	-- v64: hunger + thirst bars now sit in the BOTTOM-LEFT corner (anchored to
	-- the bottom edge so they stay there on every screen size), with the food
	-- pouch slots tucked right above them.
	local function makeStatBar(name, yFromBottom, fillColor)
		local bar = Instance.new("Frame")
		bar.Name = name
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.fromScale(0.015, yFromBottom)
		bar.Size = UDim2.new(0.15, 0, 0.016, 0)
		bar.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
		bar.BackgroundTransparency = 0.25
		bar.BorderSizePixel = 0
		bar.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = bar
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(230, 232, 238)
		stroke.Thickness = 1
		stroke.Transparency = 0.55
		stroke.Parent = bar
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = fillColor
		fill.BackgroundTransparency = 0.1
		fill.BorderSizePixel = 0
		fill.Parent = bar
		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(0, 6)
		fillCorner.Parent = fill
		local tag = Instance.new("TextLabel")
		tag.Name = "Tag"
		tag.Position = UDim2.new(0, 4, 0, -13)
		tag.Size = UDim2.new(0.6, 0, 0, 11)
		tag.BackgroundTransparency = 1
		tag.Font = Enum.Font.GothamBold
		tag.TextScaled = true
		tag.TextXAlignment = Enum.TextXAlignment.Left
		tag.TextColor3 = Color3.fromRGB(232, 234, 240)
		tag.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		tag.TextStrokeTransparency = 0.35
		tag.Text = name
		tag.Parent = bar
		local tagLimit = Instance.new("UITextSizeConstraint")
		tagLimit.MaxTextSize = 8
		tagLimit.Parent = tag
		return { bar = bar, fill = fill, tag = tag, baseColor = fillColor }
	end

	local hungerBar = makeStatBar("HUNGER", 0.968, Color3.fromRGB(236, 160, 70))
	local thirstBar = makeStatBar("THIRST", 0.922, Color3.fromRGB(96, 172, 236))

	-- Food & water pouch (v58): two carried consumable slots (Z / X or click
	-- a slot to eat/drink). Filled by clicking food/water pickups in the world.
	-- v64: compact buttons just above the bottom-left hunger/thirst bars.
	local foodSlots = {}
	for index = 1, 2 do
		local key = index == 1 and "Z" or "X"
		local button = Instance.new("TextButton")
		button.Name = "FoodSlot" .. index
		button.AnchorPoint = Vector2.new(0, 1)
		button.Position = UDim2.fromScale(index == 1 and 0.015 or 0.097, 0.872)
		button.Size = UDim2.new(0.075, 0, 0.022, 0)
		button.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
		button.BackgroundTransparency = 0.28
		button.BorderSizePixel = 0
		button.AutoButtonColor = false
		button.Font = Enum.Font.GothamBold
		button.TextScaled = true
		button.TextXAlignment = Enum.TextXAlignment.Center
		button.TextColor3 = Color3.fromRGB(150, 158, 172)
		button.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		button.TextStrokeTransparency = 0.45
		button.Text = "[" .. key .. "] EMPTY"
		button.Active = true
		button.Parent = gui
		local foodCorner = Instance.new("UICorner")
		foodCorner.CornerRadius = UDim.new(0, 6)
		foodCorner.Parent = button
		local foodStroke = Instance.new("UIStroke")
		foodStroke.Color = Color3.fromRGB(90, 98, 112)
		foodStroke.Thickness = 1
		foodStroke.Transparency = 0.55
		foodStroke.Parent = button
		local foodLimit = Instance.new("UITextSizeConstraint")
		foodLimit.MaxTextSize = 8
		foodLimit.Parent = button
		foodSlots[index] = { button = button, stroke = foodStroke }
	end

	local materials = makeHUDLabel(
		gui, "Materials",
		UDim2.fromScale(0.015, 0.118), UDim2.new(0.28, 0, 0.024, 0),
		9, Enum.TextXAlignment.Left
	)
	materials.BackgroundTransparency = 1
	materials.TextColor3 = Color3.fromRGB(226, 214, 190)
	materials.Text = "WOOD 0  -  FUEL CANS 0"

	-- Weapons mods summary line under the materials line. Clicking it (or
	-- pressing M) opens the mod panel built further down.
	local modsLine = Instance.new("TextButton")
	modsLine.Name = "ModsLine"
	modsLine.Position = UDim2.fromScale(0.015, 0.147)
	modsLine.Size = UDim2.new(0.28, 0, 0.022, 0)
	modsLine.BackgroundTransparency = 1
	modsLine.AutoButtonColor = false
	modsLine.Font = Enum.Font.GothamBold
	modsLine.TextScaled = true
	modsLine.TextXAlignment = Enum.TextXAlignment.Left
	modsLine.TextColor3 = Color3.fromRGB(176, 206, 236)
	modsLine.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	modsLine.TextStrokeTransparency = 0.55
	modsLine.Text = "MODS: NONE  -  TAP OR PRESS M"
	modsLine.Active = true
	modsLine.Parent = gui
	local modsLimit = Instance.new("UITextSizeConstraint")
	modsLimit.MaxTextSize = 9
	modsLimit.Parent = modsLine

	-- Crafting button/line right under the mods line (v56). Clicking it (or
	-- pressing C) opens the CRAFTING BENCH panel; material counts are shown on
	-- the Materials line above.
	local craftLine = Instance.new("TextButton")
	craftLine.Name = "CraftLine"
	craftLine.Position = UDim2.fromScale(0.015, 0.174)
	craftLine.Size = UDim2.new(0.28, 0, 0.02, 0)
	craftLine.BackgroundTransparency = 1
	craftLine.AutoButtonColor = false
	craftLine.Font = Enum.Font.GothamBold
	craftLine.TextScaled = true
	craftLine.TextXAlignment = Enum.TextXAlignment.Left
	craftLine.TextColor3 = Color3.fromRGB(150, 222, 255)
	craftLine.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	craftLine.TextStrokeTransparency = 0.55
	craftLine.Text = "CRAFT [C]  -  TRAPS, MINES, COILS & TURRETS"
	craftLine.Active = true
	craftLine.Parent = gui
	local craftLimit = Instance.new("UITextSizeConstraint")
	craftLimit.MaxTextSize = 9
	craftLimit.Parent = craftLine

	local coins = makeHUDLabel(
		gui, "Coins",
		UDim2.fromScale(0.985, 0.015), UDim2.new(0.22, 0, 0.032, 0),
		12, Enum.TextXAlignment.Right
	)
	coins.AnchorPoint = Vector2.new(1, 0)
	coins.TextColor3 = GOLD

	local weaponLabel = makeHUDLabel(
		gui, "Weapon",
		UDim2.fromScale(0.985, 0.055), UDim2.new(0.22, 0, 0.026, 0),
		10, Enum.TextXAlignment.Right
	)
	weaponLabel.AnchorPoint = Vector2.new(1, 0)
	weaponLabel.BackgroundTransparency = 1
	weaponLabel.TextColor3 = Color3.fromRGB(214, 220, 230)
	weaponLabel.Text = "PISTOL"

	local skinLabel = makeHUDLabel(
		gui, "Skin",
		UDim2.fromScale(0.985, 0.087), UDim2.new(0.22, 0, 0.022, 0),
		9, Enum.TextXAlignment.Right
	)
	skinLabel.AnchorPoint = Vector2.new(1, 0)
	skinLabel.BackgroundTransparency = 1
	skinLabel.TextColor3 = GOLD
	skinLabel.Text = "SKIN: NONE"

	local stowedLabel = makeHUDLabel(
		gui, "Stowed",
		UDim2.fromScale(0.985, 0.114), UDim2.new(0.26, 0, 0.022, 0),
		9, Enum.TextXAlignment.Right
	)
	stowedLabel.AnchorPoint = Vector2.new(1, 0)
	stowedLabel.BackgroundTransparency = 1
	stowedLabel.TextColor3 = Color3.fromRGB(180, 186, 198)
	stowedLabel.Text = "STOWED: -"

	local message = makeHUDLabel(
		gui, "Message",
		UDim2.fromScale(0.5, 0.3), UDim2.new(0.8, 0, 0.06, 0),
		24, Enum.TextXAlignment.Center
	)
	message.AnchorPoint = Vector2.new(0.5, 0.5)
	message.BackgroundTransparency = 1
	message.TextColor3 = Color3.fromRGB(255, 226, 160)
	message.TextStrokeTransparency = 1
	message.TextTransparency = 1

	local crosshair = Instance.new("Frame")
	crosshair.Name = "Crosshair"
	crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
	crosshair.Position = UDim2.fromScale(0.5, 0.5)
	crosshair.Size = UDim2.fromOffset(5, 5)
	crosshair.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	crosshair.BackgroundTransparency = 0.2
	crosshair.BorderSizePixel = 0
	crosshair.Parent = gui
	local crosshairCorner = Instance.new("UICorner")
	crosshairCorner.CornerRadius = UDim.new(1, 0)
	crosshairCorner.Parent = crosshair

	local hint = makeHUDLabel(
		gui, "Hint",
		UDim2.fromScale(0.5, 0.992), UDim2.new(0.64, 0, 0.02, 0),
		8, Enum.TextXAlignment.Center
	)
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.BackgroundTransparency = 1
	hint.TextColor3 = Color3.fromRGB(170, 176, 190)
	hint.Text = "SHIFT SPRINT  -  RIGHT CLICK AIM  -  Q / 1-9 SWITCH WEAPON  -  G DROP  -  Z / X EAT & DRINK  -  M MODS  -  C CRAFT  -  N MAP  -  T TEAM  -  B BUILD  -  R ROTATE  -  HOLD CLICK TO FIRE"

	-- v64: team finder (replaces the old always-on side panel). A tiny TEAM
	-- button (top-right) or T opens a centered panel with a live search box
	-- that filters everyone else in the server, INVITE buttons, and the
	-- accept / decline / join leader / leave actions. Built inside a nested
	-- function so its many local names do not eat makeHUD's register budget.
	local teamUi = (function()
		local panel = Instance.new("Frame")
		panel.Name = "TeamPanel"
		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Position = UDim2.fromScale(0.5, 0.5)
		panel.Size = UDim2.new(0.32, 0, 0.44, 0)
		panel.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
		panel.BackgroundTransparency = 0.1
		panel.BorderSizePixel = 0
		panel.Active = true
		panel.Visible = false
		panel.ZIndex = 20
		panel.Parent = gui
		local panelCorner = Instance.new("UICorner")
		panelCorner.CornerRadius = UDim.new(0, 10)
		panelCorner.Parent = panel
		local panelStroke = Instance.new("UIStroke")
		panelStroke.Color = Color3.fromRGB(190, 164, 96)
		panelStroke.Thickness = 1.5
		panelStroke.Transparency = 0.35
		panelStroke.Parent = panel
		local panelPadding = Instance.new("UIPadding")
		panelPadding.PaddingLeft = UDim.new(0, 10)
		panelPadding.PaddingRight = UDim.new(0, 10)
		panelPadding.PaddingTop = UDim.new(0, 8)
		panelPadding.PaddingBottom = UDim.new(0, 8)
		panelPadding.Parent = panel

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.Size = UDim2.new(0.82, 0, 0.07, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = GOLD
		title.Text = "TEAM FINDER"
		title.ZIndex = 21
		title.Parent = panel
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 12
		titleLimit.Parent = title

		local closeButton = Instance.new("TextButton")
		closeButton.Name = "TeamClose"
		closeButton.AnchorPoint = Vector2.new(1, 0)
		closeButton.Position = UDim2.fromScale(1, 0)
		closeButton.Size = UDim2.new(0.11, 0, 0.07, 0)
		closeButton.BackgroundColor3 = Color3.fromRGB(74, 34, 38)
		closeButton.BorderSizePixel = 0
		closeButton.Font = Enum.Font.GothamBlack
		closeButton.TextScaled = true
		closeButton.TextColor3 = Color3.fromRGB(255, 220, 214)
		closeButton.Text = "X"
		closeButton.Active = true
		closeButton.ZIndex = 21
		closeButton.Parent = panel
		local closeCorner = Instance.new("UICorner")
		closeCorner.CornerRadius = UDim.new(0, 6)
		closeCorner.Parent = closeButton
		local closeLimit = Instance.new("UITextSizeConstraint")
		closeLimit.MaxTextSize = 10
		closeLimit.Parent = closeButton

		local status = Instance.new("TextLabel")
		status.Name = "Status"
		status.Position = UDim2.fromScale(0, 0.086)
		status.Size = UDim2.new(1, 0, 0.085, 0)
		status.BackgroundTransparency = 1
		status.Font = Enum.Font.GothamBold
		status.TextScaled = true
		status.TextWrapped = true
		status.TextXAlignment = Enum.TextXAlignment.Left
		status.TextYAlignment = Enum.TextYAlignment.Top
		status.TextColor3 = Color3.fromRGB(205, 210, 220)
		status.Text = "SOLO - SEARCH FOR PLAYERS BELOW AND PRESS INVITE"
		status.ZIndex = 21
		status.Parent = panel
		local statusLimit = Instance.new("UITextSizeConstraint")
		statusLimit.MaxTextSize = 9
		statusLimit.Parent = status

		local searchBox = Instance.new("TextBox")
		searchBox.Name = "SearchBox"
		searchBox.Position = UDim2.fromScale(0, 0.19)
		searchBox.Size = UDim2.new(1, 0, 0.078, 0)
		searchBox.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
		searchBox.BackgroundTransparency = 0.05
		searchBox.BorderSizePixel = 0
		searchBox.Font = Enum.Font.GothamBold
		searchBox.TextScaled = true
		searchBox.PlaceholderText = "SEARCH PLAYERS BY USERNAME..."
		searchBox.PlaceholderColor3 = Color3.fromRGB(140, 146, 160)
		searchBox.TextColor3 = WHITE
		searchBox.Text = ""
		searchBox.ClearTextOnFocus = false
		searchBox.ZIndex = 21
		searchBox.Parent = panel
		local searchCorner = Instance.new("UICorner")
		searchCorner.CornerRadius = UDim.new(0, 6)
		searchCorner.Parent = searchBox
		local searchPadding = Instance.new("UIPadding")
		searchPadding.PaddingLeft = UDim.new(0, 8)
		searchPadding.PaddingRight = UDim.new(0, 8)
		searchPadding.Parent = searchBox
		local searchLimit = Instance.new("UITextSizeConstraint")
		searchLimit.MaxTextSize = 10
		searchLimit.Parent = searchBox

		local list = Instance.new("Frame")
		list.Name = "PlayerList"
		list.Position = UDim2.fromScale(0, 0.285)
		list.Size = UDim2.new(1, 0, 0.52, 0)
		list.BackgroundTransparency = 1
		list.ZIndex = 21
		list.Parent = panel

		local empty = Instance.new("TextLabel")
		empty.Name = "TeamEmpty"
		empty.Position = UDim2.fromScale(0, 0.02)
		empty.Size = UDim2.new(1, 0, 0.94, 0)
		empty.BackgroundTransparency = 1
		empty.Font = Enum.Font.GothamBold
		empty.TextScaled = true
		empty.TextWrapped = true
		empty.TextColor3 = Color3.fromRGB(150, 160, 176)
		empty.Text = "NO OTHER PLAYERS IN THIS SERVER YET"
		empty.ZIndex = 22
		empty.Parent = list
		local emptyLimit = Instance.new("UITextSizeConstraint")
		emptyLimit.MaxTextSize = 9
		emptyLimit.Parent = empty

		local rows = {}
		for index = 1, 7 do
			local row = Instance.new("Frame")
			row.Name = "PlayerRow" .. index
			row.Position = UDim2.fromScale(0, (index - 1) * 0.142)
			row.Size = UDim2.new(1, 0, 0.132, 0)
			row.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
			row.BackgroundTransparency = 0.08
			row.BorderSizePixel = 0
			row.Visible = false
			row.ZIndex = 22
			row.Parent = list
			local rowCorner = Instance.new("UICorner")
			rowCorner.CornerRadius = UDim.new(0, 5)
			rowCorner.Parent = row

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Name = "Name"
			nameLabel.Position = UDim2.fromScale(0.025, 0.08)
			nameLabel.Size = UDim2.new(0.5, 0, 0.84, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.TextScaled = true
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextColor3 = Color3.fromRGB(232, 236, 244)
			nameLabel.Text = ""
			nameLabel.ZIndex = 23
			nameLabel.Parent = row
			local nameLimit = Instance.new("UITextSizeConstraint")
			nameLimit.MaxTextSize = 9
			nameLimit.Parent = nameLabel

			local infoLabel = Instance.new("TextLabel")
			infoLabel.Name = "Info"
			infoLabel.Position = UDim2.fromScale(0.535, 0.08)
			infoLabel.Size = UDim2.new(0.23, 0, 0.84, 0)
			infoLabel.BackgroundTransparency = 1
			infoLabel.Font = Enum.Font.GothamBold
			infoLabel.TextScaled = true
			infoLabel.TextXAlignment = Enum.TextXAlignment.Left
			infoLabel.TextColor3 = Color3.fromRGB(150, 160, 176)
			infoLabel.Text = ""
			infoLabel.ZIndex = 23
			infoLabel.Parent = row
			local infoLimit = Instance.new("UITextSizeConstraint")
			infoLimit.MaxTextSize = 8
			infoLimit.Parent = infoLabel

			local inviteButton = Instance.new("TextButton")
			inviteButton.Name = "Invite"
			inviteButton.Position = UDim2.fromScale(0.785, 0.12)
			inviteButton.Size = UDim2.new(0.2, 0, 0.76, 0)
			inviteButton.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
			inviteButton.BorderSizePixel = 0
			inviteButton.AutoButtonColor = false
			inviteButton.Font = Enum.Font.GothamBlack
			inviteButton.TextScaled = true
			inviteButton.TextColor3 = WHITE
			inviteButton.Text = "INVITE"
			inviteButton.Active = true
			inviteButton.ZIndex = 23
			inviteButton.Parent = row
			local inviteCorner = Instance.new("UICorner")
			inviteCorner.CornerRadius = UDim.new(0, 5)
			inviteCorner.Parent = inviteButton
			local inviteLimit = Instance.new("UITextSizeConstraint")
			inviteLimit.MaxTextSize = 8
			inviteLimit.Parent = inviteButton
			rows[index] = { frame = row, name = nameLabel, info = infoLabel, button = inviteButton }
		end

		local function makeButton(name, position, size, color, text, maxSize)
			local button = Instance.new("TextButton")
			button.Name = name
			button.Position = position
			button.Size = size
			button.BackgroundColor3 = color
			button.BorderSizePixel = 0
			button.Font = Enum.Font.GothamBlack
			button.TextScaled = true
			button.TextColor3 = WHITE
			button.Text = text
			button.Active = true
			button.ZIndex = 21
			button.Parent = panel
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 6)
			corner.Parent = button
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = maxSize or 10
			limit.Parent = button
			return button
		end

		local accept = makeButton("Accept", UDim2.fromScale(0, 0.83), UDim2.new(0.48, 0, 0.13, 0), Color3.fromRGB(60, 160, 90), "ACCEPT", 10)
		local decline = makeButton("Decline", UDim2.fromScale(0.52, 0.83), UDim2.new(0.48, 0, 0.13, 0), Color3.fromRGB(190, 70, 66), "DECLINE", 10)
		local follow = makeButton("Follow", UDim2.fromScale(0, 0.83), UDim2.new(0.58, 0, 0.13, 0), Color3.fromRGB(70, 160, 140), "JOIN LEADER", 10)
		local leave = makeButton("Leave", UDim2.fromScale(0.61, 0.83), UDim2.new(0.39, 0, 0.13, 0), Color3.fromRGB(140, 74, 74), "LEAVE", 10)
		accept.Visible = false
		decline.Visible = false
		follow.Visible = false
		leave.Visible = false

		-- Always-visible TEAM button (top-right): opens the finder above.
		local teamButton = Instance.new("TextButton")
		teamButton.Name = "TeamButton"
		teamButton.AnchorPoint = Vector2.new(1, 0)
		teamButton.Position = UDim2.fromScale(0.985, 0.146)
		teamButton.Size = UDim2.new(0.11, 0, 0.026, 0)
		teamButton.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
		teamButton.BackgroundTransparency = 0.22
		teamButton.BorderSizePixel = 0
		teamButton.AutoButtonColor = false
		teamButton.Font = Enum.Font.GothamBold
		teamButton.TextScaled = true
		teamButton.TextXAlignment = Enum.TextXAlignment.Center
		teamButton.TextColor3 = Color3.fromRGB(214, 220, 230)
		teamButton.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		teamButton.TextStrokeTransparency = 0.55
		teamButton.Text = "TEAM [T]"
		teamButton.Active = true
		teamButton.Parent = gui
		local teamButtonCorner = Instance.new("UICorner")
		teamButtonCorner.CornerRadius = UDim.new(0, 6)
		teamButtonCorner.Parent = teamButton
		local teamButtonStroke = Instance.new("UIStroke")
		teamButtonStroke.Color = Color3.fromRGB(110, 118, 134)
		teamButtonStroke.Thickness = 1
		teamButtonStroke.Transparency = 0.5
		teamButtonStroke.Parent = teamButton
		local teamButtonLimit = Instance.new("UITextSizeConstraint")
		teamButtonLimit.MaxTextSize = 9
		teamButtonLimit.Parent = teamButton

		return {
			panel = panel,
			status = status,
			searchBox = searchBox,
			list = list,
			empty = empty,
			rows = rows,
			accept = accept,
			decline = decline,
			follow = follow,
			leave = leave,
			button = teamButton,
		}
	end)()

	-- v66: lobby-only UI (shown only while the server's LobbyThirdPerson
	-- attribute is true, i.e. while you are in the death lobby). Two flat
	-- rectangular skin buttons sit near each other in the top-right corner,
	-- UPGRADES opens the top-left permanent-upgrade menu, and PLAY sits at the
	-- bottom-middle. No UICorner is used anywhere in here: every button and
	-- panel is a sharp-cornered rectangle. State.refreshLobbyUi toggles the
	-- root, fills the upgrade rows and shifts the town HUD stacks down while
	-- this layer is showing; the client wires the buttons to LobbyAction.
	local lobbyUi = (function()
		local root = Instance.new("Frame")
		root.Name = "LobbyUI"
		root.Size = UDim2.fromScale(1, 1)
		root.BackgroundTransparency = 1
		root.BorderSizePixel = 0
		root.Active = false
		root.Visible = false
		root.ZIndex = 8
		root.Parent = gui

		local function makeFlatButton(name, accent, labelText, maxSize)
			local button = Instance.new("TextButton")
			button.Name = name
			button.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
			button.BackgroundTransparency = 0.08
			button.BorderSizePixel = 0
			button.Font = Enum.Font.GothamBlack
			button.TextScaled = true
			button.TextWrapped = false
			button.TextColor3 = WHITE
			button.Text = labelText
			button.Active = true
			button.ZIndex = 9
			button.Parent = root
			local stroke = Instance.new("UIStroke")
			stroke.Color = accent
			stroke.Thickness = 1.5
			stroke.Transparency = 0.2
			stroke.Parent = button
			local padding = Instance.new("UIPadding")
			padding.PaddingLeft = UDim.new(0, 4)
			padding.PaddingRight = UDim.new(0, 4)
			padding.Parent = button
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = maxSize
			limit.Parent = button
			return button
		end

		-- Top-right: SKIN SPIN (left) and SKIN LOCKER (right), 0.006 apart.
		local skinSpin = makeFlatButton("SkinSpin", Color3.fromRGB(255, 205, 60), "SKIN SPIN - " .. CONFIG.skinCost .. " COINS", 10)
		skinSpin.AnchorPoint = Vector2.new(1, 0)
		skinSpin.Position = UDim2.fromScale(0.869, 0.015)
		skinSpin.Size = UDim2.new(0.11, 0, 0.038, 0)
		skinSpin.TextColor3 = Color3.fromRGB(255, 226, 150)

		local skinLocker = makeFlatButton("SkinLocker", Color3.fromRGB(120, 160, 210), "SKIN LOCKER - FREE", 10)
		skinLocker.AnchorPoint = Vector2.new(1, 0)
		skinLocker.Position = UDim2.fromScale(0.985, 0.015)
		skinLocker.Size = UDim2.new(0.11, 0, 0.038, 0)
		skinLocker.TextColor3 = Color3.fromRGB(196, 220, 250)

		-- Top-left: UPGRADES toggle + the pop-up menu under it.
		local upgradeToggle = makeFlatButton("UpgradeToggle", Color3.fromRGB(255, 205, 60), "UPGRADES", 12)
		upgradeToggle.Position = UDim2.fromScale(0.015, 0.015)
		upgradeToggle.Size = UDim2.new(0.13, 0, 0.038, 0)
		upgradeToggle.TextColor3 = GOLD

		local upgradeMenu = Instance.new("Frame")
		upgradeMenu.Name = "UpgradeMenu"
		upgradeMenu.Position = UDim2.fromScale(0.015, 0.058)
		upgradeMenu.Size = UDim2.new(0.32, 0, 0.36, 0)
		upgradeMenu.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
		upgradeMenu.BackgroundTransparency = 0.06
		upgradeMenu.BorderSizePixel = 0
		upgradeMenu.Active = true
		upgradeMenu.Visible = false
		upgradeMenu.ZIndex = 10
		upgradeMenu.Parent = root
		local menuStroke = Instance.new("UIStroke")
		menuStroke.Color = Color3.fromRGB(190, 164, 96)
		menuStroke.Thickness = 1.5
		menuStroke.Transparency = 0.3
		menuStroke.Parent = upgradeMenu
		local menuPadding = Instance.new("UIPadding")
		menuPadding.PaddingLeft = UDim.new(0, 10)
		menuPadding.PaddingRight = UDim.new(0, 10)
		menuPadding.PaddingTop = UDim.new(0, 8)
		menuPadding.PaddingBottom = UDim.new(0, 8)
		menuPadding.Parent = upgradeMenu

		local upgradeTitle = Instance.new("TextLabel")
		upgradeTitle.Name = "UpgradeTitle"
		upgradeTitle.Position = UDim2.fromScale(0, 0)
		upgradeTitle.Size = UDim2.new(1, 0, 0.1, 0)
		upgradeTitle.BackgroundTransparency = 1
		upgradeTitle.Font = Enum.Font.GothamBlack
		upgradeTitle.TextScaled = true
		upgradeTitle.TextXAlignment = Enum.TextXAlignment.Left
		upgradeTitle.TextColor3 = GOLD
		upgradeTitle.Text = "UPGRADES"
		upgradeTitle.ZIndex = 11
		upgradeTitle.Parent = upgradeMenu
		local upgradeTitleLimit = Instance.new("UITextSizeConstraint")
		upgradeTitleLimit.MaxTextSize = 13
		upgradeTitleLimit.Parent = upgradeTitle

		local upgradeHelp = Instance.new("TextLabel")
		upgradeHelp.Name = "UpgradeHelp"
		upgradeHelp.Position = UDim2.fromScale(0, 0.095)
		upgradeHelp.Size = UDim2.new(1, 0, 0.065, 0)
		upgradeHelp.BackgroundTransparency = 1
		upgradeHelp.Font = Enum.Font.GothamBold
		upgradeHelp.TextScaled = true
		upgradeHelp.TextXAlignment = Enum.TextXAlignment.Left
		upgradeHelp.TextColor3 = Color3.fromRGB(170, 176, 190)
		upgradeHelp.Text = "CLICK ONE TO UPGRADE  -  COINS 0"
		upgradeHelp.ZIndex = 11
		upgradeHelp.Parent = upgradeMenu
		local upgradeHelpLimit = Instance.new("UITextSizeConstraint")
		upgradeHelpLimit.MaxTextSize = 8
		upgradeHelpLimit.Parent = upgradeHelp

		-- Rows in order: Speed, Health, Gun Slots, Damage.
		local upgradeRows = {}
		for index, key in ipairs({ "speed", "health", "slots", "damage" }) do
			local row = Instance.new("TextButton")
			row.Name = "Upgrade_" .. key
			row.Position = UDim2.fromScale(0, 0.2 + (index - 1) * 0.195)
			row.Size = UDim2.new(1, 0, 0.165, 0)
			row.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
			row.BackgroundTransparency = 0.05
			row.BorderSizePixel = 0
			row.Font = Enum.Font.GothamBold
			row.TextScaled = true
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextColor3 = WHITE
			row.Text = ""
			row.Active = true
			row.ZIndex = 11
			row.Parent = upgradeMenu
			local rowStroke = Instance.new("UIStroke")
			rowStroke.Color = Color3.fromRGB(90, 120, 160)
			rowStroke.Thickness = 1
			rowStroke.Transparency = 0.55
			rowStroke.Parent = row
			local rowPadding = Instance.new("UIPadding")
			rowPadding.PaddingLeft = UDim.new(0, 8)
			rowPadding.PaddingRight = UDim.new(0, 8)
			rowPadding.Parent = row
			local rowLimit = Instance.new("UITextSizeConstraint")
			rowLimit.MaxTextSize = 10
			rowLimit.Parent = row
			upgradeRows[key] = row
		end

		-- Bottom-middle: PLAY returns to the infected town (replaces the old pad).
		local playButton = makeFlatButton("PlayButton", Color3.fromRGB(80, 200, 120), "PLAY", 14)
		playButton.AnchorPoint = Vector2.new(0.5, 1)
		playButton.Position = UDim2.fromScale(0.5, 0.958)
		playButton.Size = UDim2.new(0.2, 0, 0.05, 0)
		playButton.BackgroundColor3 = Color3.fromRGB(46, 130, 82)
		playButton.BackgroundTransparency = 0.04
		playButton.TextColor3 = Color3.fromRGB(240, 255, 244)

		return {
			root = root,
			skinSpin = skinSpin,
			skinLocker = skinLocker,
			upgradeToggle = upgradeToggle,
			upgradeMenu = upgradeMenu,
			upgradeHelp = upgradeHelp,
			upgradeRows = upgradeRows,
			play = playButton,
		}
	end)()

	-- Weapon mod panel (hidden until the MODS line or M is pressed).
	local modPanel = Instance.new("Frame")
	modPanel.Name = "ModPanel"
	modPanel.Position = UDim2.fromScale(0.015, 0.21)
	modPanel.Size = UDim2.new(0.3, 0, 0.52, 0)
	modPanel.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	modPanel.BackgroundTransparency = 0.16
	modPanel.BorderSizePixel = 0
	modPanel.Active = true
	modPanel.Visible = false
	modPanel.Parent = gui
	local modCorner = Instance.new("UICorner")
	modCorner.CornerRadius = UDim.new(0, 8)
	modCorner.Parent = modPanel
	local modStroke = Instance.new("UIStroke")
	modStroke.Color = Color3.fromRGB(90, 120, 160)
	modStroke.Thickness = 1
	modStroke.Transparency = 0.45
	modStroke.Parent = modPanel
	local modPadding = Instance.new("UIPadding")
	modPadding.PaddingLeft = UDim.new(0, 8)
	modPadding.PaddingRight = UDim.new(0, 8)
	modPadding.PaddingTop = UDim.new(0, 6)
	modPadding.PaddingBottom = UDim.new(0, 6)
	modPadding.Parent = modPanel

	local function makeModText(name, yScale, ySize, maxSize, color)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.Position = UDim2.fromScale(0, yScale)
		label.Size = UDim2.new(1, 0, ySize, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = color
		label.Text = ""
		label.Parent = modPanel
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = maxSize
		limit.Parent = label
		return label
	end

	local modTitle = makeModText("Title", 0.0, 0.06, 12, GOLD)
	local modHelp = makeModText("Help", 0.062, 0.036, 9, Color3.fromRGB(170, 176, 190))
	modHelp.Text = "CLICK A CARRIED MOD TO ATTACH IT TO THIS GUN"

	local modSlots = {}
	local modRemove = {}
	for index, slot in ipairs(State.MOD_SLOT_ORDER) do
		local row = Instance.new("Frame")
		row.Name = "SlotRow_" .. slot
		row.Position = UDim2.fromScale(0, 0.112 + (index - 1) * 0.078)
		row.Size = UDim2.new(1, 0, 0.068, 0)
		row.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
		row.BackgroundTransparency = 0.12
		row.BorderSizePixel = 0
		row.Active = true
		row.Parent = modPanel
		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 6)
		rowCorner.Parent = row
		local slotLabel = Instance.new("TextLabel")
		slotLabel.Name = "Label"
		slotLabel.Position = UDim2.fromScale(0.03, 0.1)
		slotLabel.Size = UDim2.new(0.67, 0, 0.8, 0)
		slotLabel.BackgroundTransparency = 1
		slotLabel.Font = Enum.Font.GothamBold
		slotLabel.TextScaled = true
		slotLabel.TextXAlignment = Enum.TextXAlignment.Left
		slotLabel.TextColor3 = Color3.fromRGB(120, 126, 138)
		slotLabel.Text = State.MOD_SLOT_NAMES[slot] .. ": EMPTY"
		slotLabel.Parent = row
		local slotLimit = Instance.new("UITextSizeConstraint")
		slotLimit.MaxTextSize = 10
		slotLimit.Parent = slotLabel
		local removeButton = Instance.new("TextButton")
		removeButton.Name = "Remove_" .. slot
		removeButton.Position = UDim2.fromScale(0.72, 0.12)
		removeButton.Size = UDim2.new(0.26, 0, 0.76, 0)
		removeButton.BackgroundColor3 = Color3.fromRGB(150, 80, 80)
		removeButton.BackgroundTransparency = 0.12
		removeButton.BorderSizePixel = 0
		removeButton.AutoButtonColor = false
		removeButton.Font = Enum.Font.GothamBlack
		removeButton.TextScaled = true
		removeButton.TextColor3 = WHITE
		removeButton.Text = "REMOVE"
		removeButton.Visible = false
		removeButton.Parent = row
		local removeCorner = Instance.new("UICorner")
		removeCorner.CornerRadius = UDim.new(0, 5)
		removeCorner.Parent = removeButton
		local removeLimit = Instance.new("UITextSizeConstraint")
		removeLimit.MaxTextSize = 9
		removeLimit.Parent = removeButton
		modSlots[slot] = slotLabel
		modRemove[slot] = removeButton
	end

	local modBagTitle = makeModText("BagTitle", 0.442, 0.04, 9, Color3.fromRGB(200, 208, 222))
	local modBagRows = {}
	for index = 1, CONFIG.maxModBag do
		local rowButton = Instance.new("TextButton")
		rowButton.Name = "Bag_" .. index
		rowButton.Position = UDim2.fromScale(0, 0.492 + (index - 1) * 0.054)
		rowButton.Size = UDim2.new(1, 0, 0.046, 0)
		rowButton.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
		rowButton.BackgroundTransparency = 0.12
		rowButton.BorderSizePixel = 0
		rowButton.AutoButtonColor = false
		rowButton.Font = Enum.Font.GothamBold
		rowButton.TextScaled = true
		rowButton.TextXAlignment = Enum.TextXAlignment.Left
		rowButton.Text = ""
		rowButton.Visible = false
		rowButton.Parent = modPanel
		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 5)
		rowCorner.Parent = rowButton
		local rowPadding = Instance.new("UIPadding")
		rowPadding.PaddingLeft = UDim.new(0, 6)
		rowPadding.PaddingRight = UDim.new(0, 6)
		rowPadding.Parent = rowButton
		local rowLimit = Instance.new("UITextSizeConstraint")
		rowLimit.MaxTextSize = 9
		rowLimit.Parent = rowButton
		table.insert(modBagRows, rowButton)
	end

	-- Screen-top super-boss bar used only while the Zombie Mech is alive.
	local mechBar = Instance.new("Frame")
	mechBar.Name = "MechBossBar"
	mechBar.AnchorPoint = Vector2.new(0.5, 0)
	mechBar.Position = UDim2.fromScale(0.5, 0.205)
	mechBar.Size = UDim2.new(0.32, 0, 0.062, 0)
	mechBar.BackgroundColor3 = Color3.fromRGB(18, 12, 12)
	mechBar.BackgroundTransparency = 0.22
	mechBar.BorderSizePixel = 0
	mechBar.Visible = false
	mechBar.Parent = gui

	local mechCorner = Instance.new("UICorner")
	mechCorner.CornerRadius = UDim.new(0, 10)
	mechCorner.Parent = mechBar

	local mechStroke = Instance.new("UIStroke")
	mechStroke.Color = Color3.fromRGB(255, 120, 60)
	mechStroke.Thickness = 2
	mechStroke.Transparency = 0.1
	mechStroke.Parent = mechBar

	local mechTitle = Instance.new("TextLabel")
	mechTitle.Name = "Title"
	mechTitle.Size = UDim2.new(1, 0, 0.46, 0)
	mechTitle.Position = UDim2.new(0, 0, 0.02, 0)
	mechTitle.BackgroundTransparency = 1
	mechTitle.Font = Enum.Font.GothamBlack
	mechTitle.TextScaled = true
	mechTitle.TextXAlignment = Enum.TextXAlignment.Center
	mechTitle.TextColor3 = Color3.fromRGB(255, 150, 90)
	mechTitle.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	mechTitle.TextStrokeTransparency = 0.25
	mechTitle.Text = "ZOMBIE MECH"
	mechTitle.Parent = mechBar
	local mechTitleLimit = Instance.new("UITextSizeConstraint")
	mechTitleLimit.MaxTextSize = 18
	mechTitleLimit.Parent = mechTitle

	local mechBarBack = Instance.new("Frame")
	mechBarBack.Name = "HealthBack"
	mechBarBack.Position = UDim2.new(0.04, 0, 0.54, 0)
	mechBarBack.Size = UDim2.new(0.92, 0, 0.36, 0)
	mechBarBack.BackgroundColor3 = Color3.fromRGB(44, 22, 18)
	mechBarBack.BorderSizePixel = 0
	mechBarBack.Parent = mechBar
	local mechBarCorner = Instance.new("UICorner")
	mechBarCorner.CornerRadius = UDim.new(0, 6)
	mechBarCorner.Parent = mechBarBack

	local mechFill = Instance.new("Frame")
	mechFill.Name = "Fill"
	mechFill.Size = UDim2.fromScale(1, 1)
	mechFill.BackgroundColor3 = Color3.fromRGB(255, 90, 50)
	mechFill.BorderSizePixel = 0
	mechFill.Parent = mechBarBack
	local mechFillCorner = Instance.new("UICorner")
	mechFillCorner.CornerRadius = UDim.new(0, 6)
	mechFillCorner.Parent = mechFill

	local mechHp = Instance.new("TextLabel")
	mechHp.Name = "Hp"
	mechHp.Size = UDim2.fromScale(1, 1)
	mechHp.BackgroundTransparency = 1
	mechHp.Font = Enum.Font.GothamBold
	mechHp.TextScaled = true
	mechHp.TextColor3 = Color3.fromRGB(255, 255, 255)
	mechHp.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	mechHp.TextStrokeTransparency = 0.25
	mechHp.Text = ""
	mechHp.Parent = mechBarBack
	local mechHpLimit = Instance.new("UITextSizeConstraint")
	mechHpLimit.MaxTextSize = 11
	mechHpLimit.Parent = mechHp

	local blindOverlay = Instance.new("Frame")
	blindOverlay.Name = "BlindOverlay"
	blindOverlay.Size = UDim2.fromScale(1, 1)
	blindOverlay.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
	blindOverlay.BackgroundTransparency = 1
	blindOverlay.BorderSizePixel = 0
	blindOverlay.ZIndex = 50
	blindOverlay.Active = false
	blindOverlay.Parent = gui

	local blindLabel = Instance.new("TextLabel")
	blindLabel.Name = "BlindLabel"
	blindLabel.Size = UDim2.fromScale(1, 0.12)
	blindLabel.Position = UDim2.fromScale(0, 0.44)
	blindLabel.BackgroundTransparency = 1
	blindLabel.Font = Enum.Font.GothamBlack
	blindLabel.TextScaled = true
	blindLabel.TextColor3 = Color3.fromRGB(70, 20, 24)
	blindLabel.Text = "BLINDED BY THE DOCTOR!"
	blindLabel.TextTransparency = 1
	blindLabel.ZIndex = 51
	blindLabel.Parent = blindOverlay

	local blindLimit = Instance.new("UITextSizeConstraint")
	blindLimit.MaxTextSize = 30
	blindLimit.Parent = blindLabel

	-- Mystery note reader: a dim layer with a paper sheet. The client closes it
	-- by clicking (sends UnknownAction "closeNote").
	local noteOverlay = Instance.new("TextButton")
	noteOverlay.Name = "NoteOverlay"
	noteOverlay.Size = UDim2.fromScale(1, 1)
	noteOverlay.BackgroundColor3 = Color3.fromRGB(4, 5, 8)
	noteOverlay.BackgroundTransparency = 0.28
	noteOverlay.AutoButtonColor = false
	noteOverlay.Text = ""
	noteOverlay.Visible = false
	noteOverlay.ZIndex = 40
	noteOverlay.Parent = gui
	local notePaper = Instance.new("Frame")
	notePaper.Name = "Paper"
	notePaper.AnchorPoint = Vector2.new(0.5, 0.5)
	notePaper.Position = UDim2.fromScale(0.5, 0.5)
	notePaper.Size = UDim2.new(0.46, 0, 0.56, 0)
	notePaper.BackgroundColor3 = Color3.fromRGB(228, 216, 188)
	notePaper.BorderSizePixel = 0
	notePaper.Rotation = -1.4
	notePaper.ZIndex = 41
	notePaper.Parent = noteOverlay
	local notePaperCorner = Instance.new("UICorner")
	notePaperCorner.CornerRadius = UDim.new(0, 4)
	notePaperCorner.Parent = notePaper
	local notePaperStroke = Instance.new("UIStroke")
	notePaperStroke.Color = Color3.fromRGB(120, 96, 70)
	notePaperStroke.Thickness = 1.5
	notePaperStroke.Transparency = 0.4
	notePaperStroke.Parent = notePaper
	local notePadding = Instance.new("UIPadding")
	notePadding.PaddingLeft = UDim.new(0, 22)
	notePadding.PaddingRight = UDim.new(0, 22)
	notePadding.PaddingTop = UDim.new(0, 16)
	notePadding.PaddingBottom = UDim.new(0, 14)
	notePadding.Parent = notePaper
	for lineIndex = 1, 6 do
		local rule = Instance.new("Frame")
		rule.Name = "Rule"
		rule.Position = UDim2.new(0.06, 0, 0.2 + (lineIndex - 1) * 0.115, 0)
		rule.Size = UDim2.new(0.88, 0, 0, 1)
		rule.BackgroundColor3 = Color3.fromRGB(176, 158, 126)
		rule.BackgroundTransparency = 0.55
		rule.BorderSizePixel = 0
		rule.ZIndex = 42
		rule.Parent = notePaper
	end
	local noteTitle = Instance.new("TextLabel")
	noteTitle.Name = "NoteTitle"
	noteTitle.Size = UDim2.new(1, 0, 0.1, 0)
	noteTitle.BackgroundTransparency = 1
	noteTitle.Font = Enum.Font.GothamBlack
	noteTitle.TextScaled = true
	noteTitle.TextXAlignment = Enum.TextXAlignment.Left
	noteTitle.TextColor3 = Color3.fromRGB(92, 70, 52)
	noteTitle.Text = "A SCRAP OF PAPER"
	noteTitle.ZIndex = 43
	noteTitle.Parent = notePaper
	local noteTitleLimit = Instance.new("UITextSizeConstraint")
	noteTitleLimit.MaxTextSize = 12
	noteTitleLimit.Parent = noteTitle
	local noteBody = Instance.new("TextLabel")
	noteBody.Name = "NoteBody"
	noteBody.Position = UDim2.fromScale(0, 0.13)
	noteBody.Size = UDim2.new(1, 0, 0.72, 0)
	noteBody.BackgroundTransparency = 1
	noteBody.Font = Enum.Font.PatrickHand
	noteBody.TextScaled = true
	noteBody.TextWrapped = true
	noteBody.TextXAlignment = Enum.TextXAlignment.Left
	noteBody.TextYAlignment = Enum.TextYAlignment.Top
	noteBody.TextColor3 = Color3.fromRGB(48, 36, 30)
	noteBody.Text = ""
	noteBody.ZIndex = 43
	noteBody.Parent = notePaper
	local noteBodyLimit = Instance.new("UITextSizeConstraint")
	noteBodyLimit.MaxTextSize = 18
	noteBodyLimit.MinTextSize = 9
	noteBodyLimit.Parent = noteBody
	local noteCount = Instance.new("TextLabel")
	noteCount.Name = "NoteCount"
	noteCount.Position = UDim2.fromScale(0, 0.9)
	noteCount.Size = UDim2.new(1, 0, 0.08, 0)
	noteCount.BackgroundTransparency = 1
	noteCount.Font = Enum.Font.GothamBold
	noteCount.TextScaled = true
	noteCount.TextXAlignment = Enum.TextXAlignment.Left
	noteCount.TextColor3 = Color3.fromRGB(120, 98, 78)
	noteCount.Text = ""
	noteCount.ZIndex = 43
	noteCount.Parent = notePaper
	local noteCountLimit = Instance.new("UITextSizeConstraint")
	noteCountLimit.MaxTextSize = 9
	noteCountLimit.Parent = noteCount

	-- Survivor Challenges panel (daily / weekly / achievements / titles),
	-- hidden until the gold CHALLENGE BOARD pad at the fort is clicked.
	local challengeUi = nil
	if State.createChallengePanel then
		challengeUi = State.createChallengePanel(gui)
	end
	-- Crafting bench panel (v56), hidden until C / the CRAFT line opens it.
	local craftUi = nil
	if State.createCraftPanel then
		craftUi = State.createCraftPanel(gui)
	end

	-- v66: remember the town-HUD stack positions so the lobby UI can shift
	-- them down 0.045 while its corner buttons are showing, and restore them
	-- in town. (teamUi.button sits in the right-hand stack.)
	local townStack = {}
	for _, stackLabel in ipairs({
		wall, hp, wire, materials, modsLine, craftLine,
		coins, weaponLabel, skinLabel, stowedLabel, teamUi.button,
	}) do
		table.insert(townStack, {
			label = stackLabel,
			x = stackLabel.Position.X.Scale,
			y = stackLabel.Position.Y.Scale,
		})
	end

	State.hud[player] = {
		gui = gui,
		challenge = challengeUi,
		craft = craftUi,
		mechBar = mechBar,
		mechFill = mechFill,
		mechHp = mechHp,
		blind = blindOverlay,
		blindLabel = blindLabel,
		blindToken = 0,
		wave = wave,
		info = info,
		boss = boss,
		objective = objective,
		objectiveSub = objectiveSub,
		timerBar = timerBar,
		timerFill = timerFill,
		timerLabel = timerLabel,
		wall = wall,
		hp = hp,
		wire = wire,
		hungerBar = hungerBar,
		thirstBar = thirstBar,
		materials = materials,
		foodSlots = foodSlots,
		modsLine = modsLine,
		craftLine = craftLine,
		modPanel = modPanel,
		modTitle = modTitle,
		modHelp = modHelp,
		modSlots = modSlots,
		modRemove = modRemove,
		modBagTitle = modBagTitle,
		modBagRows = modBagRows,
		noteOverlay = noteOverlay,
		noteTitle = noteTitle,
		noteBody = noteBody,
		noteCount = noteCount,
		noteToken = 0,
		coins = coins,
		weapon = weaponLabel,
		skin = skinLabel,
		stowed = stowedLabel,
		message = message,
		messageToken = 0,
		teamUi = teamUi,
		lobbyUi = lobbyUi,
		townStack = townStack,
	}
	refreshTeamUi(player)
	-- New player: refresh everyone else's team-search list so they appear.
	for other in pairs(State.hud) do
		if other ~= player then
			refreshTeamUi(other)
		end
	end
	if State.refreshModUi then
		State.refreshModUi(player)
	end
	if State.refreshLobbyUi then
		State.refreshLobbyUi(player)
	end
end

-- v66: lobby UI refresh. Shows the lobby-only skin buttons, UPGRADES menu and
-- PLAY button while the player is in the death lobby (LobbyThirdPerson
-- attribute), shifts the town-HUD stacks down 0.045 under the corner buttons
-- (and back up in town), and keeps the four upgrade rows' levels, costs and
-- affordability current. Called from applyCameraFor on every lobby/town
-- switch, from makeHUD when a player joins and from updateHUD every 0.2s.
State.refreshLobbyUi = function(player)
	local hud = State.hud and State.hud[player]
	local ui = hud and hud.lobbyUi
	if not ui then
		return
	end
	local inLobby = player:GetAttribute("LobbyThirdPerson") == true
	if ui.root.Visible ~= inLobby then
		ui.root.Visible = inLobby
		if not inLobby then
			ui.upgradeMenu.Visible = false
		end
		local shift = inLobby and 0.045 or 0
		for _, entry in ipairs(hud.townStack or {}) do
			entry.label.Position = UDim2.fromScale(entry.x, entry.y + shift)
		end
	end
	if not inLobby then
		return
	end

	local stats = getStats(player)
	local coins = stats and stats.Coins.Value or 0
	ui.upgradeHelp.Text = "CLICK ONE TO UPGRADE  -  COINS " .. coins

	local function refreshRow(row, level, maxLevel, cost, text, maxedText)
		if level >= maxLevel or not cost then
			row.Text = maxedText
			row.TextColor3 = Color3.fromRGB(130, 230, 150)
		else
			row.Text = text .. "  -  " .. cost .. " COINS"
			row.TextColor3 = coins >= cost and WHITE or Color3.fromRGB(160, 166, 180)
		end
	end

	local speedLevel = State.permSpeed[player] or 0
	refreshRow(
		ui.upgradeRows.speed,
		speedLevel,
		MAX_PERM_SPEED,
		CONFIG.permSpeedCosts[speedLevel + 1],
		"SPEED  LV " .. speedLevel .. "/" .. MAX_PERM_SPEED .. "  -  +2 WALK",
		"SPEED  -  LV " .. MAX_PERM_SPEED .. "/" .. MAX_PERM_SPEED .. "  -  MAXED"
	)
	local healthLevel = State.permHealth[player] or 0
	refreshRow(
		ui.upgradeRows.health,
		healthLevel,
		MAX_PERM_HEALTH,
		CONFIG.permHealthCosts[healthLevel + 1],
		"HEALTH  LV " .. healthLevel .. "/" .. MAX_PERM_HEALTH .. "  -  +25 HP",
		"HEALTH  -  LV " .. MAX_PERM_HEALTH .. "/" .. MAX_PERM_HEALTH .. "  -  MAXED"
	)
	local slotLevel = State.permSlots[player] or 0
	refreshRow(
		ui.upgradeRows.slots,
		slotLevel,
		MAX_PERM_SLOTS,
		CONFIG.permSlotCosts[slotLevel + 1],
		"GUN SLOTS  LV " .. slotLevel .. "/" .. MAX_PERM_SLOTS .. "  -  NOW " .. (2 + slotLevel),
		"GUN SLOTS  -  LV " .. MAX_PERM_SLOTS .. "/" .. MAX_PERM_SLOTS .. "  -  MAXED"
	)
	local damageLevel = State.permDamage[player] or 0
	refreshRow(
		ui.upgradeRows.damage,
		damageLevel,
		CONFIG.maxPermDamage,
		CONFIG.permDamageCosts[damageLevel + 1],
		"DAMAGE  LV " .. damageLevel .. "/" .. CONFIG.maxPermDamage .. "  -  +"
			.. math.floor(CONFIG.permDamagePerLevel * 100) .. "%",
		"DAMAGE  -  LV " .. CONFIG.maxPermDamage .. "/" .. CONFIG.maxPermDamage .. "  -  MAXED"
	)
end

local function showMessage(player, text, hold)
	local hud = State.hud[player]
	if not hud then
		return
	end
	local label = hud.message
	hud.messageToken += 1
	local token = hud.messageToken
	label.Text = text
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0.35
	task.delay(hold or 2.6, function()
		if hud.messageToken ~= token then
			return
		end
		TweenService:Create(label, TweenInfo.new(0.7), {
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		}):Play()
	end)
end

local function announce(text)
	for player in pairs(State.hud) do
		if player.Parent then
			showMessage(player, text)
		end
	end
end

local function updateHUD()
	local alive = countAliveZombies()
	local wires = countAliveWires()
	for player, hud in pairs(State.hud) do
		if player.Parent and hud.gui.Parent then
			local remaining = math.max(0, math.ceil((State.phaseEndsAt or 0) - os.clock()))
			local minutes = math.floor(remaining / 60)
			local seconds = remaining % 60
			if State.bloodMoon then
				hud.wave.Text = string.format("BLOOD MOON  -  %d:%02d", minutes, seconds)
				hud.wave.TextColor3 = Color3.fromRGB(255, 110, 96)
			else
				hud.wave.Text = string.format(
					"%s %d  -  %d:%02d",
					State.phase == "night" and "NIGHT" or "DAY",
					State.dayNumber or 1,
					minutes,
					seconds
				)
				hud.wave.TextColor3 = Color3.fromRGB(255, 236, 200)
			end

			local nextMilestone = BOSS_MILESTONES[State.nextBossMilestone]
			local mech = State.mech
			if nextMilestone then
				hud.boss.Text = string.format(
					"KILLS %d  -  NEXT BOSS AT %d",
					State.totalKills,
					nextMilestone.kills
				)
			elseif mech and not mech.dead then
				hud.boss.Text = string.format("KILLS %d  -  ZOMBIE MECH ACTIVE", State.totalKills)
			else
				hud.boss.Text = string.format(
					"KILLS %d  -  NEXT BOSS AT %d",
					State.totalKills,
					State.nextMechKills
				)
			end

			if hud.mechBar then
				if mech and not mech.dead then
					hud.mechBar.Visible = true
					local fraction = math.clamp(mech.hp / mech.maxHP, 0, 1)
					hud.mechFill.Size = UDim2.fromScale(fraction, 1)
					hud.mechHp.Text = string.format("%d / %d", math.max(0, math.ceil(mech.hp)), mech.maxHP)
				elseif hud.mechBar.Visible then
					hud.mechBar.Visible = false
				end
			end
			if State.lobbySpawn and player.RespawnLocation == State.lobbySpawn then
				hud.info.Text = "IN THE LOBBY - UPGRADE, SPIN OR PRESS PLAY"
				hud.timerBar.Visible = false
			else
				local startedAt = State.survivalStart[player]
				local seconds = startedAt and math.max(0, os.clock() - startedAt) or 0
				local minutes = math.floor(seconds / 60)
				local secs = math.floor(seconds % 60)
				hud.info.Text = string.format(
					"ZOMBIES: %d  -  LEVEL %d  -  XP %d/%d",
					alive,
					State.level[player] or 1,
					math.floor(State.xp[player] or 0),
					State.xpNeed(State.level[player] or 1)
				)
				hud.timerBar.Visible = true
				hud.timerFill.Size = UDim2.fromScale(math.clamp((seconds % 60) / 60, 0, 1), 1)
				hud.timerLabel.Text = string.format("TIME SURVIVED  %d:%02d", minutes, secs)
			end

			if State.wallAlive then
				local fraction = math.clamp(State.wallHP / State.wallMaxHP, 0, 1)
				hud.wall.Text = string.format("WALL  %d / %d", math.max(0, math.ceil(State.wallHP)), State.wallMaxHP)
				if fraction > 0.6 then
					hud.wall.TextColor3 = GREEN
				elseif fraction > 0.3 then
					hud.wall.TextColor3 = YELLOW
				else
					hud.wall.TextColor3 = RED
				end
			else
				hud.wall.Text = "WALL DESTROYED - REPAIR PAD"
				hud.wall.TextColor3 = RED
			end

			hud.wire.Text = "WIRE  " .. wires .. " / " .. #WIRE_SLOTS
			if wires == #WIRE_SLOTS then
				hud.wire.TextColor3 = GREEN
			elseif wires > 0 then
				hud.wire.TextColor3 = YELLOW
			else
				hud.wire.TextColor3 = RED
			end

			local stats = getStats(player)
			hud.coins.Text = "COINS  " .. (stats and stats.Coins.Value or 0)

			local weapon = WEAPON_BY_ID[State.weapon[player] or "pistol"] or WEAPON_BY_ID.pistol
			local loadout = State.loadout[player] or {}
			local maxSlots = State.maxSlots[player] or 2
			local activeSlot = 1
			for index, carriedId in ipairs(loadout) do
				if carriedId == weapon.id then
					activeSlot = index
					break
				end
			end
			if weapon.kind == "throw" then
				local ammo = (State.getThrowAmmo and State.getThrowAmmo(player, weapon.id)) or 0
				hud.weapon.Text = string.format("[%d] %s  x%d", activeSlot, weapon.name, ammo)
				hud.weapon.TextColor3 = Color3.fromRGB(214, 220, 230)
			elseif State.AMMO_BY_WEAPON and State.AMMO_BY_WEAPON[weapon.id] and State.AMMO_TYPES then
				local ammoType = State.AMMO_BY_WEAPON[weapon.id]
				local ammoDef = State.AMMO_TYPES[ammoType]
				local count = (State.ammoForWeapon and State.ammoForWeapon(player, weapon.id)) or 0
				if count <= 0 then
					hud.weapon.Text = string.format("[%d] %s  NO %s AMMO", activeSlot, weapon.name, ammoDef.short)
					hud.weapon.TextColor3 = RED
				else
					hud.weapon.Text = string.format("[%d] %s  %d %s", activeSlot, weapon.name, count, ammoDef.short)
					if count <= ammoDef.pickup then
						hud.weapon.TextColor3 = YELLOW
					else
						hud.weapon.TextColor3 = Color3.fromRGB(214, 220, 230)
					end
				end
			else
				hud.weapon.Text = string.format("[%d] %s", activeSlot, weapon.name)
				hud.weapon.TextColor3 = Color3.fromRGB(214, 220, 230)
			end

			local skin = SKIN_BY_ID[State.skin[player]]
			hud.skin.Text = "SKIN: " .. (skin and skin.name or "NONE")
			hud.skin.TextColor3 = skin and (skin.labelColor or skin.color) or Color3.fromRGB(170, 176, 190)

			-- Numbered loadout strip; the weapon in your hands is in brackets.
			-- Guns show how many rounds of their ammo type you have left,
			-- throwables show their bundle count, melee weapons show nothing extra.
			local slotParts = {}
			for index, carriedId in ipairs(loadout) do
				local def = WEAPON_BY_ID[carriedId]
				if def then
					local label
					if def.kind == "throw" then
						local count = (State.getThrowAmmo and State.getThrowAmmo(player, carriedId)) or 0
						label = string.format("%d %s x%d", index, def.name, count)
					elseif State.AMMO_BY_WEAPON and State.AMMO_BY_WEAPON[carriedId] then
						local count = (State.ammoForWeapon and State.ammoForWeapon(player, carriedId)) or 0
						label = string.format("%d %s %d", index, def.name, count)
					else
						label = string.format("%d %s", index, def.name)
					end
					if carriedId == weapon.id then
						table.insert(slotParts, "[" .. label .. "]")
					else
						table.insert(slotParts, label)
					end
				end
			end
			local stowedText = string.format("LOADOUT %d/%d", #loadout, maxSlots)
			if #slotParts > 0 then
				stowedText = stowedText .. "  -  " .. table.concat(slotParts, "  ")
			end
			hud.stowed.Text = stowedText

			-- "END THE INFECTION" finale tracker (hidden until the first Mech falls).
			if hud.objective and State.finaleHudLines then
				local title, sub, tint = State.finaleHudLines(player)
				if title then
					if hud.objective.Text ~= title then
						hud.objective.Text = title
					end
					hud.objective.TextColor3 = tint or Color3.fromRGB(140, 245, 205)
					hud.objective.Visible = true
					local hasSub = sub ~= nil and sub ~= ""
					hud.objectiveSub.Visible = hasSub
					if hasSub and hud.objectiveSub.Text ~= sub then
						hud.objectiveSub.Text = sub
					end
				elseif hud.objective.Visible then
					hud.objective.Visible = false
					hud.objectiveSub.Visible = false
				end
			end

			-- Compass waypoint for this player (the client compass shows it).
			if State.finaleWaypoint then
				local wx, wz, wlabel = State.finaleWaypoint(player)
				if wx and wz and wlabel then
					local rx = math.floor(wx + 0.5)
					local rz = math.floor(wz + 0.5)
					if player:GetAttribute("ObjectiveX") ~= rx then
						player:SetAttribute("ObjectiveX", rx)
					end
					if player:GetAttribute("ObjectiveZ") ~= rz then
						player:SetAttribute("ObjectiveZ", rz)
					end
					if player:GetAttribute("ObjectiveLabel") ~= wlabel then
						player:SetAttribute("ObjectiveLabel", wlabel)
					end
				elseif player:GetAttribute("ObjectiveLabel") ~= nil then
					player:SetAttribute("ObjectiveX", nil)
					player:SetAttribute("ObjectiveZ", nil)
					player:SetAttribute("ObjectiveLabel", nil)
				end
			end

			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				hud.hp.Text = string.format("HP %d / %d", math.max(0, math.ceil(humanoid.Health)), math.ceil(humanoid.MaxHealth))
				if humanoid.Health < humanoid.MaxHealth * 0.35 then
					hud.hp.TextColor3 = RED
				else
					hud.hp.TextColor3 = WHITE
				end
			else
				hud.hp.Text = "HP --"
			end

			-- Hunger + thirst bars: width = remaining fraction, red when nearly empty.
			local hunger = math.clamp(State.hunger[player] or 100, 0, 100)
			local thirst = math.clamp(State.thirst[player] or 100, 0, 100)
			if hud.hungerBar then
				hud.hungerBar.fill.Size = UDim2.fromScale(hunger / 100, 1)
				hud.hungerBar.fill.BackgroundColor3 = hunger <= 25 and RED
					or (hunger <= 50 and YELLOW or hud.hungerBar.baseColor)
				hud.thirstBar.fill.Size = UDim2.fromScale(thirst / 100, 1)
				hud.thirstBar.fill.BackgroundColor3 = thirst <= 25 and RED
					or (thirst <= 50 and YELLOW or hud.thirstBar.baseColor)
			end
			if hud.materials then
				local mats = State.materials and State.materials[player]
				hud.materials.Text = string.format(
					"WOOD %d  FUEL %d  METAL %d  COPPER %d  SILVER %d",
					State.wood[player] or 0,
					State.fuelCans[player] or 0,
					mats and mats.metal or 0,
					mats and mats.copper or 0,
					mats and mats.silver or 0
				)
			end
			if hud.foodSlots and State.foodSlots[player] then
				for index, slotUi in ipairs(hud.foodSlots) do
					local itemKind = State.foodSlots[player][index]
					local itemDef = type(itemKind) == "string" and FOOD_DEFS[itemKind] or nil
					local key = index == 1 and "Z" or "X"
					if itemDef then
						local isDrink = itemKind == "water" or itemKind == "soda"
						local tint = isDrink and Color3.fromRGB(126, 194, 246) or Color3.fromRGB(255, 204, 118)
						slotUi.button.Text = "[" .. key .. "] " .. itemDef.name .. " - " .. (isDrink and "DRINK" or "EAT")
						slotUi.button.TextColor3 = tint
						slotUi.button.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
						slotUi.stroke.Color = tint
						slotUi.stroke.Transparency = 0.3
					else
						slotUi.button.Text = "[" .. key .. "] EMPTY"
						slotUi.button.TextColor3 = Color3.fromRGB(150, 158, 172)
						slotUi.button.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
						slotUi.stroke.Color = Color3.fromRGB(90, 98, 112)
						slotUi.stroke.Transparency = 0.55
					end
				end
			end
			if State.refreshLobbyUi then
				State.refreshLobbyUi(player)
			end
		end
	end
end

local function formatDuration(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function updateLeaderboards()
	local entries = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local stats = getStats(player)
		local coins = stats and stats.Coins.Value or 0
		local best = State.bestSurvival[player] or 0
		local startedAt = State.survivalStart[player]
		local survived = 0
		if startedAt then
			survived = math.max(0, os.clock() - startedAt)
			best = math.max(best, survived)
			State.bestSurvival[player] = best
			State.noteSurvival(player, survived)
		end

		local survivalStat = stats and stats:FindFirstChild("Best Survival")
		if survivalStat then
			survivalStat.Value = formatDuration(best)
		end

		local bossKills = 0
		for _, count in pairs(State.bossKills[player] or {}) do
			bossKills += count
		end

		table.insert(entries, {
			player = player,
			name = player.DisplayName,
			coins = coins,
			best = best,
			survived = survived,
			bossKills = bossKills,
		})
	end

	local coinSorted = {}
	local timeSorted = {}
	local survivedSorted = {}
	local bossSorted = {}
	for _, entry in ipairs(entries) do
		table.insert(coinSorted, entry)
		table.insert(timeSorted, entry)
		table.insert(survivedSorted, entry)
		table.insert(bossSorted, entry)
	end

	table.sort(coinSorted, function(a, b)
		if a.coins == b.coins then
			return a.best > b.best
		end
		return a.coins > b.coins
	end)
	table.sort(timeSorted, function(a, b)
		if a.best == b.best then
			return a.coins > b.coins
		end
		return a.best > b.best
	end)
	table.sort(survivedSorted, function(a, b)
		if a.survived == b.survived then
			return a.coins > b.coins
		end
		return a.survived > b.survived
	end)
	table.sort(bossSorted, function(a, b)
		if a.bossKills == b.bossKills then
			return a.coins > b.coins
		end
		return a.bossKills > b.bossKills
	end)

	local coinLines = {}
	for index = 1, math.min(5, #coinSorted) do
		local entry = coinSorted[index]
		local name = entry.name
		if #name > 13 then
			name = string.sub(name, 1, 12) .. "..."
		end
		coinLines[#coinLines + 1] = string.format("%d. %s  %d", index, name, math.floor(entry.coins))
	end
	if #coinLines == 0 then
		coinLines[1] = "No players yet"
	end

	local timeLines = {}
	for index = 1, math.min(5, #timeSorted) do
		local entry = timeSorted[index]
		local name = entry.name
		if #name > 13 then
			name = string.sub(name, 1, 12) .. "..."
		end
		timeLines[#timeLines + 1] = string.format("%d. %s  %s", index, name, formatDuration(entry.best))
	end
	if #timeLines == 0 then
		timeLines[1] = "No survivors yet"
	end

	local survivedLines = {}
	for index = 1, math.min(5, #survivedSorted) do
		local entry = survivedSorted[index]
		local name = entry.name
		if #name > 13 then
			name = string.sub(name, 1, 12) .. "..."
		end
		survivedLines[#survivedLines + 1] = string.format("%d. %s  %s", index, name, formatDuration(entry.survived))
	end
	if #survivedLines == 0 then
		survivedLines[1] = "No one in town yet"
	end

	local bossLines = {}
	for index = 1, math.min(5, #bossSorted) do
		local entry = bossSorted[index]
		local name = entry.name
		if #name > 13 then
			name = string.sub(name, 1, 12) .. "..."
		end
		bossLines[#bossLines + 1] = string.format("%d. %s  %d", index, name, entry.bossKills)
	end
	if #bossLines == 0 then
		bossLines[1] = "No boss slayers yet"
	end

	local coinText = table.concat(coinLines, "\n")
	local timeText = table.concat(timeLines, "\n")
	local survivedText = table.concat(survivedLines, "\n")
	local bossText = table.concat(bossLines, "\n")
	-- v67: paint every physical board (fort + lobby) with the same live data.
	local painted = false
	for _, board in pairs(State.leaderboards or {}) do
		board.coins.Text = coinText
		board.time.Text = timeText
		board.survived.Text = survivedText
		board.boss.Text = bossText
		painted = true
	end
	if not painted and State.leaderboard then
		local board = State.leaderboard
		board.coins.Text = coinText
		board.time.Text = timeText
		board.survived.Text = survivedText
		board.boss.Text = bossText
	end
end

local function notify(player, text)
	showMessage(player, text, 1.8)
end

local function blindPlayer(player, duration)
	local hud = State.hud[player]
	if not hud or not hud.blind then
		return
	end
	hud.blindToken = (hud.blindToken or 0) + 1
	local token = hud.blindToken
	local overlay = hud.blind
	local label = hud.blindLabel
	duration = duration or 3
	overlay.BackgroundTransparency = 0.03
	label.TextTransparency = 0
	task.delay(duration, function()
		if hud.blindToken ~= token then
			return
		end
		TweenService:Create(overlay, TweenInfo.new(0.85), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(label, TweenInfo.new(0.85), { TextTransparency = 1 }):Play()
	end)
end

local function clearBlind(player)
	local hud = State.hud[player]
	if not hud or not hud.blind then
		return
	end
	hud.blindToken = (hud.blindToken or 0) + 1
	hud.blind.BackgroundTransparency = 1
	hud.blindLabel.TextTransparency = 1
end

local function tryCharge(player, cost)
	local stats = getStats(player)
	if not stats then
		return false
	end
	local now = os.clock()
	if (State.buyCooldown[player] or 0) > now then
		return false
	end
	State.buyCooldown[player] = now + 0.35
	if stats.Coins.Value < cost then
		notify(player, "NEED " .. cost .. " COINS")
		return false
	end
	stats.Coins.Value -= cost
	return true
end

----------------------------------------------------------------
-- WALL
----------------------------------------------------------------
local function refreshBarrier()
	local fraction = math.clamp(State.wallHP / State.wallMaxHP, 0, 1)
	for _, barrier in ipairs(State.barriers) do
		if State.wallAlive then
			barrier.Transparency = 0
			barrier.CanCollide = true
			barrier.CanQuery = true
			barrier.Color = WOOD:Lerp(RED, (1 - fraction) * 0.75)
		else
			barrier.Transparency = 1
			barrier.CanCollide = false
			barrier.CanQuery = false
		end
	end
end

local function damageWall(amount)
	if not State.wallAlive then
		return
	end
	State.wallHP -= amount
	if State.wallHP <= 0 then
		State.wallHP = 0
		State.wallAlive = false
		refreshBarrier()
		announce("THE WALL HAS FALLEN - REPAIR IT!")
	else
		refreshBarrier()
	end
end

----------------------------------------------------------------
-- BARBED WIRE
----------------------------------------------------------------
local function refreshWire(wire)
	local fraction = math.clamp(wire.hp / wire.maxHP, 0, 1)
	for _, part in ipairs(wire.parts) do
		part.Color = wire.colors[part]:Lerp(RED, (1 - fraction) * 0.7)
	end
end

local function refreshWireSign()
	local sign = State.wireSign
	if not sign then
		return
	end
	local alive = countAliveWires()
	if alive < #WIRE_SLOTS then
		sign.title.Text = "BARBED WIRE"
		sign.price.Text = CONFIG.wireCost .. " COINS"
		sign.blurb.Text = "Segment " .. (alive + 1) .. "/" .. #WIRE_SLOTS .. " - cuts and blocks zombies"
	elseif State.wireLevel < CONFIG.maxWireLevel then
		sign.title.Text = "REINFORCE WIRE"
		sign.price.Text = CONFIG.wireUpgradeCost .. " COINS"
		sign.blurb.Text = "Lvl " .. State.wireLevel .. " -> " .. (State.wireLevel + 1)
			.. "  (+" .. CONFIG.wireHPPerLevel .. " HP, +" .. CONFIG.wireContactDamagePerLevel .. " damage)"
	else
		sign.title.Text = "WIRE MAXED"
		sign.price.Text = "MAX LEVEL"
		sign.blurb.Text = "All segments reinforced"
	end
end

local function damageWire(wire, amount)
	if wire.dead then
		return
	end
	wire.hp -= amount
	if wire.hp <= 0 then
		wire.dead = true
		wire.model:Destroy()
		for index = #State.wires, 1, -1 do
			if State.wires[index] == wire then
				table.remove(State.wires, index)
			end
		end
		refreshWireSign()
	else
		refreshWire(wire)
	end
end

local function buildWireSegment(slotIndex, owner)
	local position = WIRE_SLOTS[slotIndex]
	local model = Instance.new("Model")
	model.Name = "BarbedWire"

	local core = newPart({
		Name = "WireCore",
		Size = Vector3.new(22, 3, 0.5),
		CFrame = CFrame.new(position.X, 1.5, position.Z),
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, model)

	local parts = {}
	local colors = {}

	local function register(part)
		table.insert(parts, part)
		colors[part] = part.Color
		return part
	end

	for _, offsetX in ipairs({ -10.5, 10.5 }) do
		register(newPart({
			Name = "WirePost",
			Size = Vector3.new(0.45, 3.8, 0.45),
			CFrame = CFrame.new(position.X + offsetX, 1.9, position.Z),
			Color = Color3.fromRGB(84, 62, 40),
			Material = Enum.Material.Wood,
			CanCollide = false,
			CanQuery = false,
		}, model))
	end

	for _, y in ipairs({ 0.9, 1.9, 2.9 }) do
		register(newPart({
			Name = "WireStrand",
			Size = Vector3.new(22, 0.1, 0.1),
			CFrame = CFrame.new(position.X, y, position.Z),
			Color = Color3.fromRGB(160, 165, 175),
			Material = Enum.Material.Metal,
			CanCollide = false,
			CanQuery = false,
		}, model))
	end

	for _, angle in ipairs({ 22, -22 }) do
		register(newPart({
			Name = "WireDiagonal",
			Size = Vector3.new(22, 0.08, 0.08),
			CFrame = CFrame.new(position.X, 1.9, position.Z) * CFrame.Angles(0, 0, math.rad(angle)),
			Color = Color3.fromRGB(140, 145, 155),
			Material = Enum.Material.Metal,
			CanCollide = false,
			CanQuery = false,
		}, model))
	end

	model.PrimaryPart = core
	model.Parent = workspace

	local wire = {
		slot = slotIndex,
		owner = owner,
		core = core,
		model = model,
		parts = parts,
		colors = colors,
		hp = wireMaxHP(),
		maxHP = wireMaxHP(),
		dead = false,
	}
	table.insert(State.wires, wire)
	refreshWireSign()
	return wire
end

local function nearestWire(position, radius)
	local best = nil
	local bestDistance = nil
	for _, wire in ipairs(State.wires) do
		if not wire.dead then
			local half = wire.core.Size * 0.5
			local clamped = Vector3.new(
				math.clamp(position.X, wire.core.Position.X - half.X, wire.core.Position.X + half.X),
				1.5,
				wire.core.Position.Z
			)
			local distance = (clamped - position).Magnitude
			if distance <= radius and (not bestDistance or distance < bestDistance) then
				best = wire
				bestDistance = distance
			end
		end
	end
	return best
end

----------------------------------------------------------------
-- ZOMBIES
----------------------------------------------------------------
local ZOMBIE_MODEL_NAMES = {
	brute = "BruteZombie",
	runner = "RunnerZombie",
	crawler = "CrawlerZombie",
	sprinter = "SprinterZombie",
	spitter = "SpitterZombie",
	bloater = "BloaterZombie",
	stalker = "StalkerZombie",
	juggernaut = "ArmoredJuggernaut",
	hivemother = "HiveMother",
	dog = "InfectedDog",
	crow = "InfectedCrow",
	boss1 = "AbominationBoss",
	boss2 = "SprintReaperBoss",
	boss3 = "MutantColossusBoss",
	doctor = "DoctorBoss",
	mech = "ZombieMechBoss",
}

local function buildZombieModel(variant)
	variant = variant or "normal"
	local model = Instance.new("Model")
	model.Name = ZOMBIE_MODEL_NAMES[variant] or "Zombie"
	local parts = {}
	local colors = {}
	local anim = {}
	local limbEntries = {}

	local function registerLimb(name, part, size, offset)
		local kind = nil
		if name:sub(1, 3) == "Leg" then
			kind = "leg"
		elseif name:sub(1, 3) == "Arm" then
			kind = "arm"
		end
		if not kind then
			return
		end
		local side = offset.X >= 0 and 1 or -1
		local phase
		if kind == "leg" then
			phase = side > 0 and math.pi or 0
			if name:sub(4, 4) == "B" then
				phase += math.pi
			end
		else
			phase = side > 0 and 0 or math.pi
		end
		local pivot = offset + Vector3.new(0, size.Y * 0.5, 0)
		local entry = {
			part = part,
			pivot = pivot,
			link = offset - pivot,
			phase = phase,
			swing = kind == "leg" and 0.55 or 0.42,
			kind = kind,
			side = side,
		}
		limbEntries[name] = entry
		table.insert(anim, entry)
	end

	-- v63: hands, shoes, claws, armour plates and held weapons are registered
	-- with their parent limb so they swing together with it instead of staying
	-- frozen at the model origin while the limb moves. They share the limb's
	-- pivot, phase and swing; the attachment keeps its own build offset and
	-- tilt (`rot`), so the pose at angle 0 is identical to the old static part.
	local function attach(limbName, part)
		local parent = limbEntries[limbName]
		if not parent or not part then
			return part
		end
		local offset = part.CFrame.Position
		table.insert(anim, {
			part = part,
			pivot = parent.pivot,
			link = offset - parent.pivot,
			phase = parent.phase,
			swing = parent.swing,
			kind = parent.kind == "arm" and "armDetail" or "legDetail",
			side = parent.side,
			rot = part.CFrame - offset,
		})
		return part
	end

	local function add(name, size, offset, color, material, opts)
		local isBodyPart = opts == nil
		opts = opts or {}
		local part = newPart({
			Name = name,
			Size = size,
			CFrame = opts.cframe or CFrame.new(offset),
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = opts.query ~= false,
			CastShadow = opts.shadow ~= false,
			Transparency = opts.transparency or 0,
			Shape = opts.shape or Enum.PartType.Block,
		}, model)
		table.insert(parts, part)
		colors[part] = color
		if isBodyPart then
			registerLimb(name, part, size, offset)
		end
		return part
	end

	local function detail(name, size, offset, color, material, opts)
		opts = opts or {}
		opts.query = false
		opts.shadow = false
		return add(name, size, offset, color, material, opts)
	end

	local function ball(name, diameter, offset, color, material, opts)
		opts = opts or {}
		opts.shape = Enum.PartType.Ball
		return detail(name, Vector3.new(diameter, diameter, diameter), offset, color, material, opts)
	end

	-- v63: round (Ball) body part for head, and an ellipsoid detail part for
	-- hair caps / hoods that hug the round skull.
	local function roundHead(size, offset, color, material)
		local part = add("Head", size, offset, color, material)
		part.Shape = Enum.PartType.Ball
		return part
	end

	local function blob(name, size, offset, color, material)
		return detail(name, size, offset, color, material, { shape = Enum.PartType.Ball })
	end

	local function eye(x, y, z, width, height, color, material)
		local part = newPart({
			Name = "Eye",
			Size = Vector3.new(width, height, 0.14),
			CFrame = CFrame.new(x, y, z),
			Color = color,
			Material = material or Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, model)
		table.insert(parts, part)
		colors[part] = color
		return part
	end

	local SKIN_MAT = Enum.Material.Sand
	local CLOTH_MAT = Enum.Material.Fabric
	local PANTS_MAT = Enum.Material.Leather
	local BONE_COLOR = Color3.fromRGB(214, 204, 176)
	local BONE_MAT = Enum.Material.Marble
	local SHELL_MAT = Enum.Material.CorrodedMetal
	local PLATE_MAT = Enum.Material.DiamondPlate

	-- Classic zombie palette: smooth materials, green skin and torn clothes only.
	local Z_SKIN = Color3.fromRGB(104, 164, 88)
	local Z_SKIN_DARK = Color3.fromRGB(84, 136, 72)
	local Z_SKIN_DARKER = Color3.fromRGB(66, 110, 58)
	local Z_SHIRT = Color3.fromRGB(98, 104, 114)
	local Z_PANTS = Color3.fromRGB(58, 60, 70)
	local Z_SHOE = Color3.fromRGB(42, 42, 48)
	local Z_EYE = Color3.fromRGB(22, 30, 22)
	local Z_MOUTH = Color3.fromRGB(38, 30, 30)
	local Z_MAT = Enum.Material.SmoothPlastic

	-- 3-legged runner is yellow; sprinter is the regular zombie size but red.
	local Y_SKIN = Color3.fromRGB(232, 200, 66)
	local Y_SKIN_DARK = Color3.fromRGB(188, 156, 48)
	local R_SKIN = Color3.fromRGB(200, 60, 52)
	local R_SKIN_DARK = Color3.fromRGB(150, 40, 38)

	-- Nightstalker palette: every part black.
	local ZB_SKIN = Color3.fromRGB(26, 26, 28)
	local ZB_SKIN_DARK = Color3.fromRGB(17, 17, 19)
	local ZB_CLOTH = Color3.fromRGB(12, 12, 14)
	local ZB_DETAIL = Color3.fromRGB(8, 8, 10)
	local ZB_EYE = Color3.fromRGB(4, 4, 6)

	-- v61 zombie detail palette + helpers: layered hair, brows, belts, collars,
	-- dried blood, exposed ribs, glowing eye glints and glowing pustules use the
	-- same built-in materials (Sand skin, Fabric cloth, Leather shoes, Marble
	-- bone) and add only a handful of cheap non-colliding detail parts.
	local Z_BLOOD = Color3.fromRGB(88, 24, 24)
	local Z_BLOOD_DARK = Color3.fromRGB(62, 18, 20)
	local Z_HAIR = Color3.fromRGB(46, 38, 32)
	local Z_BELT = Color3.fromRGB(48, 36, 28)
	local Z_BRASS = Color3.fromRGB(168, 136, 78)
	local Z_COLLAR = Color3.fromRGB(76, 82, 94)
	local Z_EYE_GLINT = Color3.fromRGB(198, 226, 130)
	local Z_BOIL = Color3.fromRGB(150, 168, 82)
	local Z_BOIL_DARK = Color3.fromRGB(118, 142, 68)

	local function tilted(name, size, offset, color, material, rx, ry, rz)
		return detail(name, size, offset, color, material, {
			cframe = CFrame.new(offset) * CFrame.Angles(rx or 0, ry or 0, rz or 0),
		})
	end

	-- v63: round-head helpers. Every humanoid zombie (classic variants, bosses
	-- and the Doctor) now has a round Ball head. Face details are placed on the
	-- front of the sphere: dx/dy are offsets from the head centre and lift
	-- pushes the part out along the surface normal, so eyes, brows, mouths and
	-- glints hug the curve of the head instead of floating off a flat face.
	-- `roll` tilts the detail in the face plane.
	local function headSurface(headPos, radius, dx, dy, lift, roll)
		local nx = dx / radius
		local ny = dy / radius
		local nz = -math.sqrt(math.max(0.06, 1 - nx * nx - ny * ny))
		local n = Vector3.new(nx, ny, nz)
		local reach = radius + (lift or 0)
		local p = Vector3.new(headPos.X + nx * reach, headPos.Y + ny * reach, headPos.Z + nz * reach)
		return CFrame.lookAt(p, p + n) * CFrame.Angles(0, 0, roll or 0)
	end

	local function faceDetail(name, headPos, radius, dx, dy, size, color, material, lift, roll)
		return detail(name, size, Vector3.new(0, 0, 0), color, material, {
			cframe = headSurface(headPos, radius, dx, dy, lift, roll),
		})
	end

	local function faceEye(headPos, radius, dx, dy, width, height, color, material, roll, lift)
		local part = newPart({
			Name = "Eye",
			Size = Vector3.new(width, height, 0.16),
			CFrame = headSurface(headPos, radius, dx, dy, lift or 0.012, roll),
			Color = color,
			Material = material or Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, model)
		table.insert(parts, part)
		colors[part] = color
		return part
	end

	local function addFaceGlints(headPos, radius, dxLeft, dxRight, dy, color)
		local glintColor = color or Z_EYE_GLINT
		faceDetail("EyeGlintL", headPos, radius, dxLeft, dy, Vector3.new(0.07, 0.055, 0.05), glintColor, Enum.Material.Neon, 0.108)
		faceDetail("EyeGlintR", headPos, radius, dxRight, dy, Vector3.new(0.07, 0.055, 0.05), glintColor, Enum.Material.Neon, 0.108)
	end

	-- Shared outfit / decay details for the two 1.8 x 1.8 x 0.9 humanoids
	-- (normal zombie and sprinter): collar, belt + brass buckle, round-skull
	-- hair cap + tuft, brows, blood smear, ribs showing through the front tear
	-- and eye glints. Head centre (0, 1.5, 0), radius 0.575.
	local function dressClassicHumanoid(skin, skinDark, glint)
		local headPos = Vector3.new(0, 1.5, 0)
		local headR = 0.575
		detail("Collar", Vector3.new(1.34, 0.18, 0.96), Vector3.new(0, 0.91, 0), Z_COLLAR, CLOTH_MAT)
		detail("Belt", Vector3.new(1.84, 0.16, 0.94), Vector3.new(0, -0.58, 0), Z_BELT, PANTS_MAT)
		detail("BeltBuckle", Vector3.new(0.24, 0.18, 0.08), Vector3.new(0, -0.58, -0.46), Z_BRASS, Enum.Material.Metal)
		ball("HairCap", 1.12, Vector3.new(0, 1.61, 0.11), Z_HAIR, CLOTH_MAT)
		ball("HairTuft", 0.38, Vector3.new(0.16, 2.14, 0.05), Z_HAIR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.25, 0.27, Vector3.new(0.32, 0.08, 0.09), skinDark, SKIN_MAT, 0.012, -0.2)
		faceDetail("BrowR", headPos, headR, 0.25, 0.27, Vector3.new(0.32, 0.08, 0.09), skinDark, SKIN_MAT, 0.012, 0.2)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.34, Vector3.new(0.48, 0.28, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		detail("BloodChest", Vector3.new(0.42, 0.34, 0.06), Vector3.new(0.36, -0.24, -0.462), Z_BLOOD, Enum.Material.SmoothPlastic)
		tilted("Rib1", Vector3.new(0.3, 0.075, 0.05), Vector3.new(-0.28, 0.4, -0.485), BONE_COLOR, BONE_MAT, 0, 0, 0.12)
		tilted("Rib2", Vector3.new(0.26, 0.075, 0.05), Vector3.new(-0.25, 0.27, -0.485), BONE_COLOR, BONE_MAT, 0, 0, -0.08)
		addFaceGlints(headPos, headR, -0.295, 0.225, 0.11, glint or Z_EYE_GLINT)
	end

	local torso
	if variant == "brute" then
		-- Four-armed brute: same smooth green zombie with torn clothes, four arms.
		local headPos = Vector3.new(0, 1.62, 0)
		local headR = 0.625
		torso = add("Torso", Vector3.new(2.2, 2.0, 1.1), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.25, 1.25, 1.25), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.6, 1.6, 0.6), Vector3.new(-1.4, 0.35, 0), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.6, 1.6, 0.6), Vector3.new(1.4, 0.35, 0), Z_SKIN, Z_MAT)
		add("ArmL2", Vector3.new(0.55, 1.3, 0.55), Vector3.new(-1.55, -0.55, 0.08), Z_SKIN_DARK, Z_MAT)
		add("ArmR2", Vector3.new(0.55, 1.3, 0.55), Vector3.new(1.55, -0.55, 0.08), Z_SKIN_DARK, Z_MAT)
		add("LegL", Vector3.new(0.85, 1.6, 0.85), Vector3.new(-0.6, -1.8, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.85, 1.6, 0.85), Vector3.new(0.6, -1.8, 0), Z_PANTS, Z_MAT)

		detail("SleeveL", Vector3.new(0.66, 0.36, 0.66), Vector3.new(-1.4, 0.86, 0), Z_SHIRT, Z_MAT)
		detail("SleeveR", Vector3.new(0.66, 0.58, 0.66), Vector3.new(1.4, 0.72, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(0.75, 0.6, 0.08), Vector3.new(-0.42, 0.26, -0.54), Z_SKIN, Z_MAT)
		detail("TearFront2", Vector3.new(0.38, 0.3, 0.08), Vector3.new(0.3, -0.18, -0.54), Z_SKIN, Z_MAT)
		detail("TearBack", Vector3.new(0.7, 0.5, 0.08), Vector3.new(0.3, 0.2, 0.54), Z_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.55, 0.36, 0.1), Vector3.new(-0.72, -1.05, -0.54), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.45, 0.28, 0.1), Vector3.new(0.55, -1.02, -0.54), Z_SHIRT, Z_MAT)
		detail("HemBack", Vector3.new(0.5, 0.3, 0.1), Vector3.new(-0.2, -1.04, 0.54), Z_SHIRT, Z_MAT)
		attach("LegL", detail("KneeRip", Vector3.new(0.42, 0.36, 0.08), Vector3.new(-0.6, -2.05, -0.43), Z_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.92, 0.34, 1.08), Vector3.new(-0.6, -2.46, -0.1), Z_SHOE, Z_MAT))
		-- v61 detailing: collar, belt, hair, brows, blood smear, ribs and eye glints
		detail("Collar", Vector3.new(1.62, 0.2, 1.18), Vector3.new(0, 1.01, 0), Z_COLLAR, CLOTH_MAT)
		detail("Belt", Vector3.new(2.24, 0.18, 1.14), Vector3.new(0, -0.72, 0), Z_BELT, PANTS_MAT)
		detail("BeltBuckle", Vector3.new(0.3, 0.22, 0.08), Vector3.new(0, -0.72, -0.57), Z_BRASS, Enum.Material.Metal)
		ball("HairCap", 1.22, Vector3.new(0, 1.74, 0.12), Z_HAIR, CLOTH_MAT)
		ball("HairTuft", 0.42, Vector3.new(0.12, 2.3, 0.04), Z_HAIR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.28, 0.28, Vector3.new(0.36, 0.09, 0.1), Z_SKIN_DARK, SKIN_MAT, 0.012, -0.2)
		faceDetail("BrowR", headPos, headR, 0.28, 0.28, Vector3.new(0.36, 0.09, 0.1), Z_SKIN_DARK, SKIN_MAT, 0.012, 0.2)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.28, Vector3.new(0.52, 0.3, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		tilted("Rib1", Vector3.new(0.42, 0.08, 0.05), Vector3.new(-0.42, 0.46, -0.59), BONE_COLOR, BONE_MAT, 0, 0, 0.1)
		tilted("Rib2", Vector3.new(0.36, 0.08, 0.05), Vector3.new(-0.42, 0.3, -0.59), BONE_COLOR, BONE_MAT, 0, 0, -0.08)
		addFaceGlints(headPos, headR, -0.33, 0.23, 0.09, Z_EYE_GLINT)

		attach("LegR", detail("ShoeR", Vector3.new(0.92, 0.34, 1.08), Vector3.new(0.6, -2.46, -0.1), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.28, 0.06, 0.2, 0.16, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.28, 0.06, 0.2, 0.16, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.26, Vector3.new(0.46, 0.11, 0.06), Z_MOUTH, Z_MAT, 0.016)
	elseif variant == "runner" then
		-- Three-legged runner: same smooth green zombie with torn clothes.
		local headPos = Vector3.new(0, 1.3, 0)
		local headR = 0.5
		torso = add("Torso", Vector3.new(1.6, 1.6, 0.8), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.0, 1.0, 1.0), headPos, Y_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.4, 1.5, 0.4), Vector3.new(-1.0, -0.1, 0), Y_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.4, 1.5, 0.4), Vector3.new(1.0, -0.1, 0), Y_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.6, 1.7, 0.6), Vector3.new(-0.55, -1.75, -0.08), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.6, 1.7, 0.6), Vector3.new(0.55, -1.75, -0.08), Z_PANTS, Z_MAT)
		add("LegBack", Vector3.new(0.6, 1.7, 0.6), Vector3.new(0, -1.75, 0.42), Z_PANTS, Z_MAT)

		detail("SleeveL", Vector3.new(0.47, 0.42, 0.47), Vector3.new(-1.0, 0.47, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(0.5, 0.45, 0.07), Vector3.new(-0.28, 0.12, -0.39), Y_SKIN, Z_MAT)
		detail("TearBack", Vector3.new(0.45, 0.4, 0.07), Vector3.new(0.25, 0.2, 0.39), Y_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.42, 0.3, 0.08), Vector3.new(-0.42, -0.92, -0.39), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.34, 0.24, 0.08), Vector3.new(0.42, -0.9, -0.39), Z_SHIRT, Z_MAT)
		detail("HemBack", Vector3.new(0.38, 0.28, 0.08), Vector3.new(0, -0.92, 0.39), Z_SHIRT, Z_MAT)
		attach("LegR", detail("KneeRipR", Vector3.new(0.34, 0.3, 0.07), Vector3.new(0.55, -2.12, -0.39), Y_SKIN, Z_MAT))
		attach("LegBack", detail("KneeRipBack", Vector3.new(0.32, 0.28, 0.07), Vector3.new(0, -2.1, 0.73), Y_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.64, 0.3, 0.84), Vector3.new(-0.55, -2.44, -0.2), Z_SHOE, Z_MAT))
		attach("LegR", detail("ShoeR", Vector3.new(0.64, 0.3, 0.84), Vector3.new(0.55, -2.44, -0.2), Z_SHOE, Z_MAT))
		-- v61 detailing for the three-legged runner
		detail("Collar", Vector3.new(1.16, 0.17, 0.88), Vector3.new(0, 0.81, 0), Z_COLLAR, CLOTH_MAT)
		detail("Belt", Vector3.new(1.64, 0.15, 0.84), Vector3.new(0, -0.52, 0), Z_BELT, PANTS_MAT)
		detail("BeltBuckle", Vector3.new(0.22, 0.17, 0.08), Vector3.new(0, -0.52, -0.42), Z_BRASS, Enum.Material.Metal)
		ball("HairCap", 0.98, Vector3.new(0, 1.4, 0.1), Z_HAIR, CLOTH_MAT)
		ball("HairTuft", 0.3, Vector3.new(0.08, 1.84, 0.03), Z_HAIR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.22, 0.19, Vector3.new(0.26, 0.07, 0.08), Y_SKIN_DARK, SKIN_MAT, 0.012, -0.2)
		faceDetail("BrowR", headPos, headR, 0.22, 0.19, Vector3.new(0.26, 0.07, 0.08), Y_SKIN_DARK, SKIN_MAT, 0.012, 0.2)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.25, Vector3.new(0.34, 0.22, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		tilted("Rib1", Vector3.new(0.28, 0.07, 0.05), Vector3.new(-0.26, 0.2, -0.435), BONE_COLOR, BONE_MAT, 0, 0, 0.1)
		addFaceGlints(headPos, headR, -0.265, 0.195, 0.13, Z_EYE_GLINT)

		attach("LegBack", detail("ShoeBack", Vector3.new(0.64, 0.3, 0.84), Vector3.new(0, -2.44, 0.32), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.23, 0.1, 0.16, 0.13, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.23, 0.1, 0.16, 0.13, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.2, Vector3.new(0.3, 0.09, 0.06), Z_MOUTH, Z_MAT, 0.016)
	elseif variant == "crawler" then
		-- Crawler: the same zombie on all fours (crawler animation, lower HP).
		local headPos = Vector3.new(0, 0.25, -1.15)
		local headR = 0.45
		torso = add("Torso", Vector3.new(1.5, 0.7, 2.0), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(0.9, 0.9, 0.9), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.4, 0.4, 1.3), Vector3.new(-0.85, 0.0, -0.75), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.4, 0.4, 1.3), Vector3.new(0.85, 0.0, -0.75), Z_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.55, 0.55, 1.0), Vector3.new(-0.5, -0.05, 0.9), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.55, 0.55, 1.0), Vector3.new(0.5, -0.05, 0.9), Z_PANTS, Z_MAT)

		detail("BackTear", Vector3.new(0.62, 0.1, 0.5), Vector3.new(-0.22, 0.34, 0.2), Z_SKIN, Z_MAT)
		detail("SideTear", Vector3.new(0.08, 0.3, 0.45), Vector3.new(-0.73, 0.05, -0.2), Z_SKIN, Z_MAT)
		detail("RagL", Vector3.new(0.5, 0.28, 0.42), Vector3.new(-0.42, -0.4, 0.62), Z_SHIRT, Z_MAT)
		detail("RagR", Vector3.new(0.36, 0.24, 0.46), Vector3.new(0.46, -0.38, 0.15), Z_SHIRT, Z_MAT)
		attach("ArmL", detail("HandL", Vector3.new(0.48, 0.2, 0.36), Vector3.new(-0.85, 0.0, -1.46), Z_SKIN_DARK, Z_MAT))
		attach("ArmR", detail("HandR", Vector3.new(0.48, 0.2, 0.36), Vector3.new(0.85, 0.0, -1.46), Z_SKIN_DARK, Z_MAT))
		attach("LegL", detail("FootL", Vector3.new(0.5, 0.26, 0.34), Vector3.new(-0.5, -0.05, 1.48), Z_SHOE, Z_MAT))
		-- v61 detailing for the all-fours crawler: bone spine ridges, collar rag,
		-- blood smear, brows, eye glints and clawed fingertips
		tilted("Spine1", Vector3.new(0.18, 0.18, 0.26), Vector3.new(0, 0.39, -0.6), BONE_COLOR, BONE_MAT, 0, 0, 0)
		tilted("Spine2", Vector3.new(0.2, 0.2, 0.3), Vector3.new(0.02, 0.41, 0.55), BONE_COLOR, BONE_MAT, 0, 0, 0)
		tilted("Spine3", Vector3.new(0.16, 0.16, 0.24), Vector3.new(0, 0.38, 0.85), BONE_COLOR, BONE_MAT, 0, 0, 0)
		tilted("CollarRag", Vector3.new(1.16, 0.16, 0.95), Vector3.new(0, 0.38, -0.78), Z_COLLAR, CLOTH_MAT, 0.08, 0, 0)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.22, Vector3.new(0.34, 0.2, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		faceDetail("BrowL", headPos, headR, -0.2, 0.22, Vector3.new(0.24, 0.07, 0.08), Z_SKIN_DARK, SKIN_MAT, 0.012, -0.2)
		faceDetail("BrowR", headPos, headR, 0.2, 0.22, Vector3.new(0.24, 0.07, 0.08), Z_SKIN_DARK, SKIN_MAT, 0.012, 0.2)
		addFaceGlints(headPos, headR, -0.245, 0.195, 0.165, Z_EYE_GLINT)
		for _, side in ipairs({ -1, 1 }) do
			for tip = 1, 2 do
				attach(side < 0 and "ArmL" or "ArmR", tilted(
					"Claw" .. (side < 0 and "L" or "R") .. tip,
					Vector3.new(0.1, 0.11, 0.34),
					Vector3.new(side * 0.85 + (tip == 1 and -0.13 or 0.13), -0.01, -1.72),
					BONE_COLOR,
					BONE_MAT,
					0,
					(tip == 1 and -0.18 or 0.18),
					0
				))
			end
		end

		attach("LegR", detail("FootR", Vector3.new(0.5, 0.26, 0.34), Vector3.new(0.5, -0.05, 1.48), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.22, 0.13, 0.16, 0.12, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.22, 0.13, 0.16, 0.12, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.17, Vector3.new(0.32, 0.09, 0.06), Z_MOUTH, Z_MAT, 0.016)
	elseif variant == "sprinter" then
		-- Sprinter: same size and build as the regular zombie, but red skin, in torn clothes.
		local headPos = Vector3.new(0, 1.5, 0)
		local headR = 0.575
		torso = add("Torso", Vector3.new(1.8, 1.8, 0.9), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.15, 1.15, 1.15), headPos, R_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.5, 1.7, 0.5), Vector3.new(-1.15, -0.15, 0), R_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.5, 1.7, 0.5), Vector3.new(1.15, -0.15, 0), R_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.7, 1.7, 0.7), Vector3.new(-0.5, -1.75, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.7, 1.7, 0.7), Vector3.new(0.5, -1.75, 0), Z_PANTS, Z_MAT)

		detail("SleeveL", Vector3.new(0.58, 0.55, 0.58), Vector3.new(-1.15, 0.5, 0), Z_SHIRT, Z_MAT)
		detail("SleeveR", Vector3.new(0.58, 0.32, 0.58), Vector3.new(1.15, 0.62, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(0.62, 0.52, 0.08), Vector3.new(-0.28, 0.3, -0.44), R_SKIN, Z_MAT)
		detail("TearFront2", Vector3.new(0.32, 0.28, 0.08), Vector3.new(0.36, -0.22, -0.44), R_SKIN, Z_MAT)
		detail("TearBack", Vector3.new(0.56, 0.46, 0.08), Vector3.new(0.22, 0.26, 0.44), R_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.46, 0.34, 0.08), Vector3.new(-0.5, -0.98, -0.44), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.38, 0.28, 0.08), Vector3.new(0.45, -0.95, -0.44), Z_SHIRT, Z_MAT)
		detail("HemBack", Vector3.new(0.42, 0.3, 0.08), Vector3.new(-0.2, -0.97, 0.44), Z_SHIRT, Z_MAT)
		attach("ArmL", detail("HandL", Vector3.new(0.54, 0.34, 0.54), Vector3.new(-1.15, -0.95, -0.04), R_SKIN_DARK, Z_MAT))
		attach("ArmR", detail("HandR", Vector3.new(0.54, 0.34, 0.54), Vector3.new(1.15, -0.95, -0.04), R_SKIN_DARK, Z_MAT))
		attach("LegL", detail("KneeRip", Vector3.new(0.36, 0.32, 0.08), Vector3.new(-0.5, -2.1, -0.36), R_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.74, 0.34, 0.92), Vector3.new(-0.5, -2.44, -0.08), Z_SHOE, Z_MAT))
		attach("LegR", detail("ShoeR", Vector3.new(0.74, 0.34, 0.92), Vector3.new(0.5, -2.44, -0.08), Z_SHOE, Z_MAT))

		-- v61 detailing: same dress-up as the normal zombie, in sprinter red
		dressClassicHumanoid(R_SKIN, R_SKIN_DARK, Z_EYE_GLINT)

		faceEye(headPos, headR, -0.26, 0.08, 0.18, 0.14, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.26, 0.08, 0.18, 0.14, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.26, Vector3.new(0.4, 0.11, 0.06), Z_MOUTH, Z_MAT, 0.016)
	elseif variant == "spitter" then
		-- Spitter: bulky normal zombie in the same smooth green + torn clothes look.
		local headPos = Vector3.new(0, 1.5, 0)
		local headR = 0.55
		torso = add("Torso", Vector3.new(2.0, 1.8, 1.2), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.1, 1.1, 1.1), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.5, 1.6, 0.5), Vector3.new(-1.2, -0.1, 0), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.5, 1.6, 0.5), Vector3.new(1.2, -0.1, 0), Z_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.7, 1.7, 0.7), Vector3.new(-0.55, -1.75, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.7, 1.7, 0.7), Vector3.new(0.55, -1.75, 0), Z_PANTS, Z_MAT)

		detail("SleeveR", Vector3.new(0.58, 0.55, 0.58), Vector3.new(1.2, 0.42, 0), Z_SHIRT, Z_MAT)
		detail("SleeveL", Vector3.new(0.58, 0.32, 0.58), Vector3.new(-1.2, 0.54, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(0.62, 0.58, 0.08), Vector3.new(-0.34, 0.28, -0.6), Z_SKIN, Z_MAT)
		detail("TearFront2", Vector3.new(0.34, 0.3, 0.08), Vector3.new(0.42, -0.24, -0.6), Z_SKIN, Z_MAT)
		detail("TearBack", Vector3.new(0.58, 0.48, 0.08), Vector3.new(0.25, 0.2, 0.6), Z_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.52, 0.36, 0.09), Vector3.new(-0.45, -1.0, -0.6), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.4, 0.28, 0.09), Vector3.new(0.42, -0.96, -0.6), Z_SHIRT, Z_MAT)
		attach("LegL", detail("KneeRip", Vector3.new(0.4, 0.34, 0.08), Vector3.new(-0.55, -2.1, -0.36), Z_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.74, 0.3, 0.9), Vector3.new(-0.55, -2.44, -0.08), Z_SHOE, Z_MAT))
		-- v61 detailing: collar, belt, hair, brows, blood smear, glowing acid
		-- drool, ribs through the tear and eye glints
		detail("Collar", Vector3.new(1.52, 0.18, 1.26), Vector3.new(0, 0.91, 0), Z_COLLAR, CLOTH_MAT)
		detail("Belt", Vector3.new(2.04, 0.16, 1.24), Vector3.new(0, -0.58, 0), Z_BELT, PANTS_MAT)
		detail("BeltBuckle", Vector3.new(0.26, 0.2, 0.08), Vector3.new(0, -0.58, -0.61), Z_BRASS, Enum.Material.Metal)
		ball("HairCap", 1.07, Vector3.new(0, 1.61, 0.11), Z_HAIR, CLOTH_MAT)
		ball("HairTuft", 0.36, Vector3.new(0.12, 2.07, 0.03), Z_HAIR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.24, 0.27, Vector3.new(0.3, 0.08, 0.09), Z_SKIN_DARK, SKIN_MAT, 0.012, -0.2)
		faceDetail("BrowR", headPos, headR, 0.24, 0.27, Vector3.new(0.3, 0.08, 0.09), Z_SKIN_DARK, SKIN_MAT, 0.012, 0.2)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.3, Vector3.new(0.44, 0.26, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		detail("AcidDrool", Vector3.new(0.1, 0.52, 0.06), Vector3.new(0.1, 1.02, -0.5), Color3.fromRGB(142, 238, 104), Enum.Material.Neon)
		tilted("Rib1", Vector3.new(0.4, 0.08, 0.05), Vector3.new(-0.34, 0.46, -0.635), BONE_COLOR, BONE_MAT, 0, 0, 0.12)
		tilted("Rib2", Vector3.new(0.34, 0.08, 0.05), Vector3.new(-0.34, 0.3, -0.635), BONE_COLOR, BONE_MAT, 0, 0, -0.08)
		addFaceGlints(headPos, headR, -0.29, 0.21, 0.11, Z_EYE_GLINT)

		attach("LegR", detail("ShoeR", Vector3.new(0.74, 0.3, 0.9), Vector3.new(0.55, -2.44, -0.08), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.25, 0.08, 0.16, 0.13, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.25, 0.08, 0.16, 0.13, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.24, Vector3.new(0.4, 0.11, 0.06), Z_MOUTH, Z_MAT, 0.016)
	elseif variant == "bloater" then
		-- Bloater: big green belly bursting out of a torn shirt.
		local headPos = Vector3.new(0, 1.6, -0.12)
		local headR = 0.45
		torso = add("Torso", Vector3.new(2.2, 2.0, 1.5), Vector3.new(0, 0, 0), Z_SKIN, Z_MAT)
		roundHead(Vector3.new(0.9, 0.9, 0.9), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.55, 1.5, 0.55), Vector3.new(-1.35, -0.2, 0), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.55, 1.5, 0.55), Vector3.new(1.35, -0.2, 0), Z_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.8, 1.4, 0.8), Vector3.new(-0.65, -2.05, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.8, 1.4, 0.8), Vector3.new(0.65, -2.05, 0), Z_PANTS, Z_MAT)

		detail("ShirtL", Vector3.new(0.55, 0.95, 1.56), Vector3.new(-0.84, 0.5, 0), Z_SHIRT, Z_MAT)
		detail("ShirtR", Vector3.new(0.55, 0.95, 1.56), Vector3.new(0.84, 0.5, 0), Z_SHIRT, Z_MAT)
		detail("ShirtBack", Vector3.new(1.3, 0.95, 0.14), Vector3.new(0, 0.5, 0.78), Z_SHIRT, Z_MAT)
		detail("Neck", Vector3.new(0.72, 0.42, 0.72), Vector3.new(0, 1.08, -0.12), Z_SKIN_DARK, Z_MAT)
		detail("SleeveL", Vector3.new(0.63, 0.42, 0.63), Vector3.new(-1.35, 0.35, 0), Z_SHIRT, Z_MAT)
		detail("SleeveR", Vector3.new(0.63, 0.42, 0.63), Vector3.new(1.35, 0.35, 0), Z_SHIRT, Z_MAT)
		detail("HemL", Vector3.new(0.48, 0.34, 0.08), Vector3.new(-0.62, -0.52, -0.78), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.4, 0.28, 0.08), Vector3.new(0.55, -0.5, -0.79), Z_SHIRT, Z_MAT)
		attach("LegL", detail("PantsTear", Vector3.new(0.42, 0.36, 0.08), Vector3.new(-0.65, -2.25, -0.42), Z_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.86, 0.3, 1.0), Vector3.new(-0.65, -2.7, -0.08), Z_SHOE, Z_MAT))
		-- v61 detailing: bulging toxic boils, dark veins, collar, hair, brows,
		-- blood smear and eye glints
		ball("Boil1", 0.52, Vector3.new(0.58, 0.82, -0.78), Z_BOIL, SKIN_MAT)
		ball("Boil2", 0.42, Vector3.new(-0.52, 0.16, -0.79), Z_BOIL, SKIN_MAT)
		ball("Boil3", 0.36, Vector3.new(0.34, -0.34, -0.79), Z_BOIL_DARK, SKIN_MAT)
		ball("Boil4", 0.3, Vector3.new(-0.3, 0.9, -0.77), Z_BOIL_DARK, SKIN_MAT)
		tilted("Vein1", Vector3.new(0.07, 0.5, 0.04), Vector3.new(0.14, 0.08, -0.772), Color3.fromRGB(72, 106, 56), Enum.Material.SmoothPlastic, 0, 0, 0.28)
		tilted("Vein2", Vector3.new(0.07, 0.42, 0.04), Vector3.new(-0.2, -0.3, -0.772), Color3.fromRGB(72, 106, 56), Enum.Material.SmoothPlastic, 0, 0, -0.34)
		tilted("Vein3", Vector3.new(0.3, 0.06, 0.04), Vector3.new(0.05, -0.6, -0.772), Color3.fromRGB(72, 106, 56), Enum.Material.SmoothPlastic, 0, 0, 0.2)
		detail("Collar", Vector3.new(1.55, 0.18, 1.44), Vector3.new(0, 0.97, -0.04), Z_COLLAR, CLOTH_MAT)
		ball("HairCap", 0.86, Vector3.new(0, 1.69, -0.02), Z_HAIR, CLOTH_MAT)
		ball("HairTuft", 0.28, Vector3.new(0.1, 2.09, -0.04), Z_HAIR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.2, 0.16, Vector3.new(0.26, 0.075, 0.08), Z_SKIN_DARK, SKIN_MAT, 0.01, -0.22)
		faceDetail("BrowR", headPos, headR, 0.2, 0.16, Vector3.new(0.26, 0.075, 0.08), Z_SKIN_DARK, SKIN_MAT, 0.01, 0.22)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.25, Vector3.new(0.34, 0.2, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		addFaceGlints(headPos, headR, -0.225, 0.175, 0.065, Color3.fromRGB(212, 226, 120))

		attach("LegR", detail("ShoeR", Vector3.new(0.86, 0.3, 1.0), Vector3.new(0.65, -2.7, -0.08), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.2, 0.04, 0.14, 0.1, Z_EYE, Z_MAT, 0, 0.01)
		faceEye(headPos, headR, 0.2, 0.04, 0.14, 0.1, Z_EYE, Z_MAT, 0, 0.01)
		faceDetail("Mouth", headPos, headR, 0, -0.2, Vector3.new(0.32, 0.09, 0.06), Z_MOUTH, Z_MAT, 0.014)
	elseif variant == "stalker" then
		-- Nightstalker: the same zombie, but every part is black.
		local headPos = Vector3.new(0, 1.5, 0)
		local headR = 0.575
		torso = add("Torso", Vector3.new(1.8, 1.8, 0.9), Vector3.new(0, 0, 0), ZB_CLOTH, Z_MAT)
		roundHead(Vector3.new(1.15, 1.15, 1.15), headPos, ZB_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.5, 1.7, 0.5), Vector3.new(-1.15, -0.15, 0), ZB_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.5, 1.7, 0.5), Vector3.new(1.15, -0.15, 0), ZB_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.7, 1.7, 0.7), Vector3.new(-0.5, -1.75, 0), ZB_CLOTH, Z_MAT)
		add("LegR", Vector3.new(0.7, 1.7, 0.7), Vector3.new(0.5, -1.75, 0), ZB_CLOTH, Z_MAT)

		detail("HemL", Vector3.new(0.45, 0.34, 0.08), Vector3.new(-0.5, -0.98, -0.44), ZB_CLOTH, Z_MAT)
		detail("HemR", Vector3.new(0.36, 0.26, 0.08), Vector3.new(0.46, -0.95, -0.44), ZB_SKIN_DARK, Z_MAT)
		attach("LegL", detail("KneeRip", Vector3.new(0.36, 0.32, 0.08), Vector3.new(-0.5, -2.1, -0.4), ZB_SKIN_DARK, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.74, 0.34, 0.92), Vector3.new(-0.5, -2.44, -0.08), ZB_DETAIL, Z_MAT))
		-- v61 detailing: dark cloth collar/belt, hair and dim red pinprick glints
		detail("Collar", Vector3.new(1.34, 0.18, 0.96), Vector3.new(0, 0.91, 0), Color3.fromRGB(20, 20, 25), CLOTH_MAT)
		detail("Belt", Vector3.new(1.84, 0.14, 0.94), Vector3.new(0, -0.58, 0), Color3.fromRGB(10, 10, 12), PANTS_MAT)
		detail("BeltBuckle", Vector3.new(0.22, 0.16, 0.08), Vector3.new(0, -0.58, -0.46), Color3.fromRGB(64, 64, 70), Enum.Material.Metal)
		ball("HairCap", 1.14, Vector3.new(0, 1.61, 0.11), Color3.fromRGB(10, 10, 13), CLOTH_MAT)
		ball("HairTuft", 0.36, Vector3.new(0.13, 2.13, 0.04), Color3.fromRGB(8, 8, 10), CLOTH_MAT)
		tilted("Rib1", Vector3.new(0.3, 0.075, 0.05), Vector3.new(-0.28, 0.4, -0.462), Color3.fromRGB(52, 52, 58), Enum.Material.Slate, 0, 0, 0.12)
		tilted("Rib2", Vector3.new(0.26, 0.075, 0.05), Vector3.new(-0.25, 0.27, -0.462), Color3.fromRGB(52, 52, 58), Enum.Material.Slate, 0, 0, -0.08)
		addFaceGlints(headPos, headR, -0.295, 0.225, 0.11, Color3.fromRGB(120, 28, 24))

		attach("LegR", detail("ShoeR", Vector3.new(0.74, 0.34, 0.92), Vector3.new(0.5, -2.44, -0.08), ZB_DETAIL, Z_MAT))

		faceEye(headPos, headR, -0.26, 0.08, 0.18, 0.14, ZB_EYE, Z_MAT)
		faceEye(headPos, headR, 0.26, 0.08, 0.18, 0.14, ZB_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.26, Vector3.new(0.38, 0.1, 0.06), ZB_DETAIL, Z_MAT, 0.016)
	elseif variant == "juggernaut" then
		-- Tank: huge green zombie in torn clothes, no armor.
		local headPos = Vector3.new(0, 1.95, 0)
		local headR = 0.675
		torso = add("Torso", Vector3.new(2.6, 2.3, 1.4), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.35, 1.35, 1.35), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.8, 1.9, 0.8), Vector3.new(-1.75, 0.25, 0), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.8, 1.9, 0.8), Vector3.new(1.75, 0.25, 0), Z_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.95, 1.8, 0.95), Vector3.new(-0.7, -2.0, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.95, 1.8, 0.95), Vector3.new(0.7, -2.0, 0), Z_PANTS, Z_MAT)

		detail("Neck", Vector3.new(1.0, 0.5, 1.0), Vector3.new(0, 1.18, 0), Z_SKIN_DARK, Z_MAT)
		detail("SleeveL", Vector3.new(0.87, 0.42, 0.87), Vector3.new(-1.75, 0.9, 0), Z_SHIRT, Z_MAT)
		detail("SleeveR", Vector3.new(0.87, 0.7, 0.87), Vector3.new(1.75, 0.76, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(1.25, 0.95, 0.09), Vector3.new(-0.4, 0.38, -0.69), Z_SKIN, Z_MAT)
		detail("TearFront2", Vector3.new(0.62, 0.5, 0.09), Vector3.new(0.56, -0.25, -0.69), Z_SKIN, Z_MAT)
		detail("TearBack", Vector3.new(1.1, 0.85, 0.09), Vector3.new(0.3, 0.3, 0.69), Z_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.66, 0.42, 0.1), Vector3.new(-0.78, -1.2, -0.69), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.55, 0.34, 0.1), Vector3.new(0.68, -1.17, -0.69), Z_SHIRT, Z_MAT)
		detail("HemBack", Vector3.new(0.6, 0.36, 0.1), Vector3.new(-0.3, -1.18, 0.69), Z_SHIRT, Z_MAT)
		attach("LegL", detail("KneeRip", Vector3.new(0.5, 0.42, 0.09), Vector3.new(-0.7, -2.3, -0.49), Z_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(1.08, 0.42, 1.25), Vector3.new(-0.7, -2.69, -0.12), Z_SHOE, Z_MAT))
		-- v61 detailing: collar, heavy belt, hair, brows, blood smear, three ribs,
		-- bony knuckle plates and eye glints
		detail("Collar", Vector3.new(1.92, 0.22, 1.46), Vector3.new(0, 1.17, 0), Z_COLLAR, CLOTH_MAT)
		detail("Belt", Vector3.new(2.66, 0.2, 1.46), Vector3.new(0, -0.86, 0), Z_BELT, PANTS_MAT)
		detail("BeltBuckle", Vector3.new(0.36, 0.28, 0.1), Vector3.new(0, -0.86, -0.72), Z_BRASS, Enum.Material.Metal)
		ball("HairCap", 1.32, Vector3.new(0, 2.07, 0.12), Z_HAIR, CLOTH_MAT)
		ball("HairTuft", 0.44, Vector3.new(0.14, 2.71, 0.04), Z_HAIR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.32, 0.29, Vector3.new(0.38, 0.1, 0.1), Z_SKIN_DARK, SKIN_MAT, 0.014, -0.22)
		faceDetail("BrowR", headPos, headR, 0.32, 0.29, Vector3.new(0.38, 0.1, 0.1), Z_SKIN_DARK, SKIN_MAT, 0.014, 0.22)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.25, Vector3.new(0.58, 0.32, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		tilted("Rib1", Vector3.new(0.56, 0.1, 0.05), Vector3.new(-0.38, 0.6, -0.732), BONE_COLOR, BONE_MAT, 0, 0, 0.1)
		tilted("Rib2", Vector3.new(0.48, 0.1, 0.05), Vector3.new(-0.38, 0.42, -0.732), BONE_COLOR, BONE_MAT, 0, 0, -0.08)
		tilted("Rib3", Vector3.new(0.4, 0.1, 0.05), Vector3.new(-0.34, 0.24, -0.732), BONE_COLOR, BONE_MAT, 0, 0, 0.07)
		attach("ArmL", detail("KnuckleL", Vector3.new(0.62, 0.3, 0.52), Vector3.new(-1.75, -0.72, -0.1), BONE_COLOR, BONE_MAT))
		attach("ArmR", detail("KnuckleR", Vector3.new(0.62, 0.3, 0.52), Vector3.new(1.75, -0.72, -0.1), BONE_COLOR, BONE_MAT))
		addFaceGlints(headPos, headR, -0.37, 0.25, 0.13, Color3.fromRGB(206, 232, 126))

		attach("LegR", detail("ShoeR", Vector3.new(1.08, 0.42, 1.25), Vector3.new(0.7, -2.69, -0.12), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.31, 0.1, 0.22, 0.17, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.31, 0.1, 0.22, 0.17, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.23, Vector3.new(0.5, 0.13, 0.06), Z_MOUTH, Z_MAT, 0.018)
	elseif variant == "hivemother" then
		-- Hive Mother: big green zombie in torn clothes; brood sacs are dark green lumps.
		local headPos = Vector3.new(0, 1.62, -0.22)
		local headR = 0.55
		torso = add("Torso", Vector3.new(2.4, 2.0, 1.8), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.1, 1.1, 1.1), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.55, 1.8, 0.55), Vector3.new(-1.5, 0.0, 0), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.55, 1.8, 0.55), Vector3.new(1.5, 0.0, 0), Z_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.85, 1.5, 0.85), Vector3.new(-0.72, -2.05, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.85, 1.5, 0.85), Vector3.new(0.72, -2.05, 0), Z_PANTS, Z_MAT)

		ball("SacMain", 1.7, Vector3.new(0, 0.25, 1.0), Z_SKIN_DARK, Z_MAT)
		ball("SacTop", 0.8, Vector3.new(-0.78, 0.9, 0.78), Z_SKIN_DARKER, Z_MAT)
		ball("SacL", 0.78, Vector3.new(-1.2, 0.0, 0.55), Z_SKIN_DARKER, Z_MAT)
		ball("SacR", 0.72, Vector3.new(1.25, 0.1, 0.55), Z_SKIN_DARK, Z_MAT)
		ball("SacLow", 0.7, Vector3.new(0.55, -0.7, 0.85), Z_SKIN_DARKER, Z_MAT)
		detail("Neck", Vector3.new(0.82, 0.42, 0.82), Vector3.new(0, 1.04, -0.2), Z_SKIN_DARK, Z_MAT)
		detail("SleeveL", Vector3.new(0.63, 0.48, 0.63), Vector3.new(-1.5, 0.52, 0), Z_SHIRT, Z_MAT)
		detail("SleeveR", Vector3.new(0.63, 0.48, 0.63), Vector3.new(1.5, 0.52, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(0.7, 0.6, 0.08), Vector3.new(-0.35, 0.3, -0.89), Z_SKIN, Z_MAT)
		detail("TearFront2", Vector3.new(0.4, 0.32, 0.08), Vector3.new(0.42, -0.25, -0.89), Z_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.55, 0.36, 0.09), Vector3.new(-0.55, -1.0, -0.89), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.44, 0.28, 0.09), Vector3.new(0.5, -0.96, -0.89), Z_SHIRT, Z_MAT)
		attach("LegL", detail("ShoeL", Vector3.new(0.92, 0.36, 1.08), Vector3.new(-0.72, -2.62, -0.1), Z_SHOE, Z_MAT))
		-- v61 detailing: glowing brood pustules, collar, brows, blood smear,
		-- glowing drool, ribs through the tear and eye glints
		ball("BroodGlow1", 0.5, Vector3.new(0.35, 0.85, 1.58), Color3.fromRGB(150, 226, 104), Enum.Material.Neon, { transparency = 0.3 })
		ball("BroodGlow2", 0.4, Vector3.new(-0.62, -0.35, 1.56), Color3.fromRGB(134, 214, 96), Enum.Material.Neon, { transparency = 0.35 })
		ball("BroodGlow3", 0.34, Vector3.new(1.24, 0.42, 0.78), Color3.fromRGB(158, 232, 112), Enum.Material.Neon, { transparency = 0.38 })
		detail("Collar", Vector3.new(1.8, 0.2, 1.86), Vector3.new(0, 1.02, -0.02), Z_COLLAR, CLOTH_MAT)
		faceDetail("BrowL", headPos, headR, -0.25, 0.26, Vector3.new(0.28, 0.08, 0.09), Z_SKIN_DARK, SKIN_MAT, 0.012, -0.24)
		faceDetail("BrowR", headPos, headR, 0.25, 0.26, Vector3.new(0.28, 0.08, 0.09), Z_SKIN_DARK, SKIN_MAT, 0.012, 0.24)
		faceDetail("BloodMouth", headPos, headR, 0.02, -0.16, Vector3.new(0.48, 0.26, 0.05), Z_BLOOD_DARK, Enum.Material.SmoothPlastic, 0.002)
		detail("BroodDrool", Vector3.new(0.12, 0.5, 0.06), Vector3.new(-0.12, 1.2, -0.72), Color3.fromRGB(142, 234, 110), Enum.Material.Neon)
		tilted("Rib1", Vector3.new(0.46, 0.09, 0.05), Vector3.new(-0.35, 0.52, -0.928), BONE_COLOR, BONE_MAT, 0, 0, 0.1)
		tilted("Rib2", Vector3.new(0.4, 0.09, 0.05), Vector3.new(-0.35, 0.34, -0.928), BONE_COLOR, BONE_MAT, 0, 0, -0.08)
		addFaceGlints(headPos, headR, -0.3, 0.24, 0.15, Color3.fromRGB(206, 234, 124))

		attach("LegR", detail("ShoeR", Vector3.new(0.92, 0.36, 1.08), Vector3.new(0.72, -2.62, -0.1), Z_SHOE, Z_MAT))

		faceEye(headPos, headR, -0.27, 0.12, 0.16, 0.13, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.27, 0.12, 0.16, 0.13, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.2, Vector3.new(0.42, 0.11, 0.06), Z_MOUTH, Z_MAT, 0.016)
	elseif variant == "boss1" then
		local skin = Color3.fromRGB(128, 42, 46)
		local skinDark = Color3.fromRGB(96, 28, 32)
		local armor = Color3.fromRGB(46, 40, 44)

		local headPos = Vector3.new(0, 3.4, 0)
		local headR = 1.3
		torso = add("Torso", Vector3.new(4.6, 4.2, 2.4), Vector3.new(0, 0, 0), skin, Enum.Material.Sand)
		roundHead(Vector3.new(2.6, 2.6, 2.6), headPos, skin, Enum.Material.Sand)
		add("ArmL", Vector3.new(1.5, 3.8, 1.5), Vector3.new(-3.05, 0.1, 0), skin, Enum.Material.Sand)
		add("ArmR", Vector3.new(1.5, 3.8, 1.5), Vector3.new(3.05, 0.1, 0), skin, Enum.Material.Sand)
		add("ArmL2", Vector3.new(1.3, 3.0, 1.3), Vector3.new(-3.35, -2.4, 0.1), skinDark, Enum.Material.Sand)
		add("ArmR2", Vector3.new(1.3, 3.0, 1.3), Vector3.new(3.35, -2.4, 0.1), skinDark, Enum.Material.Sand)
		add("LegL", Vector3.new(1.9, 3.6, 1.9), Vector3.new(-1.25, -3.9, 0), skinDark, Enum.Material.Sand)
		add("LegR", Vector3.new(1.9, 3.6, 1.9), Vector3.new(1.25, -3.9, 0), skinDark, Enum.Material.Sand)

		detail("ChestPlate", Vector3.new(3.6, 2.4, 0.5), Vector3.new(0, 0.45, -1.34), armor, PLATE_MAT)
		detail("Crack1", Vector3.new(1.5, 0.3, 0.14), Vector3.new(-0.2, 0.85, -1.63), Color3.fromRGB(255, 140, 60), Enum.Material.Neon)
		detail("Crack2", Vector3.new(0.9, 0.26, 0.14), Vector3.new(0.5, 0.4, -1.63), Color3.fromRGB(255, 140, 60), Enum.Material.Neon)
		detail("Crack3", Vector3.new(0.7, 0.24, 0.14), Vector3.new(-0.75, 0.1, -1.63), Color3.fromRGB(255, 140, 60), Enum.Material.Neon)
		detail("ShoulderL", Vector3.new(1.9, 1.0, 2.0), Vector3.new(-3.05, 1.95, 0), armor, SHELL_MAT)
		detail("ShoulderR", Vector3.new(1.9, 1.0, 2.0), Vector3.new(3.05, 1.95, 0), armor, SHELL_MAT)
		detail("SpikeL1", Vector3.new(0.45, 1.1, 0.45), Vector3.new(-3.5, 2.9, 0), BONE_COLOR, BONE_MAT)
		detail("SpikeL2", Vector3.new(0.4, 0.95, 0.4), Vector3.new(-2.7, 2.9, 0.3), BONE_COLOR, BONE_MAT)
		detail("SpikeR1", Vector3.new(0.45, 1.1, 0.45), Vector3.new(3.5, 2.9, 0), BONE_COLOR, BONE_MAT)
		detail("SpikeR2", Vector3.new(0.4, 0.95, 0.4), Vector3.new(2.7, 2.9, 0.3), BONE_COLOR, BONE_MAT)
		tilted("HornL", Vector3.new(0.44, 1.0, 0.44), Vector3.new(-0.82, 4.72, -0.1), BONE_COLOR, BONE_MAT, 0, 0, 0.3)
		tilted("HornR", Vector3.new(0.44, 1.0, 0.44), Vector3.new(0.82, 4.72, -0.1), BONE_COLOR, BONE_MAT, 0, 0, -0.3)
		detail("Belt", Vector3.new(4.74, 0.55, 2.54), Vector3.new(0, -1.55, 0), Color3.fromRGB(40, 30, 24), PANTS_MAT)
		detail("Buckle", Vector3.new(1.0, 0.8, 0.24), Vector3.new(0, -1.55, -1.3), Color3.fromRGB(200, 166, 86), Enum.Material.Metal)
		detail("Loincloth", Vector3.new(1.6, 1.25, 0.3), Vector3.new(0, -2.6, -1.15), Color3.fromRGB(66, 34, 34), CLOTH_MAT)
		detail("Jaw", Vector3.new(1.9, 0.6, 0.6), Vector3.new(0, 2.86, -0.92), skinDark, Enum.Material.Sand)
		detail("Mouth", Vector3.new(1.7, 0.42, 0.2), Vector3.new(0, 2.94, -1.29), Color3.fromRGB(44, 16, 16), Enum.Material.Slate)
		detail("ToothL", Vector3.new(0.34, 0.4, 0.18), Vector3.new(-0.5, 3.06, -1.44), BONE_COLOR, BONE_MAT)
		detail("ToothC", Vector3.new(0.34, 0.4, 0.18), Vector3.new(0, 3.02, -1.46), BONE_COLOR, BONE_MAT)
		detail("ToothR", Vector3.new(0.34, 0.4, 0.18), Vector3.new(0.5, 3.06, -1.44), BONE_COLOR, BONE_MAT)
		tilted("TuskL", Vector3.new(0.38, 1.05, 0.38), Vector3.new(-0.98, 3.02, -0.86), BONE_COLOR, BONE_MAT, 0, 0, 0.14)
		tilted("TuskR", Vector3.new(0.38, 1.05, 0.38), Vector3.new(0.98, 3.02, -0.86), BONE_COLOR, BONE_MAT, 0, 0, -0.14)
		faceDetail("Scar", headPos, headR, 0.68, 0.4, Vector3.new(0.15, 1.05, 0.08), Color3.fromRGB(72, 18, 22), Enum.Material.Slate, 0.008, 0.15)
		attach("ArmL", detail("HandL", Vector3.new(1.6, 0.8, 1.6), Vector3.new(-3.05, -1.8, 0), skinDark, Enum.Material.Sand))
		attach("ArmR", detail("HandR", Vector3.new(1.6, 0.8, 1.6), Vector3.new(3.05, -1.8, 0), skinDark, Enum.Material.Sand))
		attach("ArmL2", detail("HandL2", Vector3.new(1.4, 0.75, 1.4), Vector3.new(-3.35, -4.0, 0.1), skinDark, Enum.Material.Sand))
		attach("ArmR2", detail("HandR2", Vector3.new(1.4, 0.75, 1.4), Vector3.new(3.35, -4.0, 0.1), skinDark, Enum.Material.Sand))
		attach("LegL", detail("FootL", Vector3.new(2.0, 0.7, 3.0), Vector3.new(-1.25, -5.55, -0.5), Color3.fromRGB(60, 30, 28), PANTS_MAT))
		attach("LegR", detail("FootR", Vector3.new(2.0, 0.7, 3.0), Vector3.new(1.25, -5.55, -0.5), Color3.fromRGB(60, 30, 28), PANTS_MAT))

		local eyeColor = Color3.fromRGB(255, 230, 60)
		faceEye(headPos, headR, -0.58, 0.12, 0.5, 0.28, eyeColor)
		faceEye(headPos, headR, 0.58, 0.12, 0.5, 0.28, eyeColor)
	elseif variant == "boss2" then
		local skin = Color3.fromRGB(64, 128, 68)
		local skinDark = Color3.fromRGB(46, 100, 52)
		local cloth = Color3.fromRGB(28, 32, 34)
		local glow = Color3.fromRGB(170, 255, 90)

		local headPos = Vector3.new(0, 2.9, 0)
		local headR = 1.0
		torso = add("Torso", Vector3.new(3.0, 3.6, 1.6), Vector3.new(0, 0, 0), cloth, CLOTH_MAT)
		roundHead(Vector3.new(2.0, 2.0, 2.0), headPos, skin, SKIN_MAT)
		add("ArmL", Vector3.new(0.95, 3.6, 0.95), Vector3.new(-2.0, 0, 0), skin, SKIN_MAT)
		add("ArmR", Vector3.new(0.95, 3.6, 0.95), Vector3.new(2.0, 0, 0), skin, SKIN_MAT)
		add("LegL", Vector3.new(1.25, 4.2, 1.25), Vector3.new(-0.95, -4.0, -0.1), skinDark, SKIN_MAT)
		add("LegR", Vector3.new(1.25, 4.2, 1.25), Vector3.new(0.95, -4.0, -0.1), skinDark, SKIN_MAT)

		detail("Mantle", Vector3.new(2.8, 3.2, 0.3), Vector3.new(0, 0.4, 1.0), cloth, CLOTH_MAT)
		detail("MantleL", Vector3.new(0.6, 1.7, 0.22), Vector3.new(-1.05, -1.7, 1.02), cloth, CLOTH_MAT)
		detail("MantleR", Vector3.new(0.54, 1.4, 0.22), Vector3.new(1.0, -1.55, 1.02), cloth, CLOTH_MAT)
		detail("ChestPlate", Vector3.new(2.1, 1.7, 0.3), Vector3.new(0, 0.4, -0.9), Color3.fromRGB(72, 76, 84), PLATE_MAT)
		detail("VeinL", Vector3.new(0.16, 2.0, 0.1), Vector3.new(-0.55, 0.35, -1.07), glow, Enum.Material.Neon)
		detail("VeinR", Vector3.new(0.16, 1.6, 0.1), Vector3.new(0.55, 0.2, -1.07), glow, Enum.Material.Neon)
		detail("VeinMid", Vector3.new(0.5, 0.14, 0.1), Vector3.new(0, 0.85, -1.07), glow, Enum.Material.Neon)
		detail("BackSpike1", Vector3.new(0.42, 1.3, 0.42), Vector3.new(0, 1.5, 1.15), BONE_COLOR, BONE_MAT)
		detail("BackSpike2", Vector3.new(0.36, 1.0, 0.36), Vector3.new(0, 0.3, 1.18), BONE_COLOR, BONE_MAT)
		detail("BackSpike3", Vector3.new(0.3, 0.8, 0.3), Vector3.new(0, -0.8, 1.15), BONE_COLOR, BONE_MAT)
		detail("ShoulderL", Vector3.new(1.3, 0.7, 1.6), Vector3.new(-2.0, 1.85, 0), Color3.fromRGB(72, 76, 84), SHELL_MAT)
		detail("ShoulderR", Vector3.new(1.3, 0.7, 1.6), Vector3.new(2.0, 1.85, 0), Color3.fromRGB(72, 76, 84), SHELL_MAT)
		detail("Belt", Vector3.new(3.14, 0.55, 1.74), Vector3.new(0, -1.55, 0), Color3.fromRGB(44, 34, 26), PANTS_MAT)
		detail("Buckle", Vector3.new(0.85, 0.7, 0.2), Vector3.new(0, -1.55, -0.92), Color3.fromRGB(200, 166, 86), Enum.Material.Metal)
		attach("ArmL", detail("ClawL1", Vector3.new(0.3, 1.7, 0.36), Vector3.new(-2.3, -2.35, -0.25), BONE_COLOR, BONE_MAT))
		attach("ArmL", detail("ClawL2", Vector3.new(0.3, 1.9, 0.36), Vector3.new(-2.0, -2.45, -0.3), BONE_COLOR, BONE_MAT))
		attach("ArmL", detail("ClawL3", Vector3.new(0.3, 1.7, 0.36), Vector3.new(-1.7, -2.35, -0.25), BONE_COLOR, BONE_MAT))
		attach("ArmR", detail("ClawR1", Vector3.new(0.3, 1.7, 0.36), Vector3.new(1.7, -2.35, -0.25), BONE_COLOR, BONE_MAT))
		attach("ArmR", detail("ClawR2", Vector3.new(0.3, 1.9, 0.36), Vector3.new(2.0, -2.45, -0.3), BONE_COLOR, BONE_MAT))
		attach("ArmR", detail("ClawR3", Vector3.new(0.3, 1.7, 0.36), Vector3.new(2.3, -2.35, -0.25), BONE_COLOR, BONE_MAT))
		detail("Jaw", Vector3.new(1.45, 0.5, 0.55), Vector3.new(0, 2.5, -0.72), skinDark, SKIN_MAT)
		detail("Mouth", Vector3.new(1.1, 0.34, 0.16), Vector3.new(0, 2.54, -1.06), Color3.fromRGB(26, 44, 26), Enum.Material.Slate)
		detail("ToothL", Vector3.new(0.26, 0.28, 0.14), Vector3.new(-0.36, 2.62, -1.16), BONE_COLOR, BONE_MAT)
		detail("ToothR", Vector3.new(0.26, 0.28, 0.14), Vector3.new(0.36, 2.62, -1.16), BONE_COLOR, BONE_MAT)
		blob("Hood", Vector3.new(2.12, 2.0, 2.05), Vector3.new(0, 3.14, 0.2), cloth, CLOTH_MAT)
		blob("HoodPeak", Vector3.new(0.86, 0.72, 0.9), Vector3.new(0, 4.02, 0.5), cloth, CLOTH_MAT)
		attach("LegL", detail("FootL", Vector3.new(1.35, 0.56, 2.0), Vector3.new(-0.95, -5.82, -0.45), Color3.fromRGB(28, 30, 32), PANTS_MAT))
		attach("LegR", detail("FootR", Vector3.new(1.35, 0.56, 2.0), Vector3.new(0.95, -5.82, -0.45), Color3.fromRGB(28, 30, 32), PANTS_MAT))

		local eyeColor = Color3.fromRGB(180, 255, 90)
		faceEye(headPos, headR, -0.42, 0.1, 0.46, 0.28, eyeColor)
		faceEye(headPos, headR, 0.42, 0.1, 0.46, 0.28, eyeColor)
	elseif variant == "boss3" then
		local skin = Color3.fromRGB(96, 52, 128)
		local skinDark = Color3.fromRGB(68, 34, 96)
		local armor = Color3.fromRGB(42, 38, 54)
		local glow = Color3.fromRGB(255, 70, 190)

		local headPos = Vector3.new(0, 3.8, 0)
		local headR = 1.5
		torso = add("Torso", Vector3.new(5.0, 4.6, 2.6), Vector3.new(0, 0, 0), skin, Enum.Material.Slate)
		roundHead(Vector3.new(3.0, 3.0, 3.0), headPos, skin, Enum.Material.Slate)
		-- 3 arms
		add("ArmL", Vector3.new(1.5, 4.2, 1.5), Vector3.new(-3.3, 0.2, 0), skinDark, Enum.Material.Slate)
		add("ArmR", Vector3.new(1.5, 4.2, 1.5), Vector3.new(3.3, 0.2, 0), skinDark, Enum.Material.Slate)
		add("ArmMid", Vector3.new(1.4, 2.7, 1.4), Vector3.new(0, -0.85, -1.8), skinDark, Enum.Material.Slate)
		-- 4 legs
		add("LegFL", Vector3.new(1.5, 4.2, 1.5), Vector3.new(-1.35, -4.0, -1.05), skinDark, Enum.Material.Slate)
		add("LegFR", Vector3.new(1.5, 4.2, 1.5), Vector3.new(1.35, -4.0, -1.05), skinDark, Enum.Material.Slate)
		add("LegBL", Vector3.new(1.5, 4.2, 1.5), Vector3.new(-1.35, -4.0, 1.05), skinDark, Enum.Material.Slate)
		add("LegBR", Vector3.new(1.5, 4.2, 1.5), Vector3.new(1.35, -4.0, 1.05), skinDark, Enum.Material.Slate)

		detail("ChestPlate", Vector3.new(3.5, 2.7, 0.45), Vector3.new(0, 0.65, -1.44), armor, PLATE_MAT)
		detail("Core", Vector3.new(1.05, 1.05, 0.34), Vector3.new(0, 1.35, -1.75), glow, Enum.Material.Neon)
		detail("CoreRimTop", Vector3.new(1.5, 0.22, 0.3), Vector3.new(0, 2.0, -1.7), Color3.fromRGB(170, 160, 190), Enum.Material.Metal)
		detail("CoreRimBottom", Vector3.new(1.5, 0.22, 0.3), Vector3.new(0, 0.7, -1.7), Color3.fromRGB(170, 160, 190), Enum.Material.Metal)
		detail("CoreRimL", Vector3.new(0.22, 1.5, 0.3), Vector3.new(-0.64, 1.35, -1.7), Color3.fromRGB(170, 160, 190), Enum.Material.Metal)
		detail("CoreRimR", Vector3.new(0.22, 1.5, 0.3), Vector3.new(0.64, 1.35, -1.7), Color3.fromRGB(170, 160, 190), Enum.Material.Metal)
		detail("VeinL", Vector3.new(0.2, 1.6, 0.12), Vector3.new(-1.35, 0.9, -1.68), glow, Enum.Material.Neon)
		detail("VeinR", Vector3.new(0.2, 1.2, 0.12), Vector3.new(1.35, 0.9, -1.68), glow, Enum.Material.Neon)
		detail("Belt", Vector3.new(5.14, 0.6, 2.74), Vector3.new(0, -1.9, 0), Color3.fromRGB(34, 28, 36), PANTS_MAT)
		detail("Loincloth", Vector3.new(1.6, 1.2, 0.3), Vector3.new(0, -3.25, -1.35), Color3.fromRGB(52, 28, 66), CLOTH_MAT)
		detail("ShoulderL", Vector3.new(2.2, 1.1, 2.0), Vector3.new(-3.3, 2.35, 0), armor, SHELL_MAT)
		detail("ShoulderR", Vector3.new(2.2, 1.1, 2.0), Vector3.new(3.3, 2.35, 0), armor, SHELL_MAT)
		detail("SpikeL1", Vector3.new(0.5, 1.3, 0.5), Vector3.new(-3.9, 3.35, 0), BONE_COLOR, BONE_MAT)
		detail("SpikeL2", Vector3.new(0.44, 1.1, 0.44), Vector3.new(-3.1, 3.35, 0.3), BONE_COLOR, BONE_MAT)
		detail("SpikeR1", Vector3.new(0.5, 1.3, 0.5), Vector3.new(3.9, 3.35, 0), BONE_COLOR, BONE_MAT)
		detail("SpikeR2", Vector3.new(0.44, 1.1, 0.44), Vector3.new(3.1, 3.35, 0.3), BONE_COLOR, BONE_MAT)
		detail("ArmPlateL", Vector3.new(1.8, 1.4, 1.8), Vector3.new(-3.3, 1.45, 0), armor, SHELL_MAT)
		detail("ArmPlateR", Vector3.new(1.8, 1.4, 1.8), Vector3.new(3.3, 1.45, 0), armor, SHELL_MAT)
		attach("ArmMid", detail("MidClaw", Vector3.new(1.0, 0.9, 1.0), Vector3.new(0, -2.5, -2.0), BONE_COLOR, BONE_MAT))
		attach("ArmL", detail("HandL", Vector3.new(1.65, 0.8, 1.65), Vector3.new(-3.3, -2.2, 0), skinDark, Enum.Material.Slate))
		attach("ArmR", detail("HandR", Vector3.new(1.65, 0.8, 1.65), Vector3.new(3.3, -2.2, 0), skinDark, Enum.Material.Slate))
		attach("LegFL", detail("ShinFL", Vector3.new(1.7, 1.4, 0.4), Vector3.new(-1.35, -3.3, -1.95), armor, SHELL_MAT))
		attach("LegFR", detail("ShinFR", Vector3.new(1.7, 1.4, 0.4), Vector3.new(1.35, -3.3, -1.95), armor, SHELL_MAT))
		tilted("HornL", Vector3.new(0.55, 0.9, 0.55), Vector3.new(-0.92, 5.25, -0.1), BONE_COLOR, BONE_MAT, 0, 0, 0.28)
		tilted("HornR", Vector3.new(0.55, 0.9, 0.55), Vector3.new(0.92, 5.25, -0.1), BONE_COLOR, BONE_MAT, 0, 0, -0.28)
		detail("Jaw", Vector3.new(2.0, 0.62, 0.7), Vector3.new(0, 2.98, -0.98), skinDark, Enum.Material.Slate)
		detail("Mouth", Vector3.new(1.6, 0.4, 0.2), Vector3.new(0, 3.06, -1.4), glow, Enum.Material.Neon)
		detail("ToothL", Vector3.new(0.34, 0.38, 0.16), Vector3.new(-0.5, 2.9, -1.46), BONE_COLOR, BONE_MAT)
		detail("ToothC", Vector3.new(0.34, 0.38, 0.16), Vector3.new(0, 2.88, -1.48), BONE_COLOR, BONE_MAT)
		detail("ToothR", Vector3.new(0.34, 0.38, 0.16), Vector3.new(0.5, 2.9, -1.46), BONE_COLOR, BONE_MAT)
		attach("LegFL", detail("FootFL", Vector3.new(1.6, 0.5, 2.2), Vector3.new(-1.35, -6.0, -1.45), Color3.fromRGB(28, 24, 34), PANTS_MAT))
		attach("LegFR", detail("FootFR", Vector3.new(1.6, 0.5, 2.2), Vector3.new(1.35, -6.0, -1.45), Color3.fromRGB(28, 24, 34), PANTS_MAT))
		attach("LegBL", detail("FootBL", Vector3.new(1.6, 0.5, 2.2), Vector3.new(-1.35, -6.0, 1.25), Color3.fromRGB(28, 24, 34), PANTS_MAT))
		attach("LegBR", detail("FootBR", Vector3.new(1.6, 0.5, 2.2), Vector3.new(1.35, -6.0, 1.25), Color3.fromRGB(28, 24, 34), PANTS_MAT))

		local eyeColor = Color3.fromRGB(255, 70, 190)
		faceEye(headPos, headR, -0.72, 0.15, 0.52, 0.34, eyeColor)
		faceEye(headPos, headR, 0, 0.2, 0.5, 0.34, eyeColor)
		faceEye(headPos, headR, 0.72, 0.15, 0.52, 0.34, eyeColor)
	elseif variant == "doctor" then
		local coat = Color3.fromRGB(232, 236, 238)
		local coatShade = Color3.fromRGB(196, 204, 208)
		local skin = Color3.fromRGB(198, 180, 166)
		local glove = Color3.fromRGB(64, 164, 154)
		local pants = Color3.fromRGB(38, 44, 62)
		local hair = Color3.fromRGB(52, 50, 58)
		local toxic = Color3.fromRGB(110, 245, 140)
		local silver = Color3.fromRGB(196, 202, 210)
		local darkMetal = Color3.fromRGB(40, 44, 52)

		local headPos = Vector3.new(0, 2.35, 0)
		local headR = 0.85
		torso = add("Torso", Vector3.new(2.3, 3.0, 1.3), Vector3.new(0, 0, 0), coat, CLOTH_MAT)
		roundHead(Vector3.new(1.7, 1.7, 1.7), headPos, skin, SKIN_MAT)
		add("ArmL", Vector3.new(0.8, 3.0, 0.8), Vector3.new(-1.55, 0.2, 0), coat, CLOTH_MAT)
		add("ArmR", Vector3.new(0.8, 3.0, 0.8), Vector3.new(1.55, 0.2, 0), coat, CLOTH_MAT)
		add("LegL", Vector3.new(0.95, 2.6, 0.95), Vector3.new(-0.62, -2.8, 0), pants, PANTS_MAT)
		add("LegR", Vector3.new(0.95, 2.6, 0.95), Vector3.new(0.62, -2.8, 0), pants, PANTS_MAT)

		-- lab coat
		detail("CoatTailL", Vector3.new(0.92, 1.35, 0.16), Vector3.new(-0.62, -2.05, -0.56), coat, CLOTH_MAT)
		detail("CoatTailR", Vector3.new(0.92, 1.35, 0.16), Vector3.new(0.62, -2.05, -0.56), coat, CLOTH_MAT)
		detail("CoatBack", Vector3.new(2.0, 1.45, 0.16), Vector3.new(0, -2.1, 0.6), coat, CLOTH_MAT)
		detail("CoatSeam", Vector3.new(0.08, 2.75, 0.06), Vector3.new(0.22, -0.05, -0.66), coatShade, CLOTH_MAT)
		for index = 1, 4 do
			detail("CoatButton", Vector3.new(0.18, 0.18, 0.08), Vector3.new(0.22, 0.05 - index * 0.55, -0.68), Color3.fromRGB(96, 104, 110), Enum.Material.Metal)
		end
		detail("Shirt", Vector3.new(0.74, 0.95, 0.08), Vector3.new(-0.24, 0.98, -0.66), Color3.fromRGB(54, 132, 128), CLOTH_MAT)
		detail("Tie", Vector3.new(0.2, 0.95, 0.06), Vector3.new(-0.24, 0.92, -0.72), Color3.fromRGB(28, 52, 48), CLOTH_MAT)
		detail("TieKnot", Vector3.new(0.3, 0.24, 0.1), Vector3.new(-0.24, 1.5, -0.72), Color3.fromRGB(28, 52, 48), CLOTH_MAT)
		detail("LapelL", Vector3.new(0.26, 1.1, 0.08), Vector3.new(-0.68, 1.05, -0.67), coatShade, CLOTH_MAT)
		detail("LapelR", Vector3.new(0.26, 1.1, 0.08), Vector3.new(0.2, 1.05, -0.67), coatShade, CLOTH_MAT)
		detail("Collar", Vector3.new(2.4, 0.3, 1.4), Vector3.new(0, 1.42, 0), coatShade, CLOTH_MAT)
		detail("Belt", Vector3.new(2.36, 0.24, 1.36), Vector3.new(0, -1.38, 0), Color3.fromRGB(30, 40, 48), PANTS_MAT)
		detail("Buckle", Vector3.new(0.4, 0.3, 0.12), Vector3.new(0, -1.38, -0.7), Color3.fromRGB(188, 196, 204), Enum.Material.Metal)
		detail("Badge", Vector3.new(0.36, 0.44, 0.08), Vector3.new(-0.78, 0.75, -0.68), Color3.fromRGB(206, 172, 76), Enum.Material.Metal)
		detail("Pocket", Vector3.new(0.5, 0.12, 0.06), Vector3.new(0.62, 0.42, -0.66), coatShade, CLOTH_MAT)

		-- head: round skull with a wrapped hair cap, surgical cap, forehead
		-- mirror, curved mask + side straps and brows seated on the sphere
		blob("Hair", Vector3.new(1.74, 1.66, 1.76), Vector3.new(0, 2.5, 0.13), hair, CLOTH_MAT)
		blob("HairBack", Vector3.new(1.5, 1.1, 0.95), Vector3.new(0, 2.05, 0.42), hair, CLOTH_MAT)
		blob("Cap", Vector3.new(1.76, 1.5, 1.78), Vector3.new(0, 2.74, 0.04), Color3.fromRGB(170, 208, 210), CLOTH_MAT)
		ball("MirrorRim", 0.62, Vector3.new(0, 2.88, -0.72), darkMetal, Enum.Material.Metal)
		ball("HeadMirror", 0.5, Vector3.new(0, 2.88, -0.81), Color3.fromRGB(190, 225, 235), Enum.Material.Glass, { transparency = 0.15 })
		ball("MirrorGlint", 0.17, Vector3.new(-0.08, 2.92, -1.04), Color3.fromRGB(230, 250, 255), Enum.Material.Neon)
		local maskColor = Color3.fromRGB(176, 204, 214)
		faceDetail("Mask", headPos, headR, 0, -0.34, Vector3.new(1.15, 0.5, 0.2), maskColor, CLOTH_MAT, 0.02)
		faceDetail("MaskStrapL", headPos, headR, -0.74, -0.2, Vector3.new(0.09, 0.26, 0.06), maskColor, CLOTH_MAT, 0.01)
		faceDetail("MaskStrapR", headPos, headR, 0.74, -0.2, Vector3.new(0.09, 0.26, 0.06), maskColor, CLOTH_MAT, 0.01)
		faceDetail("BrowL", headPos, headR, -0.36, 0.22, Vector3.new(0.5, 0.1, 0.1), hair, CLOTH_MAT, 0.012)
		faceDetail("BrowR", headPos, headR, 0.36, 0.22, Vector3.new(0.5, 0.1, 0.1), hair, CLOTH_MAT, 0.012)

		-- stethoscope
		detail("StethL", Vector3.new(0.1, 0.95, 0.1), Vector3.new(-0.48, 1.05, -0.7), darkMetal, Enum.Material.Metal)
		detail("StethR", Vector3.new(0.1, 0.95, 0.1), Vector3.new(0.48, 1.05, -0.7), darkMetal, Enum.Material.Metal)
		ball("StethChest", 0.34, Vector3.new(0.48, 0.52, -0.74), silver, Enum.Material.Metal)

		-- gloves, held weapons and shoes follow their limb when it swings
		attach("ArmL", detail("GloveL", Vector3.new(0.86, 0.62, 0.86), Vector3.new(-1.55, -1.5, -0.05), glove, Enum.Material.Rubber))
		attach("ArmR", detail("GloveR", Vector3.new(0.86, 0.62, 0.86), Vector3.new(1.55, -1.5, -0.05), glove, Enum.Material.Rubber))
		attach("ArmL", detail("CuffL", Vector3.new(0.9, 0.16, 0.9), Vector3.new(-1.55, -1.17, -0.02), coatShade, CLOTH_MAT))
		attach("ArmR", detail("CuffR", Vector3.new(0.9, 0.16, 0.9), Vector3.new(1.55, -1.17, -0.02), coatShade, CLOTH_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(1.0, 0.42, 1.45), Vector3.new(-0.62, -3.9, -0.2), Color3.fromRGB(24, 24, 28), PANTS_MAT))
		attach("LegR", detail("ShoeR", Vector3.new(1.0, 0.42, 1.45), Vector3.new(0.62, -3.9, -0.2), Color3.fromRGB(24, 24, 28), PANTS_MAT))

		-- giant syringe in the right hand and a scalpel in the left
		attach("ArmR", detail("SyringeTop", Vector3.new(0.52, 0.16, 0.52), Vector3.new(1.55, -1.12, -0.35), darkMetal, Enum.Material.Metal))
		attach("ArmR", detail("SyringePlunger", Vector3.new(0.22, 0.72, 0.22), Vector3.new(1.55, -1.5, -0.35), silver, Enum.Material.Metal))
		attach("ArmR", detail("SyringeBarrel", Vector3.new(0.36, 1.55, 0.36), Vector3.new(1.55, -2.6, -0.35), Color3.fromRGB(206, 232, 228), Enum.Material.Glass, { transparency = 0.35 }))
		attach("ArmR", detail("SyringeFluid", Vector3.new(0.26, 1.15, 0.26), Vector3.new(1.55, -2.72, -0.35), toxic, Enum.Material.Neon))
		attach("ArmR", detail("SyringeNeedle", Vector3.new(0.08, 0.8, 0.08), Vector3.new(1.55, -3.75, -0.35), silver, Enum.Material.Metal))
		attach("ArmL", detail("Scalpel", Vector3.new(0.1, 0.9, 0.1), Vector3.new(-1.55, -2.2, -0.3), silver, Enum.Material.Metal))

		local eyeColor = Color3.fromRGB(110, 245, 140)
		faceEye(headPos, headR, -0.36, 0.07, 0.26, 0.16, eyeColor)
		faceEye(headPos, headR, 0.36, 0.07, 0.26, 0.16, eyeColor)
	elseif variant == "mech" then
		local dark = Color3.fromRGB(34, 38, 46)
		local armor = Color3.fromRGB(52, 58, 70)
		local metalLight = Color3.fromRGB(120, 126, 138)
		local cloth = Color3.fromRGB(22, 24, 28)
		local glow = Color3.fromRGB(255, 80, 40)
		local ventGlow = Color3.fromRGB(255, 130, 50)

		-- v63: arm attachments share the ArmL / ArmR pivot, phase and swing
		-- through attach(), so forearms, fists, claws and cannon follow the arm.
		local function armDetail(name, size, offset, color, material, side)
			local part = detail(name, size, offset, color, material)
			return attach(side < 0 and "ArmL" or "ArmR", part)
		end

		torso = add("Torso", Vector3.new(18, 20, 9), Vector3.new(0, 0, 0), dark, SHELL_MAT)
		add("Head", Vector3.new(9, 9, 9), Vector3.new(0, 14.5, 0), dark, Enum.Material.Metal)
		add("ArmL", Vector3.new(6, 24, 6.5), Vector3.new(-12.5, 2, 0), dark, Enum.Material.Metal)
		add("ArmR", Vector3.new(6, 24, 6.5), Vector3.new(12.5, 2, 0), dark, Enum.Material.Metal)
		add("LegL", Vector3.new(6, 24, 6.5), Vector3.new(-5.5, -22, 0), dark, Enum.Material.Metal)
		add("LegR", Vector3.new(6, 24, 6.5), Vector3.new(5.5, -22, 0), dark, Enum.Material.Metal)

		-- shoulders and spikes
		detail("ShoulderL", Vector3.new(9, 5, 10), Vector3.new(-12.5, 12, 0), armor, PLATE_MAT)
		detail("ShoulderR", Vector3.new(9, 5, 10), Vector3.new(12.5, 12, 0), armor, PLATE_MAT)
		detail("SpikeL1", Vector3.new(2, 4.5, 2), Vector3.new(-15.5, 16.5, 0), metalLight, Enum.Material.Metal)
		detail("SpikeL2", Vector3.new(1.6, 3.5, 1.6), Vector3.new(-10.5, 16.2, 1.5), metalLight, Enum.Material.Metal)
		detail("SpikeR1", Vector3.new(2, 4.5, 2), Vector3.new(15.5, 16.5, 0), metalLight, Enum.Material.Metal)
		detail("SpikeR2", Vector3.new(1.6, 3.5, 1.6), Vector3.new(10.5, 16.2, 1.5), metalLight, Enum.Material.Metal)

		-- chest reactor, vents, bolts, waist
		detail("ChestPlate", Vector3.new(13, 9, 1.2), Vector3.new(0, 2, -5.0), armor, PLATE_MAT)
		detail("CoreRing", Vector3.new(5.2, 5.2, 0.5), Vector3.new(0, 2, -5.9), Color3.fromRGB(86, 92, 104), Enum.Material.Metal)
		detail("Core", Vector3.new(3.2, 3.2, 0.7), Vector3.new(0, 2, -6.2), glow, Enum.Material.Neon)
		for _, vy in ipairs({ 5.4, 4.4, 3.4 }) do
			detail("VentL", Vector3.new(2.2, 0.38, 0.4), Vector3.new(-4.2, vy, -5.65), ventGlow, Enum.Material.Neon)
			detail("VentR", Vector3.new(2.2, 0.38, 0.4), Vector3.new(4.2, vy, -5.65), ventGlow, Enum.Material.Neon)
		end
		for _, bx in ipairs({ -5.4, 5.4 }) do
			for _, by in ipairs({ 5.6, -1.4 }) do
				detail("Bolt", Vector3.new(0.9, 0.9, 0.5), Vector3.new(bx, by, -5.65), metalLight, Enum.Material.Metal)
			end
		end
		detail("Waist", Vector3.new(16, 4.2, 8.2), Vector3.new(0, -8.6, 0), Color3.fromRGB(44, 48, 58), PLATE_MAT)
		detail("BackPlate", Vector3.new(14, 12, 1.2), Vector3.new(0, 2, 5.0), armor, PLATE_MAT)

		-- tattered zombie cloth
		detail("RagFront", Vector3.new(6.5, 9, 0.7), Vector3.new(-4.2, -14.5, -4.2), cloth, CLOTH_MAT)
		detail("RagFront2", Vector3.new(5, 7.5, 0.7), Vector3.new(4.6, -13.8, -4.2), cloth, CLOTH_MAT)
		detail("RagBack", Vector3.new(12, 13, 0.8), Vector3.new(0, -3.5, 4.9), cloth, CLOTH_MAT)

		-- legs, knees, feet and claws follow their Mech leg when it swings
		for _, side in ipairs({ -1, 1 }) do
			local lx = side * 5.5
			local legName = side < 0 and "LegL" or "LegR"
			attach(legName, detail("Knee", Vector3.new(6.6, 3.2, 7.2), Vector3.new(lx, -15.5, -0.3), armor, PLATE_MAT))
			attach(legName, detail("Foot", Vector3.new(7, 3.2, 10.5), Vector3.new(lx, -32.3, -1.6), Color3.fromRGB(22, 24, 30), Enum.Material.Metal))
			for _, dx in ipairs({ -2.2, 0, 2.2 }) do
				attach(legName, detail("ToeClaw", Vector3.new(1.1, 1.3, 2.6), Vector3.new(lx + dx, -32.4, -6.8), metalLight, Enum.Material.Metal))
			end
		end

		-- forearms, hands, claws and cannon follow the arm bones when they swing
		armDetail("ForearmL", Vector3.new(6.6, 5.5, 7.2), Vector3.new(-12.5, -4, 0), armor, PLATE_MAT, -1)
		armDetail("ForearmR", Vector3.new(6.6, 5.5, 7.2), Vector3.new(12.5, -4, 0), armor, PLATE_MAT, 1)
		armDetail("FistL", Vector3.new(7, 6, 7.5), Vector3.new(-12.5, -12.5, 0), Color3.fromRGB(28, 30, 36), Enum.Material.Metal, -1)
		-- Three claws ring the palm opening so the poison tube can slide out between them.
		armDetail("MechClawL", Vector3.new(1.3, 5.6, 1.4), Vector3.new(-15.6, -18.0, 0), metalLight, Enum.Material.Metal, -1)
		armDetail("MechClawC", Vector3.new(1.3, 5.6, 1.4), Vector3.new(-12.5, -18.0, -3.15), metalLight, Enum.Material.Metal, -1)
		armDetail("MechClawR", Vector3.new(1.3, 5.6, 1.4), Vector3.new(-9.4, -18.0, 0), metalLight, Enum.Material.Metal, -1)
		armDetail("FistR", Vector3.new(7, 6, 7.5), Vector3.new(12.5, -12.5, 0), Color3.fromRGB(28, 30, 36), Enum.Material.Metal, 1)
		armDetail("CannonBarrel", Vector3.new(3.0, 3.0, 7.0), Vector3.new(12.5, -13.5, -6.2), Color3.fromRGB(44, 48, 58), Enum.Material.Metal, 1)
		armDetail("CannonMuzzle", Vector3.new(3.3, 3.3, 0.7), Vector3.new(12.5, -13.5, -9.8), glow, Enum.Material.Neon, 1)
		armDetail("CannonGlow", Vector3.new(1.6, 1.6, 0.4), Vector3.new(12.5, -13.5, -10.3), Color3.fromRGB(255, 170, 90), Enum.Material.Neon, 1)

		-- exhaust stacks behind the shoulders
		for _, side in ipairs({ -1, 1 }) do
			detail("Exhaust", Vector3.new(2.2, 9, 2.2), Vector3.new(side * 7.5, 15.5, 5.2), Color3.fromRGB(40, 44, 52), Enum.Material.Metal)
			detail("ExhaustTip", Vector3.new(1.7, 1.4, 1.7), Vector3.new(side * 7.5, 20.6, 5.2), glow, Enum.Material.Neon)
		end

		-- head: brow, side plates, jaw grille with teeth
		detail("Brow", Vector3.new(8.6, 1.4, 1.4), Vector3.new(0, 17.2, -4.4), armor, PLATE_MAT)
		detail("HeadSideL", Vector3.new(1.4, 6.5, 7.5), Vector3.new(-4.8, 14.5, 0.4), armor, PLATE_MAT)
		detail("HeadSideR", Vector3.new(1.4, 6.5, 7.5), Vector3.new(4.8, 14.5, 0.4), armor, PLATE_MAT)
		detail("Jaw", Vector3.new(6.4, 2.6, 1.2), Vector3.new(0, 11.6, -4.6), Color3.fromRGB(24, 26, 32), Enum.Material.Metal)
		detail("Grille", Vector3.new(5.2, 1.7, 0.4), Vector3.new(0, 11.6, -5.25), Color3.fromRGB(12, 12, 16), Enum.Material.Metal)
		for _, tx in ipairs({ -2, -1, 0, 1, 2 }) do
			detail("MechTooth", Vector3.new(0.55, 1.4, 0.4), Vector3.new(tx, 11.6, -5.55), Color3.fromRGB(170, 170, 178), Enum.Material.Metal)
		end

		-- huge glowing red eyes with light halos that cut through the fog
		local eyeColor = Color3.fromRGB(255, 22, 16)
		ball("EyeHaloL", 3.8, Vector3.new(-2.2, 15.6, -4.5), Color3.fromRGB(255, 36, 22), Enum.Material.Neon, { transparency = 0.42 })
		ball("EyeHaloR", 3.8, Vector3.new(2.2, 15.6, -4.5), Color3.fromRGB(255, 36, 22), Enum.Material.Neon, { transparency = 0.42 })
		local eyeL = eye(-2.2, 15.6, -4.7, 2.3, 1.25, eyeColor)
		local eyeR = eye(2.2, 15.6, -4.7, 2.3, 1.25, eyeColor)
		for _, eyePart in ipairs({ eyeL, eyeR }) do
			local eyeLight = Instance.new("PointLight")
			eyeLight.Name = "EyeGlow"
			eyeLight.Color = Color3.fromRGB(255, 30, 20)
			eyeLight.Brightness = 9
			eyeLight.Range = 46
			eyeLight.Shadows = false
			eyeLight.Parent = eyePart
		end
	elseif variant == "dog" then
		-- Infected dog: a mangy quadruped that runs in a pack and lunges at
		-- players. Pivot (Torso) sits 1.55 studs above the ground; front is -Z.
		-- v61: Fabric fur, Leather nose/paws, Marble bone/teeth, fur tufts along
		-- the neck and back, and glowing red eyes boosted by the bloom pass.
		local FUR = Color3.fromRGB(98, 82, 68)
		local FUR_DARK = Color3.fromRGB(68, 56, 48)
		local FUR_LIGHT = Color3.fromRGB(122, 104, 86)
		local FUR_MAT = Enum.Material.Fabric
		local DOG_SKIN = Enum.Material.Leather
		local D_RED = Color3.fromRGB(255, 64, 42)
		torso = add("Torso", Vector3.new(1.3, 1.0, 2.6), Vector3.new(0, 0, 0), FUR, FUR_MAT)
		add("Head", Vector3.new(0.95, 0.85, 1.0), Vector3.new(0, 0.5, -1.65), FUR_LIGHT, FUR_MAT)
		add("Snout", Vector3.new(0.52, 0.42, 0.68), Vector3.new(0, 0.36, -2.28), FUR, FUR_MAT)
		detail("Nose", Vector3.new(0.26, 0.2, 0.14), Vector3.new(0, 0.46, -2.64), Color3.fromRGB(22, 20, 20), DOG_SKIN)
		detail("Teeth", Vector3.new(0.42, 0.14, 0.12), Vector3.new(0, 0.15, -2.5), Color3.fromRGB(232, 226, 206), BONE_MAT)
		detail("FangL", Vector3.new(0.09, 0.24, 0.1), Vector3.new(-0.16, 0.06, -2.56), Color3.fromRGB(244, 238, 220), BONE_MAT)
		detail("FangR", Vector3.new(0.09, 0.24, 0.1), Vector3.new(0.16, 0.06, -2.56), Color3.fromRGB(244, 238, 220), BONE_MAT)
		tilted("EarL", Vector3.new(0.22, 0.44, 0.26), Vector3.new(-0.32, 1.02, -1.5), FUR_DARK, FUR_MAT, 0, 0, 0.22)
		tilted("EarR", Vector3.new(0.22, 0.44, 0.26), Vector3.new(0.32, 1.02, -1.5), FUR_DARK, FUR_MAT, 0, 0, -0.22)
		eye(-0.27, 0.64, -2.12, 0.17, 0.12, D_RED, Enum.Material.Neon)
		eye(0.27, 0.64, -2.12, 0.17, 0.12, D_RED, Enum.Material.Neon)
		detail("EyeGlintL", Vector3.new(0.05, 0.04, 0.03), Vector3.new(-0.29, 0.66, -2.197), Color3.fromRGB(255, 200, 150), Enum.Material.Neon)
		detail("EyeGlintR", Vector3.new(0.05, 0.04, 0.03), Vector3.new(0.25, 0.66, -2.197), Color3.fromRGB(255, 200, 150), Enum.Material.Neon)
		-- v61: mangy fur tufts along the neck, shoulders and spine
		tilted("FurRuffL", Vector3.new(0.36, 0.3, 0.52), Vector3.new(-0.38, 0.42, -1.18), FUR_LIGHT, FUR_MAT, 0.25, 0, 0.35)
		tilted("FurRuffR", Vector3.new(0.36, 0.3, 0.52), Vector3.new(0.38, 0.42, -1.18), FUR_LIGHT, FUR_MAT, 0.25, 0, -0.35)
		tilted("BackTuft1", Vector3.new(0.28, 0.24, 0.46), Vector3.new(0.08, 0.56, -0.35), FUR_DARK, FUR_MAT, -0.22, 0, 0.12)
		tilted("BackTuft2", Vector3.new(0.26, 0.22, 0.44), Vector3.new(-0.06, 0.55, 0.42), FUR_DARK, FUR_MAT, -0.2, 0, -0.14)
		tilted("BackTuft3", Vector3.new(0.24, 0.2, 0.4), Vector3.new(0.05, 0.5, 0.9), FUR_DARK, FUR_MAT, -0.18, 0, 0.1)
		-- Torn collar, ribs showing through the flank, infected patches.
		detail("Collar", Vector3.new(0.98, 0.26, 0.34), Vector3.new(0, 0.28, -1.24), Color3.fromRGB(150, 48, 44), DOG_SKIN)
		detail("Tag", Vector3.new(0.2, 0.2, 0.08), Vector3.new(0, 0.02, -1.42), Color3.fromRGB(228, 190, 84), Enum.Material.Metal)
		tilted("Rib1", Vector3.new(0.08, 0.46, 0.13), Vector3.new(-0.66, -0.06, 0.08), Color3.fromRGB(214, 202, 176), BONE_MAT, 0, 0, 0.1)
		tilted("Rib2", Vector3.new(0.08, 0.46, 0.13), Vector3.new(-0.66, -0.06, 0.36), Color3.fromRGB(214, 202, 176), BONE_MAT, 0, 0, 0.1)
		tilted("Rib3", Vector3.new(0.08, 0.42, 0.13), Vector3.new(-0.66, -0.06, 0.64), Color3.fromRGB(214, 202, 176), BONE_MAT, 0, 0, 0.1)
		detail("Sore1", Vector3.new(0.55, 0.08, 0.72), Vector3.new(0.28, 0.52, 0.3), Color3.fromRGB(126, 168, 98), Enum.Material.Sand)
		detail("Sore2", Vector3.new(0.36, 0.08, 0.42), Vector3.new(0.4, 0.52, -0.6), Color3.fromRGB(110, 152, 86), Enum.Material.Sand)
		add("LegFL", Vector3.new(0.34, 1.25, 0.42), Vector3.new(-0.48, -0.85, -0.95), FUR_DARK, FUR_MAT)
		add("LegFR", Vector3.new(0.34, 1.25, 0.42), Vector3.new(0.48, -0.85, -0.95), FUR_DARK, FUR_MAT)
		add("LegBL", Vector3.new(0.34, 1.25, 0.42), Vector3.new(-0.5, -0.85, 0.95), FUR_DARK, FUR_MAT)
		add("LegBR", Vector3.new(0.34, 1.25, 0.42), Vector3.new(0.5, -0.85, 0.95), FUR_DARK, FUR_MAT)
		detail("PawFL", Vector3.new(0.4, 0.24, 0.56), Vector3.new(-0.48, -1.4, -1.03), Color3.fromRGB(50, 42, 38), DOG_SKIN)
		detail("PawFR", Vector3.new(0.4, 0.24, 0.56), Vector3.new(0.48, -1.4, -1.03), Color3.fromRGB(50, 42, 38), DOG_SKIN)
		detail("PawBL", Vector3.new(0.4, 0.24, 0.56), Vector3.new(-0.5, -1.4, 0.87), Color3.fromRGB(50, 42, 38), DOG_SKIN)
		detail("PawBR", Vector3.new(0.4, 0.24, 0.56), Vector3.new(0.5, -1.4, 0.87), Color3.fromRGB(50, 42, 38), DOG_SKIN)
		add("Tail", Vector3.new(0.24, 0.24, 1.05), Vector3.new(0, 0.42, 1.72), FUR_DARK, FUR_MAT)
	elseif variant == "crow" then
		-- Infected crow: a small black carrion bird with red eyes. Body is the
		-- pivot; wings and tail are re-posed every tick by State.updateCrow.
		-- v61: Fabric feathers with layered mantle/breast plates and a hooked
		-- beak tip; eye glints catch the bloom pass.
		local FEATHER = Color3.fromRGB(34, 34, 42)
		local FEATHER_DARK = Color3.fromRGB(22, 22, 28)
		local FEATHER_MAT = Enum.Material.Fabric
		local C_RED = Color3.fromRGB(255, 56, 40)
		torso = add("Body", Vector3.new(0.9, 0.62, 1.8), Vector3.new(0, 0, 0), FEATHER, FEATHER_MAT)
		add("Head", Vector3.new(0.58, 0.52, 0.62), Vector3.new(0, 0.3, -1.02), FEATHER, FEATHER_MAT)
		add("Beak", Vector3.new(0.22, 0.16, 0.5), Vector3.new(0, 0.24, -1.5), Color3.fromRGB(220, 160, 58), Enum.Material.SmoothPlastic)
		eye(-0.17, 0.4, -1.31, 0.11, 0.09, C_RED, Enum.Material.Neon)
		eye(0.17, 0.4, -1.31, 0.11, 0.09, C_RED, Enum.Material.Neon)
		detail("EyeGlintL", Vector3.new(0.04, 0.035, 0.03), Vector3.new(-0.19, 0.42, -1.386), Color3.fromRGB(255, 190, 150), Enum.Material.Neon)
		detail("EyeGlintR", Vector3.new(0.04, 0.035, 0.03), Vector3.new(0.15, 0.42, -1.386), Color3.fromRGB(255, 190, 150), Enum.Material.Neon)
		add("WingL", Vector3.new(1.95, 0.09, 1.05), Vector3.new(-1.4, 0.14, 0), FEATHER_DARK, FEATHER_MAT)
		add("WingR", Vector3.new(1.95, 0.09, 1.05), Vector3.new(1.4, 0.14, 0), FEATHER_DARK, FEATHER_MAT)
		add("Tail", Vector3.new(0.6, 0.1, 0.85), Vector3.new(0, 0.1, 1.2), FEATHER_DARK, FEATHER_MAT)
		detail("TalonL", Vector3.new(0.14, 0.34, 0.18), Vector3.new(-0.2, -0.42, -0.1), Color3.fromRGB(196, 156, 62), BONE_MAT)
		detail("TalonR", Vector3.new(0.14, 0.34, 0.18), Vector3.new(0.2, -0.42, -0.1), Color3.fromRGB(196, 156, 62), BONE_MAT)
		detail("NeckRuff", Vector3.new(0.7, 0.22, 0.5), Vector3.new(0, 0.2, -0.7), FEATHER_DARK, FEATHER_MAT)
		tilted("Mantle", Vector3.new(0.72, 0.12, 0.62), Vector3.new(0, 0.3, 0.12), FEATHER_DARK, FEATHER_MAT, 0.12, 0, 0)
		tilted("BreastFeather", Vector3.new(0.58, 0.16, 0.5), Vector3.new(0, -0.16, -0.28), FEATHER, FEATHER_MAT, 0.2, 0, 0)
		tilted("BeakTip", Vector3.new(0.12, 0.1, 0.26), Vector3.new(0, 0.2, -1.78), Color3.fromRGB(190, 132, 46), Enum.Material.SmoothPlastic, -0.3, 0, 0)
	else
		-- Normal zombie: smooth classic green zombie with torn shirt and trousers.
		local headPos = Vector3.new(0, 1.5, 0)
		local headR = 0.575
		torso = add("Torso", Vector3.new(1.8, 1.8, 0.9), Vector3.new(0, 0, 0), Z_SHIRT, Z_MAT)
		roundHead(Vector3.new(1.15, 1.15, 1.15), headPos, Z_SKIN, Z_MAT)
		add("ArmL", Vector3.new(0.5, 1.7, 0.5), Vector3.new(-1.15, -0.15, 0), Z_SKIN, Z_MAT)
		add("ArmR", Vector3.new(0.5, 1.7, 0.5), Vector3.new(1.15, -0.15, 0), Z_SKIN, Z_MAT)
		add("LegL", Vector3.new(0.7, 1.7, 0.7), Vector3.new(-0.5, -1.75, 0), Z_PANTS, Z_MAT)
		add("LegR", Vector3.new(0.7, 1.7, 0.7), Vector3.new(0.5, -1.75, 0), Z_PANTS, Z_MAT)

		detail("SleeveL", Vector3.new(0.58, 0.55, 0.58), Vector3.new(-1.15, 0.5, 0), Z_SHIRT, Z_MAT)
		detail("SleeveR", Vector3.new(0.58, 0.32, 0.58), Vector3.new(1.15, 0.62, 0), Z_SHIRT, Z_MAT)
		detail("TearFront", Vector3.new(0.62, 0.52, 0.08), Vector3.new(-0.28, 0.3, -0.44), Z_SKIN, Z_MAT)
		detail("TearFront2", Vector3.new(0.32, 0.28, 0.08), Vector3.new(0.36, -0.22, -0.44), Z_SKIN, Z_MAT)
		detail("TearBack", Vector3.new(0.56, 0.46, 0.08), Vector3.new(0.22, 0.26, 0.44), Z_SKIN, Z_MAT)
		detail("HemL", Vector3.new(0.46, 0.34, 0.08), Vector3.new(-0.5, -0.98, -0.44), Z_SHIRT, Z_MAT)
		detail("HemR", Vector3.new(0.38, 0.28, 0.08), Vector3.new(0.45, -0.95, -0.44), Z_SHIRT, Z_MAT)
		detail("HemBack", Vector3.new(0.42, 0.3, 0.08), Vector3.new(-0.2, -0.97, 0.44), Z_SHIRT, Z_MAT)
		attach("ArmL", detail("HandL", Vector3.new(0.54, 0.34, 0.54), Vector3.new(-1.15, -0.95, -0.04), Z_SKIN_DARK, Z_MAT))
		attach("ArmR", detail("HandR", Vector3.new(0.54, 0.34, 0.54), Vector3.new(1.15, -0.95, -0.04), Z_SKIN_DARK, Z_MAT))
		attach("LegL", detail("KneeRip", Vector3.new(0.36, 0.32, 0.08), Vector3.new(-0.5, -2.1, -0.36), Z_SKIN, Z_MAT))
		attach("LegL", detail("ShoeL", Vector3.new(0.74, 0.34, 0.92), Vector3.new(-0.5, -2.44, -0.08), Z_SHOE, Z_MAT))
		attach("LegR", detail("ShoeR", Vector3.new(0.74, 0.34, 0.92), Vector3.new(0.5, -2.44, -0.08), Z_SHOE, Z_MAT))

		-- v61 detailing: collar, belt, hair, brows, blood smear, ribs and glints
		dressClassicHumanoid(Z_SKIN, Z_SKIN_DARK, Z_EYE_GLINT)

		faceEye(headPos, headR, -0.26, 0.08, 0.18, 0.14, Z_EYE, Z_MAT)
		faceEye(headPos, headR, 0.26, 0.08, 0.18, 0.14, Z_EYE, Z_MAT)
		faceDetail("Mouth", headPos, headR, 0, -0.26, Vector3.new(0.4, 0.11, 0.06), Z_MOUTH, Z_MAT, 0.016)
	end

	-- v61: switch the classic variants from flat SmoothPlastic to Roblox's
	-- textured built-in materials (skin = Sand, shirts = Fabric, trousers =
	-- Fabric, shoes = Leather, stalker = Slate/Fabric). Special variants keep
	-- the materials they already set themselves; explicit new detail parts above
	-- carry their own material and are left untouched.
	if variant ~= "boss1" and variant ~= "boss2" and variant ~= "boss3" and variant ~= "doctor" and variant ~= "mech" and variant ~= "dog" and variant ~= "crow" then
		for _, part in ipairs(parts) do
			local name = part.Name
			local c = colors[part]
			if name == "Eye" or name == "Mouth" then
				part.Material = Enum.Material.SmoothPlastic
			elseif c == Z_SKIN or c == Z_SKIN_DARK or c == Z_SKIN_DARKER or c == Y_SKIN or c == Y_SKIN_DARK or c == R_SKIN or c == R_SKIN_DARK then
				part.Material = Enum.Material.Sand
			elseif c == ZB_SKIN or c == ZB_SKIN_DARK then
				part.Material = Enum.Material.Slate
			elseif c == Z_SHIRT or c == ZB_CLOTH then
				part.Material = Enum.Material.Fabric
			elseif c == Z_PANTS then
				part.Material = Enum.Material.Fabric
			elseif c == Z_SHOE or c == ZB_DETAIL then
				part.Material = Enum.Material.Leather
			end
		end
	end

	model.PrimaryPart = torso
	return model, torso, parts, colors, anim
end

local function flashZombie(zombie)
	zombie.flashToken = (zombie.flashToken or 0) + 1
	local token = zombie.flashToken
	for _, part in ipairs(zombie.parts) do
		if part.Name ~= "Eye" then
			part.Color = Color3.fromRGB(255, 120, 95)
		end
	end
	task.delay(0.08, function()
		if zombie.dead or zombie.flashToken ~= token then
			return
		end
		for _, part in ipairs(zombie.parts) do
			part.Color = zombie.colors[part]
		end
	end)
end

local function popEffect(position)
	local pop = newPart({
		Name = "ZombiePop",
		Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(255, 120, 80),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 0.35,
	}, workspace)
	TweenService:Create(pop, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
		Size = Vector3.new(4.5, 4.5, 4.5),
		Transparency = 1,
	}):Play()
	task.delay(0.32, function()
		pop:Destroy()
	end)
end

local function floatingText(position, text, color)
	local anchor = newPart({
		Name = "FloatingText",
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position + Vector3.new(0, 2.5, 0)),
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(88, 28)
	billboard.AlwaysOnTop = true
	billboard.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color or GOLD
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = billboard

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 14
	limit.Parent = label

	TweenService:Create(billboard, TweenInfo.new(0.7), {
		StudsOffset = Vector3.new(0, 4, 0),
	}):Play()
	TweenService:Create(label, TweenInfo.new(0.7), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(0.8, function()
		anchor:Destroy()
	end)
end

local function coinPopup(position, amount)
	floatingText(position, "+" .. amount, GOLD)
end

local function attachBossBar(zombie)
	local gui = Instance.new("BillboardGui")
	gui.Name = "BossBar"
	gui.Size = UDim2.fromOffset(190, 38)
	gui.StudsOffset = Vector3.new(0, 5.0, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = zombie.variant == "doctor" and 48 or 700
	gui.Parent = zombie.torso

	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, 0, 0.46, 0)
	name.BackgroundTransparency = 1
	name.Font = Enum.Font.GothamBlack
	name.TextScaled = true
	name.TextColor3 = Color3.fromRGB(255, 214, 120)
	name.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	name.TextStrokeTransparency = 0.1
	name.Text = zombie.bossName or "BOSS"
	name.Parent = gui

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 14
	limit.Parent = name

	local back = Instance.new("Frame")
	back.AnchorPoint = Vector2.new(0.5, 0)
	back.Position = UDim2.new(0.5, 0, 0.52, 0)
	back.Size = UDim2.new(0.92, 0, 0.34, 0)
	back.BackgroundColor3 = Color3.fromRGB(18, 14, 18)
	back.BorderSizePixel = 0
	back.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = back

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
	fill.BorderSizePixel = 0
	fill.Parent = back

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 6)
	fillCorner.Parent = fill

	zombie.bossBar = fill
end

local function updateBossBar(zombie)
	if not zombie.bossBar then
		return
	end
	local fraction = math.clamp(zombie.hp / zombie.maxHP, 0, 1)
	zombie.bossBar.Size = UDim2.fromScale(fraction, 1)
	zombie.bossBar.BackgroundColor3 = Color3.fromRGB(220, 50, 50):Lerp(
		Color3.fromRGB(255, 200, 60),
		fraction
	)
end

local spawnZombieAt
local bloaterBurst
local onDoctorKilled
local onMechKilled
local cleanupBossSpecial
local createPoisonPool
local equipWeapon
local savePlayer

-- XP / LEVELS -------------------------------------------------
State.xpNeed = function(level)
	return CONFIG.xpLevelBase + (math.max(1, level) - 1) * CONFIG.xpLevelStep
end

State.grantMilestoneSkin = function(player)
	State.ownedSkins[player] = State.ownedSkins[player] or {}
	local unowned = {}
	for _, skin in ipairs(SKINS) do
		if not skin.exclusive and not State.ownedSkins[player][skin.id] then
			table.insert(unowned, skin)
		end
	end
	if #unowned == 0 then
		local stats = getStats(player)
		if stats and stats:FindFirstChild("Coins") then
			stats.Coins.Value += 300
		end
		notify(player, "ALL SPIN SKINS OWNED - +300 COINS")
		return
	end
	local skin = unowned[math.random(#unowned)]
	State.ownedSkins[player][skin.id] = true
	State.skin[player] = skin.id
	equipWeapon(player, State.weapon[player] or "pistol")
	notify(player, "LEVEL MILESTONE SKIN: " .. skin.name .. "!")
	SFX.atPlayer(player, "levelUp")
end

State.addXP = function(player, amount)
	if not player or not player.Parent or type(amount) ~= "number" or amount <= 0 then
		return
	end
	local level = State.level[player] or 1
	local xp = math.max(0, State.xp[player] or 0) + amount
	while xp >= State.xpNeed(level) do
		xp -= State.xpNeed(level)
		level += 1
		local reward = 60 + level * 20
		local stats = getStats(player)
		if stats and stats:FindFirstChild("Coins") then
			stats.Coins.Value += reward
		end
		notify(player, "LEVEL " .. level .. "! +" .. reward .. " COINS")
		SFX.atPlayer(player, "levelUp")
		if level % 5 == 0 then
			State.grantMilestoneSkin(player)
		end
	end
	State.level[player] = level
	State.xp[player] = xp
end

-- DAILY LOGIN REWARD ------------------------------------------
State.claimDaily = function(player)
	local day = math.floor(os.time() / 86400)
	local last = State.dailyDay[player] or 0
	if last == day then
		return
	end
	local streak = State.dailyStreak[player] or 0
	if last == day - 1 then
		streak += 1
	else
		streak = 1
	end
	State.dailyDay[player] = day
	State.dailyStreak[player] = streak
	local rewards = CONFIG.dailyRewards
	local reward = rewards[math.min(streak, #rewards)]
	local stats = getStats(player)
	if stats and stats:FindFirstChild("Coins") then
		stats.Coins.Value += reward
	end
	showMessage(player, "DAILY REWARD - DAY " .. streak .. " STREAK: +" .. reward .. " COINS", 4)
	SFX.atPlayer(player, "coin", 0.6)
	if savePlayer then
		savePlayer(player)
	end
end

-- (The old fixed 3-bounty system was replaced by the CHALLENGES +
-- ACHIEVEMENTS + TITLES block before BOOT, which defines State.noteSurvival,
-- State.trackStat, State.trackKill, claiming, the panel and titles.)

local function killZombie(zombie, player)
	if zombie.dead then
		return
	end
	zombie.dead = true
	State.totalKills += 1
	if zombie.finaleRush and State.finale then
		State.finale.runKills = (State.finale.runKills or 0) + 1
	end
	if zombie.special and cleanupBossSpecial then
		cleanupBossSpecial(zombie)
	end
	local position = zombie.model:GetPivot().Position
	State.zombieByModel[zombie.model] = nil
	popEffect(position)
	zombie.model:Destroy()

	-- Crafting materials can drop from kills (guaranteed bundle from bosses);
	-- see the CRAFTING + TRAPS block before BOOT.
	if State.craftingOnZombieKilled then
		State.craftingOnZombieKilled(zombie, player, position)
	end

	if zombie.variant == "bloater" then
		bloaterBurst(position)
	end

	if zombie.variant == "hivemother" and zombie.kind ~= "bunker" then
		-- Bursting her sacs releases a pair of crawlers where she fell.
		for index = 1, 2 do
			local angle = index * math.pi + math.random() * 0.6
			local burstPos = position + Vector3.new(math.cos(angle) * 2.4, 0, math.sin(angle) * 2.4)
			if zombie.kind == "interior" and zombie.building then
				local b = zombie.building
				burstPos = Vector3.new(
					math.clamp(burstPos.X, b.innerMinX + 1.2, b.innerMaxX - 1.2),
					0,
					math.clamp(burstPos.Z, b.innerMinZ + 1.2, b.innerMaxZ - 1.2)
				)
			end
			spawnZombieAt(burstPos, zombie.kind, zombie.building, "crawler")
		end
	end

	if player and player.Parent then
		local stats = getStats(player)
		if stats then
			local reward = zombie.coinValue or CONFIG.coinsPerKill
			if State.bloodMoon then
				reward *= 2
			end
			stats.Coins.Value += reward
			stats.Kills.Value += 1
			coinPopup(position, reward)

			-- XP; every 5 levels also unlocks a milestone skin.
			State.addXP(player, math.max(4, math.floor((zombie.coinValue or CONFIG.coinsPerKill) * 0.6)))

			-- Kill-streak bonuses (this life only; dying resets the count).
			State.lifeKills[player] = (State.lifeKills[player] or 0) + 1
			local tier = State.streakTier[player] or 0
			local nextBonus = CONFIG.streakBonuses[tier + 1]
			if nextBonus and State.lifeKills[player] >= nextBonus.kills then
				State.streakTier[player] = tier + 1
				stats.Coins.Value += nextBonus.coins
				notify(player, nextBonus.name .. "! " .. nextBonus.kills .. " KILLS - +" .. nextBonus.coins .. " COINS")
				SFX.atPlayer(player, "levelUp")
			end

			-- Daily / weekly challenges + achievements: kills, specials, bosses,
			-- infected animals and melee / throwable kills (see the CHALLENGES +
			-- ACHIEVEMENTS + TITLES block before BOOT).
			if State.trackKill then
				State.trackKill(player, zombie)
			end
		end
	end

	if zombie.isBoss and player and player.Parent and BOSS_INFO[zombie.variant] then
		local kills = State.bossKills[player]
		if not kills then
			kills = {}
			State.bossKills[player] = kills
		end
		kills[zombie.variant] = (kills[zombie.variant] or 0) + 1
		if savePlayer then
			task.spawn(function()
				savePlayer(player)
			end)
		end
	end

	if zombie.isBoss then
		if zombie.variant == "doctor" and onDoctorKilled then
			onDoctorKilled(zombie, player)
		elseif zombie.variant == "mech" and onMechKilled then
			onMechKilled(zombie, player)
		else
			announce(zombie.bossName .. " HAS FALLEN!")
		end
		return
	end

	if zombie.kind == "bunker" then
		return
	end
	if zombie.mechHorde then
		return
	end

	if zombie.variant ~= "crawler" and zombie.variant ~= "bloater" and zombie.variant ~= "hivemother"
		and math.random() < CONFIG.crawlerChance then
		spawnZombieAt(position, zombie.kind, zombie.building, "crawler")
	end

	table.insert(State.pendingRespawns, {
		at = os.clock() + CONFIG.respawnDelay,
		kind = zombie.kind,
		building = zombie.building,
	})
end

-- `quiet` is true for indirect damage (turret, barbed wire, molotov fire pool,
-- incendiary burn ticks) so only direct shots / swings / throws pop the hit
-- marker and the kill marker on that player's screen. `kind` records what
-- landed the hit ("melee" / "throw", or nil for shots and other damage) so
-- killZombie can credit melee and throwable kills for challenges.
local function damageZombie(zombie, amount, player, quiet, kind)
	if zombie.dead then
		return
	end
	if kind then
		zombie.lastHitKind = kind
	elseif player then
		zombie.lastHitKind = nil
	end
	if zombie.armor and amount > 0 then
		-- Armored Juggernauts shrug off part of every hit; show a rare plate ping.
		amount *= zombie.armor
		local now = os.clock()
		if now - (zombie.lastArmorPing or -10) > 1.2 then
			zombie.lastArmorPing = now
			floatingText(zombie.model:GetPivot().Position, "ARMOR", Color3.fromRGB(176, 198, 230))
		end
	end
	if zombie.damageBy and amount > 0 then
		local dealt = math.min(amount, math.max(0, zombie.hp))
		if player and dealt > 0 then
			zombie.damageBy[player] = (zombie.damageBy[player] or 0) + dealt
		end
	end
	-- Hit feedback: the client flashes the hitmarker on HitSeq changes and the
	-- red kill marker on KillSeq changes (see the client hit feedback section).
	if player and not quiet and amount > 0 and player.Parent then
		player:SetAttribute("HitSeq", (player:GetAttribute("HitSeq") or 0) + 1)
	end
	zombie.hp -= amount
	flashZombie(zombie)
	if zombie.bossBar then
		updateBossBar(zombie)
	end
	if zombie.specialFill then
		zombie.specialFill.Size = UDim2.fromScale(math.clamp(zombie.hp / zombie.maxHP, 0, 1), 1)
	end
	if zombie.hp <= 0 then
		if player and not quiet and player.Parent then
			player:SetAttribute("KillSeq", (player:GetAttribute("KillSeq") or 0) + 1)
		end
		-- The Mech's boss reward goes to whoever dealt the most damage to it,
		-- even if somebody else landed the final hit.
		local rewardPlayer = player
		if zombie.damageBy then
			local bestPlayer = nil
			local bestDamage = -1
			for candidate, totalDamage in pairs(zombie.damageBy) do
				if candidate and candidate.Parent then
					if totalDamage > bestDamage
						or (totalDamage == bestDamage and candidate == player) then
						bestPlayer = candidate
						bestDamage = totalDamage
					end
				end
			end
			if bestPlayer then
				rewardPlayer = bestPlayer
			end
		end
		killZombie(zombie, rewardPlayer)
	end
end

local function randRange(a, b)
	return a + math.random() * (b - a)
end

local function countZombies(kind)
	local count = 0
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead and zombie.kind == kind then
			count += 1
		end
	end
	return count
end

spawnZombieAt = function(position, kind, building, variant)
	variant = variant or "normal"
	local bossInfo = BOSS_INFO[variant]
	if not bossInfo and kind ~= "bunker" and countAliveZombies() >= CONFIG.hordeSafetyLimit then
		return nil
	end
	local interior = kind == "interior"
	local maxHP
	local speed
	local damage
	local coinValue

	if bossInfo then
		maxHP = bossInfo.hp
		speed = bossInfo.speed
		damage = bossInfo.damage
		coinValue = bossInfo.coins
	elseif variant == "brute" then
		maxHP = 150 + math.random(0, 30)
		speed = 5.2
		damage = 20
		coinValue = 30
	elseif variant == "runner" then
		maxHP = 40 + math.random(0, 15)
		speed = 12.8
		damage = 8
		coinValue = 15
	elseif variant == "crawler" then
		maxHP = CONFIG.crawlerHP
		speed = CONFIG.crawlerSpeed
		damage = CONFIG.crawlerDamage
		coinValue = CONFIG.crawlerCoins
	elseif variant == "sprinter" then
		maxHP = CONFIG.sprinterHP
		speed = CONFIG.sprinterSpeed
		damage = CONFIG.sprinterDamage
		coinValue = CONFIG.sprinterCoins
	elseif variant == "spitter" then
		maxHP = CONFIG.spitterHP
		speed = CONFIG.spitterSpeed
		damage = CONFIG.spitterDamage
		coinValue = CONFIG.spitterCoins
	elseif variant == "bloater" then
		maxHP = CONFIG.bloaterHP + math.random(0, 20)
		speed = CONFIG.bloaterSpeed
		damage = CONFIG.bloaterDamage
		coinValue = CONFIG.bloaterCoins
	elseif variant == "stalker" then
		maxHP = CONFIG.stalkerHP + math.random(0, 8)
		speed = CONFIG.stalkerSpeed
		damage = CONFIG.stalkerDamage
		coinValue = CONFIG.stalkerCoins
	elseif variant == "juggernaut" then
		maxHP = CONFIG.juggernautHP + math.random(0, 40)
		speed = CONFIG.juggernautSpeed
		damage = CONFIG.juggernautDamage
		coinValue = CONFIG.juggernautCoins
	elseif variant == "hivemother" then
		maxHP = CONFIG.hiveMotherHP + math.random(0, 30)
		speed = CONFIG.hiveMotherSpeed
		damage = CONFIG.hiveMotherDamage
		coinValue = CONFIG.hiveMotherCoins
	elseif variant == "dog" then
		maxHP = CONFIG.dogHP + math.random(0, CONFIG.dogHPBonus)
		speed = CONFIG.dogSpeed
		damage = CONFIG.dogDamage
		coinValue = CONFIG.dogCoins
	elseif variant == "crow" then
		maxHP = CONFIG.crowHP + math.random(0, CONFIG.crowHPBonus)
		speed = CONFIG.crowSpeed
		damage = CONFIG.crowDamage
		coinValue = CONFIG.crowCoins
	else
		maxHP = (interior and CONFIG.interiorHP or CONFIG.ambientHP)
			+ math.random(0, interior and CONFIG.interiorHPBonus or CONFIG.ambientHPBonus)
		speed = interior and CONFIG.interiorSpeed or CONFIG.ambientSpeed
		damage = interior and CONFIG.interiorDamage or CONFIG.ambientDamage
		coinValue = CONFIG.coinsPerKill
	end

	-- v67: global slow-down for every zombie type (interior, ambient, dogs,
	-- bosses and the Doctor); boss charge dashes below are trimmed to match.
	speed *= CONFIG.zombieSpeedMultiplier

	local model, torso, parts, colors, anim = buildZombieModel(variant)
	local pivotHeight
	if bossInfo then
		pivotHeight = bossInfo.baseY
	elseif variant == "crawler" then
		pivotHeight = interior and 0.7 or 0.4
	elseif variant == "bloater" then
		pivotHeight = interior and 3.1 or 2.8
	elseif variant == "juggernaut" then
		pivotHeight = interior and 3.2 or 2.9
	elseif variant == "hivemother" then
		pivotHeight = interior and 3.1 or 2.8
	elseif variant == "dog" then
		pivotHeight = 1.55
	elseif variant == "crow" then
		pivotHeight = 18
	else
		pivotHeight = interior and 2.9 or 2.6
	end
	local baseY = pivotHeight
	if kind == "bunker" then
		baseY += BUNKER.floorY
	end
	local floorY = baseY - pivotHeight
	local animScale = 1
	if bossInfo then
		animScale = variant == "doctor" and 0.75 or (variant == "mech" and 0.4 or 0.55)
	elseif variant == "crawler" then
		animScale = 1.15
	elseif variant == "brute" then
		animScale = 0.75
	elseif variant == "juggernaut" then
		animScale = 0.62
	elseif variant == "hivemother" then
		animScale = 0.8
	end
	model.Parent = workspace
	model:SetAttribute("Zombie", true)
	model:PivotTo(CFrame.new(position.X, baseY, position.Z))

	local zombie = {
		model = model,
		torso = torso,
		parts = parts,
		colors = colors,
		anim = anim,
		animScale = animScale,
		walkPhase = math.random() * 6.28,
		walkBlend = 0,
		-- v63: every zombie picks which arm reaches and which leg drags (plus a
		-- phase seed for the body roll), so a crowd shambles unevenly.
		gaitReach = math.random() < 0.5 and -1 or 1,
		gaitSeed = math.random() * 6.28,
		attackAt = -10,
		floorY = floorY,
		special = nil,
		nextAbility = nil,
		hp = maxHP,
		maxHP = maxHP,
		speed = speed,
		kind = kind,
		variant = variant,
		building = building,
		damage = damage,
		coinValue = coinValue,
		baseY = baseY,
		isBoss = bossInfo ~= nil,
		bossName = bossInfo and bossInfo.name or nil,
		structureDamage = bossInfo and (variant == "mech" and 80 or 40)
			or (variant == "juggernaut" and CONFIG.juggernautStructureDamage)
			or nil,
		armor = variant == "juggernaut" and CONFIG.juggernautArmor or nil,
		brood = variant == "hivemother" and {} or nil,
		nextSummon = variant == "hivemother" and 0 or nil,
		sprintSpeed = variant == "sprinter" and CONFIG.sprinterBurstSpeed * CONFIG.zombieSpeedMultiplier or nil,
		nextSprint = 0,
		sprintUntil = 0,
		lastSpit = 0,
		lastAttack = 0,
		wireTick = 0,
		wanderTarget = nil,
		wanderAt = 0,
		bobSeed = math.random() * 100,
		dead = false,
		-- Only the Zombie Mech tracks damage per player (for its top-damage reward).
		damageBy = variant == "mech" and {} or nil,
	}
	-- Infected dogs (ground lungers) and crows (sky circling swoopers) keep
	-- their own small state tables; their custom movement lives in the
	-- "INFECTED ANIMALS" block before BOOT (State.updateCrow / State.animateDog).
	if variant == "crow" then
		zombie.crow = true
		zombie.crowPhase = "circle"
		zombie.crowTarget = nil
		zombie.crowAngle = math.random() * math.pi * 2
		zombie.crowRadius = 11 + math.random() * 6
		zombie.crowAlt = 16 + math.random() * 4
		zombie.crowFlap = math.random() * 6.28
		zombie.crowHome = Vector3.new(position.X, 0, position.Z)
		-- v67: crows wait longer before their first dive (was 2.6 + 0-3s).
	zombie.nextDiveAt = os.clock() + 4.5 + math.random() * 4.5
		zombie.lastScreech = -10
	elseif variant == "dog" then
		zombie.dog = true
		zombie.nextLungeAt = os.clock() + 1.2 + math.random() * 2
		zombie.lungeUntil = 0
		zombie.wagSeed = math.random() * 6.28
		zombie.lastSnarl = -10
	end
	-- New Strain cycles (after the infection has been ended once) make regular
	-- zombies tougher; bosses keep their hand-tuned health.
	if State.finaleStrainMul then
		local strainMul = State.finaleStrainMul(variant)
		if strainMul > 1 then
			zombie.maxHP = math.floor(zombie.maxHP * strainMul + 0.5)
			zombie.hp = zombie.maxHP
		end
	end
	table.insert(State.zombies, zombie)
	State.zombieByModel[model] = zombie
	if bossInfo and variant ~= "mech" then
		attachBossBar(zombie)
	end
	if (variant == "juggernaut" or variant == "hivemother") and torso then
		-- Small overhead health bar so the two special mutants are easy to read.
		local barColor = variant == "juggernaut" and Color3.fromRGB(150, 180, 235) or Color3.fromRGB(140, 232, 110)
		local barName = variant == "juggernaut" and "ARMORED JUGGERNAUT" or "HIVE MOTHER"
		local gui = Instance.new("BillboardGui")
		gui.Name = "SpecialHealthBar"
		gui.Size = UDim2.fromOffset(104, 26)
		gui.StudsOffset = variant == "juggernaut" and Vector3.new(0, 3.0, 0) or Vector3.new(0, 2.6, 0)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 80
		gui.Adornee = torso
		gui.Parent = torso

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 0.42, 0)
		nameLabel.Position = UDim2.fromScale(0, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Font = Enum.Font.GothamBlack
		nameLabel.TextScaled = true
		nameLabel.TextColor3 = barColor
		nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		nameLabel.TextStrokeTransparency = 0.25
		nameLabel.Text = barName
		nameLabel.Parent = gui
		local nameLimit = Instance.new("UITextSizeConstraint")
		nameLimit.MaxTextSize = 9
		nameLimit.Parent = nameLabel

		local back = Instance.new("Frame")
		back.Name = "HealthBack"
		back.Size = UDim2.new(1, 0, 0.34, 0)
		back.Position = UDim2.fromScale(0, 0.54)
		back.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
		back.BackgroundTransparency = 0.2
		back.BorderSizePixel = 0
		back.Parent = gui
		local backCorner = Instance.new("UICorner")
		backCorner.CornerRadius = UDim.new(0, 4)
		backCorner.Parent = back

		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = barColor
		fill.BorderSizePixel = 0
		fill.Parent = back
		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(0, 4)
		fillCorner.Parent = fill

		zombie.specialFill = fill
	end
	return zombie
end

local function randomInteriorPoint(building)
	for _ = 1, 8 do
		local point = Vector3.new(
			randRange(building.innerMinX + 1, building.innerMaxX - 1),
			0,
			randRange(building.innerMinZ + 1, building.innerMaxZ - 1)
		)
		local tooClose = false
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - point).Magnitude < 5 then
				tooClose = true
				break
			end
		end
		if not tooClose then
			return point
		end
	end
	return Vector3.new(
		randRange(building.innerMinX + 1, building.innerMaxX - 1),
		0,
		randRange(building.innerMinZ + 1, building.innerMaxZ - 1)
	)
end

local function randomCommonVariant(isNight)
	local roll = math.random()
	if State.bloodMoon then
		if roll < 0.24 then
			return "stalker"
		elseif roll < 0.34 then
			return "sprinter"
		elseif roll < 0.42 then
			return "spitter"
		elseif roll < 0.50 then
			return "bloater"
		elseif roll < 0.57 then
			return "juggernaut"
		elseif roll < 0.63 then
			return "hivemother"
		end
		return "normal"
	end
	if isNight then
		if roll < 0.18 then
			return "stalker"
		elseif roll < 0.27 then
			return "sprinter"
		elseif roll < 0.34 then
			return "spitter"
		elseif roll < 0.42 then
			return "bloater"
		elseif roll < 0.48 then
			return "juggernaut"
		elseif roll < 0.53 then
			return "hivemother"
		end
		return "normal"
	end
	if roll < 0.10 then
		return "sprinter"
	elseif roll < 0.19 then
		return "spitter"
	elseif roll < 0.27 then
		return "bloater"
	elseif roll < 0.32 then
		return "stalker"
	elseif roll < 0.36 then
		return "juggernaut"
	elseif roll < 0.40 then
		return "hivemother"
	end
	return "normal"
end

local function nearestPlayerDistance(position)
	local nearest = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local distance = (root.Position - position).Magnitude
			if distance < nearest then
				nearest = distance
			end
		end
	end
	return nearest
end

local function spawnInteriorOne(building)
	local variant
	if building.mutant then
		variant = math.random() < 0.45 and "brute" or "runner"
	else
		variant = randomCommonVariant(State.phase == "night")
	end

	local zombie = spawnZombieAt(randomInteriorPoint(building), "interior", building, variant)
	return zombie ~= nil
end

local function spawnInteriorBatch(building, count)
	local spawned = 0
	for _ = 1, count do
		if spawnInteriorOne(building) then
			spawned += 1
		else
			break
		end
	end
	return spawned
end

local function nearestPlayerToBuilding(building)
	local nearest = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local dx = root.Position.X - building.cx
			local dz = root.Position.Z - building.cz
			local distance = math.sqrt(dx * dx + dz * dz)
			if distance < nearest then
				nearest = distance
			end
		end
	end
	return nearest
end

local function isOutdoorClear(position)
	if position.X < MAP.minX + 8 or position.X > MAP.maxX - 8
		or position.Z < MAP.minZ + 8 or position.Z > MAP.maxZ - 8 then
		return false
	end
	if insideBuilding(position) then
		return false
	end
	if position.X > -70 and position.X < 70 and position.Z > -118 and position.Z < -20 then
		return false
	end
	-- lake south-west of the church
	if position.X > -196 and position.X < -136 and position.Z > -234 and position.Z < -192 then
		return false
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - position).Magnitude < 26 then
			return false
		end
	end
	return true
end

local function randomOutdoorPoint()
	if #State.buildings > 0 then
		for _ = 1, 10 do
			local building = State.buildings[math.random(#State.buildings)]
			local side = math.random(4)
			local x, z
			if side == 1 then
				x = randRange(building.minX, building.maxX)
				z = building.maxZ + randRange(7, 22)
			elseif side == 2 then
				x = randRange(building.minX, building.maxX)
				z = building.minZ - randRange(7, 22)
			elseif side == 3 then
				x = building.minX - randRange(7, 22)
				z = randRange(building.minZ, building.maxZ)
			else
				x = building.maxX + randRange(7, 22)
				z = randRange(building.minZ, building.maxZ)
			end
			local point = Vector3.new(x, 0, z)
			if isOutdoorClear(point) then
				return point
			end
		end
	end

	for _ = 1, 60 do
		local point = Vector3.new(
			math.random(MAP.minX + 10, MAP.maxX - 10),
			0,
			math.random(MAP.minZ + 10, MAP.maxZ - 10)
		)
		if isOutdoorClear(point) then
			return point
		end
	end
	local base = State.spawnPoints[math.random(#State.spawnPoints)]
	return Vector3.new(base.X + math.random(-10, 10), 0, base.Z + math.random(-10, 10))
end

-- v67: crows stay away until the longest active run has survived
-- CONFIG.crowStartSeconds (5 minutes). Run timers reset on death / lobby.
State.crowSpawnUnlocked = function()
	for _, player in ipairs(Players:GetPlayers()) do
		local startedAt = State.survivalStart[player]
		if startedAt and os.clock() - startedAt >= CONFIG.crowStartSeconds then
			return true
		end
	end
	return false
end

local function spawnAmbientZombie()
	local point = randomOutdoorPoint()
	-- Infected animals: fast dog packs and small flocks of crows. Both are a
	-- little more common at night, during Blood Moons, and near their home
	-- landmarks (Rotten Roost Farm for crows, K9 Kennel for dogs).
	local night = State.phase == "night"
	local dogChance = night and 0.09 or 0.06
	local crowChance = night and 0.10 or 0.07
	if State.bloodMoon then
		dogChance += 0.03
		crowChance += 0.04
	end
	if State.dogKennel and Vector3.new(point.X - State.dogKennel.X, 0, point.Z - State.dogKennel.Z).Magnitude < 78 then
		dogChance += 0.24
	end
	-- v67: crows only unlock once the longest active run has passed 5 minutes;
	-- before that their roll is zero, so the Roost Farm bonus stays off too.
	if State.crowSpawnUnlocked() then
		if State.crowFarm and Vector3.new(point.X - State.crowFarm.X, 0, point.Z - State.crowFarm.Z).Magnitude < 78 then
			crowChance += 0.22
		end
	else
		crowChance = 0
	end
	local animalRoll = math.random()
	if animalRoll < dogChance then
		spawnZombieAt(point, "ambient", nil, "dog")
		if math.random() < 0.35 then
			local second = Vector3.new(point.X + math.random(-4, 4), 0, point.Z + math.random(-4, 4))
			if not insideBuilding(second) then
				spawnZombieAt(second, "ambient", nil, "dog")
			end
		end
		return
	elseif animalRoll < dogChance + crowChance then
		-- v67: smaller crow flocks (1-2 instead of 1-3).
		for _ = 1, math.random(1, 2) do
			spawnZombieAt(point, "ambient", nil, "crow")
		end
		return
	end
	local variant = "normal"
	if State.hospitalCenter then
		local flat = Vector3.new(point.X - State.hospitalCenter.X, 0, point.Z - State.hospitalCenter.Z)
		if flat.Magnitude < 85 and math.random() < 0.6 then
			local mutantRoll = math.random()
			if mutantRoll < 0.12 then
				variant = "juggernaut"
			elseif mutantRoll < 0.22 then
				variant = "hivemother"
			else
				variant = math.random() < 0.45 and "brute" or "runner"
			end
		else
			variant = randomCommonVariant(State.phase == "night")
		end
	else
		variant = randomCommonVariant(State.phase == "night")
	end
	spawnZombieAt(point, "ambient", nil, variant)
end

local function spawnBoss(variant)
	local info = BOSS_INFO[variant]
	if not info then
		return nil
	end
	local boss = spawnZombieAt(Vector3.new(0, 0, 15), "ambient", nil, variant)
	if boss then
		popEffect(boss.model:GetPivot().Position)
		SFX.bossRoar(boss.model:GetPivot().Position, variant == "boss3")
		announce(info.name .. " HAS ARRIVED AT THE FORT GATE")
	end
	return boss
end

----------------------------------------------------------------
-- ZOMBIE MECH (super boss at 1,000+ kills)
----------------------------------------------------------------
local spawnMechBoss
local spawnMechHorde
local onMechPresenceChanged
do
	local MECH_MUSIC_ID = "rbxassetid://128007000574959"
	local MECH_ASSIST_COINS = 1000
	local MECH_HORDE_LIMIT = 96
	local MECH_HORDE_MIX = {
		{ variant = "normal", count = 3 },
		{ variant = "sprinter", count = 2 },
		{ variant = "stalker", count = 1 },
		{ variant = "spitter", count = 1 },
		{ variant = "bloater", count = 1 },
		{ variant = "brute", count = 1 },
		{ variant = "runner", count = 1 },
	}
	local HORDE_FIRST_MIN = 5
	local HORDE_FIRST_MAX = 8

	local function countMechHorde()
		local count = 0
		for _, zombie in ipairs(State.zombies) do
			if not zombie.dead and zombie.mechHorde then
				count += 1
			end
		end
		return count
	end

	local function pickHordeSpawnPoint(center)
		for _ = 1, 28 do
			local angle = math.random() * math.pi * 2
			local radius = randRange(13, 36)
			local x = center.X + math.cos(angle) * radius
			local z = center.Z + math.sin(angle) * radius
			local point = Vector3.new(x, 0, z)
			if x > MAP.minX + 10 and x < MAP.maxX - 10 and z > MAP.minZ + 10 and z < MAP.maxZ - 10
				and not insideBase(point) and not insideBuilding(point) then
				return point
			end
		end
		for _ = 1, 20 do
			local point = Vector3.new(randRange(-24, 24), 0, randRange(20, 46))
			if not insideBase(point) and not insideBuilding(point) then
				return point
			end
		end
		return Vector3.new(0, 0, 28)
	end

	spawnMechBoss = function()
		if State.mech and not State.mech.dead then
			return false
		end
		local mech = spawnZombieAt(Vector3.new(0, 0, 15), "ambient", nil, "mech")
		if not mech then
			return false
		end
		State.mech = mech
		mech.nextHordeAt = os.clock() + randRange(HORDE_FIRST_MIN, HORDE_FIRST_MAX)
		local music = Instance.new("Sound")
		music.Name = "ZombieMechBossMusic"
		music.SoundId = MECH_MUSIC_ID
		music.Looped = true
		music.Volume = 0.9 * SFX.masterGain
		music.Parent = workspace
		music:Play()
		mech.music = music
		if onMechPresenceChanged then
			onMechPresenceChanged(true)
		end
		popEffect(mech.model:GetPivot().Position - Vector3.new(0, 30, 0))
		SFX.bossRoar(mech.model:GetPivot().Position, true)
		announce("THE ZOMBIE MECH HAS RISEN - FOG CLOSES IN")
		return true
	end

	spawnMechHorde = function(mech)
		local room = MECH_HORDE_LIMIT - countMechHorde()
		if room <= 0 then
			return 0
		end
		local pool = {}
		for _, entry in ipairs(MECH_HORDE_MIX) do
			for _ = 1, entry.count do
				table.insert(pool, entry.variant)
			end
		end
		for index = #pool, 2, -1 do
			local swapIndex = math.random(index)
			pool[index], pool[swapIndex] = pool[swapIndex], pool[index]
		end
		local center = mech.model:GetPivot().Position
		local spawned = 0
		for index = 1, math.min(#pool, room) do
			if countAliveZombies() >= CONFIG.hordeSafetyLimit then
				break
			end
			local minion = spawnZombieAt(pickHordeSpawnPoint(center), "ambient", nil, pool[index])
			if minion then
				minion.mechHorde = true
				spawned += 1
				popEffect(minion.model:GetPivot().Position)
			end
		end
		return spawned
	end

	onMechKilled = function(mech, killer)
		State.mech = nil
		if mech.music then
			mech.music:Stop()
			mech.music:Destroy()
			mech.music = nil
		end
		if onMechPresenceChanged then
			onMechPresenceChanged(false)
		end
		local killerName = killer and killer.Parent and killer.DisplayName or "A SURVIVOR"
		announce("THE ZOMBIE MECH HAS BEEN DESTROYED - " .. killerName .. " CLAIMED THE MECH CORE!")
		if killer and killer.Parent then
			local reward = mech.coinValue or 5000
			if State.bloodMoon then
				reward *= 2
			end
			State.ownedSkins[killer] = State.ownedSkins[killer] or {}
			local firstCore = not State.ownedSkins[killer].mech
			State.ownedSkins[killer].mech = true
			State.skin[killer] = "mech"
			if equipWeapon then
				equipWeapon(killer, State.weapon[killer] or "pistol")
			end
			local coreSkin = SKIN_BY_ID.mech
			local character = killer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				floatingText(
					root.Position,
					firstCore and "MECH CORE UNLOCKED!" or "MECH CORE RE-EQUIPPED!",
					coreSkin.labelColor
				)
				if firstCore then
					SFX.levelUp(root.Position)
				end
			end
			local topDamage = mech.damageBy and mech.damageBy[killer] or 0
			local damageLine = topDamage > 0
					and ("\nTOP DAMAGE: " .. math.floor(topDamage + 0.5))
				or ""
			if firstCore then
				showMessage(
					killer,
					"ZOMBIE MECH DESTROYED - +" .. reward .. " COINS\nMECH CORE SKIN UNLOCKED AND EQUIPPED!"
						.. damageLine,
					4.5
				)
			else
				showMessage(
					killer,
					"ZOMBIE MECH DESTROYED - +" .. reward .. " COINS\nMECH CORE SKIN RE-EQUIPPED!"
						.. damageLine,
					3.5
				)
			end
		end

		-- Everyone else who chipped in at least 1 real damage gets a 1,000-coin
		-- assist payout. The MECH CORE skin stays exclusive to the top damage player.
		if mech.damageBy then
			local assistCoins = MECH_ASSIST_COINS
			if State.bloodMoon then
				assistCoins *= 2
			end
			for contributor, dealt in pairs(mech.damageBy) do
				if contributor ~= killer and contributor.Parent and dealt > 0 then
					local stats = getStats(contributor)
					if stats then
						stats.Coins.Value += assistCoins
						local cCharacter = contributor.Character
						local cRoot = cCharacter and cCharacter:FindFirstChild("HumanoidRootPart")
						if cRoot then
							coinPopup(cRoot.Position, assistCoins)
							SFX.coin(cRoot.Position, 0.6)
						end
						showMessage(
							contributor,
							"ZOMBIE MECH ASSIST - +" .. assistCoins .. " COINS",
							3
						)
					end
				end
			end
		end

		-- v49: the wrecked Mech always carries a CURE CORE, which unlocks the
		-- "END THE INFECTION" finale (see the finale block before BOOT).
		if State.finaleOnMechKilled then
			State.finaleOnMechKilled(mech, killer)
		end
	end
end

----------------------------------------------------------------
-- BUNKER + THE DOCTOR
----------------------------------------------------------------
local isInBunker
local updateDoctorAbilities
local updateBunkerEncounter
do
	isInBunker = function(position)
	return position.Y < -40
		and math.abs(position.X - BUNKER.cx) <= BUNKER.halfX + 2
		and math.abs(position.Z - BUNKER.cz) <= BUNKER.halfZ + 2
end

local function getBunkerPlayers()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root and isInBunker(root.Position) then
			table.insert(list, player)
		end
	end
	return list
end

local function countBunkerMinions()
	local count = 0
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead and zombie.kind == "bunker" and zombie.variant ~= "doctor" then
			count += 1
		end
	end
	return count
end

local function randomBunkerSpawnPoint(playersIn, doctor)
	local doctorPosition = doctor.model:GetPivot().Position
	for _ = 1, 16 do
		local point = Vector3.new(
			math.random(BUNKER.minX + 3, BUNKER.maxX - 3),
			0,
			math.random(-276, -246)
		)
		local clear = true
		for _, player in ipairs(playersIn) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and (Vector3.new(root.Position.X, 0, root.Position.Z) - point).Magnitude < 9 then
				clear = false
				break
			end
		end
		if clear and (Vector3.new(doctorPosition.X, 0, doctorPosition.Z) - point).Magnitude > 5 then
			return point
		end
	end
	return Vector3.new(doctorPosition.X + math.random(-8, 8), 0, doctorPosition.Z + 8)
end

local function spawnBunkerMinion(variant, position)
	local minion = spawnZombieAt(position, "bunker", nil, variant)
	if minion then
		minion.summoned = true
		popEffect(minion.model:GetPivot().Position)
	end
	return minion
end

local function blindBunkerPlayers(doctor)
	local playersIn = getBunkerPlayers()
	if #playersIn == 0 then
		return
	end
	local position = doctor.model:GetPivot().Position + Vector3.new(0, 3.2, 0)
	local flash = newPart({
		Name = "DoctorFlash",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2.5, 2.5, 2.5),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(240, 250, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.08,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	local light = Instance.new("PointLight")
	light.Brightness = 7
	light.Range = 45
	light.Color = Color3.fromRGB(235, 245, 255)
	light.Parent = flash
	TweenService:Create(flash, TweenInfo.new(0.45, Enum.EasingStyle.Quad), {
		Size = Vector3.new(28, 28, 28),
		Transparency = 1,
	}):Play()
	task.delay(0.5, function()
		flash:Destroy()
	end)
	for _, player in ipairs(playersIn) do
		blindPlayer(player, BUNKER.blindDuration)
	end
end

updateDoctorAbilities = function(doctor, now)
	if not doctor.bunkerInit then
		doctor.bunkerInit = true
		doctor.nextBlind = now + BUNKER.firstBlind
		doctor.nextSummon = now + BUNKER.firstSummon
	end

	if now >= (doctor.nextSummon or 0) then
		doctor.nextSummon = now + BUNKER.summonInterval
		local playersIn = getBunkerPlayers()
		if #playersIn > 0 and countBunkerMinions() < BUNKER.maxMinions then
			local variant = math.random() < 0.5 and "runner" or "brute"
			local minion = spawnBunkerMinion(variant, randomBunkerSpawnPoint(playersIn, doctor))
			if minion then
				for _, player in ipairs(playersIn) do
					notify(player, "THE DOCTOR SUMMONS A MUTANT!")
				end
			end
		end
	end

	if now >= (doctor.nextBlind or 0) then
		local playersIn = getBunkerPlayers()
		if #playersIn > 0 then
			doctor.nextBlind = now + BUNKER.blindInterval
			blindBunkerPlayers(doctor)
		else
			doctor.nextBlind = now + 2
		end
	end
end

local function startBunkerEncounter(now)
	local bunker = State.bunker
	if bunker.active then
		return
	end
	local doctor = spawnZombieAt(BUNKER.doctorSpawn, "bunker", nil, "doctor")
	if not doctor then
		return
	end
	doctor.isDoctor = true
	bunker.active = true
	bunker.doctor = doctor
	bunker.lastPlayerSeen = now
	popEffect(doctor.model:GetPivot().Position)
	SFX.bossRoar(doctor.model:GetPivot().Position, false)
	for _, player in ipairs(getBunkerPlayers()) do
		showMessage(player, "THE DOCTOR WILL SEE YOU NOW", 3.5)
	end
end

local function stopBunkerEncounter(cooldown)
	local bunker = State.bunker
	bunker.active = false
	bunker.doctor = nil
	bunker.cooldownUntil = os.clock() + (cooldown or 5)
	for index = #State.zombies, 1, -1 do
		local zombie = State.zombies[index]
		if not zombie.dead and zombie.kind == "bunker" then
			if zombie.special and cleanupBossSpecial then
				cleanupBossSpecial(zombie)
			end
			zombie.dead = true
			State.zombieByModel[zombie.model] = nil
			zombie.model:Destroy()
			table.remove(State.zombies, index)
		end
	end
end

updateBunkerEncounter = function(now)
	local bunker = State.bunker
	local playersIn = getBunkerPlayers()
	local count = #playersIn
	if count > 0 then
		bunker.lastPlayerSeen = now
	end
	if not bunker.active then
		if count > 0 and now >= (bunker.cooldownUntil or 0) then
			startBunkerEncounter(now)
		end
		return
	end
	if not bunker.doctor or bunker.doctor.dead then
		bunker.active = false
		bunker.doctor = nil
		return
	end
	if count == 0 and now - (bunker.lastPlayerSeen or 0) > 4 then
		stopBunkerEncounter(5)
	end
end

onDoctorKilled = function(doctor, killer)
	local bunker = State.bunker
	bunker.active = false
	bunker.doctor = nil
	bunker.cooldownUntil = os.clock() + BUNKER.respawnDelay
	announce("THE DOCTOR HAS BEEN DEFEATED!")
	for index = #State.zombies, 1, -1 do
		local zombie = State.zombies[index]
		if not zombie.dead and zombie.kind == "bunker" and zombie.variant ~= "doctor" then
			killZombie(zombie, killer)
		end
	end
	if killer and killer.Parent then
		notify(killer, "BUNKER CLEARED - THE DOCTOR DROPPED " .. (doctor.coinValue or 1000) .. " COINS")
	end
end
end

----------------------------------------------------------------
-- ZOMBIE ANIMATION + BOSS SPECIAL MOVES
----------------------------------------------------------------
local animateZombie
local updateBossSpecial
do
	local MECH_POISON = {
		circles = 18,
		radius = CONFIG.poisonRadius,
		minSpacing = 12.5,
		windup = 3.2,
		openTime = 0.55,
		extendTime = 0.65,
		ballInterval = 0.075,
		ballFlightMin = 0.5,
		ballFlightMax = 0.9,
		cooldownMin = 17,
		cooldownMax = 23,
		recover = 0.8,
	}
	local MECH_HORDE_MOVE = {
		windup = 1.7,
		recover = 0.75,
		cooldownMin = 22,
		cooldownMax = 28,
	}
	local MECH_STOMP = {
		windup = 0.55,
		steps = 3,
		stepInterval = 1.8,
		warnTime = 0.55,
		speed = 3.2,
		radius = 8,
		damage = 15,
		recover = 0.8,
		cooldownMin = 10,
		cooldownMax = 14,
	}
	local TUBE_ROT = CFrame.Angles(0, 0, math.rad(90))
	local function smooth01(t)
		t = math.clamp(t, 0, 1)
		return t * t * (3 - 2 * t)
	end

	cleanupBossSpecial = function(zombie)
		local special = zombie.special
		if not special then
			return
		end
		if special.telegraph then
			special.telegraph:Destroy()
		end
		if special.telegraphs then
			for _, part in ipairs(special.telegraphs) do
				part:Destroy()
			end
		end
		if special.tubeParts then
			for _, entry in ipairs(special.tubeParts) do
				entry.part:Destroy()
			end
		end
		if special.targets then
			for _, target in ipairs(special.targets) do
				if target.circle then
					target.circle:Destroy()
				end
			end
		end
		if special.pendingStep and special.pendingStep.circle then
			special.pendingStep.circle:Destroy()
		end
		if special.light then
			special.light:Destroy()
		end
		zombie.special = nil
	end

	-- v63: per-variant shamble feel. hunch/roll are radians applied to the
	-- whole body while walking; reach is the forward angle of the reaching arm
	-- before animScale; stride is the normal leg swing; twist splays arms and
	-- turns the dragging foot outward; bounce is a small step-synced lift.
	State.zombieGait = {
		normal = { hunch = 0.17, roll = 0.105, reach = 1.05, stride = 0.5, twist = 0.12, bounce = 0.08 },
		sprinter = { hunch = 0.15, roll = 0.12, reach = 1.0, stride = 0.54, twist = 0.14, bounce = 0.1 },
		runner = { hunch = 0.14, roll = 0.13, reach = 0.92, stride = 0.56, twist = 0.16, bounce = 0.1 },
		crawler = { hunch = 0.03, roll = 0.14, reach = 0.14, stride = 0.5, twist = 0, bounce = 0.04, crawl = true },
		brute = { hunch = 0.2, roll = 0.1, reach = 1.08, stride = 0.48, twist = 0.14, bounce = 0.09 },
		spitter = { hunch = 0.15, roll = 0.09, reach = 1.0, stride = 0.46, twist = 0.12, bounce = 0.07 },
		bloater = { hunch = 0.12, roll = 0.13, reach = 0.78, stride = 0.42, twist = 0.26, bounce = 0.09 },
		stalker = { hunch = 0.16, roll = 0.07, reach = 1.15, stride = 0.5, twist = 0.08, bounce = 0.06 },
		juggernaut = { hunch = 0.18, roll = 0.11, reach = 0.85, stride = 0.42, twist = 0.16, bounce = 0.1 },
		hivemother = { hunch = 0.12, roll = 0.11, reach = 1.0, stride = 0.46, twist = 0.13, bounce = 0.08 },
		boss1 = { hunch = 0.16, roll = 0.09, reach = 0.9, stride = 0.48, twist = 0.14, bounce = 0.1 },
		boss2 = { hunch = 0.14, roll = 0.11, reach = 1.0, stride = 0.5, twist = 0.12, bounce = 0.09 },
		boss3 = { hunch = 0.15, roll = 0.1, reach = 0.95, stride = 0.46, twist = 0.15, bounce = 0.1 },
		doctor = { hunch = 0.16, roll = 0.09, reach = 0.95, stride = 0.5, twist = 0.12, bounce = 0.08 },
		mech = { hunch = 0.045, roll = 0.03, reach = 0.42, stride = 0.5, twist = 0.05, bounce = 0.05 },
		-- Dogs use State.animateDog; this profile only keeps stunned dogs' legs
		-- near their old swing (animateZombie runs while a dog is in a trap).
		dog = { hunch = 0, roll = 0, reach = 0, stride = 0.55, twist = 0, bounce = 0 },
	}

	-- v63: body shamble offset for walking humanoid zombies. The whole model
	-- leans forward (hunch) and rolls side to side with the uneven stride,
	-- pivoting around a point at foot level so the feet stay planted; a small
	-- bounce peaks once per step. `blend` is walkBlend (0 idle .. 1 walking).
	State.zombieShamble = function(zombie, blend)
		blend = math.clamp(blend or 0, 0, 1)
		if blend <= 0.001 then
			return CFrame.identity
		end
		local profile = State.zombieGait[zombie.variant or "normal"] or State.zombieGait.normal
		local legs = math.max(1, (zombie.baseY or 2.6) - (zombie.floorY or 0))
		local phase = zombie.walkPhase or 0
		local seed = zombie.gaitSeed or 0
		local hunch = profile.hunch * blend
		local roll = math.sin(phase + seed) * profile.roll * blend
		local bounce = math.abs(math.sin(phase + seed * 0.5)) * profile.bounce * blend
		return CFrame.new(0, -legs + bounce, 0) * CFrame.Angles(-hunch, 0, roll) * CFrame.new(0, legs, 0)
	end

	-- v63: stand a walking zombie back upright once it stops (or starts a boss
	-- special / gets stunned), so a mid-stride side roll never freezes in place.
	State.zombieStandUpright = function(zombie)
		if not zombie.shambleLean then
			return
		end
		zombie.shambleLean = nil
		if not zombie.model or not zombie.model.Parent then
			return
		end
		local pivot = zombie.model:GetPivot()
		local dir = pivot.LookVector
		local flat = Vector3.new(dir.X, 0, dir.Z)
		if flat.Magnitude < 0.01 then
			flat = Vector3.new(0, 0, -1)
		else
			flat = flat.Unit
		end
		local basePos = Vector3.new(pivot.Position.X, zombie.baseY or pivot.Position.Y, pivot.Position.Z)
		zombie.model:PivotTo(CFrame.lookAt(basePos, basePos + flat))
	end

	animateZombie = function(zombie, now, delta, moving)
		local anim = zombie.anim
		if not anim or #anim == 0 then
			return
		end

		local special = zombie.special
		local blend = zombie.walkBlend or 0
		blend += ((moving and 1 or 0) - blend) * math.min(1, delta * 9)
		zombie.walkBlend = blend

		local phase = zombie.walkPhase or 0
		if moving then
			phase += delta * (5 + (zombie.speed or 6) * 0.75)
		else
			phase += delta * 1.4
		end
		zombie.walkPhase = phase

		local scale = zombie.animScale or 1
		local attackAge = now - (zombie.attackAt or -10)
		local attackSwing = 0
		if attackAge >= 0 and attackAge < 0.32 then
			attackSwing = math.sin((attackAge / 0.32) * math.pi) * 1.25
		end

		local armOverride = nil
		local armLeftOverride = nil
		local armRightOverride = nil
		local legOverride = nil
		local legLeftOverride = nil
		local legRightOverride = nil
		if special then
			if special.kind == "slam" then
				if special.phase == "windup" then
					local windup = math.max(0.05, (special.windupEnds or now) - (special.startedAt or now))
					local t = math.clamp((now - (special.startedAt or now)) / windup, 0, 1)
					armOverride = 0.35 + 2.1 * t + math.sin(now * 38) * 0.05 * t
					legOverride = -0.14 * t
				else
					armOverride = 0.25
					legOverride = 0.1
				end
			elseif special.kind == "charge" then
				if special.phase == "windup" then
					local windup = math.max(0.05, (special.windupEnds or now) - (special.startedAt or now))
					local t = math.clamp((now - (special.startedAt or now)) / windup, 0, 1)
					armOverride = -0.55 - 0.25 * t + math.sin(now * 42) * 0.05 * t
					legOverride = 0.22 * t
				elseif special.phase == "active" then
					armOverride = 1.15
					legOverride = math.sin(now * 26 + phase) * 0.85
				else
					armOverride = 0.2
					legOverride = 0.08
				end
			elseif special.kind == "poison" then
				local started = special.startedAt or now
				if special.phase == "windup" then
					local raiseT = math.clamp((now - started) / 0.95, 0, 1)
					local ease = 1 - (1 - raiseT) * (1 - raiseT)
					-- The Mech rig's animation scale is 0.4, so values are 2.5x the desired radians.
					armLeftOverride = 0.5 + 3.3 * ease + math.sin(now * 36) * 0.09 * ease
					armRightOverride = -0.2 * ease
					legOverride = 0.06 * ease
				elseif special.phase == "fire" then
					armLeftOverride = 3.75 + math.sin(now * 46) * 0.09 - math.sin(now * 12) * 0.05
					armRightOverride = -0.2
					legOverride = 0.06
				else
					local remaining = math.clamp(((special.recoverEnds or now) - now) / MECH_POISON.recover, 0, 1)
					armLeftOverride = 3.75 * remaining + math.sin(now * 22) * 0.04 * remaining
					armRightOverride = -0.2 * remaining
					legOverride = 0.06 * remaining
				end
			elseif special.kind == "horde" then
				local started = special.startedAt or now
				if special.phase == "windup" then
					local windup = math.max(0.05, (special.windupEnds or now) - started)
					local t = math.clamp((now - started) / windup, 0, 1)
					local ease = 1 - (1 - t) * (1 - t)
					armOverride = 0.5 * (1 - ease) + 6.2 * ease + math.sin(now * 30) * 0.16 * ease
					legOverride = -0.08 * ease
				else
					local remaining = math.clamp(((special.recoverEnds or now) - now) / MECH_HORDE_MOVE.recover, 0, 1)
					armOverride = 6.2 * remaining + math.sin(now * 24) * 0.08 * remaining
					legOverride = 0.04 * remaining
				end
			elseif special.kind == "stomp" then
				local started = special.startedAt or now
				if special.phase == "windup" then
					local t = math.clamp((now - started) / MECH_STOMP.windup, 0, 1)
					armOverride = 1.6 * t
					legOverride = -0.15 * t
				elseif special.phase == "active" then
					armOverride = 1.5 + math.sin(now * 10) * 0.18
					local landingAt = special.nextStepAt or (now + MECH_STOMP.stepInterval)
					local t = math.clamp(1 - (landingAt - now) / MECH_STOMP.stepInterval, 0, 1)
					local lift = 1.8 * smooth01(t)
					local nextSide = ((special.stepsLanded or 0) % 2 == 0) and -1 or 1
					if nextSide < 0 then
						legLeftOverride = lift
						legRightOverride = -0.18
					else
						legRightOverride = lift
						legLeftOverride = -0.18
					end
				else
					local remaining = math.clamp(((special.recoverEnds or now) - now) / MECH_STOMP.recover, 0, 1)
					armOverride = 1.5 * remaining
					legOverride = 0
				end
			end
		end

		-- v63 zombie gait: one arm reaches out in front with a slow grasping
		-- wave, the other hangs limp and trails; the opposite leg drags with a
		-- short trailing swing and a turned-out foot. Variant profiles tune how
		-- deep the hunch/roll is and how wide the stride swings. Limb details
		-- (hands, shoes, claws, weapons, armour) are in `anim` with the same
		-- pivot/phase/swing as their limb, so they follow the same angle/twist.
		local pivotCF = zombie.model:GetPivot()
		local profile = State.zombieGait[zombie.variant or "normal"] or State.zombieGait.normal
		local reachSide = zombie.gaitReach or 1
		local dragSide = -reachSide
		local seed = zombie.gaitSeed or 0
		for _, limb in ipairs(anim) do
			local kind = limb.kind
			local baseKind = kind
			if kind == "armDetail" then
				baseKind = "arm"
			elseif kind == "legDetail" then
				baseKind = "leg"
			end
			local isArm = baseKind == "arm"
			local isLeg = baseKind == "leg"
			local override = nil
			if isArm then
				if limb.side and limb.side < 0 and armLeftOverride ~= nil then
					override = armLeftOverride
				elseif limb.side and limb.side > 0 and armRightOverride ~= nil then
					override = armRightOverride
				else
					override = armOverride
				end
			elseif isLeg then
				if limb.side and limb.side < 0 and legLeftOverride ~= nil then
					override = legLeftOverride
				elseif limb.side and limb.side > 0 and legRightOverride ~= nil then
					override = legRightOverride
				else
					override = legOverride
				end
			end
			local angle = 0
			local twist = 0
			if override ~= nil then
				-- Boss special moves keep their hand-tuned poses; attached hands,
				-- weapons and feet copy the same override so nothing detaches.
				angle = override * scale
				if isArm then
					angle += math.sin(now * 2.2 + limb.phase) * 0.02
				end
			else
				local limbPhase = limb.phase or 0
				local side = limb.side or 0
				local raw = 0
				if isArm then
					if profile.crawl then
						-- Crawler: both forelimbs scuttle low like a spider.
						raw = (math.sin(phase + limbPhase) * limb.swing + profile.reach) * blend
						twist = side * (0.08 + math.sin(phase + limbPhase) * 0.04) * blend
					elseif side == reachSide then
						-- Reaching arm: held out in front with a slow grasping wave.
						local wave = math.sin(phase * 0.5 + seed + limbPhase) * 0.11
							+ math.sin(phase + seed) * 0.07
						raw = (profile.reach + wave) * blend
						twist = side * (profile.twist + math.sin(phase * 0.5 + seed) * 0.04) * blend
					else
						-- Trailing arm: hangs limp, swings with a lagging limp wrist.
						raw = (-0.16 + math.sin(phase + limbPhase + 0.4) * 0.26
							+ math.sin(now * 1.5 + seed) * 0.05) * blend
						twist = side * (profile.twist * 0.8 + math.sin(phase + limbPhase) * 0.03) * blend
					end
					angle = raw * scale
					if attackSwing > 0 then
						angle += attackSwing * 0.9
					end
				elseif isLeg then
					if side == dragSide then
						-- Dragging leg: short trailing swing, toe turned outward.
						raw = (math.sin(phase + limbPhase) * profile.stride * 0.42 - 0.13
							+ math.sin(phase * 0.5 + seed) * 0.05) * blend
						twist = side * (profile.twist + 0.16 + math.sin(phase + limbPhase + 0.7) * 0.05) * blend
					else
						raw = math.sin(phase + limbPhase) * profile.stride * blend
						twist = side * profile.twist * 0.35 * blend
					end
					angle = raw * scale
				end
			end
			local cf = pivotCF * CFrame.new(limb.pivot) * CFrame.Angles(angle, 0, twist) * CFrame.new(limb.link)
			if limb.rot then
				cf = cf * limb.rot
			end
			limb.part.CFrame = cf
		end

		-- The poison tube is attached to the Mech's raised left hand.
		if special and special.kind == "poison" and special.tubeParts and special.arm
			and special.arm.Parent then
			local elapsed = now - (special.startedAt or now)
			local openT = smooth01((elapsed - 0.1) / MECH_POISON.openTime)
			local extT = smooth01((elapsed - 0.18) / MECH_POISON.extendTime)
			local armCF = special.arm.CFrame
			for _, entry in ipairs(special.tubeParts) do
				local cf = armCF * entry.offset
				if entry.openShift then
					cf += entry.openShift * openT
				end
				if entry.extendShift then
					cf += entry.extendShift * extT
				end
				entry.part.CFrame = cf
			end
		end
	end

-- v67: boss charge dash speeds trimmed by the same ~20% as zombie walk speeds.
local BOSS_CHARGES = {
	boss2 = { windup = 0.75, speed = 30, duration = 0.6, damage = 32, radius = 4.6, cooldown = 7.5, width = 5, endSlam = false },
	boss3 = { windup = 0.85, speed = 27, duration = 0.8, damage = 45, radius = 5.4, cooldown = 10, width = 6, endSlam = true, slamRadius = 12, slamDamage = 34 },
	doctor = { windup = 0.6, speed = 24, duration = 0.5, damage = 28, radius = 4.4, cooldown = 13, width = 4.6, endSlam = false },
}

local BOSS_SLAMS = {
	boss1 = { windup = 0.9, radius = 15, damage = 35, cooldown = 9 },
	mech = { windup = 1.5, radius = 28, damage = 45, cooldown = 8 },
}

local function slamShockwave(x, floorY, z, radius, color)
	SFX.slam(x, floorY, z, radius)
	popEffect(Vector3.new(x, floorY + 1.2, z))
	local ring = newPart({
		Name = "BossShockwave",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.18, 3, 3),
		CFrame = CFrame.new(x, floorY + 0.16, z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = Enum.Material.Neon,
		Transparency = 0.2,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	local light = Instance.new("PointLight")
	light.Brightness = 5
	light.Range = radius + 12
	light.Color = color
	light.Parent = ring
	TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad), {
		Size = Vector3.new(0.18, radius * 2.2, radius * 2.2),
		Transparency = 1,
	}):Play()
	task.delay(0.5, function()
		ring:Destroy()
	end)
end

local function performBossSlam(zombie, radius, damage)
	local position = zombie.model:GetPivot().Position
	local floorY = zombie.floorY or 0
	zombie.attackAt = os.clock()
	local color = Color3.fromRGB(255, 110, 60)
	if zombie.variant == "boss3" then
		color = Color3.fromRGB(220, 110, 255)
	elseif zombie.variant == "mech" then
		color = Color3.fromRGB(255, 150, 70)
	end
	slamShockwave(position.X, floorY, position.Z, radius, color)
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root then
			local sameFloor = math.abs(root.Position.Y - (floorY + 3)) < 7.5
			local dx = root.Position.X - position.X
			local dz = root.Position.Z - position.Z
			if sameFloor and math.sqrt(dx * dx + dz * dz) <= radius + 1 then
				State.hurtPlayer(player, damage, position)
			end
		end
	end
end

local function startBossSlam(zombie, now, info)
	local position = zombie.model:GetPivot().Position
	local floorY = zombie.floorY or 0
	local telegraph = newPart({
		Name = "BossSlamTelegraph",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.16, info.radius * 2, info.radius * 2),
		CFrame = CFrame.new(position.X, floorY + 0.12, position.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(255, 70, 46),
		Material = Enum.Material.Neon,
		Transparency = 0.62,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	local light = Instance.new("PointLight")
	light.Brightness = 5
	light.Range = 22
	light.Color = Color3.fromRGB(255, 90, 60)
	light.Parent = zombie.torso
	zombie.special = {
		kind = "slam",
		phase = "windup",
		startedAt = now,
		windupEnds = now + info.windup,
		recoverEnds = nil,
		radius = info.radius,
		damage = info.damage,
		cooldown = info.cooldown,
		telegraph = telegraph,
		light = light,
	}
	TweenService:Create(telegraph, TweenInfo.new(info.windup, Enum.EasingStyle.Linear), { Transparency = 0.32 }):Play()
end

local function startBossCharge(zombie, now, info, dir, targetDistance)
	local position = zombie.model:GetPivot().Position
	local floorY = zombie.floorY or 0
	local maxLength = info.speed * info.duration
	local length = math.clamp((targetDistance or 16) + 4, 12, maxLength)
	local duration = length / info.speed
	local center = Vector3.new(position.X + dir.X * length * 0.5, floorY + 0.12, position.Z + dir.Z * length * 0.5)
	local telegraph = newPart({
		Name = "BossChargeTelegraph",
		Size = Vector3.new(info.width, 0.14, length),
		CFrame = CFrame.lookAt(center, center + dir),
		Color = Color3.fromRGB(255, 60, 44),
		Material = Enum.Material.Neon,
		Transparency = 0.66,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	local light = Instance.new("PointLight")
	light.Brightness = 5
	light.Range = 22
	light.Color = Color3.fromRGB(255, 80, 50)
	light.Parent = zombie.torso
	zombie.model:PivotTo(CFrame.lookAt(
		Vector3.new(position.X, zombie.baseY, position.Z),
		Vector3.new(position.X, zombie.baseY, position.Z) + dir
	))
	zombie.special = {
		kind = "charge",
		phase = "windup",
		startedAt = now,
		windupEnds = now + info.windup,
		recoverEnds = nil,
		dir = dir,
		speed = info.speed,
		duration = duration,
		damage = info.damage,
		radius = info.radius,
		cooldown = info.cooldown,
		endSlam = info.endSlam,
		slamRadius = info.slamRadius,
		slamDamage = info.slamDamage,
		telegraph = telegraph,
		light = light,
		hit = {},
	}
	TweenService:Create(telegraph, TweenInfo.new(info.windup, Enum.EasingStyle.Linear), { Transparency = 0.36 }):Play()
end

	local function pickMechPoisonTargets(zombie)
		local mechPos = zombie.model:GetPivot().Position
		local targets = {}
		local minDistSq = MECH_POISON.minSpacing * MECH_POISON.minSpacing
		local function canPlace(x, z)
			if x < MAP.minX + 8 or x > MAP.maxX - 8
				or z < MAP.minZ + 8 or z > MAP.maxZ - 8 then
				return false
			end
			local flat = Vector3.new(x, 1, z)
			if insideBase(flat) or insideBuilding(flat) then
				return false
			end
			for _, other in ipairs(targets) do
				local dx = other.x - x
				local dz = other.z - z
				if dx * dx + dz * dz < minDistSq then
					return false
				end
			end
			return true
		end
		local function addAround(cx, cz, rMin, rMax, count)
			local added = 0
			for _ = 1, count * 14 do
				if added >= count then
					break
				end
				local angle = math.random() * math.pi * 2
				local radius = rMin + math.sqrt(math.random()) * (rMax - rMin)
				local x = cx + math.cos(angle) * radius
				local z = cz + math.sin(angle) * radius
				if canPlace(x, z) then
					table.insert(targets, { x = x, z = z })
					added += 1
				end
			end
			return added
		end

		local candidates = {}
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root then
				local dx = root.Position.X - mechPos.X
				local dz = root.Position.Z - mechPos.Z
				local dist = math.sqrt(dx * dx + dz * dz)
				if dist <= 95 then
					table.insert(candidates, { x = root.Position.X, z = root.Position.Z, dist = dist })
				end
			end
		end
		table.sort(candidates, function(a, b)
			return a.dist < b.dist
		end)
		if candidates[1] then
			addAround(candidates[1].x, candidates[1].z, 2.5, 16, 6)
		end
		if candidates[2] then
			addAround(candidates[2].x, candidates[2].z, 2.5, 15, 4)
		end
		local anchor = candidates[1] or { x = mechPos.X, z = mechPos.Z + 24 }
		addAround(anchor.x, anchor.z, 12, 36, MECH_POISON.circles - #targets)
		local guard = 0
		while #targets < MECH_POISON.circles and guard < 160 do
			guard += 1
			local angle = math.random() * math.pi * 2
			local radius = 8 + math.sqrt(math.random()) * 34
			local x = mechPos.X + math.cos(angle) * radius
			local z = mechPos.Z + math.sin(angle) * radius
			if canPlace(x, z) then
				table.insert(targets, { x = x, z = z })
			end
		end
		return targets
	end

	local function buildMechPoisonTube(zombie)
		local arm = zombie.model:FindFirstChild("ArmL")
		if not arm then
			return nil, nil
		end
		local parts = {}
		local darkMetal = Color3.fromRGB(42, 46, 56)
		local steel = Color3.fromRGB(104, 112, 126)
		local toxic = Color3.fromRGB(120, 255, 100)
		local extendShift = Vector3.new(0, -11.5, 0)
		local function add(name, size, offset, color, material, shape, opts)
			opts = opts or {}
			local part = newPart({
				Name = name,
				Size = size,
				CFrame = arm.CFrame * offset,
				Color = color,
				Material = material or Enum.Material.Metal,
				Shape = shape or Enum.PartType.Block,
				Transparency = opts.transparency or 0,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
			table.insert(parts, {
				part = part,
				offset = offset,
				openShift = opts.openShift,
				extendShift = opts.extendShift,
			})
			return part
		end

		-- Four palm plates slide apart as the hand opens.
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				add("MechHandHatch", Vector3.new(2.9, 0.65, 2.9),
					CFrame.new(sx * 1.55, -18.85, sz * 1.65), steel, Enum.Material.DiamondPlate,
					Enum.PartType.Block,
					{ openShift = Vector3.new(sx * 1.9, 0.1, sz * 1.9) })
			end
		end
		-- Frame bars surround the hatch.
		add("MechHatchFrameTop", Vector3.new(7.8, 0.7, 0.8), CFrame.new(0, -18.3, -3.85), darkMetal)
		add("MechHatchFrameBottom", Vector3.new(7.8, 0.7, 0.8), CFrame.new(0, -18.3, 3.85), darkMetal)
		add("MechHatchFrameLeft", Vector3.new(0.8, 0.7, 7.8), CFrame.new(-3.85, -18.3, 0), darkMetal)
		add("MechHatchFrameRight", Vector3.new(0.8, 0.7, 7.8), CFrame.new(3.85, -18.3, 0), darkMetal)

		-- Retracted offsets sit inside the palm; extendShift slides the tube out.
		add("MechPoisonTubeCore", Vector3.new(11.2, 4.6, 4.6),
			CFrame.new(0, -11.5, 0) * TUBE_ROT, toxic, Enum.Material.Neon,
			Enum.PartType.Cylinder, { extendShift = extendShift, transparency = 0.05 })
		add("MechPoisonTubeMuzzle", Vector3.new(1.8, 7.6, 7.6),
			CFrame.new(0, -16.85, 0) * TUBE_ROT, darkMetal, Enum.Material.Metal,
			Enum.PartType.Cylinder, { extendShift = extendShift })
		add("MechPoisonTubeLip", Vector3.new(0.8, 5.6, 5.6),
			CFrame.new(0, -17.95, 0) * TUBE_ROT, Color3.fromRGB(190, 255, 160), Enum.Material.Neon,
			Enum.PartType.Cylinder, { extendShift = extendShift, transparency = 0.1 })
		for _, sign in ipairs({ -1, 1 }) do
			add("MechTubeRailX", Vector3.new(1.0, 11.4, 1.0),
				CFrame.new(sign * 2.55, -11.5, 0), steel, Enum.Material.Metal,
				Enum.PartType.Block, { extendShift = extendShift })
			add("MechTubeRailZ", Vector3.new(1.0, 11.4, 1.0),
				CFrame.new(0, -11.5, sign * 2.55), steel, Enum.Material.Metal,
				Enum.PartType.Block, { extendShift = extendShift })
		end
		return parts, arm
	end

	local function updateMechPoisonCircles(special, now)
		for index, target in ipairs(special.targets) do
			local circle = target.circle
			if circle and circle.Parent then
				if now < target.appearAt then
					circle.Transparency = 1
				else
					local blink = math.floor(now * 7 + index * 0.37) % 2 == 0
					circle.Transparency = blink and 0.12 or 0.68
					circle.Color = blink and Color3.fromRGB(255, 72, 52) or Color3.fromRGB(150, 22, 22)
				end
			end
		end
	end

	local function startMechPoison(zombie, now)
		local targets = pickMechPoisonTargets(zombie)
		local tubeParts, arm = buildMechPoisonTube(zombie)
		for index, target in ipairs(targets) do
			local circle = newPart({
				Name = "MechPoisonCircle",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.1, MECH_POISON.radius * 2 + 0.8, MECH_POISON.radius * 2 + 0.8),
				CFrame = CFrame.new(target.x, 0.26, target.z) * TUBE_ROT,
				Color = Color3.fromRGB(255, 56, 40),
				Material = Enum.Material.Neon,
				Transparency = 1,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
			target.index = index
			target.circle = circle
			target.position = Vector3.new(target.x, 0.26, target.z)
			target.appearAt = now + 0.15 + index * 0.07
		end
		local light = Instance.new("PointLight")
		light.Brightness = 6
		light.Range = 42
		light.Color = Color3.fromRGB(120, 255, 100)
		light.Parent = zombie.torso
		SFX.bossRoar(zombie.model:GetPivot().Position, false)
		zombie.special = {
			kind = "poison",
			phase = "windup",
			startedAt = now,
			windupEnds = now + MECH_POISON.windup,
			recoverEnds = nil,
			fireEnds = nil,
			nextBall = 1,
			nextBallAt = now + MECH_POISON.windup,
			targets = targets,
			tubeParts = tubeParts or {},
			arm = arm,
			light = light,
			cooldownMin = MECH_POISON.cooldownMin,
			cooldownMax = MECH_POISON.cooldownMax,
		}
	end

	local function launchMechPoisonBall(zombie, special, target)
		local arm = special.arm
		local startPos
		if arm and arm.Parent then
			startPos = (arm.CFrame * CFrame.new(
				randRange(-1.3, 1.3), -29.8, randRange(-1.3, 1.3)
			)).Position
		else
			startPos = zombie.model:GetPivot().Position + Vector3.new(0, 12, -10)
		end
		local endPos = target.position
		local ball = newPart({
			Name = "MechPoisonBall",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(2.8, 2.8, 2.8),
			CFrame = CFrame.new(startPos),
			Color = Color3.fromRGB(120, 255, 105),
			Material = Enum.Material.Neon,
			Transparency = 0.05,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
		local light = Instance.new("PointLight")
		light.Brightness = 3
		light.Range = 14
		light.Color = Color3.fromRGB(100, 255, 100)
		light.Parent = ball
		local distance = (endPos - startPos).Magnitude
		local flightTime = math.clamp(
			distance / 110, MECH_POISON.ballFlightMin, MECH_POISON.ballFlightMax
		)
		local arcHeight = math.clamp(distance * 0.10, 3, 9)
		task.spawn(function()
			local started = os.clock()
			while ball.Parent do
				local t = math.clamp((os.clock() - started) / flightTime, 0, 1)
				local position = startPos:Lerp(endPos, t)
				position += Vector3.new(0, math.sin(t * math.pi) * arcHeight, 0)
				ball.CFrame = CFrame.new(position)
				if t >= 1 then
					break
				end
				task.wait(0.025)
			end
			if not ball.Parent then
				return
			end
			ball:Destroy()
			createPoisonPool(endPos)
			if target.circle and target.circle.Parent then
				target.circle:Destroy()
			end
			local splash = newPart({
				Name = "MechPoisonSplash",
				Shape = Enum.PartType.Ball,
				Size = Vector3.new(2.4, 2.4, 2.4),
				CFrame = CFrame.new(endPos + Vector3.new(0, 1.2, 0)),
				Color = Color3.fromRGB(130, 255, 110),
				Material = Enum.Material.Neon,
				Transparency = 0.25,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
			TweenService:Create(splash, TweenInfo.new(0.45, Enum.EasingStyle.Quad), {
				Size = Vector3.new(15, 15, 15),
				Transparency = 1,
			}):Play()
			task.delay(0.5, function()
				splash:Destroy()
			end)
		end)
	end

	local function startMechHorde(zombie, now)
		local position = zombie.model:GetPivot().Position
		local floorY = zombie.floorY or 0
		local outer = newPart({
			Name = "MechHordePortal",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.14, 64, 64),
			CFrame = CFrame.new(position.X, floorY + 0.14, position.Z) * TUBE_ROT,
			Color = Color3.fromRGB(255, 70, 36),
			Material = Enum.Material.Neon,
			Transparency = 0.66,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
		local inner = newPart({
			Name = "MechHordePortalCore",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.18, 42, 42),
			CFrame = CFrame.new(position.X, floorY + 0.2, position.Z) * TUBE_ROT,
			Color = Color3.fromRGB(255, 150, 60),
			Material = Enum.Material.Neon,
			Transparency = 0.58,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
		local light = Instance.new("PointLight")
		light.Brightness = 6
		light.Range = 48
		light.Color = Color3.fromRGB(255, 120, 60)
		light.Parent = zombie.torso
		SFX.bossRoar(position, false)
		zombie.special = {
			kind = "horde",
			phase = "windup",
			startedAt = now,
			windupEnds = now + MECH_HORDE_MOVE.windup,
			recoverEnds = nil,
			telegraph = outer,
			telegraphs = { inner },
			light = light,
		}
	end

	local function startMechStomp(zombie, now)
		zombie.special = {
			kind = "stomp",
			phase = "windup",
			startedAt = now,
			windupEnds = now + MECH_STOMP.windup,
			recoverEnds = nil,
			nextStepAt = nil,
			stepsLanded = 0,
			pendingStep = nil,
			cooldownMin = MECH_STOMP.cooldownMin,
			cooldownMax = MECH_STOMP.cooldownMax,
		}
	end

updateBossSpecial = function(zombie, now, delta, targetPlayer, targetDistance)
	local special = zombie.special
	if special then
		if special.kind == "horde" then
			if special.phase == "windup" then
				local pulse = 0.5 + 0.5 * math.sin(now * 14)
				if special.telegraph and special.telegraph.Parent then
					special.telegraph.Transparency = 0.48 + pulse * 0.26
				end
				if special.telegraphs then
					for index, part in ipairs(special.telegraphs) do
						if part.Parent then
							part.Transparency = 0.4 + (1 - pulse) * 0.26 + index * 0.02
						end
					end
				end
				if now >= special.windupEnds then
					local spawned = 0
					if spawnMechHorde then
						spawned = spawnMechHorde(zombie)
					end
					local position = zombie.model:GetPivot().Position
					local floorY = zombie.floorY or 0
					slamShockwave(position.X, floorY, position.Z, 32, Color3.fromRGB(255, 130, 50))
					if spawned > 0 then
						announce("THE ZOMBIE MECH SUMMONS A HORDE!")
					end
					special.phase = "recover"
					special.recoverEnds = now + MECH_HORDE_MOVE.recover
				end
			elseif special.phase == "recover" and now >= special.recoverEnds then
				cleanupBossSpecial(zombie)
				zombie.nextHordeAt = now + math.random(MECH_HORDE_MOVE.cooldownMin, MECH_HORDE_MOVE.cooldownMax)
				zombie.nextAbility = now + 1.5
				return false
			end
			return true
		elseif special.kind == "poison" then
			if special.phase == "windup" then
				updateMechPoisonCircles(special, now)
				if now >= special.windupEnds then
					special.phase = "fire"
					special.nextBall = 1
					special.nextBallAt = now
					SFX.poisonFire(zombie.model:GetPivot().Position + Vector3.new(0, 12, 0))
					special.fireEnds = now + #special.targets * MECH_POISON.ballInterval
						+ MECH_POISON.ballFlightMax + 0.35
				end
				return true
			elseif special.phase == "fire" then
				while special.nextBall <= #special.targets and now >= special.nextBallAt do
					local target = special.targets[special.nextBall]
					special.nextBall += 1
					special.nextBallAt = math.max(special.nextBallAt, now) + MECH_POISON.ballInterval
					launchMechPoisonBall(zombie, special, target)
				end
				updateMechPoisonCircles(special, now)
				if special.nextBall > #special.targets and now >= special.fireEnds then
					special.phase = "recover"
					special.recoverEnds = now + MECH_POISON.recover
				end
				return true
			elseif special.phase == "recover" then
				if now >= special.recoverEnds then
					cleanupBossSpecial(zombie)
					zombie.nextPoisonAt = now + math.random(special.cooldownMin, special.cooldownMax)
					zombie.nextAbility = now + 1.8
					return false
				end
				return true
			end
			return true
		elseif special.kind == "stomp" then
			if special.phase == "windup" then
				if now >= special.windupEnds then
					special.phase = "active"
					special.stepsLanded = 0
					special.pendingStep = nil
					special.nextStepAt = now + MECH_STOMP.stepInterval
				end
				return true
			elseif special.phase == "active" then
				local position = zombie.model:GetPivot().Position
				local dir = special.dir
				if targetPlayer and targetPlayer.Character then
					local root = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
					if root then
						local flat = Vector3.new(root.Position.X - position.X, 0, root.Position.Z - position.Z)
						if flat.Magnitude > 1 then
							dir = flat.Unit
						end
					end
				end
				if not dir or dir.Magnitude < 0.1 then
					local look = zombie.model:GetPivot().LookVector
					dir = Vector3.new(look.X, 0, look.Z)
					if dir.Magnitude > 0.1 then
						dir = dir.Unit
					else
						dir = Vector3.new(0, 0, 1)
					end
				end
				local moveStep = MECH_STOMP.speed * math.min(delta, 0.08)
				local newPosition = nil
				local movedDir = dir
				for _, angle in ipairs({ 0, 0.55, -0.55, 1.1, -1.1, 1.65, -1.65 }) do
					local candidateDir = angle == 0 and dir or rotateFlat(dir, angle)
					local candidate = position + candidateDir * moveStep
					if math.abs(candidate.X) < 455 and math.abs(candidate.Z) < 455
						and not insideBuilding(Vector3.new(candidate.X, 0, candidate.Z)) then
						newPosition = candidate
						movedDir = candidateDir
						break
					end
				end
				if newPosition then
					local basePos = Vector3.new(newPosition.X, zombie.baseY, newPosition.Z)
					zombie.model:PivotTo(CFrame.lookAt(basePos, basePos + movedDir))
					special.dir = movedDir
				end

				local floorY = zombie.floorY or 0
				if not special.pendingStep and (special.stepsLanded or 0) < MECH_STOMP.steps
					and now >= special.nextStepAt - MECH_STOMP.warnTime then
					local side = ((special.stepsLanded or 0) % 2 == 0) and -1 or 1
					local pivotCF = zombie.model:GetPivot()
					local ahead = 1.6 + MECH_STOMP.speed * MECH_STOMP.warnTime
					local world = pivotCF:PointToWorldSpace(Vector3.new(side * 5.5, 0, -ahead))
					local landPos = Vector3.new(world.X, floorY, world.Z)
					local radius = MECH_STOMP.radius
					local circle = newPart({
						Name = "MechStompCircle",
						Shape = Enum.PartType.Cylinder,
						Size = Vector3.new(0.12, radius * 2, radius * 2),
						CFrame = CFrame.new(landPos.X, floorY + 0.24, landPos.Z) * TUBE_ROT,
						Color = Color3.fromRGB(255, 150, 50),
						Material = Enum.Material.Neon,
						Transparency = 0.72,
						CanCollide = false,
						CanQuery = false,
						CastShadow = false,
					}, workspace)
					TweenService:Create(circle, TweenInfo.new(MECH_STOMP.warnTime, Enum.EasingStyle.Quad), {
						Transparency = 0.3,
						Size = Vector3.new(0.14, radius * 2 + 1.5, radius * 2 + 1.5),
					}):Play()
					local landAt = math.max(special.nextStepAt, now + 0.3)
					special.pendingStep = {
						position = landPos,
						circle = circle,
						at = landAt,
						side = side,
					}
				end

				local pending = special.pendingStep
				if pending and now >= pending.at then
					if pending.circle then
						pending.circle:Destroy()
					end
					special.pendingStep = nil
					special.stepsLanded = (special.stepsLanded or 0) + 1
					special.nextStepAt = pending.at + MECH_STOMP.stepInterval
					slamShockwave(pending.position.X, floorY, pending.position.Z,
						MECH_STOMP.radius, Color3.fromRGB(255, 160, 70))
					for _, player in ipairs(Players:GetPlayers()) do
						local character = player.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")
						local root = character and character:FindFirstChild("HumanoidRootPart")
						if humanoid and humanoid.Health > 0 and root then
							local dx = root.Position.X - pending.position.X
							local dz = root.Position.Z - pending.position.Z
							if math.abs(root.Position.Y - (floorY + 3)) < 8
								and math.sqrt(dx * dx + dz * dz) <= MECH_STOMP.radius + 0.5 then
								State.hurtPlayer(player, MECH_STOMP.damage, pending.position)
							end
						end
					end
				end

				if special.stepsLanded >= MECH_STOMP.steps and not special.pendingStep then
					special.phase = "recover"
					special.recoverEnds = now + MECH_STOMP.recover
				end
				return true
			elseif special.phase == "recover" then
				if now >= special.recoverEnds then
					cleanupBossSpecial(zombie)
					zombie.nextStompAt = now + math.random(special.cooldownMin, special.cooldownMax)
					zombie.nextAbility = now + 1.5
					return false
				end
				return true
			end
			return true
		elseif special.kind == "slam" then
			if special.phase == "windup" then
				if now >= special.windupEnds then
					if special.telegraph then
						special.telegraph:Destroy()
						special.telegraph = nil
					end
					performBossSlam(zombie, special.radius, special.damage)
					special.phase = "recover"
					special.recoverEnds = now + 0.55
				end
			elseif special.phase == "recover" and now >= special.recoverEnds then
				cleanupBossSpecial(zombie)
				zombie.nextAbility = now + special.cooldown
				return false
			end
			return true
		elseif special.kind == "charge" then
			if special.phase == "windup" then
				if now >= special.windupEnds then
					if special.telegraph then
						special.telegraph:Destroy()
						special.telegraph = nil
					end
					special.phase = "active"
					special.activeEnds = now + special.duration
				end
				return true
			elseif special.phase == "active" then
				local position = zombie.model:GetPivot().Position
				local dir = special.dir
				local step = special.speed * math.min(delta, 0.08)
				local newX = position.X + dir.X * step
				local newZ = position.Z + dir.Z * step
				local blocked = false
				if zombie.kind == "bunker" then
					local clampedX = math.clamp(newX, BUNKER.minX - 1.5, BUNKER.maxX + 1.5)
					local clampedZ = math.clamp(newZ, BUNKER.minZ - 1.5, BUNKER.maxZ + 1.5)
					if clampedX ~= newX or clampedZ ~= newZ then
						blocked = true
					end
					newX, newZ = clampedX, clampedZ
				elseif newX < MAP.minX + 8 or newX > MAP.maxX - 8
					or newZ < MAP.minZ + 8 or newZ > MAP.maxZ - 8
					or insideBuilding(Vector3.new(newX, 0, newZ)) then
					blocked = true
					newX, newZ = position.X, position.Z
				end
				zombie.model:PivotTo(CFrame.lookAt(
					Vector3.new(newX, zombie.baseY, newZ),
					Vector3.new(newX, zombie.baseY, newZ) + dir
				))
				local groundRef = (zombie.floorY or 0) + 3
				for _, player in ipairs(Players:GetPlayers()) do
					if not special.hit[player] then
						local character = player.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")
						local root = character and character:FindFirstChild("HumanoidRootPart")
						if humanoid and humanoid.Health > 0 and root then
							local dx = root.Position.X - newX
							local dz = root.Position.Z - newZ
							if math.abs(root.Position.Y - groundRef) < 7.5
								and math.sqrt(dx * dx + dz * dz) <= special.radius then
								special.hit[player] = true
								State.hurtPlayer(player, special.damage, Vector3.new(newX, 0, newZ))
							end
						end
					end
				end
				if now >= special.activeEnds or blocked then
					if special.endSlam and special.slamRadius then
						performBossSlam(zombie, special.slamRadius, special.slamDamage or 30)
					end
					special.phase = "recover"
					special.recoverEnds = now + (special.endSlam and 0.65 or 0.5)
				end
				return true
			elseif special.phase == "recover" then
				if now >= special.recoverEnds then
					cleanupBossSpecial(zombie)
					zombie.nextAbility = now + special.cooldown
					return false
				end
				return true
			end
		end
		return true
	end

	if not zombie.nextAbility then
		zombie.nextAbility = now + 4
		return false
	end
	if now < zombie.nextAbility then
		return false
	end

	if zombie.variant == "mech" then
		if zombie.hp / zombie.maxHP < 0.75 then
			if not zombie.poisonArmed then
				zombie.poisonArmed = true
				zombie.nextPoisonAt = now + math.random(2, 5)
			end
			if now >= (zombie.nextPoisonAt or math.huge) then
				startMechPoison(zombie, now)
				return true
			end
		end
		if now >= (zombie.nextHordeAt or math.huge) then
			startMechHorde(zombie, now)
			return true
		end
		if zombie.hp / zombie.maxHP < 0.25 then
			if not zombie.stompArmed then
				zombie.stompArmed = true
				zombie.nextStompAt = now + math.random(1.5, 3)
			end
			if now >= (zombie.nextStompAt or math.huge) then
				startMechStomp(zombie, now)
				return true
			end
		end
	end

	local slamInfo = BOSS_SLAMS[zombie.variant]
	if slamInfo then
		if targetPlayer and targetDistance then
			local flatDistance = targetDistance
			if targetPlayer.Character then
				local root = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local p = zombie.model:GetPivot().Position
					local fdx = root.Position.X - p.X
					local fdz = root.Position.Z - p.Z
					flatDistance = math.sqrt(fdx * fdx + fdz * fdz)
				end
			end
			if flatDistance < slamInfo.radius + 4 then
				startBossSlam(zombie, now, slamInfo)
				return true
			end
		end
		return false
	end
	local chargeInfo = BOSS_CHARGES[zombie.variant]
	if chargeInfo and targetPlayer and targetDistance
		and targetDistance >= 6
		and targetDistance <= chargeInfo.speed * chargeInfo.duration + 8
		and targetPlayer.Character then
		local root = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local position = zombie.model:GetPivot().Position
			local flat = Vector3.new(root.Position.X - position.X, 0, root.Position.Z - position.Z)
			if flat.Magnitude > 0.5 then
				startBossCharge(zombie, now, chargeInfo, flat.Unit, flat.Magnitude)
				return true
			end
		end
	end
	return false
end
end

createPoisonPool = function(position)
	local filter = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(filter, player.Character)
		end
	end
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead then
			table.insert(filter, zombie.model)
		end
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = filter
	local result = workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, -10, 0), params)
	local groundY = result and result.Position.Y or position.Y

	local poolPart = newPart({
		Name = "PoisonPool",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.12, CONFIG.poisonRadius * 2, CONFIG.poisonRadius * 2),
		CFrame = CFrame.new(position.X, groundY + 0.08, position.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(80, 200, 90),
		Material = Enum.Material.Neon,
		Transparency = 0.45,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	table.insert(State.poisonPools, {
		part = poolPart,
		position = Vector3.new(position.X, groundY, position.Z),
		radius = CONFIG.poisonRadius,
		expiresAt = os.clock() + CONFIG.poisonDuration,
	})
end

bloaterBurst = function(position)
	local radius = CONFIG.bloaterBurstRadius
	for _, other in ipairs(Players:GetPlayers()) do
		local character = other.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root
			and (root.Position - position).Magnitude <= radius then
			State.hurtPlayer(other, CONFIG.bloaterBurstDamage, position)
		end
	end

	createPoisonPool(position)

	local burst = newPart({
		Name = "BloaterBurst",
		Size = Vector3.new(3, 3, 3),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(130, 250, 90),
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 0.2,
	}, workspace)
	TweenService:Create(burst, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {
		Size = Vector3.new(radius * 1.6, radius * 1.6, radius * 1.6),
		Transparency = 1,
	}):Play()
	task.delay(0.45, function()
		burst:Destroy()
	end)
end

local function firePoisonBall(zombie, targetPlayer)
	local character = targetPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local origin = zombie.model:GetPivot().Position + Vector3.new(0, 0.8, 0)
	local target = root.Position

	local ball = newPart({
		Name = "PoisonBall",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(origin),
		Color = Color3.fromRGB(110, 240, 110),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	local light = Instance.new("PointLight")
	light.Brightness = 2
	light.Range = 12
	light.Color = Color3.fromRGB(90, 220, 100)
	light.Parent = ball

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { zombie.model }

	task.spawn(function()
		while ball.Parent do
			local offset = target - ball.Position
			local distance = offset.Magnitude
			if distance < 2 then
				break
			end

			local step = offset.Unit * math.min(3, distance)
			local result = workspace:Raycast(ball.Position, step, params)
			if result then
				createPoisonPool(result.Position)
				ball:Destroy()
				return
			end

			ball.CFrame = CFrame.new(ball.Position + step)
			task.wait(0.05)
		end

		if ball.Parent then
			createPoisonPool(ball.Position)
			ball:Destroy()
		end
	end)
end

local function nearestStructure(position)
	local bestPoint = nil
	local bestDistance = math.huge
	local bestKind = nil
	local bestWire = nil

	for _, wire in ipairs(State.wires) do
		if not wire.dead then
			local half = wire.core.Size * 0.5
			local clamped = Vector3.new(
				math.clamp(position.X, wire.core.Position.X - half.X, wire.core.Position.X + half.X),
				1.5,
				wire.core.Position.Z
			)
			local distance = (clamped - position).Magnitude
			if distance < bestDistance then
				bestDistance = distance
				bestPoint = clamped
				bestKind = "wire"
				bestWire = wire
			end
		end
	end

	if State.wallAlive then
		for _, barrier in ipairs(State.barriers) do
			local half = barrier.Size * 0.5
			local clamped = Vector3.new(
				math.clamp(position.X, barrier.Position.X - half.X, barrier.Position.X + half.X),
				1.3,
				math.clamp(position.Z, barrier.Position.Z - half.Z, barrier.Position.Z + half.Z)
			)
			local distance = (clamped - position).Magnitude
			if distance < bestDistance then
				bestDistance = distance
				bestPoint = clamped
				bestKind = "wall"
				bestWire = nil
			end
		end
	end

	return bestPoint, bestDistance, bestKind, bestWire
end

----------------------------------------------------------------
-- GUNS
----------------------------------------------------------------
local function spreadDirection(direction, amount)
	if amount <= 0 then
		return direction
	end
	local x = (math.random() * 2 - 1) * amount
	local y = (math.random() * 2 - 1) * amount
	local base = CFrame.lookAt(Vector3.zero, direction)
	return (base * CFrame.Angles(x, y, 0)).LookVector
end

local function safeLookAt(from, to)
	local offset = to - from
	if offset.Magnitude < 0.01 then
		return CFrame.new(from)
	end
	local up = Vector3.new(0, 1, 0)
	if math.abs(offset.Unit.Y) > 0.98 then
		up = Vector3.new(1, 0, 0)
	end
	return CFrame.lookAt(from, to, up)
end

local function fireTracer(from, to, color, thickness)
	local distance = (to - from).Magnitude
	if distance < 0.2 then
		return
	end
	local width = thickness or 0.12
	local tracer = newPart({
		Name = "Tracer",
		Size = Vector3.new(width, width, distance),
		CFrame = safeLookAt(from + (to - from) * 0.5, to),
		Color = color or Color3.fromRGB(255, 232, 150),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 0.15,
	}, workspace)
	TweenService:Create(tracer, TweenInfo.new(0.12), { Transparency = 1 }):Play()
	task.delay(0.16, function()
		tracer:Destroy()
	end)
end

local function styleGunPart(part, tone, weapon, skin)
	if tone == "body" then
		if skin then
			part.Color = skin.color
			part.Material = skin.material
		else
			part.Color = weapon.color
			part.Material = weapon.bodyMaterial or Enum.Material.Metal
		end
	elseif tone == "accent" then
		part.Color = weapon.accentColor or Color3.fromRGB(170, 176, 190)
		part.Material = weapon.accentMaterial or Enum.Material.Metal
	elseif tone == "grip" then
		part.Color = weapon.gripColor or Color3.fromRGB(46, 36, 30)
		part.Material = weapon.gripMaterial or Enum.Material.Leather
	elseif tone == "glow" then
		part.Color = (skin and skin.glowColor) or weapon.glowColor or Color3.fromRGB(255, 180, 70)
		part.Material = Enum.Material.Neon
	else
		part.Color = Color3.fromRGB(26, 28, 34)
		part.Material = Enum.Material.Metal
	end
end

local function gunPartOffset(offset, kind, extra)
	local cf = CFrame.new(offset)
	if kind == "cyl" then
		cf = cf * CFrame.Angles(0, math.rad(90), 0)
	elseif kind == "cyly" then
		-- cylinder standing upright (axis along Y), e.g. pins and bolts
		cf = cf * CFrame.Angles(0, 0, math.rad(90))
	end
	-- optional 6th spec element: extra {rx, ry, rz} rotation for angled blades
	if extra then
		cf = cf * CFrame.Angles(extra[1] or 0, extra[2] or 0, extra[3] or 0)
	end
	return cf
end

local function addGunDetailParts(container, bodyPart, weapon, skin, welded)
	local created = {}
	for _, spec in ipairs(weapon.parts or {}) do
		local name = spec[1]
		local size = spec[2]
		local offset = spec[3]
		local tone = spec[4]
		local kind = spec[5]
		local extra = spec[6]
		local part = newPart({
			Name = name,
			Size = size,
			CFrame = bodyPart.CFrame * gunPartOffset(offset, kind, extra),
			Color = weapon.color,
			Material = Enum.Material.Metal,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
			Anchored = not welded,
			Massless = welded,
		}, container)
		if kind == "ball" then
			part.Shape = Enum.PartType.Ball
		elseif kind == "cyl" or kind == "cylx" or kind == "cyly" then
			part.Shape = Enum.PartType.Cylinder
		end
		styleGunPart(part, tone, weapon, skin)
		if welded then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = bodyPart
			weld.Part1 = part
			weld.Parent = part
		end
		table.insert(created, part)
	end
	return created
end

local function buildGunDisplay(weapon, skin, originCFrame, parent)
	local model = Instance.new("Model")
	model.Name = "GunDisplay"
	local body = newPart({
		Name = "GunBody",
		Size = weapon.handleSize,
		CFrame = originCFrame,
		Color = skin and skin.color or weapon.color,
		Material = skin and skin.material or (weapon.bodyMaterial or Enum.Material.Metal),
		CanCollide = false,
		CanQuery = true,
		CastShadow = true,
	}, model)
	addGunDetailParts(model, body, weapon, skin, false)
	model.PrimaryPart = body
	model.Parent = parent
	return model, body
end

equipWeapon = function(player, weaponId)
	local weapon = WEAPON_BY_ID[weaponId] or WEAPON_BY_ID.pistol
	player:SetAttribute("EquippedWeapon", weapon.id)
	local mods = State.weaponMods[player] and State.weaponMods[player][weapon.id]
	player:SetAttribute("ScopeZoom", State.modZoomFor and State.modZoomFor(player, weapon.id) or 1)
	if State.refreshModUi then
		State.refreshModUi(player)
	end
	local character = player.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local existing = character:FindFirstChild("Gun")
	if existing then
		existing:Destroy()
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then
		local stale = backpack:FindFirstChild("Gun")
		if stale then
			stale:Destroy()
		end
	end

	local tool = Instance.new("Tool")
	tool.Name = "Gun"
	tool.RequiresHandle = true
	tool.CanBeDropped = false

	local handle = newPart({
		Name = "Handle",
		Size = weapon.handleSize,
		Color = weapon.color,
		Material = weapon.bodyMaterial or Enum.Material.Metal,
		CanCollide = false,
		Massless = true,
		Anchored = false,
		CastShadow = true,
	}, tool)

	local skin = SKIN_BY_ID[State.skin[player]]
	if skin then
		handle.Color = skin.color
		handle.Material = skin.material
	end
	addGunDetailParts(tool, handle, weapon, skin, true)
	if mods and State.addModVisuals then
		State.addModVisuals(tool, handle, weapon, mods)
	end

	if backpack then
		tool.Parent = backpack
		if humanoid.Health > 0 then
			pcall(function()
				humanoid:EquipTool(tool)
			end)
			if tool.Parent ~= character then
				tool.Parent = character
			end
		end
	else
		tool.Parent = character
	end
end

local function weaponRank(weaponId)
	return WEAPON_RANKS[weaponId] or 0
end

local function loadoutHas(loadout, weaponId)
	for _, carried in ipairs(loadout) do
		if carried == weaponId then
			return true
		end
	end
	return false
end

local function bestCarried(loadout)
	local best = "pistol"
	local bestRank = 0
	for _, weaponId in ipairs(loadout) do
		local rank = weaponRank(weaponId)
		if rank > bestRank then
			best = weaponId
			bestRank = rank
		end
	end
	return best
end

local acquireWeapon

local function dropWeaponPickup(weaponId, player)
	local weapon = WEAPON_BY_ID[weaponId]
	if not weapon then
		return
	end

	local skin = SKIN_BY_ID[State.skin[player]]

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local origin
	if root then
		origin = root.Position + root.CFrame.LookVector * 3
	else
		origin = State.baseSpawn.Position + Vector3.new(0, 0, 3)
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = character and { character } or {}
	local result = workspace:Raycast(origin + Vector3.new(0, 3, 0), Vector3.new(0, -12, 0), params)
	local groundY = result and result.Position.Y or origin.Y

	local model, body = buildGunDisplay(
		weapon,
		skin,
		CFrame.new(origin.X, groundY + 1.15, origin.Z) * CFrame.Angles(0, math.rad(90), 0),
		nil
	)
	model.Name = "DroppedGun"
	-- v62: soft gold ground halo under a dropped gun so it reads as pickup loot
	-- (no label needed). Non-querying, so it never blocks clicks on the gun.
	newPart({
		Name = "DroppedGunHalo",
		Size = Vector3.new(0.03, 2.3, 2.3),
		CFrame = CFrame.new(origin.X, groundY + 0.035, origin.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = GOLD,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Cylinder,
		Transparency = 0.72,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, model)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(180, 54)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	-- v59: no text on items - label stays detached from the world

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.6, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	title.TextStrokeTransparency = 0.2
	title.Text = weapon.name
	title.Parent = billboard
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 12
	titleLimit.Parent = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.35, 0)
	sub.Position = UDim2.fromScale(0, 0.6)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(255, 215, 120)
	sub.Text = "CLICK TO TAKE"
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 8
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 12
	click.Parent = model
	click.MouseClick:Connect(function(taker)
		if not model.Parent then
			return
		end
		local loadout = State.loadout[taker]
		if loadout and loadoutHas(loadout, weaponId) then
			notify(taker, "YOU ALREADY CARRY THAT GUN")
			return
		end
		model:Destroy()
		acquireWeapon(taker, weaponId)
	end)

	model.Parent = workspace

	task.delay(60, function()
		if model.Parent then
			model:Destroy()
		end
	end)
end

-- Picking a weapon up never changes the weapon in your hands: new pickups go
-- into your loadout slots and you keep holding whatever you had. Switch with
-- Q / SWAP (cycle), 1-9 (pick a slot) or drop the held weapon with G / DROP.
-- `noDrop` (v57): when true, a weapon refused because your slots are full and
-- it is weaker than what you carry is simply left where it was (gun racks)
-- instead of spawning a loose pickup on the ground. Returns true when the gun
-- actually moved into your loadout / refilled your bundle, false otherwise -
-- gun racks use that to know whether to empty and restock.
acquireWeapon = function(player, weaponId, noDrop)
	local weapon = WEAPON_BY_ID[weaponId]
	if not weapon then
		return false
	end

	State.loadout[player] = State.loadout[player] or { "pistol" }
	local loadout = State.loadout[player]

	if loadoutHas(loadout, weaponId) then
		if weapon.kind == "throw" then
			-- Re-taking a carried throwable refills its bundle; you keep
			-- holding whatever is in your hands.
			State.throwAmmo[player] = State.throwAmmo[player] or {}
			State.throwAmmo[player][weaponId] = weapon.ammo or 1
			notify(player, "REFILLED " .. weapon.name .. "  x" .. (weapon.ammo or 1))
			SFX.atPlayer(player, "coin", 0.45)
			return true
		end
		local slot = 1
		for index, id in ipairs(loadout) do
			if id == weaponId then
				slot = index
				break
			end
		end
		notify(player, "ALREADY CARRY " .. weapon.name .. " (SLOT " .. slot .. ") - PRESS Q OR " .. slot .. " TO SWITCH")
		return false
	end

	if #loadout >= (State.maxSlots[player] or 2) then
		local worstIndex = 1
		local worstRank = weaponRank(loadout[1])
		for index = 2, #loadout do
			local rank = weaponRank(loadout[index])
			if rank < worstRank then
				worstIndex = index
				worstRank = rank
			end
		end

		if weaponRank(weaponId) <= worstRank then
			if not noDrop then
				dropWeaponPickup(weaponId, player)
			end
			notify(player, "SLOTS FULL - LEFT " .. weapon.name .. " (WEAKER THAN YOUR LOADOUT - PRESS G TO DROP ONE FIRST)")
			return false
		end

		-- Replace the lowest-rank carried weapon with the new one, but keep the
		-- weapon that was in your hands (unless it was the one replaced).
		local held = State.weapon[player] or loadout[1]
		local droppedId = loadout[worstIndex]
		table.remove(loadout, worstIndex)
		if State.clearThrowAmmo then
			State.clearThrowAmmo(player, droppedId)
		end
		dropWeaponPickup(droppedId, player)
		table.insert(loadout, weaponId)
		if weapon.kind == "throw" then
			State.throwAmmo[player] = State.throwAmmo[player] or {}
			State.throwAmmo[player][weaponId] = weapon.ammo or 1
		end
		local ammoNote = ""
		if State.grantStarterAmmo then
			local addedAmmo, ammoDef = State.grantStarterAmmo(player, weaponId)
			if addedAmmo and addedAmmo > 0 and ammoDef then
				ammoNote = "  +" .. addedAmmo .. " " .. ammoDef.short .. " AMMO"
			end
		end
		local newSlot = #loadout
		if not loadoutHas(loadout, held) then
			-- Your held weapon was the one that got replaced: take whatever
			-- slid into its slot instead of jumping to the "best" weapon.
			held = loadout[math.min(worstIndex, newSlot)]
		end
		State.weapon[player] = held
		equipWeapon(player, held)
		notify(player, "DROPPED " .. WEAPON_BY_ID[droppedId].name .. " - ADDED " .. weapon.name .. " IN SLOT " .. newSlot .. ammoNote .. " (Q OR " .. newSlot .. " TO SWITCH)")
		SFX.atPlayer(player, "coin", 0.55)
		return true
	end

	table.insert(loadout, weaponId)
	if weapon.kind == "throw" then
		State.throwAmmo[player] = State.throwAmmo[player] or {}
		State.throwAmmo[player][weaponId] = weapon.ammo or 1
	end
	local ammoNote = ""
	if State.grantStarterAmmo then
		local addedAmmo, ammoDef = State.grantStarterAmmo(player, weaponId)
		if addedAmmo and addedAmmo > 0 and ammoDef then
			ammoNote = "  +" .. addedAmmo .. " " .. ammoDef.short .. " AMMO"
		end
	end
	local newSlot = #loadout
	local held = State.weapon[player]
	if not (held and loadoutHas(loadout, held)) then
		State.weapon[player] = loadout[1]
		equipWeapon(player, State.weapon[player])
	end
	notify(player, "ADDED " .. weapon.name .. " IN SLOT " .. newSlot .. ammoNote .. " (Q OR " .. newSlot .. " TO SWITCH)")
	SFX.atPlayer(player, "coin", 0.55)
	return true
end

----------------------------------------------------------------
-- SUPPLY DROPS
----------------------------------------------------------------
local updateSupplyDrops
do
	local SUPPLY_FIRST_DELAY = 90
	local SUPPLY_INTERVAL = 150
	local SUPPLY_LIFETIME = 90
	local SUPPLY_LAND_TIME = 2.4
	local SUPPLY_GUNS = {
		"smg", "smg", "magnum", "magnum",
		"shotgun", "shotgun", "shotgun",
		"rifle", "rifle", "rifle",
		"flamethrower", "flamethrower",
		"sniper", "sniper",
		"minigun", "minigun",
		"grenadelauncher",
		"railgun",
		"rpg",
		"viper", "viper",
		"carbine", "carbine",
		"autoshotgun", "autoshotgun",
		"crossbow",
		"frostcannon",
		"lmg", "lmg",
		"tesla",
		"plasma",
		"rocketpod",
		"doomsday",
	}

	local function directionWord(dx, dz)
		local angle = math.deg(math.atan2(dz, dx))
		if angle >= -22.5 and angle < 22.5 then
			return "EAST"
		elseif angle >= 22.5 and angle < 67.5 then
			return "NORTH-EAST"
		elseif angle >= 67.5 and angle < 112.5 then
			return "NORTH"
		elseif angle >= 112.5 and angle < 157.5 then
			return "NORTH-WEST"
		elseif angle >= 157.5 or angle < -157.5 then
			return "WEST"
		elseif angle >= -157.5 and angle < -112.5 then
			return "SOUTH-WEST"
		elseif angle >= -112.5 and angle < -67.5 then
			return "SOUTH"
		end
		return "SOUTH-EAST"
	end

	local function removeSupplyDrop(drop, expired)
		if not drop then
			return
		end
		if drop.model then
			drop.model:Destroy()
		end
		if drop.beam then
			drop.beam:Destroy()
		end
		if State.supplyDrop == drop then
			State.supplyDrop = nil
		end
		if expired then
			announce("THE SUPPLY DROP EXPIRED")
		end
	end

	local openSupplyDrop

	local function spawnSupplyDrop(now)
		local target = randomOutdoorPoint()
		local position = Vector3.new(target.X, 0, target.Z)

		local model = Instance.new("Model")
		model.Name = "SupplyDrop"
		local startY = 75
		local body = newPart({
			Name = "SupplyCrate",
			Size = Vector3.new(5, 4, 5),
			CFrame = CFrame.new(position.X, startY, position.Z),
			Color = Color3.fromRGB(224, 176, 64),
			Material = Enum.Material.DiamondPlate,
			CanCollide = true,
			CanQuery = true,
		}, model)
		model.PrimaryPart = body
		model.Parent = workspace
		-- v62: detailed gold supply crate: reinforced lid + corner guards, dark
		-- steel bands, skid rails, side carry handles, a front lock housing with
		-- neon latch/lights, hazard bar and a glowing top marker. All parts are
		-- children of the SupplyDrop model, so they fall and clean up with it.
		local crateCF = body.CFrame
		local function cratePart(name, size, offset, color, material, opts)
			opts = opts or {}
			return newPart({
				Name = name,
				Size = size,
				CFrame = crateCF * (opts.cframe or CFrame.new(offset)),
				Color = color,
				Material = material or Enum.Material.Metal,
				Shape = opts.shape or Enum.PartType.Block,
				CanCollide = false,
				CanQuery = opts.query ~= false,
				CastShadow = opts.shadow ~= false,
			}, model)
		end
		local steel = Color3.fromRGB(46, 50, 58)
		local steelLight = Color3.fromRGB(174, 180, 190)
		local cyan = Color3.fromRGB(90, 230, 255)
		local gold = Color3.fromRGB(255, 214, 96)
		cratePart("CrateLid", Vector3.new(5.36, 0.36, 5.36), Vector3.new(0, 2.08, 0), Color3.fromRGB(54, 58, 68), Enum.Material.Metal)
		cratePart("CrateMidBand", Vector3.new(5.16, 0.42, 5.16), Vector3.new(0, -0.28, 0), Color3.fromRGB(40, 44, 52), Enum.Material.Metal, { shadow = false })
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				cratePart("CrateCorner", Vector3.new(0.42, 4.08, 0.42), Vector3.new(sx * 2.34, 0.02, sz * 2.34), steel, Enum.Material.Metal)
			end
		end
		for _, offset in ipairs({ -1.45, 1.45 }) do
			cratePart("CrateBand", Vector3.new(5.22, 4.1, 0.46), Vector3.new(0, 0, offset), Color3.fromRGB(40, 44, 52), Enum.Material.Metal, { shadow = false })
		end
		for _, sz in ipairs({ -1, 1 }) do
			cratePart("CrateSkid", Vector3.new(5.1, 0.26, 0.46), Vector3.new(0, -1.92, sz * 1.6), Color3.fromRGB(36, 40, 46), Enum.Material.Metal, { shadow = false })
		end
		for _, sx in ipairs({ -1, 1 }) do
			cratePart("CrateHandlePostA", Vector3.new(0.18, 0.24, 0.22), Vector3.new(sx * 2.58, 0.62, -0.55), steel, Enum.Material.Metal, { shadow = false })
			cratePart("CrateHandlePostB", Vector3.new(0.18, 0.24, 0.22), Vector3.new(sx * 2.58, 0.62, 0.55), steel, Enum.Material.Metal, { shadow = false })
			cratePart("CrateHandle", Vector3.new(0.2, 0.2, 1.34), Vector3.new(sx * 2.62, 0.62, 0), Color3.fromRGB(64, 68, 78), Enum.Material.Metal, { shadow = false })
		end
		-- front lock assembly
		cratePart("CrateLockHousing", Vector3.new(1.92, 1.16, 0.34), Vector3.new(0, 1.0, -2.58), Color3.fromRGB(40, 44, 52), Enum.Material.Metal)
		cratePart("CrateLatch", Vector3.new(1.0, 0.28, 0.1), Vector3.new(0, 1.14, -2.79), cyan, Enum.Material.Neon, { shadow = false })
		cratePart("CrateLockLightL", Vector3.new(0.14, 0.14, 0.08), Vector3.new(-0.68, 1.14, -2.78), Color3.fromRGB(130, 240, 255), Enum.Material.Neon, { shadow = false })
		cratePart("CrateLockLightR", Vector3.new(0.14, 0.14, 0.08), Vector3.new(0.68, 1.14, -2.78), Color3.fromRGB(130, 240, 255), Enum.Material.Neon, { shadow = false })
		cratePart("CrateHazardBar", Vector3.new(1.48, 0.16, 0.08), Vector3.new(0, 0.62, -2.77), gold, Enum.Material.Metal, { shadow = false })
		cratePart("CrateLockBoltL", Vector3.new(0.15, 0.15, 0.08), Vector3.new(-0.76, 0.86, -2.77), steelLight, Enum.Material.Metal, { shape = Enum.PartType.Ball, shadow = false })
		cratePart("CrateLockBoltR", Vector3.new(0.15, 0.15, 0.08), Vector3.new(0.76, 0.86, -2.77), steelLight, Enum.Material.Metal, { shape = Enum.PartType.Ball, shadow = false })
		-- glowing rooftop marker (visible from above / through fog)
		cratePart("CrateTopRing", Vector3.new(0.08, 1.3, 1.3), Vector3.new(0, 2.30, 0), cyan, Enum.Material.Neon, { shape = Enum.PartType.Cylinder, cframe = CFrame.new(0, 2.30, 0) * CFrame.Angles(0, 0, math.rad(90)), shadow = false })
		cratePart("CrateTopCore", Vector3.new(0.1, 0.78, 0.78), Vector3.new(0, 2.32, 0), gold, Enum.Material.Neon, { shape = Enum.PartType.Cylinder, cframe = CFrame.new(0, 2.32, 0) * CFrame.Angles(0, 0, math.rad(90)), shadow = false })
		cratePart("CrateGlow", Vector3.new(5.06, 0.3, 5.06), Vector3.new(0, 0.48, 0), gold, Enum.Material.Neon, { shadow = false })

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "SupplySign"
		billboard.Size = UDim2.fromOffset(230, 62)
		billboard.StudsOffset = Vector3.new(0, 3.8, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 500
		-- v59: no text on items - label stays detached from the world
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 0.55)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(255, 220, 110)
		label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		label.TextStrokeTransparency = 0.2
		label.Text = "SUPPLY DROP"
		label.Parent = billboard
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 13
		limit.Parent = label
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, 0, 0.4, 0)
		sub.Position = UDim2.fromScale(0, 0.58)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.TextColor3 = Color3.fromRGB(255, 255, 255)
		sub.Text = "CLICK TO OPEN"
		sub.Parent = billboard
		local subLimit = Instance.new("UITextSizeConstraint")
		subLimit.MaxTextSize = 9
		subLimit.Parent = sub

		local beam = newPart({
			Name = "SupplyBeam",
			Size = Vector3.new(2.2, 240, 2.2),
			CFrame = CFrame.new(position.X, 120, position.Z),
			Color = Color3.fromRGB(255, 208, 80),
			Material = Enum.Material.Neon,
			Transparency = 0.55,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)

		local drop = {
			model = model,
			body = body,
			beam = beam,
			position = position,
			spawnAt = now,
			startY = startY,
			endY = 2.05,
			landed = false,
			opened = false,
			expiresAt = now + SUPPLY_LAND_TIME + SUPPLY_LIFETIME,
		}
		State.supplyDrop = drop

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 16
		click.Parent = model
		click.MouseClick:Connect(function(player)
			openSupplyDrop(player, drop)
		end)
	end

	openSupplyDrop = function(player, drop)
		if not drop or drop.opened or not drop.landed then
			return
		end
		drop.opened = true
		local stats = getStats(player)
		if not stats then
			drop.opened = false
			return
		end
		local textPosition = drop.position + Vector3.new(0, 5.5, 0)
		local roll = math.random()
		if roll < 0.45 then
			local amount = math.random(120, 240)
			stats.Coins.Value += amount
			floatingText(textPosition, "+" .. amount .. " COINS", GOLD)
			SFX.coin(drop.position + Vector3.new(0, 2, 0), 0.65)
			announce(player.Name .. " OPENED A SUPPLY DROP: " .. amount .. " COINS")
			notify(player, "SUPPLY DROP: +" .. amount .. " COINS")
		else
			-- Supply-drop guns only roll from the tiers this player has unlocked
			-- by surviving in the current run (see the WEAPON TIERS block).
			local tier = 1
			if State.currentWeaponTier then
				tier = State.currentWeaponTier(player)
			end
			local pool = {}
			for _, id in ipairs(SUPPLY_GUNS) do
				if (State.weaponTierOf and State.weaponTierOf(id) or 1) <= tier then
					table.insert(pool, id)
				end
			end
			if #pool == 0 then
				pool = { "smg", "magnum", "shotgun" }
			end
			local weaponId = pool[math.random(#pool)]
			local weapon = WEAPON_BY_ID[weaponId]
			acquireWeapon(player, weaponId)
			floatingText(textPosition, weapon.name, Color3.fromRGB(255, 220, 110))
			SFX.atPlayer(player, "levelUp")
			announce(player.Name .. " OPENED A SUPPLY DROP: " .. weapon.name)
		end
		popEffect(drop.position + Vector3.new(0, 2, 0))
		removeSupplyDrop(drop, false)
	end

	updateSupplyDrops = function(now)
		if not State.nextSupplyAt then
			State.nextSupplyAt = now + SUPPLY_FIRST_DELAY
		end
		local drop = State.supplyDrop
		if drop then
			if drop.beam then
				drop.beam.Transparency = 0.5 + math.sin(now * 3.2) * 0.12
			end
			if not drop.landed then
				local t = math.clamp((now - drop.spawnAt) / SUPPLY_LAND_TIME, 0, 1)
				local y = drop.startY + (drop.endY - drop.startY) * (t * t)
				drop.model:PivotTo(CFrame.new(drop.position.X, y, drop.position.Z))
				if t >= 1 then
					drop.landed = true
					popEffect(Vector3.new(drop.position.X, 1.5, drop.position.Z))
					announce("SUPPLY DROP LANDED - FOLLOW THE GOLD BEAM")
					for _, player in ipairs(Players:GetPlayers()) do
						local character = player.Character
						local root = character and character:FindFirstChild("HumanoidRootPart")
						if root then
							local dx = drop.position.X - root.Position.X
							local dz = drop.position.Z - root.Position.Z
							local dist = math.floor(math.sqrt(dx * dx + dz * dz))
							showMessage(player, "SUPPLY DROP ~" .. dist .. " STUDS " .. directionWord(dx, dz), 4)
						end
					end
				end
			end
			if State.supplyDrop == drop and now >= drop.expiresAt then
				removeSupplyDrop(drop, true)
			end
			return
		end
		if now >= State.nextSupplyAt then
			spawnSupplyDrop(now)
			State.nextSupplyAt = now + SUPPLY_INTERVAL
			announce("SUPPLY DROP INBOUND - FOLLOW THE GOLD BEAM")
		end
	end
end

local function explode(player, position, damageMultiplier, weapon)
	local radius = (weapon and weapon.blastRadius) or CONFIG.rocketRadius
	local baseDamage = (weapon and weapon.blastDamage) or CONFIG.rocketDamage
	local blastColor = (weapon and weapon.projectileColor) or Color3.fromRGB(255, 170, 60)
	SFX.explosion(position, radius)
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead then
			local zombiePosition = zombie.model:GetPivot().Position
			local distance = (zombiePosition - position).Magnitude
			if distance <= radius then
				-- AOE falloff (v54 balance): full blastDamage at the centre,
				-- dropping to 35% at the edge of the radius (was 55%). One
				-- launcher shot still hits every zombie in the radius, but it
				-- takes more than one rocket to wipe a whole horde or a tank.
				local falloff = 1 - 0.65 * (distance / radius)
				damageZombie(zombie, baseDamage * damageMultiplier * falloff, player)
				if weapon and weapon.burn and State.igniteZombie and not zombie.dead then
					State.igniteZombie(zombie, player, weapon.burn, weapon.burnSeconds)
				end
			end
		end
	end

	local blast = newPart({
		Name = "RocketBlast",
		Size = Vector3.new(2, 2, 2),
		CFrame = CFrame.new(position),
		Color = blastColor,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 0.1,
	}, workspace)

	local flash = Instance.new("PointLight")
	flash.Brightness = 6
	flash.Range = 34
	flash.Color = blastColor
	flash.Parent = blast

	TweenService:Create(blast, TweenInfo.new(0.45, Enum.EasingStyle.Quad), {
		Size = Vector3.new(radius * 1.6, radius * 1.6, radius * 1.6),
		Transparency = 1,
	}):Play()
	task.delay(0.5, function()
		blast:Destroy()
	end)
end

local function launchRocket(player, origin, direction, damageMultiplier, weapon)
	local speed = (weapon and weapon.projectileSpeed) or CONFIG.rocketSpeed
	local size = (weapon and weapon.projectileSize) or 0.5
	local color = (weapon and weapon.projectileColor) or Color3.fromRGB(255, 150, 50)
	local rocket = newPart({
		Name = "Rocket",
		Size = Vector3.new(size, size, size * 3.6),
		CFrame = safeLookAt(origin, origin + direction),
		Color = color,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	local light = Instance.new("PointLight")
	light.Brightness = 2
	light.Range = 14
	light.Color = color
	light.Parent = rocket

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local character = player.Character
	params.FilterDescendantsInstances = character and { character } or {}

	task.spawn(function()
		local travelled = 0
		while rocket.Parent and travelled < CONFIG.rocketRange do
			local step = direction * (speed * 0.04)
			local result = workspace:Raycast(rocket.Position, step, params)
			if result then
				explode(player, result.Position, damageMultiplier, weapon)
				rocket:Destroy()
				return
			end

			local newPosition = rocket.Position + step
			rocket.CFrame = safeLookAt(newPosition, newPosition + direction)
			travelled += step.Magnitude
			task.wait(0.04)
		end

		if rocket.Parent then
			explode(player, rocket.Position, damageMultiplier, weapon)
			rocket:Destroy()
		end
	end)
end

local function shoot(player, aimPoint)
	if typeof(aimPoint) ~= "Vector3" then
		return
	end
	-- Downed players cannot use weapons until they are revived or give up.
	if State.downed and State.downed[player] then
		return
	end
	local character = player.Character
	if not character or not character:FindFirstChild("Gun") then
		return
	end
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid or humanoid.Health <= 0 then
		return
	end

	local baseWeapon = WEAPON_BY_ID[State.weapon[player] or "pistol"] or WEAPON_BY_ID.pistol
	-- Attached mods fold into a modified copy of the weapon's stats.
	local weapon = (State.effectiveWeapon and State.effectiveWeapon(player, baseWeapon)) or baseWeapon
	local fireLevel = State.fireLevel[player] or 0
	local cooldown = math.max(CONFIG.minCooldown, weapon.cooldown * (1 - CONFIG.firePerLevel * fireLevel))

	local now = os.clock()
	if now - (State.shotCooldown[player] or 0) < cooldown then
		return
	end

	local offset = aimPoint - head.Position
	if offset.Magnitude < 0.1 or offset.Magnitude > 600 then
		return
	end

	-- Ammo: every gun shot spends one round from its shared ammo pool
	-- (melee swings and throwables skip this and use their own rules below).
	local isGun = weapon.kind ~= "melee" and weapon.kind ~= "throw"
	if isGun and State.trySpendAmmo then
		local spent, ammoType = State.trySpendAmmo(player, baseWeapon.id)
		if not spent then
			if State.notifyOutOfAmmo then
				State.notifyOutOfAmmo(player, ammoType)
			end
			return
		end
	end

	State.shotCooldown[player] = now
	local baseDirection = offset.Unit
	local damageMultiplier = 1
		+ CONFIG.damagePerLevel * (State.damageLevel[player] or 0)
		+ (State.permDamage[player] or 0) * CONFIG.permDamagePerLevel
	-- Thunderstorm STORM CHARGE: ENERGY weapons (Tesla, Railgun, Plasma, Frost
	-- Cannon) deal +35% damage for 10s after a lightning strike.
	if State.weatherDamageMul then
		damageMultiplier *= State.weatherDamageMul(baseWeapon.id, now)
	end

	-- Melee swings and throwables branch off here; their logic lives in the
	-- "MELEE + THROWABLES" block just before BOOT.
	if weapon.kind == "melee" then
		SFX.gun(player, weapon)
		if State.meleeAttack then
			State.meleeAttack(player, weapon, head.Position, baseDirection, damageMultiplier)
		end
		return
	elseif weapon.kind == "throw" then
		if State.throwWeapon then
			State.throwWeapon(player, weapon, head.Position, baseDirection, damageMultiplier, now, offset.Magnitude)
		end
		return
	end

	SFX.gun(player, weapon)

	if weapon.rocket then
		launchRocket(player, head.Position + baseDirection * 2.5, baseDirection, damageMultiplier, weapon)
		return
	end

	local range = weapon.range or CONFIG.gunRange
	local pierce = math.max(1, weapon.pierce or 1)
	local spread = weapon.spread
	if State.aiming[player] and spread then
		spread *= CONFIG.aimSpreadMultiplier * (weapon.aimSpreadMult or 1)
	end

	for pellet = 1, weapon.pellets do
		local direction = spreadDirection(baseDirection, spread)
		local hitPosition = head.Position + direction * range

		if pierce > 1 then
			local exclude = { character }
			local castStart = 0
			local hitsLeft = pierce
			while hitsLeft > 0 and castStart < range do
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = exclude
				local origin = head.Position + direction * castStart
				local result = workspace:Raycast(origin, direction * (range - castStart), params)
				if not result then
					hitPosition = origin + direction * (range - castStart)
					break
				end
				hitPosition = result.Position
				local model = result.Instance:FindFirstAncestorOfClass("Model")
				local zombie = model and State.zombieByModel[model]
				if zombie and not zombie.dead then
					damageZombie(zombie, weapon.damage * damageMultiplier, player)
					if weapon.burn and State.igniteZombie and not zombie.dead then
						State.igniteZombie(zombie, player, weapon.burn, weapon.burnSeconds)
					end
					hitsLeft -= 1
					if hitsLeft <= 0 then
						break
					end
					table.insert(exclude, model)
					castStart += (result.Position - origin).Magnitude + 0.5
				else
					break
				end
			end
		else
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { character }
			local result = workspace:Raycast(head.Position, direction * range, params)
			hitPosition = result and result.Position or (head.Position + direction * range)
			if result then
				local model = result.Instance:FindFirstAncestorOfClass("Model")
				local zombie = model and State.zombieByModel[model]
				if zombie and not zombie.dead then
					damageZombie(zombie, weapon.damage * damageMultiplier, player)
					if weapon.burn and State.igniteZombie and not zombie.dead then
						State.igniteZombie(zombie, player, weapon.burn, weapon.burnSeconds)
					end
				end
			end
		end

		if pellet <= (weapon.maxTracers or 3) then
			fireTracer(head.Position + direction * 2, hitPosition, weapon.tracerColor, weapon.tracerThickness)
		end
	end
end

----------------------------------------------------------------
-- WORLD PROPS + LOOT
----------------------------------------------------------------
local function attachFlashlight(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head or head:FindFirstChild("PlayerFlashlight") then
		return
	end
	local light = Instance.new("PointLight")
	light.Name = "PlayerFlashlight"
	light.Brightness = 1.9
	light.Range = 46
	light.Color = Color3.fromRGB(255, 240, 205)
	light.Parent = head
end

local function makeLamp(position, brightness, range)
	local bulb = newPart({
		Name = "Lamp",
		Size = Vector3.new(0.8, 0.8, 0.8),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(255, 214, 150),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local light = Instance.new("PointLight")
	light.Brightness = brightness
	light.Range = range
	light.Color = Color3.fromRGB(255, 205, 150)
	light.Parent = bulb
end

-- Physical wooden sign board. v59: building names are shown again, but small
-- (150-220 x 36, max 19px, down from the old 300x70 / 34px labels) and only
-- within 150 studs. Info boards (withText = true) wrap longer text inside a
-- compact 280-wide card (46 tall for short labels, 100 tall for multi-line or
-- long text) with an 18px cap, down from 34px.
local function makeSign(text, position, width, withText)
	local board = newPart({
		Name = "Sign",
		Size = Vector3.new(width or 10, 3, 0.5),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(46, 50, 62),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local infoBoard = withText == true
	local multiline = string.find(text, "\n") ~= nil
	local tallInfo = multiline or #text > 40
	local billboard = Instance.new("BillboardGui")
	billboard.Size = infoBoard and UDim2.fromOffset(230, tallInfo and 84 or 40)
		or UDim2.fromOffset(math.clamp((width or 10) * 8 + 32, 120, 170), multiline and 38 or 26)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 150
	billboard.Parent = board

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextWrapped = infoBoard or multiline
	label.TextColor3 = Color3.fromRGB(255, 226, 160)
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = billboard
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = infoBoard and 11 or 12
	limit.Parent = label
end

local function makeTable(cx, cz, width, depth, topY)
	newPart({
		Name = "TableTop",
		Size = Vector3.new(width, 0.25, depth),
		CFrame = CFrame.new(cx, topY, cz),
		Color = Color3.fromRGB(196, 180, 158),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	for _, corner in ipairs({
		Vector2.new(-1, -1), Vector2.new(1, -1), Vector2.new(-1, 1), Vector2.new(1, 1),
	}) do
		newPart({
			Name = "TableLeg",
			Size = Vector3.new(0.25, topY, 0.25),
			CFrame = CFrame.new(cx + corner.X * (width * 0.5 - 0.4), topY * 0.5, cz + corner.Y * (depth * 0.5 - 0.4)),
			Color = Color3.fromRGB(132, 130, 126),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
end

local function buildBuilding(cx, cz, width, depth, height, wallColor, roofColor, opts)
	opts = opts or {}
	local thickness = 0.6
	-- A Roblox avatar is about 5.3 studs tall, so the doorway has to be much
	-- taller than a real door or the wall above it blocks the player's head.
	local doorWidth = 8
	local doorHeight = 7.2
	local halfW = width * 0.5
	local halfD = depth * 0.5
	local zFront = cz - halfD

	-- Clean, low-noise look: smooth plastic walls/trim, glass windows and a
	-- concrete foundation instead of loud plank/metal/cobblestone textures.
	local wallMaterial = opts.wallMaterial or Enum.Material.SmoothPlastic
	local floorMaterial = opts.floorMaterial or Enum.Material.SmoothPlastic
	local floorColor = opts.floorColor or Color3.fromRGB(150, 146, 138)
	local roofMaterial = opts.roofMaterial or Enum.Material.SmoothPlastic
	local trimColor = opts.trimColor or Color3.fromRGB(236, 234, 228)
	local trimMaterial = opts.trimMaterial or Enum.Material.SmoothPlastic
	local foundationColor = opts.foundationColor or Color3.fromRGB(132, 132, 136)
	local foundationMaterial = opts.foundationMaterial or Enum.Material.Concrete
	local windowColor = opts.windowColor or Color3.fromRGB(128, 176, 206)
	local frameColor = opts.frameColor or Color3.fromRGB(238, 238, 234)
	local frameMaterial = opts.frameMaterial or Enum.Material.SmoothPlastic
	local fasciaColor = opts.fasciaColor or Color3.fromRGB(234, 234, 230)
	local shutterColor = opts.shutterColor or trimColor
	local shutterMaterial = opts.shutterMaterial or Enum.Material.SmoothPlastic

	-- Window layout (shared by the wall builder and the glass/frame parts).
	local winY = 3.6
	local winHalfSpan = 1.72
	local winBottom = winY - 1.3
	local winTop = winY + 1.3
	local sideWindowZ = {}
	do
		local windowCount = math.max(2, math.floor(depth / 13))
		local usable = depth - 5.2
		for index = 1, windowCount do
			local t = (index - 0.5) / windowCount
			table.insert(sideWindowZ, cz - usable * 0.5 + t * usable)
		end
	end
	-- Tagged houses get real openings; the window spots are recorded here so
	-- the tall watcher can appear outside a window and peer in.
	local buildingWindows = {}

	local function wall(size, position)
		return newPart({
			Name = "BuildingWall",
			Size = size,
			CFrame = CFrame.new(position),
			Color = wallColor,
			Material = wallMaterial,
			CanCollide = true,
		}, workspace)
	end

	local function trimPart(name, size, position, material, color, collide)
		return newPart({
			Name = name,
			Size = size,
			CFrame = CFrame.new(position),
			Color = color,
			Material = material,
			CanCollide = collide == true,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
	end

	newPart({
		Name = "BuildingFloor",
		Size = Vector3.new(width, 0.3, depth),
		CFrame = CFrame.new(cx, 0.15, cz),
		Color = floorColor,
		Material = floorMaterial,
		CanCollide = true,
	}, workspace)

	if opts.house then
		-- Houses: side walls are split around each window so the gap is a real
		-- opening (glass pane sits in it, players can see the watcher through it).
		for _, side in ipairs({ -1, 1 }) do
			local x = cx + side * halfW
			wall(Vector3.new(thickness, winBottom, depth), Vector3.new(x, winBottom * 0.5, cz))
			wall(Vector3.new(thickness, height - winTop, depth), Vector3.new(x, winTop + (height - winTop) * 0.5, cz))
			local cursor = cz - halfD
			for _, z in ipairs(sideWindowZ) do
				local from = z - winHalfSpan
				local to = z + winHalfSpan
				if from - cursor > 0.05 then
					wall(
						Vector3.new(thickness, winTop - winBottom, from - cursor),
						Vector3.new(x, (winBottom + winTop) * 0.5, (cursor + from) * 0.5)
					)
				end
				cursor = to
			end
			if cz + halfD - cursor > 0.05 then
				wall(
					Vector3.new(thickness, winTop - winBottom, cz + halfD - cursor),
					Vector3.new(x, (winBottom + winTop) * 0.5, (cursor + cz + halfD) * 0.5)
				)
			end
		end
	else
		wall(Vector3.new(thickness, height, depth), Vector3.new(cx - halfW, height * 0.5, cz))
		wall(Vector3.new(thickness, height, depth), Vector3.new(cx + halfW, height * 0.5, cz))
	end

	local segment = (width - doorWidth) * 0.5
	local doorZ
	local porchZ
	local outwardZ
	if opts.doorNorth then
		wall(Vector3.new(width, height, thickness), Vector3.new(cx, height * 0.5, zFront))
		doorZ = cz + halfD
		porchZ = doorZ + 2
		outwardZ = 1
	else
		wall(Vector3.new(width, height, thickness), Vector3.new(cx, height * 0.5, cz + halfD))
		doorZ = zFront
		porchZ = zFront - 2
		outwardZ = -1
	end

	if opts.house then
		for _, side in ipairs({ -1, 1 }) do
			local xCenter = cx + side * (doorWidth * 0.5 + segment * 0.5)
			wall(Vector3.new(segment, winBottom, thickness), Vector3.new(xCenter, winBottom * 0.5, doorZ))
			wall(
				Vector3.new(segment, height - winTop, thickness),
				Vector3.new(xCenter, winTop + (height - winTop) * 0.5, doorZ)
			)
			local segStart, segEnd
			if side < 0 then
				segStart = cx - doorWidth * 0.5 - segment
				segEnd = cx - doorWidth * 0.5
			else
				segStart = cx + doorWidth * 0.5
				segEnd = cx + doorWidth * 0.5 + segment
			end
			local wFrom = xCenter - winHalfSpan
			local wTo = xCenter + winHalfSpan
			if wFrom - segStart > 0.05 then
				wall(
					Vector3.new(wFrom - segStart, winTop - winBottom, thickness),
					Vector3.new((segStart + wFrom) * 0.5, (winBottom + winTop) * 0.5, doorZ)
				)
			end
			if segEnd - wTo > 0.05 then
				wall(
					Vector3.new(segEnd - wTo, winTop - winBottom, thickness),
					Vector3.new((wTo + segEnd) * 0.5, (winBottom + winTop) * 0.5, doorZ)
				)
			end
		end
	else
		wall(Vector3.new(segment, height, thickness), Vector3.new(cx - doorWidth * 0.5 - segment * 0.5, height * 0.5, doorZ))
		wall(Vector3.new(segment, height, thickness), Vector3.new(cx + doorWidth * 0.5 + segment * 0.5, height * 0.5, doorZ))
	end
	wall(Vector3.new(doorWidth, height - doorHeight, thickness), Vector3.new(cx, doorHeight + (height - doorHeight) * 0.5, doorZ))

	----------------------------------------------------------------
	-- FACADE: foundation, corner trim, door frame, porch lamp
	----------------------------------------------------------------
	local skirtH = math.min(0.95, height * 0.16)
	local skirtY = skirtH * 0.5
	local skirtOut = 0.16
	local oppositeZ = doorZ - outwardZ * depth

	for _, side in ipairs({ -1, 1 }) do
		trimPart(
			"Foundation",
			Vector3.new(segment + 0.6, skirtH, thickness + 0.5),
			Vector3.new(cx + side * (doorWidth * 0.5 + segment * 0.5), skirtY, doorZ + outwardZ * skirtOut),
			foundationMaterial,
			foundationColor
		)
		trimPart(
			"FoundationSide",
			Vector3.new(thickness + 0.5, skirtH, depth + 0.5),
			Vector3.new(cx + side * (halfW + skirtOut), skirtY, cz),
			foundationMaterial,
			foundationColor
		)
	end
	trimPart(
		"FoundationBack",
		Vector3.new(width + 0.5, skirtH, thickness + 0.5),
		Vector3.new(cx, skirtY, oppositeZ - outwardZ * skirtOut),
		foundationMaterial,
		foundationColor
	)

	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			newPart({
				Name = "CornerTrim",
				Size = Vector3.new(0.6, height, 0.6),
				CFrame = CFrame.new(cx + sx * (halfW + 0.06), height * 0.5, cz + sz * (halfD + 0.06)),
				Color = trimColor,
				Material = trimMaterial,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
		end
	end

	local doorFace = doorZ + outwardZ * 0.3
	for _, side in ipairs({ -1, 1 }) do
		trimPart(
			"DoorPost",
			Vector3.new(0.5, doorHeight + 0.55, 0.42),
			Vector3.new(cx + side * (doorWidth * 0.5 + 0.22), (doorHeight + 0.55) * 0.5, doorFace + outwardZ * 0.08),
			trimMaterial,
			trimColor
		)
	end
	trimPart(
		"DoorLintel",
		Vector3.new(doorWidth + 1.05, 0.5, 0.46),
		Vector3.new(cx, doorHeight + 0.3, doorFace + outwardZ * 0.08),
		trimMaterial,
		trimColor
	)

	local porchLamp = newPart({
		Name = "PorchLamp",
		Size = Vector3.new(0.85, 0.36, 0.28),
		CFrame = CFrame.new(cx, doorHeight + 0.62, doorFace + outwardZ * 0.2),
		Color = Color3.fromRGB(255, 214, 140),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	local porchLight = Instance.new("PointLight")
	porchLight.Brightness = 1.1
	porchLight.Range = 20
	porchLight.Color = Color3.fromRGB(255, 205, 140)
	porchLight.Parent = porchLamp

	----------------------------------------------------------------
	-- ROOF / FASCIA
	----------------------------------------------------------------
	if not opts.noRoof then
		newPart({
			Name = "Roof",
			Size = Vector3.new(width + 1.4, 0.6, depth + 1.4),
			CFrame = CFrame.new(cx, height + 0.3, cz),
			Color = roofColor,
			Material = roofMaterial,
			CanCollide = true,
		}, workspace)
		for _, side in ipairs({ -1, 1 }) do
			trimPart(
				"RoofFascia",
				Vector3.new(width + 2.0, 0.48, 0.3),
				Vector3.new(cx, height + 0.18, cz + side * (halfD + 0.74)),
				trimMaterial,
				fasciaColor
			)
			trimPart(
				"RoofFasciaSide",
				Vector3.new(0.3, 0.48, depth + 2.0),
				Vector3.new(cx + side * (halfW + 0.74), height + 0.18, cz),
				trimMaterial,
				fasciaColor
			)
		end
		if opts.roofUnit then
			newPart({
				Name = "RoofUnit",
				Size = Vector3.new(4.6, 2.2, 3.6),
				CFrame = CFrame.new(cx + width * 0.22, height + 1.7, cz + depth * 0.16),
				Color = Color3.fromRGB(150, 154, 162),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = false,
				CanQuery = false,
			}, workspace)
		end
	end

	----------------------------------------------------------------
	-- WINDOWS (side walls + two flanking the doorway)
	----------------------------------------------------------------
	local function addWindowX(xFace, y, z, outward)
		if opts.house then
			table.insert(buildingWindows, { x = xFace + outward * 0.02, y = y, z = z, nx = outward, nz = 0 })
		end
		newPart({
			Name = "Window",
			Size = Vector3.new(0.16, 2.6, 3.4),
			CFrame = CFrame.new(xFace + outward * 0.02, y, z),
			Color = windowColor,
			Material = Enum.Material.Glass,
			Transparency = 0.3,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local fx = xFace + outward * 0.12
		trimPart("WindowSillTop", Vector3.new(0.32, 0.24, 3.95), Vector3.new(fx, y + 1.42, z), frameMaterial, frameColor)
		trimPart("WindowSillBottom", Vector3.new(0.42, 0.28, 4.05), Vector3.new(fx, y - 1.42, z), frameMaterial, frameColor)
		trimPart("WindowJambL", Vector3.new(0.32, 3.1, 0.28), Vector3.new(fx, y, z - 1.84), frameMaterial, frameColor)
		trimPart("WindowJambR", Vector3.new(0.32, 3.1, 0.28), Vector3.new(fx, y, z + 1.84), frameMaterial, frameColor)
		trimPart("WindowMullionV", Vector3.new(0.24, 2.6, 0.1), Vector3.new(fx, y, z), frameMaterial, frameColor)
		trimPart("WindowMullionH", Vector3.new(0.24, 0.1, 3.4), Vector3.new(fx, y, z), frameMaterial, frameColor)
		if opts.shutters then
			trimPart("ShutterL", Vector3.new(0.16, 2.9, 1.0), Vector3.new(xFace + outward * 0.08, y, z - 2.45), shutterMaterial, shutterColor)
			trimPart("ShutterR", Vector3.new(0.16, 2.9, 1.0), Vector3.new(xFace + outward * 0.08, y, z + 2.45), shutterMaterial, shutterColor)
		end
	end

	local function addWindowZ(zFace, y, x, outward)
		if opts.house then
			table.insert(buildingWindows, { x = x, y = y, z = zFace + outward * 0.02, nx = 0, nz = outward })
		end
		newPart({
			Name = "Window",
			Size = Vector3.new(3.4, 2.6, 0.16),
			CFrame = CFrame.new(x, y, zFace + outward * 0.02),
			Color = windowColor,
			Material = Enum.Material.Glass,
			Transparency = 0.3,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local fz = zFace + outward * 0.12
		trimPart("WindowSillTop", Vector3.new(3.95, 0.24, 0.32), Vector3.new(x, y + 1.42, fz), frameMaterial, frameColor)
		trimPart("WindowSillBottom", Vector3.new(4.05, 0.28, 0.42), Vector3.new(x, y - 1.42, fz), frameMaterial, frameColor)
		trimPart("WindowJambL", Vector3.new(0.28, 3.1, 0.32), Vector3.new(x - 1.84, y, fz), frameMaterial, frameColor)
		trimPart("WindowJambR", Vector3.new(0.28, 3.1, 0.32), Vector3.new(x + 1.84, y, fz), frameMaterial, frameColor)
		trimPart("WindowMullionV", Vector3.new(0.1, 2.6, 0.24), Vector3.new(x, y, fz), frameMaterial, frameColor)
		trimPart("WindowMullionH", Vector3.new(3.4, 0.1, 0.24), Vector3.new(x, y, fz), frameMaterial, frameColor)
		if opts.shutters then
			trimPart("ShutterL", Vector3.new(1.0, 2.9, 0.16), Vector3.new(x - 2.45, y, zFace + outward * 0.08), shutterMaterial, shutterColor)
			trimPart("ShutterR", Vector3.new(1.0, 2.9, 0.16), Vector3.new(x + 2.45, y, zFace + outward * 0.08), shutterMaterial, shutterColor)
		end
	end

	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs(sideWindowZ) do
			addWindowX(cx + side * (halfW + 0.3), winY, z, side)
		end
	end

	local doorWallFaceZ = doorZ + outwardZ * 0.3
	for _, side in ipairs({ -1, 1 }) do
		local wx = cx + side * (doorWidth * 0.5 + segment * 0.5)
		addWindowZ(doorWallFaceZ, winY, wx, outwardZ)
	end

	----------------------------------------------------------------
	-- PORCH: deck, optional railings, chimney
	----------------------------------------------------------------
	newPart({
		Name = "Porch",
		Size = Vector3.new(width, 0.25, 4),
		CFrame = CFrame.new(cx, 0.12, porchZ),
		Color = opts.porchColor or Color3.fromRGB(168, 166, 162),
		Material = opts.porchMaterial or Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)

	if opts.rails then
		local railZ = porchZ + outwardZ * 1.2
		local railY = 1.05
		for _, side in ipairs({ -1, 1 }) do
			trimPart(
				"PorchRailSide",
				Vector3.new(0.2, 0.2, 3.2),
				Vector3.new(cx + side * (halfW - 0.5), railY, porchZ + outwardZ * 0.4),
				frameMaterial,
				frameColor
			)
			trimPart(
				"PorchRailPost",
				Vector3.new(0.34, 1.05, 0.34),
				Vector3.new(cx + side * (halfW - 0.5), 0.52, porchZ + outwardZ * 1.85),
				frameMaterial,
				frameColor
			)
		end
		for _, side in ipairs({ -1, 1 }) do
			local railLen = halfW - doorWidth * 0.5 - 1.2
			trimPart(
				"PorchRailFront",
				Vector3.new(railLen, 0.2, 0.2),
				Vector3.new(cx + side * (doorWidth * 0.5 + 1.0 + railLen * 0.5), railY, railZ),
				frameMaterial,
				frameColor
			)
			trimPart(
				"PorchRailFrontPost",
				Vector3.new(0.34, 1.05, 0.34),
				Vector3.new(cx + side * (doorWidth * 0.5 + 1.0), 0.52, railZ),
				frameMaterial,
				frameColor
			)
		end
	end

	if opts.chimney then
		local chimneyColor = opts.chimneyColor or Color3.fromRGB(112, 76, 64)
		local chimneyX = cx + width * 0.24
		local chimneyZ = cz + depth * 0.12
		local chimneyHeight = height + 4.2
		newPart({
			Name = "Chimney",
			Size = Vector3.new(1.9, chimneyHeight, 1.9),
			CFrame = CFrame.new(chimneyX, chimneyHeight * 0.5, chimneyZ),
			Color = chimneyColor,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
		newPart({
			Name = "ChimneyCap",
			Size = Vector3.new(2.3, 0.35, 2.3),
			CFrame = CFrame.new(chimneyX, chimneyHeight + 0.17, chimneyZ),
			Color = Color3.fromRGB(110, 112, 118),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	-- A bloodstain on the floor of every building, with a smaller drop beside it.
	local bloodSeed = math.abs(math.sin(cx * 12.9898 + cz * 78.233 + width * 3.17))
	local stainX = cx + (bloodSeed - 0.5) * width * 0.45
	local stainZ = cz + (math.abs(math.sin(cx * 4.898 + cz * 7.233 + depth)) - 0.5) * depth * 0.35
	local stainRot = bloodSeed * 6.28
	newPart({
		Name = "BloodPool",
		Size = Vector3.new(2.8, 0.03, 1.7),
		CFrame = CFrame.new(stainX, 0.32, stainZ) * CFrame.Angles(0, stainRot, 0),
		Color = Color3.fromRGB(78, 12, 12),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	newPart({
		Name = "BloodDrop",
		Size = Vector3.new(1.1, 0.03, 0.8),
		CFrame = CFrame.new(stainX + 1.8, 0.32, stainZ + 0.7) * CFrame.Angles(0, stainRot + 0.7, 0),
		Color = Color3.fromRGB(92, 16, 16),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	-- Physical door in the doorway. It slides open for nearby players, blocks
	-- zombies until they smash it down, and respawns after a while.
	local doorPanel = newPart({
		Name = "Door",
		Size = Vector3.new(doorWidth - 0.35, doorHeight - 0.35, 0.35),
		CFrame = CFrame.new(cx, 0.3 + (doorHeight - 0.35) * 0.5, doorZ),
		Color = Color3.fromRGB(152, 114, 76),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	doorPanel:SetAttribute("DoorPart", true)
	local door = {
		part = doorPanel,
		hp = CONFIG.doorHP,
		maxHP = CONFIG.doorHP,
		closedCF = doorPanel.CFrame,
		slide = doorWidth + 0.3,
		open = 0,
		dead = false,
		respawnAt = nil,
		baseColor = Color3.fromRGB(152, 114, 76),
		-- AlwaysOnTop: the bar sits in front of the wall above the doorway so
		-- it reads from both outside and inside while zombies are bashing it.
		bar = State.attachHealthBar(doorPanel, CONFIG.doorHP, 4.2, true),
	}
	local buildingBox = {
		cx = cx,
		cz = cz,
		doorX = cx,
		doorZ = doorZ,
		doorOut = outwardZ,
		minX = cx - halfW - 1,
		maxX = cx + halfW + 1,
		minZ = cz - halfD - 1,
		maxZ = cz + halfD + 1,
		innerMinX = cx - halfW + 1.4,
		innerMaxX = cx + halfW - 1.4,
		innerMinZ = cz - halfD + 1.4,
		innerMaxZ = cz + halfD - 1.4,
		mutant = opts.mutant == true,
		population = opts.population,
		house = opts.house == true,
		windows = opts.house and buildingWindows or nil,
		door = door,
	}
	door.building = buildingBox
	table.insert(State.buildings, buildingBox)
	table.insert(State.doors, door)
end

local function makeStreetlight(x, z, broken)
	newPart({
		Name = "StreetlightPost",
		Size = Vector3.new(0.5, 8, 0.5),
		CFrame = CFrame.new(x, 4, z),
		Color = Color3.fromRGB(62, 66, 78),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local bulb = newPart({
		Name = "StreetlightBulb",
		Size = Vector3.new(1.2, 0.34, 1.2),
		CFrame = CFrame.new(x, 8.05, z),
		Color = Color3.fromRGB(255, 232, 180),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local light = Instance.new("PointLight")
	light.Brightness = 2.2
	light.Range = 38
	light.Color = Color3.fromRGB(255, 214, 160)
	light.Parent = bulb
	table.insert(State.streetLights, {
		bulb = bulb,
		light = light,
		broken = broken == true,
		on = true,
		nextChange = 0,
		seed = x * 0.37 + z * 0.61,
	})
end

local function makeCar(x, z, angle, color)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(angle), 0)
	newPart({
		Name = "CarBody",
		Size = Vector3.new(7, 1.6, 3),
		CFrame = base * CFrame.new(0, 1.2, 0),
		Color = color,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	newPart({
		Name = "CarCabin",
		Size = Vector3.new(3.4, 1.4, 2.6),
		CFrame = base * CFrame.new(-0.2, 2.6, 0),
		Color = color:Lerp(Color3.fromRGB(30, 32, 36), 0.4),
		Material = Enum.Material.Glass,
		Transparency = 0.2,
		CanCollide = true,
	}, workspace)
	for _, offset in ipairs({
		Vector3.new(-2.2, 0.7, -1.6), Vector3.new(2.2, 0.7, -1.6),
		Vector3.new(-2.2, 0.7, 1.6), Vector3.new(2.2, 0.7, 1.6),
	}) do
		newPart({
			Name = "CarWheel",
			Size = Vector3.new(1.3, 1.3, 0.5),
			CFrame = base * CFrame.new(offset),
			Color = Color3.fromRGB(34, 34, 38),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, workspace)
	end
end

-- v61: richer town nature built from the same cheap non-colliding parts:
-- round Wood trunks and layered LeafyGrass canopies instead of two plain boxes.
local function makeTree(x, z)
	local height = math.random(11, 17)
	local trunkW = 1.3 + math.random() * 0.4
	local yaw = math.random() * math.pi * 2
	local crownW = 6.4 + math.random() * 2.2
	local crownH = 4.8 + math.random() * 1.8
	newPart({
		Name = "TreeTrunk",
		Size = Vector3.new(height, trunkW, trunkW),
		Shape = Enum.PartType.Cylinder,
		CFrame = CFrame.new(x, height * 0.5, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(94 + math.random(-6, 6), 70 + math.random(-5, 5), 50 + math.random(-4, 4)),
		Material = Enum.Material.Wood,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local g = 104 + math.random(-8, 8)
	local function leaf(name, size, ox, oy, oz, color, tiltX, tiltY, tiltZ, castShadow)
		newPart({
			Name = name,
			Size = size,
			CFrame = CFrame.new(x + ox, height + oy, z + oz) * CFrame.Angles(tiltX, yaw + tiltY, tiltZ),
			Color = color,
			Material = Enum.Material.LeafyGrass,
			Shape = Enum.PartType.Ball,
			CanCollide = false,
			CanQuery = false,
			CastShadow = castShadow == true,
		}, workspace)
	end
	leaf("TreeCrown", Vector3.new(crownW, crownH, crownW), 0, crownH * 0.28, 0, Color3.fromRGB(g, g + 36, g - 14), math.rad(8), 0, math.rad(6), true)
	leaf("TreeCrownSideL", Vector3.new(crownW * 0.72, crownH * 0.72, crownW * 0.7), -crownW * 0.3, crownH * 0.08, -crownW * 0.12, Color3.fromRGB(g - 12, g + 24, g - 20), math.rad(-12), 0.7, math.rad(-8), false)
	leaf("TreeCrownSideR", Vector3.new(crownW * 0.68, crownH * 0.68, crownW * 0.74), crownW * 0.29, crownH * 0.16, crownW * 0.1, Color3.fromRGB(g + 8, g + 44, g - 4), math.rad(10), -0.8, math.rad(10), false)
	leaf("TreeCrownTop", Vector3.new(crownW * 0.58, crownH * 0.62, crownW * 0.58), crownW * 0.04, crownH * 0.76, -crownW * 0.02, Color3.fromRGB(g + 16, g + 50, g + 2), 0, 0, 0, false)
end

local function makeBush(x, z)
	local w = 2.3 + math.random() * 1.1
	local h = 1.8 + math.random() * 0.9
	local d = w * (0.82 + math.random() * 0.3)
	local yaw = math.random() * math.pi * 2
	local g = 98 + math.random(-12, 12)
	local function lobe(name, size, ox, oy, oz, color, castShadow)
		newPart({
			Name = name,
			Size = size,
			CFrame = CFrame.new(x + ox, oy, z + oz) * CFrame.Angles(math.rad(10), yaw + ox, math.rad(-8)),
			Color = color,
			Material = Enum.Material.LeafyGrass,
			Shape = Enum.PartType.Ball,
			CanCollide = false,
			CanQuery = false,
			CastShadow = castShadow == true,
		}, workspace)
	end
	lobe("Bush", Vector3.new(w, h, d), 0, h * 0.5, 0, Color3.fromRGB(g, g + 36, g - 14), true)
	lobe("BushSideL", Vector3.new(w * 0.72, h * 0.78, d * 0.72), -w * 0.3, h * 0.4, d * 0.14, Color3.fromRGB(g - 14, g + 22, g - 20), false)
	lobe("BushSideR", Vector3.new(w * 0.68, h * 0.72, d * 0.7), w * 0.3, h * 0.36, -d * 0.1, Color3.fromRGB(g + 8, g + 40, g - 8), false)
end

local function makeRock(x, z)
	local w = math.random(3, 5)
	local h = math.random(2, 3.5)
	local d = math.random(3, 5)
	local yaw = math.random() * math.pi * 2
	local g = 112 + math.random(-10, 10)
	newPart({
		Name = "Rock",
		Size = Vector3.new(w, h, d),
		CFrame = CFrame.new(x, h * 0.36, z)
			* CFrame.Angles(math.rad((math.random() - 0.5) * 18), yaw, math.rad((math.random() - 0.5) * 14)),
		Color = Color3.fromRGB(g, g + 2, g + 8),
		Material = Enum.Material.Granite,
		CanCollide = true,
	}, workspace)
	if math.random() < 0.75 then
		local sw = 1.2 + math.random() * 0.9
		newPart({
			Name = "RockChip",
			Size = Vector3.new(sw, sw * 0.7, sw * 0.9),
			CFrame = CFrame.new(
				x + (math.random() < 0.5 and -1 or 1) * (w * 0.5 + 0.4),
				sw * 0.24,
				z + (math.random() - 0.5) * 1.6
			) * CFrame.Angles(0.2, yaw * 1.3, -0.15),
			Color = Color3.fromRGB(g - 12, g - 10, g - 4),
			Material = Enum.Material.Granite,
			CanCollide = false,
		}, workspace)
	end
end

local function makeFood(position, kind)
	local def = FOOD_DEFS[kind]
	local model = Instance.new("Model")
	model.Name = "Food"

	local parts = {}
	local baseAlpha = {}
	local function add(props)
		local part = newPart(props, model)
		table.insert(parts, part)
		baseAlpha[part] = props.Transparency or 0
		return part
	end

	-- v62: detailed, hand-built food models. `position` keeps the exact same
	-- ground-contact origin / FOOD_LIFT per kind as before, so every item still
	-- sits on tables and floors at the same spot.
	local function around(offset, rx, ry, rz)
		return CFrame.new(position + offset) * CFrame.Angles(rx or 0, ry or 0, rz or 0)
	end
	local function upright(offset)
		return around(offset, 0, 0, math.rad(90))
	end
	local function piece(name, size, offset, color, material, opts)
		opts = opts or {}
		return add({
			Name = name,
			Size = size,
			CFrame = opts.cframe or CFrame.new(position + offset),
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			Shape = opts.shape or Enum.PartType.Block,
			CanCollide = false,
			CanQuery = opts.query ~= false,
			CastShadow = opts.shadow ~= false,
			Transparency = opts.transparency or 0,
		})
	end

	if kind == "burger" then
		-- Stacked burger: sesame bun dome, seared Slate patty, ruffled LeafyGrass
		-- lettuce, tomato, melted cheese with drips and a toasted bottom bun.
		local bunBottom = Color3.fromRGB(198, 150, 92)
		local bunTop = Color3.fromRGB(212, 164, 102)
		local sesame = Color3.fromRGB(246, 232, 188)
		local cheese = Color3.fromRGB(247, 196, 72)
		piece("BunBottom", Vector3.new(0.30, 1.28, 1.28), Vector3.new(0, -0.325, 0), bunBottom, Enum.Material.Sand, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, -0.325, 0)) })
		piece("Patty", Vector3.new(0.30, 1.46, 1.46), Vector3.new(0, -0.04, 0), Color3.fromRGB(86, 54, 36), Enum.Material.Slate, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, -0.04, 0)) })
		for index = 0, 4 do
			local angle = index * (math.pi * 2 / 5) + 0.3
			local lo = Vector3.new(math.cos(angle) * 0.5, 0.15, math.sin(angle) * 0.5)
			piece(
				"Lettuce" .. index,
				Vector3.new(0.6, 0.12, 0.6),
				lo,
				index % 2 == 0 and Color3.fromRGB(104, 170, 78) or Color3.fromRGB(86, 150, 66),
				Enum.Material.LeafyGrass,
				{ shape = Enum.PartType.Ball, cframe = around(lo, 0, angle, 0) }
			)
		end
		piece("Tomato", Vector3.new(0.1, 0.94, 0.94), Vector3.new(0, 0.2, 0), Color3.fromRGB(212, 62, 52), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.2, 0)) })
		piece("Cheese", Vector3.new(1.04, 0.08, 1.04), Vector3.new(0, 0.27, 0), cheese, Enum.Material.SmoothPlastic, { cframe = around(Vector3.new(0, 0.27, 0), 0, 0.55, 0) })
		piece("CheeseDrip1", Vector3.new(0.12, 0.25, 0.26), Vector3.new(0.73, 0.185, -0.17), cheese, Enum.Material.SmoothPlastic)
		piece("CheeseDrip2", Vector3.new(0.12, 0.23, 0.26), Vector3.new(-0.72, 0.195, -0.22), cheese, Enum.Material.SmoothPlastic)
		piece("BunTop", Vector3.new(0.38, 1.2, 1.2), Vector3.new(0, 0.39, 0), bunTop, Enum.Material.Sand, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.39, 0)) })
		piece("BunDome", Vector3.new(0.74, 0.52, 1.16), Vector3.new(0, 0.48, 0), Color3.fromRGB(216, 168, 106), Enum.Material.Sand, { shape = Enum.PartType.Ball })
		local seeds = {
			{ -0.16, 0.715, -0.15, 0.4 }, { 0.07, 0.745, 0.02, -0.3 }, { 0.19, 0.7, -0.18, 0.7 },
			{ -0.05, 0.728, 0.22, -0.5 }, { -0.22, 0.693, 0.12, 0.2 },
		}
		for index, s in ipairs(seeds) do
			piece(
				"Sesame" .. index,
				Vector3.new(0.17, 0.065, 0.1),
				Vector3.new(s[1], s[2], s[3]),
				sesame,
				Enum.Material.SmoothPlastic,
				{ shape = Enum.PartType.Ball, cframe = around(Vector3.new(s[1], s[2], s[3]), 0, s[4], 0), query = false }
			)
		end
	elseif kind == "soda" then
		-- Cola can: red metal body, tapered silver neck, striped white label,
		-- front badge and pull-tab top.
		local red = Color3.fromRGB(196, 52, 58)
		local silver = Color3.fromRGB(184, 190, 198)
		local white = Color3.fromRGB(238, 240, 244)
		piece("CanBody", Vector3.new(0.98, 0.66, 0.66), Vector3.new(0, 0.365, 0), red, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.365, 0)) })
		piece("CanBottomRim", Vector3.new(0.07, 0.69, 0.69), Vector3.new(0, -0.095, 0), silver, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, -0.095, 0)) })
		piece("CanNeck", Vector3.new(0.15, 0.56, 0.56), Vector3.new(0, 0.89, 0), Color3.fromRGB(176, 182, 190), Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.89, 0)) })
		piece("CanTop", Vector3.new(0.08, 0.7, 0.7), Vector3.new(0, 0.945, 0), silver, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.945, 0)) })
		piece("CanPullTab", Vector3.new(0.3, 0.035, 0.11), Vector3.new(0.07, 0.995, 0), Color3.fromRGB(196, 202, 210), Enum.Material.Metal, { cframe = around(Vector3.new(0.07, 0.995, 0), 0, 0.28, 0) })
		piece("CanTabHole", Vector3.new(0.07, 0.03, 0.14), Vector3.new(0.14, 1.005, -0.015), Color3.fromRGB(44, 46, 54), Enum.Material.SmoothPlastic, { cframe = around(Vector3.new(0.14, 1.005, -0.015), 0, 0.28, 0), query = false })
		piece("LabelBand", Vector3.new(0.3, 0.672, 0.672), Vector3.new(0, 0.33, 0), white, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.33, 0)) })
		piece("LabelRing", Vector3.new(0.06, 0.672, 0.672), Vector3.new(0, 0.59, 0), white, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.59, 0)) })
		piece("LabelBadge", Vector3.new(0.34, 0.34, 0.06), Vector3.new(0, 0.39, -0.345), red, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Ball })
		piece("LabelDot", Vector3.new(0.13, 0.13, 0.04), Vector3.new(0, 0.39, -0.382), Color3.fromRGB(246, 214, 116), Enum.Material.Metal, { shape = Enum.PartType.Ball, query = false })
	elseif kind == "beans" then
		-- Canned food: silver tin with rolled rims, green label with cream bands,
		-- a front bean plate, stamped lid recess and ring pull.
		local tin = Color3.fromRGB(152, 158, 164)
		local tinLight = Color3.fromRGB(186, 192, 200)
		local cream = Color3.fromRGB(232, 214, 160)
		local green = Color3.fromRGB(70, 138, 78)
		piece("CanBody", Vector3.new(0.9, 0.82, 0.82), Vector3.new(0, 0.375, 0), tin, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.375, 0)) })
		piece("CanBottomRim", Vector3.new(0.07, 0.86, 0.86), Vector3.new(0, -0.04, 0), tinLight, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, -0.04, 0)) })
		piece("CanLabel", Vector3.new(0.5, 0.834, 0.834), Vector3.new(0, 0.39, 0), green, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.39, 0)) })
		piece("CanLabelTop", Vector3.new(0.055, 0.836, 0.836), Vector3.new(0, 0.62, 0), cream, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.62, 0)) })
		piece("CanLabelBottom", Vector3.new(0.055, 0.836, 0.836), Vector3.new(0, 0.16, 0), cream, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.16, 0)) })
		piece("CanTop", Vector3.new(0.08, 0.84, 0.84), Vector3.new(0, 0.865, 0), tinLight, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.865, 0)) })
		piece("CanLidRecess", Vector3.new(0.03, 0.68, 0.68), Vector3.new(0, 0.91, 0), Color3.fromRGB(136, 142, 150), Enum.Material.Metal, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.91, 0)) })
		piece("CanPullTab", Vector3.new(0.28, 0.035, 0.12), Vector3.new(0.05, 0.945, 0.19), tinLight, Enum.Material.Metal, { cframe = around(Vector3.new(0.05, 0.945, 0.19), 0, 0.25, 0) })
		piece("CanTabHole", Vector3.new(0.07, 0.03, 0.13), Vector3.new(0.115, 0.955, 0.175), Color3.fromRGB(44, 46, 54), Enum.Material.SmoothPlastic, { cframe = around(Vector3.new(0.115, 0.955, 0.175), 0, 0.25, 0), query = false })
		piece("BeanPlate", Vector3.new(0.52, 0.34, 0.06), Vector3.new(0, 0.39, -0.412), Color3.fromRGB(242, 234, 208), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Ball })
		for index, off in ipairs({ { -0.15, 0.405 }, { 0.0, 0.375 }, { 0.15, 0.4 } }) do
			piece("Bean" .. index, Vector3.new(0.15, 0.095, 0.05), Vector3.new(off[1], off[2], -0.446), Color3.fromRGB(152, 82, 58), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Ball, query = false })
		end
	elseif kind == "medkit" then
		-- Hard-shell first-aid kit: white case, dark-red base band, hinged lid
		-- with trim, raised red cross, rubber carry handle, metal latches and a
		-- front label plate with a mini cross.
		local white = Color3.fromRGB(236, 238, 242)
		local red = Color3.fromRGB(210, 52, 48)
		local darkRed = Color3.fromRGB(164, 42, 40)
		local metal = Color3.fromRGB(184, 190, 198)
		piece("MedkitBox", Vector3.new(1.8, 0.86, 1.3), Vector3.new(0, 0.43, 0), white, Enum.Material.SmoothPlastic)
		piece("BaseBand", Vector3.new(1.84, 0.18, 1.34), Vector3.new(0, 0.11, 0), darkRed, Enum.Material.SmoothPlastic)
		piece("MedkitLid", Vector3.new(1.84, 0.14, 1.34), Vector3.new(0, 0.91, 0), Color3.fromRGB(220, 224, 230), Enum.Material.SmoothPlastic)
		piece("LidTrim", Vector3.new(1.88, 0.05, 1.38), Vector3.new(0, 0.845, 0), red, Enum.Material.SmoothPlastic)
		piece("CrossA", Vector3.new(1.04, 0.1, 0.32), Vector3.new(0, 1.03, 0), red, Enum.Material.SmoothPlastic)
		piece("CrossB", Vector3.new(0.32, 0.1, 1.04), Vector3.new(0, 1.03, 0), red, Enum.Material.SmoothPlastic)
		piece("HandlePostL", Vector3.new(0.14, 0.18, 0.24), Vector3.new(-0.38, 1.06, 0.34), metal, Enum.Material.Metal)
		piece("HandlePostR", Vector3.new(0.14, 0.18, 0.24), Vector3.new(0.38, 1.06, 0.34), metal, Enum.Material.Metal)
		piece("HandleGrip", Vector3.new(0.9, 0.14, 0.26), Vector3.new(0, 1.19, 0.34), Color3.fromRGB(52, 56, 66), Enum.Material.Rubber)
		piece("LatchL", Vector3.new(0.24, 0.26, 0.12), Vector3.new(-0.56, 0.82, -0.7), metal, Enum.Material.Metal)
		piece("LatchR", Vector3.new(0.24, 0.26, 0.12), Vector3.new(0.56, 0.82, -0.7), metal, Enum.Material.Metal)
		piece("Hinge", Vector3.new(0.86, 0.1, 0.12), Vector3.new(0, 0.84, 0.69), Color3.fromRGB(120, 126, 136), Enum.Material.Metal)
		piece("FrontPlate", Vector3.new(0.78, 0.34, 0.05), Vector3.new(0, 0.46, -0.675), Color3.fromRGB(250, 250, 252), Enum.Material.SmoothPlastic)
		piece("FrontCrossA", Vector3.new(0.34, 0.09, 0.04), Vector3.new(0, 0.46, -0.71), red, Enum.Material.SmoothPlastic, { query = false })
		piece("FrontCrossB", Vector3.new(0.09, 0.26, 0.04), Vector3.new(0, 0.46, -0.71), red, Enum.Material.SmoothPlastic, { query = false })
	else
		-- Water bottle: clear Glass shell with a blue water core, moulded ribs,
		-- tapered shoulder, ridged blue cap, wrap-around label and a droplet logo.
		local glassBlue = Color3.fromRGB(188, 224, 246)
		local capBlue = Color3.fromRGB(56, 136, 214)
		piece("WaterBottle", Vector3.new(1.02, 0.62, 0.62), Vector3.new(0, 0.535, 0), glassBlue, Enum.Material.Glass, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.535, 0)), transparency = 0.24 })
		piece("WaterFill", Vector3.new(0.72, 0.5, 0.5), Vector3.new(0, 0.385, 0), Color3.fromRGB(62, 148, 226), Enum.Material.Glass, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.385, 0)), transparency = 0.1 })
		piece("BottleRibLow", Vector3.new(0.06, 0.636, 0.636), Vector3.new(0, 0.16, 0), Color3.fromRGB(206, 232, 248), Enum.Material.Glass, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.16, 0)), transparency = 0.3 })
		piece("BottleRibHigh", Vector3.new(0.06, 0.636, 0.636), Vector3.new(0, 0.91, 0), Color3.fromRGB(206, 232, 248), Enum.Material.Glass, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.91, 0)), transparency = 0.3 })
		piece("BottleShoulder", Vector3.new(0.2, 0.46, 0.46), Vector3.new(0, 1.1, 0), glassBlue, Enum.Material.Glass, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 1.1, 0)), transparency = 0.24 })
		piece("BottleNeck", Vector3.new(0.18, 0.32, 0.32), Vector3.new(0, 1.27, 0), glassBlue, Enum.Material.Glass, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 1.27, 0)), transparency = 0.24 })
		piece("CapCollar", Vector3.new(0.07, 0.4, 0.4), Vector3.new(0, 1.36, 0), Color3.fromRGB(40, 104, 172), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 1.36, 0)) })
		piece("WaterCap", Vector3.new(0.18, 0.36, 0.36), Vector3.new(0, 1.46, 0), capBlue, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 1.46, 0)) })
		piece("CapTop", Vector3.new(0.05, 0.3, 0.3), Vector3.new(0, 1.565, 0), Color3.fromRGB(38, 100, 168), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 1.565, 0)) })
		piece("WaterLabel", Vector3.new(0.34, 0.642, 0.642), Vector3.new(0, 0.55, 0), Color3.fromRGB(240, 246, 252), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.55, 0)) })
		piece("LabelTrimTop", Vector3.new(0.05, 0.646, 0.646), Vector3.new(0, 0.705, 0), Color3.fromRGB(96, 164, 224), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.705, 0)) })
		piece("LabelTrimBottom", Vector3.new(0.05, 0.646, 0.646), Vector3.new(0, 0.395, 0), Color3.fromRGB(96, 164, 224), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, cframe = upright(Vector3.new(0, 0.395, 0)) })
		piece("LabelDroplet", Vector3.new(0.23, 0.28, 0.06), Vector3.new(0, 0.55, -0.33), Color3.fromRGB(64, 148, 224), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Ball })
		piece("DropletGlint", Vector3.new(0.07, 0.09, 0.04), Vector3.new(-0.045, 0.59, -0.363), Color3.fromRGB(248, 252, 255), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Ball, query = false })
	end

	model.PrimaryPart = parts[1]
	model.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(170, 50)
	billboard.StudsOffset = Vector3.new(0, 1.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 35
	-- v59: no text on items - label stays detached from the world

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.55, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 235, 190)
	title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	title.TextStrokeTransparency = 0.2
	title.Text = def.name
	title.Parent = billboard
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 12
	titleLimit.Parent = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.4, 0)
	sub.Position = UDim2.fromScale(0, 0.58)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(255, 215, 120)
	local effectBits = {}
	if (def.heal or 0) > 0 then
		table.insert(effectBits, "+" .. def.heal .. " HP")
	end
	if (def.hunger or 0) > 0 then
		table.insert(effectBits, "+" .. def.hunger .. " FOOD")
	end
	if (def.thirst or 0) > 0 then
		table.insert(effectBits, "+" .. def.thirst .. " THIRST")
	end
	sub.Text = table.concat(effectBits, "  ") .. (kind == "water" and "  -  CLICK TO DRINK" or "  -  CLICK TO EAT")
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 9
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 10
	-- v62: parented to the Food model so every detail part is clickable.
	click.Parent = model

	local item = {
		ready = true,
		parts = parts,
		billboard = billboard,
		click = click,
	}

	click.MouseClick:Connect(function(player)
		if not item.ready then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		-- v58: pocket food & water into the 2-slot pouch first when there is
		-- room (medkits are not pouch items - they are used on the spot).
		local pouchSlot = State.storeFoodSlot and State.storeFoodSlot(player, kind) or nil
		if pouchSlot then
			local verb = kind == "water" and "DRINK" or "EAT"
			notify(
				player,
				"STORED " .. def.name .. " IN FOOD SLOT " .. pouchSlot
					.. " - PRESS " .. (pouchSlot == 1 and "Z" or "X") .. " OR CLICK THE SLOT TO " .. verb
			)
			floatingText(position + Vector3.new(0, 1.2, 0), "STORED - SLOT " .. pouchSlot, Color3.fromRGB(255, 226, 150))
		else
			local hunger = State.hunger[player] or 100
			local thirst = State.thirst[player] or 100
			local needHealth = humanoid.Health < humanoid.MaxHealth
			local needHunger = (def.hunger or 0) > 0 and hunger < 99.5
			local needThirst = (def.thirst or 0) > 0 and thirst < 99.5
			if not (needHealth or needHunger or needThirst) then
				-- Pouch full (or a medkit): stash it on a nearby jeep, or say why not.
				local jeep = State.nearestJeep and State.nearestJeep(position, 24) or nil
				if jeep and #jeep.cargo.foods < CONFIG.jeepFoodCap then
					table.insert(jeep.cargo.foods, kind)
					State.refreshJeepCargo(jeep)
					notify(player, def.name .. " STORED ON THE JEEP")
				elseif jeep then
					notify(player, "JEEP STORAGE IS FULL")
					return
				elseif State.FOOD_SLOT_ITEMS and State.FOOD_SLOT_ITEMS[kind] then
					notify(player, "FOOD POUCH IS FULL - PRESS Z / X OR CLICK A SLOT TO EAT OR DRINK FIRST")
					return
				else
					notify(player, "YOU'RE FULL - NO JEEP NEARBY TO STORE IT")
					return
				end
			else
				local bits = {}
				if needHealth and def.heal > 0 then
					humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + def.heal)
					table.insert(bits, "+" .. def.heal .. " HP")
				end
				if (def.hunger or 0) > 0 then
					State.hunger[player] = math.clamp(hunger + def.hunger, 0, 100)
					if State.hunger[player] >= 35 then
						State.hungerWarned[player] = nil
					end
					table.insert(bits, "+" .. def.hunger .. " FOOD")
				end
				if (def.thirst or 0) > 0 then
					State.thirst[player] = math.clamp(thirst + def.thirst, 0, 100)
					if State.thirst[player] >= 35 then
						State.thirstWarned[player] = nil
					end
					table.insert(bits, "+" .. def.thirst .. " THIRST")
				end
				local summary = table.concat(bits, "  ")
				notify(player, (kind == "water" and "DRANK " or "ATE ") .. def.name .. "  " .. summary)
				floatingText(position, summary, GREEN)
			end
		end

		item.ready = false
		for _, part in ipairs(parts) do
			part.Transparency = 1
			part.CanCollide = false
		end
		billboard.Enabled = false
		click.MaxActivationDistance = 0

		task.delay(CONFIG.foodRespawn, function()
			if not item.ready then
				item.ready = true
				for _, part in ipairs(parts) do
					part.Transparency = baseAlpha[part] or 0
				end
				billboard.Enabled = true
				click.MaxActivationDistance = 10
			end
		end)
	end)
end

local function makeFlashlightPickup(position)
	-- v62: detailed yellow service flashlight lying along Z: barrel, flared head,
	-- dark bezel, glowing lens with a soft PointLight, rubber grip band with
	-- bright ribs, tail cap, top switch and a side belt clip.
	local yellow = Color3.fromRGB(230, 190, 60)
	local yellowDark = Color3.fromRGB(204, 164, 44)
	local steel = Color3.fromRGB(92, 96, 104)
	local function laying(name, length, diameter, dz, color, material, opts)
		opts = opts or {}
		return newPart({
			Name = name,
			Size = Vector3.new(length, diameter, diameter),
			CFrame = CFrame.new(position + Vector3.new(0, 0.5 + (opts.dy or 0), dz)) * CFrame.Angles(0, math.rad(90), 0),
			Color = color,
			Material = material or Enum.Material.Metal,
			Shape = Enum.PartType.Cylinder,
			CanCollide = false,
			CanQuery = opts.query ~= false,
			CastShadow = opts.shadow ~= false,
		}, workspace)
	end
	local body = laying("Flashlight", 1.62, 0.72, 0.05, yellow, Enum.Material.Metal)
	laying("Head", 0.56, 0.96, -1.02, yellowDark, Enum.Material.Metal)
	laying("Bezel", 0.1, 1.04, -1.32, steel, Enum.Material.Metal)
	local lens = laying("Lens", 0.12, 0.84, -1.39, Color3.fromRGB(255, 246, 214), Enum.Material.Neon, { query = false, shadow = false })
	local lensGlow = Instance.new("PointLight")
	lensGlow.Name = "LensGlow"
	lensGlow.Color = Color3.fromRGB(255, 240, 200)
	lensGlow.Brightness = 0.55
	lensGlow.Range = 5.5
	lensGlow.Shadows = false
	lensGlow.Parent = lens
	laying("TailCap", 0.24, 0.78, 0.96, Color3.fromRGB(52, 54, 62), Enum.Material.Metal)
	laying("TailRing", 0.06, 0.84, 0.83, yellow, Enum.Material.Metal)
	laying("GripBand", 0.42, 0.765, 0.3, Color3.fromRGB(44, 46, 54), Enum.Material.Rubber, { query = false })
	laying("GripRibA", 0.05, 0.79, 0.17, yellow, Enum.Material.Metal, { query = false })
	laying("GripRibB", 0.05, 0.79, 0.43, yellow, Enum.Material.Metal, { query = false })
	newPart({
		Name = "Switch",
		Size = Vector3.new(0.18, 0.12, 0.34),
		CFrame = CFrame.new(position + Vector3.new(0, 0.9, 0.58)),
		Color = Color3.fromRGB(208, 64, 52),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	newPart({
		Name = "BeltClip",
		Size = Vector3.new(0.06, 0.1, 0.62),
		CFrame = CFrame.new(position + Vector3.new(0.38, 0.5, 0.34)),
		Color = Color3.fromRGB(70, 74, 82),
		Material = Enum.Material.Metal,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(190, 54)
	billboard.StudsOffset = Vector3.new(0, 1.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	-- v59: no text on items - label stays detached from the world
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 235, 160)
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.2
	label.Text = "FLASHLIGHT\nCLICK TO TAKE"
	label.Parent = billboard
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 11
	limit.Parent = label

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 10
	click.Parent = body
	click.MouseClick:Connect(function(player)
		if State.flashlight[player] then
			notify(player, "YOU ALREADY HAVE A FLASHLIGHT")
			return
		end
		State.flashlight[player] = true
		attachFlashlight(player)
		notify(player, "FLASHLIGHT FOUND - YOUR PATH IS LIT")
	end)
end

local function makeCashStash(position, amount, id)
	-- v62: a small pile of banded banknote bundles, a loose bill with a gold
	-- seal and scattered gold coins. All parts live in a CashStash model and the
	-- ClickDetector is parented to the model so every part of the pile is clickable.
	local model = Instance.new("Model")
	model.Name = "CashStash"
	local function cashPart(props)
		local part = newPart(props, model)
		-- v62: Model-parented ClickDetector - every part of the pile can be clicked.
		part.CanQuery = true
		return part
	end
	local green = Color3.fromRGB(84, 150, 88)
	local greenLight = Color3.fromRGB(104, 170, 104)
	local edgeGreen = Color3.fromRGB(50, 104, 60)
	local band = Color3.fromRGB(236, 226, 196)
	local bundles = {
		{ size = Vector3.new(2.3, 0.34, 1.25), off = Vector3.new(0, 0.2, 0), yaw = math.rad(-10), color = green, bandX = -0.08 },
		{ size = Vector3.new(2.1, 0.32, 1.15), off = Vector3.new(0.08, 0.53, 0.04), yaw = math.rad(7), color = greenLight, bandX = 0.1 },
		{ size = Vector3.new(2.05, 0.32, 1.12), off = Vector3.new(-0.06, 0.85, -0.03), yaw = math.rad(-4), color = green, bandX = -0.06 },
	}
	local base
	for index, b in ipairs(bundles) do
		local cf = CFrame.new(position + b.off) * CFrame.Angles(0, b.yaw, 0)
		local bundle = cashPart({
			Name = index == 1 and "Cash" or ("CashBundle" .. index),
			Size = b.size,
			CFrame = cf,
			Color = b.color,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
		base = base or bundle
		-- dark note-stack grooves on the front face
		for groove = -1, 1, 2 do
			cashPart({
				Name = "CashEdge" .. index,
				Size = Vector3.new(b.size.X * 0.94, 0.035, 0.035),
				CFrame = cf * CFrame.new(0, groove * 0.07, -b.size.Z * 0.5 - 0.014),
				Color = edgeGreen,
				Material = Enum.Material.SmoothPlastic,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			})
		end
		cashPart({
			Name = "CashBand" .. index,
			Size = Vector3.new(0.44, b.size.Y + 0.045, b.size.Z + 0.04),
			CFrame = cf * CFrame.new(b.bandX, 0, 0),
			Color = band,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		})
	end
	-- loose top bill with a gold seal
	local billCF = CFrame.new(position + Vector3.new(0.1, 1.04, 0.08)) * CFrame.Angles(0.06, 0.32, 0.05)
	cashPart({
		Name = "CashLooseBill",
		Size = Vector3.new(1.5, 0.04, 0.86),
		CFrame = billCF,
		Color = greenLight,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	cashPart({
		Name = "CashSeal",
		Size = Vector3.new(0.2, 0.05, 0.2),
		CFrame = billCF * CFrame.new(0.42, 0.03, 0.04),
		Color = Color3.fromRGB(238, 198, 86),
		Material = Enum.Material.Metal,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	})
	-- scattered gold coins on the ground to the right of the pile
	local coins = {
		{ Vector3.new(1.04, 0.05, -0.34), 0.0, Color3.fromRGB(240, 200, 88) },
		{ Vector3.new(1.18, 0.05, -0.17), 0.4, Color3.fromRGB(224, 180, 68) },
		{ Vector3.new(0.99, 0.045, 0.02), 0.9, Color3.fromRGB(236, 194, 80) },
		{ Vector3.new(1.18, 0.13, -0.17), -0.2, Color3.fromRGB(244, 208, 98) },
		{ Vector3.new(1.26, 0.05, -0.46), 0.2, Color3.fromRGB(228, 186, 72) },
	}
	for index, c in ipairs(coins) do
		cashPart({
			Name = "CashCoin" .. index,
			Size = Vector3.new(0.085, 0.42, 0.42),
			CFrame = CFrame.new(position + c[1]) * CFrame.Angles(0, c[2], math.rad(90)),
			Color = c[3],
			Material = Enum.Material.Metal,
			Shape = Enum.PartType.Cylinder,
			CanCollide = false,
			CanQuery = false,
			CastShadow = index == 4 or index == 1,
		})
	end
	model.PrimaryPart = base
	model.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(170, 50)
	billboard.StudsOffset = Vector3.new(0, 1.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	-- v59: no text on items - label stays detached from the world

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.6, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(150, 240, 150)
	title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	title.TextStrokeTransparency = 0.2
	title.Text = "CASH +" .. amount
	title.Parent = billboard
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 12
	limit.Parent = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.35, 0)
	sub.Position = UDim2.fromScale(0, 0.6)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(210, 220, 210)
	sub.Text = "CLICK TO LOOT"
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 8
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 10
	click.Parent = model
	click.MouseClick:Connect(function(player)
		local stats = getStats(player)
		if not stats then
			return
		end
		State.looted[player] = State.looted[player] or {}
		if State.looted[player][id] then
			notify(player, "ALREADY LOOTED")
			return
		end
		State.looted[player][id] = true
		stats.Coins.Value += amount
		floatingText(position, "+" .. amount .. " COINS", GOLD)
		SFX.coin(position, 0.6)
		notify(player, "FOUND " .. amount .. " COINS")
	end)
end

local function makeGunRack(weaponId, position)
	local weapon = WEAPON_BY_ID[weaponId]
	local stand = newPart({
		Name = "GunRack",
		Size = Vector3.new(5.2, 2, 2),
		CFrame = CFrame.new(position + Vector3.new(0, 1, 0)),
		Color = Color3.fromRGB(138, 140, 146),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)

	newPart({
		Name = "GunRackTop",
		Size = Vector3.new(5.8, 0.25, 2.4),
		CFrame = CFrame.new(position + Vector3.new(0, 2.05, 0)),
		Color = Color3.fromRGB(164, 166, 172),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)

	local displayModel = (buildGunDisplay(
		weapon,
		nil,
		CFrame.new(position + Vector3.new(0, 3.2, 0)) * CFrame.Angles(0, math.rad(90), 0),
		workspace
	))

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(190, 56)
	billboard.StudsOffset = Vector3.new(0, 4.1, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 50
	-- v59: no text on items - label stays detached from the world

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.6, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	title.TextStrokeTransparency = 0.2
	title.Text = weapon.name
	title.Parent = billboard
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 13
	titleLimit.Parent = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.35, 0)
	sub.Position = UDim2.fromScale(0, 0.6)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(255, 215, 120)
	-- Tier 1 racks say "FREE - CLICK TO TAKE"; tier 2-5 racks show their
	-- survival requirement (e.g. "TIER 4 - SURVIVE 10:00 IN ONE RUN").
	local baseText = (State.gunTierLabel and State.gunTierLabel(weaponId)) or "FREE - CLICK TO TAKE"
	sub.Text = baseText
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 9
	subLimit.Parent = sub

	-- v57: racks are finite per restock window. Taking the gun empties the
	-- rack (display hidden, countdown text) until the restock loop puts it
	-- back after CONFIG.gunRackRespawn seconds.
	local rack = {
		weaponId = weaponId,
		weaponName = weapon.name,
		sub = sub,
		display = displayModel,
		baseText = baseText,
		baseColor = Color3.fromRGB(255, 215, 120),
		position = position,
		ready = true,
		readyAt = 0,
		lastWait = {},
		lastLock = {},
	}
	table.insert(State.gunRacks, rack)

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 12
	click.Parent = stand
	click.MouseClick:Connect(function(player)
		if not player or not player.Parent then
			return
		end
		local now = os.clock()
		if not rack.ready then
			if now - (rack.lastWait[player] or 0) > 1.2 then
				rack.lastWait[player] = now
				notify(
					player,
					rack.weaponName .. " RESTOCKING - "
						.. formatDuration(math.max(0, math.ceil(rack.readyAt - now))) .. " LEFT"
				)
			end
			return
		end
		if State.weaponTierCheck then
			local allowed, reason = State.weaponTierCheck(player, weaponId)
			if not allowed then
				if now - (rack.lastLock[player] or 0) > 0.8 then
					rack.lastLock[player] = now
					notify(player, rack.weaponName .. " LOCKED - " .. (reason or "SURVIVE LONGER IN ONE RUN"))
				end
				return
			end
		end
		-- noDrop = true: a gun you cannot fit (weaker than your loadout while
		-- slots are full) stays on the rack instead of spawning a pickup.
		local took = acquireWeapon(player, weaponId, true)
		if not took then
			return
		end
		rack.ready = false
		rack.readyAt = now + CONFIG.gunRackRespawn
		if rack.display then
			rack.display.Parent = nil
		end
		rack.lastWait = {}
		rack.lastLock = {}
		rack.sub.Text = "TAKEN - RESTOCKS IN " .. formatDuration(math.ceil(CONFIG.gunRackRespawn))
		rack.sub.TextColor3 = Color3.fromRGB(196, 204, 216)
		SFX.coin(position + Vector3.new(0, 2.2, 0), 0.35)
	end)
end

local function makeTombstone(x, z, angle)
	newPart({
		Name = "Tombstone",
		Size = Vector3.new(2, 2.8, 0.4),
		CFrame = CFrame.new(x, 1.4, z) * CFrame.Angles(0, math.rad(angle), 0),
		Color = Color3.fromRGB(148, 150, 156),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
end

local function makeTent(x, z)
	for _, offset in ipairs({
		Vector2.new(-5, -4), Vector2.new(5, -4), Vector2.new(-5, 4), Vector2.new(5, 4),
	}) do
		newPart({
			Name = "TentPost",
			Size = Vector3.new(0.35, 5, 0.35),
			CFrame = CFrame.new(x + offset.X, 2.5, z + offset.Y),
			Color = Color3.fromRGB(96, 100, 92),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, workspace)
	end
	newPart({
		Name = "TentRoof",
		Size = Vector3.new(12, 0.3, 10),
		CFrame = CFrame.new(x, 5.1, z) * CFrame.Angles(math.rad(-4), 0, 0),
		Color = Color3.fromRGB(112, 126, 96),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	makeLamp(Vector3.new(x, 4.4, z), 1.2, 22)
end

----------------------------------------------------------------
-- BUILDING STYLES + FURNISHING
----------------------------------------------------------------
local FOOD_LIFT = { burger = 0.475, soda = 0.125, beans = 0.075, medkit = 0, water = 0 }

local function makeFoodOnTop(kind, x, z, topY)
	local lift = FOOD_LIFT[kind] or 0.25
	makeFood(Vector3.new(x, topY + lift, z), kind)
end

local function makeFoodOnTable(kind, x, z, tableTopY)
	makeFoodOnTop(kind, x, z, tableTopY + 0.125)
end

local function addGableRoof(cx, cz, width, depth, height, roofColor, opts)
	opts = opts or {}
	local slope = math.rad(24)
	local panelDepth = (depth * 0.5) / math.cos(slope) + 1.5
	local roofMaterial = opts.roofMaterial or Enum.Material.SmoothPlastic
	for _, side in ipairs({ -1, 1 }) do
		newPart({
			Name = "GableRoof",
			Size = Vector3.new(width + 2, 0.5, panelDepth),
			CFrame = CFrame.new(cx, height + 1.2, cz + side * depth * 0.25)
				* CFrame.Angles(side * slope, 0, 0),
			Color = roofColor,
			Material = roofMaterial,
			CanCollide = true,
		}, workspace)
		local eaveY = height + 1.2 - math.sin(slope) * (panelDepth * 0.5)
		local eaveZ = cz + side * (depth * 0.25 + math.cos(slope) * panelDepth * 0.5)
		newPart({
			Name = "GableEave",
			Size = Vector3.new(width + 2.3, 0.32, 0.42),
			CFrame = CFrame.new(cx, eaveY - 0.05, eaveZ),
			Color = roofColor:Lerp(Color3.fromRGB(240, 240, 240), 0.28),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
	end
	local peakY = height + 1.2 + math.sin(slope) * (panelDepth * 0.5)
	newPart({
		Name = "RoofRidge",
		Size = Vector3.new(width + 2.4, 0.42, 0.8),
		CFrame = CFrame.new(cx, peakY + 0.08, cz),
		Color = roofColor:Lerp(Color3.fromRGB(255, 255, 255), 0.2),
		Material = roofMaterial,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
end

local function addAwning(cx, cz, depth, height, color, north)
	local dirZ = north and 1 or -1
	local stripeLight = color:Lerp(Color3.fromRGB(250, 244, 230), 0.62)
	local centerY = height - 1.2
	local centerZ = cz + dirZ * (depth * 0.5 + 2.2)
	local tilt = math.rad(16) * dirZ
	for index = 1, 5 do
		local x = cx + (index - 3) * 2.4
		local stripeColor = (index % 2 == 1) and color or stripeLight
		newPart({
			Name = "AwningStripe",
			Size = Vector3.new(2.4, 0.28, 5),
			CFrame = CFrame.new(x, centerY, centerZ) * CFrame.Angles(tilt, 0, 0),
			Color = stripeColor,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	local outerY = centerY - math.sin(math.rad(16)) * 2.5
	local outerZ = centerZ + dirZ * math.cos(math.rad(16)) * 2.5
	for index = 1, 5 do
		local x = cx + (index - 3) * 2.4
		local stripeColor = (index % 2 == 1) and color or stripeLight
		newPart({
			Name = "AwningValance",
			Size = Vector3.new(2.4, 0.6, 0.14),
			CFrame = CFrame.new(x, outerY - 0.28, outerZ + dirZ * 0.02),
			Color = stripeColor,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
	end
	local postH = math.max(2, outerY - 0.35)
	for _, side in ipairs({ -1, 1 }) do
		newPart({
			Name = "AwningPost",
			Size = Vector3.new(0.22, postH, 0.22),
			CFrame = CFrame.new(cx + side * 5.6, postH * 0.5, outerZ - dirZ * 0.25),
			Color = Color3.fromRGB(72, 76, 86),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
end

local function addPorchColumns(cx, cz, width, depth)
	for _, side in ipairs({ -1, 1 }) do
		newPart({
			Name = "PorchColumn",
			Size = Vector3.new(0.6, 8.2, 0.6),
			CFrame = CFrame.new(cx + side * width * 0.3, 4.1, cz - depth * 0.5 - 2),
			Color = Color3.fromRGB(228, 226, 220),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	newPart({
		Name = "PorchBeam",
		Size = Vector3.new(width * 0.62, 0.45, 0.55),
		CFrame = CFrame.new(cx, 8.45, cz - depth * 0.5 - 2),
		Color = Color3.fromRGB(228, 226, 220),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
end

local function addTrailerWheels(cx, cz, width, depth)
	for _, side in ipairs({ -1, 1 }) do
		for _, offsetX in ipairs({ -width * 0.3, width * 0.3 }) do
			newPart({
				Name = "TrailerWheel",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.6, 1.4, 1.4),
				CFrame = CFrame.new(cx + offsetX, 1, cz + side * (depth * 0.5 + 0.3))
					* CFrame.Angles(0, math.rad(90), 0),
				Color = Color3.fromRGB(44, 44, 50),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = false,
			}, workspace)
		end
	end
end

local function addRubble(cx, cz)
	for _ = 1, 7 do
		newPart({
			Name = "Rubble",
			Size = Vector3.new(math.random(1, 3), math.random(1, 2), math.random(1, 3)),
			CFrame = CFrame.new(cx + math.random(-14, 14), 0.7, cz + math.random(-9, 9))
				* CFrame.Angles(math.random() * 0.4, math.random() * math.pi, 0.2),
			Color = Color3.fromRGB(94, 92, 90),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	for _, offset in ipairs({
		Vector2.new(-16, -12), Vector2.new(16, -12),
		Vector2.new(-16, 12), Vector2.new(16, 12),
	}) do
		local height = math.random(3, 8)
		newPart({
			Name = "BrokenColumn",
			Size = Vector3.new(1.3, height, 1.3),
			CFrame = CFrame.new(cx + offset.X, height * 0.5, cz + offset.Y),
			Color = Color3.fromRGB(110, 108, 104),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
end

-- v59: residential houses hold at most 3 loose pickups - up to two food/water
-- items on the table plus the cash stash when the house has one. Flashlights,
-- wood piles and upstairs snack stashes were removed; the house closet is the
-- real loot now (see HOUSE CLOSETS + BANDAGES before BOOT).
local function furnishHouse(cx, cz, w, d, foods, flashlight, cashAmount, cashId)
	makeTable(cx, cz + 3, 8, 3.5, 2.3)
	local picks = {}
	for _, kind in ipairs(foods or {}) do
		if #picks < 2 then
			table.insert(picks, kind)
		end
	end
	for _, fallback in ipairs({ "water", "beans" }) do
		if #picks >= 2 then
			break
		end
		table.insert(picks, fallback)
	end
	for index, kind in ipairs(picks) do
		local x = cx + (index - (#picks + 1) * 0.5) * 3.2
		makeFoodOnTable(kind, x, cz + 3, 2.3)
	end
	if cashAmount and cashAmount > 0 then
		makeCashStash(Vector3.new(cx + w * 0.3, 0, cz + d * 0.22), cashAmount, cashId)
	end
end

local function furnishShop(cx, cz, w, d, items, cashAmount, cashId)
	local areaZ = cz + d * 0.16
	local tableWidth = math.min(26, w - 12)
	makeTable(cx, areaZ, tableWidth, 3.5, 2.4)
	local count = #items
	for index, kind in ipairs(items) do
		local x = cx + (index - (count + 1) * 0.5) * 5.5
		makeFoodOnTable(kind, x, areaZ, 2.4)
	end
	makeCashStash(Vector3.new(cx + w * 0.3, 2.3, areaZ), cashAmount, cashId)
	makeFoodOnTable("water", cx - (tableWidth * 0.5 - 1.3), areaZ, 2.4)
end

local function furnishGunShop(cx, cz, w, d, racks, cashAmount, cashId, medkit)
	local rackZ = cz + d * 0.5 - 2.9
	local count = #racks
	local spacing = count > 1 and math.min(9, (w - 12) / (count - 1)) or 0
	for index, weaponId in ipairs(racks) do
		local x = cx + (index - (count + 1) * 0.5) * spacing
		makeGunRack(weaponId, Vector3.new(x, 0, rackZ))
	end

	makeTable(cx, cz - 3, 14, 3.5, 2.4)
	makeCashStash(Vector3.new(cx, 2.3, cz - 3), cashAmount, cashId)
	makeFoodOnTable("water", cx + 5, cz - 3, 2.4)
	if medkit then
		makeFoodOnTable("medkit", cx - 5, cz - 3, 2.4)
	end
end

local function addUpstairs(cx, cz, w, d, cashAmount, cashId)
	local platformY = 7
	newPart({
		Name = "UpstairsFloor",
		Size = Vector3.new(w - 10, 0.3, d - 10),
		CFrame = CFrame.new(cx, platformY, cz),
		Color = Color3.fromRGB(168, 160, 146),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)

	local truss = Instance.new("TrussPart")
	truss.Name = "HouseLadder"
	truss.Size = Vector3.new(2, platformY, 2)
	truss.CFrame = CFrame.new(cx + w * 0.5 - 3.5, platformY * 0.5, cz)
	truss.Anchored = true
	truss.Color = Color3.fromRGB(146, 150, 160)
	truss.Material = Enum.Material.SmoothPlastic
	truss.Parent = workspace

	-- v59: no loose pickups upstairs - the landing is decor only so a house
	-- never exceeds its 3-item budget (the cashAmount / cashId params remain
	-- for the existing placeTwoStory call).
end

----------------------------------------------------------------
-- RANDOM TOWN: 15 extra buildings that move every server
----------------------------------------------------------------
local function placeCabin(cx, cz)
	buildBuilding(cx, cz, 28, 24, 10, Color3.fromRGB(198, 180, 154), Color3.fromRGB(76, 80, 88), {
		house = true, noRoof = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(158, 150, 138), trimColor = Color3.fromRGB(240, 236, 228),
		chimney = true, rails = true, chimneyColor = Color3.fromRGB(148, 134, 122),
	})
	addGableRoof(cx, cz, 28, 24, 10, Color3.fromRGB(76, 80, 88), { roofMaterial = Enum.Material.SmoothPlastic })
	makeSign("ABANDONED CABIN", Vector3.new(cx, 14.5, cz - 12), 18)
	furnishHouse(cx, cz, 28, 24, { "beans", "medkit" }, true, 40, "cabin_cash")
end

local function placeTwoStory(cx, cz)
	buildBuilding(cx, cz, 34, 28, 14, Color3.fromRGB(178, 190, 204), Color3.fromRGB(72, 78, 90), {
		house = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(160, 152, 138), trimColor = Color3.fromRGB(240, 240, 236),
		chimney = true, chimneyColor = Color3.fromRGB(150, 138, 128),
	})
	makeSign("TWO-STORY HOUSE", Vector3.new(cx, 18.5, cz - 14), 18)
	furnishHouse(cx, cz, 34, 28, { "soda" }, false, 0, nil)
	addUpstairs(cx, cz, 34, 28, 55, "twostory_cash")
end

local function placeTrailer(cx, cz)
	buildBuilding(cx, cz, 32, 16, 9, Color3.fromRGB(210, 214, 220), Color3.fromRGB(122, 128, 138), {
		house = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(166, 168, 172), trimColor = Color3.fromRGB(240, 242, 244),
		rails = true,
	})
	makeSign("OLD TRAILER", Vector3.new(cx, 12.5, cz - 8), 16)
	furnishHouse(cx, cz, 32, 16, { "soda", "burger" }, false, 35, "trailer_cash")
	addTrailerWheels(cx, cz, 32, 16)
end

local function placeFarmhouse(cx, cz)
	buildBuilding(cx, cz, 40, 32, 11, Color3.fromRGB(228, 218, 198), Color3.fromRGB(94, 98, 108), {
		house = true, noRoof = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(166, 156, 140), trimColor = Color3.fromRGB(244, 242, 236),
		chimney = true, rails = true, chimneyColor = Color3.fromRGB(160, 146, 134),
	})
	addGableRoof(cx, cz, 40, 32, 11, Color3.fromRGB(94, 98, 108), { roofMaterial = Enum.Material.SmoothPlastic })
	addPorchColumns(cx, cz, 40, 32)
	makeSign("FARMHOUSE", Vector3.new(cx, 16.5, cz - 16), 16)
	furnishHouse(cx, cz, 40, 32, { "beans", "medkit" }, true, 50, "farmhouse_cash")
end

local function placeMansion(cx, cz)
	buildBuilding(cx, cz, 50, 36, 13, Color3.fromRGB(202, 200, 208), Color3.fromRGB(68, 70, 80), {
		house = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(176, 172, 168), trimColor = Color3.fromRGB(244, 244, 242),
		foundationColor = Color3.fromRGB(126, 126, 132), windowColor = Color3.fromRGB(136, 182, 214),
		rails = true,
	})
	makeSign("RUINED MANSION", Vector3.new(cx, 17.5, cz - 18), 18)
	furnishHouse(cx, cz, 50, 36, { "medkit" }, true, 60, "mansion_cash")
end

local function placeGrocery(cx, cz)
	buildBuilding(cx, cz, 42, 30, 10, Color3.fromRGB(170, 198, 172), Color3.fromRGB(86, 98, 92), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(176, 174, 168), trimColor = Color3.fromRGB(240, 242, 238),
		roofUnit = true,
	})
	addAwning(cx, cz, 30, 10, Color3.fromRGB(70, 150, 96))
	makeSign("GROCERY STORE", Vector3.new(cx, 13.5, cz - 15), 18)
	furnishShop(cx, cz, 42, 30, { "burger", "soda", "beans", "burger" }, 60, "grocery_cash")
	makeLamp(Vector3.new(cx, 8, cz), 1.5, 28)
end

local function placePharmacy(cx, cz)
	buildBuilding(cx, cz, 34, 26, 10, Color3.fromRGB(232, 236, 236), Color3.fromRGB(84, 108, 116), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(182, 184, 188), trimColor = Color3.fromRGB(246, 248, 248),
		windowColor = Color3.fromRGB(140, 190, 214), roofUnit = true,
	})
	addAwning(cx, cz, 26, 10, Color3.fromRGB(74, 160, 180))
	makeSign("PHARMACY", Vector3.new(cx, 13.5, cz - 13), 16)
	furnishShop(cx, cz, 34, 26, { "medkit", "medkit", "medkit", "soda" }, 50, "pharmacy_cash")
	makeLamp(Vector3.new(cx, 8, cz), 1.5, 26)
end

local function placeHardware(cx, cz)
	buildBuilding(cx, cz, 42, 30, 11, Color3.fromRGB(206, 172, 134), Color3.fromRGB(96, 86, 78), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(172, 168, 160), trimColor = Color3.fromRGB(240, 236, 228),
		roofUnit = true,
	})
	addAwning(cx, cz, 30, 11, Color3.fromRGB(224, 150, 66))
	makeSign("HARDWARE STORE", Vector3.new(cx, 14.5, cz - 15), 18)
	furnishShop(cx, cz, 42, 30, { "beans", "soda", "medkit" }, 55, "hardware_cash")
	makeGunRack("flamethrower", Vector3.new(cx + 16.4, 0, cz + 6))
	makeGunRack("frostcannon", Vector3.new(cx + 16.4, 0, cz - 5))
	makeGunRack("axe", Vector3.new(cx + 16.4, 0, cz - 11))
	local tableZ = cz + 11
	makeTable(cx - 10, tableZ, 5, 3.5, 1.8)
	makeFlashlightPickup(Vector3.new(cx - 10, 1.825, tableZ))
	makeTable(cx + 9, tableZ, 5, 3.5, 1.8)
	makeFlashlightPickup(Vector3.new(cx + 9, 1.825, tableZ))
	if State.makeWoodPickup then
		State.makeWoodPickup(cx - 17, cz + 10.5, 0.3)
		State.makeWoodPickup(cx + 16.5, cz + 10.8, 0.3)
	end
end

local function placeLiquor(cx, cz)
	buildBuilding(cx, cz, 34, 24, 10, Color3.fromRGB(190, 178, 208), Color3.fromRGB(88, 82, 102), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(168, 162, 160), trimColor = Color3.fromRGB(242, 240, 246),
		roofUnit = true,
	})
	addAwning(cx, cz, 24, 10, Color3.fromRGB(152, 122, 192))
	makeSign("LIQUOR STORE", Vector3.new(cx, 13.5, cz - 12), 16)
	furnishShop(cx, cz, 34, 24, { "soda", "soda", "soda", "soda" }, 45, "liquor_cash")
	makeGunRack("molotov", Vector3.new(cx + 11.5, 0, cz - 9.3))
end

local function placeClothing(cx, cz)
	buildBuilding(cx, cz, 36, 26, 10, Color3.fromRGB(168, 188, 216), Color3.fromRGB(80, 88, 102), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(174, 170, 164), trimColor = Color3.fromRGB(242, 244, 248),
		windowColor = Color3.fromRGB(140, 184, 222), roofUnit = true,
	})
	addAwning(cx, cz, 26, 10, Color3.fromRGB(90, 140, 210))
	makeSign("CLOTHING STORE", Vector3.new(cx, 13.5, cz - 13), 18)
	furnishShop(cx, cz, 36, 26, { "soda", "medkit" }, 50, "clothing_cash")
	makeTable(cx + 8.6, cz + 8.3, 5, 3.5, 1.8)
	makeFlashlightPickup(Vector3.new(cx + 8.6, 1.825, cz + 8.3))
end

local function placePolice(cx, cz)
	buildBuilding(cx, cz, 44, 30, 11, Color3.fromRGB(148, 166, 198), Color3.fromRGB(64, 72, 90), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(184, 186, 190), trimColor = Color3.fromRGB(236, 238, 242),
		windowColor = Color3.fromRGB(140, 182, 218), roofUnit = true,
	})
	makeSign("POLICE STATION", Vector3.new(cx, 14.5, cz - 15), 18)
	furnishGunShop(cx, cz, 44, 30, { "smg", "rifle", "carbine", "autoshotgun" }, 70, "police_cash", true)
	makeLamp(Vector3.new(cx + 8, 8.5, cz), 1.5, 28)
end

local function placeHunting(cx, cz)
	buildBuilding(cx, cz, 38, 28, 11, Color3.fromRGB(182, 198, 164), Color3.fromRGB(86, 94, 78), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(164, 158, 144), trimColor = Color3.fromRGB(240, 240, 234),
		chimney = true, chimneyColor = Color3.fromRGB(150, 142, 128),
	})
	makeSign("HUNTING STORE", Vector3.new(cx, 14.5, cz - 14), 18)
	furnishGunShop(cx, cz, 38, 28, { "rifle", "sniper", "shotgun", "crossbow" }, 50, "hunting_cash", false)
	makeGunRack("dagger", Vector3.new(cx + 13, 0, cz - 11.3))
end

local function placeSurplus(cx, cz)
	buildBuilding(cx, cz, 44, 30, 11, Color3.fromRGB(178, 186, 152), Color3.fromRGB(92, 96, 84), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(170, 170, 162), trimColor = Color3.fromRGB(238, 240, 234),
		roofUnit = true,
	})
	makeSign("MILITARY SURPLUS", Vector3.new(cx, 14.5, cz - 15), 20)
	furnishGunShop(cx, cz, 44, 30, { "lmg", "minigun", "grenadelauncher", "shotgun" }, 60, "surplus_cash", true)
	makeGunRack("shuriken", Vector3.new(cx + 16, 0, cz - 12.3))
end

local function placeBlackMarket(cx, cz)
	buildBuilding(cx, cz, 32, 24, 10, Color3.fromRGB(142, 122, 142), Color3.fromRGB(72, 66, 76), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(158, 152, 154), trimColor = Color3.fromRGB(236, 230, 236),
	})
	makeSign("BLACK MARKET", Vector3.new(cx, 13.5, cz - 12), 16)
	furnishGunShop(cx, cz, 32, 24, { "railgun", "tesla", "doomsday" }, 80, "blackmarket_cash", false)
	makeLamp(Vector3.new(cx, 8, cz), 1.4, 26)
end

local function placePawn(cx, cz)
	buildBuilding(cx, cz, 34, 26, 10, Color3.fromRGB(214, 194, 162), Color3.fromRGB(96, 88, 80), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(168, 160, 148), trimColor = Color3.fromRGB(242, 238, 230),
		roofUnit = true,
	})
	makeSign("PAWN SHOP", Vector3.new(cx, 13.5, cz - 13), 16)
	furnishGunShop(cx, cz, 34, 26, { "smg", "magnum", "shotgun" }, 65, "pawn_cash", false)
	makeGunRack("spikedbat", Vector3.new(cx + 11.5, 0, cz - 10.4))
end

local NEW_TOWN = {
	{ w = 28, d = 24, place = placeCabin },
	{ w = 34, d = 28, place = placeTwoStory },
	{ w = 32, d = 16, place = placeTrailer },
	{ w = 40, d = 32, place = placeFarmhouse },
	{ w = 50, d = 36, place = placeMansion },
	{ w = 42, d = 30, place = placeGrocery },
	{ w = 34, d = 26, place = placePharmacy },
	{ w = 42, d = 30, place = placeHardware },
	{ w = 34, d = 24, place = placeLiquor },
	{ w = 36, d = 26, place = placeClothing },
	{ w = 44, d = 30, place = placePolice },
	{ w = 38, d = 28, place = placeHunting },
	{ w = 44, d = 30, place = placeSurplus },
	{ w = 32, d = 24, place = placeBlackMarket },
	{ w = 34, d = 26, place = placePawn },
}

-- Building lots for the 15 random town buildings live in buildWorld (see
-- TOWN_LOTS there) to keep the main chunk's local-variable count under the
-- Luau register limit.

----------------------------------------------------------------
-- TURRETS
----------------------------------------------------------------
local function buildTurret(position, owner)
	local base = newPart({
		Name = "TurretBase",
		Size = Vector3.new(2.8, 3.2, 2.8),
		CFrame = CFrame.new(position.X, 1.6, position.Z),
		Color = Color3.fromRGB(84, 90, 102),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)

	local headPosition = Vector3.new(position.X, 4.1, position.Z)
	local head = newPart({
		Name = "TurretHead",
		Size = Vector3.new(2.1, 1.5, 2.1),
		CFrame = CFrame.new(headPosition),
		Color = Color3.fromRGB(150, 158, 170),
		Material = Enum.Material.Metal,
		CanCollide = false,
	}, workspace)

	local barrel = newPart({
		Name = "TurretBarrel",
		Size = Vector3.new(0.38, 0.38, 2.6),
		CFrame = CFrame.new(headPosition),
		Color = Color3.fromRGB(30, 32, 38),
		Material = Enum.Material.Metal,
		CanCollide = false,
	}, workspace)

	local statusLight = newPart({
		Name = "TurretLight",
		Size = Vector3.new(0.5, 0.5, 0.5),
		CFrame = CFrame.new(headPosition + Vector3.new(0, 1.1, 0)),
		Color = Color3.fromRGB(255, 90, 60),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	return {
		owner = owner,
		base = base,
		head = head,
		barrel = barrel,
		light = statusLight,
		headPosition = headPosition,
		lastDir = Vector3.new(0, 0, -1),
		angle = 0,
		lastShot = 0,
		retargetAt = 0,
		target = nil,
	}
end

local function refreshTurretSign()
	local sign = State.turretSign
	if not sign then
		return
	end
	if #State.turrets < #TURRET_SLOTS then
		sign.title.Text = "BUILD TURRET"
		sign.price.Text = CONFIG.turretCost .. " COINS"
		sign.blurb.Text = "Auto-gun  (" .. #State.turrets .. "/" .. #TURRET_SLOTS .. " built)"
	elseif State.turretLevel < CONFIG.maxTurretLevel then
		sign.title.Text = "UPGRADE TURRETS"
		sign.price.Text = CONFIG.turretUpgradeCost .. " COINS"
		sign.blurb.Text = "DMG " .. turretDamage() .. " -> " .. (turretDamage() + CONFIG.turretDamagePerLevel)
			.. "   RNG " .. turretRange() .. " -> " .. (turretRange() + CONFIG.turretRangePerLevel)
	else
		sign.title.Text = "TURRETS MAXED"
		sign.price.Text = "MAX LEVEL"
		sign.blurb.Text = "DMG " .. turretDamage() .. "   RNG " .. turretRange()
	end
end

----------------------------------------------------------------
-- PURCHASES
----------------------------------------------------------------
local function buyDamage(player)
	local level = State.damageLevel[player] or 0
	if level >= CONFIG.maxDamageLevel then
		notify(player, "DAMAGE IS MAXED")
		return
	end
	if tryCharge(player, CONFIG.damageCost) then
		State.damageLevel[player] = level + 1
		notify(player, "DAMAGE +12%  (LEVEL " .. (level + 1) .. ")")
		SFX.atPlayer(player, "levelUp")
	end
end

local function buyFire(player)
	local level = State.fireLevel[player] or 0
	if level >= CONFIG.maxFireLevel then
		notify(player, "FIRE RATE IS MAXED")
		return
	end
	if tryCharge(player, CONFIG.fireCost) then
		State.fireLevel[player] = level + 1
		notify(player, "FIRE RATE UP  (LEVEL " .. (level + 1) .. ")")
		SFX.atPlayer(player, "levelUp")
	end
end

local function buyHealth(player)
	local level = State.hpLevel[player] or 0
	if level >= CONFIG.maxHealthLevel then
		notify(player, "HEALTH IS MAXED")
		return
	end
	if tryCharge(player, CONFIG.healthCost) then
		State.hpLevel[player] = level + 1
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.MaxHealth += 25
			humanoid.Health += 25
		end
		notify(player, "MAX HEALTH UP")
		SFX.atPlayer(player, "levelUp")
	end
end

local function buyRepair(player)
	if State.wallAlive and State.wallHP >= State.wallMaxHP then
		notify(player, "WALL IS ALREADY FULL")
		return
	end
	if tryCharge(player, CONFIG.repairCost) then
		SFX.atPlayer(player, "levelUp")
		if not State.wallAlive then
			State.wallAlive = true
			State.wallHP = State.wallMaxHP
			refreshBarrier()
			announce("WALL REBUILT")
		else
			State.wallHP = math.min(State.wallMaxHP, State.wallHP + CONFIG.wallRepairAmount)
			refreshBarrier()
			notify(player, "WALL REPAIRED")
		end
	end
end

local function cycleWeapon(player)
	local loadout = State.loadout[player]
	if not loadout or #loadout < 2 then
		notify(player, "CARRY 2 GUNS TO SWAP")
		return
	end

	local current = State.weapon[player] or loadout[1]
	local index = 1
	for position, id in ipairs(loadout) do
		if id == current then
			index = position
		end
	end
	local nextIndex = (index % #loadout) + 1
	local nextId = loadout[nextIndex]
	State.weapon[player] = nextId
	equipWeapon(player, nextId)
	notify(player, "EQUIPPED " .. WEAPON_BY_ID[nextId].name .. " (" .. nextIndex .. "/" .. #loadout .. ")")
end

local function buyTurret(player)
	if #State.turrets < #TURRET_SLOTS then
		if tryCharge(player, CONFIG.turretCost) then
			local slot = TURRET_SLOTS[#State.turrets + 1]
			local turret = buildTurret(slot, player)
			table.insert(State.turrets, turret)
			refreshTurretSign()
			notify(player, "TURRET BUILT")
			SFX.atPlayer(player, "levelUp")
			announce("A TURRET IS ONLINE")
		end
		return
	end

	if State.turretLevel < CONFIG.maxTurretLevel then
		if tryCharge(player, CONFIG.turretUpgradeCost) then
			State.turretLevel += 1
			refreshTurretSign()
			notify(player, "TURRETS UPGRADED TO LEVEL " .. State.turretLevel)
			SFX.atPlayer(player, "levelUp")
		end
		return
	end

	notify(player, "TURRETS ARE MAXED")
end

local function buyWire(player)
	local alive = countAliveWires()

	if alive < #WIRE_SLOTS then
		if tryCharge(player, CONFIG.wireCost) then
			local used = {}
			for _, wire in ipairs(State.wires) do
				if not wire.dead then
					used[wire.slot] = true
				end
			end
			for slot = 1, #WIRE_SLOTS do
				if not used[slot] then
					buildWireSegment(slot, player)
					notify(player, "BARBED WIRE BUILT")
					SFX.atPlayer(player, "levelUp")
					break
				end
			end
		end
		return
	end

	if State.wireLevel < CONFIG.maxWireLevel then
		if tryCharge(player, CONFIG.wireUpgradeCost) then
			State.wireLevel += 1
			for _, wire in ipairs(State.wires) do
				if not wire.dead then
					wire.maxHP = wireMaxHP()
					wire.hp = wire.maxHP
					refreshWire(wire)
				end
			end
			refreshWireSign()
			notify(player, "WIRE UPGRADED TO LEVEL " .. State.wireLevel)
			SFX.atPlayer(player, "levelUp")
		end
		return
	end

	notify(player, "WIRE IS MAXED")
end

----------------------------------------------------------------
-- SHOP PADS
----------------------------------------------------------------
local function makePad(position, color, onBuy)
	local pad = newPart({
		Name = "ShopPad",
		Size = Vector3.new(7, 0.6, 7),
		CFrame = CFrame.new(position),
		Color = color,
		Material = Enum.Material.Neon,
		Transparency = 0.1,
		CanCollide = true,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Sign"
	billboard.Size = UDim2.fromOffset(156, 78)
	billboard.StudsOffset = Vector3.new(0, 2.9, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 90
	billboard.Parent = pad

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	frame.BackgroundTransparency = 0.12
	frame.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 1.5
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -12, 0.44, 0)
	title.Position = UDim2.fromOffset(6, 4)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Text = ""
	title.Parent = frame
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 14
	titleLimit.Parent = title

	local price = Instance.new("TextLabel")
	price.Size = UDim2.new(1, -12, 0.28, 0)
	price.Position = UDim2.new(0, 6, 0.43, 0)
	price.BackgroundTransparency = 1
	price.Font = Enum.Font.GothamBlack
	price.TextScaled = true
	price.TextColor3 = GOLD
	price.Text = ""
	price.Parent = frame
	local priceLimit = Instance.new("UITextSizeConstraint")
	priceLimit.MaxTextSize = 12
	priceLimit.Parent = price

	local blurb = Instance.new("TextLabel")
	blurb.Size = UDim2.new(1, -12, 0.24, 0)
	blurb.Position = UDim2.new(0, 6, 0.72, 0)
	blurb.BackgroundTransparency = 1
	blurb.Font = Enum.Font.Gotham
	blurb.TextScaled = true
	blurb.TextColor3 = Color3.fromRGB(180, 186, 198)
	blurb.Text = ""
	blurb.Parent = frame
	local blurbLimit = Instance.new("UITextSizeConstraint")
	blurbLimit.MaxTextSize = 9
	blurbLimit.Parent = blurb

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 18
	click.Parent = pad
	click.MouseClick:Connect(onBuy)

	return {
		pad = pad,
		title = title,
		price = price,
		blurb = blurb,
	}
end

----------------------------------------------------------------
-- LOBBY + GUN SKINS
----------------------------------------------------------------
local function buySkinSpin(player)
	local stats = getStats(player)
	if not stats then
		return
	end
	State.ownedSkins[player] = State.ownedSkins[player] or {}

	local unowned = {}
	for _, skin in ipairs(SKINS) do
		if not skin.exclusive and not State.ownedSkins[player][skin.id] then
			table.insert(unowned, skin)
		end
	end
	if #unowned == 0 then
		notify(player, "YOU OWN EVERY SPIN SKIN - BEAT THE ZOMBIE MECH FOR MECH CORE OR END THE INFECTION FOR CUREBORN")
		return
	end
	if stats.Coins.Value < CONFIG.skinCost then
		notify(player, "NEED " .. CONFIG.skinCost .. " COINS FOR A SPIN")
		return
	end

	stats.Coins.Value -= CONFIG.skinCost
	local skin = unowned[math.random(#unowned)]
	State.ownedSkins[player][skin.id] = true
	State.skin[player] = skin.id
	equipWeapon(player, State.weapon[player] or "pistol")

	if State.spinDisplay then
		State.spinDisplay.body.Color = skin.color
		State.spinDisplay.body.Material = skin.material
		State.spinDisplay.grip.Color = skin.color
		State.spinDisplay.grip.Material = skin.material
	end

	notify(player, "UNLOCKED " .. skin.name .. " SKIN!")
	SFX.atPlayer(player, "levelUp")
	floatingText(State.spinPadPosition or Vector3.new(0, 254, -700), skin.name, skin.color)
end

local function cycleSkin(player)
	local owned = State.ownedSkins[player]
	if not owned then
		notify(player, "SPIN FOR A SKIN FIRST")
		return
	end

	local list = {}
	for _, skin in ipairs(SKINS) do
		if owned[skin.id] then
			table.insert(list, skin.id)
		end
	end
	if #list == 0 then
		notify(player, "SPIN FOR A SKIN FIRST")
		return
	end

	local current = State.skin[player]
	local index = 1
	for position, id in ipairs(list) do
		if id == current then
			index = position
		end
	end
	local nextId = list[(index % #list) + 1]
	State.skin[player] = nextId
	equipWeapon(player, State.weapon[player] or "pistol")
	notify(player, "SKIN: " .. SKIN_BY_ID[nextId].name)
end

local LOBBY_MIN_ZOOM = 8
local LOBBY_MAX_ZOOM = 12

local function playerInLobby(player)
	return State.lobbySpawn ~= nil and player.RespawnLocation == State.lobbySpawn
end

-- First person everywhere, except the death lobby where the camera pulls back
-- to classic third person so you can see your character.
local function applyCameraFor(player)
	local inLobby = playerInLobby(player)
	player:SetAttribute("LobbyThirdPerson", inLobby)
	if inLobby then
		player.CameraMaxZoomDistance = LOBBY_MAX_ZOOM
		player.CameraMinZoomDistance = LOBBY_MIN_ZOOM
		player.CameraMode = Enum.CameraMode.Classic
	else
		player.CameraMinZoomDistance = 0.5
		player.CameraMaxZoomDistance = 0.5
		player.CameraMode = Enum.CameraMode.LockFirstPerson
	end
	-- v66: show the lobby UI (and shift the corner HUD stacks) only in the lobby.
	if State.refreshLobbyUi then
		State.refreshLobbyUi(player)
	end
end

local function returnToTown(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return
	end

	player.RespawnLocation = State.baseSpawn
	applyCameraFor(player)
	State.survivalStart[player] = os.clock()
	local basePosition = State.baseSpawn.Position
	character:PivotTo(CFrame.lookAt(
		basePosition + Vector3.new(0, 3, 0),
		basePosition + Vector3.new(0, 3, 10)
	))
	humanoid.Health = humanoid.MaxHealth
	equipWeapon(player, State.weapon[player] or "pistol")

	local forceField = Instance.new("ForceField")
	forceField.Parent = character
	task.delay(2, function()
		if forceField.Parent then
			forceField:Destroy()
		end
	end)

	notify(player, "BACK TO THE FIGHT")
end

local function buyPermSpeed(player)
	local level = State.permSpeed[player] or 0
	if level >= MAX_PERM_SPEED then
		notify(player, "SPEED IS MAXED")
		return
	end
	local cost = CONFIG.permSpeedCosts[level + 1] or CONFIG.permSpeedCosts[#CONFIG.permSpeedCosts]
	if tryCharge(player, cost) then
		State.permSpeed[player] = level + 1
		State.updateSpeed(player)
		local nextCost = CONFIG.permSpeedCosts[level + 2]
		if nextCost then
			notify(player, "PERMANENT SPEED LEVEL " .. (level + 1) .. " - NEXT " .. nextCost .. " COINS")
		else
			notify(player, "PERMANENT SPEED MAXED!")
		end
		SFX.atPlayer(player, "levelUp")
	end
end

local function buyPermHealth(player)
	local level = State.permHealth[player] or 0
	if level >= MAX_PERM_HEALTH then
		notify(player, "HEALTH IS MAXED")
		return
	end
	local cost = CONFIG.permHealthCosts[level + 1] or CONFIG.permHealthCosts[#CONFIG.permHealthCosts]
	if tryCharge(player, cost) then
		State.permHealth[player] = level + 1
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.MaxHealth += 25
			humanoid.Health += 25
		end
		local nextCost = CONFIG.permHealthCosts[level + 2]
		if nextCost then
			notify(player, "PERMANENT HEALTH LEVEL " .. (level + 1) .. " - NEXT " .. nextCost .. " COINS")
		else
			notify(player, "PERMANENT HEALTH MAXED!")
		end
		SFX.atPlayer(player, "levelUp")
	end
end

local function buyPermSlots(player)
	local level = State.permSlots[player] or 0
	if level >= MAX_PERM_SLOTS then
		notify(player, "GUN SLOTS ARE MAXED")
		return
	end
	local cost = CONFIG.permSlotCosts[level + 1] or CONFIG.permSlotCosts[#CONFIG.permSlotCosts]
	if tryCharge(player, cost) then
		State.permSlots[player] = level + 1
		State.maxSlots[player] = 2 + level + 1
		local nextCost = CONFIG.permSlotCosts[level + 2]
		if nextCost then
			notify(player, "GUN SLOTS: " .. State.maxSlots[player] .. " - NEXT " .. nextCost .. " COINS")
		else
			notify(player, "GUN SLOTS MAXED: " .. State.maxSlots[player])
		end
		SFX.atPlayer(player, "levelUp")
	end
end

-- v67: one gated entry point for every lobby action. The LobbyAction
-- RemoteEvent (corner UI buttons) and the physical lobby step pads (Touched
-- or click) both call this; every action is ignored outside the lobby.
State.lobbyAction = function(player, action, arg)
	if not player or not player.Parent or not playerInLobby(player) then
		return
	end
	if action == "spin" then
		buySkinSpin(player)
	elseif action == "cycle" then
		cycleSkin(player)
	elseif action == "upgrade" then
		if arg == "speed" then
			buyPermSpeed(player)
		elseif arg == "health" then
			buyPermHealth(player)
		elseif arg == "slots" then
			buyPermSlots(player)
		elseif arg == "damage" and State.buyPermDamage then
			State.buyPermDamage(player)
		end
	elseif action == "play" then
		returnToTown(player)
	end
	if State.refreshLobbyUi then
		State.refreshLobbyUi(player)
	end
end

local function buildLobby()
	local x, y, z = 0, 250, -700

	-- v66: the damage upgrade is bought from the lobby UI's UPGRADES menu, so
	-- the handler lives on State (no new top-level local) for LobbyAction.
	State.buyPermDamage = function(clickPlayer)
		local level = State.permDamage[clickPlayer] or 0
		if level >= CONFIG.maxPermDamage then
			notify(clickPlayer, "DAMAGE IS MAXED")
			return
		end
		local cost = CONFIG.permDamageCosts[level + 1] or CONFIG.permDamageCosts[#CONFIG.permDamageCosts]
		if tryCharge(clickPlayer, cost) then
			State.permDamage[clickPlayer] = level + 1
			local nextCost = CONFIG.permDamageCosts[level + 2]
			if nextCost then
				notify(clickPlayer, "PERMANENT DAMAGE +" .. math.floor(CONFIG.permDamagePerLevel * 100) .. "% (LEVEL " .. (level + 1) .. ") - NEXT " .. nextCost .. " COINS")
			else
				notify(clickPlayer, "PERMANENT DAMAGE MAXED!")
			end
			SFX.atPlayer(clickPlayer, "levelUp")
		end
	end

	newPart({
		Name = "LobbyFloor",
		Size = Vector3.new(72, 2, 72),
		CFrame = CFrame.new(x, y - 1, z),
		Color = Color3.fromRGB(30, 34, 48),
		Material = Enum.Material.Metal,
		CanCollide = true,
	}, workspace)

	for _, spec in ipairs({
		{ size = Vector3.new(72, 0.12, 1), position = Vector3.new(x, y + 0.06, z - 35.5) },
		{ size = Vector3.new(72, 0.12, 1), position = Vector3.new(x, y + 0.06, z + 35.5) },
		{ size = Vector3.new(1, 0.12, 72), position = Vector3.new(x - 35.5, y + 0.06, z) },
		{ size = Vector3.new(1, 0.12, 72), position = Vector3.new(x + 35.5, y + 0.06, z) },
	}) do
		newPart({
			Name = "LobbyLightStrip",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(90, 200, 255),
			Material = Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	for _, spec in ipairs({
		{ size = Vector3.new(72, 3, 1), position = Vector3.new(x, y + 1.5, z - 36.5) },
		{ size = Vector3.new(72, 3, 1), position = Vector3.new(x, y + 1.5, z + 36.5) },
		{ size = Vector3.new(1, 3, 72), position = Vector3.new(x - 36.5, y + 1.5, z) },
		{ size = Vector3.new(1, 3, 72), position = Vector3.new(x + 36.5, y + 1.5, z) },
	}) do
		newPart({
			Name = "LobbyRail",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(70, 80, 100),
			Material = Enum.Material.Glass,
			Transparency = 0.55,
			CanCollide = true,
		}, workspace)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(x, y + 0.5, z)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Color3.fromRGB(80, 90, 115)
	spawn.Material = Enum.Material.Concrete
	spawn.Parent = workspace
	State.lobbySpawn = spawn

	makeSign(
		"YOU DIED - WELCOME TO THE LOBBY\nSPIN " .. CONFIG.skinCost .. " COINS FOR GUN SKINS",
		Vector3.new(x, y + 9, z),
		24,
		true
	)

	-- v66: the lobby UI (skin buttons top-right, UPGRADES menu top-left, PLAY
	-- bottom-middle) lives in makeHUD. v67 adds flat physical step-on pads on
	-- the floor for every lobby action: walking onto a pad triggers it (and
	-- clicking it still works too). The spinning skin display stays as the
	-- lobby centrepiece and spin-reward pop-up anchor.
	State.spinPadPosition = Vector3.new(x + 14, y + 5, z)

	-- v67: step-on lobby pads. `addStepPad` reuses makePad's flat billboard
	-- card (156 x 78, title 14 / price 12 / blurb 9) and ClickDetector, then
	-- shrinks the part into a thin, non-colliding floor tile flush with the
	-- lobby floor. Walking onto the tile fires Touched and calls the shared
	-- State.lobbyAction; a per-pad "inside" set (cleared by the loop below
	-- once the player steps off) makes one trigger per entry and lets stepping
	-- on the pad again trigger the action again.
	local stepPads = {}
	local function addStepPad(px, pz, color, title, price, blurb, action, arg)
		local marker = { x = px, z = pz, y = y + 0.12, half = 3.5, inside = {} }
		local padUi = makePad(Vector3.new(px, y + 0.12, pz), color, function(player)
			if State.lobbyAction then
				State.lobbyAction(player, action, arg)
			end
		end)
		padUi.pad.Size = Vector3.new(7, 0.24, 7)
		padUi.pad.CanCollide = false
		padUi.pad.CanTouch = true
		padUi.title.Text = title
		padUi.price.Text = price
		padUi.blurb.Text = blurb
		padUi.pad.Touched:Connect(function(hit)
			local model = hit and hit:FindFirstAncestorOfClass("Model")
			local player = model and Players:GetPlayerFromCharacter(model)
			if not player or marker.inside[player] or not playerInLobby(player) then
				return
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				return
			end
			marker.inside[player] = true
			if State.lobbyAction then
				State.lobbyAction(player, action, arg)
			end
		end)
		table.insert(stepPads, marker)
	end

	-- Skins: spin tile under the spinning display, locker tile opposite.
	addStepPad(x + 14, z, Color3.fromRGB(255, 205, 60), "SKIN SPIN", CONFIG.skinCost .. " COINS", "Step on or click", "spin")
	addStepPad(x - 14, z, Color3.fromRGB(120, 160, 210), "SKIN LOCKER", "FREE", "Step on or click", "cycle")
	-- Bottom-middle of the room: PLAY starts a fresh run at the fort.
	addStepPad(x, z + 26, Color3.fromRGB(80, 200, 120), "PLAY - GO TO FORT", "FREE", "Step on or click", "play")
	-- Upgrade tiles in the same order as the UPGRADES menu.
	addStepPad(x - 24, z - 26, Color3.fromRGB(255, 170, 70), "SPEED UPGRADE", CONFIG.permSpeedCosts[1] .. "+ COINS", "+2 walk - step or click", "upgrade", "speed")
	addStepPad(x, z - 26, Color3.fromRGB(90, 200, 120), "HEALTH UPGRADE", CONFIG.permHealthCosts[1] .. "+ COINS", "+25 HP - step or click", "upgrade", "health")
	addStepPad(x + 24, z - 26, Color3.fromRGB(120, 160, 255), "GUN SLOT UPGRADE", CONFIG.permSlotCosts[1] .. "+ COINS", "+1 slot - step or click", "upgrade", "slots")
	addStepPad(x + 24, z + 26, Color3.fromRGB(255, 110, 90), "DAMAGE UPGRADE", CONFIG.permDamageCosts[1] .. "+ COINS", "+10% damage - step or click", "upgrade", "damage")

	-- Clear a player's "inside" flag once they step off the tile, so stepping
	-- back onto it triggers the action again.
	task.spawn(function()
		while true do
			task.wait(0.15)
			for _, entry in ipairs(stepPads) do
				for player in pairs(entry.inside) do
					local character = player.Character
					local root = character and character:FindFirstChild("HumanoidRootPart")
					local pos = root and root.Position
					if not player.Parent or not playerInLobby(player) or not pos
						or math.abs(pos.X - entry.x) > entry.half + 0.9
						or math.abs(pos.Z - entry.z) > entry.half + 0.9
						or math.abs(pos.Y - entry.y) > 7 then
						entry.inside[player] = nil
					end
				end
			end
		end
	end)

	local display = Instance.new("Model")
	display.Name = "SkinDisplay"
	local body = newPart({
		Name = "DisplayGun",
		Size = Vector3.new(2.6, 0.4, 0.4),
		CFrame = CFrame.new(0, 0, 0),
		Color = Color3.fromRGB(255, 205, 60),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, display)
	local grip = newPart({
		Name = "DisplayGrip",
		Size = Vector3.new(0.4, 1.0, 0.4),
		CFrame = CFrame.new(0.9, -0.65, 0),
		Color = Color3.fromRGB(255, 205, 60),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, display)
	display.PrimaryPart = body
	display.Parent = workspace
	display:PivotTo(CFrame.new(x + 14, y + 6, z))
	State.spinDisplay = {
		model = display,
		body = body,
		grip = grip,
		position = Vector3.new(x + 14, y + 6, z),
	}

	-- v67: physical leaderboard board on the lobby's left side, facing the
	-- spawn (its visible +Z face points +X toward the middle of the room).
	-- Same 16 x 10 board, 22 px headers and 15 px rows as the fort board.
	if State.buildLeaderboardBoard then
		State.buildLeaderboardBoard(
			CFrame.new(x - 30, y + 5.9, z) * CFrame.Angles(0, math.rad(90), 0),
			"lobby"
		)
	end

	makeLamp(Vector3.new(x, y + 8, z - 20), 1.6, 30)
	makeLamp(Vector3.new(x, y + 8, z + 20), 1.6, 30)
end

----------------------------------------------------------------
-- BUNKER ELEVATORS + BUILD
----------------------------------------------------------------
local buildBunker
do
	local function teleportPlayerTo(player, position, lookAt, forceFieldSeconds)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		notify(player, "YOU CAN'T USE THE ELEVATOR RIGHT NOW")
		return false
	end
	character:PivotTo(CFrame.lookAt(position, lookAt))
	if forceFieldSeconds and forceFieldSeconds > 0 then
		local forceField = Instance.new("ForceField")
		forceField.Parent = character
		task.delay(forceFieldSeconds, function()
			if forceField.Parent then
				forceField:Destroy()
			end
		end)
	end
	return true
end

local function enterBunker(player)
	if not teleportPlayerTo(player, BUNKER.arrival, BUNKER.arrival + Vector3.new(0, 0, -6), 2) then
		return
	end
	clearBlind(player)
	notify(player, "BUNKER B7 - THE DOCTOR IS WAITING")
end

local function exitBunker(player)
	if not teleportPlayerTo(player, BUNKER.hospitalExit, BUNKER.hospitalExit + Vector3.new(0, 0, 6), 1.5) then
		return
	end
	clearBlind(player)
	notify(player, "BACK IN MERCY HOSPITAL")
end

	buildBunker = function()
	local cx, cz = BUNKER.cx, BUNKER.cz
	local floorY = BUNKER.floorY
	local halfX, halfZ = BUNKER.halfX, BUNKER.halfZ

	local function part(name, size, cframe, color, material, opts)
		opts = opts or {}
		return newPart({
			Name = name,
			Size = size,
			CFrame = cframe,
			Color = color,
			Material = material,
			CanCollide = opts.collide == true,
			CanQuery = opts.query == true,
			CastShadow = opts.shadow == true,
			Transparency = opts.transparency or 0,
			Shape = opts.shape or Enum.PartType.Block,
		}, workspace)
	end

	local function cylinder(name, height, diameter, position, color, material, opts)
		opts = opts or {}
		return part(
			name,
			Vector3.new(height, diameter, diameter),
			CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
			color,
			material,
			opts
		)
	end

	local function bunkerSign(text, position, width, color)
		local board = part("BunkerSignBoard", Vector3.new(width, 1.6, 0.3), CFrame.new(position), Color3.fromRGB(16, 26, 30), Enum.Material.Metal)
		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.fromOffset(math.clamp(width * 16, 70, 170), 28)
		billboard.AlwaysOnTop = false
		billboard.MaxDistance = 95
		billboard.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = color or Color3.fromRGB(120, 255, 220)
		label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		label.TextStrokeTransparency = 0.3
		label.Text = text
		label.Parent = billboard
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 11
		limit.Parent = label
	end

	-- Shell: floor, ceiling and four walls.
	part("BunkerFloor", Vector3.new(halfX * 2, 2, halfZ * 2), CFrame.new(cx, floorY - 1, cz), Color3.fromRGB(148, 158, 166), Enum.Material.Concrete, { collide = true, query = true })
	part("BunkerCeiling", Vector3.new(halfX * 2 + 2, 1.5, halfZ * 2 + 2), CFrame.new(cx, floorY + 15.25, cz), Color3.fromRGB(92, 102, 110), Enum.Material.Concrete, { collide = true, query = true })
	part("BunkerWallN", Vector3.new(halfX * 2 + 2, 16, 1.5), CFrame.new(cx, floorY + 8, cz + halfZ), Color3.fromRGB(72, 88, 102), Enum.Material.Metal, { collide = true, query = true })
	part("BunkerWallS", Vector3.new(halfX * 2 + 2, 16, 1.5), CFrame.new(cx, floorY + 8, cz - halfZ), Color3.fromRGB(72, 88, 102), Enum.Material.Metal, { collide = true, query = true })
	part("BunkerWallW", Vector3.new(1.5, 16, halfZ * 2), CFrame.new(cx - halfX, floorY + 8, cz), Color3.fromRGB(72, 88, 102), Enum.Material.Metal, { collide = true, query = true })
	part("BunkerWallE", Vector3.new(1.5, 16, halfZ * 2), CFrame.new(cx + halfX, floorY + 8, cz), Color3.fromRGB(72, 88, 102), Enum.Material.Metal, { collide = true, query = true })

	-- Baseboards and upper bands around the walls.
	local teal = Color3.fromRGB(54, 112, 120)
	local tealDark = Color3.fromRGB(46, 84, 94)
	local innerN = cz + halfZ - 0.75 - 0.1
	local innerS = cz - halfZ + 0.75 + 0.1
	local innerW = cx - halfX + 0.75 + 0.1
	local innerE = cx + halfX - 0.75 - 0.1
	for _, height in ipairs({ 0.95, 4.5 }) do
		part("BunkerBandN", Vector3.new(halfX * 2 - 3, 0.28, 0.16), CFrame.new(cx, floorY + height, innerN), teal, Enum.Material.Metal)
		part("BunkerBandS", Vector3.new(halfX * 2 - 3, 0.28, 0.16), CFrame.new(cx, floorY + height, innerS), teal, Enum.Material.Metal)
		part("BunkerBandW", Vector3.new(0.16, 0.28, halfZ * 2 - 3), CFrame.new(innerW, floorY + height, cz), teal, Enum.Material.Metal)
		part("BunkerBandE", Vector3.new(0.16, 0.28, halfZ * 2 - 3), CFrame.new(innerE, floorY + height, cz), teal, Enum.Material.Metal)
	end
	part("BunkerBaseN", Vector3.new(halfX * 2 - 3, 0.7, 0.1), CFrame.new(cx, floorY + 0.35, innerN), tealDark, Enum.Material.Metal)
	part("BunkerBaseS", Vector3.new(halfX * 2 - 3, 0.7, 0.1), CFrame.new(cx, floorY + 0.35, innerS), tealDark, Enum.Material.Metal)
	part("BunkerBaseW", Vector3.new(0.1, 0.7, halfZ * 2 - 3), CFrame.new(innerW, floorY + 0.35, cz), tealDark, Enum.Material.Metal)
	part("BunkerBaseE", Vector3.new(0.1, 0.7, halfZ * 2 - 3), CFrame.new(innerE, floorY + 0.35, cz), tealDark, Enum.Material.Metal)

	-- Floor guides, Doctor bay and hazard line.
	local guideColor = Color3.fromRGB(38, 112, 116)
	part("BunkerGuideC", Vector3.new(1.3, 0.06, 36), CFrame.new(cx, floorY + 0.03, cz - 2), guideColor, Enum.Material.SmoothPlastic)
	part("BunkerGuideW", Vector3.new(0.5, 0.06, 36), CFrame.new(cx - 10, floorY + 0.03, cz - 2), guideColor, Enum.Material.SmoothPlastic)
	part("BunkerGuideE", Vector3.new(0.5, 0.06, 36), CFrame.new(cx + 10, floorY + 0.03, cz - 2), guideColor, Enum.Material.SmoothPlastic)
	part("DoctorBayFloor", Vector3.new(18, 0.05, 12), CFrame.new(cx, floorY + 0.025, -268), Color3.fromRGB(28, 62, 64), Enum.Material.SmoothPlastic)
	local bayGlow = Color3.fromRGB(70, 224, 162)
	for _, z in ipairs({ -274.15, -261.85 }) do
		part("DoctorBayEdge", Vector3.new(18.5, 0.08, 0.3), CFrame.new(cx, floorY + 0.06, z), bayGlow, Enum.Material.Neon, { transparency = 0.15 })
	end
	for _, x in ipairs({ -9.1, 9.1 }) do
		part("DoctorBayEdgeSide", Vector3.new(0.3, 0.08, 12.2), CFrame.new(cx + x, floorY + 0.06, -268), bayGlow, Enum.Material.Neon, { transparency = 0.15 })
	end
	part("BunkerHazardLine", Vector3.new(46, 0.06, 0.55), CFrame.new(cx, floorY + 0.035, -254.5), Color3.fromRGB(216, 186, 62), Enum.Material.SmoothPlastic)

	-- Pillars with teal light strips.
	for _, px in ipairs({ -18, 18 }) do
		for _, pz in ipairs({ -250, -260, -270 }) do
			part("BunkerPillar", Vector3.new(2, 14.5, 2), CFrame.new(px, floorY + 7.25, pz), Color3.fromRGB(96, 110, 122), Enum.Material.Concrete, { collide = true, query = true })
			part("PillarLight", Vector3.new(0.12, 9.5, 0.32), CFrame.new(px - (px > 0 and 1.04 or -1.04), floorY + 7.3, pz), Color3.fromRGB(90, 205, 225), Enum.Material.Neon, { transparency = 0.15 })
		end
	end

	-- Ceiling lights.
	for _, lz in ipairs({ -246, -257, -268, -278 }) do
		local strip = part("BunkerLightStrip", Vector3.new(36, 0.14, 1.0), CFrame.new(cx, floorY + 14.42, lz), Color3.fromRGB(214, 238, 255), Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Brightness = 1.7
		light.Range = 46
		light.Color = Color3.fromRGB(196, 226, 255)
		light.Parent = strip
	end
	for _, side in ipairs({ -1, 1 }) do
		part("BunkerWallGlow", Vector3.new(0.14, 0.26, 40), CFrame.new(cx + side * (halfX - 1.2), floorY + 13.6, cz), Color3.fromRGB(70, 200, 220), Enum.Material.Neon, { transparency = 0.15 })
	end

	-- Specimen tanks along both side walls.
	local zList = { -246, -252, -258, -264, -270, -276 }
	for sideIndex, side in ipairs({ -1, 1 }) do
		for tankIndex, tz in ipairs(zList) do
			local tx = cx + side * (halfX - 2.7)
			part("TankBase", Vector3.new(1.9, 0.8, 1.9), CFrame.new(tx, floorY + 0.4, tz), Color3.fromRGB(44, 52, 60), Enum.Material.Metal)
			cylinder("TankGlass", 3.8, 1.6, Vector3.new(tx, floorY + 2.7, tz), Color3.fromRGB(104, 182, 192), Enum.Material.Glass, { transparency = 0.35 })
			local fluidColor = (tankIndex + sideIndex) % 2 == 0 and Color3.fromRGB(72, 220, 132) or Color3.fromRGB(86, 190, 236)
			cylinder("TankFluid", 3.0, 1.0, Vector3.new(tx, floorY + 2.35, tz), fluidColor, Enum.Material.Neon, { transparency = 0.22 })
			part("TankSpecimen", Vector3.new(0.6, 0.6, 0.6), CFrame.new(tx, floorY + 2.9, tz), Color3.fromRGB(30, 48, 44), Enum.Material.Slate, { shape = Enum.PartType.Ball })
			cylinder("TankCap", 0.45, 1.8, Vector3.new(tx, floorY + 4.82, tz), Color3.fromRGB(60, 70, 80), Enum.Material.Metal)
		end
	end

	-- Lab tables with monitors and vials against the south wall.
	for _, tx in ipairs({ -12, 12 }) do
		part("LabTableBase", Vector3.new(6.4, 1.0, 2.0), CFrame.new(tx, floorY + 0.5, -279.2), Color3.fromRGB(52, 62, 70), Enum.Material.Metal, { collide = true, query = true })
		part("LabTableTop", Vector3.new(7.0, 0.3, 2.6), CFrame.new(tx, floorY + 1.15, -279.2), Color3.fromRGB(142, 152, 160), Enum.Material.Metal, { collide = true, query = true })
		part("LabMonitor", Vector3.new(1.7, 1.15, 0.22), CFrame.new(tx + 1.4, floorY + 1.9, -279.8), Color3.fromRGB(26, 30, 36), Enum.Material.SmoothPlastic)
		part("LabScreen", Vector3.new(1.35, 0.8, 0.06), CFrame.new(tx + 1.4, floorY + 1.9, -279.66), Color3.fromRGB(86, 224, 164), Enum.Material.Neon)
		cylinder("LabVial1", 0.6, 0.28, Vector3.new(tx - 1.8, floorY + 1.6, -279.1), Color3.fromRGB(110, 240, 140), Enum.Material.Neon, { transparency = 0.2 })
		cylinder("LabVial2", 0.45, 0.24, Vector3.new(tx - 1.1, floorY + 1.52, -279.0), Color3.fromRGB(120, 200, 245), Enum.Material.Neon, { transparency = 0.2 })
		cylinder("LabVial3", 0.5, 0.24, Vector3.new(tx - 2.4, floorY + 1.55, -279.3), Color3.fromRGB(110, 240, 140), Enum.Material.Neon, { transparency = 0.2 })
	end

	-- Spills.
	local spills = {
		{ Vector3.new(-8, 0, -261.5), Vector3.new(5, 0.05, 3), Color3.fromRGB(84, 16, 16) },
		{ Vector3.new(9.5, 0, -271), Vector3.new(4, 0.05, 4), Color3.fromRGB(52, 124, 62) },
		{ Vector3.new(-10, 0, -272.5), Vector3.new(4.5, 0.05, 2.6), Color3.fromRGB(84, 16, 16) },
		{ Vector3.new(11.5, 0, -258), Vector3.new(3.4, 0.05, 3), Color3.fromRGB(52, 124, 62) },
	}
	for _, spill in ipairs(spills) do
		part("BunkerSpill", spill[2], CFrame.new(spill[1].X, floorY + 0.035, spill[1].Z), spill[3], Enum.Material.SmoothPlastic, { transparency = 0.1 })
	end

	-- Entry door frame on the north wall (behind the up-pad).
	part("BunkerDoorPanel", Vector3.new(4.2, 6.0, 0.12), CFrame.new(-6, floorY + 3.0, innerN - 0.02), Color3.fromRGB(38, 58, 68), Enum.Material.DiamondPlate)
	local doorGlow = Color3.fromRGB(84, 224, 240)
	part("BunkerDoorL", Vector3.new(0.22, 6.2, 0.12), CFrame.new(-8.2, floorY + 3.1, innerN - 0.12), doorGlow, Enum.Material.Neon, { transparency = 0.1 })
	part("BunkerDoorR", Vector3.new(0.22, 6.2, 0.12), CFrame.new(-3.8, floorY + 3.1, innerN - 0.12), doorGlow, Enum.Material.Neon, { transparency = 0.1 })
	part("BunkerDoorTop", Vector3.new(4.6, 0.22, 0.12), CFrame.new(-6, floorY + 6.2, innerN - 0.12), doorGlow, Enum.Material.Neon, { transparency = 0.1 })

	bunkerSign("B7 RESEARCH BUNKER", Vector3.new(cx, floorY + 12.1, innerN - 0.35), 26, Color3.fromRGB(120, 255, 230))
	bunkerSign("THE DOCTOR WILL SEE YOU NOW", Vector3.new(cx, floorY + 9.3, innerS + 0.35), 22, Color3.fromRGB(255, 130, 150))

	-- Elevator pads: one in the hospital (built here so both pads share the callbacks) and one in the bunker.
	local downPad = makePad(Vector3.new(0, 0.6, -242.6), Color3.fromRGB(80, 210, 200), enterBunker)
	downPad.title.Text = "BUNKER ELEVATOR"
	downPad.price.Text = "FREE"
	downPad.blurb.Text = "Descend to the lab under the hospital"

	local upPad = makePad(Vector3.new(-6, floorY + 0.3, -243.0), Color3.fromRGB(80, 200, 140), exitBunker)
	upPad.title.Text = "ELEVATOR UP"
	upPad.price.Text = "FREE"
	upPad.blurb.Text = "Back to Mercy Hospital"

	-- Keep the elevator signs from showing through the floor between levels.
	for _, padInfo in ipairs({ downPad, upPad }) do
		local sign = padInfo.pad:FindFirstChild("Sign")
		if sign then
			sign.MaxDistance = 55
		end
	end
end
end

----------------------------------------------------------------
-- MAP
----------------------------------------------------------------
local function buildWorld()
	-- Physical leaderboard boards: the original board inside the fort (to the
	-- right of the notice board) and, since v67, one in the lobby. `origin` is
	-- the board centre with its visible +Z face pointing at the viewer; `slot`
	-- stores the labels in State.leaderboards[slot] (both boards are refreshed
	-- together by updateLeaderboards).
	local function buildLeaderboardBoard(origin, slot)
		for _, dx in ipairs({ -7, 7 }) do
			newPart({
				Name = "LeaderboardPost",
				Size = Vector3.new(0.6, 9.8, 0.6),
				CFrame = origin * CFrame.new(dx, -1.0, -0.12),
				Color = Color3.fromRGB(84, 90, 104),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = false,
				CanQuery = false,
			}, workspace)
		end
		local board = newPart({
			Name = "LeaderboardBoard",
			Size = Vector3.new(16, 10, 0.5),
			CFrame = origin,
			Color = Color3.fromRGB(34, 40, 54),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		newPart({
			Name = "LeaderboardFrame",
			Size = Vector3.new(16.6, 10.6, 0.3),
			CFrame = origin * CFrame.new(0, 0, -0.16),
			Color = Color3.fromRGB(84, 90, 104),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)

		local surface = Instance.new("SurfaceGui")
		surface.Name = "LeaderboardSurface"
		surface.Face = Enum.NormalId.Back
		surface.CanvasSize = Vector2.new(880, 550)
		surface.LightInfluence = 0
		surface.AlwaysOnTop = false
		surface.Parent = board

		local defs = {
			{ key = "coins", title = "MOST COINS", color = GOLD },
			{ key = "time", title = "LONGEST SURVIVAL", color = GREEN },
			{ key = "survived", title = "TIME SURVIVED", color = Color3.fromRGB(125, 200, 255) },
			{ key = "boss", title = "BOSS KILLS", color = Color3.fromRGB(255, 150, 110) },
		}
		local labels = {}
		for index, def in ipairs(defs) do
			local col = (index - 1) % 2
			local row = math.floor((index - 1) / 2)
			local panel = Instance.new("Frame")
			panel.Name = "Panel" .. index
			panel.Position = UDim2.fromScale(0.02 + col * 0.49, 0.03 + row * 0.49)
			panel.Size = UDim2.fromScale(0.47, 0.46)
			panel.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
			panel.BackgroundTransparency = 0.05
			panel.BorderSizePixel = 0
			panel.Parent = surface
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = panel

			local header = Instance.new("TextLabel")
			header.Position = UDim2.fromScale(0.04, 0.04)
			header.Size = UDim2.new(0.92, 0, 0.2, 0)
			header.BackgroundTransparency = 1
			header.Font = Enum.Font.GothamBlack
			header.TextScaled = true
			header.TextXAlignment = Enum.TextXAlignment.Left
			header.TextColor3 = def.color
			header.Text = def.title
			header.Parent = panel
			local headerLimit = Instance.new("UITextSizeConstraint")
			headerLimit.MaxTextSize = 22
			headerLimit.Parent = header

			local body = Instance.new("TextLabel")
			body.Position = UDim2.fromScale(0.04, 0.26)
			body.Size = UDim2.new(0.92, 0, 0.7, 0)
			body.BackgroundTransparency = 1
			body.Font = Enum.Font.GothamBold
			body.TextScaled = true
			body.TextXAlignment = Enum.TextXAlignment.Left
			body.TextYAlignment = Enum.TextYAlignment.Top
			body.TextColor3 = Color3.fromRGB(235, 238, 245)
			body.Text = "Waiting for players..."
			body.Parent = panel
			local bodyLimit = Instance.new("UITextSizeConstraint")
			bodyLimit.MaxTextSize = 15
			bodyLimit.Parent = body

			labels[def.key] = body
		end
		State.leaderboards[slot or "fort"] = labels
		State.leaderboard = labels
	end
	-- Exposed so buildLobby() (which runs right after buildWorld()) can add
	-- the lobby board with exactly the same parts, sizes and text limits.
	State.buildLeaderboardBoard = buildLeaderboardBoard

	-- Flat dark-red blood pool + a small drop beside it.
	local function stain(x, z, y, scale, rot)
		local s = scale or 2
		local r = rot or 0
		newPart({
			Name = "BloodPool",
			Size = Vector3.new(s * 1.5, 0.03, s * 0.9),
			CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, r, 0),
			Color = Color3.fromRGB(78, 12, 12),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
		newPart({
			Name = "BloodDrop",
			Size = Vector3.new(s * 0.55, 0.03, s * 0.45),
			CFrame = CFrame.new(x + math.cos(r) * s * 0.95, y, z - math.sin(r) * s * 0.95)
				* CFrame.Angles(0, r + 0.5, 0),
			Color = Color3.fromRGB(92, 16, 16),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
	end

	for _, child in ipairs(workspace:GetChildren()) do
		if child.Name == "Baseplate" or child:IsA("SpawnLocation") then
			child:Destroy()
		end
	end

	-- Overcast, sunless grey wasteland day with light enough haze to see the
	-- whole neighbourhood from the fort.
	Lighting.ClockTime = 13
	Lighting.Brightness = 1.6
	Lighting.Ambient = Color3.fromRGB(100, 102, 104)
	Lighting.OutdoorAmbient = Color3.fromRGB(124, 126, 128)
	Lighting.FogColor = Color3.fromRGB(150, 152, 150)
	Lighting.FogStart = 110
	Lighting.FogEnd = 760
	Lighting.GlobalShadows = true

	pcall(function()
		local sky = Instance.new("Sky")
		sky.Name = "WastelandSky"
		sky.CelestialBodiesShown = false
		sky.StarCount = 0
		sky.Parent = Lighting
	end)

	pcall(function()
		local clouds = Instance.new("Clouds")
		clouds.Name = "WastelandClouds"
		clouds.Cover = 1
		clouds.Density = 0.95
		clouds.Color = Color3.fromRGB(104, 108, 112)
		clouds.Speed = 2
		clouds.Enabled = true
		clouds.Parent = workspace.Terrain
		State.clouds = clouds
	end)

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.42
	atmosphere.Offset = 0.2
	atmosphere.Color = Color3.fromRGB(126, 130, 130)
	atmosphere.Decay = Color3.fromRGB(62, 66, 66)
	atmosphere.Glare = 0.05
	atmosphere.Haze = 2.2
	atmosphere.Parent = Lighting
	State.atmosphere = atmosphere

	local colorCorrection = Instance.new("ColorCorrectionEffect")
	colorCorrection.Name = "BloodMoonTint"
	colorCorrection.TintColor = Color3.fromRGB(236, 236, 236)
	colorCorrection.Saturation = -0.22
	colorCorrection.Contrast = 0.04
	colorCorrection.Parent = Lighting
	State.colorCorrection = colorCorrection

	-- v61: gentle bloom - makes eyes, neon signs, muzzle flashes, fire and
	-- lightning glow softly without washing out the overcast wasteland look.
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "WastelandBloom"
	bloom.Intensity = 0.28
	bloom.Size = 22
	bloom.Threshold = 0.92
	bloom.Parent = Lighting
	State.bloom = bloom

	-- Neighbourhood town 480 x 672 with the north forest (z 196 .. 372) behind it.
	local mapW = MAP.maxX - MAP.minX
	local mapD = MAP.maxZ - MAP.minZ
	local mapCX = (MAP.minX + MAP.maxX) * 0.5
	local mapCZ = (MAP.minZ + MAP.maxZ) * 0.5
	-- v61: textured natural ground (Grass), asphalt roads and real concrete
	-- sidewalks - built-in Roblox materials, no extra parts and no asset uploads.
	newPart({
		Name = "Ground",
		Size = Vector3.new(mapW, 2, mapD),
		CFrame = CFrame.new(mapCX, -1, mapCZ),
		Color = Color3.fromRGB(68, 96, 62),
		Material = Enum.Material.Grass,
	}, workspace)

	for _, spec in ipairs({
		{ size = Vector3.new(mapW + 12, 24, 4), position = Vector3.new(mapCX, 12, MAP.minZ - 2) },
		{ size = Vector3.new(mapW + 12, 24, 4), position = Vector3.new(mapCX, 12, MAP.maxZ + 2) },
		{ size = Vector3.new(4, 24, mapD + 12), position = Vector3.new(MAP.minX - 2, 12, mapCZ) },
		{ size = Vector3.new(4, 24, mapD + 12), position = Vector3.new(MAP.maxX + 2, 12, mapCZ) },
	}) do
		newPart({
			Name = "ForestWall",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(42, 58, 48),
			Material = Enum.Material.SmoothPlastic,
		}, workspace)
	end

	----------------------------------------------------------------
	-- ROADS + SIDEWALKS (a small suburban street grid)
	----------------------------------------------------------------
	local roadColor = Color3.fromRGB(70, 72, 78)
	local sidewalkColor = Color3.fromRGB(172, 174, 176)
	local lineColor = Color3.fromRGB(216, 198, 140)

	newPart({
		Name = "MainStreet",
		Size = Vector3.new(mapW, 0.14, 16),
		CFrame = CFrame.new(0, 0.07, 40),
		Color = roadColor,
		Material = Enum.Material.Asphalt,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "SecondStreet",
		Size = Vector3.new(mapW, 0.14, 16),
		CFrame = CFrame.new(0, 0.07, 140),
		Color = roadColor,
		Material = Enum.Material.Asphalt,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "FortRoad",
		Size = Vector3.new(20, 0.14, 225),
		CFrame = CFrame.new(0, 0.07, 77.5),
		Color = roadColor,
		Material = Enum.Material.Asphalt,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	-- dashed centre lines
	for x = -216, 216, 24 do
		if math.abs(x) > 16 then
			for _, z in ipairs({ 40, 140 }) do
				newPart({
					Name = "RoadLine",
					Size = Vector3.new(9, 0.02, 0.5),
					CFrame = CFrame.new(x, 0.15, z),
					Color = lineColor,
					Material = Enum.Material.SmoothPlastic,
					CanCollide = false,
					CanQuery = false,
				}, workspace)
			end
		end
	end
	for z = -24, 182, 22 do
		if math.abs(z - 40) > 12 and math.abs(z - 140) > 12 then
			newPart({
				Name = "RoadLine",
				Size = Vector3.new(0.5, 0.02, 8),
				CFrame = CFrame.new(0, 0.15, z),
				Color = lineColor,
				Material = Enum.Material.SmoothPlastic,
				CanCollide = false,
				CanQuery = false,
			}, workspace)
		end
	end

	-- sidewalks (flat, non-colliding strips)
	for _, spec in ipairs({
		-- E-W street curbs (left and right of Fort Road)
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(-128, 0.05, 29) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(128, 0.05, 29) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(-128, 0.05, 51) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(128, 0.05, 51) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(-128, 0.05, 129) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(128, 0.05, 129) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(-128, 0.05, 151) },
		{ size = Vector3.new(224, 0.1, 6), position = Vector3.new(128, 0.05, 151) },
		-- Fort Road curbs
		{ size = Vector3.new(6, 0.1, 59), position = Vector3.new(-13, 0.05, -3.5) },
		{ size = Vector3.new(6, 0.1, 59), position = Vector3.new(13, 0.05, -3.5) },
		{ size = Vector3.new(6, 0.1, 72), position = Vector3.new(-13, 0.05, 90) },
		{ size = Vector3.new(6, 0.1, 72), position = Vector3.new(13, 0.05, 90) },
		{ size = Vector3.new(6, 0.1, 36), position = Vector3.new(-13, 0.05, 172) },
		{ size = Vector3.new(6, 0.1, 36), position = Vector3.new(13, 0.05, 172) },
		-- paved walkway from the fort's back to Mercy Hospital
		{ size = Vector3.new(8, 0.1, 122), position = Vector3.new(0, 0.05, -167) },
	}) do
		newPart({
			Name = "Sidewalk",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = sidewalkColor,
			Material = Enum.Material.Concrete,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	----------------------------------------------------------------
	-- FORT
	----------------------------------------------------------------
	newPart({
		Name = "BaseFloor",
		Size = Vector3.new(126, 0.08, 74),
		CFrame = CFrame.new(0, 0.04, -68),
		Color = Color3.fromRGB(144, 144, 148),
		Material = Enum.Material.Concrete,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local barrierSpecs = {
		{ size = Vector3.new(50, 2.6, 2), position = Vector3.new(-33, 1.3, -35) },
		{ size = Vector3.new(50, 2.6, 2), position = Vector3.new(33, 1.3, -35) },
		{ size = Vector3.new(2, 2.6, 42), position = Vector3.new(-58, 1.3, -56) },
		{ size = Vector3.new(2, 2.6, 42), position = Vector3.new(58, 1.3, -56) },
	}
	for _, spec in ipairs(barrierSpecs) do
		local barrier = newPart({
			Name = "Barrier",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(142, 136, 124),
			Material = Enum.Material.Concrete,
			CanCollide = true,
		}, workspace)
		table.insert(State.barriers, barrier)
	end
	refreshBarrier()

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "BaseSpawn"
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.CFrame = CFrame.new(0, 0.5, -62)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Color3.fromRGB(120, 122, 128)
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Parent = workspace
	State.baseSpawn = spawn

	for _, x in ipairs({ -9, 9 }) do
		newPart({
			Name = "SignPost",
			Size = Vector3.new(0.5, 8.6, 0.5),
			CFrame = CFrame.new(x, 4.3, -35),
			Color = Color3.fromRGB(84, 90, 104),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	makeSign("FORT ZOMBIE", Vector3.new(0, 8.0, -35), 18, true)

	for _, x in ipairs({ 12, 28 }) do
		newPart({
			Name = "NoticePost",
			Size = Vector3.new(0.4, 5, 0.4),
			CFrame = CFrame.new(x, 2.5, -76),
			Color = Color3.fromRGB(84, 90, 104),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	makeSign("HOW TO PLAY\nLOOT GUNS IN TOWN - Q SWAPS - SHIFT SPRINTS\nDIE = NEW RUN WITH ONLY THE PISTOL\nLEAVE ALIVE = YOUR RUN RESUMES WHEN YOU REJOIN", Vector3.new(20, 5.6, -76), 16, true)

	buildLeaderboardBoard(CFrame.new(36, 5.9, -86), "fort")

	-- Water cooler near the spawn: click to refill the thirst bar.
	local cooler = newPart({
		Name = "WaterCooler",
		Size = Vector3.new(2.4, 4.2, 2.4),
		CFrame = CFrame.new(14, 2.1, -58),
		Color = Color3.fromRGB(232, 236, 240),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	newPart({
		Name = "WaterJug",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(2.6, 1.9, 1.9),
		CFrame = CFrame.new(14, 5.3, -58) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(108, 170, 226),
		Material = Enum.Material.SmoothPlastic,
		Transparency = 0.12,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local coolerGui = Instance.new("BillboardGui")
	coolerGui.Size = UDim2.fromOffset(200, 52)
	coolerGui.StudsOffset = Vector3.new(0, 3.3, 0)
	coolerGui.AlwaysOnTop = true
	coolerGui.MaxDistance = 34
	-- v59: no text on items - label stays detached from the world
	local coolerTitle = Instance.new("TextLabel")
	coolerTitle.Size = UDim2.new(1, 0, 0.52, 0)
	coolerTitle.BackgroundTransparency = 1
	coolerTitle.Font = Enum.Font.GothamBlack
	coolerTitle.TextScaled = true
	coolerTitle.TextColor3 = Color3.fromRGB(170, 214, 255)
	coolerTitle.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	coolerTitle.TextStrokeTransparency = 0.25
	coolerTitle.Text = "WATER COOLER"
	coolerTitle.Parent = coolerGui
	local coolerLimit = Instance.new("UITextSizeConstraint")
	coolerLimit.MaxTextSize = 11
	coolerLimit.Parent = coolerTitle
	local coolerSub = Instance.new("TextLabel")
	coolerSub.Size = UDim2.new(1, 0, 0.42, 0)
	coolerSub.Position = UDim2.fromScale(0, 0.54)
	coolerSub.BackgroundTransparency = 1
	coolerSub.Font = Enum.Font.GothamBold
	coolerSub.TextScaled = true
	coolerSub.TextColor3 = Color3.fromRGB(232, 240, 250)
	coolerSub.Text = "CLICK TO DRINK - FULL THIRST"
	coolerSub.Parent = coolerGui
	local coolerSubLimit = Instance.new("UITextSizeConstraint")
	coolerSubLimit.MaxTextSize = 8
	coolerSubLimit.Parent = coolerSub
	local coolerClick = Instance.new("ClickDetector")
	coolerClick.MaxActivationDistance = 14
	coolerClick.Parent = cooler
	coolerClick.MouseClick:Connect(function(player)
		if (State.thirst[player] or 100) >= 99.5 then
			notify(player, "YOU'RE NOT THIRSTY")
			return
		end
		State.thirst[player] = 100
		State.thirstWarned[player] = nil
		notify(player, "DRANK WATER - THIRST FULL")
	end)

	for _, spec in ipairs({
		{ position = Vector3.new(-22, 0, -54), size = Vector3.new(4, 4, 4) },
		{ position = Vector3.new(24, 0, -57), size = Vector3.new(4, 4, 4) },
		{ position = Vector3.new(-36, 0, -72), size = Vector3.new(5, 5, 5) },
		{ position = Vector3.new(38, 0, -74), size = Vector3.new(5, 5, 5) },
	}) do
		newPart({
			Name = "Crate",
			Size = spec.size,
			CFrame = CFrame.new(spec.position.X, spec.size.Y * 0.5, spec.position.Z),
			Color = Color3.fromRGB(180, 156, 122),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end

	for _, spot in ipairs({
		Vector3.new(-31, 0, -47), Vector3.new(33, 0, -44),
		Vector3.new(-6, 0, -76), Vector3.new(27, 0, -65),
	}) do
		newPart({
			Name = "Barrel",
			Size = Vector3.new(3.2, 2.4, 2.4),
			CFrame = CFrame.new(spot.X, 1.6, spot.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(166, 136, 112),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end

	for _, baseX in ipairs({ -38, 35 }) do
		for row = 0, 1 do
			for index = 0, 2 do
				newPart({
					Name = "Sandbag",
					Size = Vector3.new(3, 1.05, 1.5),
					CFrame = CFrame.new(baseX + index * 3, 0.55 + row * 1.02, -43),
					Color = Color3.fromRGB(198, 184, 154),
					Material = Enum.Material.SmoothPlastic,
					CanCollide = true,
				}, workspace)
			end
		end
	end

	local fire = newPart({
		Name = "Campfire",
		Size = Vector3.new(3.4, 1.2, 3.4),
		CFrame = CFrame.new(-14, 0.6, -44),
		Color = Color3.fromRGB(255, 140, 40),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local fireLight = Instance.new("PointLight")
	fireLight.Brightness = 2.4
	fireLight.Range = 38
	fireLight.Color = Color3.fromRGB(255, 150, 60)
	fireLight.Parent = fire
	fireLight:SetAttribute("BaseBrightness", 2.4)
	table.insert(State.fireLights, fireLight)

	for _, x in ipairs({ -52, -26, 26, 52 }) do
		newPart({
			Name = "TorchPost",
			Size = Vector3.new(0.35, 5, 0.35),
			CFrame = CFrame.new(x, 2.5, -37.4),
			Color = Color3.fromRGB(96, 100, 112),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local flame = newPart({
			Name = "TorchFlame",
			Size = Vector3.new(0.7, 1, 0.7),
			CFrame = CFrame.new(x, 5.3, -37.4),
			Color = Color3.fromRGB(255, 160, 60),
			Material = Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local torchLight = Instance.new("PointLight")
		torchLight.Brightness = 1.7
		torchLight.Range = 28
		torchLight.Color = Color3.fromRGB(255, 180, 110)
		torchLight.Parent = flame
		torchLight:SetAttribute("BaseBrightness", 1.7)
		table.insert(State.fireLights, torchLight)
	end

	for _, x in ipairs({ -44, 44 }) do
		newPart({
			Name = "LanternPost",
			Size = Vector3.new(0.6, 9, 0.6),
			CFrame = CFrame.new(x, 4.5, -48),
			Color = Color3.fromRGB(96, 100, 112),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		makeLamp(Vector3.new(x, 9.6, -48), 1.6, 34)
	end

	-- watchtower
	for _, offset in ipairs({
		Vector2.new(-4.2, -4.2), Vector2.new(4.2, -4.2),
		Vector2.new(-4.2, 4.2), Vector2.new(4.2, 4.2),
	}) do
		newPart({
			Name = "TowerLeg",
			Size = Vector3.new(0.9, 8, 0.9),
			CFrame = CFrame.new(offset.X, 4, -101 + offset.Y),
			Color = Color3.fromRGB(146, 138, 128),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	newPart({
		Name = "TowerPlatform",
		Size = Vector3.new(10, 0.6, 10),
		CFrame = CFrame.new(0, 8, -101),
		Color = Color3.fromRGB(168, 158, 144),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	for _, spec in ipairs({
		{ size = Vector3.new(10, 1.6, 0.2), position = Vector3.new(0, 9.1, -105.9) },
		{ size = Vector3.new(0.2, 1.6, 10), position = Vector3.new(-4.9, 9.1, -101) },
		{ size = Vector3.new(0.2, 1.6, 10), position = Vector3.new(4.9, 9.1, -101) },
	}) do
		newPart({
			Name = "TowerRail",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(146, 138, 128),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	local truss = Instance.new("TrussPart")
	truss.Name = "TowerLadder"
	truss.Size = Vector3.new(2, 8.6, 2)
	truss.CFrame = CFrame.new(0, 4.3, -94.6)
	truss.Anchored = true
	truss.Color = Color3.fromRGB(150, 154, 164)
	truss.Material = Enum.Material.SmoothPlastic
	truss.Parent = workspace
	makeLamp(Vector3.new(4, 9.4, -101), 1.4, 30)

	----------------------------------------------------------------
	-- STREETLIGHTS + CLEAN CARS
	----------------------------------------------------------------
	for _, spot in ipairs({
		{ -140, 27, false }, { -40, 27, true }, { 60, 27, false }, { 160, 27, false },
		{ -90, 53, false }, { 20, 53, false }, { 120, 53, true },
		{ -150, 127, true }, { -40, 127, false }, { 80, 127, false }, { 190, 127, false },
		{ -100, 153, false }, { 30, 153, true }, { 140, 153, false },
		{ -13.5, 16, false }, { -13.5, 72, true }, { 13.5, 104, true }, { 13.5, 176, false },
	}) do
		makeStreetlight(spot[1], spot[2], spot[3])
	end

	----------------------------------------------------------------
	-- VEHICLES: regular cars + jeeps (drivable, burn fuel, jeeps store items)
	----------------------------------------------------------------
	State.vehicles = {}
	State.jeeps = {}
	State.refreshJeepCargo = function(jeep)
		State.refreshVehicleLabel(jeep)
	end
	State.nearestJeep = function(position, radius)
		local best, bestDist = nil, radius or 24
		for _, jeep in ipairs(State.jeeps) do
			local dx = jeep.position.X - position.X
			local dz = jeep.position.Z - position.Z
			local d = math.sqrt(dx * dx + dz * dz)
			if d <= bestDist then
				best, bestDist = jeep, d
			end
		end
		return best
	end

	local function makeVehicle(kind, x, z, angle, color)
		local isJeep = kind == "jeep"
		local model = Instance.new("Model")
		model.Name = isJeep and "Jeep" or "Car"
		local base = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(angle), 0)
		local darkColor = color:Lerp(Color3.fromRGB(24, 26, 30), 0.5)
		local parts = {}
		local function vp(name, size, localCF, col, opts)
			opts = opts or {}
			local p = newPart({
				Name = name,
				Size = size,
				CFrame = base * localCF,
				Color = col,
				Material = opts.material or Enum.Material.SmoothPlastic,
				Transparency = opts.transparency or 0,
				Shape = opts.shape or Enum.PartType.Block,
				CanCollide = opts.collide == true,
				CanQuery = opts.query == true,
			}, model)
			table.insert(parts, p)
			return p
		end

		local body, localBody, crate
		if isJeep then
			body = vp("JeepBody", Vector3.new(8.2, 1.5, 3.6), CFrame.new(0, 1.5, 0), color, { collide = true, query = true })
			localBody = CFrame.new(0, 1.5, 0)
			vp("JeepBumperFront", Vector3.new(0.4, 0.6, 3.8), CFrame.new(4.25, 1.0, 0), darkColor)
			vp("JeepBumperRear", Vector3.new(0.4, 0.6, 3.8), CFrame.new(-4.25, 1.0, 0), darkColor)
			vp(
				"JeepWindshield",
				Vector3.new(0.18, 1.25, 3.15),
				CFrame.new(1.35, 2.85, 0) * CFrame.Angles(0, 0, math.rad(-8)),
				Color3.fromRGB(160, 198, 220),
				{ material = Enum.Material.Glass, transparency = 0.25 }
			)
			for _, side in ipairs({ -1, 1 }) do
				vp("JeepRollBar", Vector3.new(0.24, 1.8, 0.24), CFrame.new(0.1, 3.2, side * 1.55), darkColor)
				vp("JeepHeadlight", Vector3.new(0.22, 0.5, 0.55), CFrame.new(4.08, 1.8, side * 1.1), Color3.fromRGB(255, 240, 200))
			end
			vp("JeepRollTop", Vector3.new(0.24, 0.24, 3.3), CFrame.new(0.1, 4.05, 0), darkColor)
			crate = vp(
				"JeepCargoBox",
				Vector3.new(2.6, 1.15, 3.0),
				CFrame.new(-2.5, 2.83, 0),
				Color3.fromRGB(156, 136, 108),
				{ query = true }
			)
			vp(
				"JeepSpareTire",
				Vector3.new(0.42, 1.7, 1.7),
				CFrame.new(-4.45, 2.35, 0),
				Color3.fromRGB(42, 42, 46),
				{ shape = Enum.PartType.Cylinder }
			)
			for _, offset in ipairs({
				Vector3.new(2.75, 0.85, -1.86), Vector3.new(2.75, 0.85, 1.86),
				Vector3.new(-2.75, 0.85, -1.86), Vector3.new(-2.75, 0.85, 1.86),
			}) do
				vp(
					"JeepWheel",
					Vector3.new(0.55, 1.7, 1.7),
					CFrame.new(offset) * CFrame.Angles(0, math.rad(90), 0),
					Color3.fromRGB(42, 42, 46),
					{ shape = Enum.PartType.Cylinder }
				)
			end
		else
			body = vp("CarBody", Vector3.new(7, 1.6, 3), CFrame.new(0, 1.2, 0), color, { collide = true, query = true })
			localBody = CFrame.new(0, 1.2, 0)
			vp("CarBumperFront", Vector3.new(0.35, 0.5, 3.3), CFrame.new(3.5, 0.95, 0), darkColor)
			vp("CarBumperRear", Vector3.new(0.35, 0.5, 3.3), CFrame.new(-3.5, 0.95, 0), darkColor)
			vp(
				"CarWindshield",
				Vector3.new(0.2, 1.2, 2.6),
				CFrame.new(1.0, 2.55, 0) * CFrame.Angles(0, 0, math.rad(-14)),
				Color3.fromRGB(160, 198, 220),
				{ material = Enum.Material.Glass, transparency = 0.25 }
			)
			vp(
				"CarRearWindow",
				Vector3.new(0.2, 0.95, 2.4),
				CFrame.new(-1.5, 2.4, 0) * CFrame.Angles(0, 0, math.rad(12)),
				Color3.fromRGB(160, 198, 220),
				{ material = Enum.Material.Glass, transparency = 0.25 }
			)
			for _, side in ipairs({ -1, 1 }) do
				vp("CarHeadlight", Vector3.new(0.2, 0.42, 0.6), CFrame.new(3.48, 1.45, side * 0.95), Color3.fromRGB(255, 240, 200))
				vp("CarTaillight", Vector3.new(0.16, 0.34, 0.55), CFrame.new(-3.48, 1.5, side * 0.95), Color3.fromRGB(200, 64, 58))
			end
			for _, offset in ipairs({
				Vector3.new(-2.2, 0.7, -1.6), Vector3.new(2.2, 0.7, -1.6),
				Vector3.new(-2.2, 0.7, 1.6), Vector3.new(2.2, 0.7, 1.6),
			}) do
				vp(
					"CarWheel",
					Vector3.new(0.5, 1.3, 1.3),
					CFrame.new(offset) * CFrame.Angles(0, math.rad(90), 0),
					Color3.fromRGB(42, 42, 46),
					{ shape = Enum.PartType.Cylinder }
				)
			end
		end
		model.PrimaryPart = body
		model.Parent = workspace

		-- Invisible VehicleSeat: sitting in it turns WASD into Throttle / Steer.
		local seat = Instance.new("VehicleSeat")
		seat.Name = "DriverSeat"
		seat.Size = Vector3.new(1.4, 0.35, 1.4)
		-- v59: a Seat's sitter faces its LookVector (-Z local), so rotate the
		-- seat -90 degrees on Y to face the car's nose (+X local). Seated lower
		-- so the driver sits in the cabin instead of perching on top, and the
		-- old sideways orientation (which made the avatar look standing and
		-- scrambled W/S/A/D) is fixed.
		seat.CFrame = base
			* (isJeep and CFrame.new(-0.15, 2.15, 0.45) or CFrame.new(-0.15, 1.95, 0.50))
			* CFrame.Angles(0, -math.rad(90), 0)
		seat.Color = Color3.fromRGB(44, 46, 54)
		seat.Material = Enum.Material.SmoothPlastic
		seat.TopSurface = Enum.SurfaceType.Smooth
		seat.BottomSurface = Enum.SurfaceType.Smooth
		seat.Anchored = true
		seat.CanCollide = false
		seat.CanQuery = false
		seat.Transparency = 1
		seat.Parent = model

		local startFuel = 30 + (math.floor(math.abs(x * 7 + z * 13)) % 35)
		local vehicle = {
			kind = kind,
			model = model,
			body = body,
			seat = seat,
			position = Vector3.new(x, 0, z),
			yaw = math.rad(angle),
			localBody = localBody,
			speed = 0,
			maxSpeed = isJeep and 30 or 34,
			accel = 14,
			brake = 28,
			turnRate = isJeep and 1.75 or 1.85,
			fuel = startFuel,
			fuelMax = CONFIG.fuelTankMax,
			frontHalf = isJeep and 4.5 or 3.9,
			labelAt = 0,
			cargo = isJeep and { guns = {}, foods = {} } or nil,
		}

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "VehicleSign"
		billboard.Size = UDim2.fromOffset(250, isJeep and 76 or 60)
		billboard.StudsOffset = Vector3.new(0, isJeep and 4.2 or 3.5, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 34
		-- v59: no text on items - label stays detached from the world
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, isJeep and 0.34 or 0.48, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(255, 232, 176)
		title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		title.TextStrokeTransparency = 0.25
		title.Text = ""
		title.Parent = billboard
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 11
		titleLimit.Parent = title
		local cargoLine = nil
		if isJeep then
			cargoLine = Instance.new("TextLabel")
			cargoLine.Size = UDim2.new(1, 0, 0.3, 0)
			cargoLine.Position = UDim2.fromScale(0, 0.36)
			cargoLine.BackgroundTransparency = 1
			cargoLine.Font = Enum.Font.GothamBold
			cargoLine.TextScaled = true
			cargoLine.TextColor3 = Color3.fromRGB(232, 236, 244)
			cargoLine.Text = ""
			cargoLine.Parent = billboard
			local cargoLimit = Instance.new("UITextSizeConstraint")
			cargoLimit.MaxTextSize = 8
			cargoLimit.Parent = cargoLine
		end
		local hintLabel = Instance.new("TextLabel")
		hintLabel.Size = UDim2.new(1, 0, 0.3, 0)
		hintLabel.Position = UDim2.fromScale(0, isJeep and 0.68 or 0.5)
		hintLabel.BackgroundTransparency = 1
		hintLabel.Font = Enum.Font.GothamBold
		hintLabel.TextScaled = true
		hintLabel.TextColor3 = Color3.fromRGB(206, 214, 224)
		hintLabel.Text = isJeep
			and "BODY: DRIVE  -  CARGO BOX: STORE  -  FUEL TANK: REFUEL"
			or "BODY: DRIVE  -  FUEL TANK: REFUEL (NEEDS FUEL CAN)"
		hintLabel.Parent = billboard
		local hintLimit = Instance.new("UITextSizeConstraint")
		hintLimit.MaxTextSize = 8
		hintLimit.Parent = hintLabel

		vehicle.title = title
		vehicle.cargoLine = cargoLine
		table.insert(State.vehicles, vehicle)
		if isJeep then
			table.insert(State.jeeps, vehicle)
		end
		State.refreshVehicleLabel(vehicle)

		-- 1) Body / door click: sit in the driver seat.
		local driveClick = Instance.new("ClickDetector")
		driveClick.MaxActivationDistance = 15
		driveClick.Parent = body
		driveClick.MouseClick:Connect(function(player)
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then
				return
			end
			if vehicle.seat.Occupant then
				if vehicle.seat.Occupant == hum then
					return
				end
				notify(player, "SOMEONE IS ALREADY DRIVING")
				return
			end
			if vehicle.seat:Sit(hum) then
				-- Make sure the seated pose sticks (v59: the avatar could stay
				-- standing on the car when the seat pointed sideways).
				hum.Sit = true
				if vehicle.fuel <= 0 then
					notify(player, "OUT OF FUEL - REFUEL AT THE FUEL TANK WITH A FUEL CAN")
				else
					notify(player, string.format(
						"DRIVING - TANK %d%% - W/S GO + REVERSE, A/D STEER, SPACE TO HOP OUT",
						math.floor(vehicle.fuel + 0.5)
					))
				end
			end
		end)

		-- 2) Fuel tank / filler cap click: refuel with one collected fuel can.
		local tankLocal = isJeep and CFrame.new(-3.55, 1.78, 1.84) or CFrame.new(-3.15, 1.42, 1.54)
		local fuelTank = vp(
			"FuelTank",
			Vector3.new(isJeep and 0.7 or 0.55, 0.8, isJeep and 0.5 or 0.4),
			tankLocal,
			Color3.fromRGB(196, 70, 58),
			{ query = true }
		)
		local refuelClick = Instance.new("ClickDetector")
		refuelClick.MaxActivationDistance = 15
		refuelClick.Parent = fuelTank
		refuelClick.MouseClick:Connect(function(player)
			State.refuelVehicle(player, vehicle)
		end)

		-- 3) Jeep cargo box click: eat/drink stored food, store/take guns.
		if isJeep and crate then
			local cargo = vehicle.cargo
			local crateClick = Instance.new("ClickDetector")
			crateClick.MaxActivationDistance = 15
			crateClick.Parent = crate
			crateClick.MouseClick:Connect(function(player)
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if not humanoid or humanoid.Health <= 0 then
					return
				end
				local hunger = State.hunger[player] or 100
				local thirst = State.thirst[player] or 100
				local missingHealth = humanoid.MaxHealth - humanoid.Health
				-- 1) Eat/drink the most useful stored item when it actually helps.
				if #cargo.foods > 0 then
					local bestIndex, bestGain = nil, 0
					for index, foodKind in ipairs(cargo.foods) do
						local def = FOOD_DEFS[foodKind]
						if def then
							local gain = math.min(def.heal or 0, missingHealth)
								+ math.min(def.hunger or 0, 100 - hunger)
								+ math.min(def.thirst or 0, 100 - thirst)
							if gain > bestGain then
								bestIndex, bestGain = index, gain
							end
						end
					end
					if bestIndex and bestGain >= 8 then
						local foodKind = table.remove(cargo.foods, bestIndex)
						local def = FOOD_DEFS[foodKind]
						local gained = {}
						if missingHealth > 0 and (def.heal or 0) > 0 then
							humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + def.heal)
							table.insert(gained, "+" .. def.heal .. " HP")
						end
						if (def.hunger or 0) > 0 then
							State.hunger[player] = math.clamp(hunger + def.hunger, 0, 100)
							if State.hunger[player] >= 35 then
								State.hungerWarned[player] = nil
							end
							table.insert(gained, "+" .. def.hunger .. " FOOD")
						end
						if (def.thirst or 0) > 0 then
							State.thirst[player] = math.clamp(thirst + def.thirst, 0, 100)
							if State.thirst[player] >= 35 then
								State.thirstWarned[player] = nil
							end
							table.insert(gained, "+" .. def.thirst .. " THIRST")
						end
						State.refreshJeepCargo(vehicle)
						notify(
							player,
							(foodKind == "water" and "DRANK " or "ATE ") .. def.name .. " FROM THE JEEP  "
								.. table.concat(gained, "  ")
						)
						return
					end
				end
				-- 2) Store the equipped excess gun (only when carrying more than one).
				local loadout = State.loadout[player] or { "pistol" }
				if #loadout > 1 then
					if #cargo.guns >= CONFIG.jeepGunCap then
						notify(player, "JEEP GUN STORAGE IS FULL")
						return
					end
					local weaponId = State.weapon[player] or loadout[#loadout]
					local remaining = {}
					local removed = false
					for _, id in ipairs(loadout) do
						if not removed and id == weaponId then
							removed = true
						else
							table.insert(remaining, id)
						end
					end
					if #remaining == 0 then
						remaining = { "pistol" }
					end
					State.loadout[player] = remaining
					if State.clearThrowAmmo then
						State.clearThrowAmmo(player, weaponId)
					end
					table.insert(cargo.guns, weaponId)
					State.weapon[player] = bestCarried(remaining)
					equipWeapon(player, State.weapon[player])
					State.refreshJeepCargo(vehicle)
					local weapon = WEAPON_BY_ID[weaponId]
					notify(player, "STORED " .. (weapon and weapon.name or weaponId) .. " ON THE JEEP")
					return
				end
				-- 3) Take the best stored gun when you have a free gun slot.
				if #cargo.guns > 0 then
					local maxSlots = State.maxSlots[player] or 2
					if #loadout >= maxSlots then
						notify(player, "GUN SLOTS FULL - CAN'T TAKE A STORED GUN")
						return
					end
					local bestIndex = 1
					for index, id in ipairs(cargo.guns) do
						if (WEAPON_RANKS[id] or 0) > (WEAPON_RANKS[cargo.guns[bestIndex]] or 0) then
							bestIndex = index
						end
					end
					local weaponId = table.remove(cargo.guns, bestIndex)
					table.insert(State.loadout[player], weaponId)
					local takenDef = WEAPON_BY_ID[weaponId]
					if takenDef and takenDef.kind == "throw" then
						State.throwAmmo[player] = State.throwAmmo[player] or {}
						State.throwAmmo[player][weaponId] = takenDef.ammo or 1
					end
					if (WEAPON_RANKS[weaponId] or 0) > (WEAPON_RANKS[State.weapon[player] or "pistol"] or 0) then
						State.weapon[player] = weaponId
					end
					equipWeapon(player, State.weapon[player])
					State.refreshJeepCargo(vehicle)
					local weapon = WEAPON_BY_ID[weaponId]
					notify(player, "TOOK " .. (weapon and weapon.name or weaponId) .. " FROM THE JEEP")
					return
				end
				if #cargo.foods > 0 then
					notify(player, "JEEP HAS FOOD - YOU'RE NOT HUNGRY, THIRSTY OR HURT")
				else
					notify(player, "JEEP EMPTY - CARRY AN EXCESS GUN OR STORE FOOD WHEN FULL")
				end
			end)
		end
		return vehicle
	end

	----------------------------------------------------------------
	-- WOOD + FUEL PICKUPS (respawn over time)
	----------------------------------------------------------------
	State.makePickup = function(kind, x, z, topY)
		local isWood = kind == "wood"
		local model = Instance.new("Model")
		model.Name = isWood and "WoodPickup" or "FuelCanPickup"
		local parts = {}
		local function pp(name, size, cframe, col, opts)
			opts = opts or {}
			local p = newPart({
				Name = name,
				Size = size,
				CFrame = cframe,
				Color = col,
				Material = opts.material or Enum.Material.SmoothPlastic,
				Shape = opts.shape or Enum.PartType.Block,
				CanCollide = false,
				CanQuery = opts.query ~= false,
				CastShadow = opts.shadow ~= false,
				Transparency = opts.transparency or 0,
			}, model)
			table.insert(parts, p)
			return p
		end
		local main
		if isWood then
			-- v62: stacked Wood/WoodPlanks lumber with cut end-grain pads, rope
			-- bindings with metal buckles and nail heads.
			local woodA = Color3.fromRGB(188, 152, 102)
			local woodB = Color3.fromRGB(168, 134, 88)
			local woodC = Color3.fromRGB(204, 170, 120)
			local endGrain = Color3.fromRGB(222, 192, 142)
			main = pp("WoodPlank", Vector3.new(3.3, 0.24, 0.86), CFrame.new(x, topY + 0.12, z), woodA, { query = true, material = Enum.Material.Wood })
			pp("WoodPlank2", Vector3.new(3.2, 0.24, 0.82), CFrame.new(x + 0.15, topY + 0.36, z) * CFrame.Angles(0, 0.17, 0), woodB, { material = Enum.Material.Wood })
			pp("WoodPlank3", Vector3.new(2.95, 0.24, 0.78), CFrame.new(x - 0.12, topY + 0.6, z) * CFrame.Angles(0, -0.2, 0), woodC, { material = Enum.Material.WoodPlanks })
			pp("WoodPlank4", Vector3.new(2.35, 0.22, 0.72), CFrame.new(x + 0.08, topY + 0.83, z + 0.06) * CFrame.Angles(0, 0.44, 0), woodA:Lerp(Color3.fromRGB(150, 116, 76), 0.35), { material = Enum.Material.Wood })
			pp("WoodEndA", Vector3.new(0.08, 0.2, 0.72), CFrame.new(x - 1.665, topY + 0.12, z) * CFrame.Angles(0, 0.01, 0), endGrain, { material = Enum.Material.SmoothPlastic, shadow = false })
			pp("WoodEndB", Vector3.new(0.08, 0.2, 0.72), CFrame.new(x + 1.665, topY + 0.12, z), endGrain, { material = Enum.Material.SmoothPlastic, shadow = false })
			for _, bx in ipairs({ -0.76, 0.74 }) do
				pp("WoodRope", Vector3.new(0.13, 1.0, 0.98), CFrame.new(x + bx, topY + 0.48, z), Color3.fromRGB(126, 100, 68), { material = Enum.Material.Fabric, shadow = false })
				pp("WoodRopeBuckle", Vector3.new(0.3, 0.15, 0.12), CFrame.new(x + bx, topY + 0.56, z - 0.52), Color3.fromRGB(172, 176, 184), { material = Enum.Material.Metal, shadow = false })
			end
			local nails = {
				{ -1.1, 0.74, 0.2 }, { 0.86, 0.74, -0.2 }, { 0.8, 0.955, 0.4 }, { -0.64, 0.955, -0.28 },
			}
			for _, n in ipairs(nails) do
				pp("WoodNail", Vector3.new(0.05, 0.11, 0.11), CFrame.new(x + n[1], topY + n[2], z + n[3]) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(64, 62, 60), { material = Enum.Material.Metal, shape = Enum.PartType.Cylinder, shadow = false })
			end
		else
			-- v62: classic metal jerry can: pressed X ribs front and back, skid
			-- base, top shoulder, rubber-grip carry handle, angled spout with cap,
			-- front hazard label and rear info plate.
			local red = Color3.fromRGB(198, 68, 56)
			local redDark = Color3.fromRGB(166, 52, 44)
			local steel = Color3.fromRGB(58, 60, 68)
			local dark = Color3.fromRGB(40, 42, 48)
			main = pp("FuelCan", Vector3.new(1.05, 1.25, 0.72), CFrame.new(x, topY + 0.64, z), red, { query = true, material = Enum.Material.Metal })
			pp("FuelCanBase", Vector3.new(1.1, 0.12, 0.77), CFrame.new(x, topY + 0.06, z), redDark, { material = Enum.Material.Metal })
			pp("FuelCanTop", Vector3.new(0.98, 0.2, 0.66), CFrame.new(x, topY + 1.35, z), redDark, { material = Enum.Material.Metal })
			for _, zf in ipairs({ -0.372, 0.372 }) do
				pp("FuelRibA", Vector3.new(0.82, 0.13, 0.035), CFrame.new(x, topY + 0.74, z + zf) * CFrame.Angles(0, 0, math.rad(38)), redDark, { material = Enum.Material.Metal, shadow = false })
				pp("FuelRibB", Vector3.new(0.82, 0.13, 0.035), CFrame.new(x, topY + 0.74, z + zf) * CFrame.Angles(0, 0, math.rad(-38)), redDark, { material = Enum.Material.Metal, shadow = false })
			end
			pp("FuelHandlePostL", Vector3.new(0.16, 0.3, 0.2), CFrame.new(x - 0.32, topY + 1.46, z + 0.02), steel, { material = Enum.Material.Metal, shadow = false })
			pp("FuelHandlePostR", Vector3.new(0.16, 0.3, 0.2), CFrame.new(x + 0.32, topY + 1.46, z + 0.02), steel, { material = Enum.Material.Metal, shadow = false })
			pp("FuelHandle", Vector3.new(0.84, 0.16, 0.22), CFrame.new(x, topY + 1.63, z + 0.02), dark, { material = Enum.Material.Rubber, shadow = false })
			pp("FuelSpout", Vector3.new(0.38, 0.17, 0.17), CFrame.new(x - 0.38, topY + 1.52, z - 0.02) * CFrame.Angles(0, 0, math.rad(62)), dark, { material = Enum.Material.Metal, shape = Enum.PartType.Cylinder, shadow = false })
			pp("FuelCap", Vector3.new(0.18, 0.27, 0.27), CFrame.new(x - 0.25, topY + 1.77, z - 0.02) * CFrame.Angles(0, 0, math.rad(62)), steel, { material = Enum.Material.Metal, shape = Enum.PartType.Cylinder, shadow = false })
			pp("FuelLabel", Vector3.new(0.52, 0.4, 0.05), CFrame.new(x, topY + 0.78, z - 0.388), Color3.fromRGB(238, 236, 226), { material = Enum.Material.SmoothPlastic, shadow = false })
			pp("FuelLabelMark", Vector3.new(0.3, 0.09, 0.035), CFrame.new(x, topY + 0.84, z - 0.422), Color3.fromRGB(64, 66, 74), { material = Enum.Material.SmoothPlastic, shadow = false })
			pp("FuelLabelDrop", Vector3.new(0.16, 0.2, 0.035), CFrame.new(x, topY + 0.725, z - 0.422), Color3.fromRGB(206, 62, 48), { material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Ball, shadow = false })
			pp("FuelRearPlate", Vector3.new(0.62, 0.3, 0.04), CFrame.new(x, topY + 0.78, z + 0.38), redDark, { material = Enum.Material.SmoothPlastic, shadow = false })
			pp("FuelRearMark", Vector3.new(0.36, 0.06, 0.03), CFrame.new(x, topY + 0.79, z + 0.405), Color3.fromRGB(226, 220, 208), { material = Enum.Material.SmoothPlastic, shadow = false })
		end
		model.PrimaryPart = main
		model.Parent = workspace
		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.fromOffset(180, 50)
		billboard.StudsOffset = Vector3.new(0, isWood and 1.9 or 2.3, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 30
		-- v59: no text on items - label stays detached from the world
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0.52, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = isWood and Color3.fromRGB(238, 208, 160) or Color3.fromRGB(255, 176, 156)
		title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		title.TextStrokeTransparency = 0.25
		title.Text = isWood and "WOOD PLANKS" or "FUEL CAN"
		title.Parent = billboard
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 10
		titleLimit.Parent = title
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, 0, 0.42, 0)
		sub.Position = UDim2.fromScale(0, 0.54)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.TextColor3 = Color3.fromRGB(230, 236, 244)
		sub.Text = isWood and "+2 WOOD - CLICK TO COLLECT" or "+1 FUEL CAN - CLICK TO COLLECT"
		sub.Parent = billboard
		local subLimit = Instance.new("UITextSizeConstraint")
		subLimit.MaxTextSize = 8
		subLimit.Parent = sub

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 12
		click.Parent = model
		local item = { ready = true }
		local respawn = isWood and CONFIG.woodRespawn or CONFIG.fuelRespawn
		click.MouseClick:Connect(function(player)
			if not item.ready then
				return
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				return
			end
			if isWood then
				local have = State.wood[player] or 0
				if have >= CONFIG.maxWood then
					notify(player, "WOOD FULL (" .. CONFIG.maxWood .. ")")
					return
				end
				State.wood[player] = math.min(CONFIG.maxWood, have + CONFIG.woodPerPickup)
				notify(player, "COLLECTED WOOD PLANKS (+" .. CONFIG.woodPerPickup .. ")")
			else
				local have = State.fuelCans[player] or 0
				if have >= CONFIG.maxFuelCans then
					notify(player, "FUEL CANS FULL (" .. CONFIG.maxFuelCans .. ")")
					return
				end
				State.fuelCans[player] = have + 1
				notify(player, "COLLECTED A FUEL CAN (+1)")
			end
			item.ready = false
			for _, part in ipairs(parts) do
				part.Transparency = 1
			end
			billboard.Enabled = false
			click.MaxActivationDistance = 0
			task.delay(respawn, function()
				if not item.ready then
					item.ready = true
					for _, part in ipairs(parts) do
						part.Transparency = 0
					end
					billboard.Enabled = true
					click.MaxActivationDistance = 12
				end
			end)
		end)
		return model
	end
	State.makeWoodPickup = function(x, z, topY)
		return State.makePickup("wood", x, z, topY or 0.03)
	end
	State.makeFuelPickup = function(x, z, topY)
		return State.makePickup("fuel", x, z, topY or 0.03)
	end

	makeVehicle("car", 60, 35, 0, Color3.fromRGB(156, 98, 92))
	makeVehicle("car", -100, 45.5, 180, Color3.fromRGB(112, 136, 160))
	makeVehicle("car", 120, 135, 0, Color3.fromRGB(170, 166, 128))
	makeVehicle("car", -60, 145.5, 180, Color3.fromRGB(132, 140, 146))
	makeVehicle("car", 6.5, 10, 90, Color3.fromRGB(146, 128, 150))
	makeVehicle("jeep", -6.3, 24, 90, Color3.fromRGB(112, 134, 106))
	makeVehicle("jeep", 205, 35.2, 180, Color3.fromRGB(124, 142, 128))
	makeVehicle("jeep", 170, 135.2, 0, Color3.fromRGB(148, 132, 110))
	makeVehicle("jeep", -30, 45.2, 180, Color3.fromRGB(106, 124, 146))

	-- Fixed resource pickups: fuel cans (petrol station / forecourt, houses,
	-- warehouse, checkpoint, fort yard) and wood piles (construction spots).
	State.makeFuelPickup(154.8, 12, 0.12)
	State.makeFuelPickup(185.2, 13, 0.12)
	State.makeFuelPickup(158, 0, 0.3)
	State.makeFuelPickup(-166, 112, 0.1)
	State.makeFuelPickup(-134, 108, 0.1)
	State.makeFuelPickup(-179, 18.5, 0.3)
	State.makeFuelPickup(-36, -62, 0.08)
	State.makeFuelPickup(30, -22, 0.03)
	State.makeFuelPickup(-64, 27.5, 0.12)   -- front of House A (v59, was inside)
	State.makeFuelPickup(236, 27.5, 0.12)  -- front of House B (v59, was inside)
	State.makeWoodPickup(100, 118, 0.03)
	State.makeWoodPickup(112, 118, 0.03)
	State.makeWoodPickup(-132, 111, 0.1)
	State.makeWoodPickup(-196, 17, 0.3)
	State.makeWoodPickup(-30, -62, 0.08)

	-- Crafting material pickups (v56): scrap metal, copper wire and silver
	-- ingots. Fort-yard starter pile + streets, landmarks and building floors
	-- (topY 0.08 fort base, 0.03 grass, 0.12-0.16 roads/sidewalk, 0.3 floors).
	State.makeMaterialPickup("metal", 22, -66, 0.08)     -- fort starter
	State.makeMaterialPickup("metal", -24, -68, 0.08)    -- fort starter
	State.makeMaterialPickup("copper", 24, -58, 0.08)    -- fort starter
	State.makeMaterialPickup("metal", 8, 38, 0.16)       -- Main St / Fort Rd
	State.makeMaterialPickup("metal", -48, 44, 0.16)     -- Main St west
	State.makeMaterialPickup("metal", 70, 136, 0.16)     -- Second St
	State.makeMaterialPickup("metal", 160, 15, 0.12)     -- gas forecourt
	State.makeMaterialPickup("metal", -226, 14, 0.3)     -- warehouse
	State.makeMaterialPickup("metal", -170, 100, 0.03)   -- checkpoint
	State.makeMaterialPickup("metal", 79, 84, 0.3)       -- gun shop
	State.makeMaterialPickup("metal", 94, -9, 0.3)       -- police HQ
	State.makeMaterialPickup("metal", 24, -8, 0.3)       -- school
	State.makeMaterialPickup("metal", 146, -186, 0.3)    -- Rotten Roost Farm
	State.makeMaterialPickup("metal", -140, -152, 0.3)   -- K9 Kennel
	State.makeMaterialPickup("metal", 206, 27.5, 0.12)   -- yard of House B (v59, was inside)
	State.makeMaterialPickup("metal", -35, 27.5, 0.12)   -- sidewalk in front of House A, clear of the (-40,27) streetlight (v59, was inside)
	State.makeMaterialPickup("copper", 4, 58, 0.16)      -- Fort Rd north
	State.makeMaterialPickup("copper", -130, 44, 0.16)   -- Main St west
	State.makeMaterialPickup("copper", 200, 44, 0.16)    -- Main St east
	State.makeMaterialPickup("copper", -60, 136, 0.16)   -- Second St
	State.makeMaterialPickup("copper", 84, 63, 0.3)      -- gun shop
	State.makeMaterialPickup("copper", 180, -12, 0.3)    -- gas station
	State.makeMaterialPickup("copper", 68, -8, 0.3)      -- school
	State.makeMaterialPickup("copper", 136, -9, 0.3)     -- police HQ
	State.makeMaterialPickup("copper", 32, -270, 0.3)    -- hospital
	State.makeMaterialPickup("copper", 128, -188, 0.3)   -- Rotten Roost Farm
	State.makeMaterialPickup("copper", -176, -134, 0.3)  -- K9 Kennel
	State.makeMaterialPickup("copper", -180, 12, 0.3)    -- warehouse
	State.makeMaterialPickup("copper", -126, 52, 0.12)   -- front of House C, off the porch (v59, was inside)
	State.makeMaterialPickup("copper", -74, 18, 0.3)     -- diner
	State.makeMaterialPickup("silver", -141, -34, 0.03)  -- graveyard
	State.makeMaterialPickup("silver", -130, -210, 0.03) -- lake shore
	State.makeMaterialPickup("silver", 150, 120, 0.03)   -- east park
	State.makeMaterialPickup("silver", 52, 120, 0.03)    -- west park
	State.makeMaterialPickup("silver", -128, 122, 0.03)  -- behind checkpoint
	State.makeMaterialPickup("silver", 2, -196, 0.12)    -- hospital walkway
	State.makeMaterialPickup("silver", 6, 194, 0.03)     -- forest edge
	State.makeMaterialPickup("silver", 113, 84, 0.3)     -- gun shop
	State.makeMaterialPickup("silver", 36, -276, 0.3)    -- hospital
	State.makeMaterialPickup("silver", 46, -9, 0.3)      -- school
	State.makeMaterialPickup("silver", 116, -10, 0.3)    -- police HQ
	State.makeMaterialPickup("silver", -178, -12, 0.3)   -- warehouse
	State.makeMaterialPickup("silver", 174, -188, 0.3)   -- Rotten Roost Farm
	State.makeMaterialPickup("silver", -106, 18, 0.3)    -- diner
	State.makeMaterialPickup("silver", -32, 27.5, 0.12)  -- yard of House A (v59, was inside)
	State.makeMaterialPickup("silver", 228, 27.5, 0.12)  -- yard of House B (v59, was inside)
	State.makeMaterialPickup("silver", -104, 52, 0.12)   -- front of House C, off the porch (v59, was inside)

	-- Weapon mod cases: fort starter + shops, civic buildings and houses.
	State.addModPickup("reddot", 11, -68, 0.08)       -- fort yard (starter)
	State.addModPickup("reddot", 90, 64, 0.3)         -- gun shop
	State.addModPickup("scope", 105, 66.5, 0.3)       -- gun shop, sniper corner
	State.addModPickup("compensator", 92, 73.5, 0.3)  -- gun shop
	State.addModPickup("holo", 121.5, 14, 0.3)        -- police HQ
	State.addModPickup("ap", 108, -10, 0.3)           -- police HQ
	State.addModPickup("lighttrigger", 52.5, 15, 0.3) -- school
	State.addModPickup("hollow", -14, -239, 0.3)      -- hospital
	State.addModPickup("foregrip", 14, -239, 0.3)     -- hospital
	State.addModPickup("longbarrel", -190, 4, 0.3)    -- warehouse
	State.addModPickup("incendiary", -206, 12, 0.3)   -- warehouse
	State.addModPickup("muzzlebrake", -174, 109, 0.1) -- military checkpoint
	State.addModPickup("laser", -106, 1, 0.3)         -- diner
	State.addModPickup("hollow", -47.5, 27.5, 0.12)  -- front of House A (v59: houses capped at 3 loose items)
	State.addModPickup("foregrip", 219.5, 27.5, 0.12) -- front of House B (v59)
	State.addModPickup("compensator", -121, 52, 0.12) -- front of House C, off the porch (v59)
	State.addModPickup("holo", 180.5, 1.5, 0.3)       -- gas station

	-- Ammo boxes: six shared pools (light / rifle / shell / heavy / energy /
	-- explosive). topY is the floor height: 0.08 fort base, 0.3 building
	-- floors, ~0.03 outdoors. Each respawns after CONFIG.ammoRespawn seconds.
	-- Fort yard (free starter supplies)
	State.addAmmoBox("light", 10, -50, 0.08)
	State.addAmmoBox("light", -10, -52, 0.08)
	State.addAmmoBox("shell", 17, -66, 0.08)
	State.addAmmoBox("rifle", -17, -66, 0.08)
	State.addAmmoBox("heavy", -14, -68, 0.08)
	-- Gun Shop (96, 73)
	State.addAmmoBox("light", 86, 68, 0.3)
	State.addAmmoBox("light", 106, 68, 0.3)
	State.addAmmoBox("rifle", 84, 80, 0.3)
	State.addAmmoBox("shell", 108, 80, 0.3)
	State.addAmmoBox("shell", 96, 63, 0.3)
	State.addAmmoBox("heavy", 90, 74, 0.3)
	-- Police HQ (115, 4)
	State.addAmmoBox("rifle", 92, 16, 0.3)
	State.addAmmoBox("rifle", 138, 16, 0.3)
	State.addAmmoBox("light", 104, 16, 0.3)
	State.addAmmoBox("shell", 126, 16, 0.3)
	State.addAmmoBox("explosive", 116, 16, 0.3)
	-- Infected High School (46, 4)
	State.addAmmoBox("light", 34, 13, 0.3)
	State.addAmmoBox("light", 58, 13, 0.3)
	State.addAmmoBox("energy", 64, 13, 0.3)
	-- Mercy Hospital (0, -260)
	State.addAmmoBox("light", -24, -240, 0.3)
	State.addAmmoBox("energy", 30, -241, 0.3)
	State.addAmmoBox("shell", -34, -240, 0.3)
	-- Warehouse (-202, 1)
	State.addAmmoBox("heavy", -208, 13, 0.3)
	State.addAmmoBox("heavy", -215, 13, 0.3)
	State.addAmmoBox("rifle", -196, 14, 0.3)
	-- Military Checkpoint (park, west) - just in front of the weapon racks
	State.addAmmoBox("explosive", -150, 103.8, 0.03)
	State.addAmmoBox("energy", -162, 97.6, 0.03)
	State.addAmmoBox("explosive", -138, 97.6, 0.03)
	State.addAmmoBox("rifle", -144, 109.5, 0.1)
	-- Gas Station (170, -6)
	State.addAmmoBox("light", 160, 1, 0.3)
	State.addAmmoBox("shell", 180, 1, 0.3)
	State.addAmmoBox("energy", 174, 2, 0.3)
	-- Church (-142, -4)
	State.addAmmoBox("light", -142, 16, 0.3)
	State.addAmmoBox("shell", -142, -18, 0.3)
	-- Diner (-90, 7)
	State.addAmmoBox("light", -84, 17.5, 0.3)
	State.addAmmoBox("light", -96, 17.5, 0.3)
	-- Rotten Roost Farm (150, -176)
	State.addAmmoBox("shell", 158, -164, 0.3)
	State.addAmmoBox("shell", 163, -164, 0.3)
	State.addAmmoBox("light", 136, -164, 0.3)
	State.addAmmoBox("rifle", 170, -180, 0.3)
	-- K9 Kennel (-158, -142)
	State.addAmmoBox("light", -164, -141, 0.3)
	State.addAmmoBox("rifle", -151, -141, 0.3)
	State.addAmmoBox("shell", -158, -132, 0.3)
	-- Outdoors: the mouth of the North Forest trail and the graveyard lane
	State.addAmmoBox("rifle", 14, 194, 0.03)
	State.addAmmoBox("light", -170, -48, 0.03)

	----------------------------------------------------------------
	-- NEIGHBOURHOOD LANDMARKS (bigger, cleaner buildings)
	----------------------------------------------------------------
	local function placeSchool(cx, cz)
		buildBuilding(cx, cz, 60, 36, 13, Color3.fromRGB(228, 210, 164), Color3.fromRGB(84, 86, 96), {
			doorNorth = true, population = 16, roofMaterial = Enum.Material.SmoothPlastic,
			floorColor = Color3.fromRGB(180, 174, 162), trimColor = Color3.fromRGB(246, 242, 232),
			windowColor = Color3.fromRGB(142, 182, 216), roofUnit = true,
		})
		addAwning(cx, cz, 36, 13, Color3.fromRGB(88, 122, 194), true)
		makeSign("INFECTED HIGH SCHOOL", Vector3.new(cx, 17, cz + 18), 26)
		makeTable(cx - 14, cz - 5, 22, 4.5, 2.2)
		makeFoodOnTable("burger", cx - 21, cz - 5, 2.2)
		makeFoodOnTable("burger", cx - 16, cz - 5, 2.2)
		makeFoodOnTable("soda", cx - 11, cz - 5, 2.2)
		makeFoodOnTable("soda", cx - 6, cz - 5, 2.2)
		makeTable(cx + 14, cz - 5, 22, 4.5, 2.2)
		makeFoodOnTable("beans", cx + 6, cz - 5, 2.2)
		makeFoodOnTable("burger", cx + 11, cz - 5, 2.2)
		makeFoodOnTable("soda", cx + 16, cz - 5, 2.2)
		makeFoodOnTable("beans", cx + 21, cz - 5, 2.2)
		makeTable(cx - 20, cz + 6, 9, 3.5, 1.8)
		makeFoodOnTable("medkit", cx - 23, cz + 6, 1.8)
		makeFoodOnTable("medkit", cx - 18, cz + 6, 1.8)
		makeFoodOnTable("water", cx - 16, cz + 6, 1.8)
		makeTable(cx + 19, cz + 6, 11, 3.5, 2.2)
		makeCashStash(Vector3.new(cx + 21.5, 2.1, cz + 6), 95, "school_cash")
		makeFlashlightPickup(Vector3.new(cx + 16.5, 2.225, cz + 6))
		makeFoodOnTable("water", cx + 19, cz + 6, 2.2)
		makeLamp(Vector3.new(cx - 15, 10, cz), 1.8, 36)
		makeLamp(Vector3.new(cx + 15, 10, cz), 1.8, 36)
		makeLamp(Vector3.new(cx, 10, cz - 10), 1.6, 32)
	end

	local function placePoliceHQ(cx, cz)
		buildBuilding(cx, cz, 58, 36, 13, Color3.fromRGB(160, 178, 210), Color3.fromRGB(68, 76, 94), {
			doorNorth = true, population = 14, roofMaterial = Enum.Material.SmoothPlastic,
			floorColor = Color3.fromRGB(186, 188, 194), trimColor = Color3.fromRGB(238, 240, 244),
			windowColor = Color3.fromRGB(142, 184, 220), roofUnit = true,
		})
		addAwning(cx, cz, 36, 13, Color3.fromRGB(74, 100, 158), true)
		makeSign("POLICE HQ", Vector3.new(cx, 17, cz + 18), 22)
		makeGunRack("viper", Vector3.new(cx - 24, 0, cz - 8))
		makeGunRack("carbine", Vector3.new(cx - 24, 0, cz - 1))
		makeGunRack("autoshotgun", Vector3.new(cx - 24, 0, cz + 6))
		makeGunRack("lmg", Vector3.new(cx + 24, 0, cz - 2))
		makeTable(cx + 10, cz - 9, 15, 3.5, 2.4)
		makeCashStash(Vector3.new(cx + 13, 2.3, cz - 9), 130, "policehq_cash")
		makeFoodOnTable("medkit", cx + 4, cz - 9, 2.4)
		makeFoodOnTable("medkit", cx + 7, cz - 9, 2.4)
		makeTable(cx - 15, cz - 9, 8, 3.5, 1.8)
		makeFlashlightPickup(Vector3.new(cx - 15, 1.825, cz - 9))
		makeLamp(Vector3.new(cx - 14, 10, cz), 1.8, 36)
		makeLamp(Vector3.new(cx + 14, 10, cz), 1.8, 36)
	end

	-- Row A (south of Main Street, facing north onto Main Street) --------------
	-- Warehouse (-202, 1)
	buildBuilding(-202, 1, 60, 42, 15, Color3.fromRGB(170, 176, 184), Color3.fromRGB(74, 78, 88), {
		doorNorth = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(176, 176, 178), trimColor = Color3.fromRGB(240, 242, 244),
		windowColor = Color3.fromRGB(132, 164, 188), roofUnit = true,
	})
	makeSign("WAREHOUSE", Vector3.new(-202, 18.5, 22), 18)
	makeGunRack("minigun", Vector3.new(-226, 0, 14))
	makeGunRack("flamethrower", Vector3.new(-178, 0, 7))
	makeCashStash(Vector3.new(-177, 0, 16), 80, "warehouse_cash")
	makeTable(-202, -8, 12, 4, 2.3)
	makeFood(Vector3.new(-202, 2.45, -8), "medkit")
	makeFoodOnTable("water", -205.5, -8, 2.3)
	for _, spot in ipairs({
		Vector2.new(-224, -12), Vector2.new(-221, -4), Vector2.new(-181, -14),
		Vector2.new(-178, -5), Vector2.new(-223, 8), Vector2.new(-179, 11),
	}) do
		newPart({
			Name = "WarehouseCrate",
			Size = Vector3.new(5.5, 5.5, 5.5),
			CFrame = CFrame.new(spot.X, 2.75, spot.Y),
			Color = Color3.fromRGB(184, 172, 152),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	makeLamp(Vector3.new(-202, 12, 1), 2, 40)
	makeLamp(Vector3.new(-216, 12, 9), 1.6, 34)
	makeLamp(Vector3.new(-188, 12, -9), 1.6, 34)

	-- Church (-142, -4)
	buildBuilding(-142, -4, 40, 52, 17, Color3.fromRGB(208, 206, 200), Color3.fromRGB(82, 84, 92), {
		doorNorth = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(178, 176, 170), trimColor = Color3.fromRGB(242, 240, 234),
		windowColor = Color3.fromRGB(170, 190, 208), rails = true,
	})
	makeSign("CHURCH", Vector3.new(-142, 20.5, 22), 14)
	for _, z in ipairs({ 8, 1, -6, -13 }) do
		for _, x in ipairs({ -153, -131 }) do
			newPart({
				Name = "Pew",
				Size = Vector3.new(13, 0.5, 1.8),
				CFrame = CFrame.new(x, 1.2, z),
				Color = Color3.fromRGB(190, 172, 146),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = true,
			}, workspace)
			newPart({
				Name = "PewBack",
				Size = Vector3.new(13, 1.0, 0.28),
				CFrame = CFrame.new(x, 1.75, z + 0.85),
				Color = Color3.fromRGB(190, 172, 146),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = true,
			}, workspace)
		end
	end
	newPart({
		Name = "Altar",
		Size = Vector3.new(10, 1.8, 2.8),
		CFrame = CFrame.new(-142, 0.9, -24),
		Color = Color3.fromRGB(228, 224, 216),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	makeFood(Vector3.new(-144.5, 1.8, -24), "medkit")
	makeFood(Vector3.new(-139.5, 1.8, -24), "medkit")
	makeFlashlightPickup(Vector3.new(-146, 1.85, -24))
	newPart({
		Name = "Steeple",
		Size = Vector3.new(12, 8, 12),
		CFrame = CFrame.new(-142, 21, -24),
		Color = Color3.fromRGB(208, 206, 200),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	newPart({
		Name = "SteepleRoof",
		Size = Vector3.new(14, 0.7, 14),
		CFrame = CFrame.new(-142, 25.4, -24),
		Color = Color3.fromRGB(86, 88, 96),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	makeLamp(Vector3.new(-142, 12, 4), 1.7, 36)
	makeLamp(Vector3.new(-142, 12, -16), 1.6, 34)
	for index, spot in ipairs({
		Vector2.new(-156, -40), Vector2.new(-146, -40), Vector2.new(-136, -40), Vector2.new(-126, -40),
		Vector2.new(-156, -48), Vector2.new(-146, -48), Vector2.new(-136, -48), Vector2.new(-126, -48),
		Vector2.new(-151, -56), Vector2.new(-131, -56),
	}) do
		makeTombstone(spot.X, spot.Y, 0)
	end

	-- Diner (-90, 7)
	buildBuilding(-90, 7, 44, 30, 10, Color3.fromRGB(208, 130, 114), Color3.fromRGB(86, 78, 82), {
		doorNorth = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(184, 182, 176), trimColor = Color3.fromRGB(246, 240, 234),
		windowColor = Color3.fromRGB(246, 192, 144), roofUnit = true,
	})
	addAwning(-90, 7, 30, 10, Color3.fromRGB(214, 94, 78), true)
	makeSign("DINER", Vector3.new(-90, 13.5, 22), 16)
	makeTable(-90, 12, 26, 4.5, 2.4)
	makeFood(Vector3.new(-102, 3.0, 12), "burger")
	makeFood(Vector3.new(-94, 2.65, 12), "soda")
	makeFood(Vector3.new(-86, 3.0, 12), "burger")
	makeFood(Vector3.new(-78, 2.65, 12), "soda")
	makeFoodOnTable("water", -98, 12, 2.4)
	makeFoodOnTable("water", -82, 12, 2.4)
	makeTable(-77, 4, 5, 4, 2.1)
	makeFood(Vector3.new(-77, 2.35, 4), "soda")
	makeLamp(Vector3.new(-90, 8, 7), 1.5, 30)
	makeGunRack("bat", Vector3.new(-106.5, 0, 16))

	-- House A (-41, 9)
	buildBuilding(-41, 9, 34, 26, 10, Color3.fromRGB(188, 198, 210), Color3.fromRGB(76, 80, 90), {
		house = true, doorNorth = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(164, 156, 144), trimColor = Color3.fromRGB(244, 244, 240),
		chimney = true, rails = true, chimneyColor = Color3.fromRGB(152, 140, 128),
	})
	makeSign("ABANDONED HOUSE", Vector3.new(-41, 14.5, 22), 20)
	furnishHouse(-41, 9, 34, 26, { "beans" }, true, 45, "houseA_cash")
	makeLamp(Vector3.new(-41, 8, 9), 1.4, 28)

	-- Row A right side: School, Police HQ, Gas Station, House B ----------------
	placeSchool(46, 4)
	placePoliceHQ(115, 4)

	-- Gas Station (170, -6) with forecourt under the canopy towards Main Street
	buildBuilding(170, -6, 32, 24, 10, Color3.fromRGB(226, 218, 200), Color3.fromRGB(90, 94, 98), {
		doorNorth = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(180, 178, 172), trimColor = Color3.fromRGB(246, 242, 234),
		roofUnit = true,
	})
	makeSign("GAS STATION", Vector3.new(170, 13.5, 6), 18)
	makeTable(170, -3, 10, 3.5, 2.3)
	makeFood(Vector3.new(167.5, 2.55, -3), "soda")
	makeFood(Vector3.new(170, 2.9, -3), "burger")
	makeFood(Vector3.new(172.5, 2.5, -3), "beans")
	makeFoodOnTable("water", 165.8, -3, 2.3)
	newPart({
		Name = "Forecourt",
		Size = Vector3.new(38, 0.11, 22),
		CFrame = CFrame.new(170, 0.065, 19),
		Color = Color3.fromRGB(174, 176, 180),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	for _, x in ipairs({ 157, 183 }) do
		newPart({
			Name = "CanopyPost",
			Size = Vector3.new(0.6, 6, 0.6),
			CFrame = CFrame.new(x, 3.1, 19),
			Color = Color3.fromRGB(236, 236, 234),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, workspace)
	end
	newPart({
		Name = "CanopyRoof",
		Size = Vector3.new(34, 0.6, 16),
		CFrame = CFrame.new(170, 6.3, 19),
		Color = Color3.fromRGB(238, 238, 235),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	newPart({
		Name = "CanopyTrim",
		Size = Vector3.new(34.4, 0.5, 16.4),
		CFrame = CFrame.new(170, 5.95, 19),
		Color = Color3.fromRGB(214, 94, 78),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	for _, x in ipairs({ 162, 178 }) do
		newPart({
			Name = "GasPump",
			Size = Vector3.new(1.8, 3.2, 1.3),
			CFrame = CFrame.new(x, 1.75, 19),
			Color = Color3.fromRGB(214, 94, 78),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
		newPart({
			Name = "GasPumpTop",
			Size = Vector3.new(2.0, 0.3, 1.5),
			CFrame = CFrame.new(x, 3.45, 19),
			Color = Color3.fromRGB(240, 240, 238),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, workspace)
	end
	makeLamp(Vector3.new(170, 8, -6), 1.5, 28)

	-- House B (214, 8)
	buildBuilding(214, 8, 36, 28, 10, Color3.fromRGB(216, 202, 178), Color3.fromRGB(84, 78, 74), {
		house = true, doorNorth = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(168, 158, 144), trimColor = Color3.fromRGB(246, 242, 234),
		chimney = true, rails = true, chimneyColor = Color3.fromRGB(158, 142, 128),
	})
	makeSign("ABANDONED HOUSE", Vector3.new(214, 14.5, 22), 20)
	furnishHouse(214, 8, 36, 28, { "medkit", "soda" }, true, 55, "houseB_cash")
	makeLamp(Vector3.new(214, 8, 8), 1.4, 28)

	----------------------------------------------------------------
	-- ROTTEN ROOST FARM (south-east, z ~ -176): the infected crows' roost.
	-- A big red barn with free shotgun racks, a silo, hay bales and a crow
	-- weather vane. Crows are far more common around this corner of the map
	-- (see spawnAmbientZombie, State.crowFarm).
	----------------------------------------------------------------
	local roostX, roostZ = 150, -176
	buildBuilding(roostX, roostZ, 54, 36, 12, Color3.fromRGB(172, 84, 68), Color3.fromRGB(64, 58, 58), {
		doorNorth = true, population = 10, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(164, 144, 122), trimColor = Color3.fromRGB(242, 232, 216),
		windowColor = Color3.fromRGB(236, 190, 120), roofUnit = true,
	})
	addAwning(roostX, roostZ, 36, 12, Color3.fromRGB(152, 62, 52), true)
	makeSign("ROTTEN ROOST FARM", Vector3.new(roostX, 16.5, roostZ + 18), 24)
	State.crowFarm = Vector3.new(roostX, 0, roostZ)
	makeGunRack("autoshotgun", Vector3.new(roostX - 22, 0, roostZ - 2))
	makeGunRack("shotgun", Vector3.new(roostX - 22, 0, roostZ + 4))
	makeTable(roostX + 2, roostZ - 6, 14, 4, 2.4)
	makeFoodOnTable("medkit", roostX - 2, roostZ - 6, 2.4)
	makeFoodOnTable("beans", roostX + 2, roostZ - 6, 2.4)
	makeFoodOnTable("soda", roostX + 6, roostZ - 6, 2.4)
	makeTable(roostX + 18, roostZ + 8, 7, 4, 2.2)
	makeCashStash(Vector3.new(roostX + 18, 2.1, roostZ + 8), 70, "roost_cash")
	makeFoodOnTable("water", roostX + 16.5, roostZ + 8, 2.2)
	makeFoodOnTop("burger", roostX - 14, roostZ - 12, 0.3)
	makeFoodOnTop("soda", roostX - 11, roostZ - 12, 0.3)
	State.addModPickup("lighttrigger", roostX + 19, roostZ - 12, 0.3)
	makeLamp(Vector3.new(roostX, 10, roostZ), 1.8, 36)
	makeLamp(Vector3.new(roostX - 16, 10, roostZ - 10), 1.5, 30)
	newPart({
		Name = "FarmSilo",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(19, 8.4, 8.4),
		CFrame = CFrame.new(roostX + 32, 9.5, roostZ - 9) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(190, 188, 180),
		Material = Enum.Material.Metal,
		CanCollide = true,
	}, workspace)
	newPart({
		Name = "FarmSiloDome",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(8.6, 8.6, 8.6),
		CFrame = CFrame.new(roostX + 32, 19, roostZ - 9),
		Color = Color3.fromRGB(150, 66, 56),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	for _, spot in ipairs({
		{ -33, 2, 0 }, { -32, -5, 0 }, { -30.5, 7, 0 }, { -33, -1, 1 },
		{ -20, 21.5, 0 }, { 16, 21.5, 0 }, { 15.5, 22, 1 },
	}) do
		newPart({
			Name = "HayBale",
			Size = Vector3.new(3.6, 2.2, 2.6),
			CFrame = CFrame.new(roostX + spot[1], 1.1 + spot[3] * 2.2, roostZ + spot[2])
				* CFrame.Angles(0, spot[1] * 0.1, 0),
			Color = Color3.fromRGB(214, 186, 102),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	newPart({
		Name = "RoostVanePost",
		Size = Vector3.new(0.22, 4.2, 0.22),
		CFrame = CFrame.new(roostX, 14.1, roostZ + 4),
		Color = Color3.fromRGB(44, 46, 52),
		Material = Enum.Material.Metal,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "RoostVaneCrow",
		Size = Vector3.new(1.7, 0.16, 0.5),
		CFrame = CFrame.new(roostX, 16.2, roostZ + 4) * CFrame.Angles(0, math.rad(35), 0),
		Color = Color3.fromRGB(34, 34, 40),
		Material = Enum.Material.Metal,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	----------------------------------------------------------------
	-- K9 KENNEL (south-west, z ~ -142): the infected dogs' old pound.
	-- Kennel cages line both side walls, with throwing knives + spiked bat
	-- racks, medkits, doghouses and bowls outside. Dogs are far more common
	-- around this corner of the map (see spawnAmbientZombie, State.dogKennel).
	----------------------------------------------------------------
	local kennelX, kennelZ = -158, -142
	buildBuilding(kennelX, kennelZ, 46, 30, 10, Color3.fromRGB(196, 206, 200), Color3.fromRGB(72, 78, 82), {
		doorNorth = true, population = 9, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(170, 174, 172), trimColor = Color3.fromRGB(240, 244, 240),
		windowColor = Color3.fromRGB(150, 196, 210), roofUnit = true,
	})
	addAwning(kennelX, kennelZ, 30, 10, Color3.fromRGB(70, 128, 124), true)
	makeSign("K9 KENNEL", Vector3.new(kennelX, 14.5, kennelZ + 15), 18)
	State.dogKennel = Vector3.new(kennelX, 0, kennelZ)
	for _, side in ipairs({ -1, 1 }) do
		for _, zoff in ipairs({ -10, -4, 2, 8 }) do
			local cageX = kennelX + side * 19.5
			local cageZ = kennelZ + zoff
			newPart({
				Name = "KennelBack",
				Size = Vector3.new(0.25, 4.2, 5.2),
				CFrame = CFrame.new(cageX + side * 2.4, 2.4, cageZ),
				Color = Color3.fromRGB(86, 94, 102),
				Material = Enum.Material.Metal,
				CanCollide = true,
			}, workspace)
			for _, dz in ipairs({ -2.6, 2.6 }) do
				newPart({
					Name = "KennelSide",
					Size = Vector3.new(5.0, 4.2, 0.22),
					CFrame = CFrame.new(cageX, 2.4, cageZ + dz),
					Color = Color3.fromRGB(96, 104, 112),
					Material = Enum.Material.Metal,
					CanCollide = true,
				}, workspace)
			end
			newPart({
				Name = "KennelTop",
				Size = Vector3.new(5.0, 0.22, 5.2),
				CFrame = CFrame.new(cageX, 4.5, cageZ),
				Color = Color3.fromRGB(78, 86, 94),
				Material = Enum.Material.Metal,
				CanCollide = false,
			}, workspace)
			newPart({
				Name = "KennelPad",
				Size = Vector3.new(4.6, 0.1, 4.8),
				CFrame = CFrame.new(cageX, 0.36, cageZ),
				Color = Color3.fromRGB(120, 116, 108),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = false,
				CanQuery = false,
			}, workspace)
		end
	end
	makeGunRack("dagger", Vector3.new(kennelX - 11, 0, kennelZ + 11.5))
	makeGunRack("spikedbat", Vector3.new(kennelX - 7.5, 0, kennelZ + 11.5))
	makeTable(kennelX, kennelZ - 3, 9, 3.5, 2.3)
	makeFoodOnTable("medkit", kennelX - 2.4, kennelZ - 3, 2.3)
	makeFoodOnTable("medkit", kennelX + 2.4, kennelZ - 3, 2.3)
	makeFoodOnTable("water", kennelX, kennelZ - 3, 2.3)
	makeTable(kennelX, kennelZ + 5, 8, 3.5, 2.2)
	makeCashStash(Vector3.new(kennelX, 2.1, kennelZ + 5), 75, "kennel_cash")
	State.addModPickup("foregrip", kennelX + 15, kennelZ + 11.5, 0.3)
	makeLamp(Vector3.new(kennelX, 8, kennelZ), 1.7, 32)
	makeLamp(Vector3.new(kennelX, 8, kennelZ - 9), 1.5, 28)
	for _, spot in ipairs({ { -14, 20 }, { 14, 20.5 } }) do
		local hx, hz = kennelX + spot[1], kennelZ + spot[2]
		newPart({
			Name = "Doghouse",
			Size = Vector3.new(3.4, 2.4, 3.8),
			CFrame = CFrame.new(hx, 1.5, hz),
			Color = Color3.fromRGB(150, 92, 74),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
		newPart({
			Name = "DoghouseRoof",
			Size = Vector3.new(4.0, 0.5, 4.3),
			CFrame = CFrame.new(hx, 2.95, hz),
			Color = Color3.fromRGB(64, 58, 58),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, workspace)
		newPart({
			Name = "DoghouseDoor",
			Size = Vector3.new(1.3, 1.7, 0.14),
			CFrame = CFrame.new(hx, 1.2, hz + 1.92),
			Color = Color3.fromRGB(14, 12, 12),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	for _, spot in ipairs({ { -7, 18.4 }, { 7.5, 18.4 } }) do
		newPart({
			Name = "WaterBowl",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.5, 1.6, 1.6),
			CFrame = CFrame.new(kennelX + spot[1], 0.26, kennelZ + spot[2]) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(110, 170, 220),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	-- Row B fixed buildings (facing south onto Main Street, front wall z = 58) --
	-- House C (-115, 71) 34 x 26
	buildBuilding(-115, 71, 34, 26, 10, Color3.fromRGB(178, 192, 174), Color3.fromRGB(80, 84, 82), {
		house = true, roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(168, 160, 148), trimColor = Color3.fromRGB(244, 244, 240),
		chimney = true, rails = true, chimneyColor = Color3.fromRGB(152, 142, 132),
	})
	makeSign("ABANDONED HOUSE", Vector3.new(-115, 14.5, 58), 20)
	furnishHouse(-115, 71, 34, 26, { "burger", "beans" }, false, 45, "houseC_cash")
	makeLamp(Vector3.new(-115, 8, 71), 1.4, 28)

	-- Gun Shop (96, 73) 42 x 30
	buildBuilding(96, 73, 42, 30, 11, Color3.fromRGB(146, 160, 180), Color3.fromRGB(74, 80, 92), {
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(178, 180, 184), trimColor = Color3.fromRGB(242, 244, 248),
		windowColor = Color3.fromRGB(132, 172, 206), roofUnit = true,
	})
	makeSign("GUN SHOP", Vector3.new(96, 14.5, 58), 18)
	makeGunRack("smg", Vector3.new(80.5, 0, 66))
	makeGunRack("magnum", Vector3.new(80.5, 0, 70))
	makeGunRack("viper", Vector3.new(80.5, 0, 74))
	makeGunRack("shotgun", Vector3.new(80.5, 0, 78))
	makeGunRack("rifle", Vector3.new(80.5, 0, 82))
	makeGunRack("sniper", Vector3.new(111.5, 0, 68))
	makeGunRack("carbine", Vector3.new(111.5, 0, 74))
	makeGunRack("autoshotgun", Vector3.new(111.5, 0, 80))
	makeGunRack("shuriken", Vector3.new(80.5, 0, 62))
	makeGunRack("spikedbat", Vector3.new(111.5, 0, 62.5))
	makeTable(96, 84, 14, 4, 2.4)
	makeCashStash(Vector3.new(96, 2.3, 84), 70, "gunshop_cash")
	makeLamp(Vector3.new(96, 8.5, 73), 1.7, 32)

	----------------------------------------------------------------
	-- 15 RANDOM BUILDINGS ON NEIGHBOURHOOD LOTS (Row B + Row C)
	----------------------------------------------------------------
	-- Slots 1..15 match the NEW_TOWN order; every server does random valid swaps
	-- so the town changes while every building always fits and never overlaps.
	-- Row B faces Main Street (front wall z = 58); Row C faces Second Street
	-- (front wall z = 158).
	local slotDefs = {
		{ x = -33, front = 58, w = 30, d = 24 },   -- 1 cabin
		{ x = -73, front = 58, w = 36, d = 30 },   -- 2 two-story
		{ x = -114, front = 158, w = 34, d = 20 }, -- 3 trailer
		{ x = -212, front = 58, w = 44, d = 36 },  -- 4 farmhouse
		{ x = 41, front = 58, w = 50, d = 36 },    -- 5 mansion
		{ x = -162, front = 58, w = 44, d = 32 },  -- 6 grocery
		{ x = -159, front = 158, w = 38, d = 28 }, -- 7 pharmacy
		{ x = 147, front = 58, w = 44, d = 32 },   -- 8 hardware
		{ x = 135, front = 158, w = 36, d = 26 },  -- 9 liquor
		{ x = 86, front = 158, w = 38, d = 28 },   -- 10 clothing
		{ x = 199, front = 58, w = 46, d = 32 },   -- 11 police station
		{ x = 35, front = 158, w = 38, d = 30 },   -- 12 hunting
		{ x = -210, front = 158, w = 46, d = 32 }, -- 13 surplus
		{ x = 182, front = 158, w = 34, d = 26 },  -- 14 black market
		{ x = -69, front = 158, w = 36, d = 28 },  -- 15 pawn
	}
	local slotOrder = {}
	for index = 1, #NEW_TOWN do
		slotOrder[index] = index
	end
	for _ = 1, 300 do
		local i = math.random(#NEW_TOWN)
		local j = math.random(#NEW_TOWN)
		if i ~= j then
			local defI, defJ = NEW_TOWN[i], NEW_TOWN[j]
			local slotI, slotJ = slotDefs[slotOrder[i]], slotDefs[slotOrder[j]]
			if defI.w <= slotJ.w and defI.d <= slotJ.d and defJ.w <= slotI.w and defJ.d <= slotI.d then
				slotOrder[i], slotOrder[j] = slotOrder[j], slotOrder[i]
			end
		end
	end
	for index, def in ipairs(NEW_TOWN) do
		local slot = slotDefs[slotOrder[index]]
		def.place(slot.x, slot.front + def.d * 0.5)
	end

	----------------------------------------------------------------
	-- PARK + MILITARY CHECKPOINT (open fighting space between the streets)
	----------------------------------------------------------------
	-- paved plaza path across the middle of the park
	newPart({
		Name = "ParkPath",
		Size = Vector3.new(224, 0.1, 7),
		CFrame = CFrame.new(-128, 0.05, 110),
		Color = sidewalkColor,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "ParkPath",
		Size = Vector3.new(224, 0.1, 7),
		CFrame = CFrame.new(128, 0.05, 110),
		Color = sidewalkColor,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	makeSign("CHECKPOINT", Vector3.new(-150, 9.5, 95), 16)
	makeTent(-150, 106)
	makeGunRack("rpg", Vector3.new(-150, 0, 106))
	makeGunRack("plasma", Vector3.new(-162, 0, 100))
	makeGunRack("rocketpod", Vector3.new(-138, 0, 100))
	for _, offset in ipairs({
		Vector2.new(-172, 99), Vector2.new(-172, 103),
		Vector2.new(-128, 99), Vector2.new(-128, 103),
	}) do
		newPart({
			Name = "CheckpointSandbag",
			Size = Vector3.new(3.4, 1.1, 1.6),
			CFrame = CFrame.new(offset.X, 0.55, offset.Y),
			Color = Color3.fromRGB(198, 186, 156),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	for _, spot in ipairs({ Vector2.new(-162, 114), Vector2.new(-138, 114) }) do
		newPart({
			Name = "AmmoCrate",
			Size = Vector3.new(4.4, 3.2, 3.2),
			CFrame = CFrame.new(spot.X, 1.6, spot.Y),
			Color = Color3.fromRGB(154, 168, 132),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
	end
	makeFood(Vector3.new(-162, 3.2, 114), "medkit")

	----------------------------------------------------------------
	-- MERCY HOSPITAL (south of the fort, bigger 84 x 56)
	----------------------------------------------------------------
	local hospitalX, hospitalZ = 0, -260
	buildBuilding(hospitalX, hospitalZ, 84, 56, 17, Color3.fromRGB(234, 238, 240), Color3.fromRGB(82, 92, 98), {
		doorNorth = true,
		mutant = true,
		population = 14,
		roofMaterial = Enum.Material.SmoothPlastic,
		floorColor = Color3.fromRGB(192, 196, 200), trimColor = Color3.fromRGB(246, 248, 250),
		windowColor = Color3.fromRGB(142, 196, 218), roofUnit = true,
	})
	makeSign("MERCY HOSPITAL", Vector3.new(hospitalX, 21, hospitalZ + 28), 28)
	State.hospitalCenter = Vector3.new(hospitalX, 0, hospitalZ)

	newPart({
		Name = "HospitalCrossV",
		Size = Vector3.new(3.2, 9, 0.5),
		CFrame = CFrame.new(hospitalX, 13, hospitalZ + 28.3),
		Color = Color3.fromRGB(226, 74, 70),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "HospitalCrossH",
		Size = Vector3.new(9, 3.2, 0.5),
		CFrame = CFrame.new(hospitalX, 13, hospitalZ + 28.3),
		Color = Color3.fromRGB(226, 74, 70),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	-- reception and loot (desk sits behind the elevator pad)
	makeTable(hospitalX, hospitalZ + 10, 30, 4, 2.4)
	makeFoodOnTable("medkit", hospitalX - 10, hospitalZ + 10, 2.4)
	makeFoodOnTable("medkit", hospitalX + 10, hospitalZ + 10, 2.4)
	makeFoodOnTable("water", hospitalX - 3, hospitalZ + 10, 2.4)
	makeFoodOnTable("water", hospitalX + 3, hospitalZ + 10, 2.4)
	makeTable(hospitalX + 32, hospitalZ + 14, 7, 4, 1.8)
	makeFlashlightPickup(Vector3.new(hospitalX + 32, 1.825, hospitalZ + 14))
	makeCashStash(Vector3.new(hospitalX - 35, 0, hospitalZ + 18), 100, "hospital_cash")
	makeGunRack("smg", Vector3.new(hospitalX + 34, 0, hospitalZ + 2))

	-- beds
	for _, x in ipairs({ -32, -21, 21, 32 }) do
		for _, z in ipairs({ hospitalZ - 10, hospitalZ - 19 }) do
			newPart({
				Name = "HospitalBedFrame",
				Size = Vector3.new(4.2, 0.8, 7),
				CFrame = CFrame.new(x, 0.7, z),
				Color = Color3.fromRGB(154, 164, 170),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = true,
			}, workspace)
			newPart({
				Name = "HospitalMattress",
				Size = Vector3.new(3.8, 0.5, 6.4),
				CFrame = CFrame.new(x, 1.35, z),
				Color = Color3.fromRGB(238, 238, 234),
				Material = Enum.Material.SmoothPlastic,
				CanCollide = true,
			}, workspace)
		end
	end
	makeFoodOnTop("medkit", -32, hospitalZ - 10, 1.6)
	makeFoodOnTop("medkit", 32, hospitalZ - 19, 1.6)

	-- operating area
	newPart({
		Name = "OperatingTable",
		Size = Vector3.new(12, 1.4, 5),
		CFrame = CFrame.new(hospitalX, 0.7, hospitalZ - 22),
		Color = Color3.fromRGB(172, 182, 188),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
	}, workspace)
	makeFoodOnTop("medkit", hospitalX - 2, hospitalZ - 22, 1.4)
	makeLamp(Vector3.new(hospitalX, 11, hospitalZ - 22), 1.8, 34)
	makeLamp(Vector3.new(hospitalX - 20, 11, hospitalZ + 8), 1.6, 34)
	makeLamp(Vector3.new(hospitalX + 20, 11, hospitalZ + 8), 1.6, 34)

	-- blood on the hospital floor
	for _, offset in ipairs({
		Vector2.new(-24, 4), Vector2.new(16, -4), Vector2.new(6, -16),
		Vector2.new(26, -18), Vector2.new(-26, -12), Vector2.new(-8, 18),
	}) do
		newPart({
			Name = "Blood",
			Size = Vector3.new(math.random(4, 7), 0.04, math.random(3, 5)),
			CFrame = CFrame.new(hospitalX + offset.X, 0.33, hospitalZ + offset.Y)
				* CFrame.Angles(0, math.random() * 3, 0),
			Color = Color3.fromRGB(82, 14, 14),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
	end

	----------------------------------------------------------------
	-- MAP SIGN OUTSIDE THE FORT GATE
	----------------------------------------------------------------
	newPart({
		Name = "MapSignPost",
		Size = Vector3.new(0.5, 5, 0.5),
		CFrame = CFrame.new(20, 2.5, -20),
		Color = Color3.fromRGB(84, 90, 104),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	makeSign("NEIGHBOURHOOD MAP - MAIN STREET + PARK + SECOND STREET - SHOPS AND HOUSES ON EVERY STREET - HOSPITAL SOUTH - FOREST NORTH", Vector3.new(20, 5.6, -20), 16, true)
	local mapLight = newPart({
		Name = "MapSignLamp",
		Size = Vector3.new(1, 0.6, 0.4),
		CFrame = CFrame.new(20, 6.8, -20),
		Color = Color3.fromRGB(255, 214, 150),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local lampLight = Instance.new("PointLight")
	lampLight.Brightness = 1.4
	lampLight.Range = 20
	lampLight.Color = Color3.fromRGB(255, 205, 150)
	lampLight.Parent = mapLight

	----------------------------------------------------------------
	-- RANDOM NATURE (trees, bushes, rocks)
	----------------------------------------------------------------
	local function overlaps(a, b)
		return a.minX < b.maxX and a.maxX > b.minX and a.minZ < b.maxZ and a.maxZ > b.minZ
	end
	local blockers = {
		{ minX = -70, maxX = 70, minZ = -116, maxZ = -18 },       -- fort
		{ minX = -52, maxX = 52, minZ = -294, maxZ = -224 },      -- hospital + porch
		{ minX = -164, maxX = -118, minZ = -62, maxZ = -30 },     -- graveyard
		{ minX = -176, maxX = -124, minZ = 92, maxZ = 118 },      -- checkpoint
		{ minX = -196, maxX = -136, minZ = -234, maxZ = -192 },   -- lake
		{ minX = -240, maxX = 240, minZ = 30, maxZ = 56 },        -- Main Street + curbs
		{ minX = -240, maxX = 240, minZ = 124, maxZ = 156 },      -- Second Street + curbs
		{ minX = -18, maxX = 18, minZ = -35, maxZ = 196 },        -- Fort Road + curbs
		{ minX = 150, maxX = 190, minZ = 4, maxZ = 32 },          -- gas forecourt
		{ minX = -8, maxX = 8, minZ = -230, maxZ = -104 },        -- hospital walkway
		{ minX = -240, maxX = -16, minZ = 106, maxZ = 114 },      -- park path west
		{ minX = 16, maxX = 240, minZ = 106, maxZ = 114 },        -- park path east
		{ minX = 90, maxX = 122, minZ = 115, maxZ = 125 },        -- wood piles in the east park
		{ minX = -240, maxX = 240, minZ = 196, maxZ = 372 },      -- north forest (built separately)
	}
	for _, box in ipairs(State.buildings) do
		table.insert(blockers, {
			minX = box.minX - 6, maxX = box.maxX + 6,
			minZ = box.minZ - 6, maxZ = box.maxZ + 6,
		})
	end
	local natureRects = {}
	local function findNatureSpot(size)
		for _ = 1, 160 do
			local x = math.random(MAP.minX + 10, MAP.maxX - 10)
			local z = math.random(MAP.minZ + 10, MAP.maxZ - 10)
			local rect = {
				minX = x - size, maxX = x + size,
				minZ = z - size, maxZ = z + size,
			}
			local blocked = false
			for _, box in ipairs(blockers) do
				if overlaps(rect, box) then
					blocked = true
					break
				end
			end
			if not blocked then
				for _, box in ipairs(natureRects) do
					if overlaps(rect, box) then
						blocked = true
						break
					end
				end
			end
			if not blocked then
				table.insert(natureRects, rect)
				return x, z
			end
		end
		return nil
	end

	for _ = 1, 30 do
		local x, z = findNatureSpot(4)
		if x then
			makeTree(x, z)
			table.insert(State.treeSpots, Vector2.new(x, z))
		end
	end
	for _ = 1, 16 do
		local x, z = findNatureSpot(2.5)
		if x then
			makeBush(x, z)
		end
	end
	for _ = 1, 10 do
		local x, z = findNatureSpot(3)
		if x then
			makeRock(x, z)
		end
	end

	-- NORTH FOREST: dense old trees, a winding dirt trail and the UNKNOWN's
	-- favourite stalking ground (trees are stored in State.forestTrees).
	if State.buildNorthernForest then
		State.buildNorthernForest()
	end

	-- lake (clean flat pond south-west of the church) with a dark bed under the
	-- reflective Glass surface so the water reads with depth (v61).
	newPart({
		Name = "LakeBed",
		Size = Vector3.new(55, 0.06, 35),
		CFrame = CFrame.new(-166, 0.01, -213),
		Color = Color3.fromRGB(28, 54, 64),
		Material = Enum.Material.Slate,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	newPart({
		Name = "Lake",
		Size = Vector3.new(54, 0.25, 34),
		CFrame = CFrame.new(-166, 0.17, -213),
		Color = Color3.fromRGB(64, 122, 150),
		Material = Enum.Material.Glass,
		Transparency = 0.1,
		Reflectance = 0.22,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	----------------------------------------------------------------
	-- BLOODSTAINS ON STREETS, SIDEWALKS, YARDS AND THE PARK
	----------------------------------------------------------------
	for _, spec in ipairs({
		{ 0, 14, 0.16, 2.4, 0.4 }, { 34, 42, 0.16, 2.6, 1.2 }, { -70, 37, 0.16, 2.0, 0.7 },
		{ 92, 45, 0.16, 2.2, 2.0 }, { -140, 141, 0.16, 2.5, 0.3 }, { 110, 136, 0.16, 2.0, 1.7 },
		{ 0, 102, 0.16, 1.8, 0.9 }, { 0, 172, 0.16, 1.7, 2.4 }, { 60, 106, 0.03, 2.4, 0.5 },
		{ 150, 106, 0.03, 2.0, 1.1 }, { 118, 118, 0.03, 1.6, 2.6 }, { 210, 112, 0.03, 2.1, 0.2 },
		{ -205, 112, 0.03, 2.2, 1.5 }, { -96, 108, 0.03, 1.7, 0.8 }, { 44, 119, 0.03, 1.5, 2.2 },
		{ 46, -24, 0.03, 2.0, 0.6 }, { 115, -24, 0.03, 1.8, 1.9 }, { -90, -12, 0.03, 1.6, 2.8 },
		{ 214, -11, 0.03, 1.5, 1.0 }, { 30, 27, 0.12, 1.7, 0.4 }, { 112, 27, 0.12, 1.5, 1.1 },
		{ -120, 27, 0.12, 1.6, 2.0 }, { -160, 51, 0.12, 1.9, 0.4 }, { -40, 51, 0.12, 1.6, 2.1 },
		{ 90, 51, 0.12, 1.8, 1.3 }, { 180, 51, 0.12, 1.5, 0.1 }, { -150, 151, 0.12, 1.7, 0.9 },
		{ -50, 151, 0.12, 1.5, 2.3 }, { 60, 151, 0.12, 1.8, 1.2 }, { 180, 151, 0.12, 1.6, 0.5 },
		{ 10, -46, 0.10, 2.0, 0.8 }, { -22, -62, 0.10, 1.6, 2.2 }, { -4, -80, 0.10, 1.5, 1.4 },
		{ 2, -150, 0.12, 1.8, 0.2 }, { 1, -205, 0.12, 1.6, 1.8 }, { -22, -222, 0.03, 2.2, 0.5 },
		{ 20, -214, 0.03, 1.9, 1.6 }, { -6, -188, 0.03, 1.6, 2.5 }, { 170, 14, 0.14, 1.8, 0.9 },
		{ 168, 25, 0.14, 1.5, 2.1 }, { 50, 98, 0.03, 1.8, 2.8 }, { -190, 116, 0.03, 1.6, 1.0 },
		{ 160, 113, 0.03, 1.7, 0.3 }, { 190, 103, 0.03, 1.5, 1.9 },
	}) do
		stain(spec[1], spec[2], spec[3], spec[4], spec[5])
	end

	----------------------------------------------------------------
	-- ZOMBIE SPAWN POINTS
	----------------------------------------------------------------
	State.spawnPoints = {
		Vector3.new(0, 0, 12),
		Vector3.new(0, 0, 40),
		Vector3.new(0, 0, 80),
		Vector3.new(0, 0, 110),
		Vector3.new(0, 0, 140),
		Vector3.new(0, 0, 178),
		Vector3.new(-120, 0, 40),
		Vector3.new(120, 0, 40),
		Vector3.new(-120, 0, 140),
		Vector3.new(120, 0, 140),
		Vector3.new(110, 0, 106),
		Vector3.new(-205, 0, 110),
	}
end

----------------------------------------------------------------
-- PLAYERS
----------------------------------------------------------------
State.updateSpeed = function(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	-- Downed players can only crawl slowly until they are revived.
	if State.downed and State.downed[player] then
		humanoid.WalkSpeed = 4
		return
	end
	local baseSpeed = 16 + (State.permSpeed[player] or 0) * 2
	local speed = baseSpeed
	if State.aiming[player] then
		speed = baseSpeed * CONFIG.aimSpeedMultiplier
	elseif State.sprinting[player] then
		speed = baseSpeed * CONFIG.sprintMultiplier
	end
	humanoid.WalkSpeed = speed
end

local function applyPermanentStats(player, humanoid)
	if not humanoid then
		return
	end
	local permanentHealth = (State.permHealth[player] or 0) * 25
	local runHealth = (State.hpLevel[player] or 0) * 25
	humanoid.MaxHealth = 100 + permanentHealth + runHealth
	humanoid.Health = humanoid.MaxHealth
	State.updateSpeed(player)
	State.maxSlots[player] = 2 + (State.permSlots[player] or 0)
end

State.applyResume = function(player)
	local pending = State.resume[player]
	if not pending then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		-- Character is not ready yet; keep the save for the next spawn.
		return
	end
	if playerInLobby(player) then
		-- A lobby respawn is not a town run; drop any pending resume.
		State.resume[player] = nil
		return
	end
	State.resume[player] = nil

	-- Put the player back where they left, with the same HP and the survival
	-- timer continuing from where it stopped.
	character:PivotTo(CFrame.new(pending.position))
	humanoid.MaxHealth = pending.maxHp
	humanoid.Health = math.clamp(pending.hp, 1, pending.maxHp)
	State.survivalStart[player] = os.clock() - pending.survived

	local forceField = Instance.new("ForceField")
	forceField.Parent = character
	task.delay(1.5, function()
		if forceField.Parent then
			forceField:Destroy()
		end
	end)

	showMessage(player, string.format("RUN RESUMED - %s SURVIVED", formatDuration(pending.survived)), 3)
end

local function onCharacterAdded(player, character)
	applyCameraFor(player)
	clearBlind(player)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		applyPermanentStats(player, humanoid)
		humanoid.Died:Connect(function()
			-- Real death: drop any downed state / billboard first. (Falling to 0
			-- health while downed means the bleed-out timer ran out.)
			if State.clearDowned then
				State.clearDowned(player)
			end
			if State.finaleOnPlayerDied then
				State.finaleOnPlayerDied(player)
			end
			if State.survivalStart[player] then
				local endedStreak = os.clock() - State.survivalStart[player]
				State.bestSurvival[player] = math.max(State.bestSurvival[player] or 0, endedStreak)
				State.noteSurvival(player, endedStreak)
			end
			State.survivalStart[player] = nil
			-- Dying ends the run: the next run always starts with only the pistol.
			State.loadout[player] = { "pistol" }
			State.weapon[player] = "pistol"
			State.throwAmmo[player] = {}
			-- Dying also resets ammo: a fresh run starts with only the starter
			-- pistol rounds (and the starter-ammo grant for the new life).
			if State.resetAmmoForNewLife then
				State.resetAmmoForNewLife(player)
			end
			State.sprinting[player] = nil
			State.aiming[player] = nil
			State.lifeKills[player] = nil
			State.streakTier[player] = nil
			if State.lobbySpawn then
				player.RespawnLocation = State.lobbySpawn
			end
			if savePlayer then
				task.spawn(function()
					savePlayer(player)
				end)
			end
		end)
	end
	if State.flashlight[player] then
		attachFlashlight(player)
	end
	-- Every fresh life restores the once-per-life second wind and clears any
	-- leftover downed state / billboard.
	State.secondWind[player] = true
	player:SetAttribute("Downed", false)
	if State.clearDowned then
		State.clearDowned(player)
	end

	State.loadout[player] = State.loadout[player] or { "pistol" }
	if #State.loadout[player] == 0 then
		State.loadout[player] = { "pistol" }
	end
	if not State.weapon[player] or not loadoutHas(State.loadout[player], State.weapon[player]) then
		State.weapon[player] = bestCarried(State.loadout[player])
	end
	equipWeapon(player, State.weapon[player])
	if State.refreshPlayerTitle then
		State.refreshPlayerTitle(player)
	end
	-- Ammo defaults (the save restore in loadPlayer overwrites these if it
	-- arrives later; dying resets them through State.resetAmmoForNewLife).
	if State.startingAmmo and not State.ammo[player] then
		State.ammo[player] = State.startingAmmo()
	end
	if not State.ammoGranted[player] then
		local granted = { pistol = true }
		for _, carriedId in ipairs(State.loadout[player] or {}) do
			granted[carriedId] = true
		end
		State.ammoGranted[player] = granted
	end

	if State.lobbySpawn and player.RespawnLocation == State.lobbySpawn then
		State.survivalStart[player] = nil
		task.delay(0.5, function()
			showMessage(player, "YOU DIED - UPGRADE, SPIN OR PRESS PLAY", 4)
		end)
	elseif not State.survivalStart[player] then
		State.survivalStart[player] = os.clock()
	end

	State.applyResume(player)
end

local function setupPlayer(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = CONFIG.startingCoins
	coins.Parent = leaderstats

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = leaderstats

	local bestSurvival = Instance.new("StringValue")
	bestSurvival.Name = "Best Survival"
	bestSurvival.Value = "0:00"
	bestSurvival.Parent = leaderstats

	leaderstats.Parent = player
	State.bestSurvival[player] = 0
	State.level[player] = 1
	State.xp[player] = 0
	State.maxSlots[player] = 2 + (State.permSlots[player] or 0)
	State.hunger[player] = State.hunger[player] or 100
	State.thirst[player] = State.thirst[player] or 100
	State.wood[player] = State.wood[player] or 0
	State.fuelCans[player] = State.fuelCans[player] or 0
	if State.materialTable then
		State.materialTable(player, true)
	end
	if State.trapKitTable then
		State.trapKitTable(player, true)
	end
	if State.foodSlotTable then
		State.foodSlotTable(player, true)
	end
	State.modBag[player] = State.modBag[player] or {}
	State.weaponMods[player] = State.weaponMods[player] or {}
	State.notesFound[player] = State.notesFound[player] or {}
	State.throwAmmo[player] = State.throwAmmo[player] or {}

	if State.baseSpawn then
		player.RespawnLocation = State.baseSpawn
	end
	applyCameraFor(player)

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character)
	end

	makeHUD(player)
	if State.refreshCraftUi then
		State.refreshCraftUi(player)
	end
	showMessage(player, "LOOT THE TOWN - SURVIVE THE HORDE", 3)
end

----------------------------------------------------------------
-- SURVIVAL SPAWNING
----------------------------------------------------------------
local function maxSurvivalSeconds()
	local longest = 0
	for _, player in ipairs(Players:GetPlayers()) do
		local startedAt = State.survivalStart[player]
		if startedAt then
			longest = math.max(longest, os.clock() - startedAt)
		end
	end
	return longest
end

local function currentAmbientTarget()
	-- The finale can quiet the town (0 during the calm after a cure, a small
	-- cap while a synthesizer / beacon is being defended).
	if State.finaleAmbientCap then
		local cap = State.finaleAmbientCap()
		if cap ~= nil then
			return cap
		end
	end
	local steps = math.floor(maxSurvivalSeconds() / CONFIG.ambientGrowthInterval)
	local target = CONFIG.ambientStart + steps * CONFIG.ambientGrowthAmount
	if State.bloodMoon then
		target *= 2
	end
	return math.min(CONFIG.hordeSafetyLimit, target)
end

local function interiorTargetFor(building)
	if State.finaleSpawnBlocked and State.finaleSpawnBlocked() then
		return 0
	end
	local maxTarget = building.population or CONFIG.interiorPerBuilding
	local steps = math.floor(maxSurvivalSeconds() / CONFIG.interiorGrowthInterval)
	local target = math.min(maxTarget, CONFIG.interiorStart + steps)
	if State.bloodMoon then
		target = math.min(maxTarget * 2, target * 2)
	end
	return target
end

local function trimAmbientToTarget(target)
	local aliveAmbient = countZombies("ambient")
	if aliveAmbient <= target then
		return
	end

	local removeCount = math.min(aliveAmbient - target, CONFIG.ambientSpawnGroup * 2)
	for _ = 1, removeCount do
		local farthest = nil
		local farthestDistance = -1
		for _, zombie in ipairs(State.zombies) do
			if not zombie.dead and zombie.kind == "ambient" and not zombie.isBoss
				and not zombie.finaleRush and not zombie.finaleChaser then
				local distance = nearestPlayerDistance(zombie.model:GetPivot().Position)
				if distance > farthestDistance then
					farthest = zombie
					farthestDistance = distance
				end
			end
		end
		if not farthest then
			break
		end
		farthest.dead = true
		State.zombieByModel[farthest.model] = nil
		farthest.model:Destroy()
	end
end

local function startSurvival()
	announce("THE TOWN IS OVERRUN - LOOT AND SURVIVE")

	for _ = 1, 5 do
		spawnAmbientZombie()
	end

	-- Ambient horde grows with the longest current survival streak, and shrinks on a full wipe.
	task.spawn(function()
		while true do
			task.wait(CONFIG.ambientSpawnEvery)
			-- v67: if nobody has a 5+ minute run (everyone died or is in the
			-- lobby), clear leftover crows from the last long run so a fresh
			-- run never starts with crows already circling.
			if not State.crowSpawnUnlocked() then
				for index = #State.zombies, 1, -1 do
					local oldCrow = State.zombies[index]
					if oldCrow.crow and not oldCrow.dead and oldCrow.model then
						oldCrow.dead = true
						State.zombieByModel[oldCrow.model] = nil
						oldCrow.model:Destroy()
						table.remove(State.zombies, index)
					end
				end
			end
			local target = currentAmbientTarget()
			local alive = countZombies("ambient")
			local pendingAmbient = 0
			for _, entry in ipairs(State.pendingRespawns) do
				if entry.kind == "ambient" then
					pendingAmbient += 1
				end
			end

			if alive + pendingAmbient < target then
				local missing = target - alive - pendingAmbient
				local group = State.bloodMoon and CONFIG.ambientSpawnGroup * 2 or CONFIG.ambientSpawnGroup
				for _ = 1, math.min(group, missing) do
					spawnAmbientZombie()
				end
			elseif alive > target then
				trimAmbientToTarget(target)
			end
		end
	end)

	-- Building hordes grow with the survival streak and spawn once per visit.
	task.spawn(function()
		while true do
			task.wait(1)
			for _, building in ipairs(State.buildings) do
				local nearest = nearestPlayerToBuilding(building)
				local alive = 0
				for _, zombie in ipairs(State.zombies) do
					if not zombie.dead and zombie.building == building then
						alive += 1
					end
				end

				if nearest > CONFIG.interiorDespawnRange then
					if alive > 0 then
						for index = #State.zombies, 1, -1 do
							local zombie = State.zombies[index]
							if zombie.building == building and not zombie.dead then
								zombie.dead = true
								State.zombieByModel[zombie.model] = nil
								zombie.model:Destroy()
								table.remove(State.zombies, index)
							end
						end
					end
					State.hordePopulated[building] = false
				elseif nearest <= CONFIG.interiorActivateRange then
					local target = interiorTargetFor(building)
					local needFill = not State.hordePopulated[building]
						or (State.bloodMoon and alive < target and building.bloodFillDay ~= State.dayNumber)
					if needFill then
						local want = target - alive
						if want > 0 then
							local spawned = spawnInteriorBatch(building, want)
							if spawned > 0 then
								State.hordePopulated[building] = true
								if State.bloodMoon then
									building.bloodFillDay = State.dayNumber
								end
							end
						else
							State.hordePopulated[building] = true
						end
					end
				end
			end
		end
	end)

	-- Every kill queues one replacement 10 seconds later.
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			for index = #State.pendingRespawns, 1, -1 do
				local entry = State.pendingRespawns[index]
				if now >= entry.at then
					table.remove(State.pendingRespawns, index)
					if State.finaleSpawnBlocked and State.finaleSpawnBlocked() then
						continue
					end
					if entry.kind == "interior" and entry.building
						and nearestPlayerToBuilding(entry.building) <= CONFIG.interiorDespawnRange then
						spawnInteriorOne(entry.building)
					else
						spawnAmbientZombie()
					end
				end
			end
		end
	end)

	-- Boss milestones use the server-wide kill count.
	task.spawn(function()
		while true do
			task.wait(0.5)
			local milestone = BOSS_MILESTONES[State.nextBossMilestone]
			if milestone and State.totalKills >= milestone.kills then
				State.nextBossMilestone += 1
				spawnBoss(milestone.variant)
			end
			if State.totalKills >= State.nextMechKills and (not State.mech or State.mech.dead) then
				if spawnMechBoss() then
					State.nextMechKills += 1000
				end
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			local now = os.clock()
			for index = #State.poisonPools, 1, -1 do
				local pool = State.poisonPools[index]
				if now >= pool.expiresAt then
					pool.part:Destroy()
					table.remove(State.poisonPools, index)
				else
					for _, player in ipairs(Players:GetPlayers()) do
						local character = player.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")
						local root = character and character:FindFirstChild("HumanoidRootPart")
						if humanoid and humanoid.Health > 0 and root then
							local flat = Vector3.new(
								root.Position.X - pool.position.X,
								0,
								root.Position.Z - pool.position.Z
							)
							if flat.Magnitude < pool.radius and math.abs(root.Position.Y - pool.position.Y) < 5 then
								State.hurtPlayer(player, CONFIG.poisonDamage, pool.position)
							end
						end
					end
				end
			end
		end
	end)
end

----------------------------------------------------------------
-- SAVED PROGRESS
----------------------------------------------------------------
local DataStoreService = game:GetService("DataStoreService")
local playerStore = nil
local storeOk, storeResult = pcall(function()
	return DataStoreService:GetDataStore("ZombieTownSave_v1")
end)
if storeOk then
	playerStore = storeResult
else
	warn("DataStore unavailable: " .. tostring(storeResult))
end

----------------------------------------------------------------
-- TEAMS / CLANS
----------------------------------------------------------------
local TEAM_REQUEST_TIMEOUT = 30
local TEAM_LOOKUP_TOPIC = "TeamLookup_v1"
local TEAM_REPLY_TOPIC = "TeamLookupReply_v1"
local TEAM_PRESENCE_TOPIC = "TeamPresence_v1"

local teamStore = nil
local teamStoreOk, teamStoreResult = pcall(function()
	return DataStoreService:GetDataStore("ZombieTownTeams_v1")
end)
if teamStoreOk then
	teamStore = teamStoreResult
else
	warn("Team DataStore unavailable: " .. tostring(teamStoreResult))
end

local function fetchTeamRecord(code)
	if not teamStore or type(code) ~= "string" or code == "" then
		return nil, false
	end
	local ok, record = pcall(function()
		return teamStore:GetAsync("team_" .. code)
	end)
	if ok then
		if type(record) == "table" then
			return record, false
		end
		return nil, true
	end
	warn("Team load failed: " .. tostring(record))
	return nil, false
end

local function deleteTeamRecord(code)
	if not teamStore or type(code) ~= "string" or code == "" then
		return
	end
	pcall(function()
		teamStore:RemoveAsync("team_" .. code)
	end)
end

local function applyTeamRecord(player, record)
	if type(record) ~= "table" or type(record.code) ~= "string" then
		return false
	end
	if record.leaderId ~= player.UserId and record.memberId ~= player.UserId then
		return false
	end
	State.team[player] = {
		code = record.code,
		leaderId = record.leaderId,
		leaderName = record.leaderName,
		memberId = record.memberId,
		memberName = record.memberName,
		isLeader = record.leaderId == player.UserId,
	}
	return true
end

local function loadTeamFor(player, code)
	if type(code) ~= "string" or code == "" then
		return false, true
	end
	local record, missing = fetchTeamRecord(code)
	if record then
		local applied = applyTeamRecord(player, record)
		return applied, not applied
	end
	return false, missing
end

local messagingReady = false
local teamLookups = {}

local function clearTeamLookups(player)
	for requestId, entry in pairs(teamLookups) do
		if entry.player == player then
			teamLookups[requestId] = nil
		end
	end
end

local function teleportToLeader(player, placeId, jobId)
	if State.teamTeleporting[player] then
		return
	end
	if not player or not player.Parent or type(jobId) ~= "string" or jobId == "" then
		return
	end
	State.teamTeleporting[player] = true
	notify(player, "JOINING YOUR TEAM LEADER...")
	if savePlayer then
		savePlayer(player)
	end
	local ok, err = pcall(function()
		local options = Instance.new("TeleportOptions")
		options.ServerInstanceId = jobId
		TeleportService:TeleportAsync(placeId or game.PlaceId, { player }, options)
	end)
	if not ok then
		State.teamTeleporting[player] = nil
		notify(player, "COULD NOT JOIN LEADER - TRY AGAIN")
		warn("Team teleport failed for " .. player.Name .. ": " .. tostring(err))
		return
	end

	task.delay(30, function()
		if State.teamTeleporting[player] then
			State.teamTeleporting[player] = nil
		end
	end)
end

local function publishTeamPresence(leader)
	if not messagingReady then
		return
	end
	local team = State.team[leader]
	if not team or not team.isLeader then
		return
	end
	pcall(function()
		MessagingService:PublishAsync(TEAM_PRESENCE_TOPIC, {
			leaderId = leader.UserId,
			leaderName = leader.Name,
			jobId = game.JobId,
			placeId = game.PlaceId,
		})
	end)
end

local function requestLeaderServer(player, silent)
	local team = State.team[player]
	if not team or team.isLeader then
		return
	end
	if Players:GetPlayerByUserId(team.leaderId) then
		if not silent then
			notify(player, "YOUR LEADER IS IN THIS GAME")
		end
		return
	end
	if RunService:IsStudio() then
		if not silent then
			notify(player, "TEAM FOLLOW WORKS IN THE LIVE GAME, NOT STUDIO")
		end
		return
	end
	if not messagingReady then
		if not silent then
			notify(player, "TEAM FOLLOW IS UNAVAILABLE RIGHT NOW")
		end
		return
	end

	clearTeamLookups(player)
	local requestId = tostring(player.UserId)
		.. "_"
		.. tostring(os.time())
		.. "_"
		.. tostring(math.random(100000, 999999))
	teamLookups[requestId] = { player = player, silent = silent }
	local ok = pcall(function()
		MessagingService:PublishAsync(TEAM_LOOKUP_TOPIC, {
			requestId = requestId,
			leaderId = team.leaderId,
		})
	end)
	if not ok then
		teamLookups[requestId] = nil
		if not silent then
			notify(player, "TEAM FOLLOW IS UNAVAILABLE RIGHT NOW")
		end
		return
	end

	task.delay(6, function()
		local entry = teamLookups[requestId]
		if not entry then
			return
		end
		teamLookups[requestId] = nil
		if not entry.silent and entry.player.Parent and State.team[entry.player] then
			notify(entry.player, "LEADER IS NOT IN A GAME RIGHT NOW")
		end
	end)
end

local function onTeamLoaded(player)
	refreshTeamUi(player)
	local team = State.team[player]
	if not team then
		return
	end
	if team.isLeader then
		publishTeamPresence(player)
	else
		task.delay(2, function()
			if player.Parent and State.team[player] then
				requestLeaderServer(player, true)
			end
		end)
	end
end

local function startTeamMessaging()
	if RunService:IsStudio() then
		return
	end

	local function onLookup(message)
		local data = message and message.Data
		if type(data) ~= "table"
			or type(data.leaderId) ~= "number"
			or type(data.requestId) ~= "string" then
			return
		end
		local leader = Players:GetPlayerByUserId(data.leaderId)
		if not leader then
			return
		end
		local team = State.team[leader]
		if not team or not team.isLeader then
			return
		end
		pcall(function()
			MessagingService:PublishAsync(TEAM_REPLY_TOPIC, {
				requestId = data.requestId,
				leaderId = data.leaderId,
				jobId = game.JobId,
				placeId = game.PlaceId,
			})
		end)
	end

	local function onReply(message)
		local data = message and message.Data
		if type(data) ~= "table" or type(data.requestId) ~= "string" then
			return
		end
		local entry = teamLookups[data.requestId]
		if not entry then
			return
		end
		teamLookups[data.requestId] = nil
		local player = entry.player
		if not player or not player.Parent then
			return
		end
		local team = State.team[player]
		if not team or team.isLeader then
			return
		end
		if data.jobId == game.JobId then
			if not entry.silent then
				notify(player, "YOUR LEADER IS IN THIS GAME")
			end
			return
		end
		teleportToLeader(player, data.placeId or game.PlaceId, data.jobId)
	end

	local function onPresence(message)
		local data = message and message.Data
		if type(data) ~= "table" or type(data.leaderId) ~= "number" then
			return
		end
		if data.jobId == game.JobId then
			return
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local team = State.team[player]
			if team and not team.isLeader and team.leaderId == data.leaderId then
				teleportToLeader(player, data.placeId or game.PlaceId, data.jobId)
			end
		end
	end

	local okLookup = pcall(function()
		MessagingService:SubscribeAsync(TEAM_LOOKUP_TOPIC, onLookup)
	end)
	local okReply = pcall(function()
		MessagingService:SubscribeAsync(TEAM_REPLY_TOPIC, onReply)
	end)
	local okPresence = pcall(function()
		MessagingService:SubscribeAsync(TEAM_PRESENCE_TOPIC, onPresence)
	end)
	messagingReady = okLookup and okReply and okPresence
	if not messagingReady then
		warn("Team cross-server messaging unavailable")
	end
end

savePlayer = function(player)
	if not playerStore or not State.loaded[player] or State.saveDisabled[player] then
		return
	end

	local stats = getStats(player)
	if not stats then
		return
	end

	local skins = {}
	for skinId in pairs(State.ownedSkins[player] or {}) do
		table.insert(skins, skinId)
	end

	local loadout = {}
	for _, weaponId in ipairs(State.loadout[player] or { "pistol" }) do
		table.insert(loadout, weaponId)
	end

	local bossKills = {}
	for variant, count in pairs(State.bossKills[player] or {}) do
		bossKills[variant] = count
	end

	local modBag = {}
	for _, modId in ipairs(State.modBag[player] or {}) do
		if State.MOD_BY_ID[modId] then
			table.insert(modBag, modId)
		end
	end
	local weaponMods = {}
	for weaponId, set in pairs(State.weaponMods[player] or {}) do
		if WEAPON_BY_ID[weaponId] and type(set) == "table" then
			local clean = {}
			for slot, modId in pairs(set) do
				local def = type(modId) == "string" and State.MOD_BY_ID[modId] or nil
				if def and def.slot == slot then
					clean[slot] = modId
				end
			end
			if next(clean) then
				weaponMods[weaponId] = clean
			end
		end
	end

	local notesFound = {}
	for noteId in pairs(State.notesFound[player] or {}) do
		if State.NOTE_BY_ID[noteId] then
			table.insert(notesFound, noteId)
		end
	end

	local throwAmmo = {}
	for weaponId, count in pairs(State.throwAmmo[player] or {}) do
		local def = WEAPON_BY_ID[weaponId]
		if def and def.kind == "throw" and type(count) == "number" and count > 0 then
			throwAmmo[weaponId] = math.clamp(math.floor(count), 0, def.ammo or 1)
		end
	end

	local ammo = {}
	for ammoType, count in pairs(State.ammo[player] or {}) do
		local def = State.AMMO_TYPES and State.AMMO_TYPES[ammoType]
		if def and type(count) == "number" and count > 0 then
			ammo[ammoType] = math.clamp(math.floor(count), 0, def.cap)
		end
	end

	-- Crafting (v56): scrap metal / copper / silver counts + crafted trap kit.
	local materialsOut = {}
	for kind, count in pairs(State.materials[player] or {}) do
		if State.CRAFT_MATERIALS and State.CRAFT_MATERIALS[kind] and type(count) == "number" and count > 0 then
			materialsOut[kind] = math.clamp(math.floor(count), 0, CONFIG.maxMaterial)
		end
	end
	local trapsOut = {}
	for trapId, count in pairs(State.trapKit[player] or {}) do
		local def = State.TRAP_DEFS and State.TRAP_DEFS[trapId]
		if def and type(count) == "number" and count > 0 then
			trapsOut[trapId] = math.clamp(math.floor(count), 0, def.max)
		end
	end

	-- Save the live run only while the player is alive in town/bunker (not
	-- in the lobby): position, HP and how long the streak has lasted.
	local resume = nil
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and not playerInLobby(player) then
		local position = root.Position
		resume = {
			x = position.X,
			y = position.Y,
			z = position.Z,
			hp = humanoid.Health,
			maxHp = humanoid.MaxHealth,
			survived = State.survivalStart[player]
				and math.max(0, os.clock() - State.survivalStart[player])
				or 0,
		}
	end

	local dailyStatsOut = {}
	local dailyClaimedOut = {}
	local dailyDayOut = 0
	local weeklyStatsOut = {}
	local weeklyClaimedOut = {}
	local weeklyWeekOut = 0
	local lifetimeOut = {}
	local achievementsOut = {}
	if State.ensureChallenges then
		State.ensureChallenges(player)
	end
	dailyDayOut = State.dailyDay[player] or 0
	for stat, value in pairs(State.dailyStats[player] or {}) do
		if type(value) == "number" and value > 0 then
			dailyStatsOut[stat] = math.floor(value)
		end
	end
	for id in pairs(State.dailyClaimed[player] or {}) do
		table.insert(dailyClaimedOut, id)
	end
	weeklyWeekOut = State.weeklyWeek[player] or 0
	for stat, value in pairs(State.weeklyStats[player] or {}) do
		if type(value) == "number" and value > 0 then
			weeklyStatsOut[stat] = math.floor(value)
		end
	end
	for id in pairs(State.weeklyClaimed[player] or {}) do
		table.insert(weeklyClaimedOut, id)
	end
	for stat, value in pairs(State.lifetimeStats[player] or {}) do
		if type(value) == "number" and value > 0 then
			lifetimeOut[stat] = math.floor(value)
		end
	end
	for id in pairs(State.achievements[player] or {}) do
		if State.ACHIEVEMENT_BY_ID and State.ACHIEVEMENT_BY_ID[id] then
			table.insert(achievementsOut, id)
		end
	end
	local indexKillsOut = {}
	for variant, count in pairs(State.indexKills[player] or {}) do
		if State.INDEX_VARIANT_SET and State.INDEX_VARIANT_SET[variant]
			and type(count) == "number" and count > 0 then
			indexKillsOut[variant] = math.floor(count)
		end
	end

	-- v58: the 2-slot food & water pouch (saved as two ids or "").
	local foodSlotsOut = { "", "" }
	for index = 1, 2 do
		local kind = State.foodSlots[player] and State.foodSlots[player][index]
		if type(kind) == "string" and State.FOOD_SLOT_ITEMS and State.FOOD_SLOT_ITEMS[kind] then
			foodSlotsOut[index] = kind
		end
	end

	local data = {
		coins = stats.Coins.Value,
		bestSurvival = State.bestSurvival[player] or 0,
		ownedSkins = skins,
		skin = State.skin[player],
		flashlight = State.flashlight[player] == true,
		permSpeed = State.permSpeed[player] or 0,
		permHealth = State.permHealth[player] or 0,
		permSlots = State.permSlots[player] or 0,
		permDamage = State.permDamage[player] or 0,
		level = State.level[player] or 1,
		xp = math.floor(State.xp[player] or 0),
		dailyDay = State.dailyDay[player] or 0,
		dailyStreak = State.dailyStreak[player] or 0,
		hunger = math.floor(State.hunger[player] or 100),
		thirst = math.floor(State.thirst[player] or 100),
		wood = math.floor(State.wood[player] or 0),
		fuelCans = math.floor(State.fuelCans[player] or 0),
		modBag = modBag,
		weaponMods = weaponMods,
		notesFound = notesFound,
		throwAmmo = throwAmmo,
		ammo = ammo,
		materials = materialsOut,
		traps = trapsOut,
		foodSlots = foodSlotsOut,
		crafted = State.craftCount[player] or 0,
		roadkills = State.roadkillCount[player] or 0,
		challengeDaily = { day = dailyDayOut, stats = dailyStatsOut, claimed = dailyClaimedOut },
		challengeWeekly = { week = weeklyWeekOut, stats = weeklyStatsOut, claimed = weeklyClaimedOut },
		lifetimeStats = lifetimeOut,
		indexKills = indexKillsOut,
		achievements = achievementsOut,
		title = State.selectedTitle[player] or "",
		loadout = loadout,
		weapon = State.weapon[player] or "pistol",
		bossKills = bossKills,
		cures = State.cures[player] or 0,
		resume = resume,
		teamCode = State.teamCode[player] or nil,
	}

	local ok, err = pcall(function()
		playerStore:SetAsync("player_" .. player.UserId, data)
	end)
	if not ok then
		warn("Save failed for " .. player.Name .. ": " .. tostring(err))
	end
end

local function loadPlayer(player)
	if State.loaded[player] or State.loading[player] then
		return
	end
	State.loading[player] = true

	local stats = player:WaitForChild("leaderstats", 10)
	if not playerStore then
		State.loading[player] = nil
		State.loaded[player] = true
		return
	end

	local ok, data = pcall(function()
		return playerStore:GetAsync("player_" .. player.UserId)
	end)

	if not player.Parent then
		State.loading[player] = nil
		return
	end

	if ok and type(data) == "table" then
		if stats and stats:FindFirstChild("Coins") and type(data.coins) == "number" then
			stats.Coins.Value = data.coins
		end

		if type(data.bestSurvival) == "number" then
			State.bestSurvival[player] = math.max(State.bestSurvival[player] or 0, data.bestSurvival)
			local survivalStat = stats and stats:FindFirstChild("Best Survival")
			if survivalStat then
				survivalStat.Value = formatDuration(State.bestSurvival[player])
			end
		end

		if type(data.ownedSkins) == "table" then
			State.ownedSkins[player] = State.ownedSkins[player] or {}
			for _, skinId in ipairs(data.ownedSkins) do
				if SKIN_BY_ID[skinId] then
					State.ownedSkins[player][skinId] = true
				end
			end
		end

		if type(data.skin) == "string" and State.ownedSkins[player] and State.ownedSkins[player][data.skin] then
			State.skin[player] = data.skin
		end

		if data.flashlight == true then
			State.flashlight[player] = true
		end

		if type(data.permSpeed) == "number" then
			State.permSpeed[player] = math.clamp(math.floor(data.permSpeed), 0, MAX_PERM_SPEED)
		end
		if type(data.permHealth) == "number" then
			State.permHealth[player] = math.clamp(math.floor(data.permHealth), 0, MAX_PERM_HEALTH)
		end
		if type(data.permSlots) == "number" then
			State.permSlots[player] = math.clamp(math.floor(data.permSlots), 0, MAX_PERM_SLOTS)
		end
		if type(data.permDamage) == "number" then
			State.permDamage[player] = math.clamp(math.floor(data.permDamage), 0, CONFIG.maxPermDamage)
		end
		State.maxSlots[player] = 2 + (State.permSlots[player] or 0)

		if type(data.level) == "number" then
			State.level[player] = math.clamp(math.floor(data.level), 1, 100000)
		end
		if type(data.xp) == "number" then
			State.xp[player] = math.clamp(math.floor(data.xp), 0, 1000000000)
		end
		if type(data.dailyDay) == "number" then
			State.dailyDay[player] = math.clamp(math.floor(data.dailyDay), 0, 100000000)
		end
		if type(data.dailyStreak) == "number" then
			State.dailyStreak[player] = math.clamp(math.floor(data.dailyStreak), 0, 100000)
		end
		if type(data.hunger) == "number" then
			State.hunger[player] = math.clamp(data.hunger, 0, 100)
		end
		if type(data.thirst) == "number" then
			State.thirst[player] = math.clamp(data.thirst, 0, 100)
		end
		if type(data.wood) == "number" then
			State.wood[player] = math.clamp(math.floor(data.wood), 0, CONFIG.maxWood)
		end
		if type(data.fuelCans) == "number" then
			State.fuelCans[player] = math.clamp(math.floor(data.fuelCans), 0, CONFIG.maxFuelCans)
		end
		if type(data.materials) == "table" then
			local mats = State.materialTable and State.materialTable(player, true)
			if mats then
				for kind, count in pairs(data.materials) do
					if type(kind) == "string" and State.CRAFT_MATERIALS and State.CRAFT_MATERIALS[kind]
						and type(count) == "number" then
						mats[kind] = math.clamp(math.floor(count), 0, CONFIG.maxMaterial)
					end
				end
			end
		end
		if type(data.traps) == "table" then
			local kit = State.trapKitTable and State.trapKitTable(player, true)
			if kit then
				for trapId, count in pairs(data.traps) do
					local def = type(trapId) == "string" and State.TRAP_DEFS and State.TRAP_DEFS[trapId] or nil
					if def and type(count) == "number" then
						kit[trapId] = math.clamp(math.floor(count), 0, def.max)
					end
				end
			end
		end
		if type(data.foodSlots) == "table" and State.foodSlotTable then
			local slots = State.foodSlotTable(player, true)
			for index = 1, 2 do
				local kind = data.foodSlots[index]
				if type(kind) == "string" and State.FOOD_SLOT_ITEMS and State.FOOD_SLOT_ITEMS[kind] then
					slots[index] = kind
				else
					slots[index] = false
				end
			end
		end
		if type(data.crafted) == "number" then
			State.craftCount[player] = math.clamp(math.floor(data.crafted), 0, 1000000000)
		end
		if type(data.roadkills) == "number" then
			State.roadkillCount[player] = math.clamp(math.floor(data.roadkills), 0, 1000000000)
		end
		if type(data.modBag) == "table" then
			local restoredBag = {}
			for _, modId in ipairs(data.modBag) do
				if type(modId) == "string" and State.MOD_BY_ID[modId] and #restoredBag < CONFIG.maxModBag then
					table.insert(restoredBag, modId)
				end
			end
			State.modBag[player] = restoredBag
		end
		if type(data.weaponMods) == "table" then
			local restoredSets = {}
			for weaponId, set in pairs(data.weaponMods) do
				if type(weaponId) == "string" and WEAPON_BY_ID[weaponId] and type(set) == "table" then
					local clean = {}
					for slot, modId in pairs(set) do
						local def = type(modId) == "string" and State.MOD_BY_ID[modId] or nil
						if def and def.slot == slot then
							clean[slot] = modId
						end
					end
					if next(clean) then
						restoredSets[weaponId] = clean
					end
				end
			end
			State.weaponMods[player] = restoredSets
		end
		if type(data.notesFound) == "table" then
			local restoredNotes = {}
			for _, noteId in ipairs(data.notesFound) do
				if type(noteId) == "string" and State.NOTE_BY_ID[noteId] then
					restoredNotes[noteId] = true
				end
			end
			State.notesFound[player] = restoredNotes
		end
		-- Challenges + achievements + titles (validated against the current defs).
		if type(data.lifetimeStats) == "table" then
			local restoredLife = {}
			for stat, value in pairs(data.lifetimeStats) do
				if type(stat) == "string" and type(value) == "number" and value > 0 then
					restoredLife[stat] = math.clamp(math.floor(value), 0, 1000000000)
				end
			end
			State.lifetimeStats[player] = restoredLife
		end
		if type(data.achievements) == "table" then
			local restoredAch = {}
			for _, id in ipairs(data.achievements) do
				if type(id) == "string" and State.ACHIEVEMENT_BY_ID and State.ACHIEVEMENT_BY_ID[id] then
					restoredAch[id] = true
				end
			end
			State.achievements[player] = restoredAch
		end
		if type(data.indexKills) == "table" then
			local restoredIndex = {}
			for variant, count in pairs(data.indexKills) do
				if type(variant) == "string" and State.INDEX_VARIANT_SET and State.INDEX_VARIANT_SET[variant]
					and type(count) == "number" and count > 0 then
					restoredIndex[variant] = math.clamp(math.floor(count), 0, 1000000000)
				end
			end
			State.indexKills[player] = restoredIndex
		end
		if type(data.challengeDaily) == "table" then
			local daily = data.challengeDaily
			if type(daily.day) == "number" then
				State.dailyDay[player] = math.clamp(math.floor(daily.day), 0, 100000000)
			end
			local restoredStats = {}
			if type(daily.stats) == "table" then
				for stat, value in pairs(daily.stats) do
					if type(stat) == "string" and type(value) == "number" and value > 0 then
						restoredStats[stat] = math.clamp(math.floor(value), 0, 1000000000)
					end
				end
			end
			State.dailyStats[player] = restoredStats
			local restoredClaimed = {}
			if type(daily.claimed) == "table" then
				for _, id in ipairs(daily.claimed) do
					if type(id) == "string" then
						restoredClaimed[id] = true
					end
				end
			end
			State.dailyClaimed[player] = restoredClaimed
			State.dailyNotified[player] = {}
		end
		if type(data.challengeWeekly) == "table" then
			local weekly = data.challengeWeekly
			if type(weekly.week) == "number" then
				State.weeklyWeek[player] = math.clamp(math.floor(weekly.week), 0, 100000000)
			end
			local restoredStats = {}
			if type(weekly.stats) == "table" then
				for stat, value in pairs(weekly.stats) do
					if type(stat) == "string" and type(value) == "number" and value > 0 then
						restoredStats[stat] = math.clamp(math.floor(value), 0, 1000000000)
					end
				end
			end
			State.weeklyStats[player] = restoredStats
			local restoredClaimed = {}
			if type(weekly.claimed) == "table" then
				for _, id in ipairs(weekly.claimed) do
					if type(id) == "string" then
						restoredClaimed[id] = true
					end
				end
			end
			State.weeklyClaimed[player] = restoredClaimed
			State.weeklyNotified[player] = {}
		end
		if type(data.title) == "string" and data.title ~= "" then
			local titleDef = State.ACHIEVEMENT_BY_ID and State.ACHIEVEMENT_BY_ID[data.title]
			if titleDef and titleDef.title and State.achievements[player] and State.achievements[player][data.title] then
				State.selectedTitle[player] = data.title
			end
		end

		if type(data.bossKills) == "table" then
			local restoredKills = {}
			for variant, count in pairs(data.bossKills) do
				if type(variant) == "string" and BOSS_INFO[variant]
					and type(count) == "number" and count > 0 then
					restoredKills[variant] = math.clamp(math.floor(count), 0, 1000000)
				end
			end
			State.bossKills[player] = restoredKills
		end

		if type(data.cures) == "number" then
			State.cures[player] = math.clamp(math.floor(data.cures), 0, 1000000)
		end

		if type(data.throwAmmo) == "table" then
			local restoredAmmo = {}
			for weaponId, count in pairs(data.throwAmmo) do
				local def = type(weaponId) == "string" and WEAPON_BY_ID[weaponId] or nil
				if def and def.kind == "throw" and type(count) == "number" then
					restoredAmmo[weaponId] = math.clamp(math.floor(count), 0, def.ammo or 1)
				end
			end
			State.throwAmmo[player] = restoredAmmo
		end
		if type(data.loadout) == "table" then
			local restored = {}
			local seen = {}
			for _, weaponId in ipairs(data.loadout) do
				if type(weaponId) == "string" and WEAPON_BY_ID[weaponId] and not seen[weaponId] then
					seen[weaponId] = true
					table.insert(restored, weaponId)
				end
			end
			if #restored == 0 then
				restored = { "pistol" }
			end
			local slotLimit = State.maxSlots[player] or 2
			while #restored > slotLimit do
				local worstIndex = 1
				local worstRank = weaponRank(restored[1])
				for index = 2, #restored do
					local rank = weaponRank(restored[index])
					if rank < worstRank then
						worstIndex = index
						worstRank = rank
					end
				end
				table.remove(restored, worstIndex)
			end
			State.loadout[player] = restored
			for _, weaponId in ipairs(restored) do
				local def = WEAPON_BY_ID[weaponId]
				if def and def.kind == "throw" then
					State.throwAmmo[player] = State.throwAmmo[player] or {}
					local have = State.throwAmmo[player][weaponId]
					if type(have) ~= "number" or have < 1 then
						State.throwAmmo[player][weaponId] = def.ammo or 1
					else
						State.throwAmmo[player][weaponId] = math.clamp(math.floor(have), 1, def.ammo or 1)
					end
				end
			end
			if type(data.weapon) == "string" and loadoutHas(restored, data.weapon) then
				State.weapon[player] = data.weapon
			else
				State.weapon[player] = bestCarried(restored)
			end
		end

		if State.AMMO_TYPES then
			local restoredPool = {}
			if type(data.ammo) == "table" then
				for ammoType, count in pairs(data.ammo) do
					local def = type(ammoType) == "string" and State.AMMO_TYPES[ammoType] or nil
					if def and type(count) == "number" then
						restoredPool[ammoType] = math.clamp(math.floor(count), 0, def.cap)
					end
				end
			else
				restoredPool = State.startingAmmo()
			end
			State.ammo[player] = restoredPool
			-- Carried guns count as already granted, so rejoining never re-grants
			-- starter ammo for weapons you already own.
			local granted = { pistol = true }
			for _, carriedId in ipairs(State.loadout[player] or {}) do
				granted[carriedId] = true
			end
			State.ammoGranted[player] = granted
		end

		if type(data.resume) == "table" then
			local saved = data.resume
			if type(saved.x) == "number" and type(saved.y) == "number" and type(saved.z) == "number"
				and type(saved.hp) == "number" and type(saved.maxHp) == "number"
				and saved.x >= MAP.minX - 10 and saved.x <= MAP.maxX + 10
				and saved.z >= MAP.minZ - 10 and saved.z <= MAP.maxZ + 10
				and saved.y >= -80 and saved.y <= 140
				and saved.hp > 0 and saved.maxHp >= 100 then
				local maxHp = math.clamp(saved.maxHp, 100, 100000)
				local survived = type(saved.survived) == "number"
					and math.clamp(saved.survived, 0, 1000000)
					or 0
				State.resume[player] = {
					position = Vector3.new(saved.x, saved.y, saved.z),
					hp = math.clamp(saved.hp, 1, maxHp),
					maxHp = maxHp,
					survived = survived,
				}
			end
		end

		if player.Character then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				applyPermanentStats(player, humanoid)
			end
		end

		if player.Character then
			if State.flashlight[player] then
				attachFlashlight(player)
			end
			if State.weapon[player] then
				equipWeapon(player, State.weapon[player])
			end
			if State.refreshPlayerTitle then
				State.refreshPlayerTitle(player)
			end
		end
		State.applyResume(player)

		if type(data.teamCode) == "string" then
			State.teamCode[player] = data.teamCode
			local applied, missing = loadTeamFor(player, data.teamCode)
			if missing then
				State.teamCode[player] = nil
			end
			if not applied and not missing then
				-- Keep the code so a temporary DataStore error cannot destroy the team.
				State.teamCode[player] = data.teamCode
			end
		end
	elseif not ok then
		warn("Load failed for " .. player.Name .. ": " .. tostring(data))
		State.loading[player] = nil
		State.loaded[player] = true
		State.saveDisabled[player] = true
		onTeamLoaded(player)
		return
	end

	State.loading[player] = nil
	State.loaded[player] = true
	if State.refreshCraftUi then
		State.refreshCraftUi(player)
	end
	State.claimDaily(player)
	onTeamLoaded(player)
end

local function formTeam(leader, member)
	if not leader.Parent or not member.Parent then
		return
	end
	if State.team[leader] or State.team[member] then
		notify(leader, "ONE OF YOU IS ALREADY IN A TEAM")
		return
	end

	local code = tostring(leader.UserId)
		.. "_"
		.. tostring(os.time())
		.. "_"
		.. tostring(math.random(1000, 9999))
	local record = {
		code = code,
		leaderId = leader.UserId,
		leaderName = leader.Name,
		memberId = member.UserId,
		memberName = member.Name,
		createdAt = os.time(),
	}
	local saved = false
	if teamStore then
		local ok, err = pcall(function()
			teamStore:SetAsync("team_" .. code, record)
		end)
		saved = ok
		if not ok then
			warn("Team save failed (session-only team): " .. tostring(err))
		end
	end

	State.team[leader] = {
		code = code,
		isLeader = true,
		leaderId = leader.UserId,
		leaderName = leader.Name,
		memberId = member.UserId,
		memberName = member.Name,
	}
	State.team[member] = {
		code = code,
		isLeader = false,
		leaderId = leader.UserId,
		leaderName = leader.Name,
		memberId = member.UserId,
		memberName = member.Name,
	}
	State.teamIncoming[member] = nil
	State.teamOutgoing[leader] = nil
	State.teamCode[leader] = saved and code or nil
	State.teamCode[member] = saved and code or nil
	savePlayer(leader)
	savePlayer(member)
	refreshTeamUi(leader)
	refreshTeamUi(member)
	notify(leader, member.Name .. " JOINED YOUR TEAM")
	notify(member, "YOU JOINED " .. leader.Name .. "'S TEAM")
	announce(leader.Name .. " AND " .. member.Name .. " FORMED A TEAM")
	publishTeamPresence(leader)
end

local function sendTeamRequest(player, rawName)
	if not State.loaded[player] then
		notify(player, "LOADING YOUR SAVE - TRY AGAIN")
		return
	end
	if State.team[player] then
		notify(player, "LEAVE YOUR TEAM FIRST")
		return
	end
	if State.teamOutgoing[player] then
		notify(player, "A TEAM REQUEST IS ALREADY SENT")
		return
	end
	if State.teamIncoming[player] then
		notify(player, "ACCEPT OR DECLINE THE REQUEST FIRST")
		return
	end

	local name = tostring(rawName or "")
	name = name:match("^%s*(.-)%s*$") or name
	if name == "" then
		notify(player, "PICK A PLAYER TO INVITE")
		return
	end
	if string.lower(player.Name) == string.lower(name)
		or string.lower(player.DisplayName) == string.lower(name) then
		notify(player, "YOU CAN'T INVITE YOURSELF")
		return
	end

	local target = nil
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player
			and (string.lower(other.Name) == string.lower(name)
				or string.lower(other.DisplayName) == string.lower(name)) then
			target = other
			break
		end
	end
	if not target then
		notify(player, "PLAYER NOT IN THIS SERVER")
		return
	end
	if not State.loaded[target] then
		notify(player, target.Name .. " IS STILL LOADING - TRY AGAIN")
		return
	end
	if State.team[target] then
		notify(player, target.Name .. " IS ALREADY IN A TEAM")
		return
	end
	if State.teamIncoming[target] or State.teamOutgoing[target] then
		notify(player, target.Name .. " IS BUSY WITH ANOTHER REQUEST")
		return
	end

	State.teamIncoming[target] = { from = player, at = os.clock() }
	State.teamOutgoing[player] = { to = target, at = os.clock() }
	refreshTeamUi(target)
	refreshTeamUi(player)
	notify(player, "TEAM REQUEST SENT TO " .. target.Name)
	notify(target, player.Name .. " WANTS TO TEAM - ACCEPT OR DECLINE")

	task.delay(TEAM_REQUEST_TIMEOUT, function()
		local incoming = State.teamIncoming[target]
		local outgoing = State.teamOutgoing[player]
		if not incoming or incoming.from ~= player then
			return
		end
		if not outgoing or outgoing.to ~= target then
			return
		end
		State.teamIncoming[target] = nil
		State.teamOutgoing[player] = nil
		if target.Parent then
			refreshTeamUi(target)
			notify(target, "TEAM REQUEST EXPIRED")
		end
		if player.Parent then
			refreshTeamUi(player)
			notify(player, "TEAM REQUEST EXPIRED")
		end
	end)
end

local function acceptTeamRequest(player)
	if not State.loaded[player] then
		notify(player, "LOADING YOUR SAVE - TRY AGAIN")
		return
	end
	local incoming = State.teamIncoming[player]
	if not incoming then
		notify(player, "NO TEAM REQUEST TO ACCEPT")
		return
	end
	local leader = incoming.from
	State.teamIncoming[player] = nil
	if not leader or not leader.Parent then
		notify(player, "THE REQUESTER LEFT THE GAME")
		refreshTeamUi(player)
		return
	end
	if State.team[player] or State.team[leader] then
		State.teamOutgoing[leader] = nil
		refreshTeamUi(player)
		refreshTeamUi(leader)
		notify(player, "ONE OF YOU IS ALREADY IN A TEAM")
		return
	end
	State.teamOutgoing[leader] = nil
	formTeam(leader, player)
end

local function declineTeamRequest(player)
	local incoming = State.teamIncoming[player]
	if not incoming then
		return
	end
	local leader = incoming.from
	State.teamIncoming[player] = nil
	if leader and State.teamOutgoing[leader] and State.teamOutgoing[leader].to == player then
		State.teamOutgoing[leader] = nil
	end
	refreshTeamUi(player)
	if leader and leader.Parent then
		refreshTeamUi(leader)
		notify(leader, player.Name .. " DECLINED THE TEAM REQUEST")
	end
end

local function leaveTeam(player)
	local team = State.team[player]
	if not team then
		notify(player, "YOU ARE NOT IN A TEAM")
		return
	end

	local otherId = team.isLeader and team.memberId or team.leaderId
	local other = Players:GetPlayerByUserId(otherId)

	State.team[player] = nil
	State.teamCode[player] = nil
	State.teamIncoming[player] = nil
	State.teamOutgoing[player] = nil
	State.teamTeleporting[player] = nil
	clearTeamLookups(player)
	deleteTeamRecord(team.code)
	savePlayer(player)
	refreshTeamUi(player)
	notify(player, "YOU LEFT THE TEAM")

	if other and other.Parent then
		State.team[other] = nil
		State.teamCode[other] = nil
		State.teamIncoming[other] = nil
		State.teamOutgoing[other] = nil
		State.teamTeleporting[other] = nil
		clearTeamLookups(other)
		savePlayer(other)
		refreshTeamUi(other)
		notify(other, player.Name .. " LEFT THE TEAM")
	end

	announce(player.Name .. " LEFT THEIR TEAM")
end

-- Retry the leader lookup while both players are online but on different servers.
task.spawn(function()
	while true do
		task.wait(45)
		for _, player in ipairs(Players:GetPlayers()) do
			local team = State.team[player]
			if team and not team.isLeader and not State.teamTeleporting[player] then
				if not Players:GetPlayerByUserId(team.leaderId) then
					requestLeaderServer(player, true)
				end
			end
		end
	end
end)

TeleportService.TeleportInitFailed:Connect(function(player, result, errorMessage)
	State.teamTeleporting[player] = nil
	if player and player.Parent then
		notify(player, "COULD NOT JOIN LEADER - TRY AGAIN")
	end
	warn("Team teleport failed for "
		.. (player and player.Name or "?")
		.. ": "
		.. tostring(result)
		.. " "
		.. tostring(errorMessage))
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayer(player)
	end
	task.wait(2)
end)

task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			savePlayer(player)
		end
	end
end)

----------------------------------------------------------------
-- DAY / NIGHT CYCLE
----------------------------------------------------------------
local DAY_LENGTH = 300
local NIGHT_LENGTH = 360

local DAY_LIGHTING = {
	ClockTime = 13,
	Brightness = 1.6,
	Ambient = Color3.fromRGB(100, 102, 104),
	OutdoorAmbient = Color3.fromRGB(124, 126, 128),
	FogColor = Color3.fromRGB(150, 152, 150),
	FogStart = 110,
	FogEnd = 760,
}

local NIGHT_LIGHTING = {
	ClockTime = 0,
	Brightness = 0.15,
	Ambient = Color3.fromRGB(8, 10, 16),
	OutdoorAmbient = Color3.fromRGB(16, 20, 30),
	FogColor = Color3.fromRGB(4, 6, 10),
	FogStart = 25,
	FogEnd = 130,
}

local BLOOD_NIGHT_LIGHTING = {
	ClockTime = 0,
	Brightness = 0.3,
	Ambient = Color3.fromRGB(32, 8, 10),
	OutdoorAmbient = Color3.fromRGB(58, 14, 16),
	FogColor = Color3.fromRGB(28, 5, 7),
	FogStart = 20,
	FogEnd = 150,
}

local MECH_FOG_BY_PHASE = {
	day = { FogStart = 8, FogEnd = 118, FogColor = Color3.fromRGB(136, 140, 140) },
	night = { FogStart = 8, FogEnd = 105, FogColor = Color3.fromRGB(20, 24, 34) },
	blood = { FogStart = 8, FogEnd = 110, FogColor = Color3.fromRGB(54, 14, 16) },
}

----------------------------------------------------------------
-- DYNAMIC WEATHER (clear / overcast fog / rain / thunderstorm / ash fall)
----------------------------------------------------------------
-- Weather is layered on top of the day/night/Blood Moon/Mech lighting tables.
-- The server owns the state and lighting; clients read the workspace
-- "Weather" attribute for the local effects (rain streaks, mist, ash, embers,
-- flash + thunder) and "LightningSeq" for lightning strikes.
State.WEATHER_DEFS = {
	clear = { label = "CLEAR" },
	overcast = {
		label = "OVERCAST FOG",
		fogDay = { 40, 330, Color3.fromRGB(126, 130, 136) },
		fogNight = { 18, 96, Color3.fromRGB(10, 12, 18) },
		fogBlood = { 18, 100, Color3.fromRGB(40, 9, 11) },
		brightnessMul = 0.82, ambientMul = 0.86, outdoorMul = 0.86,
		density = 0.50, haze = 2.8, glare = 0.06,
		atmoDay = Color3.fromRGB(136, 140, 146), atmoNight = Color3.fromRGB(44, 50, 64), atmoBlood = Color3.fromRGB(110, 36, 36),
		decayDay = Color3.fromRGB(64, 66, 70), decayNight = Color3.fromRGB(22, 26, 36), decayBlood = Color3.fromRGB(56, 16, 18),
		cloudDay = Color3.fromRGB(82, 86, 94), cloudNight = Color3.fromRGB(10, 12, 18), cloudBlood = Color3.fromRGB(58, 16, 18),
		cloudDensity = 1.0,
		tintDay = Color3.fromRGB(226, 228, 232), tintNight = Color3.fromRGB(238, 242, 250), tintBlood = Color3.fromRGB(255, 118, 108),
		satDay = -0.30, satNight = -0.08, satBlood = 0.12, contrastAdd = 0.02,
	},
	rain = {
		label = "RAIN",
		fogDay = { 24, 240, Color3.fromRGB(96, 104, 116) },
		fogNight = { 12, 82, Color3.fromRGB(9, 12, 18) },
		fogBlood = { 12, 86, Color3.fromRGB(34, 9, 11) },
		brightnessMul = 0.68, ambientMul = 0.74, outdoorMul = 0.72,
		density = 0.56, haze = 3.3, glare = 0.08,
		atmoDay = Color3.fromRGB(110, 118, 130), atmoNight = Color3.fromRGB(36, 44, 60), atmoBlood = Color3.fromRGB(100, 30, 32),
		decayDay = Color3.fromRGB(52, 56, 62), decayNight = Color3.fromRGB(18, 22, 32), decayBlood = Color3.fromRGB(48, 14, 16),
		cloudDay = Color3.fromRGB(56, 62, 74), cloudNight = Color3.fromRGB(8, 10, 16), cloudBlood = Color3.fromRGB(50, 14, 16),
		cloudDensity = 1.0,
		tintDay = Color3.fromRGB(208, 216, 228), tintNight = Color3.fromRGB(214, 224, 240), tintBlood = Color3.fromRGB(250, 110, 102),
		satDay = -0.36, satNight = -0.14, satBlood = 0.06, contrastAdd = 0.04,
	},
	thunderstorm = {
		label = "THUNDERSTORM",
		fogDay = { 14, 170, Color3.fromRGB(74, 82, 96) },
		fogNight = { 10, 62, Color3.fromRGB(7, 9, 15) },
		fogBlood = { 10, 66, Color3.fromRGB(26, 6, 8) },
		brightnessMul = 0.50, ambientMul = 0.60, outdoorMul = 0.55,
		density = 0.62, haze = 3.8, glare = 0.10,
		atmoDay = Color3.fromRGB(84, 92, 108), atmoNight = Color3.fromRGB(28, 34, 50), atmoBlood = Color3.fromRGB(88, 26, 28),
		decayDay = Color3.fromRGB(40, 44, 52), decayNight = Color3.fromRGB(14, 18, 28), decayBlood = Color3.fromRGB(40, 12, 14),
		cloudDay = Color3.fromRGB(38, 42, 54), cloudNight = Color3.fromRGB(6, 7, 12), cloudBlood = Color3.fromRGB(42, 12, 14),
		cloudDensity = 1.0,
		tintDay = Color3.fromRGB(190, 200, 216), tintNight = Color3.fromRGB(198, 210, 232), tintBlood = Color3.fromRGB(244, 100, 94),
		satDay = -0.44, satNight = -0.20, satBlood = 0.02, contrastAdd = 0.06,
	},
	ashfall = {
		label = "ASH FALL",
		fogDay = { 16, 190, Color3.fromRGB(126, 110, 96) },
		fogNight = { 10, 68, Color3.fromRGB(30, 22, 18) },
		fogBlood = { 10, 72, Color3.fromRGB(52, 16, 12) },
		brightnessMul = 0.60, ambientMul = 0.72, outdoorMul = 0.68,
		density = 0.60, haze = 3.6, glare = 0.07,
		atmoDay = Color3.fromRGB(142, 118, 98), atmoNight = Color3.fromRGB(62, 44, 36), atmoBlood = Color3.fromRGB(120, 40, 28),
		decayDay = Color3.fromRGB(78, 62, 50), decayNight = Color3.fromRGB(30, 20, 16), decayBlood = Color3.fromRGB(60, 18, 12),
		cloudDay = Color3.fromRGB(92, 78, 68), cloudNight = Color3.fromRGB(18, 14, 14), cloudBlood = Color3.fromRGB(62, 18, 14),
		cloudDensity = 1.0,
		tintDay = Color3.fromRGB(244, 228, 208), tintNight = Color3.fromRGB(232, 220, 208), tintBlood = Color3.fromRGB(255, 114, 96),
		satDay = -0.28, satNight = -0.06, satBlood = 0.10, contrastAdd = 0.03,
	},
}
State.WEATHER_ORDER = { "overcast", "rain", "thunderstorm", "ashfall" }
State.WEATHER_WEIGHTS = { overcast = 0.30, rain = 0.36, thunderstorm = 0.18, ashfall = 0.16 }

-- Weather that matters: every non-clear weather also changes gameplay for as
-- long as it lasts. Fog / rain / storms shorten how far ordinary outdoor
-- zombies (and infected dogs) notice you; rain and thunderstorms make Molotov
-- fire pools burn out sooner; a landed thunderstorm lightning strike gives a
-- 10-second STORM CHARGE (+35% damage for ENERGY weapons: Tesla, Railgun,
-- Plasma, Frost Cannon) that refreshes on every strike; ash fall hides the
-- compass landmarks on the client. Bosses, bunker zombies and indoor zombies
-- keep their normal sight range; clear weather changes nothing.
State.WEATHER_EFFECTS = {
	clear = { sightMul = 1.0, fireLifeMul = 1.0 },
	overcast = { sightMul = 0.65, fireLifeMul = 1.0 },
	rain = { sightMul = 0.80, fireLifeMul = 0.65 },
	thunderstorm = { sightMul = 0.75, fireLifeMul = 0.65 },
	ashfall = { sightMul = 1.0, fireLifeMul = 1.0 },
}
State.STORM_CHARGE = {
	seconds = 10,
	energyMul = 1.35,
	weapons = { tesla = true, railgun = true, plasma = true, frostcannon = true },
}
State.weatherSightMul = function()
	local effect = State.WEATHER_EFFECTS[State.weather or "clear"]
	return (effect and effect.sightMul) or 1
end
State.weatherFireLifeMul = function()
	local effect = State.WEATHER_EFFECTS[State.weather or "clear"]
	return (effect and effect.fireLifeMul) or 1
end
State.weatherEnergyCharged = function(now)
	return (now or os.clock()) < (State.stormChargeUntil or 0)
end
State.weatherDamageMul = function(weaponId, now)
	if State.STORM_CHARGE.weapons[weaponId] and State.weatherEnergyCharged(now) then
		return State.STORM_CHARGE.energyMul
	end
	return 1
end

local function tweenLighting(settings, isNight, isBlood, mechFog, duration)
	local info = TweenInfo.new(duration or 8, Enum.EasingStyle.Sine)
	for property, value in pairs(settings) do
		TweenService:Create(Lighting, info, { [property] = value }):Play()
	end
	local weather = State.WEATHER_DEFS[State.weather]
	local weatherOn = weather ~= nil and weather.brightnessMul ~= nil
	if State.atmosphere then
		local density = mechFog and 0.58 or (isNight and 0.45 or 0.42)
		local haze = mechFog and 3.4 or (isNight and 2.2 or 2.2)
		local glare = isNight and 0.15 or 0.05
		local color = isBlood and Color3.fromRGB(120, 32, 32) or (isNight and Color3.fromRGB(70, 80, 100) or Color3.fromRGB(126, 130, 130))
		local decay = isBlood and Color3.fromRGB(60, 14, 16) or (isNight and Color3.fromRGB(30, 36, 52) or Color3.fromRGB(62, 66, 66))
		if weatherOn then
			density = math.max(density, weather.density or 0)
			haze = math.max(haze, weather.haze or 0)
			glare = weather.glare or glare
			color = isBlood and weather.atmoBlood or (isNight and weather.atmoNight or weather.atmoDay)
			decay = isBlood and weather.decayBlood or (isNight and weather.decayNight or weather.decayDay)
		end
		TweenService:Create(State.atmosphere, info, {
			Density = density,
			Haze = haze,
			Glare = glare,
			Color = color,
			Decay = decay,
		}):Play()
	end
	if State.clouds then
		local cloudColor = isBlood and Color3.fromRGB(72, 20, 22) or (isNight and Color3.fromRGB(12, 14, 20) or Color3.fromRGB(104, 108, 112))
		local cloudDensity = 0.95
		if weatherOn then
			cloudColor = isBlood and weather.cloudBlood or (isNight and weather.cloudNight or weather.cloudDay)
			cloudDensity = weather.cloudDensity or 0.95
		end
		TweenService:Create(State.clouds, info, {
			Color = cloudColor,
			Cover = 1,
			Density = cloudDensity,
		}):Play()
	end
	if State.colorCorrection then
		local tint = isBlood and Color3.fromRGB(255, 118, 108) or (isNight and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(236, 236, 236))
		local sat = isBlood and 0.18 or (isNight and 0 or -0.22)
		local contrast = isBlood and 0.1 or (isNight and 0 or 0.04)
		if weatherOn then
			tint = isBlood and weather.tintBlood or (isNight and weather.tintNight or weather.tintDay)
			sat = isBlood and weather.satBlood or (isNight and weather.satNight or weather.satDay)
			contrast += weather.contrastAdd or 0
		end
		TweenService:Create(State.colorCorrection, info, {
			TintColor = tint,
			Saturation = sat,
			Contrast = contrast,
		}):Play()
	end
end

local function currentSkySettings()
	local isNight = State.phase == "night"
	local isBlood = isNight and State.bloodMoon
	local base = DAY_LIGHTING
	if isNight then
		base = isBlood and BLOOD_NIGHT_LIGHTING or NIGHT_LIGHTING
	end
	local settings = {}
	for key, value in pairs(base) do
		settings[key] = value
	end
	if State.mechFog then
		local fog = MECH_FOG_BY_PHASE[isBlood and "blood" or (isNight and "night" or "day")]
		settings.FogStart = fog.FogStart
		settings.FogEnd = fog.FogEnd
		settings.FogColor = fog.FogColor
	end
	-- Weather sits on top of the base sky: thicker fog, dimmer light.
	local weather = State.WEATHER_DEFS[State.weather]
	if weather and weather.brightnessMul then
		local fog = isBlood and weather.fogBlood or (isNight and weather.fogNight or weather.fogDay)
		if fog then
			local fogStart, fogEnd, fogColor = fog[1], fog[2], fog[3]
			if State.mechFog then
				-- the Mech fog is already heavy: keep whichever fog reaches further in
				fogStart = math.min(settings.FogStart, fogStart)
				fogEnd = math.min(settings.FogEnd, fogEnd)
			end
			settings.FogStart = fogStart
			settings.FogEnd = fogEnd
			settings.FogColor = fogColor
		end
		settings.Brightness = settings.Brightness * weather.brightnessMul
		settings.Ambient = Color3.new(
			settings.Ambient.R * weather.ambientMul,
			settings.Ambient.G * weather.ambientMul,
			settings.Ambient.B * weather.ambientMul
		)
		settings.OutdoorAmbient = Color3.new(
			settings.OutdoorAmbient.R * weather.outdoorMul,
			settings.OutdoorAmbient.G * weather.outdoorMul,
			settings.OutdoorAmbient.B * weather.outdoorMul
		)
	end
	return settings, isNight, isBlood
end

local function applyCurrentSky(duration)
	local settings, isNight, isBlood = currentSkySettings()
	tweenLighting(settings, isNight, isBlood, State.mechFog, duration or 8)
end

onMechPresenceChanged = function(active)
	State.mechFog = active == true
	applyCurrentSky(4)
end

local function startDayNight()
	State.dayNumber = 1

	local function applyPhase(phase)
		State.phase = phase
		local isNight = phase == "night"
		State.bloodMoon = isNight and (State.dayNumber % 2 == 0)
		local isBlood = State.bloodMoon
		State.phaseEndsAt = os.clock() + (isNight and NIGHT_LENGTH or DAY_LENGTH)
		applyCurrentSky(8)
		if isNight and isBlood then
			announce("BLOOD MOON RISES - DOUBLE ZOMBIES AND DOUBLE COINS!")
		elseif isNight then
			announce("NIGHT " .. State.dayNumber .. " - 6 MINUTES OF DARKNESS")
		else
			announce("DAY " .. State.dayNumber .. " - 5 MINUTES OF LIGHT")
		end
	end

	task.spawn(function()
		applyPhase("day")
		while true do
			task.wait(DAY_LENGTH)
			applyPhase("night")
			task.wait(NIGHT_LENGTH)
			State.dayNumber += 1
			applyPhase("day")
		end
	end)
end

----------------------------------------------------------------
-- WEATHER CYCLE + LIGHTNING STRIKES
----------------------------------------------------------------
State.setWeather = function(kind, duration, silent)
	local def = State.WEATHER_DEFS[kind]
	if not def then
		kind = "clear"
		def = State.WEATHER_DEFS.clear
	end
	State.weather = kind
	State.weatherSeq += 1
	State.weatherEndsAt = os.clock() + (duration or 0)
	-- STORM CHARGE only exists inside a thunderstorm: leaving one drops it.
	if kind ~= "thunderstorm" then
		State.stormChargeUntil = 0
		State.stormChargeAnnouncedWeather = 0
		if (tonumber(workspace:GetAttribute("StormCharge")) or 0) ~= 0 then
			workspace:SetAttribute("StormCharge", 0)
		end
	end
	workspace:SetAttribute("Weather", kind)
	applyCurrentSky(6)
	if not silent then
		if kind == "clear" then
			announce("THE WEATHER CLEARS")
		elseif kind == "overcast" then
			announce("FOG ROLLS IN - ZOMBIES SPOT YOU 35% CLOSER")
		elseif kind == "rain" then
			announce("RAIN MOVES IN - STEALTH UP, MOLOTOVS BURN OUT FASTER")
		elseif kind == "thunderstorm" then
			announce("THUNDERSTORM ROLLS IN - LIGHTNING CHARGES ENERGY WEAPONS")
		elseif kind == "ashfall" then
			announce("ASH DRIFTS DOWN - COMPASS LANDMARKS LOST")
		end
	end
	return def
end

State.pickNextWeather = function(current)
	if current ~= "clear" and math.random() < 0.55 then
		return "clear"
	end
	local total = 0
	for _, kind in ipairs(State.WEATHER_ORDER) do
		if kind ~= current then
			total += State.WEATHER_WEIGHTS[kind] or 0
		end
	end
	local pick = math.random() * total
	for _, kind in ipairs(State.WEATHER_ORDER) do
		if kind ~= current then
			pick -= State.WEATHER_WEIGHTS[kind] or 0
			if pick <= 0 then
				return kind
			end
		end
	end
	return "overcast"
end

-- A glowing lightning bolt at a random open spot near a player, shared by
-- everyone. It still hurts nobody, but now every landed strike also gives a
-- 10-second STORM CHARGE (ENERGY weapons +35% damage) that refreshes on each
-- strike and is announced once per thunderstorm. Bumps LightningSeq so clients
-- flash and rumble at the same moment, and StormChargeSeq for the HUD badge.
State.strikeLightning = function(now)
	now = now or os.clock()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 and root and not playerInLobby(player) and root.Position.Y > -20 then
			table.insert(list, player)
		end
	end
	if #list == 0 then
		return false
	end
	local target = list[math.random(#list)]
	local root = target.Character:FindFirstChild("HumanoidRootPart")
	local ppos = root.Position
	local spot = nil
	for _ = 1, 16 do
		local angle = math.random() * math.pi * 2
		local dist = 30 + math.random() * 46
		local x = ppos.X + math.cos(angle) * dist
		local z = ppos.Z + math.sin(angle) * dist
		local cand = Vector3.new(x, 0, z)
		if x > MAP.minX + 10 and x < MAP.maxX - 10 and z > MAP.minZ + 10 and z < MAP.maxZ - 10
			and isOutdoorClear(cand) and not insideBase(cand) then
			spot = cand
			break
		end
	end
	if spot then
		local boltModel = Instance.new("Model")
		boltModel.Name = "LightningBolt"
		local y = 0
		local offsetX, offsetZ = 0, 0
		local segH = 13
		for index = 1, 5 do
			local seg = newPart({
				Name = "BoltSegment",
				Size = Vector3.new(0.55, segH + 1.2, 0.55),
				CFrame = CFrame.new(spot.X + offsetX, y + segH * 0.5, spot.Z + offsetZ)
					* CFrame.Angles((math.random() - 0.5) * 0.22, 0, (math.random() - 0.5) * 0.22),
				Color = Color3.fromRGB(196, 220, 255),
				Material = Enum.Material.Neon,
				Transparency = 0.05,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, boltModel)
			if index == 3 then
				local light = Instance.new("PointLight")
				light.Color = Color3.fromRGB(180, 208, 255)
				light.Brightness = 9
				light.Range = 70
				light.Parent = seg
				TweenService:Create(light, TweenInfo.new(0.35), { Brightness = 0 }):Play()
			end
			y += segH
			offsetX += (math.random() - 0.5) * 2.6
			offsetZ += (math.random() - 0.5) * 2.6
		end
		local flashPad = newPart({
			Name = "BoltGroundGlow",
			Size = Vector3.new(2.5, 0.12, 2.5),
			CFrame = CFrame.new(spot.X, 0.15, spot.Z),
			Shape = Enum.PartType.Ball,
			Color = Color3.fromRGB(200, 224, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.25,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, boltModel)
		TweenService:Create(flashPad, TweenInfo.new(0.3), { Size = Vector3.new(15, 0.12, 15), Transparency = 1 }):Play()
		for _, part in ipairs(boltModel:GetChildren()) do
			if part:IsA("BasePart") then
				TweenService:Create(part, TweenInfo.new(0.28), { Transparency = 1 }):Play()
			end
		end
		boltModel.Parent = workspace
		task.delay(0.6, function()
			boltModel:Destroy()
		end)
	end
	-- The bolt landed: supercharge ENERGY weapons for 10 seconds (refreshing on
	-- every strike) and tell the HUD badge. Announced once per thunderstorm.
	State.stormChargeUntil = now + State.STORM_CHARGE.seconds
	State.stormChargeSeq = (State.stormChargeSeq or 0) + 1
	workspace:SetAttribute("StormChargeSeq", State.stormChargeSeq)
	if State.stormChargeAnnouncedWeather ~= State.weatherSeq then
		State.stormChargeAnnouncedWeather = State.weatherSeq
		announce("LIGHTNING STRIKE - STORM CHARGE: ENERGY WEAPONS +35%")
	end
	State.lightningSeq += 1
	workspace:SetAttribute("LightningSeq", State.lightningSeq)
	return true
end

task.spawn(function()
	-- Short clear spell at server start, then the weather cycles all session.
	State.setWeather("clear", 38, true)
	while true do
		local waitTime = math.max(1, (State.weatherEndsAt or 0) - os.clock())
		task.wait(waitTime)
		local nextKind = State.pickNextWeather(State.weather)
		local duration
		if nextKind == "clear" then
			duration = 55 + math.random() * 70
		elseif nextKind == "thunderstorm" then
			duration = 50 + math.random() * 55
		else
			duration = 65 + math.random() * 75
		end
		State.setWeather(nextKind, duration)
	end
end)

task.spawn(function()
	-- Thunderstorm lightning timer (strikes only while a storm is active).
	-- Also mirrors the remaining STORM CHARGE seconds to clients through the
	-- workspace "StormCharge" attribute (updated in half-second steps).
	task.wait(14)
	local nextStrikeAt = os.clock() + 6
	while true do
		task.wait(0.5)
		local now = os.clock()
		local chargeLeft = math.max(0, (State.stormChargeUntil or 0) - now)
		local shownCharge = math.floor(chargeLeft * 2 + 0.5) / 2
		if math.abs((tonumber(workspace:GetAttribute("StormCharge")) or 0) - shownCharge) > 0.001 then
			workspace:SetAttribute("StormCharge", shownCharge)
		end
		if State.weather == "thunderstorm" then
			if now >= nextStrikeAt then
				if State.strikeLightning(now) then
					nextStrikeAt = now + 5.5 + math.random() * 8.5
				else
					nextStrikeAt = now + 2.5
				end
			end
		else
			nextStrikeAt = now + 2.5
		end
	end
end)

----------------------------------------------------------------
-- BUILDING, RESOURCES, DOORS, VEHICLE FUEL
----------------------------------------------------------------
State.gridKey = function(x, z)
	return math.floor(x / 12) .. ":" .. math.floor(z / 12)
end

State.addBarricade = function(part, owner, kind)
	-- Floor planks lie with their local Z pointing straight up; wall planks
	-- (even rotated 90 degrees to stand tall) have a horizontal normal. Lift
	-- the bar clear of whichever silhouette the plank has on screen.
	local flat = math.abs(part.CFrame.ZVector.Y) > 0.7
	local bar = State.attachHealthBar(part, CONFIG.plankHP, flat and 2.2 or 3.9)
	local b = {
		part = part,
		hp = CONFIG.plankHP,
		maxHP = CONFIG.plankHP,
		owner = owner,
		kind = kind or "plank",
		dead = false,
		baseColor = part.Color,
		half = part.Size * 0.5,
		bar = bar,
	}
	table.insert(State.barricades, b)
	State.barricadeTotal += 1
	State.barricadeCount[owner] = (State.barricadeCount[owner] or 0) + 1
	local key = State.gridKey(part.Position.X, part.Position.Z)
	local bucket = State.barricadeGrid[key]
	if not bucket then
		bucket = {}
		State.barricadeGrid[key] = bucket
	end
	table.insert(bucket, b)
	b.gridKey = key
	State.updateHealthBar(b.bar, b.hp, b.maxHP)
	return b
end

State.removeBarricade = function(b, poof)
	if not b or b.dead then
		return
	end
	b.dead = true
	local bucket = State.barricadeGrid[b.gridKey]
	if bucket then
		for index = #bucket, 1, -1 do
			if bucket[index] == b then
				table.remove(bucket, index)
				break
			end
		end
	end
	for index = #State.barricades, 1, -1 do
		if State.barricades[index] == b then
			table.remove(State.barricades, index)
			break
		end
	end
	State.barricadeTotal = math.max(0, State.barricadeTotal - 1)
	if b.owner then
		State.barricadeCount[b.owner] = math.max(0, (State.barricadeCount[b.owner] or 1) - 1)
	end
	if poof and b.part and b.part.Parent then
		popEffect(b.part.Position)
	end
	if b.bar and b.bar.gui then
		b.bar.gui:Destroy()
	end
	if b.part then
		b.part:Destroy()
	end
end

State.damageBarricade = function(b, amount, attacker)
	if not b or b.dead or not b.part or not b.part.Parent then
		return
	end
	b.hp -= amount
	State.updateHealthBar(b.bar, b.hp, b.maxHP)
	if b.hp <= 0 then
		State.removeBarricade(b, true)
		return
	end
	local frac = math.clamp(b.hp / b.maxHP, 0, 1)
	b.part.Color = b.baseColor:Lerp(Color3.fromRGB(64, 34, 26), 1 - frac)
end

State.barricadeBlock = function(position, radius)
	local cx = math.floor(position.X / 12)
	local cz = math.floor(position.Z / 12)
	for gx = cx - 1, cx + 1 do
		for gz = cz - 1, cz + 1 do
			local bucket = State.barricadeGrid[gx .. ":" .. gz]
			if bucket then
				for _, b in ipairs(bucket) do
					if not b.dead and b.part and b.part.Parent then
						local localPoint = b.part.CFrame:PointToObjectSpace(position)
						local r = radius or 0.7
						if math.abs(localPoint.X) <= b.half.X + r
							and math.abs(localPoint.Z) <= b.half.Z + r
							and math.abs(localPoint.Y) <= b.half.Y + r then
							return b
						end
					end
				end
			end
		end
	end
	return nil
end

State.nearestBarricade = function(position, radius)
	local best, bestDist = nil, radius or 4.5
	local cx = math.floor(position.X / 12)
	local cz = math.floor(position.Z / 12)
	for gx = cx - 1, cx + 1 do
		for gz = cz - 1, cz + 1 do
			local bucket = State.barricadeGrid[gx .. ":" .. gz]
			if bucket then
				for _, b in ipairs(bucket) do
					if not b.dead and b.part and b.part.Parent then
						local bp = b.part.Position
						local dx = bp.X - position.X
						local dz = bp.Z - position.Z
						local dy = bp.Y - position.Y
						if math.abs(dy) < 5 then
							local d = math.sqrt(dx * dx + dz * dz)
							if d <= bestDist then
								best, bestDist = b, d
							end
						end
					end
				end
			end
		end
	end
	return best
end

State.placePlank = function(player, position, normal, rotSteps)
	local now = os.clock()
	-- One attempt per 0.22s no matter what was sent: every validation below
	-- (overlap queries, player checks) is therefore rate-limited too.
	if (State.buildCooldown[player] or 0) > now then
		return
	end
	State.buildCooldown[player] = now + 0.22
	if typeof(position) ~= "Vector3" or typeof(normal) ~= "Vector3" then
		return
	end
	local rawSteps = tonumber(rotSteps) or 0
	if rawSteps ~= rawSteps or math.abs(rawSteps) == math.huge then
		return
	end
	if position.X ~= position.X or position.Y ~= position.Y or position.Z ~= position.Z
		or normal.X ~= normal.X or normal.Y ~= normal.Y or normal.Z ~= normal.Z then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root then
		return
	end
	if (State.wood[player] or 0) < 1 then
		notify(player, "NO WOOD - COLLECT WOOD PLANKS FIRST")
		return
	end
	if State.barricadeTotal >= CONFIG.maxBarricades then
		notify(player, "TOWN BUILD LIMIT REACHED - WAIT FOR SOME TO BREAK")
		return
	end
	if (State.barricadeCount[player] or 0) >= CONFIG.maxBarricadesPerPlayer then
		notify(player, "YOU HIT YOUR BUILD LIMIT - BREAK SOME FIRST")
		return
	end
	if normal.Magnitude < 0.5 then
		return
	end
	if position.X < MAP.minX + 6 or position.X > MAP.maxX - 6
		or position.Z < MAP.minZ + 6 or position.Z > MAP.maxZ - 6
		or position.Y < -2 or position.Y > 60 then
		return
	end
	if (root.Position - position).Magnitude > CONFIG.buildRange + 4 then
		notify(player, "TOO FAR - MOVE CLOSER TO BUILD")
		return
	end
	local n = normal.Unit
	if math.abs(n.Y) > 0.7 and n.Y < 0 then
		notify(player, "CAN'T BUILD ON CEILINGS")
		return
	end
	local base
	if math.abs(n.Y) > 0.7 then
		local xAxis = Vector3.new(1, 0, 0) - n * n.X
		if xAxis.Magnitude < 0.1 then
			xAxis = Vector3.new(0, 0, 1) - n * n.Z
		end
		xAxis = xAxis.Unit
		local yAxis = n:Cross(xAxis).Unit
		base = CFrame.fromMatrix(position + n * 0.24, xAxis, yAxis, n)
	else
		local up = Vector3.new(0, 1, 0)
		local yAxis = up - n * up:Dot(n)
		if yAxis.Magnitude < 0.05 then
			yAxis = Vector3.new(0, 0, 1) - n * n.Z
		end
		yAxis = yAxis.Unit
		local xAxis = yAxis:Cross(n).Unit
		base = CFrame.fromMatrix(position + n * 0.24, xAxis, yAxis, n)
	end
	local steps = math.floor(rawSteps) % 8
	local cf = base * CFrame.Angles(0, 0, math.rad(steps * 45))
	local size = Vector3.new(6, 1.3, 0.45)

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.MaxParts = 24
	local hits = workspace:GetPartBoundsInBox(cf, size - Vector3.new(0.18, 0.18, 0.18), params)
	for _, part in ipairs(hits) do
		if part:GetAttribute("DoorPart") then
			notify(player, "CAN'T BUILD ON A DOOR - PLANK THE WALLS OR FLOOR AROUND IT")
			return
		end
		if part.CanCollide then
			notify(player, "CAN'T PLACE THERE - SOMETHING IS IN THE WAY")
			return
		end
	end
	for _, other in ipairs(Players:GetPlayers()) do
		local och = other.Character
		local oroot = och and och:FindFirstChild("HumanoidRootPart")
		if oroot then
			local localPoint = cf:PointToObjectSpace(oroot.Position)
			if math.abs(localPoint.X) <= size.X * 0.5 + 1.6
				and math.abs(localPoint.Y) <= size.Y * 0.5 + 2.4
				and math.abs(localPoint.Z) <= size.Z * 0.5 + 1.6 then
				notify(player, "CAN'T PLACE ON A PLAYER")
				return
			end
		end
	end

	State.wood[player] = (State.wood[player] or 0) - 1
	local part = newPart({
		Name = "WoodBarricade",
		Size = size,
		CFrame = cf,
		Color = Color3.fromRGB(182, 148, 102),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = true,
		CanQuery = true,
	}, workspace)
	part:SetAttribute("Barricade", true)
	State.addBarricade(part, player, "plank")
	if State.trackStat then
		State.trackStat(player, "planks", 1)
	end
end

State.damageDoor = function(door, amount, attacker)
	if not door or door.dead or not door.part or not door.part.Parent then
		return
	end
	door.hp -= amount
	State.updateHealthBar(door.bar, door.hp, door.maxHP)
	if door.hp <= 0 then
		door.hp = 0
		door.dead = true
		door.respawnAt = os.clock() + CONFIG.doorRespawnSeconds
		door.part.Transparency = 1
		door.part.CanCollide = false
		door.part.CanQuery = false
		if door.bar and door.bar.gui then
			door.bar.gui.Enabled = false
		end
		popEffect(door.closedCF.Position + Vector3.new(0, 2, 0))
		return
	end
	local frac = math.clamp(door.hp / door.maxHP, 0, 1)
	door.part.Color = door.baseColor:Lerp(Color3.fromRGB(70, 38, 28), 1 - frac)
end

State.respawnDoor = function(door)
	door.dead = false
	door.hp = door.maxHP
	door.respawnAt = nil
	door.open = 0
	door.part.Transparency = 0
	door.part.CanCollide = true
	door.part.CanQuery = true
	door.part.Color = door.baseColor
	door.part.CFrame = door.closedCF
	State.updateHealthBar(door.bar, door.hp, door.maxHP)
end

State.refreshVehicleLabel = function(vehicle)
	local fuel = math.clamp(math.floor((vehicle.fuel or 0) + 0.5), 0, 100)
	vehicle.title.Text = string.format(
		"%s - FUEL %d%%%s",
		vehicle.kind == "jeep" and "JEEP" or "CAR",
		fuel,
		fuel <= 0 and " (EMPTY)" or ""
	)
	if vehicle.kind == "jeep" and vehicle.cargo and vehicle.cargoLine then
		vehicle.cargoLine.Text = string.format(
			"CARGO: GUNS %d/%d  -  FOOD %d/%d",
			#vehicle.cargo.guns, CONFIG.jeepGunCap, #vehicle.cargo.foods, CONFIG.jeepFoodCap
		)
	end
end

State.refuelVehicle = function(player, vehicle)
	if vehicle.fuel >= CONFIG.fuelTankMax - 0.5 then
		notify(player, "TANK IS ALREADY FULL")
		return
	end
	local cans = State.fuelCans[player] or 0
	if cans <= 0 then
		notify(player, "NEED A FUEL CAN - COLLECT ONE FROM TOWN")
		return
	end
	State.fuelCans[player] = cans - 1
	vehicle.fuel = math.min(CONFIG.fuelTankMax, vehicle.fuel + CONFIG.fuelPerCan)
	State.refreshVehicleLabel(vehicle)
	notify(player, string.format("REFUELLED - TANK %d%% (FUEL CANS LEFT %d)", math.floor(vehicle.fuel + 0.5), cans - 1))
end

-- Build remote: the client sends the surface point, its normal and rotation.
task.spawn(function(placeEvent)
	placeEvent.Name = "PlaceWood"
	placeEvent.Parent = ReplicatedStorage
	placeEvent.OnServerEvent:Connect(function(player, position, normal, rotSteps)
		State.placePlank(player, position, normal, rotSteps)
	end)
end, Instance.new("RemoteEvent"))

----------------------------------------------------------------
-- WEAPON MODS: effects, bag/attach logic, mod pickups and gun visuals
----------------------------------------------------------------
-- Effective stats for one shot: a shallow copy of the weapon with the mods
-- attached to it folded in. Explosive weapons fold damage/range into blast
-- damage and rocket speed; everything else edits damage/range/pierce/spread/
-- cooldown directly. Returns the base table untouched when nothing is attached.
State.effectiveWeapon = function(player, base)
	local sets = State.weaponMods[player]
	local set = sets and sets[base.id]
	if not set then
		return base
	end
	local damageMult, spreadMult, aimSpreadMult, rangeMult, cooldownMult, blastMult = 1, 1, 1, 1, 1, 1
	local pierceAdd, burn, burnSeconds, tracerColor = 0, 0, 0, nil
	local any = false
	for _, slot in ipairs(State.MOD_SLOT_ORDER) do
		local def = State.MOD_BY_ID[set[slot] or ""]
		if def then
			any = true
			damageMult *= def.damageMult or 1
			spreadMult *= def.spreadMult or 1
			aimSpreadMult *= def.aimSpreadMult or 1
			rangeMult *= def.rangeMult or 1
			cooldownMult *= def.cooldownMult or 1
			blastMult *= def.blastMult or 1
			pierceAdd += def.pierceAdd or 0
			if (def.burn or 0) > burn then
				burn = def.burn or 0
				burnSeconds = def.burnSeconds or 0
			end
			if def.tracerColor then
				tracerColor = def.tracerColor
			end
		end
	end
	if not any then
		return base
	end
	local w = table.clone(base)
	if base.rocket then
		w.blastDamage = (base.blastDamage or 0) * damageMult * blastMult
		w.projectileSpeed = (base.projectileSpeed or CONFIG.rocketSpeed) * rangeMult
	else
		w.damage = (base.damage or 0) * damageMult
		w.range = (base.range or CONFIG.gunRange) * rangeMult
		w.pierce = math.max(1, base.pierce or 1) + pierceAdd
	end
	w.spread = (base.spread or 0) * spreadMult
	w.cooldown = (base.cooldown or 0.1) * cooldownMult
	w.aimSpreadMult = aimSpreadMult
	if burn > 0 then
		w.burn = burn
		w.burnSeconds = burnSeconds
	end
	if tracerColor then
		w.tracerColor = tracerColor
	end
	return w
end

-- Incendiary Rounds: burn damage over time, refreshed by new hits.
State.burningAttackers = setmetatable({}, { __mode = "k" })
State.igniteZombie = function(zombie, player, dps, seconds)
	if not zombie or zombie.dead then
		return
	end
	local now = os.clock()
	local untilTime = now + (seconds or 3)
	if (zombie.burnUntil or 0) < untilTime then
		zombie.burnUntil = untilTime
		zombie.burnDps = math.max(zombie.burnDps or 0, dps or 7)
		if player then
			State.burningAttackers[zombie] = player
		end
		if (zombie.burnNext or 0) < now then
			zombie.burnNext = now + 0.5
		end
	end
end

State.modZoomFor = function(player, weaponId)
	local sets = State.weaponMods[player]
	local set = sets and sets[weaponId]
	local def = set and State.MOD_BY_ID[set.sight or ""]
	return (def and def.zoomMult) or 1
end

-- Gun decoration: small parts welded to the Tool showing the attached mods.
State.addModVisuals = function(tool, handle, weapon, mods)
	if not mods then
		return
	end
	local hs = weapon.handleSize or Vector3.new(0.3, 0.3, 1.5)
	local topY = hs.Y * 0.5
	local frontZ = -hs.Z * 0.5
	local frontY = 0.05
	for _, spec in ipairs(weapon.parts or {}) do
		local size, offset, kind = spec[2], spec[3], spec[5]
		local zExt = (kind == "cyl" and size.X or size.Z) * 0.5
		local yExt = size.Y * 0.5
		if offset.Y + yExt > topY then
			topY = offset.Y + yExt
		end
		if offset.Z - zExt < frontZ then
			frontZ = offset.Z - zExt
			frontY = offset.Y
		end
	end
	local gripZ = math.max(frontZ + hs.Z * 0.3, -hs.Z * 0.45)
	local lowY = -hs.Y * 0.5
	local function add(name, size, offset, color, material, shape)
		local cylinder = shape == Enum.PartType.Cylinder
		local rot = cylinder and CFrame.Angles(0, math.rad(90), 0) or CFrame.new()
		local part = newPart({
			Name = name,
			Size = size,
			CFrame = handle.CFrame * CFrame.new(offset) * rot,
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			Shape = shape or Enum.PartType.Block,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
			Massless = true,
			Anchored = false,
		}, tool)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = part
		weld.Parent = part
		return part
	end

	local sight = State.MOD_BY_ID[mods.sight or ""]
	if sight then
		if sight.id == "reddot" then
			add("ModSight", Vector3.new(0.2, 0.2, 0.3), Vector3.new(0, topY + 0.1, 0.02),
				Color3.fromRGB(42, 44, 52), Enum.Material.Metal)
			add("ModSightLens", Vector3.new(0.14, 0.14, 0.05), Vector3.new(0, topY + 0.12, -0.14),
				Color3.fromRGB(255, 78, 66), Enum.Material.Neon)
		elseif sight.id == "holo" then
			add("ModSight", Vector3.new(0.28, 0.24, 0.42), Vector3.new(0, topY + 0.12, 0),
				Color3.fromRGB(52, 56, 66), Enum.Material.Metal)
			add("ModSightLens", Vector3.new(0.18, 0.16, 0.05), Vector3.new(0, topY + 0.13, -0.22),
				Color3.fromRGB(96, 200, 255), Enum.Material.Neon)
		else
			add("ModScope", Vector3.new(0.8, 0.24, 0.24), Vector3.new(0, topY + 0.2, 0),
				Color3.fromRGB(36, 38, 44), Enum.Material.Metal, Enum.PartType.Cylinder)
			add("ModScopeFront", Vector3.new(0.05, 0.2, 0.2), Vector3.new(0, topY + 0.2, -0.41),
				Color3.fromRGB(190, 150, 255), Enum.Material.Neon, Enum.PartType.Cylinder)
			add("ModScopeBack", Vector3.new(0.05, 0.18, 0.18), Vector3.new(0, topY + 0.2, 0.41),
				Color3.fromRGB(130, 100, 190), Enum.Material.Neon, Enum.PartType.Cylinder)
			add("ModScopeMountA", Vector3.new(0.14, 0.16, 0.12), Vector3.new(0, topY + 0.06, -0.24),
				Color3.fromRGB(36, 38, 44), Enum.Material.Metal)
			add("ModScopeMountB", Vector3.new(0.14, 0.16, 0.12), Vector3.new(0, topY + 0.06, 0.24),
				Color3.fromRGB(36, 38, 44), Enum.Material.Metal)
		end
	end

	local muzzle = State.MOD_BY_ID[mods.muzzle or ""]
	if muzzle then
		if muzzle.id == "compensator" then
			add("ModMuzzle", Vector3.new(0.28, 0.26, 0.34), Vector3.new(0, frontY, frontZ - 0.14),
				Color3.fromRGB(112, 118, 130), Enum.Material.Metal)
		elseif muzzle.id == "longbarrel" then
			add("ModBarrel", Vector3.new(0.8, 0.16, 0.16), Vector3.new(0, frontY, frontZ - 0.36),
				Color3.fromRGB(58, 60, 68), Enum.Material.Metal, Enum.PartType.Cylinder)
			add("ModBarrelTip", Vector3.new(0.12, 0.22, 0.22), Vector3.new(0, frontY, frontZ - 0.74),
				Color3.fromRGB(214, 174, 104), Enum.Material.Metal, Enum.PartType.Cylinder)
		else
			add("ModMuzzle", Vector3.new(0.32, 0.28, 0.3), Vector3.new(0, frontY, frontZ - 0.13),
				Color3.fromRGB(96, 82, 70), Enum.Material.Metal)
			add("ModMuzzleGlow", Vector3.new(0.08, 0.18, 0.18), Vector3.new(0, frontY, frontZ - 0.31),
				Color3.fromRGB(255, 150, 80), Enum.Material.Neon)
		end
	end

	local grip = State.MOD_BY_ID[mods.grip or ""]
	if grip then
		if grip.id == "foregrip" then
			add("ModForegrip", Vector3.new(0.16, 0.5, 0.2), Vector3.new(0, lowY - 0.24, gripZ),
				Color3.fromRGB(40, 42, 48), Enum.Material.Rubber)
			add("ModForegripCap", Vector3.new(0.2, 0.08, 0.24), Vector3.new(0, lowY - 0.02, gripZ),
				Color3.fromRGB(120, 200, 140), Enum.Material.SmoothPlastic)
		elseif grip.id == "laser" then
			add("ModLaser", Vector3.new(0.18, 0.18, 0.32), Vector3.new(0, lowY - 0.08, gripZ - 0.08),
				Color3.fromRGB(40, 42, 48), Enum.Material.Metal)
			add("ModLaserTip", Vector3.new(0.1, 0.1, 0.06), Vector3.new(0, lowY - 0.08, gripZ - 0.26),
				Color3.fromRGB(255, 60, 60), Enum.Material.Neon)
		else
			add("ModTriggerChip", Vector3.new(0.06, 0.16, 0.28), Vector3.new(hs.X * 0.5 + 0.02, -0.02, hs.Z * 0.16),
				Color3.fromRGB(250, 210, 90), Enum.Material.Neon)
		end
	end

	local rounds = State.MOD_BY_ID[mods.rounds or ""]
	if rounds then
		local color = Color3.fromRGB(255, 96, 44)
		local material = Enum.Material.SmoothPlastic
		if rounds.id == "hollow" then
			color = Color3.fromRGB(255, 130, 70)
		elseif rounds.id == "ap" then
			color = Color3.fromRGB(130, 180, 255)
			material = Enum.Material.Metal
		else
			material = Enum.Material.Neon
		end
		add("ModAmmoBand", Vector3.new(hs.X + 0.07, hs.Y + 0.07, 0.15), Vector3.new(0, 0, hs.Z * 0.14),
			color, material)
	end
end

-- Redraw the MODS line and the mod panel for a player's current weapon.
State.refreshModUi = function(player)
	local hud = State.hud[player]
	if not hud or not hud.modsLine then
		return
	end
	State.weaponMods[player] = State.weaponMods[player] or {}
	State.modBag[player] = State.modBag[player] or {}
	local weapon = WEAPON_BY_ID[State.weapon[player] or "pistol"] or WEAPON_BY_ID.pistol
	local set = State.weaponMods[player][weapon.id] or {}

	local names = {}
	for _, slot in ipairs(State.MOD_SLOT_ORDER) do
		local def = State.MOD_BY_ID[set[slot] or ""]
		if def then
			table.insert(names, def.name)
		end
	end
	hud.modsLine.Text = string.format(
		"MODS (%d/4): %s  [M]",
		#names,
		#names > 0 and table.concat(names, " / ") or "NONE - TAP OR PRESS M"
	)

	hud.modTitle.Text = "WEAPON MODS  -  " .. weapon.name
	for _, slot in ipairs(State.MOD_SLOT_ORDER) do
		local def = State.MOD_BY_ID[set[slot] or ""]
		local label = hud.modSlots[slot]
		local removeButton = hud.modRemove[slot]
		if label then
			if def then
				label.Text = string.format("%s: %s", State.MOD_SLOT_NAMES[slot], def.name)
				label.TextColor3 = def.color
				if removeButton then
					removeButton.Visible = true
				end
			else
				label.Text = State.MOD_SLOT_NAMES[slot] .. ": EMPTY"
				label.TextColor3 = Color3.fromRGB(120, 126, 138)
				if removeButton then
					removeButton.Visible = false
				end
			end
		end
	end

	local bag = State.modBag[player]
	hud.modBagTitle.Text = string.format(
		"CARRIED MODS (%d/%d) - CLICK ONE TO ATTACH",
		#bag, CONFIG.maxModBag
	)
	for index, row in ipairs(hud.modBagRows or {}) do
		local def = State.MOD_BY_ID[bag[index] or ""]
		if def then
			row.Visible = true
			row.Text = string.format("%s  [%s]  %s", def.name, State.MOD_SLOT_NAMES[def.slot], def.desc)
			row.TextColor3 = def.color
		else
			row.Visible = false
		end
	end
end

-- Attach the carried mod at bagIndex to the current weapon. If that slot is
-- already taken the old mod drops back into the same bag spot (a swap).
State.attachMod = function(player, bagIndex)
	local index = tonumber(bagIndex)
	if not index or index ~= math.floor(index) then
		return
	end
	local bag = State.modBag[player]
	local modId = bag and bag[index]
	local def = modId and State.MOD_BY_ID[modId]
	if not def then
		return
	end
	local weapon = WEAPON_BY_ID[State.weapon[player] or "pistol"] or WEAPON_BY_ID.pistol
	local sets = State.weaponMods[player]
	if not sets then
		sets = {}
		State.weaponMods[player] = sets
	end
	local set = sets[weapon.id]
	if not set then
		set = {}
		sets[weapon.id] = set
	end
	local previous = set[def.slot]
	set[def.slot] = modId
	if previous then
		bag[index] = previous
	else
		table.remove(bag, index)
	end
	equipWeapon(player, weapon.id)
	State.refreshModUi(player)
	if previous then
		local oldDef = State.MOD_BY_ID[previous]
		notify(player, "SWAPPED " .. (oldDef and oldDef.name or "MOD") .. " FOR " .. def.name .. " ON " .. weapon.name)
	else
		notify(player, "ATTACHED " .. def.name .. " TO " .. weapon.name)
	end
	SFX.atPlayer(player, "coin", 0.45)
end

-- Take the mod out of a slot on the current weapon and put it back in the bag.
State.removeMod = function(player, slot)
	if type(slot) ~= "string" then
		return
	end
	local valid = false
	for _, name in ipairs(State.MOD_SLOT_ORDER) do
		if name == slot then
			valid = true
			break
		end
	end
	if not valid then
		return
	end
	local weapon = WEAPON_BY_ID[State.weapon[player] or "pistol"] or WEAPON_BY_ID.pistol
	local sets = State.weaponMods[player]
	local set = sets and sets[weapon.id]
	local modId = set and set[slot]
	if not modId then
		return
	end
	local bag = State.modBag[player]
	if not bag then
		bag = {}
		State.modBag[player] = bag
	end
	if #bag >= CONFIG.maxModBag then
		notify(player, "MOD BAG FULL (" .. CONFIG.maxModBag .. ") - ATTACH ONE FIRST")
		return
	end
	set[slot] = nil
	table.insert(bag, modId)
	equipWeapon(player, weapon.id)
	State.refreshModUi(player)
	local def = State.MOD_BY_ID[modId]
	notify(player, "REMOVED " .. (def and def.name or "MOD") .. " - BACK IN YOUR MOD BAG")
end

-- Lootable mod case: a small glowing weapon case that gives a carried mod and
-- respawns after CONFIG.modRespawn seconds.
State.addModPickup = function(modId, x, z, topY)
	local def = State.MOD_BY_ID[modId]
	if not def then
		return
	end
	local base = topY or 0.03
	local slotName = State.MOD_SLOT_NAMES[def.slot]
	local model = Instance.new("Model")
	model.Name = "ModCase_" .. modId
	local parts = {}
	local function cp(name, size, cframe, color, material, opts)
		opts = opts or {}
		local p = newPart({
			Name = name,
			Size = size,
			CFrame = cframe,
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			Shape = opts.shape or Enum.PartType.Block,
			CanCollide = false,
			CanQuery = opts.query ~= false,
			CastShadow = opts.shadow ~= false,
			Transparency = opts.transparency or 0,
		}, model)
		table.insert(parts, p)
		return p
	end
	local function off(dx, dy, dz)
		return CFrame.new(x + dx, base + dy, z + dz)
	end
	local upright = CFrame.Angles(0, 0, math.rad(90))
	-- v62: detailed tactical mod case - rubber corner bumpers and skid, dark
	-- metal body + lid with a raised ridge and four corner screws, two front
	-- clasps, a glowing slot-coloured stripe wrapping front and sides, a rear
	-- carry handle, a round holo-projector pad and a 3D slot-specific icon
	-- floating above it.
	local bodyCol = Color3.fromRGB(38, 42, 52)
	local lidCol = Color3.fromRGB(60, 64, 78)
	local dark = Color3.fromRGB(28, 32, 40)
	local rubber = Color3.fromRGB(20, 22, 28)
	local metalLight = Color3.fromRGB(188, 194, 204)
	local slotCol = def.color
	local main = cp("ModCaseBody", Vector3.new(1.9, 0.56, 1.15), off(0, 0.28, 0), bodyCol, Enum.Material.Metal)
	-- v62: ClickDetector is parented to the model, so every part is queryable.
	cp("ModCaseSkid", Vector3.new(1.7, 0.08, 0.94), off(0, 0.04, 0), rubber, Enum.Material.Rubber, { shadow = false })
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			cp("ModCaseCorner", Vector3.new(0.24, 0.6, 0.24), off(sx * 0.86, 0.3, sz * 0.48), rubber, Enum.Material.Rubber, { shadow = false })
		end
	end
	cp("ModCaseLid", Vector3.new(1.94, 0.16, 1.2), off(0, 0.64, 0), lidCol, Enum.Material.Metal)
	cp("ModCaseLidRidge", Vector3.new(1.52, 0.08, 0.3), off(0, 0.76, 0.36), Color3.fromRGB(72, 78, 94), Enum.Material.Metal, { shadow = false })
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			cp("ModCaseScrew", Vector3.new(0.1, 0.06, 0.1), off(sx * 0.84, 0.735, sz * 0.45), metalLight, Enum.Material.Metal, { shape = Enum.PartType.Ball, shadow = false })
		end
	end
	-- glowing stripe wraps front and both sides
	cp("ModCaseStripe", Vector3.new(1.94, 0.09, 0.07), off(0, 0.38, -0.6), slotCol, Enum.Material.Neon, { shadow = false })
	for _, sx in ipairs({ -1, 1 }) do
		cp("ModCaseStripeSide", Vector3.new(0.07, 0.09, 1.1), off(sx * 0.975, 0.38, 0), slotCol, Enum.Material.Neon, { shadow = false })
	end
	for _, sx in ipairs({ -1, 1 }) do
		cp("ModCaseLatchPlate", Vector3.new(0.34, 0.26, 0.06), off(sx * 0.56, 0.55, -0.585), dark, Enum.Material.Metal, { shadow = false })
		cp("ModCaseLatch", Vector3.new(0.22, 0.18, 0.1), off(sx * 0.56, 0.55, -0.625), metalLight, Enum.Material.Metal, { shadow = false })
	end
	-- rear carry handle
	cp("ModCaseHandlePostL", Vector3.new(0.12, 0.28, 0.2), off(-0.4, 0.86, 0.32), dark, Enum.Material.Metal, { shadow = false })
	cp("ModCaseHandlePostR", Vector3.new(0.12, 0.28, 0.2), off(0.4, 0.86, 0.32), dark, Enum.Material.Metal, { shadow = false })
	cp("ModCaseHandle", Vector3.new(0.92, 0.14, 0.22), off(0, 1.03, 0.32), Color3.fromRGB(70, 74, 88), Enum.Material.Metal, { shadow = false })
	-- holo-projector pad on the front half of the lid
	cp("ModHoloPad", Vector3.new(0.06, 0.46, 0.46), off(0, 0.75, -0.22) * upright, dark, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
	cp("ModHoloRing", Vector3.new(0.06, 0.5, 0.5), off(0, 0.775, -0.22) * upright, slotCol, Enum.Material.Neon, { shape = Enum.PartType.Cylinder, shadow = false })
	local iconZ = -0.22
	if def.slot == "sight" then
		cp("ModIconMount", Vector3.new(0.26, 0.14, 0.2), off(0, 0.86, iconZ), dark, Enum.Material.Metal, { shadow = false })
		cp("ModIcon", Vector3.new(0.56, 0.16, 0.16), off(0, 0.99, iconZ), slotCol, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
		cp("ModIconLens", Vector3.new(0.05, 0.14, 0.14), off(0.285, 0.99, iconZ), Color3.fromRGB(240, 250, 255), Enum.Material.Neon, { shape = Enum.PartType.Cylinder, shadow = false })
		cp("ModIconLensRear", Vector3.new(0.05, 0.14, 0.14), off(-0.285, 0.99, iconZ), Color3.fromRGB(226, 244, 255), Enum.Material.Neon, { shape = Enum.PartType.Cylinder, shadow = false })
		cp("ModIconKnob", Vector3.new(0.1, 0.11, 0.11), off(0, 1.1, iconZ) * upright, dark, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
	elseif def.slot == "muzzle" then
		cp("ModIconMount", Vector3.new(0.3, 0.12, 0.2), off(0, 0.85, iconZ), dark, Enum.Material.Metal, { shadow = false })
		cp("ModIcon", Vector3.new(0.62, 0.17, 0.17), off(0, 0.99, iconZ), slotCol, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
		for _, dx in ipairs({ -0.18, 0, 0.18 }) do
			cp("ModIconBaffle", Vector3.new(0.07, 0.23, 0.23), off(dx, 0.99, iconZ), dark, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
		end
		cp("ModIconBore", Vector3.new(0.06, 0.11, 0.11), off(0.335, 0.99, iconZ), Color3.fromRGB(16, 18, 24), Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, shadow = false })
	elseif def.slot == "grip" then
		cp("ModIconMount", Vector3.new(0.36, 0.12, 0.24), off(0, 0.85, iconZ), dark, Enum.Material.Metal, { shadow = false })
		local gripRot = off(0, 1.03, iconZ) * CFrame.Angles(0, 0, math.rad(12))
		cp("ModIcon", Vector3.new(0.2, 0.46, 0.22), gripRot, slotCol, Enum.Material.Rubber)
		cp("ModIconCap", Vector3.new(0.24, 0.08, 0.25), off(0, 1.275, iconZ) * CFrame.Angles(0, 0, math.rad(12)), dark, Enum.Material.Metal, { shadow = false })
		cp("ModIconRingA", Vector3.new(0.22, 0.055, 0.24), off(0, 0.95, iconZ) * CFrame.Angles(0, 0, math.rad(12)), dark, Enum.Material.Rubber, { shadow = false })
		cp("ModIconRingB", Vector3.new(0.22, 0.055, 0.24), off(0, 1.08, iconZ) * CFrame.Angles(0, 0, math.rad(12)), dark, Enum.Material.Rubber, { shadow = false })
	else
		cp("ModIconMount", Vector3.new(0.86, 0.1, 0.3), off(0, 0.84, iconZ), dark, Enum.Material.Metal, { shadow = false })
		for _, dx in ipairs({ -0.28, 0, 0.28 }) do
			cp("ModIconCasing", Vector3.new(0.4, 0.13, 0.13), off(dx, 1.02, iconZ) * upright, slotCol, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
			cp("ModIconTip", Vector3.new(0.14, 0.15, 0.14), off(dx, 1.27, iconZ), Color3.fromRGB(224, 192, 132), Enum.Material.Metal, { shape = Enum.PartType.Ball, shadow = false })
		end
	end
	model.PrimaryPart = main
	model.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "ModSign"
	billboard.Size = UDim2.fromOffset(280, 66)
	billboard.StudsOffset = Vector3.new(0, 2.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	-- v59: no text on items - label stays detached from the world
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.55, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = def.color
	title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	title.TextStrokeTransparency = 0.25
	title.Text = def.name .. "  [" .. slotName .. "]"
	title.Parent = billboard
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 11
	titleLimit.Parent = title
	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.42, 0)
	sub.Position = UDim2.fromScale(0, 0.56)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(230, 236, 244)
	sub.Text = def.desc .. " - CLICK TO COLLECT"
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 8
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 14
	click.Parent = model
	local item = { ready = true }
	click.MouseClick:Connect(function(player)
		if not item.ready then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		local bag = State.modBag[player]
		if not bag then
			bag = {}
			State.modBag[player] = bag
		end
		if #bag >= CONFIG.maxModBag then
			notify(player, "MOD BAG FULL (" .. CONFIG.maxModBag .. ") - ATTACH OR REMOVE ONE FIRST")
			return
		end
		table.insert(bag, modId)
		State.refreshModUi(player)
		notify(player, "PICKED UP " .. def.name .. " (" .. slotName .. " MOD) - PRESS M TO ATTACH")
		SFX.atPlayer(player, "coin", 0.45)
		item.ready = false
		for _, part in ipairs(parts) do
			part.Transparency = 1
		end
		billboard.Enabled = false
		click.MaxActivationDistance = 0
		task.delay(CONFIG.modRespawn, function()
			if not item.ready then
				item.ready = true
				for _, part in ipairs(parts) do
					part.Transparency = 0
				end
				billboard.Enabled = true
				click.MaxActivationDistance = 14
			end
		end)
	end)
	return model
end

-- Remote: the client only says "attach bag slot N" or "remove the SIGHT mod";
-- everything else (which weapon, whether it fits, bag limits) is decided here.
task.spawn(function(modEvent)
	modEvent.Name = "ModAction"
	modEvent.Parent = ReplicatedStorage
	modEvent.OnServerEvent:Connect(function(player, action, arg)
		local now = os.clock()
		if now - (State.modCooldown[player] or 0) < CONFIG.modActionCooldown then
			return
		end
		State.modCooldown[player] = now
		if action == "attach" then
			State.attachMod(player, arg)
		elseif action == "remove" then
			State.removeMod(player, arg)
		end
	end)
end, Instance.new("RemoteEvent"))
----------------------------------------------------------------
-- UNKNOWN: a rare shadow in the north woods and at house windows
----------------------------------------------------------------
-- It never walks, never attacks and cannot be hurt. It stands behind forest
-- trees and peeks around the trunk at you, sometimes bends down to peer in
-- through an abandoned house's window, silently teleports between spots when
-- it thinks you aren't watching, and blinks away the instant you look straight
-- at it. Sometimes a smile that is much too wide fades in on its face.
State.UNKNOWN = {
	spawnCheck = 0.10,           -- 10% chance on each eligible spawn check
	checkInterval = 22,          -- seconds between eligible checks (night only)
	cooldownMin = 75,            -- seconds after it leaves before another check can pass
	cooldownMax = 150,
	spawnMinDist = 42,           -- open-ground watcher distance range
	spawnMaxDist = 74,
	entityLifetime = 55,         -- a stalker that is never looked at blinks away after this
	teleportMin = 4.5,           -- while not looked at it silently teleports every ...
	teleportMax = 9.5,
	caveWatchLife = 30,          -- the cave-exit watcher stays until looked at (or this long)
	lookGrace = 0.45,            -- cannot be blinked away in its first moments after appearing
	behindYouChance = 0.8,       -- "IT'S BEHIND YOU" note: 80% if a stalker has actually spawned, 0% if not
	behindLifetime = 9,          -- how long the behind-you figure waits for you to turn around
	behindGlimpseSeconds = 0.35, -- how long it stays after you first look straight at it
	treeMinDist = 9,
	treeMaxDist = 46,
	treeNearDist = 52,           -- reach when the player is in or near the forest belt
	smileChanceAtSpawn = 0.3,    -- chance the too-wide smile is already showing
	smileRollEveryMin = 2.4,     -- while it watches, the smile occasionally appears
	smileRollEveryMax = 5.0,
	smileRollChance = 0.22,
	smileShowMin = 2.6,
	smileShowMax = 5.2,
	footprintChance = 0.02,      -- 2% per eligible footprint-following event (hidden cave)
	trailCap = 4,
	trailIntervalMin = 26,
	trailIntervalMax = 48,
	trailLife = 175,
	trailStep = 5.8,
	followRadius = 4.4,
	followMaxGap = 30,           -- seconds without progress before a follow sequence resets
}

----------------------------------------------------------------
-- MYSTERIOUS NOTES (collectible scraps of paper; never explain what it is)
----------------------------------------------------------------
State.NOTE_LIST = {
	{ id = "note_house_a", text = "I saw it standing outside.\nIt wasn't there a second before. I know it wasn't." },
	{ id = "note_diner", text = "It disappears when I look at it.\nI checked three times. Every time I look away, it's back." },
	{ id = "note_police", text = "Those red eyes... they're following me.\nNo matter which street I take, they're already there." },
	{ id = "note_park", text = "I found footprints, but they don't belong to anything I've seen.\nToo big. Too many toes." },
	{ id = "note_school", text = "DO NOT FOLLOW IT." },
	{ id = "note_gas", text = "Follow the footprints.\nIt wants to be found." },
	{ id = "note_house_b", text = "It's tall as the streetlights. Taller, maybe." },
	{ id = "note_graveyard", text = "It has no height.\nIt just ends, somewhere above where I can look." },
	{ id = "note_warehouse", text = "I counted seven prints in the mud.\nWhen I came back there were nine. Always nine." },
	{ id = "note_hospital", text = "I looked straight at it and it stayed.\nIt only left when I closed my eyes." },
	{ id = "note_fort", text = "It won't come past the wall.\nIt just stands out there. Watching." },
	{ id = "note_checkpoint", text = "The prints stop in the middle of the road.\nNo tracks. No drag marks. They just stop." },
	{ id = "note_house_c", text = "It was standing in my kitchen.\nI don't have a back door." },
	{ id = "note_church", text = "The ground is cold where its prints are.\nNot wet. Cold." },
	{ id = "note_gunshop", text = "Somebody scratched a tally beside the door. I added one.\nI don't remember doing it." },
	{ id = "note_lake", text = "The prints lead into the north woods and don't come back out.\nI'm not going in there." },
	{ id = "note_fort2", text = "If you're reading this, don't look for it.\nLooking makes it leave. Leaving makes you want to look again." },
	{ id = "note_forecourt", text = "It only comes out at night.\nThat's what I keep telling myself." },
	{ id = "note_behind_you", text = "IT'S BEHIND YOU." },
	-- Found only inside the hidden cave.
	{ id = "note_cave_1", cave = true, text = "It stands where the trees are thickest.\nI think it was here before the town. Before the trees." },
	{ id = "note_cave_2", cave = true, text = "We followed the prints for hours.\nThey only exist when nobody is watching." },
	{ id = "note_cave_3", cave = true, text = "The marks on this wall are older than the town.\nI don't think they were made by hands." },
	{ id = "note_cave_4", cave = true, text = "DO NOT FOLLOW IT. DO NOT FOLLOW IT. DO NOT FOLLOW IT.\nthe letters get smaller every time" },
}
State.NOTE_BY_ID = {}
for _, def in ipairs(State.NOTE_LIST) do
	State.NOTE_BY_ID[def.id] = def
end

State.addNote = function(noteId, x, y, z, yaw, parent)
	if not State.NOTE_BY_ID[noteId] then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = "MysteryNote"
	local yawCF = CFrame.new(x, y, z) * CFrame.Angles(0, yaw or 0, 0)
	local paperColor = Color3.fromRGB(226, 214, 186)
	local function sheet(name, size, localCF, color, canQuery, material)
		return newPart({
			Name = name,
			Size = size,
			CFrame = yawCF * localCF,
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = canQuery == true,
			CastShadow = false,
		}, model)
	end
	-- v62: more detailed mystery note - full sheet with aged border strips,
	-- crease lines, a curled corner, two torn-off pieces, seven ink lines with
	-- punctuation, a signature scribble, two smudges, a fingerprint, a metal
	-- paper clip and a strip of yellowed tape. Every decoration is CanQuery=false
	-- so clicks pass straight through to the Paper part and its ClickDetector.
	local paper = sheet("Paper", Vector3.new(1.08, 0.03, 1.42), CFrame.new(0, 0, 0), paperColor, true)
	local cream = Color3.fromRGB(236, 224, 198)
	local aged = Color3.fromRGB(196, 182, 152)
	local ink = Color3.fromRGB(44, 36, 34)
	local inkFaint = Color3.fromRGB(72, 60, 52)
	sheet("PaperTorn", Vector3.new(0.72, 0.026, 0.9), CFrame.new(0.62, -0.012, 0.5) * CFrame.Angles(0, 0.5, 0), Color3.fromRGB(204, 192, 164))
	sheet("PaperTornB", Vector3.new(0.46, 0.024, 0.58), CFrame.new(-0.7, -0.014, -0.43) * CFrame.Angles(0, -0.45, 0), Color3.fromRGB(210, 198, 170))
	sheet("PaperFold", Vector3.new(1.03, 0.012, 0.035), CFrame.new(0, 0.022, 0.06), Color3.fromRGB(188, 176, 150))
	sheet("PaperFoldB", Vector3.new(1.02, 0.012, 0.03), CFrame.new(0, 0.021, -0.34), Color3.fromRGB(194, 182, 156))
	sheet("PaperCurl", Vector3.new(0.28, 0.022, 0.32), CFrame.new(-0.45, 0.04, 0.67) * CFrame.Angles(0.16, 0.32, 0.18), cream)
	-- worn border strips
	sheet("PaperEdgeL", Vector3.new(0.035, 0.02, 1.36), CFrame.new(-0.52, 0.019, 0), aged)
	sheet("PaperEdgeR", Vector3.new(0.035, 0.02, 1.36), CFrame.new(0.52, 0.019, 0), aged)
	sheet("PaperEdgeT", Vector3.new(1.02, 0.02, 0.035), CFrame.new(0, 0.019, 0.69), aged)
	sheet("PaperEdgeB", Vector3.new(1.02, 0.02, 0.035), CFrame.new(0, 0.019, -0.69), aged)
	-- seven lines of handwriting with varying lengths/indents
	for index = 1, 7 do
		local lineLength = 0.48 + math.random() * 0.36
		local zPos = -0.55 + (index - 1) * 0.182
		local xPos = -0.16 + (index == 7 and 0.22 or (math.random() * 0.12 - 0.04))
		sheet(
			"Ink",
			Vector3.new(index == 7 and lineLength * 0.6 or lineLength, 0.012, 0.046),
			CFrame.new(xPos, 0.034, zPos) * CFrame.Angles(0, (math.random() - 0.5) * 0.14, 0),
			ink
		)
	end
	-- punctuation dot + signature scribble under the last line
	sheet("InkDot", Vector3.new(0.06, 0.014, 0.06), CFrame.new(0.12, 0.035, 0.45), ink)
	sheet("SignatureA", Vector3.new(0.32, 0.014, 0.04), CFrame.new(0.2, 0.035, 0.56) * CFrame.Angles(0, 0.3, 0), inkFaint)
	sheet("SignatureB", Vector3.new(0.2, 0.014, 0.04), CFrame.new(0.34, 0.035, 0.6) * CFrame.Angles(0, -0.35, 0), inkFaint)
	-- smudges and a fingerprint
	sheet("Smudge", Vector3.new(0.25, 0.02, 0.2), CFrame.new(0.37, 0.028, -0.52), Color3.fromRGB(128, 52, 40), false, Enum.Material.SmoothPlastic)
	sheet("Smudge2", Vector3.new(0.15, 0.018, 0.13), CFrame.new(-0.31, 0.027, 0.59), Color3.fromRGB(146, 74, 58), false, Enum.Material.SmoothPlastic)
	sheet("Fingerprint", Vector3.new(0.17, 0.018, 0.21), CFrame.new(0.31, 0.03, 0.34) * CFrame.Angles(0, 0.4, 0), Color3.fromRGB(112, 96, 80), false, Enum.Material.SmoothPlastic)
	-- yellowed tape on the left edge and a steel paper clip on the top-right corner
	sheet("TapeStrip", Vector3.new(0.19, 0.022, 0.34), CFrame.new(-0.5, 0.033, -0.16) * CFrame.Angles(0, 0.16, 0), Color3.fromRGB(206, 190, 142), false, Enum.Material.SmoothPlastic)
	sheet("PaperClipA", Vector3.new(0.045, 0.024, 0.32), CFrame.new(0.37, 0.037, -0.57), Color3.fromRGB(156, 162, 172), false, Enum.Material.Metal)
	sheet("PaperClipB", Vector3.new(0.045, 0.024, 0.32), CFrame.new(0.47, 0.037, -0.57), Color3.fromRGB(156, 162, 172), false, Enum.Material.Metal)
	sheet("PaperClipC", Vector3.new(0.145, 0.024, 0.05), CFrame.new(0.42, 0.037, -0.415), Color3.fromRGB(156, 162, 172), false, Enum.Material.Metal)

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 9
	click.Parent = paper
	click.MouseClick:Connect(function(player)
		State.readNote(player, noteId)
	end)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NoteSign"
	billboard.Size = UDim2.fromOffset(180, 50)
	billboard.StudsOffset = Vector3.new(0, 1.35, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 22
	-- v59: no text on items - label stays detached from the world
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.56, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.PatrickHand
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(244, 232, 202)
	title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	title.TextStrokeTransparency = 0.3
	title.Text = "A SCRAP OF PAPER"
	title.Parent = billboard
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 12
	titleLimit.Parent = title
	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.4, 0)
	sub.Position = UDim2.fromScale(0, 0.58)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(224, 228, 236)
	sub.Text = "CLICK TO READ"
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 8
	subLimit.Parent = sub

	model.PrimaryPart = paper
	model.Parent = parent or workspace
	return model
end

State.showNote = function(player, def, count, isNew)
	local hud = State.hud[player]
	if not hud or not hud.noteOverlay then
		return
	end
	hud.noteTitle.Text = isNew and "A SCRAP OF PAPER" or "A SCRAP OF PAPER  (READ AGAIN)"
	hud.noteBody.Text = def.text
	hud.noteCount.Text = string.format("NOTES FOUND  %d / %d   -   CLICK TO PUT IT AWAY", count, #State.NOTE_LIST)
	hud.noteOverlay.Visible = true
	hud.noteToken = (hud.noteToken or 0) + 1
	local token = hud.noteToken
	task.delay(20, function()
		if hud.noteToken == token and hud.noteOverlay.Visible then
			hud.noteOverlay.Visible = false
		end
	end)
end

State.closeNote = function(player)
	local hud = State.hud[player]
	if not hud then
		return
	end
	hud.noteToken = (hud.noteToken or 0) + 1
	if hud.noteOverlay then
		hud.noteOverlay.Visible = false
	end
end

State.readNote = function(player, noteId)
	local def = State.NOTE_BY_ID[noteId]
	if not def then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local found = State.notesFound[player]
	if not found then
		found = {}
		State.notesFound[player] = found
	end
	local isNew = not found[noteId]
	found[noteId] = true
	if isNew and State.trackStat then
		State.trackStat(player, "notes", 1)
	end
	local count = 0
	for _ in pairs(found) do
		count += 1
	end
	State.showNote(player, def, count, isNew)
	if noteId == "note_behind_you" then
		State.tryBehindYouGlimpse(player, os.clock())
	end
end

-- World notes (x, y, z, yaw). y sits just above each floor / ground / path.
State.addNote("note_house_a", -54.5, 0.315, 15.5, 0.5)
State.addNote("note_house_b", 209, 0.315, 17.5, -0.4)
State.addNote("note_house_c", -128.5, 0.315, 78, 0.2)
State.addNote("note_diner", -95, 0.315, 1.5, 0.8)
State.addNote("note_police", 133, 0.315, 12, -0.6)
State.addNote("note_school", 46, 0.315, 5, 0.1)
State.addNote("note_gas", 162, 0.315, -11, 0.3)
State.addNote("note_gunshop", 96, 0.315, 70, -0.2)
State.addNote("note_warehouse", -212, 0.315, -16, 0.7)
State.addNote("note_hospital", -28, 0.315, -238, 0.4)
State.addNote("note_church", -142, 0.32, 4.5, 0.3)
State.addNote("note_graveyard", -141, 0.035, -44, 1.1)
State.addNote("note_checkpoint", -148, 0.035, 115.5, 0.6)
State.addNote("note_park", -108, 0.125, 109.5, 0.25)
State.addNote("note_lake", -131, 0.035, -213, 0.9)
State.addNote("note_fort", 22, 0.095, -79.5, -0.3)
State.addNote("note_fort2", 18.5, 0.095, -53, 0.5)
State.addNote("note_forecourt", 164, 0.135, 25, 0.4)
State.addNote("note_behind_you", -70, 0.125, 109.5, 0.45)

----------------------------------------------------------------
-- NORTH FOREST (map extension: z 196 .. 372)
----------------------------------------------------------------
State.forestPathX = function(z)
	return math.sin((z - 190) * 0.028) * 11
end

-- Returns approximate ground height for anything laid flat on the map
-- (footprints, notes, puddles): accounts for the flat overlays that have no
-- collidable surface (fort mat, forecourt, paths, sidewalks, curbs, trail).
State.mysteryGroundY = function(x, z)
	if x > -63 and x < 63 and z > -105 and z < -31 then
		return 0.08
	end
	if x > 151 and x < 189 and z > 8 and z < 30 then
		return 0.12
	end
	if z > 106.5 and z < 113.5 and math.abs(x) > 16 then
		return 0.1
	end
	if (z > 26 and z < 32) or (z > 48 and z < 54) or (z > 126 and z < 132) or (z > 148 and z < 154) then
		return 0.1
	end
	if ((x > -16 and x < -10) or (x > 10 and x < 16))
		and ((z > -33 and z < 26) or (z > 54 and z < 126) or (z > 154 and z < 190)) then
		return 0.1
	end
	if x > -4 and x < 4 and z > -228 and z < -106 then
		return 0.1
	end
	if z > 192 and z < 366 and math.abs(x - State.forestPathX(z)) < 3.4 then
		return 0.09
	end
	return 0.02
end

-- A thick-trunked old forest tree as a Model (so the cave can clear the few
-- that sit where it appears). Trunks collide and are raycastable, which also
-- means the watcher really can hide behind them.
State.makeForestTree = function(x, z)
	local trunkH = 16 + math.random() * 6.5
	local trunkW = 3.9 + math.random() * 0.5
	local crownW = 8.6 + math.random() * 2.4
	local model = Instance.new("Model")
	model.Name = "ForestTree"
	local yaw = math.random() * math.pi * 2
	local bark = Color3.fromRGB(76 + math.random(-6, 6), 60 + math.random(-4, 5), 46 + math.random(-4, 4))
	local lowH = trunkH * 0.74
	local upH = trunkH * 0.42
	-- v61: old-growth trunks are round Wood cylinders (lower thick trunk with
	-- the collider + a narrower upper trunk) under three layered LeafyGrass
	-- canopy lobes. Same footprint, collision half-width, height and model
	-- name as before - only 2 extra visual canopy parts per tree.
	newPart({
		Name = "ForestTrunk",
		Size = Vector3.new(lowH, trunkW * 1.04, trunkW * 1.04),
		Shape = Enum.PartType.Cylinder,
		CFrame = CFrame.new(x, lowH * 0.5 - 0.3, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = bark,
		Material = Enum.Material.Wood,
		CanCollide = true,
		CanQuery = true,
	}, model)
	newPart({
		Name = "ForestTrunkUpper",
		Size = Vector3.new(upH, trunkW * 0.72, trunkW * 0.72),
		Shape = Enum.PartType.Cylinder,
		CFrame = CFrame.new(x, trunkH * 0.79, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = bark:Lerp(Color3.fromRGB(46, 44, 48), 0.26),
		Material = Enum.Material.Wood,
		CanCollide = false,
		CanQuery = false,
	}, model)
	local baseG = 108 + math.random(-10, 12)
	local tiltX = math.rad((math.random() - 0.5) * 10)
	local tiltZ = math.rad((math.random() - 0.5) * 10)
	local function lobe(name, size, cf, color, castShadow)
		newPart({
			Name = name,
			Size = size,
			CFrame = cf,
			Color = color,
			Material = Enum.Material.LeafyGrass,
			Shape = Enum.PartType.Ball,
			CanCollide = false,
			CanQuery = false,
			CastShadow = castShadow == true,
		}, model)
	end
	lobe(
		"ForestCrown",
		Vector3.new(crownW, 6.8 + math.random() * 1.0, crownW),
		CFrame.new(x + (math.random() - 0.5) * 0.8, trunkH + 3.3, z + (math.random() - 0.5) * 0.8) * CFrame.Angles(tiltX, yaw, tiltZ),
		Color3.fromRGB(baseG, baseG + 38, baseG - 12),
		true
	)
	local sideAngle = yaw + 1.2 + math.random() * 1.4
	lobe(
		"ForestCrownSide",
		Vector3.new(crownW * 0.68, 5.1, crownW * 0.68),
		CFrame.new(x + math.cos(sideAngle) * crownW * 0.3, trunkH + 5.25, z + math.sin(sideAngle) * crownW * 0.3)
			* CFrame.Angles(tiltZ * 1.6, sideAngle, tiltX * 1.4),
		Color3.fromRGB(baseG + 10, baseG + 46, baseG - 2),
		false
	)
	local topAngle = yaw + 3.4 + math.random() * 1.2
	lobe(
		"ForestCrownTop",
		Vector3.new(crownW * 0.58, 4.9, crownW * 0.58),
		CFrame.new(x + math.cos(topAngle) * crownW * 0.12, trunkH + 7.1, z + math.sin(topAngle) * crownW * 0.12)
			* CFrame.Angles(-tiltZ, topAngle, tiltX),
		Color3.fromRGB(baseG + 18, baseG + 52, baseG + 4),
		false
	)
	local trunk = model:FindFirstChild("ForestTrunk")
	model.PrimaryPart = trunk
	model.Parent = workspace
	local entry = { x = x, z = z, half = trunkW * 0.5, height = trunkH, model = model, removed = false }
	table.insert(State.forestTrees, entry)
	return entry
end

State.buildNorthernForest = function()
	-- Winding dirt trail from the north end of Fort Road into the woods.
	for z = 194, 362, 11 do
		local x = State.forestPathX(z)
		local x2 = State.forestPathX(z + 11)
		local dx = x2 - x
		local len = math.sqrt(dx * dx + 121)
		newPart({
			Name = "ForestTrail",
			Size = Vector3.new(6.4, 0.08, len + 1.5),
			CFrame = CFrame.lookAt(Vector3.new(x, 0.05, z), Vector3.new(x2, 0.05, z + 11)),
			Color = Color3.fromRGB(88, 72, 54),
			Material = Enum.Material.Ground,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	-- Trail-edge stones and roots (v61): small flat Slate rocks hugging the dirt.
	for z = 199, 357, 13 do
		local px = State.forestPathX(z)
		for _, side in ipairs({ -1, 1 }) do
			if math.random() < 0.62 then
				local ss = 0.7 + math.random() * 0.7
				local g = 104 + math.random(-12, 12)
				newPart({
					Name = "TrailStone",
					Size = Vector3.new(ss * 1.45, 0.34, ss),
					CFrame = CFrame.new(px + side * (3.55 + math.random() * 0.7), 0.1, z + (math.random() - 0.5) * 4)
						* CFrame.Angles(math.rad((math.random() - 0.5) * 14), math.random() * 3.14, math.rad((math.random() - 0.5) * 16)),
					Color = Color3.fromRGB(g, g - 2, g - 8),
					Material = Enum.Material.Slate,
					CanCollide = false,
					CanQuery = false,
					CastShadow = false,
				}, workspace)
			end
		end
	end
	-- Dense old trees on staggered rows; the trail corridor stays walkable.
	local rowIndex = 0
	for gz = 206, 352, 13 do
		rowIndex += 1
		local rowShift = (rowIndex % 2 == 0) and 7.5 or 0
		for gx = -222, 222, 15 do
			local x = gx + rowShift + (math.random() - 0.5) * 8
			local z = gz + (math.random() - 0.5) * 8
			if x > MAP.minX + 14 and x < MAP.maxX - 14 and z > 204 and z < MAP.maxZ - 16 then
				local nearTrail = math.abs(x - State.forestPathX(z)) < 6.8
				local keep = nearTrail and (math.random() < 0.1) or (math.random() < 0.5)
				if keep then
					State.makeForestTree(x, z)
				end
			end
		end
	end
	-- Underbrush and rocks between the trunks (visual only, non-colliding).
	for _ = 1, 38 do
		local x = math.random(-224, 224)
		local z = math.random(206, 356)
		if math.abs(x - State.forestPathX(z)) > 5.5 then
			makeBush(x, z)
		end
	end
	for _ = 1, 18 do
		local x = math.random(-224, 224)
		local z = math.random(206, 356)
		if math.abs(x - State.forestPathX(z)) > 5.5 then
			makeRock(x, z)
		end
	end
	-- Fallen mossy logs (v61): Wood cylinders with a LeafyGrass moss cap.
	for _ = 1, 10 do
		local x = math.random(-216, 216)
		local z = math.random(212, 352)
		if math.abs(x - State.forestPathX(z)) > 8 then
			local len = 6 + math.random() * 4
			local thick = 0.9 + math.random() * 0.5
			local yaw = math.random() * math.pi * 2
			newPart({
				Name = "FallenLog",
				Size = Vector3.new(len, thick, thick),
				Shape = Enum.PartType.Cylinder,
				CFrame = CFrame.new(x, thick * 0.42, z) * CFrame.Angles(0, yaw, math.rad((math.random() - 0.5) * 6)),
				Color = Color3.fromRGB(62 + math.random(-5, 5), 50 + math.random(-4, 4), 38),
				Material = Enum.Material.Wood,
				CanCollide = false,
				CanQuery = false,
			}, workspace)
			newPart({
				Name = "FallenLogMoss",
				Size = Vector3.new(len * 0.58, thick * 0.42, thick * 0.92),
				CFrame = CFrame.new(x + (math.random() - 0.5) * len * 0.22, thick * 0.78, z + (math.random() - 0.5) * thick * 0.3) * CFrame.Angles(0, yaw, 0),
				Color = Color3.fromRGB(76 + math.random(-8, 8), 108 + math.random(-8, 8), 66),
				Material = Enum.Material.LeafyGrass,
				Shape = Enum.PartType.Ball,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
		end
	end
	-- Mushroom clusters (v61): pale stems with warm caps hiding between the roots.
	for _ = 1, 12 do
		local x = math.random(-214, 214)
		local z = math.random(212, 352)
		if math.abs(x - State.forestPathX(z)) > 6 then
			local red = math.random() < 0.35
			for _ = 1, math.random(2, 3) do
				local mx = x + (math.random() - 0.5) * 2.0
				local mz = z + (math.random() - 0.5) * 2.0
				local capW = 0.55 + math.random() * 0.45
				newPart({
					Name = "MushroomStem",
					Size = Vector3.new(0.16, 0.42, 0.16),
					CFrame = CFrame.new(mx, 0.21, mz),
					Color = Color3.fromRGB(208, 198, 172),
					Material = Enum.Material.SmoothPlastic,
					CanCollide = false,
					CanQuery = false,
					CastShadow = false,
				}, workspace)
				newPart({
					Name = "MushroomCap",
					Size = Vector3.new(capW, capW * 0.44, capW),
					CFrame = CFrame.new(mx, 0.45, mz),
					Color = red and Color3.fromRGB(168, 72, 58) or Color3.fromRGB(178, 144, 94),
					Material = Enum.Material.SmoothPlastic,
					Shape = Enum.PartType.Ball,
					CanCollide = false,
					CanQuery = false,
					CastShadow = false,
				}, workspace)
			end
		end
	end
end

----------------------------------------------------------------
-- THE FIGURE: tall black shadow, two red eyes, sometimes a too-wide smile
----------------------------------------------------------------
-- pose "stand": ~16.2 studs tall with arms hanging to its knees.
-- pose "peek": bent double at the hips so its head sits at window height
--              (~3.7 studs) with its hands resting on the ground outside.
State.buildUnknownFigure = function(baseCF, pose, showSmile)
	local model = Instance.new("Model")
	model.Name = "UnknownFigure"
	-- v61: the shadow is built from textured dark Slate + layered Fabric tatters
	-- (hood, mantle, cloak shreds, shrouds, spine ridges, long fingers) instead
	-- of flat black boxes. Core gameplay parts (Root, Head, EyeL/EyeR, Smile1-5)
	-- keep their exact names, positions and sizes for the client look check and
	-- the smile animation.
	local black = Color3.fromRGB(4, 4, 6)
	local clothBlack = Color3.fromRGB(10, 10, 14)
	local edgeBlack = Color3.fromRGB(20, 20, 26)
	local eyeColor = Color3.fromRGB(255, 38, 24)
	local eyeCoreColor = Color3.fromRGB(255, 186, 128)
	local smileColor = Color3.fromRGB(232, 226, 206)
	local smileParts = {}
	local function add(name, size, localCF, color, material, shape, transparency)
		return newPart({
			Name = name,
			Size = size,
			CFrame = baseCF * localCF,
			Color = color or black,
			Material = material or Enum.Material.Slate,
			Shape = shape or Enum.PartType.Block,
			CanCollide = false,
			CanQuery = false,
			CastShadow = true,
			Transparency = transparency or 0,
		}, model)
	end
	-- Invisible root at the model origin: the model's PrimaryPart, so PivotTo
	-- can slide the whole figure sideways when it peeks around a trunk.
	local root = add("Root", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 0, 0), black, Enum.Material.SmoothPlastic, nil, 1)
	root.CastShadow = false

	local headCenter, headFrontZ
	if pose == "peek" then
		add("LegL", Vector3.new(0.66, 7.8, 0.7), CFrame.new(-0.62, 3.9, 0))
		add("LegR", Vector3.new(0.66, 7.8, 0.7), CFrame.new(0.62, 3.9, 0))
		add("Pelvis", Vector3.new(1.7, 0.9, 0.8), CFrame.new(0, 8.1, 0))
		local fold = CFrame.Angles(math.rad(-124), 0, 0)
		add("Torso", Vector3.new(2.0, 4.2, 0.8), CFrame.new(0, 7.215, -1.735) * fold)
		add("Chest", Vector3.new(2.5, 1.7, 0.88), CFrame.new(0, 5.55, -4.17) * fold)
		add("Neck", Vector3.new(0.5, 0.9, 0.5), CFrame.new(0, 4.55, -5.25) * CFrame.Angles(math.rad(-28), 0, 0))
		add("ArmL", Vector3.new(0.5, 5.6, 0.56), CFrame.new(-1.52, 3.05, -4.6))
		add("ArmR", Vector3.new(0.5, 5.6, 0.56), CFrame.new(1.52, 3.05, -4.6))
		add("HandL", Vector3.new(0.44, 0.8, 0.36), CFrame.new(-1.52, 0.42, -4.62))
		add("HandR", Vector3.new(0.44, 0.8, 0.36), CFrame.new(1.52, 0.42, -4.62))
		-- v61: splayed fingers pressed into the ground and cloak shreds hanging
		-- beneath the hunched arch of its back.
		for _, side in ipairs({ -1, 1 }) do
			local hx = side * 1.52
			local tag = side < 0 and "L" or "R"
			local offsets = { { -0.15, -0.16 }, { -0.05, -0.04 }, { 0.05, 0.07 }, { 0.15, 0.2 } }
			for index, off in ipairs(offsets) do
				local finger = add(
					"Finger" .. tag .. index,
					Vector3.new(0.11, 0.1, 0.6 + (index % 2) * 0.12),
					CFrame.new(hx + off[1], 0.11, -5.02 - (index % 2) * 0.05) * CFrame.Angles(0, off[2], 0),
					edgeBlack,
					Enum.Material.Slate
				)
				finger.CastShadow = false
			end
		end
		local shroud1 = add("Shroud1", Vector3.new(0.62, 1.65, 0.2), CFrame.new(-0.68, 6.28, -3.05) * CFrame.Angles(math.rad(-22), 0, math.rad(-12)), clothBlack, Enum.Material.Fabric)
		local shroud2 = add("Shroud2", Vector3.new(0.5, 1.95, 0.2), CFrame.new(0.02, 6.05, -3.45) * CFrame.Angles(math.rad(-26), 0, math.rad(4)), clothBlack, Enum.Material.Fabric)
		local shroud3 = add("Shroud3", Vector3.new(0.58, 1.55, 0.2), CFrame.new(0.72, 6.26, -3.0) * CFrame.Angles(math.rad(-22), 0, math.rad(14)), clothBlack, Enum.Material.Fabric)
		add("ShoulderTuftL", Vector3.new(0.86, 0.44, 0.95), CFrame.new(-1.45, 5.72, -4.55) * CFrame.Angles(0, 0, math.rad(18)), clothBlack, Enum.Material.Fabric)
		add("ShoulderTuftR", Vector3.new(0.86, 0.44, 0.95), CFrame.new(1.45, 5.72, -4.55) * CFrame.Angles(0, 0, math.rad(-18)), clothBlack, Enum.Material.Fabric)
		for index, spec in ipairs({ { -0.05, 7.02, -2.2 }, { -0.02, 6.36, -3.1 }, { 0.04, 5.56, -3.95 } }) do
			add("BackRidge" .. index, Vector3.new(0.22, 0.56, 0.34), CFrame.new(spec[1], spec[2], spec[3]) * CFrame.Angles(math.rad(-118), 0, 0), edgeBlack, Enum.Material.Slate)
		end
		local pad = add("ShadowPad", Vector3.new(3.6, 0.03, 5.6), CFrame.new(0, 0.03, -2.6), Color3.fromRGB(8, 8, 11), Enum.Material.Slate)
		pad.CastShadow = false
		headCenter = Vector3.new(0, 3.72, -5.55)
		headFrontZ = headCenter.Z - 0.55
	else
		add("LegL", Vector3.new(0.66, 7.8, 0.7), CFrame.new(-0.62, 3.9, 0))
		add("LegR", Vector3.new(0.66, 7.8, 0.7), CFrame.new(0.62, 3.9, 0))
		add("Pelvis", Vector3.new(1.7, 0.9, 0.75), CFrame.new(0, 8.1, 0))
		add("Torso", Vector3.new(2.05, 4.5, 0.8), CFrame.new(0, 10.9, 0))
		add("Chest", Vector3.new(2.6, 1.6, 0.9), CFrame.new(0, 13.0, 0))
		add("Neck", Vector3.new(0.5, 0.8, 0.5), CFrame.new(0, 14.15, 0))
		add("ArmL", Vector3.new(0.5, 9.4, 0.56), CFrame.new(-1.58, 8.7, 0))
		add("ArmR", Vector3.new(0.5, 9.4, 0.56), CFrame.new(1.58, 8.7, 0))
		add("HandL", Vector3.new(0.44, 1.0, 0.36), CFrame.new(-1.58, 3.5, 0))
		add("HandR", Vector3.new(0.44, 1.0, 0.36), CFrame.new(1.58, 3.5, 0))
		-- v61: long hanging fingers, tattered back cloak, shoulder mantle,
		-- exposed spine ridges and ragged front shroud strips.
		for _, side in ipairs({ -1, 1 }) do
			local hx = side * 1.58
			local tag = side < 0 and "L" or "R"
			for index = -2, 1 do
				local fx = hx + index * 0.105 + (side < 0 and 0.02 or -0.02)
				local fl = 0.95 + ((index % 2 == 0) and 0.14 or 0)
				add(
					"Finger" .. tag .. (index + 3),
					Vector3.new(0.105, fl, 0.13),
					CFrame.new(fx, 2.57 - ((index % 2 == 0) and 0.04 or 0), -0.02) * CFrame.Angles(math.rad(4), 0, math.rad(index * 2.2)),
					edgeBlack,
					Enum.Material.Slate
				)
			end
		end
		add("CloakBack", Vector3.new(2.72, 5.3, 0.2), CFrame.new(0, 11.1, 0.52), clothBlack, Enum.Material.Fabric)
		add("CloakShredL", Vector3.new(0.5, 3.3, 0.18), CFrame.new(-0.88, 8.25, 0.56) * CFrame.Angles(0.06, 0, math.rad(-5)), clothBlack, Enum.Material.Fabric)
		add("CloakShredR", Vector3.new(0.42, 2.7, 0.18), CFrame.new(0.82, 8.55, 0.56) * CFrame.Angles(-0.04, 0, math.rad(6)), clothBlack, Enum.Material.Fabric)
		add("MantleL", Vector3.new(0.98, 0.42, 1.02), CFrame.new(-1.42, 13.78, 0.02) * CFrame.Angles(0, 0, math.rad(16)), clothBlack, Enum.Material.Fabric)
		add("MantleR", Vector3.new(0.98, 0.42, 1.02), CFrame.new(1.42, 13.78, 0.02) * CFrame.Angles(0, 0, math.rad(-16)), clothBlack, Enum.Material.Fabric)
		for index, sy in ipairs({ 13.32, 12.72, 12.12, 11.52 }) do
			add("Spine" .. index, Vector3.new(0.2, 0.5, 0.28), CFrame.new(0, sy, 0.45) * CFrame.Angles(math.rad(-12), 0, 0), edgeBlack, Enum.Material.Slate)
		end
		add("ShroudL", Vector3.new(0.36, 2.35, 0.1), CFrame.new(-0.46, 12.28, -0.46) * CFrame.Angles(0, 0, math.rad(-4)), clothBlack, Enum.Material.Fabric)
		add("ShroudC", Vector3.new(0.3, 1.6, 0.1), CFrame.new(0.06, 12.1, -0.46) * CFrame.Angles(0, 0, math.rad(3)), clothBlack, Enum.Material.Fabric)
		add("ShroudR", Vector3.new(0.34, 2.0, 0.1), CFrame.new(0.5, 12.35, -0.46) * CFrame.Angles(0, 0, math.rad(5)), clothBlack, Enum.Material.Fabric)
		local pad = add("ShadowPad", Vector3.new(2.9, 0.03, 2.2), CFrame.new(0, 0.03, 0.05), Color3.fromRGB(8, 8, 11), Enum.Material.Slate)
		pad.CastShadow = false
		headCenter = Vector3.new(0, 15.35, 0)
		headFrontZ = -0.57
	end

	-- Head: a black oval wrapped in a dark fabric hood so only the front of the
	-- face breaks the silhouette. The part named "Head" is what the client aims
	-- its "looking straight at it" check at.
	add("Head", Vector3.new(1.2, 1.7, 1.1), CFrame.new(headCenter), black, Enum.Material.Slate, Enum.PartType.Ball)
	add("Hood", Vector3.new(1.5, 1.94, 1.15), CFrame.new(headCenter.X, headCenter.Y + 0.07, headCenter.Z + 0.19), clothBlack, Enum.Material.Fabric, Enum.PartType.Ball)

	-- Two glowing red eyes, slightly slanted inward, each with a pale hot core
	-- and a translucent red halo (soft bloom in v61).
	for _, side in ipairs({ -1, 1 }) do
		local tag = side < 0 and "L" or "R"
		local eye = add(
			side < 0 and "EyeL" or "EyeR",
			Vector3.new(0.34, 0.15, 0.1),
			CFrame.new(headCenter.X + side * 0.27, headCenter.Y + 0.27, headFrontZ) * CFrame.Angles(0, 0, side * -0.16),
			eyeColor,
			Enum.Material.Neon
		)
		eye.CastShadow = false
		local glow = Instance.new("PointLight")
		glow.Name = "EyeGlow"
		glow.Color = Color3.fromRGB(255, 42, 28)
		glow.Brightness = 2.4
		glow.Range = 15
		glow.Parent = eye
		local halo = add(
			"EyeHalo" .. tag,
			Vector3.new(0.56, 0.28, 0.05),
			CFrame.new(headCenter.X + side * 0.27, headCenter.Y + 0.27, headFrontZ - 0.005) * CFrame.Angles(0, 0, side * -0.16),
			Color3.fromRGB(255, 46, 28),
			Enum.Material.Neon,
			nil,
			0.72
		)
		halo.CastShadow = false
		local core = add(
			"EyeCore" .. tag,
			Vector3.new(0.16, 0.075, 0.06),
			CFrame.new(headCenter.X + side * 0.25, headCenter.Y + 0.276, headFrontZ - 0.056) * CFrame.Angles(0, 0, side * -0.16),
			eyeCoreColor,
			Enum.Material.Neon
		)
		core.CastShadow = false
	end

	-- The smile: a pale crescent about 2.2 studs wide on a 1.2 stud head - it
	-- stretches far past both edges of the face. Hidden unless shown.
	local smileBaseY = headCenter.Y - 0.34
	local smileZ = headFrontZ - 0.02
	local specs = {
		{ 0, -0.06, 0.6, 0.1, 0 },
		{ -0.46, 0.0, 0.46, 0.095, -0.36 },
		{ 0.46, 0.0, 0.46, 0.095, 0.36 },
		{ -0.9, 0.14, 0.42, 0.09, -0.78 },
		{ 0.9, 0.14, 0.42, 0.09, 0.78 },
	}
	for index, spec in ipairs(specs) do
		local seg = add(
			"Smile" .. index,
			Vector3.new(spec[3], spec[4], 0.06),
			CFrame.new(headCenter.X + spec[1], smileBaseY + spec[2], smileZ) * CFrame.Angles(0, 0, spec[5]),
			smileColor,
			Enum.Material.Neon,
			nil,
			showSmile and 0 or 1
		)
		seg.CastShadow = false
		table.insert(smileParts, seg)
	end

	model.PrimaryPart = root
	model.WorldPivot = baseCF
	return model, smileParts
end

State.setUnknownSmile = function(ent, visible, now)
	if not ent then
		return
	end
	local cfg = State.UNKNOWN
	ent.smiling = visible == true
	for _, part in ipairs(ent.smileParts or {}) do
		part.Transparency = ent.smiling and 0 or 1
	end
	if ent.smiling then
		ent.smileHideAt = now + cfg.smileShowMin + math.random() * (cfg.smileShowMax - cfg.smileShowMin)
	else
		ent.smileHideAt = nil
		ent.smileNextRollAt = now + cfg.smileRollEveryMin
			+ math.random() * (cfg.smileRollEveryMax - cfg.smileRollEveryMin)
	end
end

----------------------------------------------------------------
-- UNKNOWN: spawning, peeking, teleporting and vanishing
----------------------------------------------------------------
State.isUnknownPlayerEligible = function(player)
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not root then
		return false, nil
	end
	if playerInLobby(player) then
		return false, nil
	end
	local pos = root.Position
	if pos.Y < -20 then
		return false, nil
	end
	if isInBunker(pos) then
		return false, nil
	end
	if insideBase(pos) then
		return false, nil
	end
	local box = State.buildingAt(pos)
	if box and not box.house then
		return false, nil
	end
	local cave = State.unknownCave
	if cave and State.caveContains(cave, pos) then
		return false, nil
	end
	return true, root
end

State.pickUnknownTarget = function()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if State.isUnknownPlayerEligible(player) then
			table.insert(list, player)
		end
	end
	if #list == 0 then
		return nil
	end
	return list[math.random(#list)]
end

State.isUnknownSpotValid = function(cand, head)
	if cand.X < MAP.minX + 14 or cand.X > MAP.maxX - 14 or cand.Z < MAP.minZ + 14 or cand.Z > MAP.maxZ - 14 then
		return false
	end
	if insideBuilding(cand) or State.buildingAt(cand) then
		return false
	end
	for _, box in ipairs(State.buildings) do
		if cand.X > box.minX - 3 and cand.X < box.maxX + 3 and cand.Z > box.minZ - 3 and cand.Z < box.maxZ + 3 then
			return false
		end
	end
	if cand.Z < -24 and cand.Z > -116 and math.abs(cand.X) < 74 then
		return false
	end
	if cand.X > -198 and cand.X < -134 and cand.Z > -236 and cand.Z < -190 then
		return false
	end
	if cand.X > 148 and cand.X < 192 and cand.Z > 5 and cand.Z < 33 then
		return false
	end
	for _, spot in ipairs(State.treeSpots) do
		if math.abs(spot.X - cand.X) < 4.5 and math.abs(spot.Y - cand.Z) < 4.5 then
			return false
		end
	end
	for _, tree in ipairs(State.forestTrees) do
		if not tree.removed and math.abs(tree.x - cand.X) < tree.half + 3.2 and math.abs(tree.z - cand.Z) < tree.half + 3.2 then
			return false
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.MaxParts = 30
	local hits = workspace:GetPartBoundsInBox(CFrame.new(cand.X, 1.9, cand.Z), Vector3.new(2.4, 3.2, 2.4), params)
	for _, part in ipairs(hits) do
		if part.CanCollide then
			return false
		end
	end
	if head then
		local delta = Vector3.new(cand.X, 9, cand.Z) - head.Position
		local dist = delta.Magnitude
		if dist < 8 then
			return false
		end
		local ray = RaycastParams.new()
		ray.FilterType = Enum.RaycastFilterType.Exclude
		ray.FilterDescendantsInstances = { head.Parent }
		local result = workspace:Raycast(head.Position, delta, ray)
		if result and result.Distance < dist - 2 then
			return false
		end
	end
	return true
end

-- Open-ground watcher: mostly behind the player at 42-74 studs with a clear
-- line of sight, so turning around reveals it standing there.
State.findWatchSpot = function(player)
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local head = ch and ch:FindFirstChild("Head")
	if not root or not head then
		return nil
	end
	local ppos = root.Position
	local look = root.CFrame.LookVector
	local lx, lz = look.X, look.Z
	local lm = math.sqrt(lx * lx + lz * lz)
	if lm < 0.1 then
		lx, lz = 0, 1
	else
		lx, lz = lx / lm, lz / lm
	end
	local baseAngle = math.atan2(lx, lz)
	local cfg = State.UNKNOWN
	for _ = 1, 18 do
		local angle = baseAngle + math.pi + (math.random() * 2.7 - 1.35)
		local dist = cfg.spawnMinDist + math.random() * (cfg.spawnMaxDist - cfg.spawnMinDist)
		local cand = Vector3.new(ppos.X + math.sin(angle) * dist, 0, ppos.Z + math.cos(angle) * dist)
		if State.isUnknownSpotValid(cand, head) then
			local gy = State.mysteryGroundY(cand.X, cand.Z)
			return {
				mode = "watch",
				pose = "stand",
				baseCF = CFrame.lookAt(Vector3.new(cand.X, gy, cand.Z), Vector3.new(ppos.X, gy, ppos.Z)),
			}
		end
	end
	return nil
end

-- "Near the forest" means anywhere in or near the tree belt (z > 178) - from
-- the backs of the last row of houses northwards - or close to any forest
-- tree (including the ones that grow around the hidden cave).
State.isNearForest = function(position)
	if position.Z > 178 and math.abs(position.X) < 246 then
		return true
	end
	for _, tree in ipairs(State.forestTrees) do
		if not tree.removed then
			local dx = tree.x - position.X
			local dz = tree.z - position.Z
			if dx * dx + dz * dz <= 52 * 52 then
				return true
			end
		end
	end
	return false
end

-- Forest tree peeker: hides directly behind a thick trunk within sight of the
-- player. The update loop slides it out sideways to peek around the trunk.
-- In front trees are strongly preferred, but when the player is near the
-- forest any nearby tree counts - even one behind them.
State.findTreePeekPlacement = function(player, excludeTree)
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local ppos = root.Position
	local look = root.CFrame.LookVector
	local lx, lz = look.X, look.Z
	local lm = math.sqrt(lx * lx + lz * lz)
	if lm < 0.1 then
		lx, lz = 0, 1
	else
		lx, lz = lx / lm, lz / lm
	end
	local cfg = State.UNKNOWN
	local near = State.isNearForest(ppos)
	local maxDist = near and cfg.treeNearDist or cfg.treeMaxDist
	local best, bestScore = nil, -math.huge
	for _, tree in ipairs(State.forestTrees) do
		if not tree.removed and tree ~= excludeTree then
			local dx = tree.x - ppos.X
			local dz = tree.z - ppos.Z
			local dist = math.sqrt(dx * dx + dz * dz)
			if dist >= cfg.treeMinDist and dist <= maxDist then
				local ux, uz = dx / dist, dz / dist
				local facing = ux * lx + uz * lz
				if facing > -0.05 or near then
					local hx = tree.x - ux * (tree.half + 0.7)
					local hz = tree.z - uz * (tree.half + 0.7)
					if hx > MAP.minX + 6 and hx < MAP.maxX - 6 and hz > MAP.minZ + 6 and hz < MAP.maxZ - 6
						and not insideBuilding(Vector3.new(hx, 0, hz)) then
						local score = facing * (near and 2.0 or 2.4) + (near and 0.6 or 0)
							- math.abs(dist - 22) * 0.06 + math.random() * 0.9
						if score > bestScore then
							best = tree
							bestScore = score
						end
					end
				end
			end
		end
	end
	if not best then
		return nil
	end
	local dx = best.x - ppos.X
	local dz = best.z - ppos.Z
	local dist = math.sqrt(dx * dx + dz * dz)
	local ux, uz = dx / dist, dz / dist
	local hx = best.x - ux * (best.half + 0.7)
	local hz = best.z - uz * (best.half + 0.7)
	local gy = State.mysteryGroundY(hx, hz)
	return {
		mode = "tree",
		pose = "stand",
		tree = best,
		baseCF = CFrame.lookAt(Vector3.new(hx, gy, hz), Vector3.new(ppos.X, gy, ppos.Z)),
	}
end

State.isWindowSpotValid = function(ox, oz, building)
	if ox < MAP.minX + 10 or ox > MAP.maxX - 10 or oz < MAP.minZ + 10 or oz > MAP.maxZ - 10 then
		return false
	end
	local probe = Vector3.new(ox, 0, oz)
	if State.buildingAt(probe) or insideBuilding(probe) then
		return false
	end
	for _, box in ipairs(State.buildings) do
		if box ~= building and ox > box.minX - 2 and ox < box.maxX + 2 and oz > box.minZ - 2 and oz < box.maxZ + 2 then
			return false
		end
	end
	if oz < -24 and oz > -116 and math.abs(ox) < 74 then
		return false
	end
	if ox > -198 and ox < -134 and oz > -236 and oz < -190 then
		return false
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local ch = player.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if root then
			local dx = root.Position.X - ox
			local dz = root.Position.Z - oz
			if dx * dx + dz * dz < 30 then
				return false
			end
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.MaxParts = 30
	local hits = workspace:GetPartBoundsInBox(CFrame.new(ox, 2.0, oz), Vector3.new(2.2, 3.2, 2.2), params)
	for _, part in ipairs(hits) do
		if part.CanCollide then
			return false
		end
	end
	return true
end

-- House-window peeker: the bent figure stands 6 studs outside the window the
-- player is nearest to, its head filling the opening at window height.
State.findWindowSpot = function(player, building)
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not root or not building or not building.windows then
		return nil
	end
	local ppos = root.Position
	local candidates = {}
	local nearest, nearestDist = nil, math.huge
	for _, w in ipairs(building.windows) do
		local ox = w.x + w.nx * 6.0
		local oz = w.z + w.nz * 6.0
		if State.isWindowSpotValid(ox, oz, building) then
			local dx = w.x - ppos.X
			local dz = w.z - ppos.Z
			local d = dx * dx + dz * dz
			local option = { x = ox, z = oz, w = w, d = d }
			table.insert(candidates, option)
			if d < nearestDist then
				nearestDist = d
				nearest = option
			end
		end
	end
	if #candidates == 0 then
		return nil
	end
	-- Half the time it blinks to the nearest window, otherwise any other valid
	-- window of the house, so teleporting visibly shifts it around the walls.
	local best = nearest
	if #candidates > 1 and math.random() < 0.5 then
		best = candidates[math.random(#candidates)]
	end
	local w = best.w
	return {
		mode = "window",
		pose = "peek",
		window = w,
		baseCF = CFrame.lookAt(Vector3.new(best.x, 0, best.z), Vector3.new(best.x - w.nx, 0, best.z - w.nz)),
	}
end

-- Choose where the stalker should be for this player: a house window if they
-- are inside a house, otherwise a tree in/at the edge of the forest, otherwise
-- an open spot behind them.
State.pickStalkPlacement = function(player, excludeTree)
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local ppos = root.Position
	local fallbackWindow = nil
	local box = State.buildingAt(ppos)
	if box and box.house and box.windows then
		local spot = State.findWindowSpot(player, box)
		if spot then
			if math.random() < 0.82 then
				return spot
			end
			fallbackWindow = spot
		end
	end
	local treeSpot = State.findTreePeekPlacement(player, excludeTree)
	if treeSpot then
		-- Near the forest (or anywhere inside it) tree-peeking is the default.
		local chance = State.isNearForest(ppos) and 0.9 or 0.6
		if math.random() < chance then
			return treeSpot
		end
	end
	local watch = State.findWatchSpot(player)
	if watch then
		return watch
	end
	return fallbackWindow or treeSpot
end

State.spawnUnknownEntity = function(placement, target, source, now)
	if State.unknownEntity then
		return nil
	end
	now = now or os.clock()
	local cfg = State.UNKNOWN
	local model, smileParts = State.buildUnknownFigure(placement.baseCF, placement.pose, false)
	State.unknownNextId += 1
	local id = State.unknownNextId
	model:SetAttribute("UnknownEntity", true)
	model:SetAttribute("UnknownId", id)
	model.Parent = workspace
	local ent = {
		model = model,
		id = id,
		mode = placement.mode,
		pose = placement.pose,
		source = source or "check",
		position = Vector3.new(placement.baseCF.Position.X, 0, placement.baseCF.Position.Z),
		target = target,
		tree = placement.tree,
		homeCF = placement.baseCF,
		lastTreeCF = nil,
		smileParts = smileParts,
		smiling = false,
		spawnedAt = now,
		lookableAt = now + cfg.lookGrace,
		expireAt = now + ((source == "cave") and cfg.caveWatchLife or cfg.entityLifetime),
		nextTeleportAt = now + cfg.teleportMin + math.random() * (cfg.teleportMax - cfg.teleportMin),
		peek = 0,
		peekTarget = 0,
		peekNextAt = now + 0.05 + math.random() * 0.5,
	}
	State.unknownEntity = ent
	if math.random() < cfg.smileChanceAtSpawn then
		State.setUnknownSmile(ent, true, now)
	else
		ent.smileNextRollAt = now + cfg.smileRollEveryMin
			+ math.random() * (cfg.smileRollEveryMax - cfg.smileRollEveryMin)
	end
	return ent
end

State.vanishUnknown = function(reason)
	local ent = State.unknownEntity
	if not ent then
		return
	end
	State.unknownEntity = nil
	if ent.model then
		ent.model:Destroy()
	end
	local cfg = State.UNKNOWN
	State.unknownNextCheckAt = os.clock() + cfg.cooldownMin + math.random() * (cfg.cooldownMax - cfg.cooldownMin)
end

-- Silent teleport: the old figure is gone and an identical one blinks into a
-- new spot (another tree, another window, or somewhere else behind the
-- player). The new figure gets a new UnknownId so the client can report looks
-- on it again.
State.teleportUnknown = function(now)
	local ent = State.unknownEntity
	if not ent or ent.mode == "cave" or ent.mode == "behind" then
		return false
	end
	local target = ent.target
	if not (target and target.Parent and State.isUnknownPlayerEligible(target)) then
		target = State.pickUnknownTarget()
	end
	if not target then
		return false
	end
	local placement = State.pickStalkPlacement(target, ent.tree)
	if not placement then
		return false
	end
	local cfg = State.UNKNOWN
	local model, smileParts = State.buildUnknownFigure(placement.baseCF, placement.pose, false)
	State.unknownNextId += 1
	local id = State.unknownNextId
	model:SetAttribute("UnknownEntity", true)
	model:SetAttribute("UnknownId", id)
	local old = ent.model
	if old then
		old:Destroy()
	end
	model.Parent = workspace
	ent.model = model
	ent.id = id
	ent.mode = placement.mode
	ent.pose = placement.pose
	ent.target = target
	ent.tree = placement.tree
	ent.position = Vector3.new(placement.baseCF.Position.X, 0, placement.baseCF.Position.Z)
	ent.homeCF = placement.baseCF
	ent.lastTreeCF = nil
	ent.smileParts = smileParts
	ent.smiling = false
	ent.lookableAt = now + cfg.lookGrace
	ent.expireAt = now + 46
	ent.nextTeleportAt = now + cfg.teleportMin + math.random() * (cfg.teleportMax - cfg.teleportMin)
	ent.peek = 0
	ent.peekTarget = 0
	ent.peekNextAt = now + 0.05 + math.random() * 0.7
	if math.random() < cfg.smileChanceAtSpawn then
		State.setUnknownSmile(ent, true, now)
	else
		ent.smileHideAt = nil
		ent.smileNextRollAt = now + cfg.smileRollEveryMin
			+ math.random() * (cfg.smileRollEveryMax - cfg.smileRollEveryMin)
	end
	return true
end

-- "IT'S BEHIND YOU": reading this scrap only does something when UNKNOWN has
-- actually spawned (a night stalker is out there right now). Then there is an
-- 80% chance it is suddenly crouched right behind the reader at eye level; if
-- no UNKNOWN has actually spawned, the chance is 0% and nothing happens.
State.tryBehindYouGlimpse = function(player, now)
	-- Once per server session ("zombie town"): after it has actually happened
	-- the note never triggers it again for the rest of this session.
	if State.unknownBehindUsed then
		return false
	end
	local ent = State.unknownEntity
	if not ent or ent.source ~= "check" or ent.mode == "behind" then
		return false
	end
	if not State.isUnknownPlayerEligible(player) then
		return false
	end
	if math.random() >= State.UNKNOWN.behindYouChance then
		return false
	end
	if State.placeUnknownBehind(player, ent, now or os.clock()) then
		State.unknownBehindUsed = true
		return true
	end
	return false
end

-- Moves the stalker directly behind the reader in its bent ("peek") pose: its
-- head sits ~5-8 studs behind them at eye level, facing them. It stays until
-- they turn around and look straight at it (then it holds for a 0.35s glimpse
-- before disappearing) or for 9 seconds if they never turn around.
State.placeUnknownBehind = function(player, ent, now)
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local ppos = root.Position
	local look = root.CFrame.LookVector
	local lx, lz = look.X, look.Z
	local lm = math.sqrt(lx * lx + lz * lz)
	if lm < 0.1 then
		lx, lz = 0, 1
	else
		lx, lz = lx / lm, lz / lm
	end
	-- The bent figure's head is 5.55 studs in front of its root, so the root
	-- goes that much further behind the player.
	local gy = State.mysteryGroundY(ppos.X, ppos.Z)
	local chosen = nil
	for _, headBack in ipairs({ 4.8, 5.8, 6.8, 8.0 }) do
		local hx = ppos.X - lx * headBack
		local hz = ppos.Z - lz * headBack
		local rx = hx - lx * 5.55
		local rz = hz - lz * 5.55
		if rx > MAP.minX + 6 and rx < MAP.maxX - 6 and rz > MAP.minZ + 6 and rz < MAP.maxZ - 6
			and not State.buildingAt(Vector3.new(rx, 0, rz))
			and not insideBuilding(Vector3.new(rx, 0, rz)) then
			-- nothing solid (wall, car, barricade) straight behind the player
			-- between them and where the head will be
			local ray = RaycastParams.new()
			ray.FilterType = Enum.RaycastFilterType.Exclude
			ray.FilterDescendantsInstances = { ch }
			local hit = workspace:Raycast(
				Vector3.new(ppos.X, gy + 3.4, ppos.Z),
				Vector3.new(-lx, 0, -lz) * (headBack + 1.2),
				ray
			)
			local blocked = hit ~= nil
			if not blocked then
				local params = OverlapParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.MaxParts = 20
				local hits = workspace:GetPartBoundsInBox(CFrame.new(rx, 1.9, rz), Vector3.new(2.0, 3.2, 2.0), params)
				for _, part in ipairs(hits) do
					if part.CanCollide then
						blocked = true
						break
					end
				end
			end
			if not blocked then
				chosen = { rx = rx, rz = rz }
				break
			end
		end
	end
	if not chosen then
		return false
	end
	local baseCF = CFrame.lookAt(Vector3.new(chosen.rx, gy, chosen.rz), Vector3.new(ppos.X, gy, ppos.Z))
	local cfg = State.UNKNOWN
	local model, smileParts = State.buildUnknownFigure(baseCF, "peek", false)
	State.unknownNextId += 1
	local id = State.unknownNextId
	model:SetAttribute("UnknownEntity", true)
	model:SetAttribute("UnknownId", id)
	local old = ent.model
	if old then
		old:Destroy()
	end
	model.Parent = workspace
	ent.model = model
	ent.id = id
	ent.mode = "behind"
	ent.pose = "peek"
	ent.target = player
	ent.tree = nil
	ent.position = Vector3.new(chosen.rx, 0, chosen.rz)
	ent.homeCF = baseCF
	ent.lastTreeCF = nil
	ent.smileParts = smileParts
	ent.smiling = false
	ent.glimpseAt = nil
	ent.lookableAt = now + cfg.lookGrace
	ent.expireAt = now + cfg.behindLifetime
	ent.nextTeleportAt = now + 999
	ent.peek = 0
	ent.peekTarget = 0
	ent.peekNextAt = now + 999
	if math.random() < cfg.smileChanceAtSpawn then
		State.setUnknownSmile(ent, true, now)
	else
		ent.smileHideAt = nil
		ent.smileNextRollAt = now + cfg.smileRollEveryMin
			+ math.random() * (cfg.smileRollEveryMax - cfg.smileRollEveryMin)
	end
	return true
end

-- The client fires this the moment its camera is pointed straight at the
-- figure's head with a clear line of sight. The server re-checks range and
-- that the player is facing that way, then blinks the figure away silently.
State.onUnknownLook = function(player, entityId)
	local ent = State.unknownEntity
	if not ent or typeof(entityId) ~= "number" or entityId ~= ent.id then
		return
	end
	local now = os.clock()
	if now < ent.lookableAt then
		return
	end
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not root or playerInLobby(player) then
		return
	end
	local dx = ent.position.X - root.Position.X
	local dz = ent.position.Z - root.Position.Z
	local distSq = dx * dx + dz * dz
	if distSq > 150 * 150 then
		return
	end
	local look = root.CFrame.LookVector
	local lm = math.sqrt(look.X * look.X + look.Z * look.Z)
	if lm > 0.05 and distSq > 1 then
		local dot = (look.X * dx + look.Z * dz) / (lm * math.sqrt(distSq))
		if dot < 0.3 then
			return
		end
	end
	if ent.mode == "behind" then
		-- "IT'S BEHIND YOU": the first direct look starts a tiny 0.35s glimpse
		-- window; the figure holds still for it, then it is gone.
		if not ent.glimpseAt then
			ent.glimpseAt = now + State.UNKNOWN.behindGlimpseSeconds
		end
		return
	end
	State.vanishUnknown("looked")
end

State.updateUnknownEntity = function(now)
	local ent = State.unknownEntity
	if not ent then
		return
	end
	local cfg = State.UNKNOWN
	-- Night-only stalker: when day breaks it simply isn't there any more.
	if ent.source == "check" and State.phase ~= "night" then
		State.vanishUnknown("dawn")
		return
	end
	if now >= ent.expireAt then
		State.vanishUnknown("expired")
		return
	end
	-- Behind-you glimpse: once the player has looked straight at it, it stays
	-- for a tiny moment and then disappears.
	if ent.mode == "behind" and ent.glimpseAt and now >= ent.glimpseAt then
		State.vanishUnknown("glimpsed")
		return
	end

	-- While not looked at, it silently teleports to a new stalking spot.
	-- (Cave watchers and the behind-you glimpse never teleport.)
	if ent.mode ~= "cave" and ent.mode ~= "behind" and now >= ent.nextTeleportAt then
		ent.nextTeleportAt = now + 2.5
		if State.teleportUnknown(now) then
			return
		end
	end

	-- The smile only shows sometimes: it fades in for a few seconds, hides
	-- again, and stays off longer than it stays on.
	if ent.smiling then
		if now >= (ent.smileHideAt or 0) then
			State.setUnknownSmile(ent, false, now)
		end
	elseif now >= (ent.smileNextRollAt or 0) then
		if math.random() < cfg.smileRollChance then
			State.setUnknownSmile(ent, true, now)
		else
			ent.smileNextRollAt = now + cfg.smileRollEveryMin
				+ math.random() * (cfg.smileRollEveryMax - cfg.smileRollEveryMin)
		end
	end

	-- Tree peeking: slide out past one side of the trunk, stare at the player,
	-- slide back behind the trunk, then maybe out the other side.
	if ent.mode == "tree" and ent.tree and not ent.tree.removed and ent.model then
		local watched = ent.target
		if not (watched and watched.Parent and State.isUnknownPlayerEligible(watched)) then
			watched = nil
		end
		local root = watched and watched.Character and watched.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local tx, tz = ent.tree.x, ent.tree.z
			local dx, dz = root.Position.X - tx, root.Position.Z - tz
			local dist = math.sqrt(dx * dx + dz * dz)
			if dist > 1 then
				local ux, uz = dx / dist, dz / dist
				local vx, vz = -uz, ux
				if now >= (ent.peekNextAt or 0) then
					if ent.peekTarget == 0 then
						ent.peekTarget = math.random() < 0.5 and 1 or -1
						ent.peekNextAt = now + 1.3 + math.random() * 1.9
					else
						ent.peekTarget = 0
						ent.peekNextAt = now + 1.2 + math.random() * 1.8
					end
				end
				local diff = ent.peekTarget - ent.peek
				local maxStep = 2.6 * 0.15
				local moved = false
				if math.abs(diff) <= maxStep then
					if ent.peek ~= ent.peekTarget then
						ent.peek = ent.peekTarget
						moved = true
					end
				else
					ent.peek += (diff > 0 and maxStep or -maxStep)
					moved = true
				end
				local baseX = tx - ux * (ent.tree.half + 0.7)
				local baseZ = tz - uz * (ent.tree.half + 0.7)
				local lateral = ent.peek * (ent.tree.half + 0.75)
				local rx = baseX + vx * lateral
				local rz = baseZ + vz * lateral
				local gy = ent.homeCF.Position.Y
				local cf = CFrame.lookAt(Vector3.new(rx, gy, rz), Vector3.new(rx + ux, gy, rz + uz))
				if moved or not ent.lastTreeCF
					or (ent.lastTreeCF.Position - cf.Position).Magnitude > 0.03
					or ent.lastTreeCF.LookVector:Dot(cf.LookVector) < 0.9995 then
					ent.lastTreeCF = cf
					ent.model:PivotTo(cf)
					ent.position = Vector3.new(rx, 0, rz)
				end
			end
		end
	end
end

State.trySpawnUnknownFor = function(player)
	local placement = State.pickStalkPlacement(player)
	if not placement then
		return false
	end
	return State.spawnUnknownEntity(placement, player, "check", os.clock()) ~= nil
end

-- Eligible spawn check: only at night, never while one is already out, and
-- only when an eligible player is in town / a house / the forest. 5% chance.
State.updateUnknownSpawnCheck = function(now)
	local cfg = State.UNKNOWN
	local night = State.phase == "night"
	if night and not State.unknownWasNight then
		State.unknownNextCheckAt = math.max(State.unknownNextCheckAt, now + 18)
	end
	State.unknownWasNight = night
	if not night or State.unknownEntity then
		return
	end
	if now < State.unknownNextCheckAt then
		return
	end
	local target = State.pickUnknownTarget()
	if not target then
		State.unknownNextCheckAt = now + 4
		return
	end
	State.unknownNextCheckAt = now + cfg.checkInterval
	if math.random() >= cfg.spawnCheck then
		return
	end
	if not State.trySpawnUnknownFor(target) then
		State.unknownNextCheckAt = now + 7
	end
end
----------------------------------------------------------------
-- STRANGE FOOTPRINTS: huge charred clawed prints in short trails
----------------------------------------------------------------
-- cf sits on the ground with LookVector along the walking direction; side
-- (-1 / 1) offsets the print left / right of the trail centre line.
State.makeFootprint = function(parent, cf, side)
	local base = cf * CFrame.new((side or 1) * 0.74, 0, 0)
	local function printPart(name, size, offset, color, material, extraRot)
		return newPart({
			Name = name,
			Size = size,
			CFrame = base * CFrame.new(offset) * (extraRot or CFrame.new()),
			Color = color,
			Material = material,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, parent)
	end
	local charColor = Color3.fromRGB(13, 12, 15)
	-- wide scorched smudge underneath, then the giant pad, ember-red heel core
	-- and three long claw toes pointing forward
	printPart("PrintScorch", Vector3.new(1.6, 0.02, 2.5), Vector3.new(0, 0.012, -0.1), Color3.fromRGB(28, 23, 25), Enum.Material.Slate)
	printPart("PrintPad", Vector3.new(1.12, 0.07, 2.0), Vector3.new(0, 0.045, 0), charColor, Enum.Material.Slate)
	printPart("PrintHeel", Vector3.new(0.44, 0.016, 0.52), Vector3.new(0, 0.088, 0.42), Color3.fromRGB(98, 22, 18), Enum.Material.SmoothPlastic)
	printPart("PrintClawMid", Vector3.new(0.2, 0.066, 0.82), Vector3.new(0, 0.043, -1.16), charColor, Enum.Material.Slate)
	printPart("PrintClawL", Vector3.new(0.2, 0.066, 0.74), Vector3.new(-0.36, 0.043, -1.03), charColor, Enum.Material.Slate, CFrame.Angles(0, 0.26, 0))
	printPart("PrintClawR", Vector3.new(0.2, 0.066, 0.74), Vector3.new(0.36, 0.043, -1.03), charColor, Enum.Material.Slate, CFrame.Angles(0, -0.26, 0))
end

State.isTrailPointValid = function(x, z)
	if x < MAP.minX + 9 or x > MAP.maxX - 9 or z < MAP.minZ + 9 or z > MAP.maxZ - 9 then
		return false
	end
	if State.buildingAt(Vector3.new(x, 0, z)) then
		return false
	end
	for _, box in ipairs(State.buildings) do
		if x > box.minX - 1.6 and x < box.maxX + 1.6 and z > box.minZ - 1.6 and z < box.maxZ + 1.6 then
			return false
		end
	end
	if x > -197 and x < -135 and z > -235 and z < -191 then
		return false
	end
	return true
end

-- Plan one trail of 5-9 points: "building" ends outside an abandoned building,
-- "woods" ends at a tree in / on the edge of the north forest, "sudden" is a
-- short stretch that simply stops in the open.
State.planTrail = function(kind)
	local cfg = State.UNKNOWN
	local function linePoints(startX, startZ, targetX, targetZ, count, swayAmp, swayCycles, phase)
		local out = {}
		local dx, dz = targetX - startX, targetZ - startZ
		local len = math.sqrt(dx * dx + dz * dz)
		local px, pz = 0, 0
		if len > 1 then
			px, pz = -dz / len, dx / len
		end
		for index = 0, count - 1 do
			local t = index / (count - 1)
			local sway = math.sin(t * math.pi * swayCycles + phase) * swayAmp * math.sin(math.pi * t)
			local x = startX + dx * t + px * sway
			local z = startZ + dz * t + pz * sway
			if not State.isTrailPointValid(x, z) then
				return nil
			end
			table.insert(out, { x = x, z = z })
		end
		return out
	end

	if kind == "building" then
		for _ = 1, 14 do
			local box = State.buildings[math.random(#State.buildings)]
			local skip = State.hospitalCenter
				and math.abs(box.cx - State.hospitalCenter.X) < 2
				and math.abs(box.cz - State.hospitalCenter.Z) < 2
			if not skip then
				local halfW = (box.maxX - box.minX) * 0.5 - 1
				local halfD = (box.maxZ - box.minZ) * 0.5 - 1
				local side = math.random(4)
				local tx, tz, nx, nz
				if side == 1 then
					tx = box.cx + randRange(-halfW + 3, halfW - 3)
					tz = box.cz + halfD + 6.5
					nx, nz = 0, 1
				elseif side == 2 then
					tx = box.cx + randRange(-halfW + 3, halfW - 3)
					tz = box.cz - halfD - 6.5
					nx, nz = 0, -1
				elseif side == 3 then
					tx = box.cx + halfW + 6.5
					tz = box.cz + randRange(-halfD + 3, halfD - 3)
					nx, nz = 1, 0
				else
					tx = box.cx - halfW - 6.5
					tz = box.cz + randRange(-halfD + 3, halfD - 3)
					nx, nz = -1, 0
				end
				if State.isTrailPointValid(tx, tz) then
					local count = math.random(6, 9)
					local step = cfg.trailStep + math.random() * 0.8
					local awayAngle = math.atan2(nx, nz) + (math.random() * 2 - 1) * 0.6
					local startX = tx + math.sin(awayAngle) * (count - 1) * step
					local startZ = tz + math.cos(awayAngle) * (count - 1) * step
					local pts = linePoints(startX, startZ, tx, tz, count, randRange(1.4, 2.8), math.random(1, 2), math.random() * 3)
					if pts then
						return pts, "building"
					end
				end
			end
		end
	elseif kind == "woods" then
		local forestEdge = {}
		for _, tree in ipairs(State.forestTrees) do
			if not tree.removed and tree.z < 248 then
				table.insert(forestEdge, tree)
			end
		end
		for _ = 1, 16 do
			local targetX, targetZ
			if #forestEdge > 0 and math.random() < 0.65 then
				local tree = forestEdge[math.random(#forestEdge)]
				targetX = tree.x
				targetZ = tree.z - tree.half - 3.4
			elseif #State.treeSpots > 0 then
				local spot = State.treeSpots[math.random(#State.treeSpots)]
				targetX = spot.X + randRange(-1.5, 1.5)
				targetZ = spot.Y + randRange(-1.5, 1.5)
			else
				break
			end
			if State.isTrailPointValid(targetX, targetZ) then
				local count = math.random(6, 8)
				local step = cfg.trailStep + math.random() * 0.8
				local awayAngle = math.random() * math.pi * 2
				local startX = targetX + math.sin(awayAngle) * (count - 1) * step
				local startZ = targetZ + math.cos(awayAngle) * (count - 1) * step
				local pts = linePoints(startX, startZ, targetX, targetZ, count, randRange(1.4, 2.6), math.random(1, 2), math.random() * 3)
				if pts then
					return pts, "woods"
				end
			end
		end
	else
		for _ = 1, 16 do
			local sx = math.random(MAP.minX + 30, MAP.maxX - 30)
			local sz = math.random(MAP.minZ + 30, MAP.maxZ - 30)
			if State.isTrailPointValid(sx, sz) then
				local count = math.random(5, 7)
				local step = cfg.trailStep + math.random() * 0.6
				local heading = math.random() * math.pi * 2
				local pts = {}
				local x, z = sx, sz
				for _ = 1, count do
					if not State.isTrailPointValid(x, z) then
						break
					end
					table.insert(pts, { x = x, z = z })
					heading += (math.random() - 0.5) * 0.3
					x += math.sin(heading) * step
					z += math.cos(heading) * step
				end
				if #pts >= 5 then
					return pts, "sudden"
				end
			end
		end
	end
	return nil
end

State.spawnFootprintTrail = function(now)
	for _ = 1, 3 do
		local roll = math.random()
		local kind = roll < 0.4 and "building" or (roll < 0.72 and "woods" or "sudden")
		local pts, finalKind = State.planTrail(kind)
		if not pts and kind ~= "sudden" then
			pts, finalKind = State.planTrail("sudden")
		end
		if pts then
			local first = pts[1]
			local tooClose = false
			for _, other in ipairs(State.trails) do
				local startPt = other.prints[1]
				if startPt and (startPt.X - first.x) ^ 2 + (startPt.Z - first.z) ^ 2 < 24 * 24 then
					tooClose = true
					break
				end
			end
			if not tooClose then
				local model = Instance.new("Model")
				model.Name = "StrangeFootprints"
				local prints = {}
				for index, p in ipairs(pts) do
					local prev = pts[math.max(1, index - 1)]
					local nxt = pts[math.min(#pts, index + 1)]
					local dx = nxt.x - prev.x
					local dz = nxt.z - prev.z
					local len = math.sqrt(dx * dx + dz * dz)
					if len < 0.01 then
						dx, dz, len = 0, 1, 1
					end
					local gy = State.mysteryGroundY(p.x, p.z)
					local cf = CFrame.lookAt(Vector3.new(p.x, gy, p.z), Vector3.new(p.x + dx, gy, p.z + dz))
					State.makeFootprint(model, cf, (index % 2 == 0) and 1 or -1)
					table.insert(prints, Vector3.new(p.x, gy, p.z))
				end
				model.Parent = workspace
				table.insert(State.trails, {
					model = model,
					prints = prints,
					kind = finalKind,
					expireAt = now + State.UNKNOWN.trailLife,
					followers = {},
					rolled = {},
				})
				return true
			end
		end
	end
	return false
end

-- Called once per (trail, player) when they walk the whole trail in order.
-- This is the eligible footprint-following event: 2% chance the hidden cave
-- is now out there somewhere.
State.onTrailFollowed = function(player, trail)
	if State.unknownCave then
		return
	end
	if math.random() >= State.UNKNOWN.footprintChance then
		return
	end
	State.trySpawnUnknownCave(player, trail)
end

State.updateUnknownTrails = function(now)
	local cfg = State.UNKNOWN
	for index = #State.trails, 1, -1 do
		local trail = State.trails[index]
		if now >= trail.expireAt then
			if trail.model then
				trail.model:Destroy()
			end
			table.remove(State.trails, index)
		end
	end
	if now >= State.nextTrailAt then
		State.nextTrailAt = now + cfg.trailIntervalMin + math.random() * (cfg.trailIntervalMax - cfg.trailIntervalMin)
		if #State.trails < cfg.trailCap then
			State.spawnFootprintTrail(now)
		end
	end
	local radiusSq = cfg.followRadius * cfg.followRadius
	for _, trail in ipairs(State.trails) do
		local prints = trail.prints
		for _, player in ipairs(Players:GetPlayers()) do
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root and not playerInLobby(player) and root.Position.Y > -20 then
				local state = trail.followers[player]
				if not state then
					state = { index = 1, lastAt = 0, lastProgressAt = now }
					trail.followers[player] = state
				end
				-- The update loop itself only runs every 0.15s (never per frame); the
				-- 0.1s guard simply makes sure each loop tick checks the active trail.
				if now - state.lastAt >= 0.1 then
					state.lastAt = now
					if now - state.lastProgressAt > cfg.followMaxGap then
						state.index = 1
						state.lastProgressAt = now
					end
					local target = prints[state.index]
					if target then
						local dx = root.Position.X - target.X
						local dz = root.Position.Z - target.Z
						if dx * dx + dz * dz <= radiusSq then
							state.index += 1
							state.lastProgressAt = now
							if state.index > #prints then
								state.index = 1
								if not trail.rolled[player] then
									trail.rolled[player] = true
									State.onTrailFollowed(player, trail)
								end
							end
						end
					end
				end
			end
		end
	end
end

----------------------------------------------------------------
-- THE HIDDEN CAVE (only appears after a lucky footprint-following event)
----------------------------------------------------------------
State.isCaveGroundOk = function(x, z, margin)
	if x < MAP.minX + margin or x > MAP.maxX - margin or z < MAP.minZ + margin or z > MAP.maxZ - margin then
		return false
	end
	if x > -72 and x < 72 and z > -118 and z < -22 then
		return false
	end
	if z > 22 and z < 58 then
		return false
	end
	if z > 122 and z < 158 then
		return false
	end
	if math.abs(x) < 18 and z > -36 and z < 196 then
		return false
	end
	if x > -200 and x < -132 and z > -238 and z < -188 then
		return false
	end
	if z > 102 and z < 118 and math.abs(x) > 10 then
		return false
	end
	if x > 146 and x < 194 and z > 2 and z < 36 then
		return false
	end
	if x > -180 and x < -118 and z > 88 and z < 122 then
		return false
	end
	for _, box in ipairs(State.buildings) do
		if x > box.minX - margin and x < box.maxX + margin and z > box.minZ - margin and z < box.maxZ + margin then
			return false
		end
	end
	return true
end

State.findCavePlacement = function(trail)
	local function valid(cx, cz, dx, dz)
		local rx, rz = -dz, dx
		local samples = {
			{ 0, 0 }, { 5, 0 }, { 10, 0 }, { 15, 0 }, { 20, 0 },
			{ 10, 9 }, { 10, -9 }, { 18, 8 }, { 18, -8 },
			{ 3, 7.5 }, { 3, -7.5 }, { 0, 10.5 }, { 0, -10.5 },
		}
		for _, s in ipairs(samples) do
			local x = cx - dx * s[1] + rx * s[2]
			local z = cz - dz * s[1] + rz * s[2]
			if not State.isCaveGroundOk(x, z, 9) then
				return false
			end
		end
		local wx = cx + dx * 25 + rx * 6.5
		local wz = cz + dz * 25 + rz * 6.5
		if not State.isCaveGroundOk(wx, wz, 8) then
			return false
		end
		-- keep the cave and its watcher off the forest dirt trail
		if cz > 192 and math.abs(cx - State.forestPathX(cz)) < 12 then
			return false
		end
		if wz > 192 and wz < 366 and math.abs(wx - State.forestPathX(wz)) < 6 then
			return false
		end
		for _, tree in ipairs(State.forestTrees) do
			if not tree.removed then
				local dxw = tree.x - wx
				local dzw = tree.z - wz
				if dxw * dxw + dzw * dzw < 30 then
					return false
				end
			end
		end
		for _, pl in ipairs(Players:GetPlayers()) do
			local ch = pl.Character
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			if root then
				local dxp = root.Position.X - cx
				local dzp = root.Position.Z - cz
				if dxp * dxp + dzp * dzp < 45 * 45 then
					return false
				end
				local dxw = root.Position.X - wx
				local dzw = root.Position.Z - wz
				if dxw * dxw + dzw * dzw < 26 * 26 then
					return false
				end
			end
		end
		return true
	end

	-- 1) Prefer somewhere ahead of where the followed trail ended (the mouth
	-- faces back toward the trail, so walking on brings you toward it).
	if trail and trail.prints and #trail.prints >= 2 then
		local endPoint = trail.prints[#trail.prints]
		local prev = trail.prints[#trail.prints - 1]
		local fdx, fdz = endPoint.X - prev.X, endPoint.Z - prev.Z
		local flen = math.sqrt(fdx * fdx + fdz * fdz)
		if flen > 0.1 then
			fdx, fdz = fdx / flen, fdz / flen
			for _ = 1, 30 do
				local turn = (math.random() * 2 - 1) * 0.9
				local cs, sn = math.cos(turn), math.sin(turn)
				local tx = fdx * cs - fdz * sn
				local tz = fdx * sn + fdz * cs
				local dist = 36 + math.random() * 72
				local cx = endPoint.X + tx * dist
				local cz = endPoint.Z + tz * dist
				if valid(cx, cz, -tx, -tz) then
					return { cx = cx, cz = cz, dx = -tx, dz = -tz }
				end
			end
		end
	end

	-- 2) Any hidden zone: the north forest (most likely) or the quiet north-west
	-- / north-east woods behind the town.
	local zones = {
		{ minX = -214, maxX = 214, minZ = 220, maxZ = 344, forest = true },
		{ minX = -228, maxX = -84, minZ = -148, maxZ = -68 },
		{ minX = 78, maxX = 228, minZ = -148, maxZ = -46 },
	}
	for _ = 1, 90 do
		local zone = zones[math.random(3)]
		if math.random() < 0.6 then
			zone = zones[1]
		end
		local cx = randRange(zone.minX, zone.maxX)
		local cz = randRange(zone.minZ, zone.maxZ)
		local skip = zone.forest and math.abs(cx - State.forestPathX(cz)) < 14
		if not skip then
			local a
			if zone.forest then
				a = (math.random() * 2 - 1) * 0.7
			else
				a = math.atan2(zone.minX > 0 and -0.6 or 0.6, 0.8) + (math.random() * 2 - 1) * 0.5
			end
			local dx, dz = math.sin(a), math.cos(a)
			if valid(cx, cz, dx, dz) then
				return { cx = cx, cz = cz, dx = dx, dz = dz }
			end
		end
	end
	return nil
end

-- Builds the cave at (cx, cz) with its mouth facing (dx, dz). Local space:
-- +Z = deeper inside, -Z = outward, +X = right when looking out of the mouth.
State.buildUnknownCave = function(cx, cz, dx, dz)
	local rx, rz = -dz, dx
	local baseCF = CFrame.lookAt(Vector3.new(cx, 0, cz), Vector3.new(cx + dx, 0, cz + dz))
	local _, baseYaw = baseCF:ToOrientation()
	local wx = cx + dx * 25 + rx * 6.5
	local wz = cz + dz * 25 + rz * 6.5

	-- Clear the forest trees where the rock shell, exit corridor and watching
	-- spot go; the cave brings its own trees for the spot outside the mouth.
	for _, tree in ipairs(State.forestTrees) do
		if not tree.removed and tree.model then
			local tx = tree.x - cx
			local tz = tree.z - cz
			local inward = -(tx * dx + tz * dz)
			local lateral = -tx * dz + tz * dx
			local wdx = tree.x - wx
			local wdz = tree.z - wz
			local clear = (inward > -3.5 and inward < 24.5 and math.abs(lateral) < 13)
				or (inward > -15 and inward < 1 and math.abs(lateral) < 6.5)
				or (wdx * wdx + wdz * wdz < 36)
			if clear then
				tree.removed = true
				tree.model:Destroy()
			end
		end
	end

	local model = Instance.new("Model")
	model.Name = "HiddenCave"
	local rockColors = {
		Color3.fromRGB(46, 48, 54),
		Color3.fromRGB(56, 58, 64),
		Color3.fromRGB(40, 42, 47),
		Color3.fromRGB(64, 64, 68),
		Color3.fromRGB(50, 52, 56),
	}
	local function rnd(a, b)
		return a + math.random() * (b - a)
	end
	local function rock(lx, ly, lz, sx, sy, sz, colorIndex, rxTilt, ryYaw, rzTilt)
		return newPart({
			Name = "CaveRock",
			Size = Vector3.new(sx, sy, sz),
			CFrame = baseCF * CFrame.new(lx, ly, lz) * CFrame.Angles(rxTilt or 0, ryYaw or 0, rzTilt or 0),
			Color = rockColors[((colorIndex or 1) - 1) % #rockColors + 1],
			Material = Enum.Material.Slate,
			CanCollide = true,
			CanQuery = true,
		}, model)
	end

	-- Dark dirt floor (prints and notes sit on top of it at y ~0.08)
	local floorPart = newPart({
		Name = "CaveFloor",
		Size = Vector3.new(17.6, 0.1, 23.4),
		CFrame = baseCF * CFrame.new(0, 0.03, 10.1),
		Color = Color3.fromRGB(30, 27, 25),
		Material = Enum.Material.Slate,
		CanCollide = true,
		CanQuery = true,
	}, model)

	-- Tunnel walls (keep tilts small so the walls stay where the layout says)
	for _, side in ipairs({ -1, 1 }) do
		rock(side * 4.3, 3.9, 4.3, 2.0, 8.6, 9.8, 1 + (side > 0 and 1 or 0), rnd(-0.02, 0.02), rnd(-0.03, 0.03), rnd(-0.02, 0.02))
		rock(side * 5.2, 2.4, -0.6, 3.4, 5.4, 3.0, 2, 0.06, side * 0.18, side * -0.05)
	end
	-- Chamber side walls (inner faces at about lx +-7.25)
	for _, side in ipairs({ -1, 1 }) do
		for index, lz in ipairs({ 11.4, 15.0, 18.6 }) do
			rock(side * 8.4, 5.2, lz, 2.3, 11.6, 5.3, 1 + index + (side > 0 and 1 or 0), rnd(-0.015, 0.015), rnd(-0.03, 0.03), rnd(-0.02, 0.02))
		end
	end
	-- Back wall
	rock(0, 5.6, 21.6, 19.0, 12.2, 2.8, 3, 0.015, 0.01, 0)
	rock(-6.6, 5.2, 21.1, 5.6, 11.2, 2.6, 2, 0.02, 0.22, 0.03)
	rock(6.6, 5.2, 21.1, 5.6, 11.2, 2.6, 4, -0.02, -0.22, -0.03)
	-- Front wall beside the tunnel mouth
	for _, side in ipairs({ -1, 1 }) do
		rock(side * 6.35, 5.4, 1.2, 6.2, 10.8, 2.6, 1, 0, rnd(-0.04, 0.04), side * 0.03)
	end
	rock(0, 10.3, 1.1, 15.6, 6.4, 2.8, 3, 0.03, 0.02, 0) -- lintel over the mouth
	-- Tunnel roof + chamber roof slabs
	rock(0, 8.5, 4.8, 11.5, 2.5, 11.6, 2, 0.04, 0.03, 0.02)
	for _, lx in ipairs({ -4.3, 4.3 }) do
		for _, lz in ipairs({ 10.4, 14.6, 18.8 }) do
			rock(lx, 11.3, lz, 9.2, 2.8, 5.0, 2 + (math.random() < 0.5 and 1 or 0), rnd(-0.04, 0.04), rnd(-0.08, 0.08), rnd(-0.03, 0.03))
		end
	end
	-- Mound: big tilted boulders piled on top of the roof slabs (kept high and
	-- shallow so none of them can dip through the ceiling into the chamber)
	for index = 1, 9 do
		rock(rnd(-9, 9), 15.8 + rnd(0.2, 2.0), rnd(2, 21), rnd(6.2, 10), rnd(3.6, 5.2), rnd(5.5, 8.5), index, rnd(-0.2, 0.2), rnd(-0.6, 0.6), rnd(-0.16, 0.16))
	end
	for _, side in ipairs({ -1, 1 }) do
		for _, lz in ipairs({ 6.5, 13, 19.5 }) do
			rock(side * rnd(10.8, 11.8), rnd(2.6, 4.2), lz + rnd(-1, 1), rnd(5.5, 7.5), rnd(5.5, 7.5), rnd(5.5, 7.5), 4, rnd(-0.4, 0.4), rnd(0, 1.5), rnd(-0.4, 0.4))
		end
	end
	rock(-7.8, 1.8, -1.4, 4.6, 4.4, 4.2, 3, 0.12, 0.5, -0.1)
	rock(8.0, 1.5, -1.8, 4.2, 3.8, 4.0, 2, -0.1, -0.4, 0.14)

	-- Strange markings (dull red glowing glyphs + pale chalk tallies)
	local redMark = Color3.fromRGB(150, 30, 24)
	local paleMark = Color3.fromRGB(176, 164, 144)
	local function mark(lx, ly, lz, sx, sy, sz, color, rxTilt, ryYaw, rzTilt)
		return newPart({
			Name = "CaveMarking",
			Size = Vector3.new(sx, sy, sz),
			CFrame = baseCF * CFrame.new(lx, ly, lz) * CFrame.Angles(rxTilt or 0, ryYaw or 0, rzTilt or 0),
			Color = color,
			Material = color == paleMark and Enum.Material.SmoothPlastic or Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, model)
	end
	-- Back wall: a huge eye-like glyph
	mark(0, 6.95, 20.0, 1.7, 0.16, 0.06, redMark, 0, 0, 0)
	mark(-1.5, 6.62, 20.0, 2.0, 0.15, 0.06, redMark, 0, 0, 0.36)
	mark(1.5, 6.62, 20.0, 2.0, 0.15, 0.06, redMark, 0, 0, -0.36)
	mark(0, 4.6, 20.0, 1.7, 0.16, 0.06, redMark, 0, 0, 0)
	mark(-1.5, 4.93, 20.0, 2.0, 0.15, 0.06, redMark, 0, 0, -0.36)
	mark(1.5, 4.93, 20.0, 2.0, 0.15, 0.06, redMark, 0, 0, 0.36)
	mark(0, 5.78, 20.0, 0.22, 2.5, 0.07, redMark, 0, 0, 0)
	for ray = 0, 6 do
		local ang = ray / 7 * math.pi * 2 + 0.35
		mark(math.cos(ang) * 2.55, 5.78 + math.sin(ang) * 2.1, 20.0, 0.12, 0.95, 0.05, redMark, 0, 0, ang - math.pi / 2)
	end
	-- Left wall: tallies scratched into the rock (nine, then seven)
	for i = 0, 8 do
		mark(-7.08, 4.9, 14.2 + i * 0.42, 0.05, 1.35, 0.15, paleMark, 0, 0, 0)
	end
	mark(-7.06, 4.9, 15.88, 0.05, 0.15, 4.3, paleMark, 0.6, 0, 0)
	for i = 0, 6 do
		mark(-7.08, 2.8, 14.4 + i * 0.42, 0.05, 1.25, 0.15, paleMark, 0, 0, 0)
	end
	mark(-7.06, 2.8, 15.66, 0.05, 0.15, 3.6, paleMark, 0.55, 0, 0)
	-- Right wall: a spiral wheel of red ticks
	for i = 0, 9 do
		local ang = i / 10 * math.pi * 2
		mark(7.08, 5.5 + math.sin(ang) * 1.7, 15.5 + math.cos(ang) * 1.7, 0.05, 0.16, 0.62, redMark, -ang, 0, 0)
	end
	for i = 0, 5 do
		local ang = i / 6 * math.pi * 2 + 0.5
		mark(7.08, 5.5 + math.sin(ang) * 0.85, 15.5 + math.cos(ang) * 0.85, 0.05, 0.14, 0.5, redMark, -ang + 0.5, 0, 0)
	end
	mark(7.08, 5.5, 15.5, 0.06, 0.34, 0.34, redMark, 0, 0, 0)
	-- Tunnel walls: three long claw scratches on each side
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 2 do
			mark(side * 3.2, 3.9, 3.1 + i * 0.55, 0.05, 0.12, 1.3, paleMark, 0.55, 0, 0)
		end
	end
	-- One very faint red glow by the eye glyph (never leaves the chamber)
	local glowPart = newPart({
		Name = "CaveGlyphGlow",
		Size = Vector3.new(0.3, 0.3, 0.3),
		CFrame = baseCF * CFrame.new(0, 5.6, 18.4),
		Color = redMark,
		Material = Enum.Material.Neon,
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, model)
	local glyphLight = Instance.new("PointLight")
	glyphLight.Color = Color3.fromRGB(190, 46, 32)
	glyphLight.Brightness = 0.6
	glyphLight.Range = 11
	glyphLight.Parent = glowPart

	-- Strange footprints leading in from the tunnel into the chamber
	for index, p in ipairs({ { 2.4 }, { 5.2 }, { 8.2 }, { 11.2 }, { 14.0 }, { 16.6 } }) do
		local cf = baseCF * CFrame.new(0, 0.08, p[1]) * CFrame.Angles(0, math.pi, 0)
		State.makeFootprint(model, cf, (index % 2 == 0) and 1 or -1)
	end

	-- Additional notes inside the chamber
	local noteSpots = {
		{ "note_cave_1", -4.7, 12.2, 0.6 },
		{ "note_cave_2", 4.5, 15.7, -0.5 },
		{ "note_cave_3", -3.1, 18.3, 0.25 },
		{ "note_cave_4", 5.3, 10.6, 1.1 },
	}
	for _, spot in ipairs(noteSpots) do
		local world = baseCF * Vector3.new(spot[2], 0.108, spot[3])
		State.addNote(spot[1], world.X, world.Y, world.Z, baseYaw + spot[4] + math.pi, model)
	end

	-- Trees outside the cave, including a pair flanking the watching spot
	local treeSpots = {
		{ -9.8, 2.5 }, { 9.6, 3.5 }, { -7.8, 10 }, { 9.2, 11 }, { -10.5, 17 },
		{ 3.3, 24.6 }, { 9.9, 25.4 }, { 6.6, 29.8 }, { -5.5, 26 }, { 12.8, 19 },
		{ 12.4, 7.5 }, { -13.5, 12 },
	}
	for _, spot in ipairs(treeSpots) do
		local world = baseCF * Vector3.new(spot[1], 0, -spot[2])
		if world.X > MAP.minX + 8 and world.X < MAP.maxX - 8 and world.Z > MAP.minZ + 8 and world.Z < MAP.maxZ - 8 then
			State.makeForestTree(world.X, world.Z)
		end
	end

	model:SetAttribute("UnknownCave", true)
	model:SetAttribute("CaveX", cx)
	model:SetAttribute("CaveZ", cz)
	model:SetAttribute("CaveDirX", dx)
	model:SetAttribute("CaveDirZ", dz)
	model:SetAttribute("CaveDepth", 21)
	model:SetAttribute("CaveHalfWidth", 8.3)
	model.PrimaryPart = floorPart
	model.Parent = workspace

	State.unknownCave = {
		model = model,
		cx = cx, cz = cz, dx = dx, dz = dz, rx = rx, rz = rz,
		watchX = wx, watchZ = wz,
		wasInside = {},
		lastEncounterAt = {},
		builtAt = os.clock(),
	}
	return State.unknownCave
end

State.caveContains = function(cave, position)
	if position.Y < -1 or position.Y > 11.5 then
		return false
	end
	local px = position.X - cave.cx
	local pz = position.Z - cave.cz
	local inward = -(px * cave.dx + pz * cave.dz)
	if inward < -0.6 or inward > 20.8 then
		return false
	end
	local lateral = -px * cave.dz + pz * cave.dx
	return math.abs(lateral) < 8.3
end

State.trySpawnUnknownCave = function(player, trail)
	if State.unknownCave then
		return false -- only one hidden cave per server
	end
	local placement = State.findCavePlacement(trail)
	if not placement then
		return false
	end
	State.buildUnknownCave(placement.cx, placement.cz, placement.dx, placement.dz)
	return true
end

-- Watching the cave exit: once a player who was inside steps back out, the
-- figure is suddenly standing between the trees outside (no message, no sound).
State.updateUnknownCave = function(now)
	local cave = State.unknownCave
	if not cave then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 and root and not playerInLobby(player) then
			local pos = root.Position
			if State.caveContains(cave, pos) then
				if not cave.wasInside[player] then
					cave.wasInside[player] = true
					if State.trackStat then
						State.trackStat(player, "cave", 1)
					end
				end
			elseif cave.wasInside[player] then
				cave.wasInside[player] = nil
				local px = pos.X - cave.cx
				local pz = pos.Z - cave.cz
				local outward = px * cave.dx + pz * cave.dz
				local lateral = -px * cave.dz + pz * cave.dx
				if outward > -5 and outward < 26 and math.abs(lateral) < 24 then
					if now - (cave.lastEncounterAt[player] or -1000) > 30 then
						-- The cave moment takes priority over a distant night stalker.
						local existing = State.unknownEntity
						local canPlace = not existing
						if existing and existing.source == "check" then
							local ex = existing.position.X - cave.watchX
							local ez = existing.position.Z - cave.watchZ
							if ex * ex + ez * ez > 50 * 50 then
								State.vanishUnknown("cave-priority")
								canPlace = true
							end
						end
						if canPlace then
							cave.lastEncounterAt[player] = now
							local baseCF = CFrame.lookAt(
								Vector3.new(cave.watchX, 0, cave.watchZ),
								Vector3.new(pos.X, 0, pos.Z)
							)
							State.spawnUnknownEntity({ mode = "cave", pose = "stand", baseCF = baseCF }, player, "cave", now)
						end
					end
				end
			end
		end
	end
end

-- Client -> server: "look" (camera is directly on the figure with clear line of
-- sight) and "closeNote" (put the paper away).
task.spawn(function(unknownEvent)
	unknownEvent.Name = "UnknownAction"
	unknownEvent.Parent = ReplicatedStorage
	unknownEvent.OnServerEvent:Connect(function(player, action, arg)
		local now = os.clock()
		if now - (State.unknownActionAt[player] or 0) < 0.04 then
			return
		end
		State.unknownActionAt[player] = now
		if action == "look" then
			State.onUnknownLook(player, arg)
		elseif action == "closeNote" then
			State.closeNote(player)
		end
	end)
end, Instance.new("RemoteEvent"))

-- One lightweight loop (every 0.15s) drives the whole mystery system:
-- entity expiry / smile / tree peeking / teleporting, footprint trail timers
-- and follow checks, cave exit watchers and the nightly 5% spawn check.
task.spawn(function()
	task.wait(9)
	while true do
		task.wait(0.15)
		local now = os.clock()
		State.updateUnknownEntity(now)
		State.updateUnknownTrails(now)
		State.updateUnknownCave(now)
		State.updateUnknownSpawnCheck(now)
	end
end)
----------------------------------------------------------------
-- MELEE + THROWABLES: axe / bat / spiked bat, shuriken / daggers / molotov
----------------------------------------------------------------
-- Melee weapons are used by shoot() -> State.meleeAttack: one swing hits the
-- closest zombies inside a forward arc (up to maxTargets) and leaves a quick
-- pale crescent visual. Throwables are used by shoot() -> State.throwWeapon:
-- every throw spends one charge from State.throwAmmo[player][weaponId] (set
-- from weapon.ammo when picked up; re-taking a rack refills it). Shurikens
-- pierce two zombies, daggers hit one hard, molotovs arc and leave a burning
-- pool on the ground.
State.getThrowAmmo = function(player, weaponId)
	local bag = State.throwAmmo[player]
	return (bag and bag[weaponId]) or 0
end

State.setThrowAmmo = function(player, weaponId, count)
	local bag = State.throwAmmo[player]
	if not bag then
		bag = {}
		State.throwAmmo[player] = bag
	end
	bag[weaponId] = count
end

State.clearThrowAmmo = function(player, weaponId)
	local bag = State.throwAmmo[player]
	if bag then
		bag[weaponId] = nil
	end
end

-- Removes a spent throwable from the loadout and equips the best remaining
-- item (or the pistol if nothing is left).
State.removeEmptyThrowable = function(player, weaponId)
	local loadout = State.loadout[player]
	if not loadout then
		return
	end
	local removedIndex = nil
	for index = #loadout, 1, -1 do
		if loadout[index] == weaponId then
			removedIndex = index
			table.remove(loadout, index)
		end
	end
	if not removedIndex then
		return
	end
	State.clearThrowAmmo(player, weaponId)
	if #loadout == 0 then
		table.insert(loadout, "pistol")
	end
	if State.weapon[player] == weaponId then
		-- Fall back to the neighbouring slot, never jump to the "best" weapon.
		local nextId = loadout[math.min(removedIndex, #loadout)]
		State.weapon[player] = nextId
		equipWeapon(player, nextId)
	end
end

-- Hold the weapon in loadout slot 1-9 (number keys; the client sends the slot).
State.equipSlot = function(player, slotIndex)
	local loadout = State.loadout[player]
	if not loadout or #loadout == 0 then
		return
	end
	local index = math.floor(tonumber(slotIndex) or 0)
	if index < 1 or index > #loadout then
		notify(player, "NO WEAPON IN SLOT " .. math.max(1, index) .. " - YOU CARRY " .. #loadout)
		return
	end
	local weaponId = loadout[index]
	if State.weapon[player] == weaponId then
		return
	end
	State.weapon[player] = weaponId
	equipWeapon(player, weaponId)
	local weapon = WEAPON_BY_ID[weaponId]
	notify(player, "EQUIPPED " .. (weapon and weapon.name or weaponId) .. " (" .. index .. "/" .. #loadout .. ")")
end

-- Drop the weapon in your hands onto the ground (G / mobile DROP). Never lets
-- you drop your only weapon, so you always have something to fight with.
State.dropEquippedWeapon = function(player)
	local loadout = State.loadout[player]
	if not loadout then
		return
	end
	local weaponId = State.weapon[player] or loadout[1]
	local index = nil
	for position, id in ipairs(loadout) do
		if id == weaponId then
			index = position
			break
		end
	end
	if not index then
		return
	end
	if #loadout <= 1 then
		notify(player, "CAN'T DROP YOUR ONLY WEAPON")
		return
	end
	if State.clearThrowAmmo then
		State.clearThrowAmmo(player, weaponId)
	end
	table.remove(loadout, index)
	dropWeaponPickup(weaponId, player)
	local nextId = loadout[math.min(index, #loadout)]
	State.weapon[player] = nextId
	equipWeapon(player, nextId)
	local droppedDef = WEAPON_BY_ID[weaponId]
	local nextDef = WEAPON_BY_ID[nextId]
	notify(player, "DROPPED " .. (droppedDef and droppedDef.name or weaponId) .. " - NOW HOLDING " .. (nextDef and nextDef.name or nextId))
	SFX.atPlayer(player, "coin", 0.4)
end

-- One melee swing: everything inside a cone (weapon.arcDeg half-angle) and
-- within weapon.range of the player gets hit, closest first.
State.meleeAttack = function(player, weapon, origin, direction, dmgMult)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local rx, rz = root.Position.X, root.Position.Z
	local dx, dz = direction.X, direction.Z
	local dm = math.sqrt(dx * dx + dz * dz)
	if dm < 0.01 then
		dx, dz = root.CFrame.LookVector.X, root.CFrame.LookVector.Z
		dm = math.sqrt(dx * dx + dz * dz)
	end
	if dm < 0.01 then
		dx, dz, dm = 0, 1, 1
	end
	dx, dz = dx / dm, dz / dm

	local range = weapon.range or 7
	local arcCos = math.cos(math.rad(weapon.arcDeg or 55))
	local maxTargets = math.max(1, weapon.maxTargets or 2)
	local hits = {}
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead then
			local zpos = zombie.model:GetPivot().Position
			local zx, zz = zpos.X - rx, zpos.Z - rz
			local d = math.sqrt(zx * zx + zz * zz)
			if d <= range + 1.2 and math.abs(zpos.Y - origin.Y) < 7.5 then
				if d < 0.6 or ((zx * dx + zz * dz) / d) >= arcCos then
					table.insert(hits, { zombie = zombie, d = d })
				end
			end
		end
	end
	table.sort(hits, function(a, b)
		return a.d < b.d
	end)
	local hitCount = 0
	for _, entry in ipairs(hits) do
		if hitCount >= maxTargets then
			break
		end
		local zombie = entry.zombie
		if not zombie.dead then
			hitCount += 1
			damageZombie(zombie, weapon.damage * dmgMult, player, false, "melee")
			if weapon.burn and State.igniteZombie and not zombie.dead then
				State.igniteZombie(zombie, player, weapon.burn, weapon.burnSeconds or 3)
			end
		end
	end

	-- Quick pale swing crescent in front of the player (shared by everyone).
	local swing = Instance.new("Model")
	swing.Name = "MeleeSwing"
	local cy = math.max(origin.Y - 0.8, 0.9)
	local cf = CFrame.lookAt(Vector3.new(origin.X, cy, origin.Z), Vector3.new(origin.X + dx, cy, origin.Z + dz))
	for _, angle in ipairs({ -0.42, 0, 0.42 }) do
		local dist = range * (angle == 0 and 0.56 or 0.5)
		local bar = newPart({
			Name = "SwingArc",
			Size = Vector3.new(0.22, 0.16, range * 0.76),
			CFrame = cf * CFrame.new(-math.sin(angle) * dist, 0, -math.cos(angle) * dist) * CFrame.Angles(0, angle, 0),
			Color = Color3.fromRGB(240, 244, 250),
			Material = Enum.Material.Neon,
			Transparency = 0.25,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, swing)
		TweenService:Create(bar, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
			Transparency = 1,
			Size = Vector3.new(0.06, 0.06, range * 0.7),
		}):Play()
	end
	swing.Parent = workspace
	task.delay(0.2, function()
		swing:Destroy()
	end)
end

-- One throw: spends a charge, launches a projectile and (when the last charge
-- is used) removes the throwable from the loadout.
State.throwWeapon = function(player, weapon, origin, direction, dmgMult, now, aimDistance)
	local ammo = State.getThrowAmmo(player, weapon.id)
	if ammo <= 0 then
		notify(player, "OUT OF " .. weapon.name)
		State.removeEmptyThrowable(player, weapon.id)
		return
	end
	ammo -= 1
	State.setThrowAmmo(player, weapon.id, ammo)
	SFX.gun(player, weapon)

	local ptype = weapon.throwType or "shuriken"
	local speed = weapon.projectileSpeed or 90
	local gravity = weapon.gravity or 0
	local start = origin + direction * 1.4
	local velocity
	if gravity > 0 then
		-- Lobbed throw (molotov): pick a launch velocity that brings the
		-- bottle down on the aimed spot.
		local dist = math.clamp(aimDistance or 20, 8, 52)
		local flatX, flatZ = direction.X * dist, direction.Z * dist
		local flatDist = math.sqrt(flatX * flatX + flatZ * flatZ)
		if flatDist < 2 then
			velocity = Vector3.new(direction.X * speed, speed * 0.5, direction.Z * speed)
		else
			local flight = flatDist / speed
			local dy = direction.Y * dist
			local vy = (dy + 0.5 * gravity * flight * flight) / flight
			velocity = Vector3.new(flatX / flight, vy, flatZ / flight)
		end
	else
		velocity = direction * speed
	end

	local isMolotov = ptype == "molotov"
	local isDagger = ptype == "dagger"
	local projSize
	if ptype == "shuriken" then
		projSize = Vector3.new(0.85, 0.08, 0.85)
	elseif isDagger then
		projSize = Vector3.new(0.1, 0.16, 1.15)
	else
		projSize = Vector3.new(0.34, 0.38, 0.72)
	end
	local proj = newPart({
		Name = isMolotov and "MolotovBottle" or (isDagger and "ThrownKnife" or "ThrownShuriken"),
		Size = projSize,
		CFrame = CFrame.lookAt(start, start + velocity),
		Color = isMolotov and Color3.fromRGB(96, 128, 98) or Color3.fromRGB(204, 212, 226),
		Material = isMolotov and Enum.Material.Glass or Enum.Material.Neon,
		Transparency = isMolotov and 0 or 0.1,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)
	if isMolotov then
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 150, 60)
		glow.Brightness = 2.2
		glow.Range = 12
		glow.Parent = proj
	end

	local ch = player.Character
	local excluded = {}
	if ch then
		table.insert(excluded, ch)
	end
	local pierceLeft = math.max(1, weapon.pierce or 1)
	local pos = start
	local life = 0
	local maxLife = isMolotov and 4 or 2.0
	local stepTime = 0.035
	local spin = 0

	task.spawn(function()
		while proj.Parent and life < maxLife do
			if gravity > 0 then
				velocity = Vector3.new(velocity.X, velocity.Y - gravity * stepTime, velocity.Z)
			end
			local step = velocity * stepTime
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = excluded
			local result = workspace:Raycast(pos, step, params)
			local hitPoint = nil
			local hitZombie = nil
			if result then
				hitPoint = result.Position
				local hitModel = result.Instance:FindFirstAncestorOfClass("Model")
				hitZombie = hitModel and State.zombieByModel[hitModel] or nil
			end
			if hitPoint then
				if isMolotov then
					proj:Destroy()
					State.spawnMolotovFire(hitPoint, player, weapon, dmgMult)
					if hitZombie and not hitZombie.dead then
						damageZombie(hitZombie, weapon.damage * dmgMult, player, false, "throw")
					end
					break
				end
				if hitZombie and not hitZombie.dead then
					damageZombie(hitZombie, weapon.damage * dmgMult, player, false, "throw")
					if weapon.burn and State.igniteZombie and not hitZombie.dead then
						State.igniteZombie(hitZombie, player, weapon.burn, weapon.burnSeconds or 3)
					end
					pierceLeft -= 1
					if pierceLeft > 0 then
						-- shurikens keep flying through the zombie
						table.insert(excluded, hitZombie.model)
						pos = hitPoint + step.Unit * 1.2
						hitPoint = nil
					end
				end
				if hitPoint then
					-- embedded in a wall or zombie: tiny hit flash then gone
					local flash = newPart({
						Name = "ThrowHit",
						Size = Vector3.new(0.5, 0.5, 0.5),
						CFrame = CFrame.new(hitPoint),
						Shape = Enum.PartType.Ball,
						Color = Color3.fromRGB(230, 236, 250),
						Material = Enum.Material.Neon,
						Transparency = 0.2,
						CanCollide = false,
						CanQuery = false,
						CastShadow = false,
					}, workspace)
					TweenService:Create(flash, TweenInfo.new(0.15), { Transparency = 1, Size = Vector3.new(1.3, 1.3, 1.3) }):Play()
					task.delay(0.2, function()
						flash:Destroy()
					end)
					proj:Destroy()
					break
				end
			end
			pos += step
			spin += stepTime * 26
			local dirForLook = velocity.Magnitude > 0.1 and velocity or step
			if ptype == "shuriken" then
				proj.CFrame = CFrame.lookAt(pos, pos + dirForLook) * CFrame.Angles(0, 0, spin)
			else
				proj.CFrame = CFrame.lookAt(pos, pos + dirForLook)
			end
			life += stepTime
			task.wait(stepTime)
		end
		if proj.Parent then
			if isMolotov then
				State.spawnMolotovFire(proj.Position, player, weapon, dmgMult)
			end
			proj:Destroy()
		end
	end)

	if ammo <= 0 then
		notify(player, "LAST " .. weapon.name .. " THROWN")
		State.removeEmptyThrowable(player, weapon.id)
	end
end

-- Molotov impact: a few seconds of burning ground that scorches every zombie
-- inside the radius (ticks every 0.5s) and sets them smouldering.
State.spawnMolotovFire = function(position, owner, weapon, dmgMult)
	local now = os.clock()
	local radius = weapon.blastRadius or 7.5
	local groundParams = RaycastParams.new()
	groundParams.FilterType = Enum.RaycastFilterType.Exclude
	local ownerChar = owner and owner.Character
	groundParams.FilterDescendantsInstances = ownerChar and { ownerChar } or {}
	local hit = workspace:Raycast(position + Vector3.new(0, 1.5, 0), Vector3.new(0, -14, 0), groundParams)
	local gy = hit and (hit.Position.Y + 0.07) or (position.Y + 0.07)

	local model = Instance.new("Model")
	model.Name = "MolotovFire"
	local base = newPart({
		Name = "FireGlow",
		Size = Vector3.new(radius * 1.45, 0.16, radius * 1.45),
		CFrame = CFrame.new(position.X, gy, position.Z),
		Shape = Enum.PartType.Ball,
		Color = Color3.fromRGB(255, 128, 40),
		Material = Enum.Material.Neon,
		Transparency = 0.35,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, model)
	local flames = {}
	for index = 1, 9 do
		local ang = index / 9 * math.pi * 2 + math.random() * 0.5
		local r = (index == 1) and 0 or (0.3 + math.random() * 0.55) * radius * 0.72
		local h = 1.6 + math.random() * 1.8
		local flame = newPart({
			Name = "Flame",
			Size = Vector3.new(0.55, h, 0.55),
			CFrame = CFrame.new(position.X + math.cos(ang) * r, gy + h * 0.45, position.Z + math.sin(ang) * r),
			Color = index % 2 == 0 and Color3.fromRGB(255, 150, 50) or Color3.fromRGB(255, 205, 90),
			Material = Enum.Material.Neon,
			Transparency = 0.15,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, model)
		table.insert(flames, { part = flame, seed = math.random() * 6.28, baseY = gy + h * 0.45, h = h })
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 150, 60)
	light.Brightness = 2.6
	light.Range = 22
	light.Parent = base
	model.PrimaryPart = base
	model.Parent = workspace
	SFX.explosion(Vector3.new(position.X, gy + 0.5, position.Z), 4)

	-- Rain and thunderstorms douse outdoor Molotov pools: their lifetime is cut
	-- to 65% (5s -> 3.25s). Clear, fog and ash fall leave fires alone, and pools
	-- lit underground (B7 bunker, hidden cave) are out of the rain.
	local poolLife = weapon.poolSeconds or 5
	if gy > -10 then
		poolLife *= (State.weatherFireLifeMul and State.weatherFireLifeMul()) or 1
	end
	table.insert(State.molotovFires, {
		position = Vector3.new(position.X, gy, position.Z),
		radius = radius,
		untilTime = now + poolLife,
		nextTick = now + 0.25,
		owner = owner,
		dps = (weapon.poolDps or 16) * dmgMult,
		model = model,
		base = base,
		flames = flames,
		light = light,
	})
	-- Cap simultaneous pools (oldest burns out early if there are too many).
	while #State.molotovFires > 6 do
		local old = table.remove(State.molotovFires, 1)
		if old and old.model then
			old.model:Destroy()
		end
	end
end

-- Fire pool update loop: damage every 0.5s, flicker the flames, burn out.
task.spawn(function()
	while true do
		task.wait(0.25)
		local now = os.clock()
		for index = #State.molotovFires, 1, -1 do
			local fire = State.molotovFires[index]
			local remaining = fire.untilTime - now
			if remaining <= 0 then
				if fire.model then
					fire.model:Destroy()
				end
				table.remove(State.molotovFires, index)
			else
				if now >= fire.nextTick then
					fire.nextTick = now + 0.5
					local radiusSq = fire.radius * fire.radius
					for _, zombie in ipairs(State.zombies) do
						if not zombie.dead then
							local zpos = zombie.model:GetPivot().Position
							local dx, dz = zpos.X - fire.position.X, zpos.Z - fire.position.Z
							if dx * dx + dz * dz <= radiusSq and math.abs(zpos.Y - fire.position.Y) < 8 then
								damageZombie(zombie, fire.dps * 0.5, fire.owner, true, "throw")
								if not zombie.dead and State.igniteZombie then
									State.igniteZombie(zombie, fire.owner, 6, 1.2)
								end
							end
						end
					end
				end
				-- flicker the flame tongues and glow
				local t = now * 9
				if fire.light then
					fire.light.Brightness = 2.2 + math.noise(t * 0.3) * 0.8
				end
				for _, f in ipairs(fire.flames) do
					local s = 0.82 + 0.3 * math.abs(math.sin(t + f.seed))
					f.part.Size = Vector3.new(0.55, f.h * s, 0.55)
					local fp = f.part.Position
					f.part.CFrame = CFrame.new(fp.X, f.baseY + (s - 1) * f.h * 0.4, fp.Z)
						* CFrame.Angles(0, t * 0.6 + f.seed, 0)
					f.part.Transparency = math.clamp(0.12 + 0.25 * (0.5 + 0.5 * math.sin(t * 1.3 + f.seed)), 0, 0.6)
				end
				if remaining < 0.9 and fire.base then
					fire.base.Transparency = math.clamp(0.35 + (0.9 - remaining) * 0.7, 0, 1)
				end
			end
		end
	end
end)

----------------------------------------------------------------
-- INFECTED ANIMALS: infected crows (sky) + infected dogs (ground)
----------------------------------------------------------------
-- Crows spawn like other ambient zombies (variant "crow") and skip the ground
-- chase: State.updateCrow circles the nearest eligible player from above,
-- dives at them every few seconds, pecks on contact, then climbs back up.
-- Dogs (variant "dog") reuse the normal zombie chase loop (doors, barricades,
-- walls and all) with a fast run, periodic 1.6x lunges and a custom gallop in
-- State.animateDog. Both are shootable, burnable, drop coins/XP and count
-- toward kills and bounties like any other zombie.
task.spawn(function()
	-- v67 crow nerf: shorter notice range, slower flight + dive, a smaller
	-- dive hit range, a longer climb back up and a real 6-9s cooldown between
	-- dives (the old table carried diveCooldownMin/Max but never applied them).
	local CROW = {
		aggroRange = 72,
		orbitSpeed = 12,
		climbSpeed = 11,
		diveSpeed = 22,
		turnSpeed = 0.6,
		diveHitRange = 2.8,
		diveMaxTime = 2.0,
		climbTime = 2.8,
		diveCooldownMin = 6.0,
		diveCooldownMax = 9.0,
		diveStartRange = 22,
	}
	State.CROW = CROW

	local function crowNearestTarget(pos)
		local bestPlayer, bestDist = nil, nil
		for _, player in ipairs(Players:GetPlayers()) do
			if not (State.downed and State.downed[player]) and not playerInLobby(player) then
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if humanoid and humanoid.Health > 0 and root and root.Position.Y > -20
					and not insideBuilding(root.Position) then
					local d = (root.Position - pos).Magnitude
					if d < CROW.aggroRange and (not bestDist or d < bestDist) then
						bestPlayer = player
						bestDist = d
					end
				end
			end
		end
		return bestPlayer
	end

	State.updateCrow = function(zombie, now, delta)
		local model = zombie.model
		if not model or not model.Parent then
			return
		end
		local parts = zombie.crowParts
		if not parts then
			parts = {
				body = model:FindFirstChild("Body"),
				wingL = model:FindFirstChild("WingL"),
				wingR = model:FindFirstChild("WingR"),
				tail = model:FindFirstChild("Tail"),
			}
			zombie.crowParts = parts
		end
		if not parts.body then
			return
		end
		local pos = model:GetPivot().Position
		local startPhase = zombie.crowPhase or "circle"
		local angle = zombie.crowAngle or 0
		local radius = zombie.crowRadius or 13
		local alt = zombie.crowAlt or 17
		local home = zombie.crowHome or Vector3.new(pos.X, 0, pos.Z)
		local moveDir = nil

		if startPhase == "dive" then
			local tPlayer = zombie.crowTarget
			local tChar = tPlayer and tPlayer.Parent and tPlayer.Character
			local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
			local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
			local invalid = not tRoot or not tHum or tHum.Health <= 0
				or (State.downed and State.downed[tPlayer]) or tRoot.Position.Y < -20
				or insideBuilding(tRoot.Position) or now >= (zombie.diveUntil or 0)
			if invalid then
				zombie.crowPhase = "climb"
				zombie.climbUntil = now + CROW.climbTime
				zombie.crowTarget = nil
			else
				local aim = tRoot.Position + Vector3.new(0, 1.0, 0)
				local toAim = aim - pos
				local dist = toAim.Magnitude
				local dir = dist > 0.001 and toAim / dist or Vector3.new(0, -1, 0)
				pos += dir * math.min(dist, CROW.diveSpeed * delta)
				moveDir = dir
				if dist < CROW.diveHitRange then
					if not zombie.diveHit then
						zombie.diveHit = true
						zombie.attackAt = now
						if State.hurtPlayer and tPlayer then
							State.hurtPlayer(tPlayer, zombie.damage, pos)
						end
					end
					zombie.crowPhase = "climb"
					zombie.climbUntil = now + CROW.climbTime
					zombie.crowTarget = nil
				end
			end
		else
			-- Circle / climb around the nearest eligible player, or around home.
			local target = crowNearestTarget(pos)
			local centerX, centerZ = home.X, home.Z
			local targetRoot = nil
			if target then
				local tChar = target.Character
				targetRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
				if targetRoot then
					centerX, centerZ = targetRoot.Position.X, targetRoot.Position.Z
				end
			end
			angle += CROW.turnSpeed * delta
			zombie.crowAngle = angle
			local orbitPoint = Vector3.new(
				centerX + math.cos(angle) * radius,
				alt + math.sin(now * 0.9 + (zombie.crowFlap or 0)) * 1.4,
				centerZ + math.sin(angle) * radius
			)
			local toOrbit = orbitPoint - pos
			local orbitDist = toOrbit.Magnitude
			local speed = startPhase == "climb" and CROW.climbSpeed or CROW.orbitSpeed
			if orbitDist > 0.05 then
				local dir = toOrbit / orbitDist
				pos += dir * math.min(orbitDist, speed * delta)
				moveDir = dir
			end
			if startPhase == "climb" then
				if now >= (zombie.climbUntil or 0) or orbitDist < 2.4 then
					zombie.crowPhase = "circle"
				end
			else
				if target and targetRoot and now >= (zombie.nextDiveAt or 0)
					and (targetRoot.Position - pos).Magnitude < CROW.diveStartRange then
					zombie.crowPhase = "dive"
					zombie.crowTarget = target
					zombie.diveHit = false
					zombie.diveUntil = now + CROW.diveMaxTime
					-- v67: each dive now starts a real 6-9s cooldown.
					zombie.nextDiveAt = now + CROW.diveCooldownMin + math.random() * (CROW.diveCooldownMax - CROW.diveCooldownMin)
					if now - (zombie.lastScreech or -10) > 1.3 and SFX.crowScreech then
						zombie.lastScreech = now
						SFX.crowScreech(pos)
					end
				end
			end
		end

		-- Face the flight direction (nose up/down with climb/dive), bank while
		-- circling, and flap the wings.
		local velocity = moveDir or Vector3.new(0, 0, 0)
		local look = Vector3.new(velocity.X, 0, velocity.Z)
		if look.Magnitude < 0.01 then
			look = parts.body.CFrame.LookVector
		end
		local pitch = math.asin(math.clamp(velocity.Y, -1, 1))
		local curPhase = zombie.crowPhase or "circle"
		local roll = 0
		if curPhase == "circle" then
			roll = 0.3
		elseif curPhase == "dive" then
			roll = math.sin(now * 3 + (zombie.crowFlap or 0)) * 0.1
		end
		model:PivotTo(CFrame.lookAt(pos, pos + look) * CFrame.Angles(pitch, 0, roll))
		local bodyCF = parts.body.CFrame
		local flap
		if curPhase == "dive" then
			flap = -0.68 + math.sin(now * 5 + (zombie.crowFlap or 0)) * 0.05
		elseif curPhase == "climb" then
			flap = 0.16 + math.sin(now * 14 + (zombie.crowFlap or 0)) * 0.8
		else
			flap = 0.14 + math.sin(now * 8.5 + (zombie.crowFlap or 0)) * 0.6
		end
		if parts.wingL then
			parts.wingL.CFrame = bodyCF * CFrame.new(-0.42, 0.14, -0.04)
				* CFrame.Angles(0, 0, -flap) * CFrame.new(-0.95, 0, 0.04)
		end
		if parts.wingR then
			parts.wingR.CFrame = bodyCF * CFrame.new(0.42, 0.14, -0.04)
				* CFrame.Angles(0, 0, flap) * CFrame.new(0.95, 0, 0.04)
		end
		if parts.tail then
			parts.tail.CFrame = bodyCF * CFrame.new(0, 0.1, 1.15 + math.sin(now * 4 + (zombie.crowFlap or 0)) * 0.05)
				* CFrame.Angles(math.sin(now * 6 + (zombie.crowFlap or 0)) * 0.16, 0, 0)
		end
	end

	-- Dog gallop: the standard zombie loop moves the model (PivotTo + bob) and
	-- calls this instead of animateZombie. Front and back leg pairs bound
	-- alternately; a lunge stretches all four legs out, a bite snaps the front
	-- pair up, and the tail wags nonstop.
	State.animateDog = function(zombie, now, delta, moving)
		local model = zombie.model
		if not model or not model.Parent then
			return
		end
		local parts = zombie.dogParts
		if not parts then
			parts = {
				legFL = model:FindFirstChild("LegFL"),
				legFR = model:FindFirstChild("LegFR"),
				legBL = model:FindFirstChild("LegBL"),
				legBR = model:FindFirstChild("LegBR"),
				pawFL = model:FindFirstChild("PawFL"),
				pawFR = model:FindFirstChild("PawFR"),
				pawBL = model:FindFirstChild("PawBL"),
				pawBR = model:FindFirstChild("PawBR"),
				tail = model:FindFirstChild("Tail"),
			}
			zombie.dogParts = parts
		end
		local blend = zombie.walkBlend or 0
		blend += ((moving and 1 or 0) - blend) * math.min(1, delta * 9)
		zombie.walkBlend = blend
		local phase = zombie.walkPhase or 0
		if moving then
			phase += delta * (7 + (zombie.speed or 10) * 0.62)
		else
			phase += delta * 2
		end
		zombie.walkPhase = phase
		local base = model:GetPivot()
		local lunging = now < (zombie.lungeUntil or 0)
		local attacking = now - (zombie.attackAt or -10) < 0.3
		local front, back
		if lunging then
			front = -0.95
			back = 0.85
		elseif attacking then
			front = -0.75 + math.sin(now * 26) * 0.12
			back = 0.3
		else
			front = math.sin(phase) * 0.85 * blend
			back = math.sin(phase + 2.3) * 0.85 * blend
		end
		local function placeLeg(leg, paw, hipX, hipZ, angle)
			if not leg then
				return
			end
			local legCF = base * CFrame.new(hipX, -0.28, hipZ) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, -0.6, 0)
			leg.CFrame = legCF
			if paw then
				paw.CFrame = legCF * CFrame.new(0, -0.5, -0.1)
			end
		end
		placeLeg(parts.legFL, parts.pawFL, -0.48, -0.95, front)
		placeLeg(parts.legFR, parts.pawFR, 0.48, -0.95, front + math.sin(phase + 0.4) * 0.14 * blend)
		placeLeg(parts.legBL, parts.pawBL, -0.5, 0.95, back)
		placeLeg(parts.legBR, parts.pawBR, 0.5, 0.95, back + math.sin(phase + 0.5) * 0.14 * blend)
		if parts.tail then
			parts.tail.CFrame = base * CFrame.new(0, 0.42, 1.55)
				* CFrame.Angles(-0.35 + math.sin(phase * 0.5) * 0.12, math.sin(now * 9 + (zombie.wagSeed or 0)) * 0.4, 0)
		end
	end
end)

----------------------------------------------------------------
-- DOWNED + REVIVE: go down instead of dying, crawl, get back up
----------------------------------------------------------------
-- Every lethal hit (zombie bites, boss slams, charges, poison pools, bloater
-- bursts, crows pecking...) goes through State.hurtPlayer. Instead of dying
-- outright a player in town/bunker goes DOWN at 1 HP:
--   * they crawl at 4 studs/s, cannot jump or shoot, and zombies ignore them;
--   * the FIRST knockdown of every life ends automatically after 6 seconds
--     (a "second wind", 40% HP, short force field) - so solo players get one
--     second chance per run;
--   * any standing teammate within ~9 studs revives them in 2.6 seconds
--     (50% HP, short force field) WITHOUT using up their second wind;
--   * with no second wind left and nobody nearby they bleed out after 24
--     seconds and die for real (normal lobby / fresh-run death flow).
-- A billboard over the downed player shows the state and progress.
task.spawn(function()
	local DOWN = {
		bleedSeconds = 24,
		downedSpeed = 4,
		selfSeconds = 6,
		selfHealFraction = 0.4,
		selfHealMin = 30,
		teamSeconds = 2.6,
		teamRadius = 9,
		teamHealFraction = 0.5,
		teamHealMin = 35,
		forceFieldSeconds = 1.6,
		decayPerSecond = 0.35,
		notifyRadius = 34,
	}
	State.DOWN = DOWN

	local function getHumanoid(player)
		local character = player and player.Character
		if not character then
			return nil, nil, nil
		end
		return character:FindFirstChildOfClass("Humanoid"),
			character:FindFirstChild("HumanoidRootPart"),
			character
	end

	local function buildBillboard(character)
		local anchor = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
		if not anchor then
			return nil
		end
		local gui = Instance.new("BillboardGui")
		gui.Name = "DownedBillboard"
		gui.Size = UDim2.fromOffset(168, 44)
		gui.StudsOffset = Vector3.new(0, 2.4, 0)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 150
		gui.Adornee = anchor
		gui.Parent = anchor

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = Color3.fromRGB(24, 10, 10)
		frame.BackgroundTransparency = 0.12
		frame.BorderSizePixel = 0
		frame.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 92, 78)
		stroke.Thickness = 1.5
		stroke.Parent = frame

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -10, 0.4, 0)
		title.Position = UDim2.fromOffset(5, 3)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(255, 140, 120)
		title.Text = "DOWN!"
		title.Parent = frame
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 11
		titleLimit.Parent = title

		local status = Instance.new("TextLabel")
		status.Size = UDim2.new(1, -10, 0.28, 0)
		status.Position = UDim2.new(0, 5, 0.42, 0)
		status.BackgroundTransparency = 1
		status.Font = Enum.Font.GothamBold
		status.TextScaled = true
		status.TextColor3 = Color3.fromRGB(255, 232, 200)
		status.Text = ""
		status.Parent = frame
		local statusLimit = Instance.new("UITextSizeConstraint")
		statusLimit.MaxTextSize = 9
		statusLimit.Parent = status

		local barBack = Instance.new("Frame")
		barBack.Size = UDim2.new(1, -16, 0.15, 0)
		barBack.Position = UDim2.new(0, 8, 0.77, 0)
		barBack.BackgroundColor3 = Color3.fromRGB(56, 22, 20)
		barBack.BorderSizePixel = 0
		barBack.Parent = frame
		local backCorner = Instance.new("UICorner")
		backCorner.CornerRadius = UDim.new(0, 3)
		backCorner.Parent = barBack

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = Color3.fromRGB(120, 235, 150)
		fill.BorderSizePixel = 0
		fill.Parent = barBack
		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(0, 3)
		fillCorner.Parent = fill

		return { gui = gui, frame = frame, title = title, status = status, fill = fill }
	end

	local function destroyBillboard(entry)
		local gui = entry and entry.gui
		if gui and gui.gui and gui.gui.Parent then
			gui.gui:Destroy()
		end
	end

	local function reviveDowned(player, entry, byTeam)
		local humanoid, root, character = getHumanoid(player)
		State.downed[player] = nil
		if player.Parent then
			player:SetAttribute("Downed", false)
		end
		destroyBillboard(entry)
		if not humanoid or not root or not character or humanoid.Health <= 0 then
			return
		end
		local fraction = byTeam and DOWN.teamHealFraction or DOWN.selfHealFraction
		local floorHP = byTeam and DOWN.teamHealMin or DOWN.selfHealMin
		humanoid.Health = math.min(humanoid.MaxHealth, math.max(floorHP, humanoid.MaxHealth * fraction))
		local jumpHeight = entry and entry.jumpHeight
		humanoid.JumpHeight = (type(jumpHeight) == "number" and jumpHeight > 0) and jumpHeight or 7.2
		State.updateSpeed(player)
		local forceField = Instance.new("ForceField")
		forceField.Visible = false
		forceField.Parent = character
		task.delay(DOWN.forceFieldSeconds, function()
			if forceField.Parent then
				forceField:Destroy()
			end
		end)
		State.reviveCount[player] = (State.reviveCount[player] or 0) + 1
		if byTeam and entry and entry.helper and entry.helper ~= player and State.trackStat then
			-- Credit the teammate who stood close and pulled them up.
			State.trackStat(entry.helper, "revives", 1)
		end
		if equipWeapon then
			equipWeapon(player, State.weapon[player] or "pistol")
		end
		showMessage(player, byTeam and "REVIVED BY A TEAMMATE! GET BACK IN THE FIGHT" or "SECOND WIND! YOU ARE BACK UP", 3)
		SFX.atPlayer(player, "levelUp", 0.5)
		if root then
			floatingText(root.Position, byTeam and "REVIVED!" or "SECOND WIND!", Color3.fromRGB(140, 245, 175))
		end
	end

	State.clearDowned = function(player)
		if not player then
			return
		end
		local entry = State.downed[player]
		if entry then
			destroyBillboard(entry)
			State.downed[player] = nil
		end
		if player.Parent then
			player:SetAttribute("Downed", false)
		end
	end

	State.downPlayer = function(player)
		if not player or not player.Parent then
			return false
		end
		if State.downed[player] then
			return false
		end
		if playerInLobby(player) then
			return false
		end
		local humanoid, root, character = getHumanoid(player)
		if not humanoid or not root or not character or humanoid.Health <= 0 then
			return false
		end
		local now = os.clock()
		humanoid.Health = 1
		local entry = {
			startedAt = now,
			expireAt = now + DOWN.bleedSeconds,
			progress = 0,
			jumpHeight = humanoid.JumpHeight,
			gui = buildBillboard(character),
		}
		State.downed[player] = entry
		player:SetAttribute("Downed", true)
		humanoid.JumpHeight = 0
		pcall(function()
			humanoid.Sit = false
			humanoid:UnequipTools()
		end)
		State.sprinting[player] = nil
		State.aiming[player] = nil
		State.updateSpeed(player)
		local hasSelf = State.secondWind[player] == true
		showMessage(
			player,
			hasSelf
				and ("YOU ARE DOWN!\nSECOND WIND IN " .. DOWN.selfSeconds .. "s - A TEAMMATE NEAR YOU REVIVES YOU FASTER")
				or "YOU ARE DOWN!\nBLEEDING OUT - A TEAMMATE MUST STAND NEAR YOU TO REVIVE YOU",
			4
		)
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and not (State.downed and State.downed[other]) then
				local otherHum, otherRoot = getHumanoid(other)
				if otherHum and otherHum.Health > 0 and otherRoot
					and (otherRoot.Position - root.Position).Magnitude < DOWN.notifyRadius then
					showMessage(other, player.DisplayName .. " IS DOWN!\nSTAND CLOSE TO THEM TO REVIVE", 2.6)
				end
			end
		end
		return true
	end

	State.reviveDownedByTeam = function(player)
		local entry = State.downed[player]
		if not entry then
			return
		end
		reviveDowned(player, entry, true)
	end

	-- Central damage entry point for everything that hurts a player. The
	-- optional sourcePos (where the hit came from) is mirrored to the victim's
	-- client as HurtFromX / HurtFromZ + HurtAmt, then HurtSeq is bumped last,
	-- so the client's low-HP warning can flash the screen edges and draw a
	-- hit-direction arrow pointing at the attacker.
	State.hurtPlayer = function(player, amount, sourcePos)
		if not player or not player.Parent or type(amount) ~= "number" or amount <= 0 then
			return
		end
		local humanoid, root, character = getHumanoid(player)
		if not humanoid or not root or not character or humanoid.Health <= 0 then
			return
		end
		if State.downed[player] then
			-- Downed players cannot be hurt again: they only bleed out on the timer.
			return
		end
		local before = humanoid.Health
		local protected = character:FindFirstChildOfClass("ForceField") ~= nil
		local knockedDown = false
		if not protected and humanoid.Health - amount <= 0 then
			knockedDown = State.downPlayer(player) and true or false
		end
		if not knockedDown then
			humanoid:TakeDamage(amount)
		end
		local lost = before - humanoid.Health
		if lost > 0 then
			if typeof(sourcePos) == "Vector3" then
				player:SetAttribute("HurtFromX", math.floor(sourcePos.X * 10 + 0.5) / 10)
				player:SetAttribute("HurtFromZ", math.floor(sourcePos.Z * 10 + 0.5) / 10)
			else
				player:SetAttribute("HurtFromX", nil)
				player:SetAttribute("HurtFromZ", nil)
			end
			player:SetAttribute("HurtAmt", math.floor(lost * 10 + 0.5) / 10)
			player:SetAttribute("HurtSeq", (player:GetAttribute("HurtSeq") or 0) + 1)
		end
	end

	task.spawn(function()
		while true do
			task.wait(0.2)
			local now = os.clock()
			local downed = State.downed
			for player, entry in pairs(downed) do
				local humanoid, root = getHumanoid(player)
				if not player.Parent or not humanoid or not root or humanoid.Health <= 0 then
					State.clearDowned(player)
				else
					if humanoid.Health > 1 then
						humanoid.Health = 1
					end
					local helperNear = false
					local helperPlayer = nil
					for _, other in ipairs(Players:GetPlayers()) do
						if other ~= player and not downed[other] and not playerInLobby(other) then
							local otherHum, otherRoot = getHumanoid(other)
							if otherHum and otherHum.Health > 0 and otherRoot
								and (otherRoot.Position - root.Position).Magnitude <= DOWN.teamRadius then
								helperNear = true
								helperPlayer = other
								break
							end
						end
					end
					entry.helper = helperPlayer
					if helperNear then
						entry.progress = math.min(1, entry.progress + 0.2 / DOWN.teamSeconds)
					else
						entry.progress = math.max(0, entry.progress - 0.2 * DOWN.decayPerSecond)
					end
					local showSelf = State.secondWind[player] == true
					local selfLeft = math.max(0, (entry.startedAt + DOWN.selfSeconds) - now)
					local remaining = math.max(0, entry.expireAt - now)
					local gui = entry.gui
					if gui and gui.gui and gui.gui.Parent then
						if entry.progress > 0.01 then
							gui.title.Text = (helperNear and "REVIVING " or "REVIVE ") .. player.DisplayName:upper()
							gui.status.Text = string.format("KEEP THEM SAFE - %d%%", math.floor(entry.progress * 100 + 0.5))
							gui.fill.BackgroundColor3 = Color3.fromRGB(120, 235, 150)
							gui.fill.Size = UDim2.fromScale(entry.progress, 1)
						elseif showSelf then
							gui.title.Text = player.DisplayName:upper() .. " IS DOWN"
							gui.status.Text = string.format("SECOND WIND IN %ds - OR STAND CLOSE TO REVIVE", math.ceil(selfLeft))
							gui.fill.BackgroundColor3 = Color3.fromRGB(255, 190, 90)
							gui.fill.Size = UDim2.fromScale(1 - math.clamp(selfLeft / DOWN.selfSeconds, 0, 1), 1)
						else
							gui.title.Text = player.DisplayName:upper() .. " IS DOWN"
							gui.status.Text = string.format("BLEEDING OUT %ds - STAND CLOSE TO REVIVE THEM", math.ceil(remaining))
							gui.fill.BackgroundColor3 = Color3.fromRGB(255, 100, 84)
							gui.fill.Size = UDim2.fromScale(math.clamp(remaining / DOWN.bleedSeconds, 0, 1), 1)
						end
					end
					if entry.progress >= 1 then
						reviveDowned(player, entry, true)
					elseif showSelf and now >= entry.startedAt + DOWN.selfSeconds then
						State.secondWind[player] = false
						reviveDowned(player, entry, false)
					elseif now >= entry.expireAt then
						-- Bled out: clear the downed state and let the normal death
						-- flow run (Died handler -> lobby -> fresh pistol run).
						State.clearDowned(player)
						humanoid.Health = 0
					end
				end
			end
		end
	end)
end)

----------------------------------------------------------------
-- AMMO SYSTEM: guns use ammo; find ammo boxes around the map
----------------------------------------------------------------
-- Every gun fires rounds from one of six shared ammo pools (light, rifle,
-- shell, heavy, energy, explosive). Each shot spends one round (a shotgun
-- blast is one shell, a rocket launcher shot is one rocket). Pools are capped
-- and ammo boxes are placed around the fort, shops, landmarks and a couple of
-- outdoor spots; each box refills its ammo type when clicked and respawns
-- after CONFIG.ammoRespawn seconds. Taking a gun for the first time in a life
-- also grants one box worth of its ammo. If every carried gun is completely
-- dry, loose rounds for the held gun trickle in (2 every 3s) so nobody can
-- ever be soft-locked. A new life starts with a FULL light pool (300 = the
-- maximum pistol ammo). HUD: the weapon line shows "[slot] NAME  count TYPE"
-- (red NO AMMO at zero) and the loadout strip lists each carried gun's ammo.
task.spawn(function()
	local TYPES = {
		light = {
			name = "LIGHT AMMO", short = "LIGHT",
			color = Color3.fromRGB(236, 206, 112), start = 300, cap = 300, pickup = 30,
		},
		rifle = {
			name = "RIFLE AMMO", short = "RIFLE",
			color = Color3.fromRGB(238, 150, 84), cap = 180, pickup = 24,
		},
		shell = {
			name = "SHOTGUN SHELLS", short = "SHELL",
			color = Color3.fromRGB(238, 104, 90), cap = 80, pickup = 10,
		},
		heavy = {
			name = "HEAVY AMMO", short = "HEAVY",
			color = Color3.fromRGB(168, 186, 214), cap = 300, pickup = 50,
		},
		energy = {
			name = "ENERGY CELLS", short = "ENERGY",
			color = Color3.fromRGB(112, 228, 238), cap = 150, pickup = 18,
		},
		explosive = {
			name = "ROCKETS + GRENADES", short = "EXPLOSIVE",
			color = Color3.fromRGB(196, 132, 242), cap = 20, pickup = 3,
		},
	}
	local ORDER = { "light", "rifle", "shell", "heavy", "energy", "explosive" }
	local BY_WEAPON = {
		pistol = "light", smg = "light", magnum = "light", viper = "light",
		rifle = "rifle", carbine = "rifle", lmg = "rifle", sniper = "rifle", crossbow = "rifle",
		shotgun = "shell", autoshotgun = "shell",
		minigun = "heavy", flamethrower = "heavy",
		railgun = "energy", tesla = "energy", plasma = "energy", frostcannon = "energy",
		grenadelauncher = "explosive", rpg = "explosive", rocketpod = "explosive", doomsday = "explosive",
	}
	State.AMMO_TYPES = TYPES
	State.AMMO_ORDER = ORDER
	State.AMMO_BY_WEAPON = BY_WEAPON

	local function ammoTable(player, create)
		local pool = State.ammo[player]
		if not pool and create then
			pool = {}
			State.ammo[player] = pool
		end
		return pool
	end

	State.startingAmmo = function()
		local pool = {}
		for _, ammoType in ipairs(ORDER) do
			pool[ammoType] = TYPES[ammoType].start or 0
		end
		return pool
	end

	State.getAmmo = function(player, ammoType)
		local pool = ammoTable(player, false)
		return (pool and pool[ammoType]) or 0
	end

	-- Returns count, ammoType (both nil for melee / throwables).
	State.ammoForWeapon = function(player, weaponId)
		local ammoType = BY_WEAPON[weaponId]
		if not ammoType then
			return nil, nil
		end
		local pool = ammoTable(player, false)
		return (pool and pool[ammoType]) or 0, ammoType
	end

	-- Sum of the pools for the guns this player is actually carrying (used by
	-- the emergency scavenger so leftover rockets without a launcher don't
	-- count as "having ammo").
	State.usableAmmo = function(player)
		local pool = ammoTable(player, false)
		if not pool then
			return 0
		end
		local total = 0
		local seen = {}
		for _, carriedId in ipairs(State.loadout[player] or {}) do
			local ammoType = BY_WEAPON[carriedId]
			if ammoType and not seen[ammoType] then
				seen[ammoType] = true
				total += pool[ammoType] or 0
			end
		end
		return total
	end

	-- Adds up to `amount`, clamped to the pool cap. Returns added, newTotal.
	State.giveAmmo = function(player, ammoType, amount)
		local def = TYPES[ammoType]
		if not def or type(amount) ~= "number" then
			return 0, 0
		end
		local pool = ammoTable(player, true)
		local current = pool[ammoType] or 0
		local added = math.min(math.floor(amount), def.cap - current)
		if added <= 0 then
			return 0, current
		end
		pool[ammoType] = current + added
		return added, current + added
	end

	-- Spends one round for a gun shot. Returns ok, ammoType.
	State.trySpendAmmo = function(player, weaponId)
		local ammoType = BY_WEAPON[weaponId]
		if not ammoType then
			return true, nil
		end
		local pool = ammoTable(player, true)
		local current = pool[ammoType] or 0
		if current <= 0 then
			pool[ammoType] = 0
			return false, ammoType
		end
		pool[ammoType] = current - 1
		return true, ammoType
	end

	-- One box worth of a gun's ammo the first time you take that gun in a
	-- life. Returns added, ammoDef.
	State.grantStarterAmmo = function(player, weaponId)
		local ammoType = BY_WEAPON[weaponId]
		if not ammoType then
			return 0, nil
		end
		local def = TYPES[ammoType]
		local granted = State.ammoGranted[player]
		if not granted then
			granted = {}
			State.ammoGranted[player] = granted
		end
		if granted[weaponId] then
			return 0, def
		end
		granted[weaponId] = true
		local added = State.giveAmmo(player, ammoType, def.pickup)
		return added, def
	end

	State.resetAmmoForNewLife = function(player)
		-- Fresh run: full LIGHT pool (max pistol ammo) and a reset starter-grant list.
		State.ammo[player] = State.startingAmmo()
		State.ammoGranted[player] = { pistol = true }
		State.outOfAmmoAt[player] = nil
		State.scavengeAt[player] = nil
	end

	State.notifyOutOfAmmo = function(player, ammoType)
		local now = os.clock()
		if now - (State.outOfAmmoAt[player] or -10) < 2.5 then
			return
		end
		State.outOfAmmoAt[player] = now
		local def = TYPES[ammoType]
		local pool = ammoTable(player, false) or {}
		local fallback = nil
		for _, carriedId in ipairs(State.loadout[player] or {}) do
			if carriedId ~= State.weapon[player] then
				local otherType = BY_WEAPON[carriedId]
				local otherDef = WEAPON_BY_ID[carriedId]
				if otherDef then
					if otherType == nil and otherDef.kind ~= "throw" then
						fallback = otherDef.name
						break
					elseif otherType and (pool[otherType] or 0) > 0 then
						fallback = otherDef.name
						break
					end
				end
			end
		end
		local msg = "OUT OF " .. (def and def.short or "GUN") .. " AMMO - FIND "
			.. (def and def.name or "AMMO") .. " BOXES"
		if fallback then
			msg ..= " OR SWITCH TO " .. fallback
		end
		notify(player, msg)
	end

	-- World ammo box: small military crate with a coloured band, floating
	-- label and ClickDetector. Click to take def.pickup rounds (at cap the box
	-- stays put); respawns after CONFIG.ammoRespawn seconds.
	State.addAmmoBox = function(ammoType, x, z, topY)
		local def = TYPES[ammoType]
		if not def then
			return
		end
		local base = topY or 0.03
		local model = Instance.new("Model")
		model.Name = "AmmoBox_" .. ammoType
		local parts = {}
		local function bp(name, size, cframe, color, material, opts)
			opts = opts or {}
			local part = newPart({
				Name = name,
				Size = size,
				CFrame = cframe,
				Color = color,
				Material = material or Enum.Material.SmoothPlastic,
				Shape = opts.shape or Enum.PartType.Block,
				CanCollide = false,
				CanQuery = opts.query ~= false,
				CastShadow = opts.shadow ~= false,
				Transparency = opts.transparency or 0,
			}, model)
			table.insert(parts, part)
			return part
		end
		local function off(dx, dy, dz)
			return CFrame.new(x + dx, base + dy, z + dz)
		end
		local upright = CFrame.Angles(0, 0, math.rad(90))
		-- v62: detailed military ammo crate - ribbed olive body, strapped lid,
		-- banded neon colour stripe wrapping front and sides, front latch plate
		-- with two steel clasps, rubber-grip carry handle and three colour-coded
		-- cartridges with brass tips standing on the lid.
		local olive = Color3.fromRGB(58, 72, 60)
		local oliveDark = Color3.fromRGB(40, 48, 42)
		local oliveLight = Color3.fromRGB(78, 92, 76)
		local rubber = Color3.fromRGB(30, 34, 34)
		local steel = Color3.fromRGB(190, 194, 204)
		local brass = Color3.fromRGB(224, 194, 132)
		local body = bp("AmmoBoxBody", Vector3.new(1.5, 0.66, 1.02), off(0, 0.33, 0), olive, Enum.Material.Metal)
		-- v62: ClickDetector lives on the model, so every part is queryable.
		for _, sx in ipairs({ -1, 1 }) do
			bp("AmmoBoxRib", Vector3.new(0.12, 0.58, 0.06), off(sx * 0.64, 0.33, -0.525), oliveDark, Enum.Material.Metal, { shadow = false })
		end
		bp("AmmoBoxLid", Vector3.new(1.58, 0.14, 1.1), off(0, 0.72, 0), oliveLight, Enum.Material.Metal)
		for _, sx in ipairs({ -1, 1 }) do
			bp("AmmoBoxLidStrap", Vector3.new(0.13, 0.05, 1.1), off(sx * 0.46, 0.805, 0), oliveDark, Enum.Material.Metal, { shadow = false })
		end
		bp("AmmoBoxBand", Vector3.new(1.34, 0.12, 0.05), off(0, 0.44, -0.528), def.color, Enum.Material.Neon, { shadow = false })
		for _, sx in ipairs({ -1, 1 }) do
			bp("AmmoBoxBandSide", Vector3.new(0.05, 0.12, 0.88), off(sx * 0.758, 0.44, 0), def.color, Enum.Material.Neon, { shadow = false })
		end
		bp("AmmoBoxLatchPlate", Vector3.new(1.12, 0.24, 0.05), off(0, 0.58, -0.522), oliveDark, Enum.Material.Metal, { shadow = false })
		for _, sx in ipairs({ -1, 1 }) do
			bp("AmmoBoxLatch", Vector3.new(0.22, 0.18, 0.09), off(sx * 0.46, 0.58, -0.56), steel, Enum.Material.Metal, { shadow = false })
		end
		bp("AmmoBoxHandlePostL", Vector3.new(0.14, 0.2, 0.16), off(-0.36, 0.88, 0.3), oliveDark, Enum.Material.Metal, { shadow = false })
		bp("AmmoBoxHandlePostR", Vector3.new(0.14, 0.2, 0.16), off(0.36, 0.88, 0.3), oliveDark, Enum.Material.Metal, { shadow = false })
		bp("AmmoBoxHandle", Vector3.new(0.86, 0.13, 0.2), off(0, 1.0, 0.3), rubber, Enum.Material.Rubber, { shadow = false })
		for _, dx in ipairs({ -0.34, 0, 0.34 }) do
			bp("AmmoRound", Vector3.new(0.4, 0.14, 0.14), off(dx, 0.99, -0.18) * upright, def.color, Enum.Material.Neon, { shape = Enum.PartType.Cylinder })
			bp("AmmoRoundTip", Vector3.new(0.13, 0.14, 0.13), off(dx, 1.23, -0.18), brass, Enum.Material.Metal, { shape = Enum.PartType.Ball, shadow = false })
		end
		model.PrimaryPart = body
		model.Parent = workspace

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "AmmoSign"
		billboard.Size = UDim2.fromOffset(196, 52)
		billboard.StudsOffset = Vector3.new(0, 2.2, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 38
		-- v59: no text on items - label stays detached from the world
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0.56, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = def.color
		title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		title.TextStrokeTransparency = 0.25
		title.Text = def.name
		title.Parent = billboard
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 10
		titleLimit.Parent = title
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, 0, 0.4, 0)
		sub.Position = UDim2.fromScale(0, 0.58)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.TextColor3 = Color3.fromRGB(232, 238, 244)
		sub.Text = "+" .. def.pickup .. " - CLICK TO TAKE"
		sub.Parent = billboard
		local subLimit = Instance.new("UITextSizeConstraint")
		subLimit.MaxTextSize = 8
		subLimit.Parent = sub

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 14
		click.Parent = model
		local item = { ready = true }
		click.MouseClick:Connect(function(player)
			if not item.ready then
				return
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 or playerInLobby(player) then
				return
			end
			local added, total = State.giveAmmo(player, ammoType, def.pickup)
			if added <= 0 then
				notify(player, def.short .. " AMMO IS FULL (" .. def.cap .. "/" .. def.cap .. ")")
				return
			end
			notify(player, "+" .. added .. " " .. def.short .. " AMMO  (" .. total .. "/" .. def.cap .. ")")
			SFX.atPlayer(player, "coin", 0.5)
			if State.trackStat then
				State.trackStat(player, "crates", 1)
			end
			item.ready = false
			for _, part in ipairs(parts) do
				part.Transparency = 1
			end
			billboard.Enabled = false
			click.MaxActivationDistance = 0
			task.delay(CONFIG.ammoRespawn, function()
				if not item.ready then
					item.ready = true
					for _, part in ipairs(parts) do
						part.Transparency = 0
					end
					billboard.Enabled = true
					click.MaxActivationDistance = 14
				end
			end)
		end)
	end

	-- Emergency scavenging: when none of your carried guns has any ammo left,
	-- loose rounds for the gun in your hand (or the first carried gun, else
	-- light ammo) trickle in - 2 every 3s (1 for rockets/grenades). Nobody can
	-- ever be completely stuck without a way to fight.
	task.spawn(function()
		while true do
			task.wait(0.5)
			local now = os.clock()
			for _, player in ipairs(Players:GetPlayers()) do
				if State.usableAmmo(player) <= 0 then
					local character = player.Character
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					if humanoid and humanoid.Health > 0 and not playerInLobby(player)
						and not (State.downed and State.downed[player]) then
						if now >= (State.scavengeAt[player] or 0) then
							State.scavengeAt[player] = now + 3
							local targetType = BY_WEAPON[State.weapon[player] or "pistol"]
							if not targetType then
								for _, carriedId in ipairs(State.loadout[player] or {}) do
									if BY_WEAPON[carriedId] then
										targetType = BY_WEAPON[carriedId]
										break
									end
								end
							end
							targetType = targetType or "light"
							local amount = targetType == "explosive" and 1 or 2
							local added = State.giveAmmo(player, targetType, amount)
							if added > 0 then
								notify(player, "OUT OF ALL AMMO - SCAVENGED " .. added .. " LOOSE " .. TYPES[targetType].short .. " ROUNDS")
							end
						end
					end
				end
			end
		end
	end)
end)

----------------------------------------------------------------
-- CHALLENGES + ACHIEVEMENTS + TITLES
----------------------------------------------------------------
-- Replaces the old fixed 3-bounty system with a retention loop:
--   * DAILY CHALLENGES - 3 picked from a pool of 10 each UTC day (kills,
--     specials, survival, crows, dogs, melee kills, throwable kills, ammo
--     crates, planks, notes). Claimed for coins + XP; reset at 00:00 UTC.
--   * WEEKLY CHALLENGES - 3 picked from a pool of 10 each week (Monday 00:00
--     UTC) with much bigger goals and rewards.
--   * ACHIEVEMENTS - 25 permanent one-time goals (kills, bosses, Doctor, Mech,
--     cures, notes including all 23 = THE UNKNOWN SURVIVOR, animals, melee /
--     throwable kills, survival, building, revives, crates, cave, levels).
--     They pay out automatically (coins + XP) and most unlock a TITLE.
--   * TITLES - cosmetic nameplates shown above your character (e.g. ZOMBIE
--     SLAYER, CUREBORN, THE UNKNOWN SURVIVOR, DOCTOR'S NIGHTMARE...). Pick one
--     in the panel's TITLES tab; saved between sessions.
-- The gold CHALLENGE BOARD pad at the fort opens the panel (server-built UI in
-- makeHUD via State.createChallengePanel; buttons talk to the server over the
-- ChallengeAction RemoteEvent wired in the client).
task.spawn(function()
	local DAY_SECONDS = 86400
	local PAGE_SIZE = 10

	local function dayIndex()
		return math.floor(os.time() / DAY_SECONDS)
	end

	local function weekIndex()
		-- Weeks start Monday 00:00 UTC (1970-01-01 was a Thursday, hence +3).
		return math.floor((dayIndex() + 3) / 7)
	end

	State.challengeDayIndex = dayIndex
	State.challengeWeekIndex = weekIndex

	local DAILY_POOL = {
		{ id = "kills", stat = "kills", title = "ZOMBIE HUNTER", desc = "Kill 40 zombies", goal = 40, coins = 300, xp = 80 },
		{ id = "specials", stat = "specials", title = "MUTANT CULL", desc = "Kill 4 special mutants or bosses", goal = 4, coins = 400, xp = 100 },
		{ id = "survive", stat = "survive", title = "SURVIVOR", desc = "Survive 4:00 in a single run", goal = 240, coins = 350, xp = 90 },
		{ id = "crows", stat = "crows", title = "BIRD CONTROL", desc = "Shoot down 8 infected crows", goal = 8, coins = 320, xp = 85 },
		{ id = "dogs", stat = "dogs", title = "DOG CATCHER", desc = "Put down 6 infected dogs", goal = 6, coins = 320, xp = 85 },
		{ id = "melee", stat = "melee", title = "CLOSE QUARTERS", desc = "Kill 12 zombies with melee weapons", goal = 12, coins = 350, xp = 90 },
		{ id = "throws", stat = "throws", title = "THROW DOWN", desc = "Kill 10 zombies with throwables", goal = 10, coins = 350, xp = 90 },
		{ id = "crates", stat = "crates", title = "SCRAP RUN", desc = "Open 6 ammo crates", goal = 6, coins = 260, xp = 70 },
		{ id = "planks", stat = "planks", title = "BOARD UP", desc = "Place 8 wooden planks", goal = 8, coins = 300, xp = 80 },
		{ id = "notes", stat = "notes", title = "PAPER TRAIL", desc = "Find 1 mysterious note", goal = 1, coins = 300, xp = 80 },
	}
	local WEEKLY_POOL = {
		{ id = "kills", stat = "kills", title = "WEEKLY EXTERMINATOR", desc = "Kill 350 zombies this week", goal = 350, coins = 1500, xp = 300 },
		{ id = "specials", stat = "specials", title = "WEEKLY MUTANT CULL", desc = "Kill 25 special mutants or bosses", goal = 25, coins = 1800, xp = 350 },
		{ id = "bosses", stat = "bosses", title = "BOSS HUNTER", desc = "Defeat 5 bosses (milestone bosses, The Doctor or the Mech)", goal = 5, coins = 2000, xp = 400 },
		{ id = "crows", stat = "crows", title = "WEEKLY BIRD CONTROL", desc = "Shoot down 40 infected crows", goal = 40, coins = 1400, xp = 300 },
		{ id = "dogs", stat = "dogs", title = "WEEKLY DOG CATCHER", desc = "Put down 30 infected dogs", goal = 30, coins = 1400, xp = 300 },
		{ id = "crates", stat = "crates", title = "WEEKLY SCRAP RUN", desc = "Open 35 ammo crates", goal = 35, coins = 1200, xp = 260 },
		{ id = "melee", stat = "melee", title = "WEEKLY CLOSE QUARTERS", desc = "Kill 60 zombies with melee weapons", goal = 60, coins = 1500, xp = 320 },
		{ id = "cures", stat = "cures", title = "CURE THE TOWN", desc = "End the infection once this week", goal = 1, coins = 2500, xp = 500 },
		{ id = "survive", stat = "survive", title = "WEEKLY MARATHON", desc = "Survive 6:00 in a single run", goal = 360, coins = 1600, xp = 330 },
		{ id = "planks", stat = "planks", title = "WEEKLY BUILDER", desc = "Place 40 wooden planks", goal = 40, coins = 1400, xp = 300 },
	}

	-- `title` = the nameplate this achievement unlocks (optional).
	local ACHIEVEMENTS = {
		{ id = "first_blood", name = "FIRST BLOOD", desc = "Kill your first zombie", stat = "kills", goal = 1, coins = 50, xp = 20 },
		{ id = "century", name = "CENTURY", desc = "Kill 100 zombies", stat = "kills", goal = 100, coins = 250, xp = 60, title = "ZOMBIE HUNTER" },
		{ id = "thousand", name = "THE THOUSAND", desc = "Kill 1,000 zombies", stat = "kills", goal = 1000, coins = 1000, xp = 200, title = "ZOMBIE SLAYER" },
		{ id = "legend", name = "APOCALYPSE LEGEND", desc = "Kill 5,000 zombies", stat = "kills", goal = 5000, coins = 3000, xp = 500, title = "APOCALYPSE LEGEND" },
		{ id = "mutant_hunter", name = "MUTANT HUNTER", desc = "Kill 25 special mutants", stat = "specials", goal = 25, coins = 500, xp = 100, title = "MUTANT BREAKER" },
		{ id = "sky_fall", name = "SKY FALL", desc = "Shoot down 50 infected crows", stat = "crows", goal = 50, coins = 400, xp = 90, title = "CROW SCARER" },
		{ id = "kennel_breaker", name = "KENNEL BREAKER", desc = "Put down 50 infected dogs", stat = "dogs", goal = 50, coins = 400, xp = 90, title = "PACK BREAKER" },
		{ id = "up_close", name = "UP CLOSE", desc = "Kill 50 zombies with melee weapons", stat = "melee", goal = 50, coins = 400, xp = 90, title = "BRAWLER" },
		{ id = "deadly_arm", name = "DEADLY ARM", desc = "Kill 50 zombies with throwables", stat = "throws", goal = 50, coins = 400, xp = 90, title = "LETHAL ARM" },
		{ id = "giant_slayer", name = "GIANT SLAYER", desc = "Defeat your first boss", stat = "bosses", goal = 1, coins = 300, xp = 80, title = "GIANT SLAYER" },
		{ id = "boss_collector", name = "BOSS COLLECTOR", desc = "Defeat 25 bosses in total", stat = "bosses", goal = 25, coins = 2000, xp = 350, title = "BOSS COLLECTOR" },
		{ id = "malpractice", name = "MALPRACTICE", desc = "Defeat The Doctor in B7", stat = "doctor", goal = 1, coins = 500, xp = 120, title = "DOCTOR'S NIGHTMARE" },
		{ id = "mechanic", name = "MECHANIC", desc = "Destroy the Zombie Mech", stat = "mech", goal = 1, coins = 1000, xp = 250, title = "MECH WRECKER" },
		{ id = "curebringer", name = "CUREBRINGER", desc = "End the infection once", stat = "cures", goal = 1, coins = 1500, xp = 400, title = "CUREBORN" },
		{ id = "strain_breaker", name = "STRAIN BREAKER", desc = "End the infection 3 times", stat = "cures", goal = 3, coins = 3000, xp = 600, title = "STRAIN BREAKER" },
		{ id = "note_keeper", name = "NOTE KEEPER", desc = "Find 10 mysterious notes", stat = "notes", goal = 10, coins = 400, xp = 100, title = "NOTE KEEPER" },
		{ id = "unexplained", name = "UNEXPLAINED", desc = "Find all 23 mysterious notes", stat = "notes", goal = 23, coins = 1500, xp = 300, title = "THE UNKNOWN SURVIVOR" },
		{ id = "survivor", name = "SURVIVOR", desc = "Survive 5:00 in a single run", stat = "bestSurvive", goal = 300, coins = 300, xp = 80, title = "SURVIVOR" },
		{ id = "untouchable", name = "UNTOUCHABLE", desc = "Survive 8:00 in a single run", stat = "bestSurvive", goal = 480, coins = 800, xp = 160, title = "UNTOUCHABLE" },
		{ id = "handyman", name = "HANDYMAN", desc = "Place 10 wooden planks", stat = "planks", goal = 10, coins = 250, xp = 60, title = "FORT BUILDER" },
		{ id = "guardian", name = "GUARDIAN ANGEL", desc = "Revive downed teammates 3 times", stat = "revives", goal = 3, coins = 400, xp = 100, title = "GUARDIAN ANGEL" },
		{ id = "supply_line", name = "SUPPLY LINE", desc = "Open 50 ammo crates", stat = "crates", goal = 50, coins = 400, xp = 90, title = "SUPPLY RUNNER" },
		{ id = "down_the_hole", name = "DOWN THE HOLE", desc = "Enter the hidden cave in the North Forest", stat = "cave", goal = 1, coins = 500, xp = 120, title = "CAVE DIVER" },
		{ id = "seasoned", name = "SEASONED", desc = "Reach level 10", stat = "level", goal = 10, coins = 300, xp = 60, title = "SEASONED" },
		{ id = "veteran", name = "VETERAN", desc = "Reach level 25", stat = "level", goal = 25, coins = 800, xp = 150, title = "VETERAN" },
	}
	local ACHIEVEMENT_BY_ID = {}
	for _, def in ipairs(ACHIEVEMENTS) do
		ACHIEVEMENT_BY_ID[def.id] = def
	end
	State.ACHIEVEMENTS = ACHIEVEMENTS
	State.ACHIEVEMENT_BY_ID = ACHIEVEMENT_BY_ID

	-- Title rows for the TITLES tab: NO TITLE first, then every achievement
	-- that grants a title (id = the achievement id, "none" = no title).
	local TITLE_ROWS = {
		{ id = "none", name = "NO TITLE", desc = "Show no title above your head", achievement = nil, rewardText = "ALWAYS AVAILABLE" },
	}
	for _, def in ipairs(ACHIEVEMENTS) do
		if def.title then
			table.insert(TITLE_ROWS, {
				id = def.id, name = def.title, achievement = def.id,
				desc = "Unlock: " .. def.name .. " - " .. def.desc,
				rewardText = "TITLE",
			})
		end
	end
	State.TITLE_ROWS = TITLE_ROWS

	-- ZOMBIE INDEX: every zombie type in the game (12 common / mutant kinds +
	-- 5 bosses) with lifetime kill counts, shown on the INDEX tab next to your
	-- personal records (best survival time, boss kills, cures, totals).
	local INDEX_ZOMBIES = {
		{ variant = "normal", name = "REGULAR ZOMBIE", desc = "The standard green shambler - found all over town." },
		{ variant = "sprinter", name = "SPRINTER", desc = "Red-skinned runner that bursts into a 1.8s sprint." },
		{ variant = "crawler", name = "CRAWLER", desc = "Low to the ground; rises from fresh corpses." },
		{ variant = "spitter", name = "SPITTER", desc = "Keeps its distance and lobs poison pools." },
		{ variant = "bloater", name = "BLOATER", desc = "Swollen exploder - bursts into toxic gas on death." },
		{ variant = "stalker", name = "STALKER", desc = "Pitch-black night hunter with a fast lunge." },
		{ variant = "brute", name = "BRUTE", desc = "Four-armed brute from the hospital's mutant zone." },
		{ variant = "runner", name = "3-LEG RUNNER", desc = "Three-legged yellow sprinter around Mercy Hospital." },
		{ variant = "juggernaut", name = "ARMORED JUGGERNAUT", desc = "Slow tank that shrugs off 45% of damage." },
		{ variant = "hivemother", name = "HIVE MOTHER", desc = "Births a brood of runners and bursts into crawlers." },
		{ variant = "crow", name = "INFECTED CROW", desc = "Circles overhead, then dives down to peck." },
		{ variant = "dog", name = "INFECTED DOG", desc = "Packs of lunging biters from the K9 Kennel." },
		{ variant = "boss1", name = "THE ABOMINATION", desc = "100-kill milestone boss at the fort gate.", boss = true },
		{ variant = "boss2", name = "SPRINT REAPER", desc = "300-kill milestone boss at the fort gate.", boss = true },
		{ variant = "boss3", name = "MUTANT COLOSSUS", desc = "500-kill milestone boss at the fort gate.", boss = true },
		{ variant = "doctor", name = "THE DOCTOR", desc = "Boss of the B7 Research Bunker under Mercy Hospital.", boss = true },
		{ variant = "mech", name = "ZOMBIE MECH", desc = "1,000-kill super boss that rises in the fog.", boss = true },
	}
	local INDEX_VARIANT_SET = {}
	for _, def in ipairs(INDEX_ZOMBIES) do
		INDEX_VARIANT_SET[def.variant] = def
	end
	State.INDEX_ZOMBIES = INDEX_ZOMBIES
	State.INDEX_VARIANT_SET = INDEX_VARIANT_SET
	local BOSS_INDEX_DEFS = {}
	for _, def in ipairs(INDEX_ZOMBIES) do
		if def.boss then
			table.insert(BOSS_INDEX_DEFS, def)
		end
	end

	-- Lifetime kills of one zombie variant. Bosses also read the older
	-- State.bossKills save table so kills from before the index existed count.
	State.indexKillCount = function(player, variant)
		local count = (State.indexKills[player] and State.indexKills[player][variant]) or 0
		if BOSS_INFO[variant] then
			local kills = State.bossKills[player]
			local saved = (kills and kills[variant]) or 0
			if saved > count then
				count = saved
			end
		end
		return count
	end

	-- Deterministic LCG pick of 3 pool entries for a seed (day / week number).
	local function pickThree(pool, seed)
		local indices = {}
		for i = 1, #pool do
			indices[i] = i
		end
		local state = (math.floor(seed) * 7919 + 12345) % 2147483647
		if state <= 0 then
			state += 104729
		end
		for i = #indices, 2, -1 do
			state = (state * 48271) % 2147483647
			local j = 1 + (state % i)
			indices[i], indices[j] = indices[j], indices[i]
		end
		local picked = {}
		for i = 1, math.min(3, #indices) do
			picked[i] = pool[indices[i]]
		end
		return picked
	end

	local cachedDailyDay, cachedDailyDefs = nil, nil
	local cachedWeeklyWeek, cachedWeeklyDefs = nil, nil
	local function dailyFor(day)
		if cachedDailyDay ~= day then
			cachedDailyDay = day
			cachedDailyDefs = pickThree(DAILY_POOL, day)
		end
		return cachedDailyDefs
	end
	local function weeklyFor(week)
		if cachedWeeklyWeek ~= week then
			cachedWeeklyWeek = week
			cachedWeeklyDefs = pickThree(WEEKLY_POOL, week * 31 + 7)
		end
		return cachedWeeklyDefs
	end

	local function ensurePeriods(player)
		local day = dayIndex()
		if State.dailyDay[player] ~= day then
			State.dailyDay[player] = day
			State.dailyStats[player] = {}
			State.dailyClaimed[player] = {}
			State.dailyNotified[player] = {}
		end
		if not State.dailyStats[player] then State.dailyStats[player] = {} end
		if not State.dailyClaimed[player] then State.dailyClaimed[player] = {} end
		if not State.dailyNotified[player] then State.dailyNotified[player] = {} end
		local week = weekIndex()
		if State.weeklyWeek[player] ~= week then
			State.weeklyWeek[player] = week
			State.weeklyStats[player] = {}
			State.weeklyClaimed[player] = {}
			State.weeklyNotified[player] = {}
		end
		if not State.weeklyStats[player] then State.weeklyStats[player] = {} end
		if not State.weeklyClaimed[player] then State.weeklyClaimed[player] = {} end
		if not State.weeklyNotified[player] then State.weeklyNotified[player] = {} end
		if not State.lifetimeStats[player] then State.lifetimeStats[player] = {} end
		if not State.indexKills[player] then State.indexKills[player] = {} end
		if not State.achievements[player] then State.achievements[player] = {} end
	end
	State.ensureChallenges = ensurePeriods

	local function formatCountdown(seconds)
		seconds = math.max(0, math.floor(seconds))
		local days = math.floor(seconds / 86400)
		local hours = math.floor((seconds % 86400) / 3600)
		local minutes = math.floor((seconds % 3600) / 60)
		if days > 0 then
			return string.format("%dd %dh", days, hours)
		elseif hours > 0 then
			return string.format("%dh %02dm", hours, minutes)
		end
		return string.format("%dm", math.max(1, minutes))
	end

	local function dailyResetIn()
		return DAY_SECONDS - (os.time() % DAY_SECONDS)
	end

	local function weeklyResetIn()
		local rem = (dayIndex() + 3) % 7
		local untilMidnight = DAY_SECONDS - (os.time() % DAY_SECONDS)
		return untilMidnight + ((6 - rem) % 7) * DAY_SECONDS
	end

	local function formatProgressText(stat, value, goal, capped)
		value = math.max(0, value)
		if capped then
			value = math.min(value, goal)
		end
		if stat == "survive" or stat == "bestSurvive" then
			return formatDuration(value) .. " / " .. formatDuration(goal)
		end
		return tostring(math.floor(value)) .. " / " .. tostring(goal)
	end

	-- Achievement progress: lifetime counters, plus older saved sources
	-- (bossKills, notesFound, cures, bestSurvival, level) so veterans keep credit.
	local function achievementProgressFor(player, stat)
		local life = State.lifetimeStats[player] or {}
		if stat == "level" then
			return State.level[player] or 1
		elseif stat == "notes" then
			local count = 0
			for _ in pairs(State.notesFound[player] or {}) do
				count += 1
			end
			return math.max(life.notes or 0, count)
		elseif stat == "cures" then
			return math.max(life.cures or 0, State.cures[player] or 0)
		elseif stat == "bestSurvive" then
			return math.max(life.survive or 0, State.bestSurvival[player] or 0)
		elseif stat == "bosses" then
			local total = 0
			for _, count in pairs(State.bossKills[player] or {}) do
				total += count
			end
			return math.max(life.bosses or 0, total)
		elseif stat == "doctor" then
			local kills = State.bossKills[player]
			return (kills and kills.doctor) or 0
		elseif stat == "mech" then
			local kills = State.bossKills[player]
			return (kills and kills.mech) or 0
		end
		return life[stat] or 0
	end

	local function notifyPeriod(player, period)
		local isDaily = period == "daily"
		local defs = isDaily and dailyFor(dayIndex()) or weeklyFor(weekIndex())
		local stats = isDaily and State.dailyStats[player] or State.weeklyStats[player]
		local claimed = isDaily and State.dailyClaimed[player] or State.weeklyClaimed[player]
		local notified = isDaily and State.dailyNotified[player] or State.weeklyNotified[player]
		for _, def in ipairs(defs) do
			if not claimed[def.id] and not notified[def.id] and (stats[def.stat] or 0) >= def.goal then
				notified[def.id] = true
				notify(player, (isDaily and "DAILY" or "WEEKLY") .. " CHALLENGE COMPLETE: " .. def.title
					.. " - CLAIM IT AT THE CHALLENGE BOARD")
				SFX.atPlayer(player, "coin", 0.45)
			end
		end
	end

	local function bumpStats(player, keys, amount)
		if not player or not player.Parent then
			return
		end
		ensurePeriods(player)
		amount = amount or 1
		local daily = State.dailyStats[player]
		local weekly = State.weeklyStats[player]
		local life = State.lifetimeStats[player]
		for _, key in ipairs(keys) do
			daily[key] = (daily[key] or 0) + amount
			weekly[key] = (weekly[key] or 0) + amount
			life[key] = (life[key] or 0) + amount
		end
		notifyPeriod(player, "daily")
		notifyPeriod(player, "weekly")
		State.checkAchievements(player)
	end

	State.trackStat = function(player, key, amount)
		if type(key) ~= "string" then
			return
		end
		bumpStats(player, { key }, amount or 1)
	end

	-- For "best of" stats (survival time): keeps the maximum, never sums.
	State.trackBestStat = function(player, key, value)
		if not player or not player.Parent or type(key) ~= "string" or type(value) ~= "number" then
			return
		end
		ensurePeriods(player)
		value = math.max(0, value)
		local daily = State.dailyStats[player]
		local weekly = State.weeklyStats[player]
		local life = State.lifetimeStats[player]
		if (daily[key] or 0) < value then daily[key] = value end
		if (weekly[key] or 0) < value then weekly[key] = value end
		if (life[key] or 0) < value then life[key] = value end
		notifyPeriod(player, "daily")
		notifyPeriod(player, "weekly")
		State.checkAchievements(player)
	end

	-- Called from updateLeaderboards every second and from the Died handler.
	State.noteSurvival = function(player, seconds)
		State.trackBestStat(player, "survive", seconds)
	end

	-- Called from killZombie for every kill credited to a player.
	State.trackKill = function(player, zombie)
		if not player or not player.Parent or not zombie then
			return
		end
		local keys = { "kills" }
		if CONFIG.specialKillVariants[zombie.variant] then
			table.insert(keys, "specials")
		end
		if zombie.isBoss then
			table.insert(keys, "bosses")
		end
		if zombie.variant == "crow" then
			table.insert(keys, "crows")
		elseif zombie.variant == "dog" then
			table.insert(keys, "dogs")
		end
		if zombie.lastHitKind == "melee" then
			table.insert(keys, "melee")
		elseif zombie.lastHitKind == "throw" then
			table.insert(keys, "throws")
		end
		-- Zombie Index: lifetime kill count for this exact variant.
		if zombie.variant and State.indexKills[player] then
			local indexTable = State.indexKills[player]
			indexTable[zombie.variant] = (indexTable[zombie.variant] or 0) + 1
		end
		bumpStats(player, keys, 1)
	end

	State.checkAchievements = function(player)
		if not player or not player.Parent then
			return
		end
		ensurePeriods(player)
		local unlocked = State.achievements[player]
		local newly = nil
		for _, def in ipairs(ACHIEVEMENTS) do
			if not unlocked[def.id] and achievementProgressFor(player, def.stat) >= def.goal then
				unlocked[def.id] = true
				if not newly then
					newly = {}
				end
				table.insert(newly, def)
			end
		end
		if not newly then
			return
		end
		local stats = getStats(player)
		local totalCoins, totalXP = 0, 0
		for _, def in ipairs(newly) do
			totalCoins += def.coins
			totalXP += def.xp
		end
		if stats and stats:FindFirstChild("Coins") and totalCoins > 0 then
			stats.Coins.Value += totalCoins
		end
		if totalXP > 0 and State.addXP then
			State.addXP(player, totalXP)
		end
		local names = {}
		local firstTitle = nil
		for _, def in ipairs(newly) do
			table.insert(names, def.name)
			if def.title and not firstTitle then
				firstTitle = def.title
			end
		end
		notify(player, "ACHIEVEMENT UNLOCKED: " .. table.concat(names, ", ")
			.. "  +" .. totalCoins .. " COINS  +" .. totalXP .. " XP"
			.. (firstTitle and ("  -  TITLE: " .. firstTitle) or ""))
		SFX.atPlayer(player, "levelUp", 0.6)
		if savePlayer then
			task.spawn(function()
				savePlayer(player)
			end)
		end
		State.refreshChallengeUi(player)
	end

	State.claimChallenge = function(player, period, index)
		ensurePeriods(player)
		local isDaily = period == "daily"
		local defs = isDaily and dailyFor(dayIndex()) or weeklyFor(weekIndex())
		local def = defs[tonumber(index) or 0]
		if not def then
			return false
		end
		local stats = isDaily and State.dailyStats[player] or State.weeklyStats[player]
		local claimed = isDaily and State.dailyClaimed[player] or State.weeklyClaimed[player]
		if claimed[def.id] then
			notify(player, "ALREADY CLAIMED: " .. def.title)
			return false
		end
		local raw = stats[def.stat] or 0
		if raw < def.goal then
			notify(player, def.title .. " NOT DONE YET - " .. formatProgressText(def.stat, raw, def.goal, true))
			return false
		end
		claimed[def.id] = true
		local statTable = getStats(player)
		if statTable and statTable:FindFirstChild("Coins") then
			statTable.Coins.Value += def.coins
		end
		if State.addXP then
			State.addXP(player, def.xp)
		end
		notify(player, (isDaily and "DAILY" or "WEEKLY") .. " CHALLENGE CLAIMED: " .. def.title
			.. "  +" .. def.coins .. " COINS  +" .. def.xp .. " XP")
		SFX.atPlayer(player, "levelUp", 0.6)
		if savePlayer then
			task.spawn(function()
				savePlayer(player)
			end)
		end
		State.refreshChallengeUi(player)
		return true
	end

	State.claimAllChallenges = function(player)
		ensurePeriods(player)
		local totalCoins, totalXP, claimedCount = 0, 0, 0
		for _, period in ipairs({ "daily", "weekly" }) do
			local isDaily = period == "daily"
			local defs = isDaily and dailyFor(dayIndex()) or weeklyFor(weekIndex())
			local stats = isDaily and State.dailyStats[player] or State.weeklyStats[player]
			local claimed = isDaily and State.dailyClaimed[player] or State.weeklyClaimed[player]
			for _, def in ipairs(defs) do
				if not claimed[def.id] and (stats[def.stat] or 0) >= def.goal then
					claimed[def.id] = true
					totalCoins += def.coins
					totalXP += def.xp
					claimedCount += 1
				end
			end
		end
		if claimedCount <= 0 then
			notify(player, "NOTHING TO CLAIM YET - FINISH A DAILY OR WEEKLY CHALLENGE FIRST")
			return
		end
		local statTable = getStats(player)
		if statTable and statTable:FindFirstChild("Coins") then
			statTable.Coins.Value += totalCoins
		end
		if State.addXP then
			State.addXP(player, totalXP)
		end
		notify(player, "CLAIMED " .. claimedCount .. " CHALLENGE" .. (claimedCount > 1 and "S" or "")
			.. ": +" .. totalCoins .. " COINS  +" .. totalXP .. " XP")
		SFX.atPlayer(player, "levelUp", 0.65)
		if savePlayer then
			task.spawn(function()
				savePlayer(player)
			end)
		end
		State.refreshChallengeUi(player)
	end

	local function getEquippedTitleDef(player)
		local titleId = State.selectedTitle[player]
		if not titleId then
			return nil
		end
		local def = ACHIEVEMENT_BY_ID[titleId]
		if def and def.title and State.achievements[player] and State.achievements[player][titleId] then
			return def
		end
		return nil
	end

	-- Re-draws the nameplate (BillboardGui "PlayerTitle") above the player's
	-- character from State.selectedTitle[player]. Called on equip, on spawn and
	-- after loading a save.
	State.refreshPlayerTitle = function(player)
		if not player then
			return
		end
		local titleDef = getEquippedTitleDef(player)
		local character = player.Character
		local anchor = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
		if not anchor then
			return
		end
		local old = anchor:FindFirstChild("PlayerTitle")
		if old then
			old:Destroy()
		end
		if not titleDef then
			return
		end
		local gui = Instance.new("BillboardGui")
		gui.Name = "PlayerTitle"
		gui.Size = UDim2.fromOffset(184, 24)
		gui.StudsOffset = Vector3.new(0, 2.2, 0)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 70
		gui.Adornee = anchor
		gui.Parent = anchor

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = Color3.fromRGB(18, 15, 10)
		frame.BackgroundTransparency = 0.25
		frame.BorderSizePixel = 0
		frame.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 9)
		corner.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(240, 190, 70)
		stroke.Thickness = 1.4
		stroke.Transparency = 0.25
		stroke.Parent = frame
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -12, 1, -4)
		label.Position = UDim2.fromOffset(6, 2)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(255, 224, 140)
		label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		label.TextStrokeTransparency = 0.3
		label.Text = titleDef.title
		label.Parent = frame
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 13
		limit.Parent = label
	end

	State.equipTitle = function(player, id)
		if not player or not player.Parent then
			return
		end
		ensurePeriods(player)
		if id == nil or id == "none" or id == "" then
			if not State.selectedTitle[player] then
				notify(player, "NO TITLE IS EQUIPPED")
				return
			end
			State.selectedTitle[player] = nil
			State.refreshPlayerTitle(player)
			notify(player, "TITLE REMOVED")
			SFX.atPlayer(player, "coin", 0.4)
			State.refreshChallengeUi(player)
			if savePlayer then
				task.spawn(function()
					savePlayer(player)
				end)
			end
			return
		end
		local def = ACHIEVEMENT_BY_ID[id]
		if not def or not def.title then
			return
		end
		if not (State.achievements[player] and State.achievements[player][id]) then
			notify(player, "TITLE LOCKED - " .. def.name .. ": " .. def.desc)
			return
		end
		if State.selectedTitle[player] == id then
			notify(player, "ALREADY SHOWING " .. def.title)
			return
		end
		State.selectedTitle[player] = id
		State.refreshPlayerTitle(player)
		notify(player, "TITLE EQUIPPED: " .. def.title)
		SFX.atPlayer(player, "levelUp", 0.5)
		State.refreshChallengeUi(player)
		if savePlayer then
			task.spawn(function()
				savePlayer(player)
			end)
		end
	end

	-- Builds the Survivor Challenges panel inside a player's HUD gui and returns
	-- a table of references used by State.refreshChallengeUi. Called from
	-- makeHUD. Buttons are wired to the ChallengeAction remote in the client.
	State.createChallengePanel = function(gui)
		if not gui then
			return nil
		end
		local panel = Instance.new("Frame")
		panel.Name = "ChallengePanel"
		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Position = UDim2.fromScale(0.5, 0.5)
		panel.Size = UDim2.new(0.64, 0, 0.84, 0)
		panel.BackgroundColor3 = Color3.fromRGB(13, 16, 23)
		panel.BackgroundTransparency = 0.04
		panel.BorderSizePixel = 0
		panel.Visible = false
		panel.Active = true
		panel.ZIndex = 30
		panel.Parent = gui

		local panelCorner = Instance.new("UICorner")
		panelCorner.CornerRadius = UDim.new(0, 14)
		panelCorner.Parent = panel
		local panelStroke = Instance.new("UIStroke")
		panelStroke.Color = Color3.fromRGB(240, 190, 70)
		panelStroke.Thickness = 2
		panelStroke.Transparency = 0.15
		panelStroke.Parent = panel

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.Position = UDim2.new(0.04, 0, 0.022, 0)
		title.Size = UDim2.new(0.74, 0, 0.052, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = Color3.fromRGB(255, 220, 130)
		title.Text = "SURVIVOR CHALLENGES"
		title.Parent = panel
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 22
		titleLimit.Parent = title

		local subtitle = Instance.new("TextLabel")
		subtitle.Name = "Subtitle"
		subtitle.Position = UDim2.new(0.04, 0, 0.076, 0)
		subtitle.Size = UDim2.new(0.78, 0, 0.028, 0)
		subtitle.BackgroundTransparency = 1
		subtitle.Font = Enum.Font.GothamBold
		subtitle.TextScaled = true
		subtitle.TextXAlignment = Enum.TextXAlignment.Left
		subtitle.TextColor3 = Color3.fromRGB(170, 180, 196)
		subtitle.Text = "DAILY + WEEKLY CHALLENGES  -  PERMANENT ACHIEVEMENTS  -  TITLES"
		subtitle.Parent = panel
		local subLimit = Instance.new("UITextSizeConstraint")
		subLimit.MaxTextSize = 10
		subLimit.Parent = subtitle

		local function makeButton(name, text, position, size, color, textColor, maxText)
			local button = Instance.new("TextButton")
			button.Name = name
			button.Text = text
			button.AutoButtonColor = true
			button.Position = position
			button.Size = size
			button.BackgroundColor3 = color
			button.BorderSizePixel = 0
			button.Font = Enum.Font.GothamBlack
			button.TextScaled = true
			button.TextColor3 = textColor or Color3.fromRGB(214, 220, 230)
			button.Active = true
			button.ZIndex = 31
			button.Parent = panel
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = button
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = maxText or 12
			limit.Parent = button
			return button
		end

		local closeButton = makeButton("ChallengeClose", "X", UDim2.new(0.965, 0, 0.02, 0),
			UDim2.new(0, 44, 0.052, 0), Color3.fromRGB(74, 34, 38), Color3.fromRGB(255, 220, 214), 14)
		closeButton.AnchorPoint = Vector2.new(1, 0)

		local tabs = {
			daily = makeButton("ChallengeTabDaily", "DAILY", UDim2.new(0.04, 0, 0.118, 0),
				UDim2.new(0.176, 0, 0.048, 0), Color3.fromRGB(34, 40, 54), nil, 11),
			weekly = makeButton("ChallengeTabWeekly", "WEEKLY", UDim2.new(0.224, 0, 0.118, 0),
				UDim2.new(0.176, 0, 0.048, 0), Color3.fromRGB(34, 40, 54), nil, 11),
			achievements = makeButton("ChallengeTabAchievements", "ACHIEVEMENTS", UDim2.new(0.408, 0, 0.118, 0),
				UDim2.new(0.176, 0, 0.048, 0), Color3.fromRGB(34, 40, 54), nil, 11),
			titles = makeButton("ChallengeTabTitles", "TITLES", UDim2.new(0.592, 0, 0.118, 0),
				UDim2.new(0.176, 0, 0.048, 0), Color3.fromRGB(34, 40, 54), nil, 11),
			index = makeButton("ChallengeTabIndex", "ZOMBIE INDEX", UDim2.new(0.776, 0, 0.118, 0),
				UDim2.new(0.176, 0, 0.048, 0), Color3.fromRGB(34, 40, 54), nil, 11),
		}

		local rows = {}
		for index = 1, PAGE_SIZE do
			local y = 0.182 + (index - 1) * 0.0625
			local button = Instance.new("TextButton")
			button.Name = "ChallengeRow" .. index
			button.Text = ""
			button.AutoButtonColor = false
			button.Position = UDim2.new(0.04, 0, y, 0)
			button.Size = UDim2.new(0.92, 0, 0.056, 0)
			button.BackgroundColor3 = Color3.fromRGB(24, 29, 40)
			button.BackgroundTransparency = 0.12
			button.BorderSizePixel = 0
			button.Active = true
			button.Visible = false
			button.ZIndex = 31
			button.Parent = panel
			local rowCorner = Instance.new("UICorner")
			rowCorner.CornerRadius = UDim.new(0, 8)
			rowCorner.Parent = button
			local rowStroke = Instance.new("UIStroke")
			rowStroke.Color = Color3.fromRGB(58, 68, 88)
			rowStroke.Thickness = 1
			rowStroke.Transparency = 0.45
			rowStroke.Parent = button

			local function rowLabel(name, pos, size, font, color, align, maxText)
				local label = Instance.new("TextLabel")
				label.Name = name
				label.Position = pos
				label.Size = size
				label.BackgroundTransparency = 1
				label.Font = font
				label.TextScaled = true
				label.TextXAlignment = align
				label.TextColor3 = color
				label.Text = ""
				label.ZIndex = 32
				label.Parent = button
				local limit = Instance.new("UITextSizeConstraint")
				limit.MaxTextSize = maxText
				limit.Parent = label
				return label
			end

			rows[index] = {
				button = button,
				title = rowLabel("Title", UDim2.new(0, 10, 0, 4), UDim2.new(0.52, 0, 0.44, 0),
					Enum.Font.GothamBlack, Color3.fromRGB(232, 236, 244), Enum.TextXAlignment.Left, 12),
				desc = rowLabel("Desc", UDim2.new(0, 10, 0.5, 2), UDim2.new(0.62, 0, 0.44, 0),
					Enum.Font.GothamBold, Color3.fromRGB(176, 186, 200), Enum.TextXAlignment.Left, 10),
				reward = rowLabel("Reward", UDim2.new(1, -10, 0, 4), UDim2.new(0.36, 0, 0.44, 0),
					Enum.Font.GothamBold, Color3.fromRGB(255, 214, 120), Enum.TextXAlignment.Right, 10),
				state = rowLabel("State", UDim2.new(1, -10, 0.5, 2), UDim2.new(0.36, 0, 0.44, 0),
					Enum.Font.GothamBlack, Color3.fromRGB(150, 160, 176), Enum.TextXAlignment.Right, 10),
			}
			rows[index].reward.AnchorPoint = Vector2.new(1, 0)
			rows[index].state.AnchorPoint = Vector2.new(1, 0)
		end

		local claimAll = makeButton("ChallengeClaimAll", "CLAIM ALL COMPLETED", UDim2.new(0.04, 0, 0.868, 0),
			UDim2.new(0.3, 0, 0.05, 0), Color3.fromRGB(38, 78, 52), Color3.fromRGB(176, 240, 196), 11)
		local prevButton = makeButton("ChallengePrev", "< PREV", UDim2.new(0.385, 0, 0.868, 0),
			UDim2.new(0.115, 0, 0.05, 0), Color3.fromRGB(38, 46, 62), nil, 10)
		local nextButton = makeButton("ChallengeNext", "NEXT >", UDim2.new(0.765, 0, 0.868, 0),
			UDim2.new(0.115, 0, 0.05, 0), Color3.fromRGB(38, 46, 62), nil, 10)

		local pageLabel = Instance.new("TextLabel")
		pageLabel.Name = "PageLabel"
		pageLabel.Position = UDim2.new(0.505, 0, 0.868, 0)
		pageLabel.Size = UDim2.new(0.255, 0, 0.05, 0)
		pageLabel.BackgroundTransparency = 1
		pageLabel.Font = Enum.Font.GothamBlack
		pageLabel.TextScaled = true
		pageLabel.TextColor3 = Color3.fromRGB(255, 224, 150)
		pageLabel.Text = ""
		pageLabel.ZIndex = 31
		pageLabel.Parent = panel
		local pageLimit = Instance.new("UITextSizeConstraint")
		pageLimit.MaxTextSize = 11
		pageLimit.Parent = pageLabel

		local hint = Instance.new("TextLabel")
		hint.Name = "Hint"
		hint.Position = UDim2.new(0.04, 0, 0.932, 0)
		hint.Size = UDim2.new(0.92, 0, 0.042, 0)
		hint.BackgroundTransparency = 1
		hint.Font = Enum.Font.GothamBold
		hint.TextScaled = true
		hint.TextColor3 = Color3.fromRGB(150, 160, 176)
		hint.Text = ""
		hint.ZIndex = 31
		hint.Parent = panel
		local hintLimit = Instance.new("UITextSizeConstraint")
		hintLimit.MaxTextSize = 9
		hintLimit.Parent = hint

		return {
			panel = panel,
			tabs = tabs,
			rows = rows,
			claimAll = claimAll,
			prev = prevButton,
			next = nextButton,
			pageLabel = pageLabel,
			hint = hint,
		}
	end

	local function pageCount(tab)
		if tab == "achievements" then
			return math.max(1, math.ceil(#ACHIEVEMENTS / PAGE_SIZE))
		elseif tab == "titles" then
			return math.max(1, math.ceil(#TITLE_ROWS / PAGE_SIZE))
		elseif tab == "index" then
			-- Page 1 = personal records, pages 2+ = the zombie index entries.
			return 1 + math.max(1, math.ceil(#INDEX_ZOMBIES / PAGE_SIZE))
		end
		return 1
	end

	State.refreshChallengeUi = function(player)
		local hud = State.hud[player]
		local ui = hud and hud.challenge
		if not ui or not ui.panel or not ui.panel.Visible then
			return
		end
		ensurePeriods(player)
		local tab = State.challengeTab[player] or "daily"
		if tab ~= "daily" and tab ~= "weekly" and tab ~= "achievements" and tab ~= "titles" and tab ~= "index" then
			tab = "daily"
			State.challengeTab[player] = tab
		end
		for name, button in pairs(ui.tabs) do
			local active = name == tab
			button.BackgroundColor3 = active and Color3.fromRGB(240, 190, 70) or Color3.fromRGB(34, 40, 54)
			button.TextColor3 = active and Color3.fromRGB(30, 24, 10) or Color3.fromRGB(214, 220, 230)
		end
		local totalPages = pageCount(tab)
		local page = math.clamp(math.floor(tonumber(State.challengePage[player]) or 1), 1, totalPages)
		State.challengePage[player] = page
		local paged = tab == "achievements" or tab == "titles" or tab == "index"
		ui.claimAll.Visible = tab == "daily" or tab == "weekly"
		ui.claimAll.Active = ui.claimAll.Visible
		ui.prev.Visible = paged
		ui.next.Visible = paged
		ui.prev.Active = paged
		ui.next.Active = paged

		for index = 1, PAGE_SIZE do
			local row = ui.rows[index]
			row.button.Visible = false
			if tab == "daily" or tab == "weekly" then
				local isDaily = tab == "daily"
				local defs = isDaily and dailyFor(dayIndex()) or weeklyFor(weekIndex())
				local def = defs[index]
				if def then
					local stats = isDaily and State.dailyStats[player] or State.weeklyStats[player]
					local claimed = isDaily and State.dailyClaimed[player] or State.weeklyClaimed[player]
					local raw = stats[def.stat] or 0
					local done = raw >= def.goal
					local isClaimed = claimed[def.id] == true
					row.button.Visible = true
					row.button.BackgroundColor3 = (done and not isClaimed) and Color3.fromRGB(28, 48, 34)
						or Color3.fromRGB(24, 29, 40)
					row.title.Text = def.title
					row.title.TextColor3 = isClaimed and Color3.fromRGB(146, 154, 168)
						or (done and Color3.fromRGB(255, 226, 140) or Color3.fromRGB(232, 236, 244))
					row.desc.Text = def.desc .. "  -  " .. formatProgressText(def.stat, raw, def.goal, true)
					row.reward.Text = "+" .. def.coins .. " coins  +" .. def.xp .. " XP"
					row.reward.TextColor3 = Color3.fromRGB(255, 214, 120)
					row.state.Text = isClaimed and "CLAIMED" or (done and "CLICK TO CLAIM" or "IN PROGRESS")
					row.state.TextColor3 = isClaimed and Color3.fromRGB(140, 148, 160)
						or (done and Color3.fromRGB(120, 235, 150) or Color3.fromRGB(150, 160, 176))
				end
			elseif tab == "achievements" then
				local def = ACHIEVEMENTS[(page - 1) * PAGE_SIZE + index]
				if def then
					local unlocked = State.achievements[player][def.id] == true
					local raw = achievementProgressFor(player, def.stat)
					row.button.Visible = true
					row.button.BackgroundColor3 = unlocked and Color3.fromRGB(34, 38, 26) or Color3.fromRGB(24, 29, 40)
					row.title.Text = (unlocked and "★ " or "") .. def.name
					row.title.TextColor3 = unlocked and Color3.fromRGB(255, 224, 140) or Color3.fromRGB(228, 232, 240)
					row.desc.Text = def.desc
						.. (def.title and ("  -  TITLE: " .. def.title) or "")
						.. "  -  " .. formatProgressText(def.stat, raw, def.goal, true)
					row.reward.Text = "+" .. def.coins .. " coins  +" .. def.xp .. " XP"
					row.reward.TextColor3 = unlocked and Color3.fromRGB(150, 200, 160) or Color3.fromRGB(255, 214, 120)
					row.state.Text = unlocked and "UNLOCKED" or "LOCKED"
					row.state.TextColor3 = unlocked and Color3.fromRGB(120, 235, 150) or Color3.fromRGB(140, 148, 160)
				end
			elseif tab == "titles" then
				local entry = TITLE_ROWS[(page - 1) * PAGE_SIZE + index]
				if entry then
					local unlocked = entry.achievement == nil or State.achievements[player][entry.achievement] == true
					local equipped = (State.selectedTitle[player] or "none") == entry.id
					row.button.Visible = true
					row.button.BackgroundColor3 = equipped and Color3.fromRGB(52, 42, 20) or Color3.fromRGB(24, 29, 40)
					row.title.Text = entry.name
					row.title.TextColor3 = equipped and Color3.fromRGB(255, 226, 140)
						or (unlocked and Color3.fromRGB(232, 236, 244) or Color3.fromRGB(112, 120, 134))
					row.desc.Text = unlocked and entry.desc or ("LOCKED  -  " .. entry.desc)
					row.reward.Text = entry.rewardText or ""
					row.reward.TextColor3 = Color3.fromRGB(220, 188, 110)
					row.state.Text = equipped and "EQUIPPED" or (unlocked and "CLICK TO EQUIP" or "LOCKED")
					row.state.TextColor3 = equipped and Color3.fromRGB(255, 214, 110)
						or (unlocked and Color3.fromRGB(120, 235, 150) or Color3.fromRGB(140, 148, 160))
				end
			else
				-- ZOMBIE INDEX tab: page 1 = personal records, pages 2+ = every
				-- zombie type with its lifetime kill count.
				if page == 1 then
					local life = State.lifetimeStats[player] or {}
					local indexTotal = 0
					local mostDef, mostCount = nil, 0
					for _, def in ipairs(INDEX_ZOMBIES) do
						local count = State.indexKillCount(player, def.variant)
						indexTotal += count
						if not def.boss and count > mostCount then
							mostDef = def
							mostCount = count
						end
					end
					local bossTotal = 0
					for _, def in ipairs(BOSS_INDEX_DEFS) do
						bossTotal += State.indexKillCount(player, def.variant)
					end
					local bestTime = math.max(State.bestSurvival[player] or 0, life.survive or 0)
					local totalKills = math.max(life.kills or 0, indexTotal)
					local cures = math.max(State.cures[player] or 0, life.cures or 0)
					local boss1 = State.indexKillCount(player, "boss1")
					local boss2 = State.indexKillCount(player, "boss2")
					local boss3 = State.indexKillCount(player, "boss3")
					local doctor = State.indexKillCount(player, "doctor")
					local mech = State.indexKillCount(player, "mech")
					local records = {
						{ title = "BEST SURVIVAL TIME", desc = "Longest single run in town (personal record)", value = formatDuration(bestTime), state = "PERSONAL RECORD", highlight = true },
						{ title = "BOSS KILLS", desc = "Every boss defeated: Abomination, Sprint Reaper, Colossus, Doctor and Mech", value = "x" .. bossTotal, state = "BOSS RECORD", highlight = bossTotal > 0 },
						{ title = "THE ABOMINATION", desc = "100-kill milestone boss at the fort gate", value = "x" .. boss1, state = "BOSS", highlight = boss1 > 0 },
						{ title = "SPRINT REAPER", desc = "300-kill milestone boss at the fort gate", value = "x" .. boss2, state = "BOSS", highlight = boss2 > 0 },
						{ title = "MUTANT COLOSSUS", desc = "500-kill milestone boss at the fort gate", value = "x" .. boss3, state = "BOSS", highlight = boss3 > 0 },
						{ title = "THE DOCTOR", desc = "Boss of the B7 Research Bunker (10-minute respawn)", value = "x" .. doctor, state = "BOSS", highlight = doctor > 0 },
						{ title = "ZOMBIE MECH", desc = "1,000-kill super boss (returns every 1,000 kills)", value = "x" .. mech, state = "BOSS", highlight = mech > 0 },
						{ title = "INFECTIONS ENDED", desc = "Times you cured the town in the End the Infection finale", value = "x" .. cures, state = "CURES", highlight = cures > 0 },
						{ title = "TOTAL ZOMBIES KILLED", desc = "Lifetime kills across every server", value = tostring(math.floor(totalKills)), state = "LIFETIME", highlight = totalKills > 0 },
						{ title = "MOST-KILLED ZOMBIE", desc = mostDef and ("Your favourite target: " .. mostDef.name) or "Kill a zombie to fill this in", value = mostDef and ("x" .. mostCount) or "-", state = "FAVOURITE", highlight = mostDef ~= nil },
					}
					for rowIndex = 1, PAGE_SIZE do
						local rec = records[rowIndex]
						if rec then
							local row = ui.rows[rowIndex]
							row.button.Visible = true
							row.button.BackgroundColor3 = rec.highlight and Color3.fromRGB(44, 38, 22) or Color3.fromRGB(24, 29, 40)
							row.title.Text = rec.title
							row.title.TextColor3 = rec.highlight and Color3.fromRGB(255, 224, 140) or Color3.fromRGB(232, 236, 244)
							row.desc.Text = rec.desc
							row.reward.Text = rec.value
							row.reward.TextColor3 = rec.highlight and Color3.fromRGB(255, 214, 120) or Color3.fromRGB(190, 198, 212)
							row.state.Text = rec.state
							row.state.TextColor3 = rec.highlight and Color3.fromRGB(120, 235, 150) or Color3.fromRGB(150, 160, 176)
						end
					end
				else
					local def = INDEX_ZOMBIES[(page - 2) * PAGE_SIZE + index]
					if def then
						local count = State.indexKillCount(player, def.variant)
						local seen = count > 0
						row.button.Visible = true
						row.button.BackgroundColor3 = seen
							and (def.boss and Color3.fromRGB(40, 30, 24) or Color3.fromRGB(26, 36, 44))
							or Color3.fromRGB(22, 26, 34)
						row.title.Text = def.name .. (def.boss and "  [BOSS]" or "")
						row.title.TextColor3 = seen
							and (def.boss and Color3.fromRGB(255, 166, 120) or Color3.fromRGB(232, 236, 244))
							or Color3.fromRGB(112, 120, 134)
						row.desc.Text = def.desc
						row.reward.Text = "KILLS  x" .. count
						row.reward.TextColor3 = seen and Color3.fromRGB(255, 214, 120) or Color3.fromRGB(116, 124, 138)
						row.state.Text = seen and (def.boss and "BOSS SLAIN" or "INDEXED") or "NOT YET SLAIN"
						row.state.TextColor3 = seen
							and (def.boss and Color3.fromRGB(255, 170, 126) or Color3.fromRGB(120, 235, 150))
							or Color3.fromRGB(130, 138, 152)
					end
				end
			end
		end

		if tab == "daily" then
			ui.pageLabel.Text = "RESETS IN " .. formatCountdown(dailyResetIn())
			ui.pageLabel.TextColor3 = Color3.fromRGB(255, 224, 150)
			ui.hint.Text = "CLICK A COMPLETED CHALLENGE TO CLAIM IT. DAILY CHALLENGES RESET AT 00:00 UTC."
		elseif tab == "weekly" then
			ui.pageLabel.Text = "RESETS IN " .. formatCountdown(weeklyResetIn())
			ui.pageLabel.TextColor3 = Color3.fromRGB(255, 224, 150)
			ui.hint.Text = "CLICK A COMPLETED CHALLENGE TO CLAIM IT. WEEKLY CHALLENGES RESET MONDAY 00:00 UTC."
		elseif tab == "achievements" then
			ui.pageLabel.Text = string.format("PAGE %d / %d", page, totalPages)
			ui.pageLabel.TextColor3 = Color3.fromRGB(200, 210, 226)
			ui.hint.Text = "ACHIEVEMENTS UNLOCK PERMANENTLY AND PAY OUT AUTOMATICALLY. MOST ALSO GRANT A TITLE."
		elseif tab == "titles" then
			ui.pageLabel.Text = string.format("PAGE %d / %d", page, totalPages)
			ui.pageLabel.TextColor3 = Color3.fromRGB(200, 210, 226)
			ui.hint.Text = "CLICK AN UNLOCKED TITLE TO SHOW IT ABOVE YOUR CHARACTER. TITLES COME FROM ACHIEVEMENTS."
		else
			ui.pageLabel.Text = string.format("%s  %d / %d", page == 1 and "RECORDS" or "ZOMBIE INDEX", page, totalPages)
			ui.pageLabel.TextColor3 = Color3.fromRGB(255, 224, 150)
			ui.hint.Text = page == 1
				and "PERSONAL RECORDS - BEST SURVIVAL TIME, BOSS KILLS AND TOTALS. PRESS NEXT FOR THE ZOMBIE INDEX."
				or "EVERY ZOMBIE TYPE YOU HAVE KILLED - LIFETIME COUNTS, SAVED FOREVER. PRESS PREV FOR YOUR RECORDS."
		end
	end

	State.openChallengeBoard = function(player)
		local hud = State.hud[player]
		local ui = hud and hud.challenge
		if not ui or not ui.panel then
			return
		end
		ensurePeriods(player)
		if not State.challengeTab[player] then
			State.challengeTab[player] = "daily"
		end
		if not State.challengePage[player] then
			State.challengePage[player] = 1
		end
		ui.panel.Visible = true
		State.refreshChallengeUi(player)
	end

	State.closeChallengeBoard = function(player)
		local hud = State.hud[player]
		local ui = hud and hud.challenge
		if ui and ui.panel then
			ui.panel.Visible = false
		end
	end

	State.challengeRowClicked = function(player, index)
		if not player or not player.Parent then
			return
		end
		local tab = State.challengeTab[player] or "daily"
		if tab == "daily" or tab == "weekly" then
			State.claimChallenge(player, tab, index)
		elseif tab == "titles" then
			local page = math.clamp(math.floor(tonumber(State.challengePage[player]) or 1), 1, pageCount("titles"))
			local entry = TITLE_ROWS[(page - 1) * PAGE_SIZE + (tonumber(index) or 0)]
			if entry then
				State.equipTitle(player, entry.id)
			end
		end
	end

	-- Client -> server: tab switch, claim row, claim all, page, close, title equip.
	-- (Titles are equipped through the same "claimRow" action while the TITLES
	-- tab is open; "equipTitle" is also accepted directly.)
	task.spawn(function(challengeEvent)
		challengeEvent.Name = "ChallengeAction"
		challengeEvent.Parent = ReplicatedStorage
		challengeEvent.OnServerEvent:Connect(function(player, action, arg)
			if type(action) ~= "string" then
				return
			end
			ensurePeriods(player)
			if action == "tab" then
				if arg == "daily" or arg == "weekly" or arg == "achievements" or arg == "titles" or arg == "index" then
					State.challengeTab[player] = arg
					State.challengePage[player] = 1
					State.refreshChallengeUi(player)
				end
			elseif action == "claimRow" then
				State.challengeRowClicked(player, arg)
			elseif action == "claimAll" then
				State.claimAllChallenges(player)
			elseif action == "page" then
				local tab = State.challengeTab[player] or "daily"
				local total = pageCount(tab)
				local page = math.floor(tonumber(State.challengePage[player]) or 1)
				page += (tonumber(arg) == -1) and -1 or 1
				State.challengePage[player] = math.clamp(page, 1, total)
				State.refreshChallengeUi(player)
			elseif action == "equipTitle" then
				State.equipTitle(player, arg)
			elseif action == "close" then
				State.closeChallengeBoard(player)
			end
		end)
	end, Instance.new("RemoteEvent"))

	-- Light loop: keeps periods rolling over (midnight / Monday UTC), unlocks
	-- state-derived achievements (level, notes, cures, bosses, survival) and
	-- keeps an open panel's progress + reset countdown fresh.
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Parent then
					ensurePeriods(player)
					State.checkAchievements(player)
					local hud = State.hud[player]
					if hud and hud.challenge and hud.challenge.panel.Visible then
						State.refreshChallengeUi(player)
					end
				end
			end
		end
	end)
end)

----------------------------------------------------------------
-- END THE INFECTION: the finale
----------------------------------------------------------------
-- After the Zombie Mech (1,000 kills) falls, its wreck holds a CURE CORE.
-- Take it to the CURE SYNTHESIZER inside Mercy Hospital and defend the lab
-- for 70 seconds while the cure is made. Then carry the CURE SERUM to the
-- BROADCAST BEACON outside the fort gate and survive the final stand for 85
-- seconds. The broadcast releases a cure wave that purifies every zombie and
-- ends the infection for that strain. The town is calm for 45 seconds, then a
-- tougher NEW STRAIN begins (zombies +30% HP per strain) and the whole finale
-- can be played again. Everything lives in State.finale* / State.cures so the
-- main chunk gains no new top-level locals. The setup runs inside task.spawn
-- (which executes immediately) so its locals live in a nested register frame
-- instead of the main chunk, which is at Luau's 200-register limit.
task.spawn(function()
	local FINALE = {
		labPos = Vector3.new(14, 0, -265),
		labFloorY = 0.3,
		labPadPos = Vector3.new(14, 0, -258.6),
		beaconPos = Vector3.new(0, 0, -24),
		coreDropPos = Vector3.new(0, 0, 12),
		labSeconds = 70,
		fortSeconds = 85,
		labHP = 1500,
		fortHP = 2000,
		hpPerExtraPlayer = 0.45,
		labRushers = 14,
		fortRushers = 18,
		labSpawnEvery = 1.7,
		fortSpawnEvery = 1.4,
		hitScale = 0.55,
		cooldown = 45,
		rewardCoins = 3000,
		rewardXP = 800,
		strainHPStep = 0.3,
		strainHPCap = 2.8,
	}
	local TINT_CORE = Color3.fromRGB(120, 255, 190)
	local TINT_SERUM = Color3.fromRGB(140, 225, 255)

	-- Weighted variant pools for the two defense waves.
	local LAB_MIX = {
		{ variant = "normal", weight = 30 },
		{ variant = "sprinter", weight = 18 },
		{ variant = "stalker", weight = 12 },
		{ variant = "runner", weight = 10 },
		{ variant = "bloater", weight = 8 },
		{ variant = "brute", weight = 9 },
		{ variant = "spitter", weight = 6 },
		{ variant = "juggernaut", weight = 4 },
		{ variant = "hivemother", weight = 2 },
	}
	local FORT_MIX = {
		{ variant = "normal", weight = 22 },
		{ variant = "sprinter", weight = 16 },
		{ variant = "stalker", weight = 12 },
		{ variant = "runner", weight = 12 },
		{ variant = "bloater", weight = 10 },
		{ variant = "brute", weight = 12 },
		{ variant = "spitter", weight = 6 },
		{ variant = "juggernaut", weight = 7 },
		{ variant = "hivemother", weight = 3 },
	}
	local CHASER_MIX = {
		{ variant = "normal", weight = 40 },
		{ variant = "runner", weight = 25 },
		{ variant = "sprinter", weight = 20 },
		{ variant = "stalker", weight = 10 },
		{ variant = "brute", weight = 5 },
	}
	local STRAIN_LABELS = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X" }

	local finale = {
		stage = "locked", -- locked | core | defend_lab | serum | defend_fort | cooldown
		cycle = 1,
		carrier = nil,
		carrierKind = nil,
		carrierPos = nil,
		aura = nil,
		pickup = nil,
		objective = nil,
		endsAt = 0,
		nextSpawnAt = 0,
		runKills = 0,
		cooldownEndsAt = 0,
		victoryAt = 0,
		victories = 0,
		queuedCore = false,
	}
	State.finale = finale
	local props = {}

	local function strainLabel(n)
		return STRAIN_LABELS[n] or tostring(n)
	end

	local function activePlayerCount()
		local count = 0
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and not playerInLobby(player) then
				count += 1
			end
		end
		return math.max(1, count)
	end

	-- Floating world label: dark rounded card with a bold title and a status line.
	local function makeWorldSign(adornee, offset, titleText, color)
		local gui = Instance.new("BillboardGui")
		gui.Name = "FinaleSign"
		gui.Size = UDim2.fromOffset(228, 64)
		gui.StudsOffset = offset
		gui.AlwaysOnTop = true
		gui.MaxDistance = 170
		gui.Adornee = adornee
		gui.Parent = adornee

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = Color3.fromRGB(12, 18, 22)
		frame.BackgroundTransparency = 0.12
		frame.Parent = gui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = frame

		local stroke = Instance.new("UIStroke")
		stroke.Color = color
		stroke.Thickness = 2
		stroke.Parent = frame

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -12, 0.46, 0)
		title.Position = UDim2.fromOffset(6, 5)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(240, 255, 248)
		title.Text = titleText
		title.Parent = frame
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 14
		titleLimit.Parent = title

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -12, 0.4, 0)
		sub.Position = UDim2.new(0, 6, 0.52, 0)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.TextColor3 = color
		sub.Text = ""
		sub.Parent = frame
		local subLimit = Instance.new("UITextSizeConstraint")
		subLimit.MaxTextSize = 10
		subLimit.Parent = sub

		return { gui = gui, frame = frame, stroke = stroke, title = title, sub = sub }
	end

	local function buildSynthesizer()
		local pos = FINALE.labPos
		local fy = FINALE.labFloorY
		local cabinet = newPart({
			Name = "CureSynthesizer",
			Size = Vector3.new(5, 2.6, 3.6),
			CFrame = CFrame.new(pos.X, fy + 1.3, pos.Z),
			Color = Color3.fromRGB(226, 234, 236),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = true,
		}, workspace)
		newPart({
			Name = "CureSynthesizerBase",
			Size = Vector3.new(5.3, 0.36, 3.9),
			CFrame = CFrame.new(pos.X, fy + 0.18, pos.Z),
			Color = Color3.fromRGB(48, 132, 122),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		newPart({
			Name = "CureSynthesizerLid",
			Size = Vector3.new(4.4, 0.42, 3.3),
			CFrame = CFrame.new(pos.X, fy + 5.15, pos.Z),
			Color = Color3.fromRGB(58, 74, 84),
			Material = Enum.Material.Metal,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local tank = newPart({
			Name = "CureSynthesizerTank",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(2.3, 1.9, 1.9),
			CFrame = CFrame.new(pos.X, fy + 3.8, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(96, 240, 190),
			Material = Enum.Material.Neon,
			Transparency = 0.22,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
		local glow = Instance.new("PointLight")
		glow.Brightness = 2.2
		glow.Range = 24
		glow.Color = Color3.fromRGB(120, 255, 205)
		glow.Parent = tank
		newPart({
			Name = "CureSynthesizerScreen",
			Size = Vector3.new(2.8, 1.15, 0.12),
			CFrame = CFrame.new(pos.X, fy + 1.7, pos.Z + 1.84),
			Color = Color3.fromRGB(18, 34, 38),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)

		local pad = newPart({
			Name = "CureSynthesizerPad",
			Size = Vector3.new(5.2, 0.08, 3.2),
			CFrame = CFrame.new(FINALE.labPadPos.X, fy + 0.04, FINALE.labPadPos.Z),
			Color = Color3.fromRGB(70, 220, 180),
			Material = Enum.Material.Neon,
			Transparency = 0.45,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 26
		click.Parent = cabinet
		click.MouseClick:Connect(function(player)
			State.finaleClickSynthesizer(player)
		end)
		local padClick = Instance.new("ClickDetector")
		padClick.MaxActivationDistance = 22
		padClick.Parent = pad
		padClick.MouseClick:Connect(function(player)
			State.finaleClickSynthesizer(player)
		end)

		local sign = makeWorldSign(cabinet, Vector3.new(0, 5.6, 0), "CURE SYNTHESIZER", Color3.fromRGB(120, 250, 205))
		return {
			cabinet = cabinet,
			tank = tank,
			glow = glow,
			pad = pad,
			sign = sign,
			bar = State.attachHealthBar(cabinet, FINALE.labHP, 4.4, true),
			lastStatus = "",
		}
	end

	local function buildBeacon()
		local pos = FINALE.beaconPos
		local base = newPart({
			Name = "CureBeaconBase",
			Size = Vector3.new(4.8, 1.2, 4.8),
			CFrame = CFrame.new(pos.X, 0.6, pos.Z),
			Color = Color3.fromRGB(46, 54, 64),
			Material = Enum.Material.Metal,
			CanCollide = true,
		}, workspace)
		newPart({
			Name = "CureBeaconPlinth",
			Size = Vector3.new(2.8, 0.5, 2.8),
			CFrame = CFrame.new(pos.X, 1.45, pos.Z),
			Color = Color3.fromRGB(74, 86, 98),
			Material = Enum.Material.Metal,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local mast = newPart({
			Name = "CureBeaconMast",
			Size = Vector3.new(0.8, 13.4, 0.8),
			CFrame = CFrame.new(pos.X, 8.3, pos.Z),
			Color = Color3.fromRGB(150, 160, 172),
			Material = Enum.Material.Metal,
			CanCollide = false,
			CanQuery = true,
		}, workspace)
		for index, ringY in ipairs({ 4.6, 7.6, 10.4 }) do
			newPart({
				Name = "CureBeaconRing" .. index,
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.45, 3.6, 3.6),
				CFrame = CFrame.new(pos.X, ringY, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(96, 214, 255),
				Material = Enum.Material.Neon,
				Transparency = 0.3,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
		end
		local orb = newPart({
			Name = "CureBeaconOrb",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(2.2, 2.2, 2.2),
			CFrame = CFrame.new(pos.X, 15.6, pos.Z),
			Color = Color3.fromRGB(140, 230, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.08,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)
		local light = Instance.new("PointLight")
		light.Brightness = 2.2
		light.Range = 40
		light.Color = Color3.fromRGB(120, 220, 255)
		light.Parent = orb
		newPart({
			Name = "CureBeaconPad",
			Size = Vector3.new(9.5, 0.06, 9.5),
			CFrame = CFrame.new(pos.X, 0.2, pos.Z),
			Color = Color3.fromRGB(86, 204, 246),
			Material = Enum.Material.Neon,
			Transparency = 0.55,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, workspace)

		for _, target in ipairs({ base, mast }) do
			local click = Instance.new("ClickDetector")
			click.MaxActivationDistance = 28
			click.Parent = target
			click.MouseClick:Connect(function(player)
				State.finaleClickBeacon(player)
			end)
		end

		local sign = makeWorldSign(orb, Vector3.new(0, 2.7, 0), "CURE BROADCAST BEACON", Color3.fromRGB(130, 220, 255))
		return {
			base = base,
			orb = orb,
			light = light,
			sign = sign,
			bar = State.attachHealthBar(base, FINALE.fortHP, 13.2, true),
			lastStatus = "",
		}
	end

	-- Local forward declarations (all live inside this block, not the main chunk).
	local spawnPickup, clearPickup
	local attachCarrierAura, clearCarrierAura, releaseCarrier, dropCarrierPickup
	local refreshSigns, countRushers, purgeRushers, purifyAll
	local spawnWaveOne, startLabDefense, startFortDefense, failObjective, completeLab, completeFort, finishVictory
	local unlockFinale, beginNextStrain

	local function makePickupModel(kind)
		local tint = kind == "core" and TINT_CORE or TINT_SERUM
		local titleText = kind == "core" and "CURE CORE" or "CURE SERUM"
		local model = Instance.new("Model")
		model.Name = "FinalePickup"
		model.Parent = workspace

		local root = newPart({
			Name = "PickupRoot",
			Size = Vector3.new(0.4, 0.4, 0.4),
			CFrame = CFrame.new(0, 0, 0),
			Transparency = 1,
			CanCollide = false,
			CanQuery = true,
			CastShadow = false,
		}, model)

		local body = newPart({
			Name = "PickupBody",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(2.1, 1.25, 1.25),
			CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color = tint,
			Material = Enum.Material.Neon,
			Transparency = 0.08,
			CanCollide = false,
			CanQuery = true,
			CastShadow = false,
		}, model)
		for _, side in ipairs({ -1, 1 }) do
			newPart({
				Name = "PickupCap",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.42, 1.55, 1.55),
				CFrame = CFrame.new(0, side * 1.05, 0) * CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(44, 52, 60),
				Material = Enum.Material.Metal,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, model)
		end
		newPart({
			Name = "PickupBeam",
			Size = Vector3.new(0.6, 80, 0.6),
			CFrame = CFrame.new(0, 40, 0),
			Color = tint,
			Material = Enum.Material.Neon,
			Transparency = 0.76,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}, model)
		local light = Instance.new("PointLight")
		light.Brightness = 2.6
		light.Range = 26
		light.Color = tint
		light.Parent = root

		local sign = makeWorldSign(root, Vector3.new(0, 3.4, 0), titleText, tint)
		sign.sub.Text = "CLICK TO TAKE"
		sign.sub.TextColor3 = Color3.fromRGB(240, 255, 248)

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 22
		click.Parent = body
		click.MouseClick:Connect(function(player)
			State.finaleTakePickup(player)
		end)

		model.PrimaryPart = root
		return model
	end

	clearPickup = function()
		local entry = finale.pickup
		if entry and entry.model then
			entry.model:Destroy()
		end
		finale.pickup = nil
	end

	spawnPickup = function(kind, position)
		clearPickup()
		local basePos = Vector3.new(
			math.clamp(position.X, MAP.minX + 8, MAP.maxX - 8),
			0,
			math.clamp(position.Z, MAP.minZ + 8, MAP.maxZ - 8)
		)
		local model = makePickupModel(kind)
		finale.pickup = { kind = kind, basePos = basePos, model = model }
		model:PivotTo(CFrame.new(basePos.X, basePos.Y + 1.75, basePos.Z))
	end

	clearCarrierAura = function()
		local aura = finale.aura
		if aura then
			if aura.Parent then
				aura:Destroy()
			end
			finale.aura = nil
		end
	end

	attachCarrierAura = function(player, kind)
		clearCarrierAura()
		local character = player and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		local tint = kind == "core" and TINT_CORE or TINT_SERUM
		local orb = Instance.new("Part")
		orb.Name = "FinaleCarrierAura"
		orb.Size = Vector3.new(1.05, 1.05, 1.05)
		orb.Shape = Enum.PartType.Ball
		orb.Material = Enum.Material.Neon
		orb.Color = tint
		orb.Transparency = 0.1
		orb.Anchored = false
		orb.CanCollide = false
		orb.CanQuery = false
		orb.CanTouch = false
		orb.Massless = true
		orb.CFrame = root.CFrame * CFrame.new(0, 3.3, -1.4)
		orb.Parent = workspace
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = orb
		weld.Parent = orb
		local light = Instance.new("PointLight")
		light.Brightness = 2.2
		light.Range = 18
		light.Color = tint
		light.Parent = orb
		finale.aura = orb
	end

	releaseCarrier = function()
		clearCarrierAura()
		finale.carrier = nil
		finale.carrierKind = nil
		finale.carrierPos = nil
	end

	dropCarrierPickup = function(player, position, reasonText)
		if not player or finale.carrier ~= player then
			return
		end
		local kind = finale.carrierKind or (finale.stage == "serum" and "serum" or "core")
		local pos = position or finale.carrierPos
		if not pos then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				pos = root.Position
			end
		end
		if not pos then
			pos = kind == "serum" and Vector3.new(FINALE.labPos.X, 0, FINALE.labPos.Z + 7.5) or FINALE.coreDropPos
		end
		releaseCarrier()
		spawnPickup(kind, pos)
		local label = kind == "core" and "CURE CORE" or "CURE SERUM"
		local who = player.Parent and player.DisplayName or "A SURVIVOR"
		announce(who .. " DROPPED THE " .. label .. " - IT IS MARKED BY A LIGHT BEAM")
		if reasonText and player.Parent then
			notify(player, reasonText)
		end
		refreshSigns(os.clock())
	end

	countRushers = function()
		local count = 0
		for _, zombie in ipairs(State.zombies) do
			if not zombie.dead and zombie.finaleRush then
				count += 1
			end
		end
		return count
	end

	purgeRushers = function()
		for index = #State.zombies, 1, -1 do
			local zombie = State.zombies[index]
			if zombie.finaleRush then
				if not zombie.dead then
					zombie.dead = true
					State.zombieByModel[zombie.model] = nil
					popEffect(zombie.model:GetPivot().Position)
					zombie.model:Destroy()
				end
				table.remove(State.zombies, index)
			end
		end
	end

	purifyAll = function()
		local count = 0
		for index = #State.zombies, 1, -1 do
			local zombie = State.zombies[index]
			local spared = zombie.dead or zombie.kind == "bunker" or zombie.variant == "mech"
			if not spared then
				zombie.dead = true
				if zombie.special and cleanupBossSpecial then
					cleanupBossSpecial(zombie)
				end
				State.zombieByModel[zombie.model] = nil
				popEffect(zombie.model:GetPivot().Position)
				zombie.model:Destroy()
				table.remove(State.zombies, index)
				count += 1
			end
		end
		return count
	end

	local function pickWeighted(mix)
		local total = 0
		for _, entry in ipairs(mix) do
			total += entry.weight
		end
		local roll = math.random() * total
		for _, entry in ipairs(mix) do
			roll -= entry.weight
			if roll <= 0 then
				return entry.variant
			end
		end
		return mix[1].variant
	end

	local function labSpawnPoint()
		for _ = 1, 48 do
			local angle = math.random() * math.pi * 2
			local radius = 24 + math.random() * 22
			local x = FINALE.labPos.X + math.cos(angle) * radius
			local z = FINALE.labPos.Z + math.sin(angle) * radius
			if x > MAP.minX + 10 and x < MAP.maxX - 10 and z > MAP.minZ + 7 and z < MAP.maxZ - 10 then
				local point = Vector3.new(x, 0, z)
				if not insideBuilding(point) and not insideBase(point) then
					return point
				end
			end
		end
		return Vector3.new(randRange(-3, 3), 0, -204)
	end

	local function fortSpawnPoint()
		for _ = 1, 48 do
			local angle = math.random() * math.pi * 2
			local radius = 23 + math.random() * 21
			local x = math.cos(angle) * radius
			local z = FINALE.beaconPos.Z + math.sin(angle) * radius
			if x > MAP.minX + 10 and x < MAP.maxX - 10 and z > -29 and z < MAP.maxZ - 10 then
				local point = Vector3.new(x, 0, z)
				if not insideBuilding(point) and not insideBase(point) then
					return point
				end
			end
		end
		return Vector3.new(randRange(-10, 10), 0, 28)
	end

	-- One defense-wave zombie. About 1 in 5 is a normal chaser that goes for the
	-- players; the rest are "finale rushers" that beeline for the cure machine.
	spawnWaveOne = function(point, mix)
		local chaser = math.random() < 0.2
		local variant = pickWeighted(chaser and CHASER_MIX or mix)
		local zombie = spawnZombieAt(point, "ambient", nil, variant)
		if not zombie then
			return false
		end
		zombie.lastAttack = -10
		if chaser then
			zombie.finaleChaser = true
		else
			zombie.finaleRush = true
			zombie.finaleAngle = math.random() * math.pi * 2
		end
		popEffect(point + Vector3.new(0, 2, 0))
		return true
	end

	refreshSigns = function(now)
		local stage = finale.stage
		local synthStatus, synthColor
		local beaconStatus, beaconColor
		if stage == "locked" then
			synthStatus = "OFFLINE - NEEDS THE CURE CORE"
			synthColor = Color3.fromRGB(170, 182, 190)
			beaconStatus = "OFFLINE - NEEDS THE CURE SERUM"
			beaconColor = Color3.fromRGB(170, 182, 190)
		elseif stage == "core" then
			if finale.carrier and finale.carrier.Parent then
				synthStatus = "READY - " .. finale.carrier.DisplayName .. " MUST BRING THE CORE HERE"
			else
				synthStatus = "CLICK WITH THE CURE CORE TO START SYNTHESIS"
			end
			synthColor = TINT_CORE
			beaconStatus = "NEEDS THE CURE SERUM - FINISH THE CURE FIRST"
			beaconColor = Color3.fromRGB(170, 182, 190)
		elseif stage == "defend_lab" then
			local obj = finale.objective
			synthStatus = string.format(
				"SYNTHESIZING - %ds - %d HP",
				math.max(0, math.ceil(finale.endsAt - now)),
				obj and math.max(0, math.ceil(obj.hp)) or 0
			)
			synthColor = Color3.fromRGB(120, 255, 190)
			beaconStatus = "NEEDS THE CURE SERUM - FINISH THE CURE FIRST"
			beaconColor = Color3.fromRGB(170, 182, 190)
		elseif stage == "serum" then
			synthStatus = "CURE READY - CLICK THE CURE SERUM TO CARRY IT"
			synthColor = TINT_SERUM
			if finale.carrier and finale.carrier.Parent then
				beaconStatus = "READY - " .. finale.carrier.DisplayName .. " MUST BRING THE SERUM HERE"
			else
				beaconStatus = "CLICK WITH THE CURE SERUM TO START THE BROADCAST"
			end
			beaconColor = TINT_SERUM
		elseif stage == "defend_fort" then
			local obj = finale.objective
			synthStatus = "CURE SYNTHESIZED"
			synthColor = Color3.fromRGB(170, 182, 190)
			beaconStatus = string.format(
				"BROADCASTING - %ds - %d HP",
				math.max(0, math.ceil(finale.endsAt - now)),
				obj and math.max(0, math.ceil(obj.hp)) or 0
			)
			beaconColor = Color3.fromRGB(120, 220, 255)
		else
			synthStatus = "CURE COMPLETE"
			synthColor = Color3.fromRGB(255, 226, 150)
			beaconStatus = "CURE BROADCAST - TOWN CLEARED"
			beaconColor = Color3.fromRGB(255, 226, 150)
		end
		local synth = props.synth
		if synth and synth.lastStatus ~= synthStatus then
			synth.lastStatus = synthStatus
			synth.sign.sub.Text = synthStatus
			synth.sign.sub.TextColor3 = synthColor
			synth.sign.stroke.Color = synthColor
		end
		local beacon = props.beacon
		if beacon and beacon.lastStatus ~= beaconStatus then
			beacon.lastStatus = beaconStatus
			beacon.sign.sub.Text = beaconStatus
			beacon.sign.sub.TextColor3 = beaconColor
			beacon.sign.stroke.Color = beaconColor
		end
	end

	unlockFinale = function()
		local now = os.clock()
		finale.stage = "core"
		releaseCarrier()
		spawnPickup("core", FINALE.coreDropPos)
		announce("THE ZOMBIE MECH'S WRECK HOLDS A CURE CORE! CARRY IT TO THE CURE LAB IN MERCY HOSPITAL")
		for _, player in ipairs(Players:GetPlayers()) do
			showMessage(player, "NEW GOAL: END THE INFECTION\nTAKE THE CURE CORE FROM THE MECH WRECK AT THE FORT GATE TO MERCY HOSPITAL", 5.5)
			SFX.atPlayer(player, "levelUp", 0.5)
		end
		refreshSigns(now)
	end

	startLabDefense = function(starter)
		local now = os.clock()
		local count = activePlayerCount()
		local hp = math.floor(FINALE.labHP * (1 + FINALE.hpPerExtraPlayer * (count - 1)) + 0.5)
		finale.stage = "defend_lab"
		finale.endsAt = now + FINALE.labSeconds
		finale.nextSpawnAt = now + 1.2
		finale.runKills = 0
		finale.objective = {
			kind = "lab",
			pos = FINALE.labPos,
			ring = 3.15,
			hp = hp,
			maxHP = hp,
			bar = props.synth.bar,
		}
		State.updateHealthBar(props.synth.bar, hp, hp)
		-- Clear the hospital's own interior horde so the defense is not a pile-on.
		local hospital = State.buildingAt(Vector3.new(0, 0, FINALE.labPos.Z))
		if hospital then
			for index = #State.zombies, 1, -1 do
				local zombie = State.zombies[index]
				if not zombie.dead and zombie.kind == "interior" and zombie.building == hospital then
					zombie.dead = true
					State.zombieByModel[zombie.model] = nil
					popEffect(zombie.model:GetPivot().Position)
					zombie.model:Destroy()
					table.remove(State.zombies, index)
				end
			end
			State.hordePopulated[hospital] = true
		end
		announce("CURE SYNTHESIS STARTED - DEFEND THE SYNTHESIZER IN MERCY HOSPITAL FOR " .. FINALE.labSeconds .. " SECONDS!")
		for _, player in ipairs(Players:GetPlayers()) do
			showMessage(player, "DEFEND THE SYNTHESIZER\nZOMBIES ARE COMING FOR IT - KEEP THEM OFF IT", 4)
			SFX.atPlayer(player, "levelUp", 0.5)
		end
		refreshSigns(now)
	end

	startFortDefense = function(starter)
		local now = os.clock()
		local count = activePlayerCount()
		local hp = math.floor(FINALE.fortHP * (1 + FINALE.hpPerExtraPlayer * (count - 1)) + 0.5)
		finale.stage = "defend_fort"
		finale.endsAt = now + FINALE.fortSeconds
		finale.nextSpawnAt = now + 1.2
		finale.runKills = 0
		finale.objective = {
			kind = "fort",
			pos = FINALE.beaconPos,
			ring = 3.7,
			hp = hp,
			maxHP = hp,
			bar = props.beacon.bar,
		}
		State.updateHealthBar(props.beacon.bar, hp, hp)
		announce("CURE BROADCAST STARTED - DEFEND THE BEACON AT THE FORT GATE FOR " .. FINALE.fortSeconds .. " SECONDS!")
		for _, player in ipairs(Players:GetPlayers()) do
			showMessage(player, "FINAL STAND - DEFEND THE BEACON\nKEEP THE ZOMBIES OFF IT UNTIL THE BROADCAST FINISHES", 4)
			SFX.atPlayer(player, "levelUp", 0.5)
		end
		refreshSigns(now)
	end

	failObjective = function()
		local obj = finale.objective
		if not obj then
			return
		end
		local kind = obj.kind
		finale.objective = nil
		State.updateHealthBar(obj.bar, 1, 1)
		purgeRushers()
		if kind == "lab" then
			finale.stage = "core"
			spawnPickup("core", Vector3.new(FINALE.labPos.X, 0, FINALE.labPos.Z + 7.5))
			announce("THE SYNTHESIZER WAS OVERWHELMED! THE CURE CORE SURVIVED - TAKE IT AND TRY AGAIN")
			for _, player in ipairs(Players:GetPlayers()) do
				showMessage(player, "THE SYNTHESIZER FELL!\nTHE CURE CORE SURVIVED - CLICK IT AT THE LAB TO TRY AGAIN", 4.5)
			end
		else
			finale.stage = "serum"
			spawnPickup("serum", Vector3.new(FINALE.beaconPos.X + 6, 0, FINALE.beaconPos.Z + 5))
			announce("THE BEACON OVERLOADED! THE CURE SERUM WAS EJECTED - TAKE IT AND TRY AGAIN")
			for _, player in ipairs(Players:GetPlayers()) do
				showMessage(player, "THE BEACON FELL!\nTHE CURE SERUM WAS EJECTED - CLICK IT TO TRY AGAIN", 4.5)
			end
		end
		refreshSigns(os.clock())
	end

	completeLab = function()
		local obj = finale.objective
		if obj then
			State.updateHealthBar(obj.bar, 1, 1)
		end
		finale.objective = nil
		purgeRushers()
		finale.stage = "serum"
		spawnPickup("serum", Vector3.new(FINALE.labPos.X, 0, FINALE.labPos.Z + 7.5))
		announce("THE CURE IS SYNTHESIZED! CARRY THE CURE SERUM TO THE BROADCAST BEACON AT THE FORT GATE")
		for _, player in ipairs(Players:GetPlayers()) do
			showMessage(player, "CURE SYNTHESIZED!\nTAKE THE CURE SERUM TO THE BROADCAST BEACON AT THE FORT GATE", 4.5)
			SFX.atPlayer(player, "levelUp", 0.5)
		end
		refreshSigns(os.clock())
	end

	finishVictory = function()
		local now = os.clock()
		local f = finale
		local obj = f.objective
		if obj then
			State.updateHealthBar(obj.bar, 1, 1)
		end
		f.objective = nil
		purgeRushers()
		f.stage = "cooldown"
		f.victoryAt = now
		f.cooldownEndsAt = now + FINALE.cooldown
		f.victories += 1
		State.pendingRespawns = {}
		local purified = purifyAll()
		-- Cure blast: every bump of CurePulseSeq makes clients draw an expanding
		-- cyan-green dome from (CurePulseX, CurePulseZ) plus a screen flash.
		State.finalePulseSeq = (State.finalePulseSeq or 0) + 1
		workspace:SetAttribute("CurePulseX", FINALE.beaconPos.X)
		workspace:SetAttribute("CurePulseZ", FINALE.beaconPos.Z)
		workspace:SetAttribute("CurePulseSeq", State.finalePulseSeq)
		State.setWeather("clear", FINALE.cooldown + 14, true)
		local names = {}
		for _, player in ipairs(Players:GetPlayers()) do
			table.insert(names, player.DisplayName)
		end
		local who = #names > 0 and table.concat(names, ", ") or "A SURVIVOR"
		announce("THE INFECTION IS OVER! " .. who .. " CURED THE TOWN ON DAY " .. (State.dayNumber or 1)
			.. " - STRAIN " .. strainLabel(f.cycle) .. " CURED (" .. purified .. " ZOMBIES PURIFIED)")
		for _, player in ipairs(Players:GetPlayers()) do
			local stats = getStats(player)
			if stats then
				stats.Coins.Value += FINALE.rewardCoins
			end
			State.addXP(player, FINALE.rewardXP)
			State.cures[player] = (State.cures[player] or 0) + 1
			if State.trackStat then
				State.trackStat(player, "cures", 1)
			end
			State.ownedSkins[player] = State.ownedSkins[player] or {}
			local firstCure = not State.ownedSkins[player].cure
			State.ownedSkins[player].cure = true
			State.skin[player] = "cure"
			equipWeapon(player, State.weapon[player] or "pistol")
			showMessage(
				player,
				"THE INFECTION IS OVER!\nSTRAIN " .. strainLabel(f.cycle) .. " CURED  -  +" .. FINALE.rewardCoins .. " COINS  -  +" .. FINALE.rewardXP .. " XP\n"
					.. (firstCure and "CUREBORN SKIN UNLOCKED AND EQUIPPED!" or "CUREBORN SKIN RE-EQUIPPED!")
					.. " (CURES: " .. tostring(State.cures[player]) .. ")",
				7
			)
			SFX.atPlayer(player, "levelUp", 0.7)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				coinPopup(root.Position, FINALE.rewardCoins)
				floatingText(root.Position, "+" .. FINALE.rewardXP .. " XP", Color3.fromRGB(150, 240, 210))
			end
			task.spawn(function()
				savePlayer(player)
			end)
		end
		refreshSigns(now)
	end

	completeFort = function()
		finishVictory()
	end

	beginNextStrain = function()
		local f = finale
		f.cycle += 1
		f.stage = "locked"
		State.setWeather("clear", 20, true)
		local nextMechAt = State.nextMechKills
		announce("STRAIN " .. strainLabel(f.cycle) .. " EMERGES - THE DEAD ARE RISING AGAIN! NEXT MECH AT "
			.. tostring(nextMechAt) .. " KILLS - END THE INFECTION AGAIN")
		for _, player in ipairs(Players:GetPlayers()) do
			showMessage(
				player,
				"STRAIN " .. strainLabel(f.cycle) .. " BEGINS\nZOMBIES ARE TOUGHER NOW - END THE INFECTION AGAIN AT THE NEXT MECH",
				5
			)
			SFX.atPlayer(player, "coin", 0.5)
		end
		if f.queuedCore then
			f.queuedCore = false
			unlockFinale()
		end
		refreshSigns(os.clock())
	end

	-- Called by onMechKilled (every Mech kill, first one included).
	State.finaleOnMechKilled = function(mech, killer)
		if finale.stage ~= "locked" then
			-- A Mech fell while a cure attempt or the calm spell was running:
			-- hold its core for the next strain so the chain never breaks.
			finale.queuedCore = true
			return
		end
		unlockFinale()
	end

	State.finaleOnPlayerDied = function(player)
		dropCarrierPickup(player, nil, nil)
	end

	State.finaleOnPlayerLeft = function(player)
		dropCarrierPickup(player, nil, nil)
	end

	State.finaleTakePickup = function(player)
		local entry = finale.pickup
		if not entry then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 or playerInLobby(player) then
			return
		end
		local kind = entry.kind
		clearPickup()
		finale.carrier = player
		finale.carrierKind = kind
		local root = character:FindFirstChild("HumanoidRootPart")
		finale.carrierPos = root and root.Position or entry.basePos
		attachCarrierAura(player, kind)
		if kind == "core" then
			announce(player.DisplayName .. " HAS THE CURE CORE - ESCORT THEM TO THE CURE LAB IN MERCY HOSPITAL")
		else
			announce(player.DisplayName .. " HAS THE CURE SERUM - ESCORT THEM TO THE BROADCAST BEACON AT THE FORT GATE")
		end
		SFX.atPlayer(player, "levelUp", 0.45)
		refreshSigns(os.clock())
	end

	State.finaleClickSynthesizer = function(player)
		local stage = finale.stage
		if stage == "core" then
			if finale.carrier == player then
				releaseCarrier()
				startLabDefense(player)
			elseif finale.carrier and finale.carrier.Parent then
				notify(player, "THE CURE CORE IS WITH " .. finale.carrier.DisplayName .. " - THEY MUST BRING IT HERE")
			else
				notify(player, "PICK UP THE CURE CORE FIRST - LOOK FOR THE LIGHT BEAM AT THE MECH WRECK")
			end
		elseif stage == "defend_lab" then
			notify(player, "SYNTHESIS IN PROGRESS - KEEP THE ZOMBIES OFF THE SYNTHESIZER!")
		elseif stage == "serum" then
			notify(player, "THE CURE IS READY - CARRY THE CURE SERUM TO THE BEACON AT THE FORT GATE")
		elseif stage == "defend_fort" then
			notify(player, "THE BROADCAST IS RUNNING - DEFEND THE BEACON!")
		elseif stage == "cooldown" then
			notify(player, "THE TOWN IS CURED - ENJOY THE CALM BEFORE THE NEXT STRAIN")
		else
			notify(player, "THE SYNTHESIZER IS DARK - IT NEEDS THE CURE CORE FROM THE ZOMBIE MECH")
		end
	end

	State.finaleClickBeacon = function(player)
		local stage = finale.stage
		if stage == "serum" then
			if finale.carrier == player then
				releaseCarrier()
				startFortDefense(player)
			elseif finale.carrier and finale.carrier.Parent then
				notify(player, "THE CURE SERUM IS WITH " .. finale.carrier.DisplayName .. " - THEY MUST BRING IT HERE")
			else
				notify(player, "PICK UP THE CURE SERUM FIRST - IT IS WAITING IN MERCY HOSPITAL")
			end
		elseif stage == "defend_fort" then
			notify(player, "BROADCAST IN PROGRESS - KEEP THE ZOMBIES OFF THE BEACON!")
		elseif stage == "cooldown" then
			notify(player, "THE CURE HAS ALREADY BEEN BROADCAST - THE TOWN IS AT PEACE")
		else
			notify(player, "THE BEACON IS OFFLINE - IT NEEDS THE CURE SERUM FROM THE HOSPITAL LAB")
		end
	end

	-- Zombie loop hook: where a finale rusher should stand to pound the machine.
	State.finaleZombieTarget = function(zombie)
		local f = State.finale
		if not zombie.finaleRush or not f or not f.objective then
			return nil
		end
		local obj = f.objective
		local angle = zombie.finaleAngle or 0
		local ring = obj.ring or 3.2
		return Vector3.new(obj.pos.X + math.cos(angle) * ring, 0, obj.pos.Z + math.sin(angle) * ring)
	end

	-- Zombie loop hook: one bite out of the synthesizer / beacon.
	State.finaleHitObjective = function(zombie)
		local f = State.finale
		local obj = f and f.objective
		if not obj or obj.hp <= 0 then
			return
		end
		if f.stage ~= "defend_lab" and f.stage ~= "defend_fort" then
			return
		end
		local amount = math.max(4, math.floor((zombie.damage or 8) * FINALE.hitScale + 0.5))
		obj.hp = math.max(0, obj.hp - amount)
		if math.random() < 0.35 then
			floatingText(Vector3.new(obj.pos.X, 6.5, obj.pos.Z), "-" .. amount, Color3.fromRGB(255, 120, 100))
		end
	end

	-- New Strain difficulty hook used by spawnZombieAt.
	State.finaleStrainMul = function(variant)
		local f = State.finale
		if not f or f.cycle <= 1 or BOSS_INFO[variant] then
			return 1
		end
		return math.min(FINALE.strainHPCap, 1 + (f.cycle - 1) * FINALE.strainHPStep)
	end

	State.finaleSpawnBlocked = function()
		return State.finale ~= nil and State.finale.stage == "cooldown"
	end

	State.finaleAmbientCap = function()
		local f = State.finale
		if not f then
			return nil
		end
		if f.stage == "cooldown" then
			return 0
		end
		if f.stage == "defend_lab" or f.stage == "defend_fort" then
			return 10
		end
		return nil
	end

	-- HUD objective tracker (top centre, under the day/night timer).
	State.finaleHudLines = function(player)
		local f = State.finale
		local now = os.clock()
		local stage = f.stage
		if stage == "locked" then
			return nil
		end
		if stage == "core" then
			local sub
			if f.carrier == player then
				sub = "YOU CARRY THE CURE CORE - TAKE IT TO THE CURE LAB IN MERCY HOSPITAL (SOUTH END OF TOWN)"
			elseif f.carrier and f.carrier.Parent then
				sub = f.carrier.DisplayName .. " HAS THE CURE CORE - ESCORT THEM TO MERCY HOSPITAL"
			else
				sub = "TAKE THE CURE CORE FROM THE MECH WRECK AT THE FORT GATE - CLICK IT TO CARRY IT"
			end
			return "END THE INFECTION - RECOVER THE CURE CORE", sub, Color3.fromRGB(140, 245, 205)
		elseif stage == "defend_lab" then
			local obj = f.objective
			if not obj then
				return nil
			end
			local left = math.max(0, math.ceil(f.endsAt - now))
			local title = string.format("DEFEND THE SYNTHESIZER - %ds", left)
			local sub = string.format(
				"SYNTHESIZER %d / %d HP - STOP ZOMBIES REACHING IT IN MERCY HOSPITAL",
				math.max(0, math.ceil(obj.hp)),
				obj.maxHP
			)
			local tint = obj.hp < obj.maxHP * 0.3 and Color3.fromRGB(255, 130, 110) or Color3.fromRGB(140, 245, 205)
			return title, sub, tint
		elseif stage == "serum" then
			local sub
			if f.carrier == player then
				sub = "YOU CARRY THE CURE SERUM - REACH THE BROADCAST BEACON AT THE FORT GATE"
			elseif f.carrier and f.carrier.Parent then
				sub = f.carrier.DisplayName .. " HAS THE CURE SERUM - ESCORT THEM TO THE FORT GATE BEACON"
			else
				sub = "TAKE THE CURE SERUM FROM THE SYNTHESIZER IN MERCY HOSPITAL - CLICK IT TO CARRY IT"
			end
			return "END THE INFECTION - DELIVER THE CURE SERUM", sub, Color3.fromRGB(150, 225, 255)
		elseif stage == "defend_fort" then
			local obj = f.objective
			if not obj then
				return nil
			end
			local left = math.max(0, math.ceil(f.endsAt - now))
			local title = string.format("FINAL STAND - DEFEND THE BEACON - %ds", left)
			local sub = string.format(
				"BEACON %d / %d HP - PROTECT THE BROADCAST AT THE FORT GATE",
				math.max(0, math.ceil(obj.hp)),
				obj.maxHP
			)
			local tint = obj.hp < obj.maxHP * 0.3 and Color3.fromRGB(255, 130, 110) or Color3.fromRGB(150, 225, 255)
			return title, sub, tint
		elseif stage == "cooldown" then
			local left = math.max(0, math.ceil(f.cooldownEndsAt - now))
			return string.format("INFECTION ENDED - STRAIN %s CURED!", strainLabel(f.cycle)),
				string.format("THE TOWN IS AT PEACE - NEXT STRAIN IN %ds", left),
				Color3.fromRGB(255, 226, 150)
		end
		return nil
	end

	-- Compass waypoint for the finale (read by updateHUD, which copies it onto
	-- the player's ObjectiveX / ObjectiveZ / ObjectiveLabel attributes for the
	-- client compass). Returns world x, z and a short label, or nil.
	State.finaleWaypoint = function(player)
		local f = State.finale
		local stage = f.stage
		if stage == "core" then
			if f.carrier == player then
				return FINALE.labPos.X, FINALE.labPos.Z, "CURE LAB"
			elseif f.pickup then
				return f.pickup.basePos.X, f.pickup.basePos.Z, f.pickup.kind == "core" and "CURE CORE" or "CURE SERUM"
			elseif f.carrier and f.carrier.Parent then
				local pos = f.carrierPos
				return (pos and pos.X or FINALE.labPos.X), (pos and pos.Z or FINALE.labPos.Z), "CORE CARRIER"
			end
		elseif stage == "defend_lab" then
			return FINALE.labPos.X, FINALE.labPos.Z, "SYNTHESIZER"
		elseif stage == "serum" then
			if f.carrier == player then
				return FINALE.beaconPos.X, FINALE.beaconPos.Z, "BEACON"
			elseif f.pickup then
				return f.pickup.basePos.X, f.pickup.basePos.Z, f.pickup.kind == "core" and "CURE CORE" or "CURE SERUM"
			elseif f.carrier and f.carrier.Parent then
				local pos = f.carrierPos
				return (pos and pos.X or FINALE.beaconPos.X), (pos and pos.Z or FINALE.beaconPos.Z), "SERUM CARRIER"
			end
		elseif stage == "defend_fort" then
			return FINALE.beaconPos.X, FINALE.beaconPos.Z, "BEACON"
		end
		return nil
	end

	-- Studio-only helper pad at the fort (never created in the live game):
	-- each click moves the finale one step forward so the whole flow can be
	-- tested without grinding to 1,000 kills and killing the Mech first.
	State.finaleTestAdvance = function(player)
		if not RunService:IsStudio() then
			return
		end
		local f = finale
		local now = os.clock()
		if f.stage == "locked" then
			unlockFinale()
			notify(player, "STUDIO TEST: FINALE UNLOCKED")
		elseif f.stage == "core" or f.stage == "serum" then
			if f.pickup then
				State.finaleTakePickup(player)
				notify(player, "STUDIO TEST: PICKED UP THE CURE " .. (f.carrierKind == "core" and "CORE" or "SERUM"))
			elseif f.carrier then
				notify(player, "STUDIO TEST: " .. f.carrier.DisplayName .. " ALREADY HAS IT")
			else
				notify(player, "STUDIO TEST: NOTHING TO PICK UP")
			end
		elseif f.stage == "defend_lab" or f.stage == "defend_fort" then
			f.endsAt = now - 1
			notify(player, "STUDIO TEST: DEFENSE TIMER SKIPPED")
		elseif f.stage == "cooldown" then
			f.cooldownEndsAt = now - 1
			notify(player, "STUDIO TEST: CALM SPELL SKIPPED")
		end
	end

	State.finaleBuildWorld = function()
		props.synth = buildSynthesizer()
		props.beacon = buildBeacon()
		refreshSigns(os.clock())
		if RunService:IsStudio() then
			local testPad = makePad(Vector3.new(20, 0.3, -88), Color3.fromRGB(150, 235, 190), function(player)
				State.finaleTestAdvance(player)
			end)
			testPad.title.Text = "FINALE TEST"
			testPad.price.Text = "STUDIO ONLY"
			testPad.blurb.Text = "Click to unlock / skip a step"
		end
	end

	-- The finale loop (every 0.2s): pickup bob, carrier safety, defense timer,
	-- waves, machine HP, the calm spell, pulsing lights and world signs.
	task.spawn(function()
		while true do
			task.wait(0.2)
			if props.synth and props.beacon then
				local now = os.clock()
				local f = State.finale
				local p = props

				if f.pickup and f.pickup.model and f.pickup.model.Parent then
					local base = f.pickup.basePos
					f.pickup.model:PivotTo(
						CFrame.new(base.X, base.Y + 1.75 + math.sin(now * 1.5) * 0.24, base.Z)
							* CFrame.Angles(0, now * 0.7, 0)
					)
				end

				if f.carrier then
					local carrier = f.carrier
					local character = carrier.Parent and carrier.Character
					local root = character and character:FindFirstChild("HumanoidRootPart")
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					if not carrier.Parent or not root or not humanoid or humanoid.Health <= 0 then
						dropCarrierPickup(carrier, f.carrierPos, nil)
					else
						f.carrierPos = root.Position
					end
				end

				-- Safety net: a needed core / serum can never be lost.
				if (f.stage == "core" or f.stage == "serum") and not f.pickup and not f.carrier then
					if f.stage == "core" then
						spawnPickup("core", FINALE.coreDropPos)
					else
						spawnPickup("serum", Vector3.new(FINALE.labPos.X, 0, FINALE.labPos.Z + 7.5))
					end
				end

				local obj = f.objective
				if (f.stage == "defend_lab" or f.stage == "defend_fort") and obj then
					State.updateHealthBar(obj.bar, obj.hp, obj.maxHP)
					if obj.hp <= 0 then
						failObjective()
					elseif now >= f.endsAt then
						if f.stage == "defend_lab" then
							completeLab()
						else
							completeFort()
						end
					elseif now >= f.nextSpawnAt then
						local lab = f.stage == "defend_lab"
						local total = lab and FINALE.labSeconds or FINALE.fortSeconds
						local maxRush = lab and FINALE.labRushers or FINALE.fortRushers
						local mix = lab and LAB_MIX or FORT_MIX
						local progress = 1 - math.clamp((f.endsAt - now) / total, 0, 1)
						f.nextSpawnAt = now + (lab and FINALE.labSpawnEvery or FINALE.fortSpawnEvery)
						local aliveRush = countRushers()
						local batch = progress > 0.6 and 3 or 2
						for _ = 1, batch do
							if aliveRush >= maxRush or countAliveZombies() >= CONFIG.hordeSafetyLimit - 20 then
								break
							end
							local point = lab and labSpawnPoint() or fortSpawnPoint()
							if spawnWaveOne(point, mix) then
								aliveRush += 1
							end
						end
					end
				end

				if f.stage == "cooldown" and now >= f.cooldownEndsAt then
					beginNextStrain()
				end

				-- Pulsing machine lights while their defense is running.
				if f.stage == "defend_fort" then
					p.beacon.light.Brightness = 3.4 + math.sin(now * 6) * 1.5
					p.beacon.orb.Transparency = 0.05 + 0.12 * (0.5 + 0.5 * math.sin(now * 5))
				else
					p.beacon.light.Brightness = f.stage == "cooldown" and 4 or 2.2
					p.beacon.orb.Transparency = f.stage == "locked" and 0.35 or 0.08
				end
				p.synth.glow.Brightness = f.stage == "defend_lab" and (2.6 + math.sin(now * 7) * 1.2) or 2.0

				refreshSigns(now)
			end
		end
	end)
end)

----------------------------------------------------------------
-- CRAFTING + TRAPS + ROADKILL + MAP DATA (v56)
----------------------------------------------------------------
-- One self-contained task.spawn block so every local helper stays off the
-- server main chunk (which sits at Luau's 200-local cap).
--   * Materials: SCRAP METAL, COPPER and SILVER are found as world pickups
--     (State.makeMaterialPickup, placed in buildWorld) and drop from kills
--     (State.craftingOnZombieKilled, called from killZombie).
--   * Crafting bench (C / CRAFT line): 4 recipes built from wood + fuel cans +
--     the three metals. State.createCraftPanel(gui) builds the panel inside
--     makeHUD; the client wires it to the CraftAction RemoteEvent.
--   * Traps: Bear Trap, Landmine, Tesla Coil and Sentry Turret. Placing one
--     drops it ~3.7 studs ahead; max 5 active per player. A single 0.1s loop
--     runs arming, triggers, firing, pulses and expiry (State.activeTraps).
--   * Roadkill: State.roadkillCheck(vehicle, driver) is called from the
--     vehicle heartbeat whenever a driven vehicle moved this frame.
--   * Overhead map: State.buildMapData() (called in BOOT after buildWorld)
--     packs roads, areas, buildings and labels into State.mapData; the
--     MapAction remote answers a client "request" with it.
task.spawn(function()
	local MATERIAL_ORDER = { "metal", "copper", "silver" }
	local MATERIAL_DEFS = {
		metal = {
			name = "SCRAP METAL", short = "METAL",
			color = Color3.fromRGB(190, 202, 216),
			partColor = Color3.fromRGB(132, 142, 156),
			respawn = CONFIG.metalRespawn,
		},
		copper = {
			name = "COPPER WIRE", short = "COPPER",
			color = Color3.fromRGB(255, 164, 98),
			partColor = Color3.fromRGB(214, 118, 62),
			respawn = CONFIG.copperRespawn,
		},
		silver = {
			name = "SILVER INGOT", short = "SILVER",
			color = Color3.fromRGB(228, 238, 250),
			partColor = Color3.fromRGB(212, 222, 234),
			respawn = CONFIG.silverRespawn,
		},
	}
	local TRAP_ORDER = { "beartrap", "landmine", "teslacoil", "sentry" }
	local TRAP_DEFS = {
		beartrap = {
			name = "BEAR TRAP",
			desc = "SNAPS ON A ZOMBIE: 42 DMG + 2.6s ROOT (NOT BOSSES)",
			cost = { wood = 2, metal = 2 }, max = 5,
			color = Color3.fromRGB(210, 218, 228),
		},
		landmine = {
			name = "LANDMINE",
			desc = "ARMS IN 1.5s - BLAST 150 CENTRE / 53 EDGE IN 9 STUDS",
			cost = { metal = 2, copper = 1, fuel = 1 }, max = 5,
			color = Color3.fromRGB(255, 150, 104),
		},
		teslacoil = {
			name = "TESLA COIL",
			desc = "25s - ZAPS UP TO 3 ZOMBIES IN 15 STUDS, 30 DMG / 0.9s",
			cost = { metal = 2, copper = 2, silver = 1 }, max = 3,
			color = Color3.fromRGB(140, 226, 255),
		},
		sentry = {
			name = "SENTRY TURRET",
			desc = "30s AUTO-TURRET - 24 DMG EVERY 0.36s IN 34 STUDS",
			cost = { metal = 3, copper = 2, silver = 2, fuel = 1 }, max = 2,
			color = Color3.fromRGB(255, 214, 130),
		},
	}
	State.CRAFT_MATERIALS = MATERIAL_DEFS
	State.CRAFT_MATERIAL_ORDER = MATERIAL_ORDER
	State.TRAP_DEFS = TRAP_DEFS
	State.TRAP_ORDER = TRAP_ORDER

	----------------------------------------------------------------
	-- Material + trap inventories
	----------------------------------------------------------------
	State.materialTable = function(player, create)
		local inv = State.materials[player]
		if not inv and create then
			inv = { metal = 0, copper = 0, silver = 0 }
			State.materials[player] = inv
		end
		return inv
	end

	State.trapKitTable = function(player, create)
		local kit = State.trapKit[player]
		if not kit and create then
			kit = { beartrap = 0, landmine = 0, teslacoil = 0, sentry = 0 }
			State.trapKit[player] = kit
		end
		return kit
	end

	State.addMaterial = function(player, kind, amount, worldPosition)
		local def = MATERIAL_DEFS[kind]
		if not def or not player or not player.Parent then
			return 0
		end
		local inv = State.materialTable(player, true)
		local before = inv[kind] or 0
		local after = math.clamp(before + (amount or 1), 0, CONFIG.maxMaterial)
		inv[kind] = after
		local gained = after - before
		if gained > 0 then
			if worldPosition then
				floatingText(worldPosition + Vector3.new(0, 2.2, 0), "+" .. gained .. " " .. def.short, def.color)
			end
			State.refreshCraftUi(player)
		end
		return gained
	end

	State.addTrapItem = function(player, trapId, amount)
		local def = TRAP_DEFS[trapId]
		if not def or not player or not player.Parent then
			return 0
		end
		local kit = State.trapKitTable(player, true)
		local before = kit[trapId] or 0
		kit[trapId] = math.clamp(before + (amount or 1), 0, def.max)
		State.refreshCraftUi(player)
		return kit[trapId] - before
	end

	local function costParts(cost)
		local parts = {}
		for _, key in ipairs({ "wood", "metal", "copper", "silver", "fuel" }) do
			local n = cost[key]
			if n and n > 0 then
				local label
				if key == "wood" then
					label = "WOOD"
				elseif key == "fuel" then
					label = "FUEL"
				else
					label = MATERIAL_DEFS[key].short
				end
				table.insert(parts, n .. " " .. label)
			end
		end
		return table.concat(parts, " + ")
	end

	local function missingLabel(key, n)
		if key == "wood" then
			return "NEED " .. n .. " WOOD"
		elseif key == "fuel" then
			return "NEED " .. n .. " FUEL"
		end
		return "NEED " .. n .. " " .. MATERIAL_DEFS[key].short
	end

	local function hasCost(player, trapId)
		local def = TRAP_DEFS[trapId]
		if not def then
			return false, "UNKNOWN"
		end
		local kit = State.trapKitTable(player, false) or {}
		if (kit[trapId] or 0) >= def.max then
			return false, "FULL"
		end
		local inv = State.materialTable(player, false) or {}
		for key, n in pairs(def.cost) do
			local have
			if key == "wood" then
				have = State.wood[player] or 0
			elseif key == "fuel" then
				have = State.fuelCans[player] or 0
			else
				have = inv[key] or 0
			end
			if have < n then
				return false, missingLabel(key, n)
			end
		end
		return true, "CRAFT"
	end

	local function countActiveTraps(owner)
		local count = 0
		for _, trap in ipairs(State.activeTraps) do
			if trap.owner == owner and not trap.dead then
				count += 1
			end
		end
		return count
	end

	----------------------------------------------------------------
	-- Crafting bench UI (built inside makeHUD) + refresh
	----------------------------------------------------------------
	State.createCraftPanel = function(gui)
		if not gui then
			return nil
		end
		local panel = Instance.new("Frame")
		panel.Name = "CraftPanel"
		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Position = UDim2.fromScale(0.5, 0.5)
		panel.Size = UDim2.new(0.62, 0, 0.86, 0)
		panel.BackgroundColor3 = Color3.fromRGB(12, 16, 23)
		panel.BackgroundTransparency = 0.04
		panel.BorderSizePixel = 0
		panel.Visible = false
		panel.Active = true
		panel.ZIndex = 30
		panel.Parent = gui
		local panelCorner = Instance.new("UICorner")
		panelCorner.CornerRadius = UDim.new(0, 14)
		panelCorner.Parent = panel
		local panelStroke = Instance.new("UIStroke")
		panelStroke.Color = Color3.fromRGB(110, 200, 255)
		panelStroke.Thickness = 2
		panelStroke.Transparency = 0.15
		panelStroke.Parent = panel

		local function panelLabel(name, pos, size, font, color, maxText, text)
			local label = Instance.new("TextLabel")
			label.Name = name
			label.Position = pos
			label.Size = size
			label.BackgroundTransparency = 1
			label.Font = font
			label.TextScaled = true
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextColor3 = color
			label.Text = text or ""
			label.ZIndex = 32
			label.Parent = panel
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = maxText
			limit.Parent = label
			return label
		end

		panelLabel("Title", UDim2.new(0.04, 0, 0.02, 0), UDim2.new(0.74, 0, 0.048, 0),
			Enum.Font.GothamBlack, Color3.fromRGB(150, 226, 255), 22, "CRAFTING BENCH")
		panelLabel("Subtitle", UDim2.new(0.04, 0, 0.072, 0), UDim2.new(0.86, 0, 0.026, 0),
			Enum.Font.GothamBold, Color3.fromRGB(170, 180, 196), 10,
			"FIND SCRAP METAL, COPPER & SILVER  -  CRAFT TRAPS  -  DROP THEM AHEAD OF YOU")

		local closeButton = Instance.new("TextButton")
		closeButton.Name = "CraftClose"
		closeButton.Text = "X"
		closeButton.AnchorPoint = Vector2.new(1, 0)
		closeButton.Position = UDim2.new(0.965, 0, 0.02, 0)
		closeButton.Size = UDim2.new(0, 44, 0.05, 0)
		closeButton.BackgroundColor3 = Color3.fromRGB(74, 34, 38)
		closeButton.BorderSizePixel = 0
		closeButton.Font = Enum.Font.GothamBlack
		closeButton.TextScaled = true
		closeButton.TextColor3 = Color3.fromRGB(255, 220, 214)
		closeButton.AutoButtonColor = true
		closeButton.Active = true
		closeButton.ZIndex = 31
		closeButton.Parent = panel
		local closeCorner = Instance.new("UICorner")
		closeCorner.CornerRadius = UDim.new(0, 8)
		closeCorner.Parent = closeButton
		local closeLimit = Instance.new("UITextSizeConstraint")
		closeLimit.MaxTextSize = 14
		closeLimit.Parent = closeButton

		local materialLabel = panelLabel("MaterialLine", UDim2.new(0.04, 0, 0.108, 0), UDim2.new(0.92, 0, 0.032, 0),
			Enum.Font.GothamBlack, Color3.fromRGB(232, 238, 246), 11, "WOOD 0   FUEL 0   METAL 0   COPPER 0   SILVER 0")

		panelLabel("CraftHeader", UDim2.new(0.04, 0, 0.152, 0), UDim2.new(0.92, 0, 0.024, 0),
			Enum.Font.GothamBlack, Color3.fromRGB(130, 210, 255), 10, "CRAFT TRAPS  -  CLICK A RECIPE TO CRAFT ONE")

		local function rowLabel(parent, name, pos, size, font, color, align, maxText)
			local label = Instance.new("TextLabel")
			label.Name = name
			label.Position = pos
			label.Size = size
			label.BackgroundTransparency = 1
			label.Font = font
			label.TextScaled = true
			label.TextXAlignment = align or Enum.TextXAlignment.Left
			label.TextColor3 = color
			label.Text = ""
			label.ZIndex = 32
			label.Parent = parent
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = maxText
			limit.Parent = label
			return label
		end

		local rows = {}
		for index, trapId in ipairs(TRAP_ORDER) do
			local def = TRAP_DEFS[trapId]
			local y = 0.184 + (index - 1) * 0.096
			local button = Instance.new("TextButton")
			button.Name = "CraftRow_" .. trapId
			button.Text = ""
			button.AutoButtonColor = false
			button.Position = UDim2.new(0.04, 0, y, 0)
			button.Size = UDim2.new(0.92, 0, 0.084, 0)
			button.BackgroundColor3 = Color3.fromRGB(26, 30, 40)
			button.BackgroundTransparency = 0.12
			button.BorderSizePixel = 0
			button.Active = true
			button.ZIndex = 31
			button.Parent = panel
			local rowCorner = Instance.new("UICorner")
			rowCorner.CornerRadius = UDim.new(0, 8)
			rowCorner.Parent = button
			local rowStroke = Instance.new("UIStroke")
			rowStroke.Color = Color3.fromRGB(60, 78, 104)
			rowStroke.Thickness = 1
			rowStroke.Transparency = 0.45
			rowStroke.Parent = button

			local titleLabel = rowLabel(button, "Title", UDim2.new(0, 10, 0, 3), UDim2.new(0.58, 0, 0.42, 0),
				Enum.Font.GothamBlack, def.color, Enum.TextXAlignment.Left, 12)
			local stateLabel = rowLabel(button, "State", UDim2.new(1, -10, 0, 3), UDim2.new(0.4, 0, 0.42, 0),
				Enum.Font.GothamBlack, Color3.fromRGB(140, 245, 170), Enum.TextXAlignment.Right, 11)
			stateLabel.AnchorPoint = Vector2.new(1, 0)
			local descLabel = rowLabel(button, "Desc", UDim2.new(0, 10, 0.46, 1), UDim2.new(0.6, 0, 0.44, 0),
				Enum.Font.GothamBold, Color3.fromRGB(186, 196, 210), Enum.TextXAlignment.Left, 9)
			local costLabel = rowLabel(button, "Cost", UDim2.new(1, -10, 0.46, 1), UDim2.new(0.38, 0, 0.44, 0),
				Enum.Font.GothamBold, Color3.fromRGB(255, 220, 140), Enum.TextXAlignment.Right, 9)
			costLabel.AnchorPoint = Vector2.new(1, 0)
			rows[trapId] = { button = button, title = titleLabel, state = stateLabel, desc = descLabel, cost = costLabel }
		end

		panelLabel("PlaceHeader", UDim2.new(0.04, 0, 0.576, 0), UDim2.new(0.92, 0, 0.024, 0),
			Enum.Font.GothamBlack, Color3.fromRGB(255, 214, 130), 10,
			"YOUR TRAPS  -  CLICK PLACE TO DROP ONE ~3.7 STUDS AHEAD (MAX 5 ACTIVE)")

		local placeRows = {}
		for index, trapId in ipairs(TRAP_ORDER) do
			local def = TRAP_DEFS[trapId]
			local y = 0.606 + (index - 1) * 0.074
			local button = Instance.new("TextButton")
			button.Name = "PlaceRow_" .. trapId
			button.Text = ""
			button.AutoButtonColor = false
			button.Position = UDim2.new(0.04, 0, y, 0)
			button.Size = UDim2.new(0.92, 0, 0.064, 0)
			button.BackgroundColor3 = Color3.fromRGB(22, 26, 34)
			button.BackgroundTransparency = 0.3
			button.BorderSizePixel = 0
			button.Active = true
			button.ZIndex = 31
			button.Parent = panel
			local rowCorner = Instance.new("UICorner")
			rowCorner.CornerRadius = UDim.new(0, 8)
			rowCorner.Parent = button
			local rowStroke = Instance.new("UIStroke")
			rowStroke.Color = Color3.fromRGB(56, 72, 94)
			rowStroke.Thickness = 1
			rowStroke.Transparency = 0.5
			rowStroke.Parent = button

			local titleLabel = rowLabel(button, "Title", UDim2.new(0, 10, 0, 2), UDim2.new(0.5, 0, 0.5, 0),
				Enum.Font.GothamBlack, def.color, Enum.TextXAlignment.Left, 11)
			local descLabel = rowLabel(button, "Desc", UDim2.new(0, 10, 0.5, 1), UDim2.new(0.66, 0, 0.42, 0),
				Enum.Font.GothamBold, Color3.fromRGB(168, 178, 194), Enum.TextXAlignment.Left, 9)
			descLabel.Text = "DROP 3.7 STUDS AHEAD - TRIGGERS ON ZOMBIES"
			local stateLabel = rowLabel(button, "State", UDim2.new(1, -10, 0.18, 0), UDim2.new(0.3, 0, 0.62, 0),
				Enum.Font.GothamBlack, Color3.fromRGB(140, 245, 170), Enum.TextXAlignment.Right, 11)
			stateLabel.AnchorPoint = Vector2.new(1, 0)
			placeRows[trapId] = { button = button, title = titleLabel, state = stateLabel, desc = descLabel }
		end

		panelLabel("Hint", UDim2.new(0.04, 0, 0.912, 0), UDim2.new(0.92, 0, 0.028, 0),
			Enum.Font.GothamBold, Color3.fromRGB(150, 160, 176), 9,
			"PRESS C OR CLICK THE CRAFT LINE TO OPEN  -  CRAFT, THEN CLICK PLACE IN FRONT OF YOU")

		return {
			panel = panel,
			materialLabel = materialLabel,
			rows = rows,
			placeRows = placeRows,
		}
	end

	State.refreshCraftUi = function(player)
		local hud = State.hud and State.hud[player]
		local craft = hud and hud.craft
		if not craft or not player or not player.Parent then
			return
		end
		local inv = State.materialTable(player, false) or {}
		craft.materialLabel.Text = string.format(
			"WOOD %d   FUEL %d   METAL %d   COPPER %d   SILVER %d",
			State.wood[player] or 0,
			State.fuelCans[player] or 0,
			inv.metal or 0,
			inv.copper or 0,
			inv.silver or 0
		)
		local kit = State.trapKitTable(player, false) or {}
		for _, trapId in ipairs(TRAP_ORDER) do
			local def = TRAP_DEFS[trapId]
			local owned = kit[trapId] or 0
			local ok, why = hasCost(player, trapId)
			local row = craft.rows[trapId]
			row.title.Text = def.name .. "  (" .. owned .. "/" .. def.max .. ")"
			row.desc.Text = def.desc
			row.cost.Text = costParts(def.cost)
			if ok then
				row.state.Text = "CRAFT"
				row.state.TextColor3 = Color3.fromRGB(140, 245, 170)
				row.button.BackgroundColor3 = Color3.fromRGB(28, 60, 46)
				row.button.BackgroundTransparency = 0.05
			elseif why == "FULL" then
				row.state.Text = "FULL"
				row.state.TextColor3 = Color3.fromRGB(150, 160, 174)
				row.button.BackgroundColor3 = Color3.fromRGB(26, 30, 40)
				row.button.BackgroundTransparency = 0.25
			else
				row.state.Text = why
				row.state.TextColor3 = Color3.fromRGB(255, 132, 118)
				row.button.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
				row.button.BackgroundTransparency = 0.22
			end
			local prow = craft.placeRows[trapId]
			prow.title.Text = def.name .. "  x" .. owned
			prow.title.TextColor3 = owned > 0 and def.color or Color3.fromRGB(128, 136, 150)
			prow.state.Text = owned > 0 and "PLACE" or "CRAFT ONE"
			prow.state.TextColor3 = owned > 0 and Color3.fromRGB(140, 245, 170) or Color3.fromRGB(118, 126, 140)
			prow.button.BackgroundColor3 = owned > 0 and Color3.fromRGB(24, 48, 58) or Color3.fromRGB(22, 26, 34)
			prow.button.BackgroundTransparency = owned > 0 and 0.08 or 0.3
		end
	end

	State.craftTrap = function(player, trapId)
		local def = TRAP_DEFS[trapId]
		if not def or not player or not player.Parent then
			return false
		end
		local now = os.clock()
		if now - (State.craftCooldown[player] or 0) < 0.2 then
			return false
		end
		State.craftCooldown[player] = now
		local ok, why = hasCost(player, trapId)
		if not ok then
			if why == "FULL" then
				notify(player, def.name .. " LIMIT REACHED (" .. def.max .. ")")
			else
				notify(player, "CAN'T CRAFT " .. def.name .. " - " .. why)
			end
			State.refreshCraftUi(player)
			return false
		end
		for key, n in pairs(def.cost) do
			if key == "wood" then
				State.wood[player] = math.max(0, (State.wood[player] or 0) - n)
			elseif key == "fuel" then
				State.fuelCans[player] = math.max(0, (State.fuelCans[player] or 0) - n)
			else
				local inv = State.materialTable(player, true)
				inv[key] = math.max(0, (inv[key] or 0) - n)
			end
		end
		local kit = State.trapKitTable(player, true)
		kit[trapId] = (kit[trapId] or 0) + 1
		State.craftCount[player] = (State.craftCount[player] or 0) + 1
		if State.trackStat then
			State.trackStat(player, "crafted", 1)
		end
		local character = player.Character
		local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
		if head then
			SFX.coin(head.Position, 0.4)
		end
		notify(player, "CRAFTED " .. def.name .. " (x" .. kit[trapId] .. ") - CLICK PLACE IN THE BENCH")
		State.refreshCraftUi(player)
		return true
	end

	----------------------------------------------------------------
	-- Trap placement + entities
	----------------------------------------------------------------
	State.trapPlacementPoint = function(player, direction)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 or not root then
			return nil, "NO CHARACTER"
		end
		if State.downed and State.downed[player] then
			return nil, "YOU ARE DOWN"
		end
		if playerInLobby(player) then
			return nil, "NOT IN THE LOBBY"
		end
		-- Prefer the client's camera look direction (flattened) so the trap drops
		-- where you are looking; fall back to the character's facing direction.
		local flat = nil
		if typeof(direction) == "Vector3" then
			local dx, dz = direction.X, direction.Z
			if dx == dx and dz == dz and (math.abs(dx) + math.abs(dz)) > 0.01 then
				flat = Vector3.new(dx, 0, dz).Unit
			end
		end
		if not flat then
			local look = root.CFrame.LookVector
			flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude < 0.05 then
				flat = Vector3.new(0, 0, -1)
			end
			flat = flat.Unit
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character }
		-- Distance: 3.7 studs ahead, or a little closer if a wall is in the way.
		local reach = 3.7
		local wallHit = workspace:Raycast(root.Position + Vector3.new(0, 0.9, 0) + flat * 0.5, flat * 3.4, params)
		if wallHit and wallHit.Distance < 3.2 then
			reach = math.max(1.5, wallHit.Distance + 0.5 - 0.7)
		end
		local origin = root.Position + flat * reach
		local result = workspace:Raycast(origin + Vector3.new(0, 6, 0), Vector3.new(0, -16, 0), params)
		if not result then
			return nil, "NO GROUND AHEAD"
		end
		if math.abs(result.Position.Y - root.Position.Y) > 6 then
			return nil, "NO GROUND AHEAD"
		end
		if result.Normal.Y < 0.55 then
			return nil, "GROUND TOO STEEP"
		end
		local pos = result.Position + Vector3.new(0, 0.03, 0)
		if pos.X < MAP.minX + 6 or pos.X > MAP.maxX - 6 or pos.Z < MAP.minZ + 4 or pos.Z > MAP.maxZ - 4 then
			return nil, "TOO CLOSE TO THE EDGE"
		end
		return pos
	end

	-- BEAR TRAP: 42 damage + 2.6s root (not bosses), 2.6-stud trigger, 75s life.
	local function buildBearTrap(owner, pos, now)
		local def = TRAP_DEFS.beartrap
		local model = Instance.new("Model")
		model.Name = "Trap_BearTrap"
		local baseCF = CFrame.new(pos.X, pos.Y + 0.05, pos.Z) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		local base = newPart({
			Name = "Base", Size = Vector3.new(2.7, 0.11, 1.9), CFrame = baseCF,
			Color = Color3.fromRGB(64, 68, 76), Material = Enum.Material.Metal,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local trigger = newPart({
			Name = "Trigger", Size = Vector3.new(0.6, 0.08, 0.6), CFrame = baseCF * CFrame.new(0, 0.1, 0),
			Color = Color3.fromRGB(255, 196, 90), Material = Enum.Material.Neon,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local function jaw(zOff, tilt)
			return newPart({
				Name = "Jaw", Size = Vector3.new(2.5, 0.22, 0.17),
				CFrame = baseCF * CFrame.new(0, 0.26, zOff) * CFrame.Angles(tilt, 0, 0),
				Color = Color3.fromRGB(182, 190, 202), Material = Enum.Material.Metal,
				CanCollide = false, CanQuery = false, CastShadow = false,
			}, model)
		end
		local jawA = jaw(-0.82, -0.95)
		local jawB = jaw(0.82, 0.95)
		for _, sx in ipairs({ -1, 1 }) do
			newPart({
				Name = "Post", Size = Vector3.new(0.18, 0.42, 0.18),
				CFrame = baseCF * CFrame.new(sx * 1.18, 0.24, 0),
				Color = Color3.fromRGB(92, 98, 110), Material = Enum.Material.Metal,
				CanCollide = false, CanQuery = false, CastShadow = false,
			}, model)
		end
		model.PrimaryPart = base
		model.Parent = workspace

		local trap = {
			kind = "beartrap", def = def, owner = owner, position = pos, model = model,
			dead = false, armAt = now + 0.5, untilAt = now + 75,
		}
		trap.update = function(tickNow)
			if tickNow < trap.armAt then
				return
			end
			for index = #State.zombies, 1, -1 do
				local zombie = State.zombies[index]
				if zombie and not zombie.dead and not zombie.crow and zombie.model and zombie.model.Parent then
					local zp = zombie.model:GetPivot().Position
					local dx, dz = zp.X - pos.X, zp.Z - pos.Z
					if dx * dx + dz * dz <= 2.6 * 2.6 and math.abs((zombie.floorY or 0) - pos.Y) <= 2.5 then
						trigger.Color = Color3.fromRGB(255, 92, 74)
						jawA.CFrame = baseCF * CFrame.new(0, 0.26, 0)
						jawB.CFrame = baseCF * CFrame.new(0, 0.26, -0.08)
						base.Color = Color3.fromRGB(42, 44, 50)
						SFX.slam(pos.X, pos.Y - 1.2, pos.Z, 4)
						damageZombie(zombie, 42, owner, true)
						if not zombie.dead and not zombie.isBoss then
							zombie.stunUntil = math.max(zombie.stunUntil or 0, tickNow + 2.6)
						end
						if State.trackStat and owner and owner.Parent then
							State.trackStat(owner, "trapsTriggered", 1)
						end
						floatingText(zp + Vector3.new(0, 2.0, 0), "SNAPPED!", Color3.fromRGB(255, 206, 120))
						trap.dead = true
						task.delay(1.0, function()
							if model.Parent then
								model:Destroy()
							end
						end)
						return
					end
				end
			end
		end
		return trap
	end

	-- LANDMINE: arms in 1.5s, 2.9-stud trigger, reuses explode() with a 9-stud
	-- 150-damage blast (same 65% edge falloff as rockets), 90s life.
	local function buildLandmine(owner, pos, now)
		local def = TRAP_DEFS.landmine
		local model = Instance.new("Model")
		model.Name = "Trap_Landmine"
		local mx, my, mz = pos.X, pos.Y + 0.05, pos.Z
		local base = newPart({
			Name = "MineBase", Size = Vector3.new(0.26, 1.9, 1.9),
			CFrame = CFrame.new(mx, my + 0.14, mz) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(58, 72, 60), Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		newPart({
			Name = "MineRing", Size = Vector3.new(0.32, 1.3, 1.3),
			CFrame = CFrame.new(mx, my + 0.2, mz) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(38, 44, 40), Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		for _, angle in ipairs({ 0.6, 2.7, 4.8 }) do
			newPart({
				Name = "MineProng", Size = Vector3.new(0.12, 0.34, 0.12),
				CFrame = CFrame.new(mx + math.cos(angle) * 0.52, my + 0.36, mz + math.sin(angle) * 0.52),
				Color = Color3.fromRGB(112, 122, 108), Material = Enum.Material.Metal,
				CanCollide = false, CanQuery = false, CastShadow = false,
			}, model)
		end
		local bulb = newPart({
			Name = "MineLight", Size = Vector3.new(0.34, 0.34, 0.34), CFrame = CFrame.new(mx, my + 0.44, mz),
			Color = Color3.fromRGB(255, 78, 64), Material = Enum.Material.Neon, Shape = Enum.PartType.Ball,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 96, 70)
		glow.Range = 9
		glow.Brightness = 0.6
		glow.Parent = bulb
		model.PrimaryPart = base
		model.Parent = workspace

		local trap = {
			kind = "landmine", def = def, owner = owner, position = pos, model = model,
			dead = false, armAt = now + 1.5, untilAt = now + 90, nextPulse = now,
		}
		trap.update = function(tickNow)
			if tickNow >= trap.nextPulse then
				trap.nextPulse = tickNow + (tickNow < trap.armAt and 0.3 or 0.65)
				if bulb.Transparency > 0.4 then
					bulb.Transparency = 0
					glow.Brightness = 2.2
				else
					bulb.Transparency = 0.55
					glow.Brightness = 0.5
				end
			end
			if tickNow < trap.armAt then
				return
			end
			for index = #State.zombies, 1, -1 do
				local zombie = State.zombies[index]
				if zombie and not zombie.dead and not zombie.crow and zombie.model and zombie.model.Parent then
					local zp = zombie.model:GetPivot().Position
					local dx, dz = zp.X - pos.X, zp.Z - pos.Z
					if dx * dx + dz * dz <= 2.9 * 2.9 and math.abs((zombie.floorY or 0) - pos.Y) <= 2.5 then
						trap.dead = true
						if model.Parent then
							model:Destroy()
						end
						explode(owner, Vector3.new(pos.X, pos.Y + 0.5, pos.Z), 1, {
							blastRadius = 9, blastDamage = 150,
							projectileColor = Color3.fromRGB(255, 156, 74),
						})
						if State.trackStat and owner and owner.Parent then
							State.trackStat(owner, "trapsTriggered", 1)
						end
						return
					end
				end
			end
		end
		return trap
	end

	-- TESLA COIL: 25s, zaps up to 3 zombies within 15 studs every 0.9s for 30.
	local function buildTeslaCoil(owner, pos, now)
		local def = TRAP_DEFS.teslacoil
		local model = Instance.new("Model")
		model.Name = "Trap_TeslaCoil"
		local base = newPart({
			Name = "CoilBase", Size = Vector3.new(0.36, 1.6, 1.6),
			CFrame = CFrame.new(pos.X, pos.Y + 0.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(52, 58, 72), Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		newPart({
			Name = "CoilPole", Size = Vector3.new(0.28, 2.2, 0.28), CFrame = CFrame.new(pos.X, pos.Y + 1.5, pos.Z),
			Color = Color3.fromRGB(96, 104, 122), Material = Enum.Material.Metal,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		for ringIndex = 1, 3 do
			local radius = 1.2 - (ringIndex - 1) * 0.14
			newPart({
				Name = "CoilRing" .. ringIndex, Size = Vector3.new(0.14, radius, radius),
				CFrame = CFrame.new(pos.X, pos.Y + 0.95 + (ringIndex - 1) * 0.5, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
				Color = Color3.fromRGB(224, 132, 70), Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder,
				CanCollide = false, CanQuery = false, CastShadow = false,
			}, model)
		end
		local orbPos = Vector3.new(pos.X, pos.Y + 2.85, pos.Z)
		local orb = newPart({
			Name = "CoilOrb", Size = Vector3.new(0.62, 0.62, 0.62), CFrame = CFrame.new(orbPos),
			Color = Color3.fromRGB(140, 228, 255), Material = Enum.Material.Neon, Shape = Enum.PartType.Ball,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(120, 220, 255)
		glow.Range = 16
		glow.Brightness = 2.2
		glow.Parent = orb
		model.PrimaryPart = base
		model.Parent = workspace

		local trap = {
			kind = "teslacoil", def = def, owner = owner, position = pos, model = model,
			dead = false, armAt = now + 1.0, untilAt = now + 25, nextZap = now + 1.0,
		}
		trap.update = function(tickNow)
			orb.Transparency = 0.05 + 0.2 * (0.5 + 0.5 * math.sin(tickNow * 7))
			glow.Brightness = 2.0 + 0.9 * math.sin(tickNow * 5)
			if tickNow < trap.armAt or tickNow < trap.nextZap then
				return
			end
			local targets = {}
			for index = #State.zombies, 1, -1 do
				local zombie = State.zombies[index]
				if zombie and not zombie.dead and not zombie.crow and zombie.model and zombie.model.Parent then
					local zp = zombie.model:GetPivot().Position
					local dx, dz = zp.X - pos.X, zp.Z - pos.Z
					local d2 = dx * dx + dz * dz
					if d2 <= 15 * 15 and math.abs((zombie.floorY or 0) - pos.Y) <= 3 then
						table.insert(targets, { zombie = zombie, pos = zp, d2 = d2 })
					end
				end
			end
			if #targets == 0 then
				return
			end
			trap.nextZap = tickNow + 0.9
			table.sort(targets, function(a, b)
				return a.d2 < b.d2
			end)
			SFX.poisonFire(orbPos)
			for i = 1, math.min(3, #targets) do
				local entry = targets[i]
				fireTracer(orbPos, entry.pos + Vector3.new(0, 1.2, 0), Color3.fromRGB(140, 232, 255), 0.22)
				fireTracer(orbPos + Vector3.new(0.3, 0, 0.3), entry.pos + Vector3.new(0, 1.0, 0), Color3.fromRGB(214, 246, 255), 0.12)
				damageZombie(entry.zombie, 30, owner, true)
			end
		end
		return trap
	end

	-- SENTRY TURRET: 30s, 34-stud range, 24 damage every 0.36s, head tracks
	-- the nearest zombie and idles with a slow scan.
	local function buildSentry(owner, pos, now)
		local def = TRAP_DEFS.sentry
		local model = Instance.new("Model")
		model.Name = "Trap_Sentry"
		local base = newPart({
			Name = "SentryBase", Size = Vector3.new(0.3, 1.7, 1.7),
			CFrame = CFrame.new(pos.X, pos.Y + 0.16, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(56, 62, 74), Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		newPart({
			Name = "SentryPost", Size = Vector3.new(0.34, 1.5, 0.34), CFrame = CFrame.new(pos.X, pos.Y + 1.1, pos.Z),
			Color = Color3.fromRGB(80, 88, 102), Material = Enum.Material.Metal,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local headPos = Vector3.new(pos.X, pos.Y + 2.05, pos.Z)
		local startCF = CFrame.lookAt(headPos, headPos + Vector3.new(0, 0, -1))
		local head = newPart({
			Name = "SentryHead", Size = Vector3.new(0.72, 0.56, 0.78), CFrame = startCF,
			Color = Color3.fromRGB(66, 74, 90), Material = Enum.Material.Metal,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local eye = newPart({
			Name = "SentryEye", Size = Vector3.new(0.26, 0.2, 0.1), CFrame = startCF * CFrame.new(0, 0.08, -0.42),
			Color = Color3.fromRGB(255, 86, 70), Material = Enum.Material.Neon,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local barrelL = newPart({
			Name = "SentryBarrelL", Size = Vector3.new(0.12, 0.12, 1.15), CFrame = startCF * CFrame.new(-0.16, -0.08, -0.9),
			Color = Color3.fromRGB(150, 158, 172), Material = Enum.Material.Metal,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local barrelR = newPart({
			Name = "SentryBarrelR", Size = Vector3.new(0.12, 0.12, 1.15), CFrame = startCF * CFrame.new(0.16, -0.08, -0.9),
			Color = Color3.fromRGB(150, 158, 172), Material = Enum.Material.Metal,
			CanCollide = false, CanQuery = false, CastShadow = false,
		}, model)
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 196, 120)
		glow.Range = 10
		glow.Brightness = 1.0
		glow.Parent = head
		model.PrimaryPart = base
		model.Parent = workspace

		local trap = {
			kind = "sentry", def = def, owner = owner, position = pos, model = model,
			dead = false, armAt = now + 0.8, untilAt = now + 30, nextShot = now + 0.8,
			scanAngle = math.random() * 6.28,
		}
		local function aimAt(direction)
			local aimCF = CFrame.lookAt(headPos, headPos + direction)
			head.CFrame = aimCF
			eye.CFrame = aimCF * CFrame.new(0, 0.08, -0.42)
			barrelL.CFrame = aimCF * CFrame.new(-0.16, -0.08, -0.9)
			barrelR.CFrame = aimCF * CFrame.new(0.16, -0.08, -0.9)
		end
		trap.update = function(tickNow)
			local best, bestD2 = nil, nil
			for index = #State.zombies, 1, -1 do
				local zombie = State.zombies[index]
				if zombie and not zombie.dead and not zombie.crow and zombie.model and zombie.model.Parent then
					local zp = zombie.model:GetPivot().Position
					local dx, dz = zp.X - pos.X, zp.Z - pos.Z
					local d2 = dx * dx + dz * dz
					if d2 <= 34 * 34 and math.abs((zombie.floorY or 0) - pos.Y) <= 3 and (not bestD2 or d2 < bestD2) then
						best = zombie
						bestD2 = d2
					end
				end
			end
			if best then
				local zp = best.model:GetPivot().Position
				local flat = Vector3.new(zp.X - headPos.X, 0, zp.Z - headPos.Z)
				if flat.Magnitude > 0.05 then
					local dir = flat.Unit
					aimAt(dir)
					if tickNow >= trap.armAt and tickNow >= trap.nextShot then
						trap.nextShot = tickNow + 0.36
						local muzzle = headPos + dir * 1.35 + Vector3.new(0, -0.08, 0)
						fireTracer(muzzle, zp + Vector3.new(0, 1.1, 0), Color3.fromRGB(255, 200, 120), 0.12)
						SFX.turret(muzzle)
						damageZombie(best, 24, owner, true)
					end
				end
			else
				trap.scanAngle += 0.08
				aimAt(Vector3.new(math.cos(trap.scanAngle), 0, math.sin(trap.scanAngle)))
			end
		end
		return trap
	end

	State.spawnTrapEntity = function(owner, trapId, pos)
		local now = os.clock()
		local trap
		if trapId == "beartrap" then
			trap = buildBearTrap(owner, pos, now)
		elseif trapId == "landmine" then
			trap = buildLandmine(owner, pos, now)
		elseif trapId == "teslacoil" then
			trap = buildTeslaCoil(owner, pos, now)
		elseif trapId == "sentry" then
			trap = buildSentry(owner, pos, now)
		end
		if trap then
			table.insert(State.activeTraps, trap)
		end
		return trap
	end

	State.placeTrap = function(player, trapId, direction)
		local def = TRAP_DEFS[trapId]
		if not def or not player or not player.Parent then
			return false
		end
		local now = os.clock()
		if now - (State.placeCooldown[player] or 0) < CONFIG.trapPlaceCooldown then
			notify(player, "SLOW DOWN - A TRAP WAS JUST PLACED")
			return false
		end
		local kit = State.trapKitTable(player, false)
		if not kit or (kit[trapId] or 0) <= 0 then
			notify(player, "NO " .. def.name .. " READY - CRAFT ONE FIRST (PRESS C)")
			return false
		end
		if countActiveTraps(player) >= CONFIG.maxActiveTraps then
			notify(player, "TRAP LIMIT REACHED (" .. CONFIG.maxActiveTraps .. " ACTIVE) - WAIT FOR ONE TO FINISH")
			return false
		end
		local pos, why = State.trapPlacementPoint(player, direction)
		if not pos then
			notify(player, "CAN'T PLACE: " .. (why or "NO ROOM"))
			return false
		end
		for _, trap in ipairs(State.activeTraps) do
			if not trap.dead then
				local dx, dz = trap.position.X - pos.X, trap.position.Z - pos.Z
				if dx * dx + dz * dz < 2.4 * 2.4 then
					notify(player, "TOO CLOSE TO ANOTHER TRAP")
					return false
				end
			end
		end
		State.placeCooldown[player] = now
		kit[trapId] = (kit[trapId] or 0) - 1
		State.spawnTrapEntity(player, trapId, pos)
		notify(player, def.name .. " PLACED  -  " .. kit[trapId] .. " LEFT")
		State.refreshCraftUi(player)
		return true
	end

	State.craftHandleAction = function(player, action, arg, extra)
		if not player or not player.Parent or type(action) ~= "string" then
			return
		end
		if action == "craft" then
			if type(arg) == "string" and TRAP_DEFS[arg] then
				State.craftTrap(player, arg)
			end
		elseif action == "place" then
			State.craftOpen[player] = false
			if type(arg) == "string" and TRAP_DEFS[arg] then
				State.placeTrap(player, arg, extra)
			end
		elseif action == "open" then
			State.craftOpen[player] = true
			State.refreshCraftUi(player)
		elseif action == "close" then
			State.craftOpen[player] = false
			State.refreshCraftUi(player)
		end
	end

	-- One loop drives every live trap (0.1s tick): arming, triggers, firing,
	-- pulsing and expiry. Bear traps play their snap and stay for 1s (destroyed
	-- by their own task.delay); expired traps pop and notify their owner.
	task.spawn(function()
		while true do
			task.wait(0.1)
			local now = os.clock()
			for index = #State.activeTraps, 1, -1 do
				local trap = State.activeTraps[index]
				if trap.dead then
					table.remove(State.activeTraps, index)
				elseif now >= trap.untilAt then
					trap.dead = true
					if trap.model and trap.model.Parent then
						trap.model:Destroy()
					end
					popEffect(trap.position + Vector3.new(0, 0.8, 0))
					if trap.owner and trap.owner.Parent then
						notify(trap.owner, trap.def.name .. " EXPIRED")
					end
					table.remove(State.activeTraps, index)
				else
					trap.update(now)
					if trap.dead then
						table.remove(State.activeTraps, index)
					end
				end
			end
		end
	end)

	-- Keep open crafting panels in sync with wood / fuel pickups and anything
	-- else that changes inventory without calling refreshCraftUi directly.
	task.spawn(function()
		while true do
			task.wait(0.4)
			for player, hud in pairs(State.hud) do
				if player.Parent and State.craftOpen[player] and hud.craft then
					State.refreshCraftUi(player)
				end
			end
		end
	end)

	----------------------------------------------------------------
	-- Material world pickups (called from buildWorld)
	----------------------------------------------------------------
	State.makeMaterialPickup = function(kind, x, z, topY)
		local def = MATERIAL_DEFS[kind]
		if not def then
			return nil
		end
		local model = Instance.new("Model")
		model.Name = "MaterialPickup_" .. kind
		local parts = {}
		local function mp(name, size, cframe, color, material, opts)
			opts = opts or {}
			local part = newPart({
				Name = name, Size = size, CFrame = cframe, Color = color,
				Material = material or Enum.Material.Metal, Shape = opts.shape or Enum.PartType.Block,
				Reflectance = opts.reflectance or 0,
				CanCollide = false, CanQuery = opts.query ~= false, CastShadow = opts.shadow ~= false,
			}, model)
			table.insert(parts, part)
			return part
		end
		local baseY = topY or 0.03
		local function off(dx, dy, dz)
			return CFrame.new(x + dx, baseY + dy, z + dz)
		end
		local upright = CFrame.Angles(0, 0, math.rad(90))
		local main
		if kind == "metal" then
			-- v62: scrap pile - four tilted plates (Metal, CorrodedMetal, tread
			-- DiamondPlate), a bent pipe, two hex bolt heads and a small cog.
			local plateGreys = {
				dark = Color3.fromRGB(108, 114, 124),
				mid = Color3.fromRGB(146, 154, 166),
				light = Color3.fromRGB(170, 178, 190),
			}
			main = mp("ScrapPlateA", Vector3.new(1.3, 0.12, 0.9), off(0, 0.08, 0) * CFrame.Angles(0, 0.3, 0), def.partColor, Enum.Material.Metal)
			mp("ScrapPlateB", Vector3.new(1.1, 0.12, 0.8), off(0.18, 0.2, -0.1) * CFrame.Angles(0.1, -0.4, 0.12), def.partColor:Lerp(Color3.fromRGB(80, 86, 96), 0.45), Enum.Material.CorrodedMetal)
			mp("ScrapPlateC", Vector3.new(0.95, 0.1, 0.72), off(-0.16, 0.31, 0.08) * CFrame.Angles(0, 0.55, -0.06), plateGreys.light, Enum.Material.DiamondPlate)
			mp("ScrapPlateD", Vector3.new(0.78, 0.1, 0.62), off(0.2, 0.41, 0.12) * CFrame.Angles(-0.04, -0.28, 0.07), plateGreys.dark, Enum.Material.CorrodedMetal)
			mp("ScrapPipe", Vector3.new(0.18, 0.18, 1.0), off(-0.2, 0.41, 0.02) * CFrame.Angles(0.4, 0.7, 1.57), Color3.fromRGB(156, 164, 176), Enum.Material.Metal)
			mp("ScrapBoltA", Vector3.new(0.1, 0.22, 0.22), off(0.2, 0.5, 0.12) * upright, plateGreys.light, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
			mp("ScrapBoltB", Vector3.new(0.1, 0.2, 0.2), off(-0.28, 0.31, -0.26) * upright, plateGreys.mid, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
			mp("ScrapGear", Vector3.new(0.12, 0.5, 0.5), off(-0.58, 0.07, 0.42) * upright, Color3.fromRGB(122, 128, 138), Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
			for index = 0, 5 do
				local angle = index * math.pi / 3 + 0.25
				mp(
					"ScrapGearTooth",
					Vector3.new(0.12, 0.13, 0.16),
					off(-0.58 + math.cos(angle) * 0.29, 0.07, 0.42 + math.sin(angle) * 0.29) * CFrame.Angles(0, -angle, 0),
					Color3.fromRGB(112, 118, 128),
					Enum.Material.Metal,
					{ shadow = false }
				)
			end
		elseif kind == "copper" then
			-- v62: wooden cable spool wound with five layered copper coils, steel
			-- hub + axle bolt, four rim bolts and two loose copper wire ends.
			local copper = def.partColor
			local copperLight = Color3.fromRGB(246, 160, 98)
			local copperDark = Color3.fromRGB(176, 92, 46)
			local wood = Color3.fromRGB(116, 86, 58)
			local steel = Color3.fromRGB(164, 170, 180)
			main = mp("CopperDrum", Vector3.new(0.64, 1.04, 1.04), off(0, 0.42, 0) * upright, copperDark, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
			mp("CopperSpoolBottom", Vector3.new(0.12, 1.44, 1.44), off(0, 0.06, 0) * upright, wood, Enum.Material.Wood, { shape = Enum.PartType.Cylinder })
			mp("CopperSpoolTop", Vector3.new(0.12, 1.44, 1.44), off(0, 0.78, 0) * upright, wood, Enum.Material.Wood, { shape = Enum.PartType.Cylinder })
			local wireCols = { copperLight, copper, copperLight, copper, copperDark }
			for index, wy in ipairs({ 0.18, 0.3, 0.42, 0.54, 0.66 }) do
				mp("CopperWire" .. index, Vector3.new(0.123, 1.24, 1.24), off(0, wy, 0) * upright, wireCols[index], Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
			end
			mp("CopperHub", Vector3.new(0.08, 0.34, 0.34), off(0, 0.86, 0) * upright, steel, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
			mp("CopperAxleBolt", Vector3.new(0.1, 0.17, 0.17), off(0, 0.94, 0) * upright, Color3.fromRGB(190, 196, 206), Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
			for index = 0, 3 do
				local angle = index * math.pi / 2 + 0.6
				mp("CopperRimBolt", Vector3.new(0.08, 0.1, 0.1), off(math.cos(angle) * 0.52, 0.855, math.sin(angle) * 0.52) * upright, steel, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
			end
			mp("CopperTailA", Vector3.new(0.36, 0.07, 0.07), off(0.55, 0.055, -0.4) * CFrame.Angles(0, 0.55, 0), copperLight, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
			mp("CopperTailB", Vector3.new(0.32, 0.07, 0.07), off(0.78, 0.055, -0.2) * CFrame.Angles(0, 1.35, 0), copper, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, shadow = false })
		else
			-- v62: stacked silver ingots - two bottom, two staggered middle, one
			-- bright top bar, each with a polished bevel strip and a mint stamp.
			local bars = {
				{ dx = -0.02, dz = -0.27, dy = 0.15, yaw = 0.03, color = def.partColor },
				{ dx = 0.03, dz = 0.27, dy = 0.15, yaw = -0.05, color = Color3.fromRGB(204, 212, 222) },
				{ dx = 0.02, dz = -0.146, dy = 0.43, yaw = -0.04, color = Color3.fromRGB(214, 222, 232) },
				{ dx = -0.03, dz = 0.146, dy = 0.43, yaw = 0.06, color = Color3.fromRGB(222, 229, 238) },
				{ dx = 0.0, dz = 0.0, dy = 0.71, yaw = 0.07, color = Color3.fromRGB(238, 244, 252) },
			}
			for index, b in ipairs(bars) do
				local cf = off(b.dx, b.dy, b.dz) * CFrame.Angles(0, b.yaw, 0)
				local bar = mp(index == 1 and "SilverBarA" or ("SilverBar" .. index), Vector3.new(1.0, 0.28, 0.42), cf, b.color, Enum.Material.Metal, { reflectance = 0.12 })
				if index == 1 then
					main = bar
				end
				mp("SilverBevel" .. index, Vector3.new(0.86, 0.055, 0.24), cf * CFrame.new(0, 0.155, 0), Color3.fromRGB(246, 250, 255), Enum.Material.Metal, { reflectance = 0.18, shadow = false })
			end
			mp("SilverStamp", Vector3.new(0.26, 0.12, 0.03), off(0, 0.71, -0.222) * CFrame.Angles(0, 0.07, 0), Color3.fromRGB(148, 156, 168), Enum.Material.Metal, { shadow = false })
		end
		model.PrimaryPart = main
		model.Parent = workspace

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "MaterialSign"
		billboard.Size = UDim2.fromOffset(190, 50)
		billboard.StudsOffset = Vector3.new(0, kind == "copper" and 1.7 or 1.55, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 30
		-- v59: no text on items - label stays detached from the world
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0.52, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.TextColor3 = def.color
		title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		title.TextStrokeTransparency = 0.25
		title.Text = def.name
		title.Parent = billboard
		local titleLimit = Instance.new("UITextSizeConstraint")
		titleLimit.MaxTextSize = 10
		titleLimit.Parent = title
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, 0, 0.42, 0)
		sub.Position = UDim2.fromScale(0, 0.54)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.TextColor3 = Color3.fromRGB(230, 236, 244)
		sub.Text = "+1 - CLICK TO COLLECT"
		sub.Parent = billboard
		local subLimit = Instance.new("UITextSizeConstraint")
		subLimit.MaxTextSize = 8
		subLimit.Parent = sub

		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 11
		click.Parent = model
		local item = { ready = true }
		click.MouseClick:Connect(function(player)
			if not item.ready then
				return
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				return
			end
			local inv = State.materialTable(player, true)
			if (inv[kind] or 0) >= CONFIG.maxMaterial then
				notify(player, def.name .. " FULL (" .. CONFIG.maxMaterial .. ")")
				return
			end
			inv[kind] = (inv[kind] or 0) + 1
			notify(player, "COLLECTED " .. def.name .. " (+1)  -  PRESS C TO CRAFT")
			floatingText(Vector3.new(x, baseY + 1.6, z), "+1 " .. def.short, def.color)
			SFX.coin(Vector3.new(x, baseY + 0.8, z), 0.35)
			State.refreshCraftUi(player)
			item.ready = false
			for _, part in ipairs(parts) do
				part.Transparency = 1
			end
			billboard.Enabled = false
			click.MaxActivationDistance = 0
			task.delay(def.respawn, function()
				if not item.ready then
					item.ready = true
					for _, part in ipairs(parts) do
						part.Transparency = 0
					end
					billboard.Enabled = true
					click.MaxActivationDistance = 11
				end
			end)
		end)
		return model
	end

	----------------------------------------------------------------
	-- Zombie kill drops (called from killZombie)
	----------------------------------------------------------------
	State.craftingOnZombieKilled = function(zombie, player, position)
		if not player or not player.Parent or not position then
			return
		end
		if zombie.isBoss then
			State.addMaterial(player, "metal", 3, position + Vector3.new(-1.4, 0, 0))
			State.addMaterial(player, "copper", 2, position)
			State.addMaterial(player, "silver", 2, position + Vector3.new(1.4, 0, 0))
			return
		end
		-- Regular / mutant kills: 15% chance of one material (mostly metal,
		-- sometimes copper, rarely silver).
		local roll = math.random()
		if roll < 0.015 then
			State.addMaterial(player, "silver", 1, position)
		elseif roll < 0.06 then
			State.addMaterial(player, "copper", 1, position)
		elseif roll < 0.15 then
			State.addMaterial(player, "metal", 1, position)
		end
	end

	----------------------------------------------------------------
	-- Roadkill (called from the vehicle heartbeat when a vehicle moved)
	----------------------------------------------------------------
	State.roadkillCheck = function(vehicle, driver)
		if not driver or not driver.Parent or playerInLobby(driver) then
			return
		end
		local speed = math.abs(vehicle.speed or 0)
		if speed < CONFIG.roadkillMinSpeed then
			return
		end
		local now = os.clock()
		local yaw = vehicle.yaw
		local fx, fz = math.cos(yaw), -math.sin(yaw)
		local rx, rz = math.sin(yaw), math.cos(yaw)
		local halfLen = (vehicle.frontHalf or 4.0) + 0.8
		local halfWid = 3.0
		local hitDamage = math.clamp(
			speed * CONFIG.roadkillDamagePerSpeed,
			CONFIG.roadkillMinDamage,
			CONFIG.roadkillMaxDamage
		)
		for index = #State.zombies, 1, -1 do
			local zombie = State.zombies[index]
			if zombie and not zombie.dead and not zombie.crow and zombie.kind == "ambient"
				and zombie.model and zombie.model.Parent then
				local zpos = zombie.model:GetPivot().Position
				if math.abs((zombie.floorY or 0) - vehicle.position.Y) < 2.5 then
					local dx, dz = zpos.X - vehicle.position.X, zpos.Z - vehicle.position.Z
					local along = dx * fx + dz * fz
					local side = dx * rx + dz * rz
					if math.abs(along) <= halfLen and math.abs(side) <= halfWid
						and now - (zombie.lastRoadkillAt or -10) >= 0.55 then
						zombie.lastRoadkillAt = now
						local dmg = hitDamage
						if zombie.isBoss then
							dmg *= CONFIG.roadkillBossMul
						else
							zombie.stunUntil = math.max(zombie.stunUntil or 0, now + 0.5)
						end
						damageZombie(zombie, dmg, driver)
						if zombie.dead then
							State.roadkillCount[driver] = (State.roadkillCount[driver] or 0) + 1
							if State.trackStat then
								State.trackStat(driver, "roadkills", 1)
							end
							floatingText(Vector3.new(zpos.X, zpos.Y + 2.4, zpos.Z), "ROADKILL!", Color3.fromRGB(255, 196, 96))
						end
						if now - (vehicle.lastRoadkillSfxAt or -10) >= 0.45 then
							vehicle.lastRoadkillSfxAt = now
							SFX.slam(zpos.X, zpos.Y - 1.5, zpos.Z, 4)
						end
					end
				end
			end
		end
	end

	----------------------------------------------------------------
	-- Overhead map data (built in BOOT after buildWorld)
	----------------------------------------------------------------
	State.buildMapData = function()
		local data = {
			minX = -240, maxX = 240, minZ = -330, maxZ = 342,
			roads = {}, areas = {}, buildings = {}, labels = {},
		}
		-- Areas (drawn first, under roads and buildings).
		for _, area in ipairs({
			{ x = 0, z = -68, w = 130, d = 80, k = "fort" },
			{ x = 0, z = 271, w = 480, d = 142, k = "forest" },
			{ x = 0, z = 109, w = 480, d = 36, k = "park" },
			{ x = -141, z = -46, w = 46, d = 32, k = "graveyard" },
			{ x = -166, z = -213, w = 60, d = 42, k = "lake" },
		}) do
			table.insert(data.areas, area)
		end
		-- Roads: Main Street, Second Street, Fort Road, park paths, hospital walkway.
		for _, road in ipairs({
			{ x = 0, z = 40, w = 480, d = 16 },
			{ x = 0, z = 140, w = 480, d = 16 },
			{ x = 0, z = 77.5, w = 20, d = 225 },
			{ x = -128, z = 109, w = 224, d = 8 },
			{ x = 128, z = 109, w = 224, d = 8 },
			{ x = 0, z = -167, w = 8, d = 122 },
		}) do
			table.insert(data.roads, road)
		end
		-- Special building kinds by rounded center (all other boxes are house / shop).
		local specialKeys = {
			["-90:7"] = "diner",
			["170:-6"] = "gas",
			["-202:1"] = "warehouse",
			["46:4"] = "school",
			["115:4"] = "police",
		}
		if State.hospitalCenter then
			specialKeys[math.floor(State.hospitalCenter.X + 0.5) .. ":" .. math.floor(State.hospitalCenter.Z + 0.5)] = "hospital"
		end
		if State.crowFarm then
			specialKeys[math.floor(State.crowFarm.X + 0.5) .. ":" .. math.floor(State.crowFarm.Z + 0.5)] = "farm"
		end
		if State.dogKennel then
			specialKeys[math.floor(State.dogKennel.X + 0.5) .. ":" .. math.floor(State.dogKennel.Z + 0.5)] = "kennel"
		end
		for _, box in ipairs(State.buildings) do
			local cx = (box.minX + box.maxX) * 0.5
			local cz = (box.minZ + box.maxZ) * 0.5
			local w = (box.maxX - box.minX) - 2
			local d = (box.maxZ - box.minZ) - 2
			local key = math.floor(cx + 0.5) .. ":" .. math.floor(cz + 0.5)
			local kind = specialKeys[key] or (box.mutant and "hospital") or (box.house and "house") or "shop"
			table.insert(data.buildings, {
				x = math.floor(cx * 10 + 0.5) / 10,
				z = math.floor(cz * 10 + 0.5) / 10,
				w = w, d = d, k = kind,
			})
		end
		-- Labels use a palette key c and a size class s.
		for _, label in ipairs({
			{ x = 0, z = -68, t = "FORT", c = "gold", s = "big" },
			{ x = 0, z = -260, t = "HOSPITAL", c = "red", s = "big" },
			{ x = 46, z = 4, t = "SCHOOL", c = "gold", s = "mid" },
			{ x = 115, z = 4, t = "POLICE", c = "blue", s = "mid" },
			{ x = 150, z = -176, t = "FARM", c = "orange", s = "mid" },
			{ x = -158, z = -142, t = "KENNEL", c = "green", s = "mid" },
			{ x = -90, z = 7, t = "DINER", c = "white", s = "small" },
			{ x = 170, z = -6, t = "GAS", c = "white", s = "small" },
			{ x = -202, z = 1, t = "WAREHOUSE", c = "white", s = "small" },
			{ x = -141, z = -46, t = "GRAVEYARD", c = "gray", s = "small" },
			{ x = -166, z = -213, t = "LAKE", c = "blue", s = "small" },
			{ x = -150, z = 100, t = "CHECKPOINT", c = "red", s = "small" },
			{ x = 150, z = 97, t = "PARK", c = "green", s = "small" },
			{ x = 0, z = 40, t = "MAIN STREET", c = "road", s = "road" },
			{ x = 0, z = 140, t = "SECOND STREET", c = "road", s = "road" },
			{ x = 0, z = 84, t = "FORT RD", c = "road", s = "road" },
			{ x = 0, z = 264, t = "NORTH FOREST", c = "forest", s = "big" },
			{ x = 0, z = -305, t = "B7 BUNKER: ELEVATOR INSIDE HOSPITAL", c = "gray", s = "tiny" },
		}) do
			table.insert(data.labels, label)
		end
		State.mapData = data
		return data
	end
end)

----------------------------------------------------------------
-- WEAPON TIERS + GUN RACK RESTOCK (v57)
----------------------------------------------------------------
-- Guns are no longer "grab a flamethrower in the first five minutes" freebies:
--   * Every gun, melee and throwable has a tier 1-5. Tier 1 is free from the
--     start; tiers 2-5 unlock by SURVIVING in the current run: T2 at 3:00,
--     T3 at 6:00, T4 at 10:00, T5 at 15:00 (State.survivalStart, reset on
--     death). Clicking a locked rack explains what is needed.
--   * Gun racks show their requirement on the billboard and are no longer
--     infinite: taking a gun empties the rack (display hidden) and it
--     restocks after CONFIG.gunRackRespawn (150s = 2:30) with a live
--     "TAKEN - RESTOCKS IN m:ss" countdown in the restock loop.
--   * Supply drop gun rolls only pick from tiers the opener has unlocked, so
--     supply drops spawn tier-appropriate guns over time.
--   * New tiers announce themselves once per run with a message + jingle.
task.spawn(function()
	local TIER_TIMES = { 0, 180, 360, 600, 900 }
	local TIER_NAMES = { "SCAVENGER", "SURVIVOR", "HUNTER", "VETERAN", "LEGEND" }
	local WEAPON_TIER = {
		-- Tier 1 - Scavenger (free from the start)
		pistol = 1, smg = 1, magnum = 1, shotgun = 1,
		axe = 1, bat = 1, spikedbat = 1, shuriken = 1, dagger = 1,
		-- Tier 2 - Survivor (survive 3:00)
		rifle = 2, viper = 2, autoshotgun = 2, molotov = 2,
		-- Tier 3 - Hunter (survive 6:00)
		sniper = 3, carbine = 3, crossbow = 3, lmg = 3,
		-- Tier 4 - Veteran (survive 10:00)
		flamethrower = 4, minigun = 4, frostcannon = 4, grenadelauncher = 4, tesla = 4,
		-- Tier 5 - Legend (survive 15:00)
		railgun = 5, rpg = 5, plasma = 5, rocketpod = 5, doomsday = 5,
	}
	State.WEAPON_TIERS = WEAPON_TIER
	State.WEAPON_TIER_TIMES = TIER_TIMES
	State.WEAPON_TIER_NAMES = TIER_NAMES
	State.WEAPON_TIER_COUNT = #TIER_TIMES

	State.weaponTierOf = function(weaponId)
		return WEAPON_TIER[weaponId] or 1
	end

	State.currentWeaponTier = function(player)
		local startedAt = State.survivalStart[player]
		local seconds = startedAt and math.max(0, os.clock() - startedAt) or 0
		local tier = 1
		for index = 2, #TIER_TIMES do
			if seconds >= TIER_TIMES[index] then
				tier = index
			end
		end
		return tier, seconds
	end

	State.weaponTierCheck = function(player, weaponId)
		local tier = WEAPON_TIER[weaponId] or 1
		if tier <= 1 then
			return true, nil
		end
		local current, seconds = State.currentWeaponTier(player)
		if current >= tier then
			return true, nil
		end
		return false, "TIER " .. tier .. " - SURVIVE " .. formatDuration(TIER_TIMES[tier])
			.. " IN ONE RUN (YOU: " .. formatDuration(math.floor(seconds)) .. ")"
	end

	-- Base billboard text for a rack: tier 1 racks stay "FREE - CLICK TO TAKE".
	State.gunTierLabel = function(weaponId)
		local tier = WEAPON_TIER[weaponId] or 1
		if tier <= 1 then
			return "FREE - CLICK TO TAKE"
		end
		return "TIER " .. tier .. " - SURVIVE " .. formatDuration(TIER_TIMES[tier]) .. " IN ONE RUN"
	end

	-- Restock loop: countdown the billboard text four times a second while a
	-- rack is empty, then put the display gun back and mark it ready.
	task.spawn(function()
		while true do
			task.wait(0.25)
			local now = os.clock()
			for _, rack in ipairs(State.gunRacks) do
				if not rack.ready then
					local left = rack.readyAt - now
					if left <= 0 then
						rack.ready = true
						rack.readyAt = 0
						if rack.display then
							rack.display.Parent = workspace
						end
						rack.sub.Text = rack.baseText
						rack.sub.TextColor3 = rack.baseColor
					else
						local shown = "TAKEN - RESTOCKS IN " .. formatDuration(math.ceil(left))
						if rack.sub.Text ~= shown then
							rack.sub.Text = shown
						end
					end
				end
			end
		end
	end)

	-- Tier unlock announcements for each player's current run.
	task.spawn(function()
		while true do
			task.wait(0.25)
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Parent then
					local tier = State.currentWeaponTier(player)
					local previous = State.weaponTierNotified[player] or 0
					if tier > previous then
						State.weaponTierNotified[player] = tier
						if tier >= 2 then
							notify(
								player,
								"TIER " .. tier .. " " .. TIER_NAMES[tier] .. " UNLOCKED ("
									.. formatDuration(TIER_TIMES[tier]) .. " SURVIVED) - NEW GUNS IN RACKS & DROPS"
							)
							SFX.atPlayer(player, "levelUp", 0.55)
						end
					elseif tier < previous then
						State.weaponTierNotified[player] = tier
					end
				end
			end
		end
	end)
end)

----------------------------------------------------------------
-- FOOD & WATER POUCH (v58): 2 extra carry slots for food and water
----------------------------------------------------------------
-- Clicking a food/water pickup in the world now pockets it in the first
-- empty pouch slot (instead of eating immediately). Press Z / X or click the
-- two HUD slots (FoodSlot1 / FoodSlot2, left column under the hunger bars)
-- to eat/drink from them; the item is only consumed when it actually helps
-- (heals, or fills some food/thirst), so nothing is wasted at full bars.
-- Medkits are not pouch items - they still heal on the spot. Both slots are
-- saved as `foodSlots` and survive death (like materials / trap kits).
task.spawn(function(foodEvent)
	State.FOOD_SLOT_ITEMS = { burger = true, soda = true, beans = true, water = true }
	State.FOOD_SLOT_COUNT = 2

	State.foodSlotTable = function(player, create)
		local slots = State.foodSlots[player]
		if not slots and create then
			slots = { false, false }
			State.foodSlots[player] = slots
		end
		return slots
	end

	-- Pouch a food/water kind into the first empty slot. Returns 1 / 2, or
	-- nil when it isn't pouch-able (medkit) or both slots are full.
	State.storeFoodSlot = function(player, kind)
		if not player or not player.Parent or not State.FOOD_SLOT_ITEMS[kind] then
			return nil
		end
		local slots = State.foodSlotTable(player, true)
		for index = 1, State.FOOD_SLOT_COUNT do
			if not slots[index] then
				slots[index] = kind
				return index
			end
		end
		return nil
	end

	-- Apply a food/water item's heal + hunger + thirst now. Refuses (returns
	-- false) when health, food and thirst are all full for that item, so the
	-- caller can keep it in the slot.
	State.applyFoodItem = function(player, kind)
		local def = FOOD_DEFS[kind]
		local character = player and player.Parent and player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not def or not humanoid or humanoid.Health <= 0 then
			return false, ""
		end
		local hunger = State.hunger[player] or 100
		local thirst = State.thirst[player] or 100
		local needHealth = humanoid.Health < humanoid.MaxHealth
		local needHunger = (def.hunger or 0) > 0 and hunger < 99.5
		local needThirst = (def.thirst or 0) > 0 and thirst < 99.5
		if not (needHealth or needHunger or needThirst) then
			return false, ""
		end
		local bits = {}
		if needHealth and (def.heal or 0) > 0 then
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + def.heal)
			table.insert(bits, "+" .. def.heal .. " HP")
		end
		if (def.hunger or 0) > 0 then
			State.hunger[player] = math.clamp(hunger + def.hunger, 0, 100)
			if State.hunger[player] >= 35 then
				State.hungerWarned[player] = nil
			end
			table.insert(bits, "+" .. def.hunger .. " FOOD")
		end
		if (def.thirst or 0) > 0 then
			State.thirst[player] = math.clamp(thirst + def.thirst, 0, 100)
			if State.thirst[player] >= 35 then
				State.thirstWarned[player] = nil
			end
			table.insert(bits, "+" .. def.thirst .. " THIRST")
		end
		return true, table.concat(bits, "  ")
	end

	State.useFoodSlot = function(player, slot)
		if not player or not player.Parent or (slot ~= 1 and slot ~= 2) then
			return false
		end
		if State.downed and State.downed[player] then
			notify(player, "YOU ARE DOWN - WAIT FOR A REVIVE")
			return false
		end
		local slots = State.foodSlotTable(player, false)
		local kind = slots and slots[slot]
		if type(kind) ~= "string" or not State.FOOD_SLOT_ITEMS[kind] then
			notify(player, "FOOD SLOT " .. slot .. " IS EMPTY - CLICK FOOD OR WATER IN THE WORLD TO STORE IT")
			return false
		end
		local now = os.clock()
		if now - (State.foodUseAt[player] or 0) < 0.25 then
			return false
		end
		State.foodUseAt[player] = now
		local def = FOOD_DEFS[kind]
		local used, summary = State.applyFoodItem(player, kind)
		if not used then
			notify(player, "YOU'RE FULL - KEEPING " .. def.name .. " IN FOOD SLOT " .. slot)
			return false
		end
		slots[slot] = false
		local character = player.Character
		local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
		if head then
			floatingText(head.Position + Vector3.new(0, 2.2, 0), summary, Color3.fromRGB(120, 230, 140))
		end
		notify(player, (kind == "water" and "DRANK " or "ATE ") .. def.name .. "  " .. summary)
		return true
	end

	State.foodHandleAction = function(player, action, arg)
		if action == "use" and (arg == 1 or arg == 2) then
			State.useFoodSlot(player, arg)
		end
	end

	foodEvent.Name = "FoodAction"
	foodEvent.Parent = ReplicatedStorage
	foodEvent.OnServerEvent:Connect(function(player, action, arg)
		if State.foodHandleAction then
			State.foodHandleAction(player, action, arg)
		end
	end)
end, Instance.new("RemoteEvent"))

----------------------------------------------------------------
-- HOUSE CLOSETS + BANDAGES (v59)
----------------------------------------------------------------
-- Every residential house (State.buildings entries with house == true: the 5
-- random houses plus fixed Houses A / B / C) gets one wardrobe closet against
-- the inside of its door wall, left of the doorway. Clicking a ready closet
-- swings the doors open and reveals one
-- random item: 60% a gun (picked from the tiers the opener has unlocked in the
-- current run, same rule as supply drops), 25% a medkit or 15% a bandage.
-- Click the open closet again to take it:
--   * gun     -> acquireWeapon(player, id, true) (normal messages; stays on
--                the shelf if your slots are full and it is weaker)
--   * medkit  -> heals +60 HP if hurt, otherwise it stays for later
--   * bandage -> heals CONFIG.bandageHeal (+25 HP) if hurt, else stays
-- After a successful take the doors close and the closet is empty for
-- CONFIG.closetRespawn (150s); clicking while empty shows the countdown.
-- No floating labels on closets - only the doors/visual loot and click
-- messages. Wrapped in task.spawn so no new top-level locals are added.
task.spawn(function()
	local CLOSET_GUNS = {
		"smg", "magnum", "shotgun", "rifle", "viper", "autoshotgun",
		"sniper", "carbine", "crossbow", "lmg",
		"flamethrower", "minigun", "frostcannon", "grenadelauncher", "tesla",
		"railgun", "rpg", "plasma", "rocketpod", "doomsday",
	}
	local WOOD_DARK = Color3.fromRGB(86, 64, 46)
	local WOOD_MID = Color3.fromRGB(128, 98, 68)
	local WOOD_DOOR = Color3.fromRGB(142, 110, 76)
	local BRASS = Color3.fromRGB(214, 180, 104)
	local OPEN_ANGLE = 1.95

	-- Picks a random unlocked non-pistol gun. When `exclude` is given (reroll
	-- after finding a gun the player already carries), returns nil if every
	-- unlocked gun is excluded so the caller can fall back to a medkit.
	local function pickGunForTier(player, exclude)
		local tier = 1
		if State.currentWeaponTier then
			tier = State.currentWeaponTier(player)
		end
		local pool = {}
		for _, id in ipairs(CLOSET_GUNS) do
			local required = (State.weaponTierOf and State.weaponTierOf(id)) or 1
			if required <= tier and not (exclude and exclude[id]) then
				table.insert(pool, id)
			end
		end
		if #pool == 0 then
			if exclude then
				return nil
			end
			pool = { "smg", "magnum", "shotgun" }
		end
		return pool[math.random(#pool)]
	end

	local function lootName(loot)
		if loot.kind == "gun" then
			local weapon = WEAPON_BY_ID[loot.id]
			return weapon and weapon.name or "GUN"
		elseif loot.kind == "medkit" then
			return "MEDKIT"
		end
		return "BANDAGE"
	end

	local function clearLootVisual(closet)
		for _, obj in ipairs(closet.lootParts or {}) do
			if obj and obj.Parent then
				obj:Destroy()
			end
		end
		closet.lootParts = {}
	end

	local function makeLootVisual(closet, loot)
		local frame = closet.frame
		local parts = {}
		local function pp(name, size, relCF, color, material, shape)
			local part = newPart({
				Name = name,
				Size = size,
				CFrame = frame * relCF,
				Color = color,
				Material = material or Enum.Material.SmoothPlastic,
				Shape = shape or Enum.PartType.Block,
				CanCollide = false,
				CanQuery = false,
				CastShadow = false,
			}, workspace)
			table.insert(parts, part)
			return part
		end
		if loot.kind == "gun" then
			local weapon = WEAPON_BY_ID[loot.id]
			-- v59: gun models are built along local Z (muzzle at -Z), which is
			-- the closet's 5-stud shelf width, so NO 90-degree turn here. Scale
			-- to 0.5 so the longest rifle (6.3 studs) and the widest crossbow
			-- (3.3 studs) both stay inside the 5.0 x 1.7 shelf cubby.
			local model = buildGunDisplay(
				weapon,
				nil,
				frame * CFrame.new(1.05, 5.0, 0),
				workspace
			)
			model.Name = "ClosetGunLoot"
			model:ScaleTo(0.5)
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
					part.CanQuery = false
				end
			end
			table.insert(parts, model)
		elseif loot.kind == "medkit" then
			-- v62: detailed shelf first-aid kit (base band, lid trim, carry handle,
			-- two latches and raised red cross) matching the world medkit pickup.
			local red = Color3.fromRGB(214, 58, 52)
			local darkRed = Color3.fromRGB(174, 48, 46)
			local metal = Color3.fromRGB(188, 194, 202)
			pp("ClosetMedkitBox", Vector3.new(1.2, 0.78, 0.95), CFrame.new(1.05, 4.63, 0), Color3.fromRGB(238, 240, 242))
			pp("ClosetMedkitBand", Vector3.new(1.24, 0.16, 0.99), CFrame.new(1.05, 4.33, 0), darkRed, Enum.Material.SmoothPlastic)
			pp("ClosetMedkitLid", Vector3.new(1.24, 0.09, 0.99), CFrame.new(1.05, 5.055, 0), Color3.fromRGB(222, 226, 232), Enum.Material.SmoothPlastic)
			pp("ClosetMedkitTrim", Vector3.new(1.27, 0.05, 1.02), CFrame.new(1.05, 5.0, 0), red, Enum.Material.SmoothPlastic)
			pp("ClosetMedkitCrossA", Vector3.new(0.08, 0.2, 0.58), CFrame.new(1.68, 4.63, 0), red, Enum.Material.SmoothPlastic)
			pp("ClosetMedkitCrossB", Vector3.new(0.08, 0.58, 0.2), CFrame.new(1.68, 4.63, 0), red, Enum.Material.SmoothPlastic)
			pp("ClosetMedkitPostL", Vector3.new(0.16, 0.13, 0.14), CFrame.new(1.05, 5.15, -0.28), metal, Enum.Material.Metal)
			pp("ClosetMedkitPostR", Vector3.new(0.16, 0.13, 0.14), CFrame.new(1.05, 5.15, 0.28), metal, Enum.Material.Metal)
			pp("ClosetMedkitHandle", Vector3.new(0.2, 0.12, 0.74), CFrame.new(1.05, 5.22, 0), Color3.fromRGB(50, 54, 64), Enum.Material.Rubber)
			pp("ClosetMedkitLatchL", Vector3.new(0.08, 0.2, 0.2), CFrame.new(1.67, 4.95, -0.24), metal, Enum.Material.Metal)
			pp("ClosetMedkitLatchR", Vector3.new(0.08, 0.2, 0.2), CFrame.new(1.67, 4.95, 0.24), metal, Enum.Material.Metal)
		else
			-- v62: layered gauze bandage roll with wrap seams, metal clip, red
			-- mark and two loose gauze tails.
			pp("ClosetBandageRoll", Vector3.new(0.52, 0.68, 0.68), CFrame.new(1.05, 4.6, 0), Color3.fromRGB(238, 228, 208))
			pp("ClosetBandageWrapA", Vector3.new(0.555, 0.11, 0.715), CFrame.new(1.05, 4.74, 0), Color3.fromRGB(218, 206, 182), Enum.Material.Fabric)
			pp("ClosetBandageWrapB", Vector3.new(0.555, 0.11, 0.715), CFrame.new(1.05, 4.47, 0), Color3.fromRGB(224, 212, 188), Enum.Material.Fabric)
			pp("ClosetBandageMark", Vector3.new(0.06, 0.26, 0.26), CFrame.new(1.32, 4.6, 0), Color3.fromRGB(206, 84, 72))
			pp("ClosetBandageClip", Vector3.new(0.1, 0.22, 0.1), CFrame.new(1.34, 4.8, 0.08), Color3.fromRGB(190, 196, 204), Enum.Material.Metal)
			pp("ClosetBandageTail", Vector3.new(0.62, 0.08, 0.32), CFrame.new(1.38, 4.34, 0.12), Color3.fromRGB(244, 236, 218), Enum.Material.Fabric)
			pp("ClosetBandageTail2", Vector3.new(0.4, 0.07, 0.24), CFrame.new(1.32, 4.29, -0.2) * CFrame.Angles(0, 0.35, 0.05), Color3.fromRGB(230, 220, 198), Enum.Material.Fabric)
		end
		closet.lootParts = parts
	end

	local function setDoorAngle(closet, angle)
		closet.doorAngle = angle
		local frame = closet.frame
		local leftHinge = frame * CFrame.new(2.02, 3.56, -2.63)
		local rightHinge = frame * CFrame.new(2.02, 3.56, 2.63)
		closet.leftDoor.CFrame = leftHinge * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, 1.31)
		closet.leftHandle.CFrame = leftHinge * CFrame.Angles(0, angle, 0) * CFrame.new(0.14, 0.02, 2.35)
		closet.rightDoor.CFrame = rightHinge * CFrame.Angles(0, -angle, 0) * CFrame.new(0, 0, -1.31)
		closet.rightHandle.CFrame = rightHinge * CFrame.Angles(0, -angle, 0) * CFrame.new(0.14, 0.02, -2.35)
	end

	local swingDoors = nil
	swingDoors = function(closet, target)
		if closet.swinging then
			closet.pendingAngle = target
			return
		end
		closet.swinging = true
		task.spawn(function()
			local from = closet.doorAngle or 0
			for step = 1, 8 do
				task.wait(0.025)
				setDoorAngle(closet, from + (target - from) * (step / 8))
			end
			closet.doorAngle = target
			closet.swinging = false
			if closet.pendingAngle then
				local nextAngle = closet.pendingAngle
				closet.pendingAngle = nil
				swingDoors(closet, nextAngle)
			end
		end)
	end

	State.makeCloset = function(frame)
		local model = Instance.new("Model")
		model.Name = "Closet"
		local parts = {}
		local function cp(name, size, relCF, color, material, collide)
			local part = newPart({
				Name = name,
				Size = size,
				CFrame = frame * relCF,
				Color = color,
				Material = material or Enum.Material.Wood,
				CanCollide = collide == true,
				CanQuery = collide == true,
			}, model)
			table.insert(parts, part)
			return part
		end
		local plinth = cp("ClosetPlinth", Vector3.new(2.0, 0.35, 5.6), CFrame.new(1.05, 0.18, 0), WOOD_DARK, Enum.Material.Wood, true)
		cp("ClosetTop", Vector3.new(2.05, 0.28, 5.62), CFrame.new(1.05, 6.95, 0), WOOD_DARK, Enum.Material.Wood, true)
		cp("ClosetCornice", Vector3.new(2.2, 0.2, 5.82), CFrame.new(1.1, 7.14, 0), WOOD_MID, Enum.Material.Wood, false)
		local backPanel = cp("ClosetBack", Vector3.new(0.22, 6.55, 5.4), CFrame.new(0.12, 3.55, 0), WOOD_DARK, Enum.Material.Wood, true)
		cp("ClosetSideL", Vector3.new(1.86, 6.55, 0.22), CFrame.new(1.05, 3.55, -2.6), WOOD_MID, Enum.Material.Wood, true)
		cp("ClosetSideR", Vector3.new(1.86, 6.55, 0.22), CFrame.new(1.05, 3.55, 2.6), WOOD_MID, Enum.Material.Wood, true)
		local shelf = cp("ClosetShelf", Vector3.new(1.66, 0.16, 5.1), CFrame.new(1.05, 4.15, 0), WOOD_MID, Enum.Material.Wood, true)
		cp("ClosetRod", Vector3.new(0.14, 0.14, 5.0), CFrame.new(0.65, 6.35, 0), Color3.fromRGB(170, 152, 112), Enum.Material.Metal, false)
		local leftDoor = cp("ClosetDoorL", Vector3.new(0.18, 6.35, 2.62), CFrame.new(0, 0, 0), WOOD_DOOR, Enum.Material.Wood, true)
		local rightDoor = cp("ClosetDoorR", Vector3.new(0.18, 6.35, 2.62), CFrame.new(0, 0, 0), WOOD_DOOR, Enum.Material.Wood, true)
		local leftHandle = cp("ClosetHandleL", Vector3.new(0.14, 0.6, 0.14), CFrame.new(0, 0, 0), BRASS, Enum.Material.Metal, false)
		local rightHandle = cp("ClosetHandleR", Vector3.new(0.14, 0.6, 0.14), CFrame.new(0, 0, 0), BRASS, Enum.Material.Metal, false)
		model.PrimaryPart = plinth
		model.Parent = workspace

		local closet = {
			frame = frame,
			model = model,
			leftDoor = leftDoor,
			rightDoor = rightDoor,
			leftHandle = leftHandle,
			rightHandle = rightHandle,
			state = "ready",
			loot = nil,
			lootParts = {},
			restockAt = 0,
			doorAngle = 0,
			swinging = false,
			pendingAngle = nil,
		}
		setDoorAngle(closet, 0)

		local function attachClick(part)
			local detector = Instance.new("ClickDetector")
			detector.MaxActivationDistance = 9
			detector.MouseClick:Connect(function(player)
				State.closetClick(player, closet)
			end)
			detector.Parent = part
		end
		attachClick(leftDoor)
		attachClick(rightDoor)
		attachClick(plinth)
		attachClick(backPanel)
		attachClick(shelf)

		table.insert(State.closets, closet)
		return closet
	end

	State.closetClick = function(player, closet)
		if not player or not player.Parent or not closet then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		if State.downed and State.downed[player] then
			return
		end
		local now = os.clock()
		if closet.state == "empty" and now >= closet.restockAt then
			closet.state = "ready"
		end
		if closet.state == "empty" then
			notify(
				player,
				"CLOSET EMPTY - RESTOCKS IN "
					.. formatDuration(math.max(0, math.ceil(closet.restockAt - now)))
			)
			return
		end
		if closet.state == "ready" then
			local roll = math.random()
			if roll < 0.60 then
				closet.loot = { kind = "gun", id = pickGunForTier(player) }
			elseif roll < 0.85 then
				closet.loot = { kind = "medkit" }
			else
				closet.loot = { kind = "bandage" }
			end
			clearLootVisual(closet)
			makeLootVisual(closet, closet.loot)
			closet.state = "open"
			swingDoors(closet, OPEN_ANGLE)
			local label = lootName(closet.loot)
			notify(player, "CLOSET OPENED - FOUND A " .. label .. "! CLICK AGAIN TO TAKE IT")
			floatingText(closet.frame.Position + Vector3.new(1.4, 7.9, 0), "FOUND: " .. label, GOLD)
			return
		end

		-- Open: try to take the revealed item.
		local loot = closet.loot
		if not loot then
			closet.state = "ready"
			return
		end
		local success = false
		if loot.kind == "gun" then
			-- v59: never leave a duplicate gun stuck in the closet. If the
			-- opener already carries it, swap the shelf loot for another
			-- unlocked gun they do not carry (or a medkit when every unlocked
			-- gun is already carried) and ask for one more click.
			local carried = State.loadout and State.loadout[player]
			local duplicate = false
			if carried then
				for _, id in ipairs(carried) do
					if id == loot.id then
						duplicate = true
						break
					end
				end
			end
			if duplicate then
				local exclude = { [loot.id] = true }
				for _, id in ipairs(carried) do
					exclude[id] = true
				end
				local oldName = (WEAPON_BY_ID[loot.id] and WEAPON_BY_ID[loot.id].name) or loot.id
				local altId = pickGunForTier(player, exclude)
				if altId then
					closet.loot = { kind = "gun", id = altId }
					local altName = (WEAPON_BY_ID[altId] and WEAPON_BY_ID[altId].name) or altId
					clearLootVisual(closet)
					makeLootVisual(closet, closet.loot)
					notify(player, "ALREADY CARRY " .. oldName .. " - CLOSET NOW HOLDS " .. altName .. "! CLICK AGAIN TO TAKE IT")
				else
					closet.loot = { kind = "medkit" }
					clearLootVisual(closet)
					makeLootVisual(closet, closet.loot)
					notify(player, "ALREADY CARRY " .. oldName .. " - FOUND A MEDKIT INSTEAD! CLICK AGAIN TO TAKE IT")
				end
				return
			end
			success = acquireWeapon(player, loot.id, true) and true or false
		elseif loot.kind == "medkit" then
			if humanoid.Health < humanoid.MaxHealth then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 60)
				notify(player, "USED MEDKIT FROM THE CLOSET  +60 HP")
				floatingText(closet.frame.Position + Vector3.new(1.6, 5.2, 0), "+60 HP", GREEN)
				success = true
			else
				notify(player, "YOU'RE NOT HURT - THE MEDKIT STAYS IN THE CLOSET")
			end
		else
			if humanoid.Health < humanoid.MaxHealth then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + CONFIG.bandageHeal)
				notify(player, "WRAPPED A BANDAGE FROM THE CLOSET  +" .. CONFIG.bandageHeal .. " HP")
				floatingText(
					closet.frame.Position + Vector3.new(1.6, 5.2, 0),
					"+" .. CONFIG.bandageHeal .. " HP",
					GREEN
				)
				success = true
			else
				notify(player, "YOU'RE NOT HURT - THE BANDAGE STAYS IN THE CLOSET")
			end
		end
		if success then
			clearLootVisual(closet)
			closet.loot = nil
			closet.state = "empty"
			closet.restockAt = now + CONFIG.closetRespawn
			swingDoors(closet, 0)
			SFX.atPlayer(player, "coin", 0.4)
		end
	end

	-- One closet per residential house, standing against the inside of the
	-- door wall (the door wall has no windows, so the UNKNOWN's window peeks
	-- stay clear), in the corner to the left of the 8-stud doorway. Wall faces
	-- sit 1.1 studs outside building.innerMinX / innerMaxX. Called from BOOT
	-- right after buildWorld().
	State.buildClosets = function()
		for _, box in ipairs(State.buildings) do
			if box.house and box.innerMinX and box.innerMaxX and box.innerMinZ and box.innerMaxZ and box.doorZ then
				local centerX = (box.innerMinX + box.innerMaxX) * 0.5
				local centerZ = (box.innerMinZ + box.innerMaxZ) * 0.5
				local westFace = box.innerMinX - 1.1
				-- Centre the 5.4-stud-wide closet between the west wall and
				-- the left edge of the 8-stud doorway (centerX - 4).
				local xCenter = (westFace + (centerX - 4.0)) * 0.5
				if box.doorZ > centerZ then
					-- Door on the north (+Z) wall: closet faces -Z (into the room).
					local wallFace = box.doorZ - 0.3
					State.makeCloset(CFrame.new(xCenter, 0.30, wallFace - 0.02) * CFrame.Angles(0, math.rad(90), 0))
				else
					-- Door on the south (-Z) wall: closet faces +Z.
					local wallFace = box.doorZ + 0.3
					State.makeCloset(CFrame.new(xCenter, 0.30, wallFace + 0.02) * CFrame.Angles(0, -math.rad(90), 0))
				end
			end
		end
	end
end)

----------------------------------------------------------------
-- BOOT
----------------------------------------------------------------
buildWorld()
-- v59: one lootable wardrobe closet in every residential house.
if State.buildClosets then
	State.buildClosets()
end
buildLobby()
buildBunker()
if State.finaleBuildWorld then
	State.finaleBuildWorld()
end
-- Overhead map layout for clients (v56): buildings registered by buildWorld,
-- plus the fixed roads, areas and landmark labels.
if State.buildMapData then
	State.buildMapData()
end
startDayNight()
startTeamMessaging()

local damagePad = makePad(Vector3.new(-30, 0.3, -94), Color3.fromRGB(220, 85, 60), buyDamage)
damagePad.title.Text = "DAMAGE +12%"
damagePad.price.Text = CONFIG.damageCost .. " COINS"
damagePad.blurb.Text = "Level " .. CONFIG.maxDamageLevel .. " max"

local firePad = makePad(Vector3.new(-10, 0.3, -94), Color3.fromRGB(230, 170, 50), buyFire)
firePad.title.Text = "FIRE RATE"
firePad.price.Text = CONFIG.fireCost .. " COINS"
firePad.blurb.Text = "Shoot 4% faster per level"

local healthPad = makePad(Vector3.new(10, 0.3, -94), Color3.fromRGB(80, 145, 225), buyHealth)
healthPad.title.Text = "MAX HEALTH +25"
healthPad.price.Text = CONFIG.healthCost .. " COINS"
healthPad.blurb.Text = "Heals you too"

local repairPad = makePad(Vector3.new(30, 0.3, -94), Color3.fromRGB(70, 190, 100), buyRepair)
repairPad.title.Text = "REPAIR WALL"
repairPad.price.Text = CONFIG.repairCost .. " COINS"
repairPad.blurb.Text = "Rebuilds if destroyed"

local lockerPad = makePad(Vector3.new(0, 0.3, -88), Color3.fromRGB(120, 160, 210), cycleWeapon)
lockerPad.title.Text = "GUN LOCKER"
lockerPad.price.Text = "CLICK TO SWAP"
lockerPad.blurb.Text = "Swap your carried guns"

task.spawn(function(challengePad)
	challengePad.title.Text = "CHALLENGE BOARD"
	challengePad.price.Text = "CLICK TO OPEN"
	challengePad.blurb.Text = "Daily + weekly + achievements + titles"
end, makePad(Vector3.new(-20, 0.3, -76), Color3.fromRGB(240, 190, 70), function(player)
	if State.openChallengeBoard then
		State.openChallengeBoard(player)
	end
end))

State.wireSign = makePad(Vector3.new(-48, 0.3, -88), Color3.fromRGB(190, 190, 200), buyWire)
refreshWireSign()

State.turretSign = makePad(Vector3.new(48, 0.3, -88), Color3.fromRGB(255, 120, 80), buyTurret)
refreshTurretSign()

local shootEvent = Instance.new("RemoteEvent")
shootEvent.Name = "Shoot"
shootEvent.Parent = ReplicatedStorage
shootEvent.OnServerEvent:Connect(shoot)

local swapEvent = Instance.new("RemoteEvent")
swapEvent.Name = "SwapGun"
swapEvent.Parent = ReplicatedStorage
-- No argument / anything else = cycle to the next carried weapon (Q / SWAP).
-- A number 1-9 = hold that loadout slot. "drop" = drop the held weapon (G).
swapEvent.OnServerEvent:Connect(function(player, arg)
	if type(arg) == "number" then
		if State.equipSlot then
			State.equipSlot(player, arg)
		end
	elseif arg == "drop" then
		if State.dropEquippedWeapon then
			State.dropEquippedWeapon(player)
		end
	else
		cycleWeapon(player)
	end
end)

-- Sprint remote: the client asks the server to speed up / slow down while
-- Shift or the mobile RUN button is held. Run inside task.spawn so setting it
-- up adds no new top-level locals (the main chunk is at Luau's 200-local cap).
task.spawn(function(sprintEvent)
	sprintEvent.Name = "Sprint"
	sprintEvent.Parent = ReplicatedStorage
	sprintEvent.OnServerEvent:Connect(function(player, wants)
		if typeof(wants) ~= "boolean" then
			return
		end
		State.sprinting[player] = wants or nil
		State.updateSpeed(player)
	end)
end, Instance.new("RemoteEvent"))

-- Aim remote: Right mouse / mobile AIM button. Slows walking while aiming
-- (State.updateSpeed) and tightens spread in shoot().
task.spawn(function(aimEvent)
	aimEvent.Name = "Aim"
	aimEvent.Parent = ReplicatedStorage
	aimEvent.OnServerEvent:Connect(function(player, wants)
		if typeof(wants) ~= "boolean" then
			return
		end
		State.aiming[player] = wants or nil
		State.updateSpeed(player)
	end)
end, Instance.new("RemoteEvent"))

local teamEvent = Instance.new("RemoteEvent")
teamEvent.Name = "TeamAction"
teamEvent.Parent = ReplicatedStorage
teamEvent.OnServerEvent:Connect(function(player, action, data)
	if action == "send" then
		sendTeamRequest(player, data)
	elseif action == "accept" then
		acceptTeamRequest(player)
	elseif action == "decline" then
		declineTeamRequest(player)
	elseif action == "leave" then
		leaveTeam(player)
	elseif action == "follow" then
		requestLeaderServer(player, false)
	elseif action == "refresh" then
		refreshTeamUi(player)
	end
end)

-- Lobby UI remote (v66; v67 routes through State.lobbyAction so the corner UI
-- buttons and the physical step pads share the same lobby-only gating and
-- dispatch). Run inside task.spawn so adding it uses no new top-level local.
task.spawn(function(lobbyEvent)
	lobbyEvent.Name = "LobbyAction"
	lobbyEvent.Parent = ReplicatedStorage
	lobbyEvent.OnServerEvent:Connect(function(player, action, arg)
		if State.lobbyAction then
			State.lobbyAction(player, action, arg)
		end
	end)
end, Instance.new("RemoteEvent"))

-- Crafting + overhead map remotes (v56). CraftAction handles craft / place /
-- open / close; MapAction answers "request" with the town layout table.
task.spawn(function(craftEvent, mapEvent)
	craftEvent.Name = "CraftAction"
	craftEvent.Parent = ReplicatedStorage
	craftEvent.OnServerEvent:Connect(function(player, action, arg, extra)
		if State.craftHandleAction then
			State.craftHandleAction(player, action, arg, extra)
		end
	end)
	mapEvent.Name = "MapAction"
	mapEvent.Parent = ReplicatedStorage
	mapEvent.OnServerEvent:Connect(function(player, action)
		if action ~= "request" then
			return
		end
		if not State.mapData and State.buildMapData then
			State.buildMapData()
		end
		if State.mapData then
			mapEvent:FireClient(player, "data", State.mapData)
		end
	end)
end, Instance.new("RemoteEvent"), Instance.new("RemoteEvent"))

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(function()
		loadPlayer(player)
	end)
end)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(function()
		loadPlayer(player)
	end)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	-- Live traps owned by a leaving player are packed up (v56).
	for index = #State.activeTraps, 1, -1 do
		local trap = State.activeTraps[index]
		if trap.owner == player then
			trap.dead = true
			if trap.model then
				trap.model:Destroy()
			end
			table.remove(State.activeTraps, index)
		end
	end
	if State.finaleOnPlayerLeft then
		State.finaleOnPlayerLeft(player)
	end
	if State.clearDowned then
		State.clearDowned(player)
	end
	State.secondWind[player] = nil
	State.reviveCount[player] = nil

	local incoming = State.teamIncoming[player]
	local outgoing = State.teamOutgoing[player]
	State.team[player] = nil
	State.teamCode[player] = nil
	State.teamIncoming[player] = nil
	State.teamOutgoing[player] = nil
	State.teamTeleporting[player] = nil
	clearTeamLookups(player)

	if incoming and incoming.from and incoming.from.Parent
		and State.teamOutgoing[incoming.from]
		and State.teamOutgoing[incoming.from].to == player then
		State.teamOutgoing[incoming.from] = nil
		refreshTeamUi(incoming.from)
		notify(incoming.from, player.Name .. " LEFT THE GAME")
	end
	if outgoing and outgoing.to and outgoing.to.Parent
		and State.teamIncoming[outgoing.to]
		and State.teamIncoming[outgoing.to].from == player then
		State.teamIncoming[outgoing.to] = nil
		refreshTeamUi(outgoing.to)
	end

	State.hud[player] = nil
	-- Refresh everyone else's team-search list so the leaving player disappears.
	for other in pairs(State.hud) do
		if other ~= player then
			refreshTeamUi(other)
		end
	end
	State.shotCooldown[player] = nil
	State.damageLevel[player] = nil
	State.fireLevel[player] = nil
	State.hpLevel[player] = nil
	State.buyCooldown[player] = nil
	State.weapon[player] = nil
	State.loadout[player] = nil
	State.flashlight[player] = nil
	State.looted[player] = nil
	State.skin[player] = nil
	State.ownedSkins[player] = nil
	State.survivalStart[player] = nil
	State.bestSurvival[player] = nil
	State.loaded[player] = nil
	State.loading[player] = nil
	State.bossKills[player] = nil
	State.resume[player] = nil
	State.sprinting[player] = nil
	State.aiming[player] = nil
	State.permDamage[player] = nil
	State.level[player] = nil
	State.xp[player] = nil
	State.dailyDay[player] = nil
	State.dailyStreak[player] = nil
	State.lifeKills[player] = nil
	State.streakTier[player] = nil
	State.dailyDay[player] = nil
	State.dailyStats[player] = nil
	State.dailyClaimed[player] = nil
	State.dailyNotified[player] = nil
	State.weeklyWeek[player] = nil
	State.weeklyStats[player] = nil
	State.weeklyClaimed[player] = nil
	State.weeklyNotified[player] = nil
	State.lifetimeStats[player] = nil
	State.indexKills[player] = nil
	State.achievements[player] = nil
	State.selectedTitle[player] = nil
	State.challengeTab[player] = nil
	State.challengePage[player] = nil
	State.permSpeed[player] = nil
	State.permHealth[player] = nil
	State.permSlots[player] = nil
	State.maxSlots[player] = nil
	State.hunger[player] = nil
	State.thirst[player] = nil
	State.hungerWarned[player] = nil
	State.thirstWarned[player] = nil
	State.starveTick[player] = nil
	State.wood[player] = nil
	State.fuelCans[player] = nil
	State.buildCooldown[player] = nil
	State.modBag[player] = nil
	State.weaponMods[player] = nil
	State.modCooldown[player] = nil
	State.notesFound[player] = nil
	State.unknownActionAt[player] = nil
	State.throwAmmo[player] = nil
	State.cures[player] = nil
	State.ammo[player] = nil
	State.ammoGranted[player] = nil
	State.outOfAmmoAt[player] = nil
	State.scavengeAt[player] = nil
	State.materials[player] = nil
	State.trapKit[player] = nil
	State.craftCooldown[player] = nil
	State.placeCooldown[player] = nil
	State.craftOpen[player] = nil
	State.craftCount[player] = nil
	State.roadkillCount[player] = nil
	State.weaponTierNotified[player] = nil
	State.foodSlots[player] = nil
	State.foodUseAt[player] = nil
	State.saveDisabled[player] = nil
	SFX.forget(player)
end)

task.spawn(function()
	while true do
		updateHUD()
		task.wait(0.2)
	end
end)

-- Hunger and thirst: both bars slowly drain while alive in town. At zero the
-- player loses a little health every couple of seconds (never below 1 HP).
task.spawn(function()
	while true do
		task.wait(1)
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and not playerInLobby(player) then
				local hunger = math.max(0, (State.hunger[player] or 100) - 1 / CONFIG.hungerDrainSeconds)
				local thirst = math.max(0, (State.thirst[player] or 100) - 1 / CONFIG.thirstDrainSeconds)
				State.hunger[player] = hunger
				State.thirst[player] = thirst
				if hunger <= 25 and not State.hungerWarned[player] then
					State.hungerWarned[player] = true
					showMessage(player, "YOU ARE HUNGRY - EAT SOMETHING", 3)
				elseif hunger > 35 then
					State.hungerWarned[player] = nil
				end
				if thirst <= 25 and not State.thirstWarned[player] then
					State.thirstWarned[player] = true
					showMessage(player, "YOU ARE THIRSTY - DRINK WATER", 3)
				elseif thirst > 35 then
					State.thirstWarned[player] = nil
				end
				if hunger <= 0 or thirst <= 0 then
					State.starveTick[player] = (State.starveTick[player] or 0) + 1
					if State.starveTick[player] >= CONFIG.starveDamageEvery then
						State.starveTick[player] = 0
						local damage = 0
						if hunger <= 0 then
							damage += 2
						end
						if thirst <= 0 then
							damage += 3
						end
						if damage > 0 and humanoid.Health > CONFIG.starveMinHealth then
							humanoid.Health = math.max(CONFIG.starveMinHealth, humanoid.Health - damage)
							if humanoid.Health > 0 then
								showMessage(
									player,
									hunger <= 0 and "STARVING - EAT FOOD!" or "DEHYDRATED - DRINK WATER!",
									2
								)
							end
						end
					end
				else
					State.starveTick[player] = 0
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		updateLeaderboards()
	end
end)

task.spawn(startSurvival)

-- Random zombie growls drift in from living zombies close to players.
task.spawn(function()
	while true do
		task.wait(math.random(2, 5))
		local chosen = nil
		local seen = 0
		for _, zombie in ipairs(State.zombies) do
			if not zombie.dead and zombie.kind ~= "bunker" and not zombie.isBoss then
				local position = zombie.model:GetPivot().Position
				local near = false
				for _, player in ipairs(Players:GetPlayers()) do
					local character = player.Character
					local root = character and character:FindFirstChild("HumanoidRootPart")
					if root and (root.Position - position).Magnitude < 55 then
						near = true
						break
					end
				end
				if near then
					seen += 1
					if math.random(seen) == 1 then
						chosen = position
					end
				end
			end
		end
		if chosen then
			SFX.zombieGrowl(chosen)
		end
	end
end)

RunService.Heartbeat:Connect(function(delta)
	local now = os.clock()
	local buildingAt = State.buildingAt
	-- v69: cache living player root positions once per frame; the door loop and
	-- the zombie animation LOD both use this list instead of re-reading every
	-- character for every door and zombie.
	local playerRootPositions = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local ch = pl.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if root then
			playerRootPositions[#playerRootPositions + 1] = root.Position
		end
	end

	-- Doors slide open for nearby players; smashed doors respawn on a timer.
	for _, door in ipairs(State.doors) do
		if door.dead then
			if door.respawnAt and now >= door.respawnAt then
				State.respawnDoor(door)
			end
		else
			local dpos = door.closedCF.Position
			local near = false
			for _, rootPos in ipairs(playerRootPositions) do
				local dx = rootPos.X - dpos.X
				local dz = rootPos.Z - dpos.Z
				if dx * dx + dz * dz < 42 then
					near = true
					break
				end
			end
			local target = near and 1 or 0
			if math.abs(door.open - target) > 0.002 then
				door.open += (target - door.open) * math.min(1, delta * 9)
				if math.abs(door.open - target) < 0.01 then
					door.open = target
				end
				door.part.CFrame = door.closedCF + Vector3.new(door.slide * door.open, 0, 0)
				door.part.CanCollide = door.open < 0.45
			end
		end
	end

	-- Vehicles: arcade driving from each VehicleSeat's Throttle / Steer input.
	for _, vehicle in ipairs(State.vehicles) do
		local seat = vehicle.seat
		local occupant = seat.Occupant
		local driver = nil
		if occupant and occupant.Parent then
			driver = Players:GetPlayerFromCharacter(occupant.Parent)
		end
		local throttle = 0
		local steer = 0
		if driver then
			throttle = seat.Throttle or 0
			steer = seat.Steer or 0
		end
		local fuelOk = vehicle.fuel > 0
		local targetSpeed = 0
		if driver and fuelOk then
			targetSpeed = throttle * vehicle.maxSpeed
			if throttle < -0.05 then
				targetSpeed = throttle * vehicle.maxSpeed * 0.5
			end
		end
		local dv = targetSpeed - vehicle.speed
		local rate = (targetSpeed ~= 0) and vehicle.accel or vehicle.brake
		vehicle.speed += math.clamp(dv, -rate * delta, rate * delta)
		if math.abs(vehicle.speed) < 0.08 and targetSpeed == 0 then
			vehicle.speed = 0
		end
		local yawChanged = false
		if math.abs(vehicle.speed) > 0.3 and steer ~= 0 then
			local beforeYaw = vehicle.yaw
			-- v59: VehicleSeat.Steer is +1 for A (left) / -1 for D (right).
			-- Positive yaw turns the nose left in Roblox, so steering adds
			-- (+steer) now instead of subtracting (which made A turn right).
			vehicle.yaw += steer * vehicle.turnRate * delta
				* math.min(1, math.abs(vehicle.speed) / 12)
				* (vehicle.speed >= 0 and 1 or -1)
			yawChanged = beforeYaw ~= vehicle.yaw
		end
		local moved = false
		if math.abs(vehicle.speed) > 0.15 then
			local forward = Vector3.new(math.cos(vehicle.yaw), 0, -math.sin(vehicle.yaw))
			local stepDist = vehicle.speed * delta
			local dirSign = stepDist >= 0 and 1 or -1
			local ray = RaycastParams.new()
			ray.FilterType = Enum.RaycastFilterType.Exclude
			ray.FilterDescendantsInstances = { vehicle.model }
			local origin = vehicle.position + Vector3.new(0, 1.35, 0) + forward * (vehicle.frontHalf * dirSign)
			local result = workspace:Raycast(origin, forward * (math.abs(stepDist) + 2.2) * dirSign, ray)
			local blocked = false
			if result then
				local inst = result.Instance
				if inst and inst.CanCollide then
					local anc = inst:FindFirstAncestorOfClass("Model")
					if not (anc and (anc:GetAttribute("Zombie") or anc:FindFirstChildOfClass("Humanoid"))) then
						blocked = true
					end
				end
			end
			local newPos = vehicle.position + forward * stepDist
			if blocked
				or newPos.X < MAP.minX + 8 or newPos.X > MAP.maxX - 8
				or newPos.Z < MAP.minZ + 8 or newPos.Z > MAP.maxZ - 4 then
				vehicle.speed = 0
			else
				vehicle.position = newPos
				moved = true
				local useRate = (0.35 + 0.65 * math.min(1, math.abs(vehicle.speed) / vehicle.maxSpeed))
					* CONFIG.fuelUsePerSecond
				local beforeFuel = vehicle.fuel
				vehicle.fuel = math.max(0, vehicle.fuel - useRate * delta)
				if (beforeFuel > 0) ~= (vehicle.fuel > 0)
					or math.abs(vehicle.fuel - (vehicle.labelFuel or -1)) >= 1 then
					vehicle.labelFuel = vehicle.fuel
					State.refreshVehicleLabel(vehicle)
					-- v59: the floating fuel label is gone, so tell the driver the
					-- moment the tank runs dry while they are driving.
					if beforeFuel > 0 and vehicle.fuel <= 0 and driver then
						notify(driver, "OUT OF FUEL - REFUEL AT THE FUEL TANK WITH A FUEL CAN")
					end
				end
			end
		end
		if moved or yawChanged then
			vehicle.model:PivotTo(
				CFrame.new(vehicle.position.X, 0, vehicle.position.Z)
					* CFrame.Angles(0, vehicle.yaw, 0)
					* vehicle.localBody
			)
		end
		-- Roadkill (v56): a moving vehicle with a driver bowls over ground
		-- zombies it touches. Defined in the CRAFTING + TRAPS block before BOOT.
		if moved and State.roadkillCheck then
			State.roadkillCheck(vehicle, driver)
		end
	end

	updateBunkerEncounter(now)
	updateSupplyDrops(now)

	if State.spinDisplay then
		local display = State.spinDisplay
		display.model:PivotTo(CFrame.new(display.position) * CFrame.Angles(0, now * 1.6, 0))
	end

	for _, light in ipairs(State.fireLights) do
		local base = light:GetAttribute("BaseBrightness") or 2.2
		light.Brightness = base + math.noise(now * 2.5) * 0.45
	end

	-- Streetlights: steady at night, off in the day; broken ones flicker randomly.
	for _, lamp in ipairs(State.streetLights) do
		if State.phase == "night" then
			if lamp.broken then
				if now >= lamp.nextChange then
					lamp.on = not lamp.on
					lamp.nextChange = now + (
						lamp.on and (3 + math.random() * 12) / 100 or (4 + math.random() * 38) / 100
					)
				end
				if lamp.on then
					local flick = 1.9 + math.noise(now * 23 + lamp.seed) * 0.7
					lamp.light.Brightness = math.clamp(flick, 0.6, 2.6)
					lamp.bulb.Transparency = 0.05
					lamp.bulb.Color = Color3.fromRGB(255, 236, 190)
				else
					lamp.light.Brightness = 0
					lamp.bulb.Transparency = 0.72
					lamp.bulb.Color = Color3.fromRGB(120, 120, 110)
				end
			elseif lamp.light.Brightness ~= 2.2 then
				lamp.light.Brightness = 2.2
				lamp.bulb.Transparency = 0
				lamp.bulb.Color = Color3.fromRGB(255, 232, 180)
			end
		elseif lamp.light.Brightness ~= 0 then
			lamp.light.Brightness = 0
			lamp.bulb.Transparency = 0.7
			lamp.bulb.Color = Color3.fromRGB(150, 150, 148)
		end
	end

	-- turrets
	for _, turret in ipairs(State.turrets) do
		if now >= turret.retargetAt then
			turret.retargetAt = now + 0.15
			local best = nil
			local bestDistance = nil
			local range = turretRange()
			for _, zombie in ipairs(State.zombies) do
				if not zombie.dead and zombie.kind ~= "interior" and zombie.kind ~= "bunker" then
					local zombiePosition = zombie.model:GetPivot().Position
					local distance = (zombiePosition - turret.headPosition).Magnitude
					if distance < range and (not bestDistance or distance < bestDistance) then
						best = zombie
						bestDistance = distance
					end
				end
			end
			turret.target = best
		end

		local target = turret.target
		local direction
		if target and not target.dead then
			local zombiePosition = target.model:GetPivot().Position
			local flat = Vector3.new(
				zombiePosition.X - turret.headPosition.X,
				0,
				zombiePosition.Z - turret.headPosition.Z
			)
			if flat.Magnitude > 0.1 then
				direction = flat.Unit
			end
			if now - turret.lastShot > CONFIG.turretCooldown then
				turret.lastShot = now
				damageZombie(target, turretDamage(), turret.owner, true)
				SFX.turret(turret.headPosition)
				fireTracer(turret.headPosition + (direction or turret.lastDir) * 2.4, zombiePosition)
			end
		end

		if not direction then
			turret.angle += delta * 0.7
			direction = Vector3.new(math.cos(turret.angle), 0, math.sin(turret.angle))
		end
		turret.lastDir = direction
		turret.head.CFrame = CFrame.lookAt(turret.headPosition, turret.headPosition + direction)
		local barrelPosition = turret.headPosition + direction * 1.3
		turret.barrel.CFrame = CFrame.lookAt(barrelPosition, barrelPosition + direction)
	end

	-- zombies
	for index = #State.zombies, 1, -1 do
		local zombie = State.zombies[index]
		if zombie.dead then
			table.remove(State.zombies, index)
			continue
		end

		local position = zombie.model:GetPivot().Position

		if zombie.kind == "ambient" and now >= zombie.wireTick then
			local wire = nearestWire(position, CONFIG.wireContactRadius)
			if wire then
				zombie.wireTick = now + 0.5
				damageZombie(zombie, wireContactDamage(), wire.owner, true)
				if zombie.dead then
					table.remove(State.zombies, index)
					continue
				end
			end
		end

		-- Incendiary Rounds: burning zombies take damage twice a second.
		if zombie.burnUntil and now < zombie.burnUntil and now >= (zombie.burnNext or 0) then
			zombie.burnNext = now + 0.5
			damageZombie(zombie, (zombie.burnDps or 6) * 0.5, State.burningAttackers[zombie], true)
			if zombie.dead then
				table.remove(State.zombies, index)
				continue
			end
		end

		-- Infected crows fly: State.updateCrow handles their circling, swooping,
		-- pecking and wing animation instead of the ground chase below.
		if zombie.crow then
			if State.updateCrow then
				State.updateCrow(zombie, now, delta)
			end
			continue
		end

		-- Stunned by a bear trap or clipped by a vehicle (v56): stand still and
		-- recover instead of chasing, attacking or triggering specials.
		if zombie.stunUntil and now < zombie.stunUntil then
			if State.zombieStandUpright then
				State.zombieStandUpright(zombie)
			end
			animateZombie(zombie, now, delta, false)
			continue
		end

		local targetPlayer = nil
		local targetDistance = nil
		local inBunker = zombie.kind == "bunker"
		local aggroRange = zombie.isBoss and (inBunker and 90 or 200)
			or (zombie.kind == "interior" and 30 or (inBunker and 60 or CONFIG.zombieAggroRange))
		-- Weather that matters: fog / rain / storms make ordinary outdoor
		-- zombies (and infected dogs) notice you later. Bosses, bunker and
		-- indoor zombies keep their normal sight range.
		if zombie.kind == "ambient" and not zombie.isBoss and State.weatherSightMul then
			aggroRange *= State.weatherSightMul()
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root then
				local hidden = zombie.kind == "ambient"
					and State.wallAlive and insideBase(root.Position)
				-- Bosses are too big for doorways and spitters would spit through
				-- walls, so only regular chasers follow players into buildings.
				if insideBuilding(root.Position) and (zombie.isBoss or zombie.variant == "spitter") then
					hidden = true
				end
				if inBunker and not isInBunker(root.Position) then
					hidden = true
				end
				-- Finale rushers ignore players and go straight for the cure machine.
				if zombie.finaleRush then
					hidden = true
				end
				-- Downed players are out of the fight until revived.
				if State.downed and State.downed[player] then
					hidden = true
				end
				if not hidden then
					local distance = (root.Position - position).Magnitude
					if distance < aggroRange and (not targetDistance or distance < targetDistance) then
						targetPlayer = player
						targetDistance = distance
					end
				end
			end
		end

		if updateBossSpecial(zombie, now, delta, targetPlayer, targetDistance) then
			if State.zombieStandUpright then
				State.zombieStandUpright(zombie)
			end
			local special = zombie.special
			animateZombie(zombie, now, delta, special ~= nil and special.phase == "active")
			continue
		end

		local targetPoint = nil
		local targetKind = nil
		local targetWire = nil

		-- "END THE INFECTION" defense: finale rushers beeline for the active
		-- synthesizer / beacon instead of wandering or chasing players.
		local finalePoint = State.finaleZombieTarget and State.finaleZombieTarget(zombie)
		if finalePoint then
			targetPoint = finalePoint
			targetKind = "finale"
		elseif targetPlayer then
			targetPoint = targetPlayer.Character.HumanoidRootPart.Position
			targetKind = "player"
		elseif zombie.kind == "interior" then
			local building = zombie.building
			if not zombie.wanderTarget or now >= zombie.wanderAt then
				zombie.wanderTarget = Vector3.new(
					randRange(building.innerMinX + 1.5, building.innerMaxX - 1.5),
					2.6,
					randRange(building.innerMinZ + 1.5, building.innerMaxZ - 1.5)
				)
				zombie.wanderAt = now + math.random(3, 7)
			end
			targetPoint = zombie.wanderTarget
			targetKind = "wander"
		elseif inBunker then
			if not zombie.wanderTarget or now >= zombie.wanderAt then
				zombie.wanderTarget = Vector3.new(
					randRange(BUNKER.minX, BUNKER.maxX),
					zombie.baseY,
					randRange(BUNKER.minZ, BUNKER.maxZ)
				)
				zombie.wanderAt = now + math.random(3, 7)
			end
			targetPoint = zombie.wanderTarget
			targetKind = "wander"
		else
			local point, structureDistance, kind, wire = nearestStructure(position)
			if point and structureDistance < 60 then
				targetPoint = point
				targetKind = kind
				targetWire = wire
			else
				if not zombie.wanderTarget or now >= zombie.wanderAt then
					zombie.wanderTarget = randomOutdoorPoint()
					zombie.wanderAt = now + math.random(5, 10)
				end
				targetPoint = zombie.wanderTarget
				targetKind = "wander"
			end
		end

		if zombie.variant == "spitter" and targetPlayer and targetDistance
			and targetDistance < CONFIG.spitterRange
			and now - (zombie.lastSpit or 0) > CONFIG.spitterCooldown then
			zombie.lastSpit = now
			zombie.attackAt = now
			firePoisonBall(zombie, targetPlayer)
		end

		if zombie.variant == "hivemother" and targetPlayer and targetDistance
			and targetDistance < 50 and now >= (zombie.nextSummon or 0) then
			zombie.nextSummon = now + CONFIG.hiveMotherSummonCooldown
			zombie.attackAt = now
			local brood = zombie.brood
			if not brood then
				brood = {}
				zombie.brood = brood
			end
			for broodIndex = #brood, 1, -1 do
				local minion = brood[broodIndex]
				if not minion or minion.dead then
					table.remove(brood, broodIndex)
				end
			end
			local room = CONFIG.hiveMotherBroodCap - #brood
			if room > 0 and countAliveZombies() < CONFIG.hordeSafetyLimit then
				popEffect(position)
				SFX.zombieGrowl(position)
				local spawnCount = math.min(CONFIG.hiveMotherBroodCount, room)
				for spawnIndex = 1, spawnCount do
					local angle = (spawnIndex / spawnCount) * math.pi * 2 + math.random() * 0.9
					local spawnPos = position + Vector3.new(math.cos(angle) * 3.2, 0, math.sin(angle) * 3.2)
					if zombie.kind == "interior" and zombie.building then
						local b = zombie.building
						spawnPos = Vector3.new(
							math.clamp(spawnPos.X, b.innerMinX + 1.2, b.innerMaxX - 1.2),
							0,
							math.clamp(spawnPos.Z, b.innerMinZ + 1.2, b.innerMaxZ - 1.2)
						)
					elseif insideBuilding(spawnPos) then
						spawnPos = Vector3.new(position.X, 0, position.Z)
					end
					local minionVariant = spawnIndex % 2 == 0 and "runner" or "crawler"
					local minion = spawnZombieAt(spawnPos, zombie.kind, zombie.building, minionVariant)
					if minion then
						table.insert(brood, minion)
					end
				end
			end
		end

		if zombie.variant == "doctor" then
			updateDoctorAbilities(zombie, now)
		end

		local flat = Vector3.new(targetPoint.X - position.X, 0, targetPoint.Z - position.Z)
		local distance = flat.Magnitude
		local moved = false

		-- Door routing. Zombies are moved by pivoting (no physics), so the only
		-- thing that used to stop them at a building was the rectangle check in
		-- this loop. Now a zombie outside a building you are in walks to that
		-- building's door, steps through the doorway and chases you inside; an
		-- interior zombie follows you out through the same door.
		local zombieBuilding = buildingAt(position)
		local targetBuilding = buildingAt(targetPoint)
		local sameSpace = (zombieBuilding == nil and targetBuilding == nil)
			or (zombieBuilding ~= nil and zombieBuilding == targetBuilding)
		local doorMode = "direct"
		local doorRef = nil
		local moveGoal = targetPoint
		local enterAtMouth = false
		if targetBuilding and zombieBuilding ~= targetBuilding then
			doorMode = "enter"
			doorRef = targetBuilding
			local outPoint = Vector3.new(targetBuilding.doorX, 0, targetBuilding.doorZ + targetBuilding.doorOut * 3.6)
			local inPoint = Vector3.new(targetBuilding.doorX, 0, targetBuilding.doorZ - targetBuilding.doorOut * 3.6)
			local dz = position.Z - targetBuilding.doorZ
			enterAtMouth = math.abs(position.X - targetBuilding.doorX) < 2.8
				and math.abs(dz) < 6.2
				and dz * targetBuilding.doorOut > -0.4
			moveGoal = enterAtMouth and inPoint or outPoint
		elseif zombieBuilding and not targetBuilding then
			doorMode = "exit"
			doorRef = zombieBuilding
			local outPoint = Vector3.new(zombieBuilding.doorX, 0, zombieBuilding.doorZ + zombieBuilding.doorOut * 3.6)
			local inPoint = Vector3.new(zombieBuilding.doorX, 0, zombieBuilding.doorZ - zombieBuilding.doorOut * 3.6)
			local dz = position.Z - zombieBuilding.doorZ
			if math.abs(position.X - zombieBuilding.doorX) < 2.7 and dz * zombieBuilding.doorOut < 0.5 then
				moveGoal = outPoint
			else
				moveGoal = inPoint
			end
		elseif zombieBuilding and targetBuilding and zombieBuilding == targetBuilding then
			doorMode = "inside"
			doorRef = zombieBuilding
		end
		-- Outside legs walk around blocking buildings corner by corner.
		if doorMode == "direct" or (doorMode == "enter" and not enterAtMouth) then
			moveGoal = State.routeGoal(zombie, position, moveGoal, now)
		else
			zombie.routeX = nil
			zombie.routeZ = nil
		end
		-- Doors + barricades: zombies smash them gradually instead of walking
		-- through them. Doors block a building until their HP hits 0.
		local attackDoorRef = nil
		if doorMode == "enter" and targetBuilding.door and not targetBuilding.door.dead then
			local dp = targetBuilding.door.closedCF.Position
			local ddx = position.X - dp.X
			local ddz = position.Z - dp.Z
			if ddx * ddx + ddz * ddz < 26 then
				attackDoorRef = targetBuilding.door
			end
		elseif doorMode == "exit" and zombieBuilding and zombieBuilding.door and not zombieBuilding.door.dead then
			local dp = zombieBuilding.door.closedCF.Position
			local ddx = position.X - dp.X
			local ddz = position.Z - dp.Z
			if ddx * ddx + ddz * ddz < 26 then
				attackDoorRef = zombieBuilding.door
			end
		end
		-- Barricades are tested around waist height (not the model's pivot
		-- height, which is up at the torso for regular zombies and much higher
		-- for bosses) so floor planks, low wall planks and tall vertical planks
		-- all stop zombies while a board high up on a wall can be walked under.
		local probeY = (zombie.floorY or 0) + 0.9
		local attackBar = nil
		if not inBunker then
			local aimFlat = Vector3.new(moveGoal.X - position.X, 0, moveGoal.Z - position.Z)
			if aimFlat.Magnitude > 0.4 then
				local aimDir = aimFlat.Unit
				local probe = position + aimDir * 1.9
				local hitBar = State.barricadeBlock(Vector3.new(probe.X, probeY, probe.Z), 1.0)
					or (zombie.barricadeStuck and not zombie.barricadeStuck.dead and zombie.barricadeStuck) or nil
				if hitBar then
					local bp = hitBar.part.Position
					local bdx = bp.X - position.X
					local bdz = bp.Z - position.Z
					if bdx * bdx + bdz * bdz < 34 and math.abs(bp.Y - probeY) < 6 then
						attackBar = hitBar
					end
				end
			end
		end
		local moveFlat = Vector3.new(moveGoal.X - position.X, 0, moveGoal.Z - position.Z)
		local moveDistance = moveFlat.Magnitude
		local canMove = (doorMode == "inside" and distance > 0.5)
			or (doorMode ~= "inside" and moveDistance > 0.35)

		if attackDoorRef then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				zombie.attackAt = now
				State.damageDoor(attackDoorRef, math.max(6, zombie.damage or 8), zombie)
			end
		elseif attackBar then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				zombie.attackAt = now
				State.damageBarricade(attackBar, math.max(5, zombie.damage or 8), zombie)
			end
		elseif targetKind == "wire" and targetWire and not targetWire.dead and distance < 3.5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				damageWire(targetWire, zombie.structureDamage or CONFIG.zombieWireDamage)
			end
		elseif targetKind == "wall" and State.wallAlive and distance < 3.5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				damageWall(zombie.structureDamage or CONFIG.zombieWallDamage)
			end
		elseif targetKind == "player" and distance < (zombie.variant == "doctor" and 6.8 or 5) and sameSpace then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				local targetCharacter = targetPlayer.Character
				local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
				if targetHumanoid and targetHumanoid.Health > 0 then
					zombie.attackAt = now
					-- Central damage entry point: handles the downed / revive
					-- system (see the "DOWNED + REVIVE" block before BOOT).
					if State.hurtPlayer then
						State.hurtPlayer(targetPlayer, zombie.damage, position)
					else
						targetHumanoid:TakeDamage(zombie.damage)
					end
				end
			end
		elseif targetKind == "finale" and distance < 1.3 then
			-- Pounding on the cure synthesizer / broadcast beacon. Damage is
			-- scaled in State.finaleHitObjective; the finale loop spots 0 HP.
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				zombie.attackAt = now
				if State.finaleHitObjective then
					State.finaleHitObjective(zombie)
				end
			end
		elseif canMove then
			local direction = moveFlat.Unit
			local moveSpeed = zombie.speed
			if zombie.dog then
				-- Infected dogs chase like sprinters but periodically lunge: a
				-- short 1.6x burst with a snarl when a player is 6-24 studs away.
				if targetKind == "player" then
					if now >= (zombie.nextLungeAt or 0) and distance > 6 and distance < 24 then
						zombie.nextLungeAt = now + 3.2 + math.random() * 1.8
						zombie.lungeUntil = now + 0.55
						if now - (zombie.lastSnarl or -10) > 2.5 and SFX.dogSnarl then
							zombie.lastSnarl = now
							SFX.dogSnarl(position)
						end
					end
					if now < (zombie.lungeUntil or 0) then
						moveSpeed *= 1.6
					end
				end
			elseif zombie.variant == "sprinter" and targetKind == "player" then
				if now >= (zombie.nextSprint or 0) then
					zombie.sprintUntil = now + 1.8
					zombie.nextSprint = now + 5
				end
				if now < (zombie.sprintUntil or 0) then
					moveSpeed = zombie.sprintSpeed or CONFIG.sprinterBurstSpeed
				end
			end
			local step = math.min(moveSpeed * delta, math.max(moveDistance, 0.0001))

			local newPosition = nil
			local moveDirection = direction
			zombie.barricadeStuck = nil
			if inBunker then
				local newX = math.clamp(position.X + direction.X * step, BUNKER.minX - 1.5, BUNKER.maxX + 1.5)
				local newZ = math.clamp(position.Z + direction.Z * step, BUNKER.minZ - 1.5, BUNKER.maxZ + 1.5)
				newPosition = Vector3.new(newX, position.Y, newZ)
			elseif doorMode == "inside" then
				local b = doorRef
				local newX = math.clamp(position.X + direction.X * step, b.innerMinX + 0.8, b.innerMaxX - 0.8)
				local newZ = math.clamp(position.Z + direction.Z * step, b.innerMinZ + 0.8, b.innerMaxZ - 0.8)
				-- In the doorway itself do not clamp Z, so the zombie can walk
				-- smoothly through the opening instead of snapping inside.
				if math.abs(position.X - b.doorX) < 2.7
					and (position.Z - b.doorZ) * b.doorOut > -3.4 then
					newZ = position.Z + direction.Z * step
				end
				local blockB = State.barricadeBlock(Vector3.new(newX, probeY, newZ), 0.8)
				if blockB then
					zombie.barricadeStuck = blockB
				else
					newPosition = Vector3.new(newX, position.Y, newZ)
				end
			else
				for _, angle in ipairs({ 0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5, 2.1, -2.1 }) do
					local candidateDirection = angle == 0 and direction or rotateFlat(direction, angle)
					local candidate = position + candidateDirection * step
					local building = buildingAt(candidate)
					local allowed = false
					if doorMode == "direct" then
						allowed = building == nil
					elseif doorMode == "enter" then
						if building == nil then
							allowed = true
						elseif building == targetBuilding then
							allowed = math.abs(candidate.X - targetBuilding.doorX) < 3.2
								and (not targetBuilding.door or targetBuilding.door.dead)
						end
					elseif doorMode == "exit" then
						allowed = building == doorRef
							or (building == nil and (not doorRef.door or doorRef.door.dead))
					end
					if allowed then
						local blockB = State.barricadeBlock(Vector3.new(candidate.X, probeY, candidate.Z), 0.8)
						if blockB then
							zombie.barricadeStuck = blockB
							allowed = false
						end
					end
					if allowed then
						newPosition = candidate
						moveDirection = candidateDirection
						break
					end
				end
			end

			if newPosition then
				local bob = math.sin(now * 7 + zombie.bobSeed) * 0.12
				local basePos = Vector3.new(newPosition.X, zombie.baseY + bob, newPosition.Z)
				local targetCF = CFrame.lookAt(basePos, basePos + moveDirection)
				-- v63: humanoid zombies hunch and lurch while walking (the dog
				-- keeps its own gallop pose in State.animateDog).
				if not zombie.dog and State.zombieShamble then
					local shamble = State.zombieShamble(zombie, zombie.walkBlend or 0)
					if shamble ~= CFrame.identity then
						targetCF = targetCF * shamble
						zombie.shambleLean = true
					end
				end
				zombie.model:PivotTo(targetCF)
				moved = true
			elseif zombie.shambleLean and State.zombieStandUpright then
				State.zombieStandUpright(zombie)
			end
		end
		-- v69: animation level-of-detail. Bosses and specials animate every
		-- frame; ordinary zombies update their limbs at 30 Hz beyond 28 studs,
		-- 15 Hz beyond 70 and 4 Hz beyond 130. Movement, targeting and attacks
		-- are unchanged - only the per-limb animation step is skipped, which is
		-- the biggest saving when the horde is large or far away.
		local animDelta = delta
		if not zombie.isBoss and not zombie.special then
			local nearSq = math.huge
			for _, rootPos in ipairs(playerRootPositions) do
				local dx = rootPos.X - position.X
				local dy = rootPos.Y - position.Y
				local dz = rootPos.Z - position.Z
				local d = dx * dx + dy * dy + dz * dz
				if d < nearSq then
					nearSq = d
				end
			end
			local interval = 0
			if nearSq > 16900 then
				interval = 0.25
			elseif nearSq > 4900 then
				interval = 1 / 15
			elseif nearSq > 784 then
				interval = 1 / 30
			end
			if interval > 0 then
				local acc = (zombie.animAccum or 0) + delta
				if acc < interval then
					zombie.animAccum = acc
					animDelta = nil
				else
					zombie.animAccum = 0
					animDelta = acc
				end
			elseif zombie.animAccum then
				animDelta = delta + zombie.animAccum
				zombie.animAccum = 0
			end
		end
		if animDelta then
			if zombie.dog and State.animateDog then
				State.animateDog(zombie, now, animDelta, moved)
			else
				animateZombie(zombie, now, animDelta, moved)
			end
		end
	end
end)
