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

	interiorPerBuilding = 10,
	interiorActivateRange = 120,
	interiorDespawnRange = 180,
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
	rocketRadius = 16,
	rocketDamage = 170,

	foodRespawn = 45,
}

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
	},
	{
		id = "shotgun",
		name = "SHOTGUN",
		damage = 16,
		cooldown = 0.75,
		pellets = 8,
		spread = 0.10,
		handleSize = Vector3.new(0.36, 0.36, 2.2),
		color = Color3.fromRGB(78, 60, 42),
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
	},
	{
		id = "rpg",
		name = "RPG",
		damage = 0,
		cooldown = 1.5,
		pellets = 1,
		spread = 0,
		rocket = true,
		handleSize = Vector3.new(0.75, 0.75, 3.2),
		color = Color3.fromRGB(78, 92, 52),
	},
}

local WEAPON_BY_ID = {}
for _, weapon in ipairs(WEAPONS) do
	WEAPON_BY_ID[weapon.id] = weapon
end

local WEAPON_RANKS = {
	pistol = 1,
	smg = 2,
	shotgun = 3,
	rifle = 4,
	minigun = 5,
	rpg = 6,
}

local BOSS_MILESTONES = {
	{ kills = 1000, variant = "boss1" },
	{ kills = 3000, variant = "boss2" },
	{ kills = 5000, variant = "boss3" },
}

local BOSS_INFO = {
	boss1 = { name = "THE ABOMINATION", hp = 2500, speed = 6, damage = 25, coins = 500, baseY = 5.7 },
	boss2 = { name = "SPRINT REAPER", hp = 1800, speed = 16, damage = 30, coins = 750, baseY = 6.1 },
	boss3 = { name = "MUTANT COLOSSUS", hp = 5000, speed = 20, damage = 50, coins = 1500, baseY = 6.1 },
}

local FOOD_DEFS = {
	burger = { name = "BURGER", heal = 30 },
	soda = { name = "SODA", heal = 15 },
	beans = { name = "CANNED FOOD", heal = 20 },
	medkit = { name = "MEDKIT", heal = 60 },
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
}

local SKIN_BY_ID = {}
for _, skin in ipairs(SKINS) do
	SKIN_BY_ID[skin.id] = skin
end

local PERM_SPEED_COST = 500
local PERM_HEALTH_COST = 500
local PERM_SLOT_COST = 1500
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

local ZOMBIE_TORSO = Color3.fromRGB(92, 112, 82)
local ZOMBIE_SKIN = Color3.fromRGB(118, 138, 92)
local ZOMBIE_LEG = Color3.fromRGB(64, 76, 58)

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
	maxSlots = {},
	phase = "day",
	dayNumber = 1,
	phaseEndsAt = 0,
	atmosphere = nil,
	totalKills = 0,
	nextBossMilestone = 1,
	nextEndlessBoss = 7000,
	baseSpawn = nil,
	lobbySpawn = nil,
	spinDisplay = nil,
	spinPadPosition = nil,
	skin = {},
	ownedSkins = {},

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

	team = {},
	teamCode = {},
	teamIncoming = {},
	teamOutgoing = {},
	teamTeleporting = {},
	saveDisabled = {},
}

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

	if team then
		if team.isLeader then
			ui.status.Text = string.format("LEADER\n%s", team.memberName or "?")
			ui.leave.Position = UDim2.fromScale(0, 0.74)
			ui.leave.Size = UDim2.new(1, 0, 0.14, 0)
		else
			ui.status.Text = string.format("MEMBER OF\n%s", team.leaderName or "?")
			ui.follow.Visible = true
			ui.leave.Position = UDim2.fromScale(0.61, 0.74)
			ui.leave.Size = UDim2.new(0.39, 0, 0.14, 0)
		end
		ui.status.TextColor3 = GREEN
		ui.nameBox.Visible = false
		ui.send.Visible = false
		ui.leave.Visible = true
	elseif incoming then
		ui.status.Text = string.format("%s\nWANTS TO TEAM", incoming.from.Name)
		ui.status.TextColor3 = GOLD
		ui.nameBox.Visible = false
		ui.send.Visible = false
		ui.accept.Visible = true
		ui.decline.Visible = true
		ui.leave.Visible = false
	elseif outgoing then
		ui.status.Text = string.format("WAITING FOR\n%s", outgoing.to.Name)
		ui.status.TextColor3 = Color3.fromRGB(170, 176, 190)
		ui.nameBox.Visible = false
		ui.send.Visible = false
		ui.leave.Visible = false
	else
		ui.status.Text = "SOLO\nTYPE A USERNAME"
		ui.status.TextColor3 = Color3.fromRGB(205, 210, 220)
		ui.nameBox.Visible = true
		ui.send.Visible = true
		ui.leave.Visible = false
	end
end

local function makeHUD(player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "ZombieWaveHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local wave = makeHUDLabel(
		gui, "Wave",
		UDim2.fromScale(0.5, 0.015), UDim2.new(0.7, 0, 0.06, 0),
		40, Enum.TextXAlignment.Center
	)
	wave.AnchorPoint = Vector2.new(0.5, 0)
	wave.BackgroundTransparency = 1
	wave.TextColor3 = Color3.fromRGB(255, 236, 200)

	local info = makeHUDLabel(
		gui, "Info",
		UDim2.fromScale(0.5, 0.082), UDim2.new(0.7, 0, 0.035, 0),
		19, Enum.TextXAlignment.Center
	)
	info.AnchorPoint = Vector2.new(0.5, 0)
	info.BackgroundTransparency = 1
	info.TextColor3 = Color3.fromRGB(214, 220, 230)

	local boss = makeHUDLabel(
		gui, "Boss",
		UDim2.fromScale(0.5, 0.12), UDim2.new(0.6, 0, 0.03, 0),
		15, Enum.TextXAlignment.Center
	)
	boss.AnchorPoint = Vector2.new(0.5, 0)
	boss.BackgroundTransparency = 1
	boss.TextColor3 = Color3.fromRGB(255, 156, 96)
	boss.Text = "KILLS 0"

	local wall = makeHUDLabel(
		gui, "Wall",
		UDim2.fromScale(0.015, 0.015), UDim2.new(0.32, 0, 0.05, 0),
		20, Enum.TextXAlignment.Left
	)
	wall.Text = "WALL 1000 / 1000"

	local hp = makeHUDLabel(
		gui, "HP",
		UDim2.fromScale(0.015, 0.075), UDim2.new(0.32, 0, 0.04, 0),
		17, Enum.TextXAlignment.Left
	)
	hp.BackgroundTransparency = 1
	hp.Text = "HP 100 / 100"

	local wire = makeHUDLabel(
		gui, "Wire",
		UDim2.fromScale(0.015, 0.122), UDim2.new(0.32, 0, 0.04, 0),
		16, Enum.TextXAlignment.Left
	)
	wire.BackgroundTransparency = 1
	wire.Text = "WIRE 0 / 5"

	local coins = makeHUDLabel(
		gui, "Coins",
		UDim2.fromScale(0.985, 0.015), UDim2.new(0.26, 0, 0.05, 0),
		22, Enum.TextXAlignment.Right
	)
	coins.AnchorPoint = Vector2.new(1, 0)
	coins.TextColor3 = GOLD

	local weaponLabel = makeHUDLabel(
		gui, "Weapon",
		UDim2.fromScale(0.985, 0.072), UDim2.new(0.26, 0, 0.04, 0),
		17, Enum.TextXAlignment.Right
	)
	weaponLabel.AnchorPoint = Vector2.new(1, 0)
	weaponLabel.BackgroundTransparency = 1
	weaponLabel.TextColor3 = Color3.fromRGB(214, 220, 230)
	weaponLabel.Text = "PISTOL"

	local skinLabel = makeHUDLabel(
		gui, "Skin",
		UDim2.fromScale(0.985, 0.112), UDim2.new(0.26, 0, 0.035, 0),
		15, Enum.TextXAlignment.Right
	)
	skinLabel.AnchorPoint = Vector2.new(1, 0)
	skinLabel.BackgroundTransparency = 1
	skinLabel.TextColor3 = GOLD
	skinLabel.Text = "SKIN: NONE"

	local stowedLabel = makeHUDLabel(
		gui, "Stowed",
		UDim2.fromScale(0.985, 0.147), UDim2.new(0.26, 0, 0.035, 0),
		15, Enum.TextXAlignment.Right
	)
	stowedLabel.AnchorPoint = Vector2.new(1, 0)
	stowedLabel.BackgroundTransparency = 1
	stowedLabel.TextColor3 = Color3.fromRGB(180, 186, 198)
	stowedLabel.Text = "STOWED: -"

	local message = makeHUDLabel(
		gui, "Message",
		UDim2.fromScale(0.5, 0.3), UDim2.new(0.9, 0, 0.085, 0),
		46, Enum.TextXAlignment.Center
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
		UDim2.fromScale(0.5, 0.985), UDim2.new(0.9, 0, 0.035, 0),
		15, Enum.TextXAlignment.Center
	)
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.BackgroundTransparency = 1
	hint.TextColor3 = Color3.fromRGB(170, 176, 190)
	hint.Text = "Q SWAP GUN  -  HOLD CLICK / TAP TO FIRE"

	local board = Instance.new("Frame")
	board.Name = "Leaderboards"
	board.Position = UDim2.fromScale(0.015, 0.2)
	board.Size = UDim2.fromScale(0.24, 0.38)
	board.BackgroundTransparency = 1
	board.Parent = gui

	local function makeBoardPanel(topScale, title, accent)
		local panel = Instance.new("Frame")
		panel.Position = UDim2.fromScale(0, topScale)
		panel.Size = UDim2.fromScale(1, 0.49)
		panel.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
		panel.BackgroundTransparency = 0.38
		panel.BorderSizePixel = 0
		panel.Parent = board

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = panel

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 8)
		padding.PaddingRight = UDim.new(0, 8)
		padding.PaddingTop = UDim.new(0, 4)
		padding.PaddingBottom = UDim.new(0, 4)
		padding.Parent = panel

		local header = Instance.new("TextLabel")
		header.Size = UDim2.new(1, 0, 0.18, 0)
		header.BackgroundTransparency = 1
		header.Font = Enum.Font.GothamBlack
		header.TextScaled = true
		header.TextXAlignment = Enum.TextXAlignment.Left
		header.TextColor3 = accent
		header.Text = title
		header.Parent = panel
		local headerLimit = Instance.new("UITextSizeConstraint")
		headerLimit.MaxTextSize = 15
		headerLimit.Parent = header

		local body = Instance.new("TextLabel")
		body.Size = UDim2.new(1, 0, 0.78, 0)
		body.Position = UDim2.fromScale(0, 0.2)
		body.BackgroundTransparency = 1
		body.Font = Enum.Font.Gotham
		body.TextScaled = true
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextColor3 = Color3.fromRGB(235, 238, 245)
		body.Text = "Waiting for players..."
		body.Parent = panel
		local bodyLimit = Instance.new("UITextSizeConstraint")
		bodyLimit.MaxTextSize = 13
		bodyLimit.Parent = body

		return body
	end

	local coinsBoard = makeBoardPanel(0, "MOST COINS", GOLD)
	local timeBoard = makeBoardPanel(0.51, "LONGEST SURVIVAL", GREEN)

	local teamPanel = Instance.new("Frame")
	teamPanel.Name = "TeamPanel"
	teamPanel.AnchorPoint = Vector2.new(1, 0)
	teamPanel.Position = UDim2.fromScale(0.985, 0.19)
	teamPanel.Size = UDim2.new(0.27, 0, 0.36, 0)
	teamPanel.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	teamPanel.BackgroundTransparency = 0.32
	teamPanel.BorderSizePixel = 0
	teamPanel.Active = true
	teamPanel.Parent = gui

	local teamCorner = Instance.new("UICorner")
	teamCorner.CornerRadius = UDim.new(0, 8)
	teamCorner.Parent = teamPanel

	local teamPadding = Instance.new("UIPadding")
	teamPadding.PaddingLeft = UDim.new(0, 8)
	teamPadding.PaddingRight = UDim.new(0, 8)
	teamPadding.PaddingTop = UDim.new(0, 6)
	teamPadding.PaddingBottom = UDim.new(0, 6)
	teamPadding.Parent = teamPanel

	local teamTitle = Instance.new("TextLabel")
	teamTitle.Name = "Title"
	teamTitle.Size = UDim2.new(1, 0, 0.1, 0)
	teamTitle.BackgroundTransparency = 1
	teamTitle.Font = Enum.Font.GothamBlack
	teamTitle.TextScaled = true
	teamTitle.TextXAlignment = Enum.TextXAlignment.Left
	teamTitle.TextColor3 = GOLD
	teamTitle.Text = "TEAM"
	teamTitle.Parent = teamPanel
	local teamTitleLimit = Instance.new("UITextSizeConstraint")
	teamTitleLimit.MaxTextSize = 16
	teamTitleLimit.Parent = teamTitle

	local teamStatus = Instance.new("TextLabel")
	teamStatus.Name = "Status"
	teamStatus.Position = UDim2.fromScale(0, 0.11)
	teamStatus.Size = UDim2.new(1, 0, 0.25, 0)
	teamStatus.BackgroundTransparency = 1
	teamStatus.Font = Enum.Font.GothamBold
	teamStatus.TextScaled = true
	teamStatus.TextWrapped = true
	teamStatus.TextXAlignment = Enum.TextXAlignment.Left
	teamStatus.TextYAlignment = Enum.TextYAlignment.Top
	teamStatus.TextColor3 = Color3.fromRGB(205, 210, 220)
	teamStatus.Text = "SOLO\nTYPE A USERNAME"
	teamStatus.Parent = teamPanel
	local teamStatusLimit = Instance.new("UITextSizeConstraint")
	teamStatusLimit.MaxTextSize = 13
	teamStatusLimit.Parent = teamStatus

	local teamNameBox = Instance.new("TextBox")
	teamNameBox.Name = "NameBox"
	teamNameBox.Position = UDim2.fromScale(0, 0.39)
	teamNameBox.Size = UDim2.new(0.62, 0, 0.14, 0)
	teamNameBox.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
	teamNameBox.BackgroundTransparency = 0.05
	teamNameBox.BorderSizePixel = 0
	teamNameBox.Font = Enum.Font.GothamBold
	teamNameBox.TextScaled = true
	teamNameBox.PlaceholderText = "USERNAME"
	teamNameBox.PlaceholderColor3 = Color3.fromRGB(140, 146, 160)
	teamNameBox.TextColor3 = WHITE
	teamNameBox.Text = ""
	teamNameBox.ClearTextOnFocus = false
	teamNameBox.Parent = teamPanel
	local teamNameLimit = Instance.new("UITextSizeConstraint")
	teamNameLimit.MaxTextSize = 13
	teamNameLimit.Parent = teamNameBox

	local function makeTeamButton(name, position, size, color, text)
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
		button.Parent = teamPanel
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = button
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 12
		limit.Parent = button
		return button
	end

	local teamSend = makeTeamButton(
		"Send", UDim2.fromScale(0.65, 0.39), UDim2.new(0.35, 0, 0.14, 0),
		Color3.fromRGB(90, 140, 220), "INVITE"
	)
	local teamAccept = makeTeamButton(
		"Accept", UDim2.fromScale(0, 0.56), UDim2.new(0.48, 0, 0.14, 0),
		Color3.fromRGB(70, 180, 100), "ACCEPT"
	)
	local teamDecline = makeTeamButton(
		"Decline", UDim2.fromScale(0.52, 0.56), UDim2.new(0.48, 0, 0.14, 0),
		Color3.fromRGB(200, 75, 70), "DECLINE"
	)
	local teamFollow = makeTeamButton(
		"Follow", UDim2.fromScale(0, 0.74), UDim2.new(0.58, 0, 0.14, 0),
		Color3.fromRGB(80, 170, 150), "JOIN LEADER"
	)
	local teamLeave = makeTeamButton(
		"Leave", UDim2.fromScale(0.61, 0.74), UDim2.new(0.39, 0, 0.14, 0),
		Color3.fromRGB(150, 80, 80), "LEAVE"
	)

	teamAccept.Visible = false
	teamDecline.Visible = false
	teamFollow.Visible = false
	teamLeave.Visible = false

	State.hud[player] = {
		gui = gui,
		wave = wave,
		info = info,
		boss = boss,
		wall = wall,
		hp = hp,
		wire = wire,
		coins = coins,
		weapon = weaponLabel,
		skin = skinLabel,
		stowed = stowedLabel,
		coinsBoard = coinsBoard,
		timeBoard = timeBoard,
		message = message,
		messageToken = 0,
		teamUi = {
			panel = teamPanel,
			status = teamStatus,
			nameBox = teamNameBox,
			send = teamSend,
			accept = teamAccept,
			decline = teamDecline,
			follow = teamFollow,
			leave = teamLeave,
		},
	}
	refreshTeamUi(player)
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
			hud.wave.Text = string.format(
				"%s %d  -  %d:%02d",
				State.phase == "night" and "NIGHT" or "DAY",
				State.dayNumber or 1,
				minutes,
				seconds
			)

			local nextMilestone = BOSS_MILESTONES[State.nextBossMilestone]
			local nextBossKills = nextMilestone and nextMilestone.kills or State.nextEndlessBoss
			hud.boss.Text = string.format(
				"KILLS %d  -  NEXT BOSS AT %d",
				State.totalKills,
				nextBossKills
			)
			if State.lobbySpawn and player.RespawnLocation == State.lobbySpawn then
				hud.info.Text = "IN THE LOBBY - SPIN OR RETURN"
			else
				local startedAt = State.survivalStart[player]
				local seconds = startedAt and math.max(0, os.clock() - startedAt) or 0
				local minutes = math.floor(seconds / 60)
				local secs = math.floor(seconds % 60)
				hud.info.Text = string.format("SURVIVED %d:%02d  -  ZOMBIES: %d", minutes, secs, alive)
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
			hud.weapon.Text = weapon.name

			local skin = SKIN_BY_ID[State.skin[player]]
			hud.skin.Text = "SKIN: " .. (skin and skin.name or "NONE")
			hud.skin.TextColor3 = skin and skin.color or Color3.fromRGB(170, 176, 190)

			local loadout = State.loadout[player] or {}
			local maxSlots = State.maxSlots[player] or 2
			local otherNames = {}
			for _, carriedId in ipairs(loadout) do
				if carriedId ~= State.weapon[player] then
					local weapon = WEAPON_BY_ID[carriedId]
					if weapon then
						table.insert(otherNames, weapon.name)
					end
				end
			end
			local stowedText = "-"
			if #otherNames > 0 then
				stowedText = otherNames[1]
				if #otherNames > 1 then
					stowedText = stowedText .. " +" .. (#otherNames - 1)
				end
			end
			hud.stowed.Text = string.format("GUNS %d/%d  -  %s", #loadout, maxSlots, stowedText)

			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				hud.hp.Text = string.format("HP %d / %d", math.max(0, math.ceil(humanoid.Health)), math.ceil(humanoid.MaxHealth))
				if humanoid.Health < humanoid.MaxHealth * 0.3 then
					hud.hp.TextColor3 = RED
				else
					hud.hp.TextColor3 = WHITE
				end
			else
				hud.hp.Text = "HP --"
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
		if startedAt then
			best = math.max(best, os.clock() - startedAt)
			State.bestSurvival[player] = best
		end

		local survivalStat = stats and stats:FindFirstChild("Best Survival")
		if survivalStat then
			survivalStat.Value = formatDuration(best)
		end

		table.insert(entries, {
			player = player,
			name = player.DisplayName,
			coins = coins,
			best = best,
		})
	end

	local coinSorted = {}
	local timeSorted = {}
	for _, entry in ipairs(entries) do
		table.insert(coinSorted, entry)
		table.insert(timeSorted, entry)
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

	local coinText = table.concat(coinLines, "\n")
	local timeText = table.concat(timeLines, "\n")
	for _, player in ipairs(Players:GetPlayers()) do
		local hud = State.hud[player]
		if hud and hud.coinsBoard then
			hud.coinsBoard.Text = coinText
			hud.timeBoard.Text = timeText
		end
	end
end

local function notify(player, text)
	showMessage(player, text, 1.8)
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
	boss1 = "AbominationBoss",
	boss2 = "SprintReaperBoss",
	boss3 = "MutantColossusBoss",
}

local function buildZombieModel(variant)
	variant = variant or "normal"
	local model = Instance.new("Model")
	model.Name = ZOMBIE_MODEL_NAMES[variant] or "Zombie"
	local parts = {}
	local colors = {}

	local function add(name, size, offset, color, material)
		local part = newPart({
			Name = name,
			Size = size,
			CFrame = CFrame.new(offset),
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = true,
			CastShadow = true,
		}, model)
		table.insert(parts, part)
		colors[part] = color
		return part
	end

	local torso
	if variant == "brute" then
		torso = add("Torso", Vector3.new(2.2, 2.0, 1.1), Vector3.new(0, 0, 0), Color3.fromRGB(104, 86, 120))
		add("Head", Vector3.new(1.25, 1.25, 1.25), Vector3.new(0, 1.62, 0), Color3.fromRGB(126, 110, 140))
		add("ArmL", Vector3.new(0.6, 1.6, 0.6), Vector3.new(-1.4, 0.35, 0), Color3.fromRGB(104, 86, 120))
		add("ArmR", Vector3.new(0.6, 1.6, 0.6), Vector3.new(1.4, 0.35, 0), Color3.fromRGB(104, 86, 120))
		add("ArmL2", Vector3.new(0.55, 1.3, 0.55), Vector3.new(-1.55, -0.55, 0.08), Color3.fromRGB(94, 76, 110))
		add("ArmR2", Vector3.new(0.55, 1.3, 0.55), Vector3.new(1.55, -0.55, 0.08), Color3.fromRGB(94, 76, 110))
		add("LegL", Vector3.new(0.85, 1.6, 0.85), Vector3.new(-0.6, -1.8, 0), Color3.fromRGB(70, 55, 80))
		add("LegR", Vector3.new(0.85, 1.6, 0.85), Vector3.new(0.6, -1.8, 0), Color3.fromRGB(70, 55, 80))

		local eyeColor = Color3.fromRGB(255, 60, 40)
		for _, x in ipairs({ -0.28, 0.28 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.2, 0.2, 0.14),
				CFrame = CFrame.new(x, 1.68, -0.62),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	elseif variant == "runner" then
		torso = add("Torso", Vector3.new(1.6, 1.6, 0.8), Vector3.new(0, 0, 0), Color3.fromRGB(92, 132, 88))
		add("Head", Vector3.new(1.0, 1.0, 1.0), Vector3.new(0, 1.3, 0), Color3.fromRGB(112, 150, 100))
		add("ArmL", Vector3.new(0.4, 1.5, 0.4), Vector3.new(-1.0, -0.1, 0), Color3.fromRGB(92, 132, 88))
		add("ArmR", Vector3.new(0.4, 1.5, 0.4), Vector3.new(1.0, -0.1, 0), Color3.fromRGB(92, 132, 88))
		add("LegL", Vector3.new(0.6, 1.7, 0.6), Vector3.new(-0.55, -1.75, -0.08), Color3.fromRGB(68, 98, 64))
		add("LegR", Vector3.new(0.6, 1.7, 0.6), Vector3.new(0.55, -1.75, -0.08), Color3.fromRGB(68, 98, 64))
		add("LegBack", Vector3.new(0.6, 1.7, 0.6), Vector3.new(0, -1.75, 0.42), Color3.fromRGB(68, 98, 64))

		local eye = newPart({
			Name = "Eye",
			Size = Vector3.new(0.55, 0.55, 0.18),
			CFrame = CFrame.new(0, 1.4, -0.55),
			Color = Color3.fromRGB(255, 220, 70),
			Material = Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
		}, model)
		table.insert(parts, eye)
		colors[eye] = Color3.fromRGB(255, 220, 70)
	elseif variant == "crawler" then
		torso = add("Torso", Vector3.new(1.5, 0.7, 2.0), Vector3.new(0, 0, 0), Color3.fromRGB(84, 108, 72))
		add("Head", Vector3.new(0.9, 0.9, 0.9), Vector3.new(0, 0.25, -1.15), Color3.fromRGB(104, 128, 84))
		add("ArmL", Vector3.new(0.4, 0.4, 1.3), Vector3.new(-0.85, 0.0, -0.75), Color3.fromRGB(84, 108, 72))
		add("ArmR", Vector3.new(0.4, 0.4, 1.3), Vector3.new(0.85, 0.0, -0.75), Color3.fromRGB(84, 108, 72))
		add("LegL", Vector3.new(0.55, 0.55, 1.0), Vector3.new(-0.5, -0.05, 0.9), Color3.fromRGB(64, 84, 56))
		add("LegR", Vector3.new(0.55, 0.55, 1.0), Vector3.new(0.5, -0.05, 0.9), Color3.fromRGB(64, 84, 56))

		local eyeColor = Color3.fromRGB(255, 40, 30)
		for _, x in ipairs({ -0.22, 0.22 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.14, 0.14, 0.12),
				CFrame = CFrame.new(x, 0.3, -1.62),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	elseif variant == "sprinter" then
		torso = add("Torso", Vector3.new(1.4, 1.7, 0.8), Vector3.new(0, 0, 0), Color3.fromRGB(78, 104, 70))
		add("Head", Vector3.new(1.0, 1.0, 1.0), Vector3.new(0, 1.35, 0), Color3.fromRGB(96, 124, 82))
		add("ArmL", Vector3.new(0.4, 1.6, 0.4), Vector3.new(-0.9, -0.1, 0), Color3.fromRGB(78, 104, 70))
		add("ArmR", Vector3.new(0.4, 1.6, 0.4), Vector3.new(0.9, -0.1, 0), Color3.fromRGB(78, 104, 70))
		add("LegL", Vector3.new(0.6, 1.7, 0.6), Vector3.new(-0.45, -1.75, 0), Color3.fromRGB(58, 78, 52))
		add("LegR", Vector3.new(0.6, 1.7, 0.6), Vector3.new(0.45, -1.75, 0), Color3.fromRGB(58, 78, 52))

		local eyeColor = Color3.fromRGB(255, 150, 60)
		for _, x in ipairs({ -0.23, 0.23 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.16, 0.16, 0.13),
				CFrame = CFrame.new(x, 1.42, -0.52),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	elseif variant == "spitter" then
		torso = add("Torso", Vector3.new(2.0, 1.8, 1.2), Vector3.new(0, 0, 0), Color3.fromRGB(88, 130, 76))
		add("Head", Vector3.new(1.1, 1.1, 1.1), Vector3.new(0, 1.5, 0), Color3.fromRGB(104, 150, 88))
		add("ArmL", Vector3.new(0.5, 1.6, 0.5), Vector3.new(-1.2, -0.1, 0), Color3.fromRGB(88, 130, 76))
		add("ArmR", Vector3.new(0.5, 1.6, 0.5), Vector3.new(1.2, -0.1, 0), Color3.fromRGB(88, 130, 76))
		add("LegL", Vector3.new(0.7, 1.7, 0.7), Vector3.new(-0.55, -1.75, 0), Color3.fromRGB(66, 98, 58))
		add("LegR", Vector3.new(0.7, 1.7, 0.7), Vector3.new(0.55, -1.75, 0), Color3.fromRGB(66, 98, 58))

		local mouthColor = Color3.fromRGB(90, 230, 90)
		local mouth = newPart({
			Name = "Mouth",
			Size = Vector3.new(0.7, 0.45, 0.2),
			CFrame = CFrame.new(0, 1.35, -0.6),
			Color = mouthColor,
			Material = Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
		}, model)
		table.insert(parts, mouth)
		colors[mouth] = mouthColor

		local sacColor = Color3.fromRGB(70, 190, 80)
		local sac = newPart({
			Name = "PoisonSac",
			Size = Vector3.new(1.0, 1.0, 1.0),
			CFrame = CFrame.new(0, 0.2, 0.85),
			Color = sacColor,
			Material = Enum.Material.Neon,
			Transparency = 0.25,
			CanCollide = false,
			CanQuery = false,
			Shape = Enum.PartType.Ball,
		}, model)
		table.insert(parts, sac)
		colors[sac] = sacColor

		local eyeColor = Color3.fromRGB(255, 220, 70)
		for _, x in ipairs({ -0.25, 0.25 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.16, 0.16, 0.13),
				CFrame = CFrame.new(x, 1.55, -0.58),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	elseif variant == "boss1" then
		torso = add("Torso", Vector3.new(4.6, 4.2, 2.4), Vector3.new(0, 0, 0), Color3.fromRGB(128, 42, 46))
		add("Head", Vector3.new(2.6, 2.6, 2.6), Vector3.new(0, 3.4, 0), Color3.fromRGB(152, 60, 62))
		add("ArmL", Vector3.new(1.5, 3.8, 1.5), Vector3.new(-3.05, 0.1, 0), Color3.fromRGB(110, 34, 38))
		add("ArmR", Vector3.new(1.5, 3.8, 1.5), Vector3.new(3.05, 0.1, 0), Color3.fromRGB(110, 34, 38))
		add("ArmL2", Vector3.new(1.3, 3.0, 1.3), Vector3.new(-3.35, -2.4, 0.1), Color3.fromRGB(96, 28, 32))
		add("ArmR2", Vector3.new(1.3, 3.0, 1.3), Vector3.new(3.35, -2.4, 0.1), Color3.fromRGB(96, 28, 32))
		add("LegL", Vector3.new(1.9, 3.6, 1.9), Vector3.new(-1.25, -3.9, 0), Color3.fromRGB(78, 22, 26))
		add("LegR", Vector3.new(1.9, 3.6, 1.9), Vector3.new(1.25, -3.9, 0), Color3.fromRGB(78, 22, 26))

		local eyeColor = Color3.fromRGB(255, 230, 60)
		for _, x in ipairs({ -0.62, 0.62 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.5, 0.28, 0.2),
				CFrame = CFrame.new(x, 3.5, -1.32),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	elseif variant == "boss2" then
		torso = add("Torso", Vector3.new(3.0, 3.6, 1.6), Vector3.new(0, 0, 0), Color3.fromRGB(58, 118, 62))
		add("Head", Vector3.new(2.0, 2.0, 2.0), Vector3.new(0, 2.9, 0), Color3.fromRGB(76, 146, 78))
		add("ArmL", Vector3.new(0.95, 3.6, 0.95), Vector3.new(-2.0, 0, 0), Color3.fromRGB(50, 104, 54))
		add("ArmR", Vector3.new(0.95, 3.6, 0.95), Vector3.new(2.0, 0, 0), Color3.fromRGB(50, 104, 54))
		add("LegL", Vector3.new(1.25, 4.2, 1.25), Vector3.new(-0.95, -4.0, -0.1), Color3.fromRGB(38, 86, 42))
		add("LegR", Vector3.new(1.25, 4.2, 1.25), Vector3.new(0.95, -4.0, -0.1), Color3.fromRGB(38, 86, 42))

		local eyeColor = Color3.fromRGB(180, 255, 90)
		for _, x in ipairs({ -0.45, 0.45 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.5, 0.3, 0.2),
				CFrame = CFrame.new(x, 3.0, -1.02),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	elseif variant == "boss3" then
		torso = add("Torso", Vector3.new(5.0, 4.6, 2.6), Vector3.new(0, 0, 0), Color3.fromRGB(96, 52, 128))
		add("Head", Vector3.new(3.0, 3.0, 3.0), Vector3.new(0, 3.8, 0), Color3.fromRGB(120, 68, 154))
		-- 3 arms
		add("ArmL", Vector3.new(1.5, 4.2, 1.5), Vector3.new(-3.3, 0.2, 0), Color3.fromRGB(82, 42, 112))
		add("ArmR", Vector3.new(1.5, 4.2, 1.5), Vector3.new(3.3, 0.2, 0), Color3.fromRGB(82, 42, 112))
		add("ArmMid", Vector3.new(1.4, 3.8, 1.4), Vector3.new(0, 1.4, -1.9), Color3.fromRGB(88, 46, 118))
		-- 4 legs
		add("LegFL", Vector3.new(1.5, 4.2, 1.5), Vector3.new(-1.35, -4.0, -1.05), Color3.fromRGB(62, 30, 88))
		add("LegFR", Vector3.new(1.5, 4.2, 1.5), Vector3.new(1.35, -4.0, -1.05), Color3.fromRGB(62, 30, 88))
		add("LegBL", Vector3.new(1.5, 4.2, 1.5), Vector3.new(-1.35, -4.0, 1.05), Color3.fromRGB(62, 30, 88))
		add("LegBR", Vector3.new(1.5, 4.2, 1.5), Vector3.new(1.35, -4.0, 1.05), Color3.fromRGB(62, 30, 88))

		local eyeColor = Color3.fromRGB(255, 70, 190)
		for _, x in ipairs({ -0.85, 0, 0.85 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.55, 0.35, 0.2),
				CFrame = CFrame.new(x, 3.95, -1.52),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	else
		torso = add("Torso", Vector3.new(1.8, 1.8, 0.9), Vector3.new(0, 0, 0), ZOMBIE_TORSO)
		add("Head", Vector3.new(1.15, 1.15, 1.15), Vector3.new(0, 1.5, 0), ZOMBIE_SKIN)
		add("ArmL", Vector3.new(0.5, 1.7, 0.5), Vector3.new(-1.15, -0.15, 0), ZOMBIE_TORSO)
		add("ArmR", Vector3.new(0.5, 1.7, 0.5), Vector3.new(1.15, -0.15, 0), ZOMBIE_TORSO)
		add("LegL", Vector3.new(0.7, 1.7, 0.7), Vector3.new(-0.5, -1.75, 0), ZOMBIE_LEG)
		add("LegR", Vector3.new(0.7, 1.7, 0.7), Vector3.new(0.5, -1.75, 0), ZOMBIE_LEG)

		local eyeColor = Color3.fromRGB(255, 40, 30)
		for _, x in ipairs({ -0.26, 0.26 }) do
			local eye = newPart({
				Name = "Eye",
				Size = Vector3.new(0.18, 0.18, 0.14),
				CFrame = CFrame.new(x, 1.58, -0.6),
				Color = eyeColor,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CanQuery = false,
			}, model)
			table.insert(parts, eye)
			colors[eye] = eyeColor
		end
	end

	model.PrimaryPart = torso
	return model, torso, parts, colors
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
	billboard.Size = UDim2.fromOffset(120, 40)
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
	limit.MaxTextSize = 22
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
	gui.Size = UDim2.fromOffset(300, 58)
	gui.StudsOffset = Vector3.new(0, 6.2, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 700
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
	limit.MaxTextSize = 22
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

local function killZombie(zombie, player)
	if zombie.dead then
		return
	end
	zombie.dead = true
	State.totalKills += 1
	local position = zombie.model:GetPivot().Position
	State.zombieByModel[zombie.model] = nil
	popEffect(position)
	zombie.model:Destroy()

	if player and player.Parent then
		local stats = getStats(player)
		if stats then
			local reward = zombie.coinValue or CONFIG.coinsPerKill
			stats.Coins.Value += reward
			stats.Kills.Value += 1
			coinPopup(position, reward)
		end
	end

	if zombie.isBoss then
		announce(zombie.bossName .. " HAS FALLEN!")
		return
	end

	if zombie.variant ~= "crawler" and math.random() < CONFIG.crawlerChance then
		spawnZombieAt(position, zombie.kind, zombie.building, "crawler")
	end

	table.insert(State.pendingRespawns, {
		at = os.clock() + CONFIG.respawnDelay,
		kind = zombie.kind,
		building = zombie.building,
	})
end

local function damageZombie(zombie, amount, player)
	if zombie.dead then
		return
	end
	zombie.hp -= amount
	flashZombie(zombie)
	if zombie.bossBar then
		updateBossBar(zombie)
	end
	if zombie.hp <= 0 then
		killZombie(zombie, player)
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
	if not bossInfo and countAliveZombies() >= CONFIG.hordeSafetyLimit then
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
	else
		maxHP = (interior and CONFIG.interiorHP or CONFIG.ambientHP)
			+ math.random(0, interior and CONFIG.interiorHPBonus or CONFIG.ambientHPBonus)
		speed = interior and CONFIG.interiorSpeed or CONFIG.ambientSpeed
		damage = interior and CONFIG.interiorDamage or CONFIG.ambientDamage
		coinValue = CONFIG.coinsPerKill
	end

	local model, torso, parts, colors = buildZombieModel(variant)
	local baseY
	if bossInfo then
		baseY = bossInfo.baseY
	elseif variant == "crawler" then
		baseY = interior and 0.7 or 0.4
	else
		baseY = interior and 2.9 or 2.6
	end
	model.Parent = workspace
	model:PivotTo(CFrame.new(position.X, baseY, position.Z))

	local zombie = {
		model = model,
		torso = torso,
		parts = parts,
		colors = colors,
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
		structureDamage = bossInfo and 40 or nil,
		sprintSpeed = variant == "sprinter" and CONFIG.sprinterBurstSpeed or nil,
		nextSprint = 0,
		sprintUntil = 0,
		lastSpit = 0,
		lastAttack = 0,
		wireTick = 0,
		wanderTarget = nil,
		wanderAt = 0,
		bobSeed = math.random() * 100,
		dead = false,
	}
	table.insert(State.zombies, zombie)
	State.zombieByModel[model] = zombie
	if bossInfo then
		attachBossBar(zombie)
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

local function randomCommonVariant()
	local roll = math.random()
	if roll < 0.15 then
		return "sprinter"
	elseif roll < 0.30 then
		return "spitter"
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
		variant = randomCommonVariant()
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
	if math.abs(position.X) > 460 or math.abs(position.Z) > 460 then
		return false
	end
	if insideBuilding(position) then
		return false
	end
	if position.X > -78 and position.X < 78 and position.Z > -118 and position.Z < -16 then
		return false
	end
	if position.X > -368 and position.X < -262 and position.Z > 18 and position.Z < 104 then
		return false
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - position).Magnitude < 45 then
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
		local point = Vector3.new(math.random(-450, 450), 0, math.random(-450, 450))
		if isOutdoorClear(point) then
			return point
		end
	end
	local base = State.spawnPoints[math.random(#State.spawnPoints)]
	return Vector3.new(base.X + math.random(-10, 10), 0, base.Z + math.random(-10, 10))
end

local function spawnAmbientZombie()
	local point = randomOutdoorPoint()
	local variant = "normal"
	if State.hospitalCenter then
		local flat = Vector3.new(point.X - State.hospitalCenter.X, 0, point.Z - State.hospitalCenter.Z)
		if flat.Magnitude < 110 and math.random() < 0.6 then
			variant = math.random() < 0.45 and "brute" or "runner"
		else
			variant = randomCommonVariant()
		end
	else
		variant = randomCommonVariant()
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
		announce(info.name .. " HAS ARRIVED AT THE FORT GATE")
	end
	return boss
end

local function createPoisonPool(position)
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

local function fireTracer(from, to, color)
	local distance = (to - from).Magnitude
	if distance < 0.2 then
		return
	end
	local tracer = newPart({
		Name = "Tracer",
		Size = Vector3.new(0.12, 0.12, distance),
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

local function equipWeapon(player, weaponId)
	local weapon = WEAPON_BY_ID[weaponId] or WEAPON_BY_ID.pistol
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
		Material = Enum.Material.Metal,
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
	local color = skin and skin.color or weapon.color
	local material = skin and skin.material or Enum.Material.Metal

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

	local model = Instance.new("Model")
	model.Name = "DroppedGun"

	local body = newPart({
		Name = "DroppedGunBody",
		Size = Vector3.new(2.4, 0.35, 0.35),
		CFrame = CFrame.new(origin.X, groundY + 1, origin.Z),
		Color = color,
		Material = material,
		CanCollide = false,
		CanQuery = true,
		CastShadow = true,
	}, model)

	newPart({
		Name = "DroppedGunGrip",
		Size = Vector3.new(0.35, 0.85, 0.35),
		CFrame = body.CFrame * CFrame.new(0.9, -0.55, 0),
		Color = color,
		Material = material,
		CanCollide = false,
		CanQuery = false,
	}, model)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(180, 54)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	billboard.Parent = body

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
	titleLimit.MaxTextSize = 18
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
	subLimit.MaxTextSize = 12
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 12
	click.Parent = body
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

acquireWeapon = function(player, weaponId)
	local weapon = WEAPON_BY_ID[weaponId]
	if not weapon then
		return
	end

	State.loadout[player] = State.loadout[player] or { "pistol" }
	local loadout = State.loadout[player]

	if loadoutHas(loadout, weaponId) then
		State.weapon[player] = weaponId
		equipWeapon(player, weaponId)
		notify(player, weapon.name .. " EQUIPPED")
		return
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
			dropWeaponPickup(weaponId, player)
			local best = bestCarried(loadout)
			State.weapon[player] = best
			equipWeapon(player, best)
			notify(player, "DROPPED " .. weapon.name .. " - IT'S WORSE THAN YOUR GUNS")
			return
		end

		local droppedId = loadout[worstIndex]
		table.remove(loadout, worstIndex)
		dropWeaponPickup(droppedId, player)
		notify(player, "DROPPED " .. WEAPON_BY_ID[droppedId].name)
	end

	table.insert(loadout, weaponId)
	local best = bestCarried(loadout)
	State.weapon[player] = best
	equipWeapon(player, best)
	notify(player, "NOW CARRYING " .. WEAPON_BY_ID[best].name)
end

local function explode(player, position, damageMultiplier)
	local radius = CONFIG.rocketRadius
	for _, zombie in ipairs(State.zombies) do
		if not zombie.dead then
			local zombiePosition = zombie.model:GetPivot().Position
			local distance = (zombiePosition - position).Magnitude
			if distance <= radius then
				local falloff = 1 - 0.45 * (distance / radius)
				damageZombie(zombie, CONFIG.rocketDamage * damageMultiplier * falloff, player)
			end
		end
	end

	local blast = newPart({
		Name = "RocketBlast",
		Size = Vector3.new(2, 2, 2),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(255, 170, 60),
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
	flash.Color = Color3.fromRGB(255, 160, 70)
	flash.Parent = blast

	TweenService:Create(blast, TweenInfo.new(0.45, Enum.EasingStyle.Quad), {
		Size = Vector3.new(26, 26, 26),
		Transparency = 1,
	}):Play()
	task.delay(0.5, function()
		blast:Destroy()
	end)
end

local function launchRocket(player, origin, direction, damageMultiplier)
	local rocket = newPart({
		Name = "Rocket",
		Size = Vector3.new(0.5, 0.5, 1.8),
		CFrame = safeLookAt(origin, origin + direction),
		Color = Color3.fromRGB(255, 150, 50),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	local light = Instance.new("PointLight")
	light.Brightness = 2
	light.Range = 14
	light.Color = Color3.fromRGB(255, 160, 70)
	light.Parent = rocket

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local character = player.Character
	params.FilterDescendantsInstances = character and { character } or {}

	task.spawn(function()
		local travelled = 0
		while rocket.Parent and travelled < CONFIG.rocketRange do
			local step = direction * (CONFIG.rocketSpeed * 0.04)
			local result = workspace:Raycast(rocket.Position, step, params)
			if result then
				explode(player, result.Position, damageMultiplier)
				rocket:Destroy()
				return
			end

			local newPosition = rocket.Position + step
			rocket.CFrame = safeLookAt(newPosition, newPosition + direction)
			travelled += step.Magnitude
			task.wait(0.04)
		end

		if rocket.Parent then
			explode(player, rocket.Position, damageMultiplier)
			rocket:Destroy()
		end
	end)
end

local function shoot(player, aimPoint)
	if typeof(aimPoint) ~= "Vector3" then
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

	local weapon = WEAPON_BY_ID[State.weapon[player] or "pistol"] or WEAPON_BY_ID.pistol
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

	State.shotCooldown[player] = now
	local baseDirection = offset.Unit
	local damageMultiplier = 1 + CONFIG.damagePerLevel * (State.damageLevel[player] or 0)

	if weapon.rocket then
		launchRocket(player, head.Position + baseDirection * 2.5, baseDirection, damageMultiplier)
		return
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }

	for pellet = 1, weapon.pellets do
		local direction = spreadDirection(baseDirection, weapon.spread)
		local result = workspace:Raycast(head.Position, direction * CONFIG.gunRange, params)
		local hitPosition = result and result.Position or (head.Position + direction * CONFIG.gunRange)

		if result then
			local model = result.Instance:FindFirstAncestorOfClass("Model")
			local zombie = model and State.zombieByModel[model]
			if zombie and not zombie.dead then
				damageZombie(zombie, weapon.damage * damageMultiplier, player)
			end
		end

		if pellet <= 3 then
			fireTracer(head.Position + direction * 2, hitPosition)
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

local function makeSign(text, position, width)
	local board = newPart({
		Name = "Sign",
		Size = Vector3.new(width or 10, 3, 0.5),
		CFrame = CFrame.new(position),
		Color = Color3.fromRGB(44, 34, 26),
		Material = Enum.Material.WoodPlanks,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(300, 70)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 320
	billboard.Parent = board

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 226, 160)
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = billboard
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 34
	limit.Parent = label
end

local function makeTable(cx, cz, width, depth, topY)
	newPart({
		Name = "TableTop",
		Size = Vector3.new(width, 0.25, depth),
		CFrame = CFrame.new(cx, topY, cz),
		Color = Color3.fromRGB(92, 64, 42),
		Material = Enum.Material.Wood,
		CanCollide = true,
	}, workspace)
	for _, corner in ipairs({
		Vector2.new(-1, -1), Vector2.new(1, -1), Vector2.new(-1, 1), Vector2.new(1, 1),
	}) do
		newPart({
			Name = "TableLeg",
			Size = Vector3.new(0.25, topY, 0.25),
			CFrame = CFrame.new(cx + corner.X * (width * 0.5 - 0.4), topY * 0.5, cz + corner.Y * (depth * 0.5 - 0.4)),
			Color = Color3.fromRGB(74, 52, 36),
			Material = Enum.Material.Wood,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
end

local function buildBuilding(cx, cz, width, depth, height, wallColor, roofColor, opts)
	opts = opts or {}
	local thickness = 0.6
	local doorWidth = 5
	local doorHeight = 4.2
	local halfW = width * 0.5
	local halfD = depth * 0.5
	local zFront = cz - halfD

	local function wall(size, position)
		newPart({
			Name = "BuildingWall",
			Size = size,
			CFrame = CFrame.new(position),
			Color = wallColor,
			Material = Enum.Material.WoodPlanks,
			CanCollide = true,
		}, workspace)
	end

	newPart({
		Name = "BuildingFloor",
		Size = Vector3.new(width, 0.3, depth),
		CFrame = CFrame.new(cx, 0.15, cz),
		Color = Color3.fromRGB(72, 56, 40),
		Material = Enum.Material.WoodPlanks,
		CanCollide = true,
	}, workspace)

	wall(Vector3.new(thickness, height, depth), Vector3.new(cx - halfW, height * 0.5, cz))
	wall(Vector3.new(thickness, height, depth), Vector3.new(cx + halfW, height * 0.5, cz))

	local segment = (width - doorWidth) * 0.5
	local doorZ
	local porchZ
	if opts.doorNorth then
		wall(Vector3.new(width, height, thickness), Vector3.new(cx, height * 0.5, zFront))
		doorZ = cz + halfD
		porchZ = doorZ + 2
	else
		wall(Vector3.new(width, height, thickness), Vector3.new(cx, height * 0.5, cz + halfD))
		doorZ = zFront
		porchZ = zFront - 2
	end

	wall(Vector3.new(segment, height, thickness), Vector3.new(cx - doorWidth * 0.5 - segment * 0.5, height * 0.5, doorZ))
	wall(Vector3.new(segment, height, thickness), Vector3.new(cx + doorWidth * 0.5 + segment * 0.5, height * 0.5, doorZ))
	wall(Vector3.new(doorWidth, height - doorHeight, thickness), Vector3.new(cx, doorHeight + (height - doorHeight) * 0.5, doorZ))

	if not opts.noRoof then
		newPart({
			Name = "Roof",
			Size = Vector3.new(width + 1.4, 0.6, depth + 1.4),
			CFrame = CFrame.new(cx, height + 0.3, cz),
			Color = roofColor,
			Material = Enum.Material.Slate,
			CanCollide = true,
		}, workspace)
	end

	for _, side in ipairs({ -1, 1 }) do
		for _, zOffset in ipairs({ -depth * 0.25, depth * 0.25 }) do
			newPart({
				Name = "Window",
				Size = Vector3.new(0.16, 2.6, 3.4),
				CFrame = CFrame.new(cx + side * (halfW + 0.3), 3.4, cz + zOffset),
				Color = Color3.fromRGB(60, 80, 100),
				Material = Enum.Material.Glass,
				Transparency = 0.35,
				CanCollide = false,
				CanQuery = false,
			}, workspace)
		end
	end

	newPart({
		Name = "Porch",
		Size = Vector3.new(width, 0.25, 4),
		CFrame = CFrame.new(cx, 0.12, porchZ),
		Color = Color3.fromRGB(86, 66, 46),
		Material = Enum.Material.WoodPlanks,
		CanCollide = true,
	}, workspace)

	table.insert(State.buildings, {
		cx = cx,
		cz = cz,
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
	})
end

local function makeStreetlight(x, z)
	newPart({
		Name = "StreetlightPost",
		Size = Vector3.new(0.5, 8, 0.5),
		CFrame = CFrame.new(x, 4, z),
		Color = Color3.fromRGB(46, 50, 58),
		Material = Enum.Material.Metal,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	makeLamp(Vector3.new(x, 8.2, z), 1.8, 36)
end

local function makeCar(x, z, angle, color)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(angle), 0)
	newPart({
		Name = "CarBody",
		Size = Vector3.new(7, 1.6, 3),
		CFrame = base * CFrame.new(0, 1.2, 0),
		Color = color,
		Material = Enum.Material.CorrodedMetal,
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
			Color = Color3.fromRGB(24, 24, 26),
			Material = Enum.Material.Rubber,
			CanCollide = false,
		}, workspace)
	end
end

local function makeTree(x, z)
	local height = math.random(10, 18)
	newPart({
		Name = "DeadTree",
		Size = Vector3.new(1.2, height, 1.2),
		CFrame = CFrame.new(x, height * 0.5, z)
			* CFrame.Angles(math.rad(math.random(-6, 6)), math.random() * math.pi, math.rad(math.random(-6, 6))),
		Color = Color3.fromRGB(48, 38, 30),
		Material = Enum.Material.Wood,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "Branch",
		Size = Vector3.new(0.5, 5, 0.5),
		CFrame = CFrame.new(x + 1.2, height - 2.6, z)
			* CFrame.Angles(0, 0, math.rad(math.random(20, 40))),
		Color = Color3.fromRGB(48, 38, 30),
		Material = Enum.Material.Wood,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
end

local function makeBush(x, z)
	newPart({
		Name = "Bush",
		Size = Vector3.new(math.random(3, 5), math.random(1.5, 3), math.random(3, 5)),
		CFrame = CFrame.new(x, 0.8, z),
		Color = Color3.fromRGB(34, 62, 38),
		Material = Enum.Material.Grass,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
end

local function makeRock(x, z)
	newPart({
		Name = "Rock",
		Size = Vector3.new(math.random(3, 6), math.random(2, 4), math.random(3, 6)),
		CFrame = CFrame.new(x, 0.8, z),
		Color = Color3.fromRGB(78, 80, 82),
		Material = Enum.Material.Slate,
		CanCollide = true,
	}, workspace)
end

local function makeFood(position, kind)
	local def = FOOD_DEFS[kind]
	local model = Instance.new("Model")
	model.Name = "Food"

	local parts = {}
	local function add(props)
		local part = newPart(props, model)
		table.insert(parts, part)
		return part
	end

	if kind == "burger" then
		add({
			Name = "BunBottom", Size = Vector3.new(0.35, 1.25, 1.25),
			CFrame = CFrame.new(position + Vector3.new(0, -0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(196, 150, 92), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
		add({
			Name = "Patty", Size = Vector3.new(0.25, 1.35, 1.35),
			CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(92, 60, 40), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
		add({
			Name = "BunTop", Size = Vector3.new(0.5, 1.15, 1.15),
			CFrame = CFrame.new(position + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(208, 164, 102), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
	elseif kind == "soda" then
		add({
			Name = "Can", Size = Vector3.new(1.05, 0.7, 0.7),
			CFrame = CFrame.new(position + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(190, 50, 55), Material = Enum.Material.Metal,
			CanCollide = false,
		})
		add({
			Name = "CanTop", Size = Vector3.new(0.08, 0.72, 0.72),
			CFrame = CFrame.new(position + Vector3.new(0, 0.95, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(200, 205, 210), Material = Enum.Material.Metal,
			CanCollide = false,
		})
	elseif kind == "beans" then
		add({
			Name = "Can", Size = Vector3.new(0.95, 0.85, 0.85),
			CFrame = CFrame.new(position + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(150, 155, 160), Material = Enum.Material.Metal,
			CanCollide = false,
		})
		add({
			Name = "Label", Size = Vector3.new(0.45, 0.87, 0.87),
			CFrame = CFrame.new(position + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(90, 160, 90), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
	else
		add({
			Name = "MedkitBox", Size = Vector3.new(1.8, 0.9, 1.3),
			CFrame = CFrame.new(position + Vector3.new(0, 0.45, 0)),
			Color = Color3.fromRGB(235, 235, 235), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
		add({
			Name = "CrossA", Size = Vector3.new(1.1, 0.1, 0.3),
			CFrame = CFrame.new(position + Vector3.new(0, 0.95, 0)),
			Color = Color3.fromRGB(210, 50, 50), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
		add({
			Name = "CrossB", Size = Vector3.new(0.3, 0.1, 1.1),
			CFrame = CFrame.new(position + Vector3.new(0, 0.95, 0)),
			Color = Color3.fromRGB(210, 50, 50), Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
	end

	model.PrimaryPart = parts[1]
	model.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(170, 50)
	billboard.StudsOffset = Vector3.new(0, 1.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 35
	billboard.Parent = parts[1]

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
	titleLimit.MaxTextSize = 18
	titleLimit.Parent = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.4, 0)
	sub.Position = UDim2.fromScale(0, 0.58)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(255, 215, 120)
	sub.Text = "+" .. def.heal .. " HP  -  CLICK TO EAT"
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 13
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 10
	click.Parent = parts[1]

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
		if humanoid.Health >= humanoid.MaxHealth then
			notify(player, "YOU'RE AT FULL HEALTH")
			return
		end

		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + def.heal)
		notify(player, def.name .. " EATEN  +" .. def.heal .. " HP")
		floatingText(position, "+" .. def.heal .. " HP", GREEN)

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
					part.Transparency = 0
				end
				billboard.Enabled = true
				click.MaxActivationDistance = 10
			end
		end)
	end)
end

local function makeFlashlightPickup(position)
	local body = newPart({
		Name = "Flashlight",
		Size = Vector3.new(2.2, 0.8, 0.8),
		CFrame = CFrame.new(position + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, math.rad(90), 0),
		Color = Color3.fromRGB(230, 190, 60),
		Material = Enum.Material.Metal,
		CanCollide = false,
	}, workspace)
	newPart({
		Name = "Lens",
		Size = Vector3.new(0.25, 0.8, 0.8),
		CFrame = CFrame.new(position + Vector3.new(0, 0.5, -1.2)) * CFrame.Angles(0, math.rad(90), 0),
		Color = Color3.fromRGB(255, 250, 220),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(190, 54)
	billboard.StudsOffset = Vector3.new(0, 1.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	billboard.Parent = body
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
	limit.MaxTextSize = 17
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
	local top
	for index = 0, 2 do
		local part = newPart({
			Name = "Cash",
			Size = Vector3.new(2.2, 0.35, 1.2),
			CFrame = CFrame.new(position + Vector3.new(0, 0.4 + index * 0.38, 0))
				* CFrame.Angles(0, math.rad(index * 9 - 9), 0),
			Color = Color3.fromRGB(78, 140, 80),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		}, workspace)
		top = part
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(170, 50)
	billboard.StudsOffset = Vector3.new(0, 1.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 40
	billboard.Parent = top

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
	limit.MaxTextSize = 18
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
	subLimit.MaxTextSize = 12
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 10
	click.Parent = top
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
		notify(player, "FOUND " .. amount .. " COINS")
	end)
end

local function makeGunRack(weaponId, position)
	local weapon = WEAPON_BY_ID[weaponId]
	local stand = newPart({
		Name = "GunRack",
		Size = Vector3.new(4, 2, 2),
		CFrame = CFrame.new(position + Vector3.new(0, 1, 0)),
		Color = Color3.fromRGB(64, 48, 36),
		Material = Enum.Material.Wood,
		CanCollide = true,
	}, workspace)

	newPart({
		Name = "DisplayGun",
		Size = Vector3.new(2.4, 0.3, 0.3),
		CFrame = CFrame.new(position + Vector3.new(0, 2.6, 0)),
		Color = weapon.color,
		Material = Enum.Material.Metal,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "DisplayGrip",
		Size = Vector3.new(0.35, 0.9, 0.35),
		CFrame = CFrame.new(position + Vector3.new(0.9, 2.05, 0)),
		Color = weapon.color,
		Material = Enum.Material.Metal,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(190, 56)
	billboard.StudsOffset = Vector3.new(0, 3.6, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 50
	billboard.Parent = stand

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
	titleLimit.MaxTextSize = 20
	titleLimit.Parent = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.35, 0)
	sub.Position = UDim2.fromScale(0, 0.6)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(255, 215, 120)
	sub.Text = "FREE - CLICK TO TAKE"
	sub.Parent = billboard
	local subLimit = Instance.new("UITextSizeConstraint")
	subLimit.MaxTextSize = 13
	subLimit.Parent = sub

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 12
	click.Parent = stand
	click.MouseClick:Connect(function(player)
		acquireWeapon(player, weaponId)
	end)
end

local function makeTombstone(x, z, angle)
	newPart({
		Name = "Tombstone",
		Size = Vector3.new(2, 2.8, 0.4),
		CFrame = CFrame.new(x, 1.4, z) * CFrame.Angles(0, math.rad(angle), math.rad(-3)),
		Color = Color3.fromRGB(110, 112, 118),
		Material = Enum.Material.Slate,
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
			Color = Color3.fromRGB(70, 70, 66),
			Material = Enum.Material.Metal,
			CanCollide = false,
		}, workspace)
	end
	newPart({
		Name = "TentRoof",
		Size = Vector3.new(12, 0.3, 10),
		CFrame = CFrame.new(x, 5.1, z) * CFrame.Angles(math.rad(-4), 0, 0),
		Color = Color3.fromRGB(86, 94, 72),
		Material = Enum.Material.Fabric,
		CanCollide = true,
	}, workspace)
	makeLamp(Vector3.new(x, 4.4, z), 1.2, 22)
end

----------------------------------------------------------------
-- BUILDING STYLES + FURNISHING
----------------------------------------------------------------
local FOOD_LIFT = { burger = 0.475, soda = 0.125, beans = 0.075, medkit = 0 }

local function makeFoodOnTop(kind, x, z, topY)
	local lift = FOOD_LIFT[kind] or 0.25
	makeFood(Vector3.new(x, topY + lift, z), kind)
end

local function makeFoodOnTable(kind, x, z, tableTopY)
	makeFoodOnTop(kind, x, z, tableTopY + 0.125)
end

local function addGableRoof(cx, cz, width, depth, height, roofColor)
	local slope = math.rad(24)
	local panelDepth = (depth * 0.5) / math.cos(slope) + 1.5
	for _, side in ipairs({ -1, 1 }) do
		newPart({
			Name = "GableRoof",
			Size = Vector3.new(width + 2, 0.5, panelDepth),
			CFrame = CFrame.new(cx, height + 1.2, cz + side * depth * 0.25)
				* CFrame.Angles(side * slope, 0, 0),
			Color = roofColor,
			Material = Enum.Material.Slate,
			CanCollide = true,
		}, workspace)
	end
end

local function addAwning(cx, cz, depth, height, color)
	newPart({
		Name = "Awning",
		Size = Vector3.new(12, 0.3, 5),
		CFrame = CFrame.new(cx, height - 1.2, cz - depth * 0.5 - 2.2)
			* CFrame.Angles(math.rad(-16), 0, 0),
		Color = color,
		Material = Enum.Material.Fabric,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
end

local function addPorchColumns(cx, cz, width, depth)
	for _, side in ipairs({ -1, 1 }) do
		newPart({
			Name = "PorchColumn",
			Size = Vector3.new(0.6, 5.5, 0.6),
			CFrame = CFrame.new(cx + side * width * 0.3, 2.75, cz - depth * 0.5 - 2),
			Color = Color3.fromRGB(200, 190, 170),
			Material = Enum.Material.Concrete,
			CanCollide = true,
		}, workspace)
	end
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
				Color = Color3.fromRGB(24, 24, 26),
				Material = Enum.Material.Rubber,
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
			Material = Enum.Material.Slate,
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
			Material = Enum.Material.Slate,
			CanCollide = true,
		}, workspace)
	end
end

local function furnishHouse(cx, cz, w, d, foods, flashlight, cashAmount, cashId)
	makeTable(cx, cz + 2, 6, 3, 2.3)
	for index, kind in ipairs(foods) do
		local x = cx + (index - (#foods + 1) * 0.5) * 3.2
		makeFoodOnTable(kind, x, cz + 2, 2.3)
	end

	if flashlight then
		makeTable(cx - w * 0.24, cz - 1.5, 4, 3, 1.8)
		makeFlashlightPickup(Vector3.new(cx - w * 0.24, 1.825, cz - 1.5))
	end

	if cashAmount and cashAmount > 0 then
		makeCashStash(Vector3.new(cx + w * 0.28, 0, cz + d * 0.2), cashAmount, cashId)
	end
end

local function furnishShop(cx, cz, w, d, items, cashAmount, cashId)
	makeTable(cx, cz + d * 0.18, math.min(20, w - 6), 3, 2.4)
	local count = #items
	for index, kind in ipairs(items) do
		local x = cx + (index - (count + 1) * 0.5) * 5
		makeFoodOnTable(kind, x, cz + d * 0.18, 2.4)
	end
	makeCashStash(Vector3.new(cx + w * 0.3, 2.3, cz + d * 0.18), cashAmount, cashId)
end

local function furnishGunShop(cx, cz, w, d, racks, cashAmount, cashId, medkit)
	local rackZ = cz + d * 0.5 - 2.4
	local count = #racks
	for index, weaponId in ipairs(racks) do
		local x = cx + (index - (count + 1) * 0.5) * 8
		makeGunRack(weaponId, Vector3.new(x, 0, rackZ))
	end

	makeTable(cx, cz - 2, 10, 3, 2.4)
	makeCashStash(Vector3.new(cx, 2.3, cz - 2), cashAmount, cashId)
	if medkit then
		makeFoodOnTable("medkit", cx - 3.5, cz - 2, 2.4)
	end
end

local function addUpstairs(cx, cz, w, d, cashAmount, cashId)
	local platformY = 6
	newPart({
		Name = "UpstairsFloor",
		Size = Vector3.new(w - 8, 0.3, d - 8),
		CFrame = CFrame.new(cx, platformY, cz),
		Color = Color3.fromRGB(70, 52, 36),
		Material = Enum.Material.WoodPlanks,
		CanCollide = true,
	}, workspace)

	local truss = Instance.new("TrussPart")
	truss.Name = "HouseLadder"
	truss.Size = Vector3.new(2, platformY, 2)
	truss.CFrame = CFrame.new(cx + w * 0.5 - 2.5, platformY * 0.5, cz)
	truss.Anchored = true
	truss.Color = Color3.fromRGB(76, 80, 90)
	truss.Material = Enum.Material.Metal
	truss.Parent = workspace

	makeFoodOnTop("medkit", cx - 2, cz + 2, platformY + 0.15)
	makeFoodOnTop("soda", cx - 2, cz - 1, platformY + 0.15)
	makeCashStash(Vector3.new(cx + 4, platformY - 0.07, cz - 2), cashAmount, cashId)
	makeFlashlightPickup(Vector3.new(cx + 2, platformY + 0.05, cz))
end

----------------------------------------------------------------
-- RANDOM TOWN: 15 extra buildings that move every server
----------------------------------------------------------------
local function placeCabin(cx, cz)
	buildBuilding(cx, cz, 22, 18, 7, Color3.fromRGB(96, 72, 48), Color3.fromRGB(44, 36, 30), { noRoof = true })
	addGableRoof(cx, cz, 22, 18, 7, Color3.fromRGB(44, 36, 30))
	makeSign("ABANDONED CABIN", Vector3.new(cx, 12, cz - 9), 16)
	furnishHouse(cx, cz, 22, 18, { "beans", "medkit" }, true, 40, "cabin_cash")
end

local function placeTwoStory(cx, cz)
	buildBuilding(cx, cz, 26, 20, 12, Color3.fromRGB(98, 98, 106), Color3.fromRGB(46, 44, 48))
	makeSign("TWO-STORY HOUSE", Vector3.new(cx, 15, cz - 10), 16)
	furnishHouse(cx, cz, 26, 20, { "soda" }, false, 0, nil)
	addUpstairs(cx, cz, 26, 20, 55, "twostory_cash")
end

local function placeTrailer(cx, cz)
	buildBuilding(cx, cz, 24, 12, 6, Color3.fromRGB(140, 145, 150), Color3.fromRGB(70, 72, 76))
	makeSign("OLD TRAILER", Vector3.new(cx, 9, cz - 6), 14)
	furnishHouse(cx, cz, 24, 12, { "soda", "burger" }, false, 35, "trailer_cash")
	addTrailerWheels(cx, cz, 24, 12)
end

local function placeFarmhouse(cx, cz)
	buildBuilding(cx, cz, 32, 24, 9, Color3.fromRGB(150, 136, 112), Color3.fromRGB(60, 48, 40), { noRoof = true })
	addGableRoof(cx, cz, 32, 24, 9, Color3.fromRGB(60, 48, 40))
	addPorchColumns(cx, cz, 32, 24)
	makeSign("FARMHOUSE", Vector3.new(cx, 14, cz - 12), 14)
	furnishHouse(cx, cz, 32, 24, { "beans", "medkit" }, true, 50, "farmhouse_cash")
end

local function placeMansion(cx, cz)
	buildBuilding(cx, cz, 40, 28, 10, Color3.fromRGB(92, 90, 96), Color3.fromRGB(40, 40, 44), { noRoof = true })
	makeSign("RUINED MANSION", Vector3.new(cx, 14, cz - 14), 16)
	furnishHouse(cx, cz, 40, 28, { "medkit" }, true, 60, "mansion_cash")
	addRubble(cx, cz)
end

local function placeGrocery(cx, cz)
	buildBuilding(cx, cz, 32, 22, 8, Color3.fromRGB(96, 132, 92), Color3.fromRGB(44, 52, 44))
	addAwning(cx, cz, 22, 8, Color3.fromRGB(70, 160, 90))
	makeSign("GROCERY STORE", Vector3.new(cx, 11, cz - 11), 16)
	furnishShop(cx, cz, 32, 22, { "burger", "soda", "beans", "burger" }, 60, "grocery_cash")
	makeLamp(Vector3.new(cx, 5.8, cz), 1.3, 24)
end

local function placePharmacy(cx, cz)
	buildBuilding(cx, cz, 26, 20, 8, Color3.fromRGB(210, 214, 210), Color3.fromRGB(60, 90, 100))
	addAwning(cx, cz, 20, 8, Color3.fromRGB(70, 170, 190))
	makeSign("PHARMACY", Vector3.new(cx, 11, cz - 10), 14)
	furnishShop(cx, cz, 26, 20, { "medkit", "medkit", "medkit", "soda" }, 50, "pharmacy_cash")
	makeLamp(Vector3.new(cx, 5.8, cz), 1.3, 24)
end

local function placeHardware(cx, cz)
	buildBuilding(cx, cz, 32, 22, 9, Color3.fromRGB(140, 100, 60), Color3.fromRGB(52, 44, 36))
	addAwning(cx, cz, 22, 9, Color3.fromRGB(220, 130, 50))
	makeSign("HARDWARE STORE", Vector3.new(cx, 12, cz - 11), 16)
	furnishShop(cx, cz, 32, 22, { "beans", "soda", "medkit" }, 55, "hardware_cash")
	local tableZ = cz + 9
	makeTable(cx - 8, tableZ, 4, 3, 1.8)
	makeFlashlightPickup(Vector3.new(cx - 8, 1.825, tableZ))
	makeTable(cx + 8, tableZ, 4, 3, 1.8)
	makeFlashlightPickup(Vector3.new(cx + 8, 1.825, tableZ))
end

local function placeLiquor(cx, cz)
	buildBuilding(cx, cz, 26, 18, 8, Color3.fromRGB(96, 80, 120), Color3.fromRGB(50, 44, 58))
	addAwning(cx, cz, 18, 8, Color3.fromRGB(170, 110, 200))
	makeSign("LIQUOR STORE", Vector3.new(cx, 11, cz - 9), 14)
	furnishShop(cx, cz, 26, 18, { "soda", "soda", "soda", "soda" }, 45, "liquor_cash")
end

local function placeClothing(cx, cz)
	buildBuilding(cx, cz, 28, 20, 8, Color3.fromRGB(90, 110, 140), Color3.fromRGB(44, 50, 60))
	addAwning(cx, cz, 20, 8, Color3.fromRGB(80, 140, 210))
	makeSign("CLOTHING STORE", Vector3.new(cx, 11, cz - 10), 16)
	furnishShop(cx, cz, 28, 20, { "soda", "medkit" }, 50, "clothing_cash")
	local tableZ = cz + 8
	makeTable(cx + 8, tableZ, 4, 3, 1.8)
	makeFlashlightPickup(Vector3.new(cx + 8, 1.825, tableZ))
end

local function placePolice(cx, cz)
	buildBuilding(cx, cz, 34, 24, 10, Color3.fromRGB(78, 96, 130), Color3.fromRGB(40, 46, 58))
	makeSign("POLICE STATION", Vector3.new(cx, 13, cz - 12), 16)
	furnishGunShop(cx, cz, 34, 24, { "smg", "rifle" }, 70, "police_cash", true)
	makeLamp(Vector3.new(cx, 6.2, cz), 1.4, 26)
end

local function placeHunting(cx, cz)
	buildBuilding(cx, cz, 30, 22, 9, Color3.fromRGB(96, 110, 76), Color3.fromRGB(44, 50, 38))
	makeSign("HUNTING STORE", Vector3.new(cx, 12, cz - 11), 16)
	furnishGunShop(cx, cz, 30, 22, { "rifle", "shotgun" }, 50, "hunting_cash", false)
end

local function placeSurplus(cx, cz)
	buildBuilding(cx, cz, 34, 24, 10, Color3.fromRGB(96, 104, 76), Color3.fromRGB(44, 48, 38))
	makeSign("MILITARY SURPLUS", Vector3.new(cx, 13, cz - 12), 18)
	furnishGunShop(cx, cz, 34, 24, { "shotgun", "minigun" }, 60, "surplus_cash", true)
end

local function placeBlackMarket(cx, cz)
	buildBuilding(cx, cz, 24, 18, 7, Color3.fromRGB(74, 52, 52), Color3.fromRGB(32, 28, 30))
	makeSign("BLACK MARKET", Vector3.new(cx, 10, cz - 9), 15)
	furnishGunShop(cx, cz, 24, 18, { "rpg" }, 80, "blackmarket_cash", false)
	makeLamp(Vector3.new(cx, 4.8, cz), 1.2, 20)
end

local function placePawn(cx, cz)
	buildBuilding(cx, cz, 26, 20, 8, Color3.fromRGB(110, 90, 64), Color3.fromRGB(44, 38, 32))
	makeSign("PAWN SHOP", Vector3.new(cx, 11, cz - 10), 14)
	furnishGunShop(cx, cz, 26, 20, { "smg", "shotgun" }, 65, "pawn_cash", false)
end

local NEW_TOWN = {
	{ w = 22, d = 18, place = placeCabin },
	{ w = 26, d = 20, place = placeTwoStory },
	{ w = 24, d = 12, place = placeTrailer },
	{ w = 32, d = 24, place = placeFarmhouse },
	{ w = 40, d = 28, place = placeMansion },
	{ w = 32, d = 22, place = placeGrocery },
	{ w = 26, d = 20, place = placePharmacy },
	{ w = 32, d = 22, place = placeHardware },
	{ w = 26, d = 18, place = placeLiquor },
	{ w = 28, d = 20, place = placeClothing },
	{ w = 34, d = 24, place = placePolice },
	{ w = 30, d = 22, place = placeHunting },
	{ w = 34, d = 24, place = placeSurplus },
	{ w = 24, d = 18, place = placeBlackMarket },
	{ w = 26, d = 20, place = placePawn },
}

local FALLBACK_LOTS = {
	{ 300, 250 }, { 330, 170 }, { 170, -160 }, { -300, 200 }, { -300, -200 },
	{ 300, 300 }, { -300, 300 }, { 300, -20 }, { -300, -20 }, { 250, 20 },
	{ -230, 20 }, { 250, 250 }, { 200, 320 }, { -330, -320 }, { -150, -250 },
}

----------------------------------------------------------------
-- TURRETS
----------------------------------------------------------------
local function buildTurret(position, owner)
	local base = newPart({
		Name = "TurretBase",
		Size = Vector3.new(2.8, 3.2, 2.8),
		CFrame = CFrame.new(position.X, 1.6, position.Z),
		Color = Color3.fromRGB(52, 56, 64),
		Material = Enum.Material.CorrodedMetal,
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
	end
end

local function buyRepair(player)
	if State.wallAlive and State.wallHP >= State.wallMaxHP then
		notify(player, "WALL IS ALREADY FULL")
		return
	end
	if tryCharge(player, CONFIG.repairCost) then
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
	local nextId = loadout[(index % #loadout) + 1]
	State.weapon[player] = nextId
	equipWeapon(player, nextId)
	notify(player, "EQUIPPED " .. WEAPON_BY_ID[nextId].name)
end

local function buyTurret(player)
	if #State.turrets < #TURRET_SLOTS then
		if tryCharge(player, CONFIG.turretCost) then
			local slot = TURRET_SLOTS[#State.turrets + 1]
			local turret = buildTurret(slot, player)
			table.insert(State.turrets, turret)
			refreshTurretSign()
			notify(player, "TURRET BUILT")
			announce("A TURRET IS ONLINE")
		end
		return
	end

	if State.turretLevel < CONFIG.maxTurretLevel then
		if tryCharge(player, CONFIG.turretUpgradeCost) then
			State.turretLevel += 1
			refreshTurretSign()
			notify(player, "TURRETS UPGRADED TO LEVEL " .. State.turretLevel)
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
	billboard.Size = UDim2.fromOffset(210, 100)
	billboard.StudsOffset = Vector3.new(0, 3.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 90
	billboard.Parent = pad

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	frame.BackgroundTransparency = 0.12
	frame.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 2
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -12, 0.44, 0)
	title.Position = UDim2.fromOffset(6, 6)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Text = ""
	title.Parent = frame
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 22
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
	priceLimit.MaxTextSize = 20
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
	blurbLimit.MaxTextSize = 13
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
		if not State.ownedSkins[player][skin.id] then
			table.insert(unowned, skin)
		end
	end
	if #unowned == 0 then
		notify(player, "YOU OWN EVERY SKIN")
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

local function returnToTown(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return
	end

	player.RespawnLocation = State.baseSpawn
	State.survivalStart[player] = os.clock()
	local basePosition = State.baseSpawn.Position
	character:PivotTo(CFrame.lookAt(
		basePosition + Vector3.new(0, 3, 0),
		basePosition + Vector3.new(0, 3, 10)
	))
	humanoid.Health = humanoid.MaxHealth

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
	if tryCharge(player, PERM_SPEED_COST) then
		State.permSpeed[player] = level + 1
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 16 + (level + 1) * 2
		end
		notify(player, "PERMANENT SPEED LEVEL " .. (level + 1))
	end
end

local function buyPermHealth(player)
	local level = State.permHealth[player] or 0
	if level >= MAX_PERM_HEALTH then
		notify(player, "HEALTH IS MAXED")
		return
	end
	if tryCharge(player, PERM_HEALTH_COST) then
		State.permHealth[player] = level + 1
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.MaxHealth += 25
			humanoid.Health += 25
		end
		notify(player, "PERMANENT HEALTH LEVEL " .. (level + 1))
	end
end

local function buyPermSlots(player)
	local level = State.permSlots[player] or 0
	if level >= MAX_PERM_SLOTS then
		notify(player, "GUN SLOTS ARE MAXED")
		return
	end
	if tryCharge(player, PERM_SLOT_COST) then
		State.permSlots[player] = level + 1
		State.maxSlots[player] = 2 + level + 1
		notify(player, "GUN SLOTS: " .. State.maxSlots[player])
	end
end

local function buildLobby()
	local x, y, z = 0, 250, -700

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
		24
	)

	local spinPad = makePad(Vector3.new(x + 14, y + 0.3, z), Color3.fromRGB(255, 205, 60), buySkinSpin)
	spinPad.title.Text = "SKIN SPIN"
	spinPad.price.Text = CONFIG.skinCost .. " COINS"
	spinPad.blurb.Text = "Random gun skin"
	State.spinPadPosition = Vector3.new(x + 14, y + 5, z)

	local lockerPad = makePad(Vector3.new(x - 14, y + 0.3, z), Color3.fromRGB(120, 160, 210), cycleSkin)
	lockerPad.title.Text = "SKIN LOCKER"
	lockerPad.price.Text = "FREE"
	lockerPad.blurb.Text = "Cycle the skins you own"

	local returnPad = makePad(Vector3.new(x, y + 0.3, z + 26), Color3.fromRGB(80, 200, 120), returnToTown)
	returnPad.title.Text = "RETURN TO TOWN"
	returnPad.price.Text = "FREE"
	returnPad.blurb.Text = "Back to the fort"

	local speedPad = makePad(Vector3.new(x - 24, y + 0.3, z - 26), Color3.fromRGB(255, 170, 70), buyPermSpeed)
	speedPad.title.Text = "PERMANENT SPEED"
	speedPad.price.Text = PERM_SPEED_COST .. " COINS"
	speedPad.blurb.Text = "+2 walk speed - max " .. MAX_PERM_SPEED .. " levels"

	local healthPad = makePad(Vector3.new(x, y + 0.3, z - 26), Color3.fromRGB(90, 200, 120), buyPermHealth)
	healthPad.title.Text = "PERMANENT HEALTH"
	healthPad.price.Text = PERM_HEALTH_COST .. " COINS"
	healthPad.blurb.Text = "+25 max HP - max " .. MAX_PERM_HEALTH .. " levels"

	local slotPad = makePad(Vector3.new(x + 24, y + 0.3, z - 26), Color3.fromRGB(120, 160, 255), buyPermSlots)
	slotPad.title.Text = "EXTRA GUN SLOT"
	slotPad.price.Text = PERM_SLOT_COST .. " COINS"
	slotPad.blurb.Text = "+1 carried gun - max " .. (2 + MAX_PERM_SLOTS) .. " slots"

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

	makeLamp(Vector3.new(x, y + 8, z - 20), 1.6, 30)
	makeLamp(Vector3.new(x, y + 8, z + 20), 1.6, 30)
end

----------------------------------------------------------------
-- MAP
----------------------------------------------------------------
local function buildWorld()
	for _, child in ipairs(workspace:GetChildren()) do
		if child.Name == "Baseplate" or child:IsA("SpawnLocation") then
			child:Destroy()
		end
	end

	Lighting.ClockTime = 14
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(110, 120, 140)
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 150, 170)
	Lighting.FogColor = Color3.fromRGB(170, 190, 210)
	Lighting.FogStart = 200
	Lighting.FogEnd = 1000
	Lighting.GlobalShadows = true

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.2
	atmosphere.Color = Color3.fromRGB(70, 80, 100)
	atmosphere.Decay = Color3.fromRGB(30, 36, 52)
	atmosphere.Glare = 0.15
	atmosphere.Haze = 1.4
	atmosphere.Parent = Lighting
	State.atmosphere = atmosphere

	-- 1000 x 1000 world
	newPart({
		Name = "Ground",
		Size = Vector3.new(1000, 2, 1000),
		CFrame = CFrame.new(0, -1, 0),
		Color = Color3.fromRGB(32, 40, 34),
		Material = Enum.Material.Grass,
	}, workspace)

	for _, spec in ipairs({
		{ size = Vector3.new(1000, 24, 4), position = Vector3.new(0, 12, -495) },
		{ size = Vector3.new(1000, 24, 4), position = Vector3.new(0, 12, 495) },
		{ size = Vector3.new(4, 24, 1000), position = Vector3.new(-495, 12, 0) },
		{ size = Vector3.new(4, 24, 1000), position = Vector3.new(495, 12, 0) },
	}) do
		newPart({
			Name = "ForestWall",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(20, 28, 22),
			Material = Enum.Material.Grass,
		}, workspace)
	end

	-- roads
	newPart({
		Name = "MainRoad",
		Size = Vector3.new(18, 0.14, 455),
		CFrame = CFrame.new(0, 0.07, 200),
		Color = Color3.fromRGB(44, 44, 48),
		Material = Enum.Material.Asphalt,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "CrossRoad",
		Size = Vector3.new(700, 0.14, 16),
		CFrame = CFrame.new(0, 0.08, 110),
		Color = Color3.fromRGB(44, 44, 48),
		Material = Enum.Material.Asphalt,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	-- dirt paths to the POIs
	for _, spec in ipairs({
		{ size = Vector3.new(84, 0.12, 8), position = Vector3.new(51, 0.06, 45) },
		{ size = Vector3.new(88, 0.12, 8), position = Vector3.new(-53, 0.06, 15) },
		{ size = Vector3.new(110, 0.12, 8), position = Vector3.new(64, 0.06, 155) },
		{ size = Vector3.new(8, 0.12, 20), position = Vector3.new(-195, 0.06, 128) },
		{ size = Vector3.new(153, 0.12, 8), position = Vector3.new(85, 0.06, 235) },
		{ size = Vector3.new(139, 0.12, 8), position = Vector3.new(-78, 0.06, 255) },
		{ size = Vector3.new(185, 0.12, 8), position = Vector3.new(-157.5, 0.06, -104) },
		{ size = Vector3.new(29, 0.12, 8), position = Vector3.new(23, 0.06, 300) },
		{ size = Vector3.new(10, 0.12, 130), position = Vector3.new(0, 0.06, -174) },
	}) do
		newPart({
			Name = "DirtPath",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(62, 54, 40),
			Material = Enum.Material.Sand,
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
		Color = Color3.fromRGB(58, 44, 32),
		Material = Enum.Material.WoodPlanks,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local barrierSpecs = {
		{ size = Vector3.new(116, 2.6, 2), position = Vector3.new(0, 1.3, -35) },
		{ size = Vector3.new(2, 2.6, 42), position = Vector3.new(-58, 1.3, -56) },
		{ size = Vector3.new(2, 2.6, 42), position = Vector3.new(58, 1.3, -56) },
	}
	for _, spec in ipairs(barrierSpecs) do
		local barrier = newPart({
			Name = "Barrier",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = WOOD,
			Material = Enum.Material.WoodPlanks,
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
	spawn.Color = Color3.fromRGB(80, 80, 90)
	spawn.Material = Enum.Material.Concrete
	spawn.Parent = workspace
	State.baseSpawn = spawn

	for _, x in ipairs({ -9, 9 }) do
		newPart({
			Name = "SignPost",
			Size = Vector3.new(0.5, 6.4, 0.5),
			CFrame = CFrame.new(x, 3.2, -35),
			Color = Color3.fromRGB(70, 52, 36),
			Material = Enum.Material.Wood,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end
	makeSign("FORT ZOMBIE", Vector3.new(0, 6.6, -35), 18)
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
			Color = Color3.fromRGB(120, 88, 54),
			Material = Enum.Material.Wood,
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
			Color = Color3.fromRGB(110, 62, 40),
			Material = Enum.Material.CorrodedMetal,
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
					Color = Color3.fromRGB(150, 132, 96),
					Material = Enum.Material.Fabric,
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
			Color = Color3.fromRGB(70, 52, 36),
			Material = Enum.Material.Wood,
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
			Color = Color3.fromRGB(70, 52, 36),
			Material = Enum.Material.Wood,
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
			Color = Color3.fromRGB(88, 66, 44),
			Material = Enum.Material.Wood,
			CanCollide = true,
		}, workspace)
	end
	newPart({
		Name = "TowerPlatform",
		Size = Vector3.new(10, 0.6, 10),
		CFrame = CFrame.new(0, 8, -101),
		Color = Color3.fromRGB(104, 78, 50),
		Material = Enum.Material.WoodPlanks,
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
			Color = Color3.fromRGB(88, 66, 44),
			Material = Enum.Material.Wood,
			CanCollide = true,
		}, workspace)
	end
	local truss = Instance.new("TrussPart")
	truss.Name = "TowerLadder"
	truss.Size = Vector3.new(2, 8.6, 2)
	truss.CFrame = CFrame.new(0, 4.3, -94.6)
	truss.Anchored = true
	truss.Color = Color3.fromRGB(76, 80, 90)
	truss.Material = Enum.Material.Metal
	truss.Parent = workspace
	makeLamp(Vector3.new(4, 9.4, -101), 1.4, 30)

	----------------------------------------------------------------
	-- STREETLIGHTS + CARS
	----------------------------------------------------------------
	for _, spot in ipairs({
		Vector2.new(13, -8), Vector2.new(-13, 70),
		Vector2.new(13, 170), Vector2.new(-13, 245),
		Vector2.new(13, 330), Vector2.new(-13, 400),
	}) do
		makeStreetlight(spot.X, spot.Y)
	end

	makeCar(13, 20, 0, Color3.fromRGB(120, 70, 60))
	makeCar(-13, 90, 180, Color3.fromRGB(80, 100, 120))
	makeCar(13, 210, 0, Color3.fromRGB(110, 110, 80))
	makeCar(-13, 270, 180, Color3.fromRGB(90, 90, 90))
	makeCar(13, 360, 0, Color3.fromRGB(100, 76, 70))
	makeCar(-13, 410, 180, Color3.fromRGB(74, 92, 88))

	----------------------------------------------------------------
	-- DINER (food)
	----------------------------------------------------------------
	buildBuilding(110, 45, 34, 22, 9, Color3.fromRGB(120, 66, 58), Color3.fromRGB(54, 42, 38))
	makeSign("DINER", Vector3.new(110, 12, 34), 14)
	makeTable(110, 50, 20, 4, 2.4)
	makeFood(Vector3.new(102, 3.0, 50), "burger")
	makeFood(Vector3.new(110, 2.65, 50), "soda")
	makeFood(Vector3.new(118, 3.0, 50), "burger")
	makeTable(120, 38, 4, 4, 2.1)
	makeFood(Vector3.new(120, 2.35, 38), "soda")
	makeLamp(Vector3.new(110, 6.4, 45), 1.5, 26)

	----------------------------------------------------------------
	-- HOUSE A (food, flashlight, cash)
	----------------------------------------------------------------
	buildBuilding(-110, 15, 26, 20, 8, Color3.fromRGB(92, 92, 98), Color3.fromRGB(48, 44, 44))
	makeSign("ABANDONED HOUSE", Vector3.new(-110, 11, 5), 18)
	makeTable(-110, 18, 6, 3, 2.3)
	makeFood(Vector3.new(-111, 2.5, 18), "beans")
	makeTable(-102, 10, 4, 3, 1.8)
	makeFlashlightPickup(Vector3.new(-102, 1.8, 10))
	makeCashStash(Vector3.new(-118, 0, 21), 45, "houseA_cash")
	makeLamp(Vector3.new(-110, 6, 15), 1.4, 24)

	----------------------------------------------------------------
	-- HOUSE B (medkit, flashlight, cash)
	----------------------------------------------------------------
	buildBuilding(-195, 145, 28, 22, 9, Color3.fromRGB(110, 96, 80), Color3.fromRGB(50, 40, 36))
	makeSign("ABANDONED HOUSE", Vector3.new(-195, 12, 134), 18)
	makeTable(-195, 150, 7, 3, 2.3)
	makeFood(Vector3.new(-195, 2.45, 150), "medkit")
	makeTable(-188, 139, 4, 3, 1.8)
	makeFood(Vector3.new(-188, 2.05, 139), "soda")
	makeTable(-205, 155, 4, 3, 1.8)
	makeFlashlightPickup(Vector3.new(-205, 1.825, 155))
	makeCashStash(Vector3.new(-188, 0, 142), 55, "houseB_cash")
	makeLamp(Vector3.new(-195, 6.8, 145), 1.4, 26)

	----------------------------------------------------------------
	-- HOUSE C (food, cash)
	----------------------------------------------------------------
	buildBuilding(175, 235, 26, 20, 8, Color3.fromRGB(86, 94, 104), Color3.fromRGB(44, 46, 50))
	makeSign("ABANDONED HOUSE", Vector3.new(175, 11, 225), 18)
	makeTable(175, 240, 6, 3, 2.3)
	makeFood(Vector3.new(175, 2.9, 240), "burger")
	makeTable(183, 230, 4, 3, 1.8)
	makeFood(Vector3.new(183, 2.0, 230), "beans")
	makeCashStash(Vector3.new(165, 0, 228), 45, "houseC_cash")
	makeLamp(Vector3.new(175, 6, 235), 1.4, 24)

	----------------------------------------------------------------
	-- GUN SHOP (free guns + cash)
	----------------------------------------------------------------
	buildBuilding(135, 155, 32, 22, 10, Color3.fromRGB(74, 82, 96), Color3.fromRGB(38, 42, 50))
	makeSign("GUN SHOP", Vector3.new(135, 13, 144), 14)
	makeGunRack("smg", Vector3.new(124, 0, 150))
	makeGunRack("shotgun", Vector3.new(124, 0, 156))
	makeGunRack("rifle", Vector3.new(124, 0, 162))
	makeTable(141, 163, 16, 3, 2.4)
	makeCashStash(Vector3.new(141, 2.3, 163), 70, "gunshop_cash")
	makeLamp(Vector3.new(135, 7.4, 155), 1.6, 28)

	----------------------------------------------------------------
	-- GAS STATION (food)
	----------------------------------------------------------------
	buildBuilding(-160, 255, 24, 18, 8, Color3.fromRGB(96, 88, 70), Color3.fromRGB(40, 40, 38))
	makeSign("GAS STATION", Vector3.new(-160, 11, 246), 16)
	makeTable(-160, 258, 8, 3, 2.3)
	makeFood(Vector3.new(-162, 2.55, 258), "soda")
	makeFood(Vector3.new(-158, 2.9, 258), "burger")
	makeFood(Vector3.new(-164, 2.5, 258), "beans")
	for _, x in ipairs({ -170, -150 }) do
		newPart({
			Name = "CanopyPost",
			Size = Vector3.new(0.5, 5, 0.5),
			CFrame = CFrame.new(x, 2.5, 232),
			Color = Color3.fromRGB(70, 70, 66),
			Material = Enum.Material.Metal,
			CanCollide = false,
		}, workspace)
	end
	newPart({
		Name = "CanopyRoof",
		Size = Vector3.new(26, 0.4, 14),
		CFrame = CFrame.new(-160, 5.2, 232),
		Color = Color3.fromRGB(120, 110, 90),
		Material = Enum.Material.Metal,
		CanCollide = true,
	}, workspace)
	for _, x in ipairs({ -166, -154 }) do
		newPart({
			Name = "GasPump",
			Size = Vector3.new(1.6, 3, 1.2),
			CFrame = CFrame.new(x, 1.5, 232),
			Color = Color3.fromRGB(160, 60, 50),
			Material = Enum.Material.CorrodedMetal,
			CanCollide = true,
		}, workspace)
	end
	makeLamp(Vector3.new(-160, 7, 255), 1.4, 24)

	----------------------------------------------------------------
	-- CHURCH (medkits, flashlight, graveyard)
	----------------------------------------------------------------
	buildBuilding(-235, -75, 30, 42, 14, Color3.fromRGB(120, 116, 108), Color3.fromRGB(44, 42, 40))
	makeSign("CHURCH", Vector3.new(-235, 17, -96), 12)
	for _, z in ipairs({ -84, -78, -72 }) do
		for _, x in ipairs({ -243, -227 }) do
			newPart({
				Name = "Pew",
				Size = Vector3.new(9, 0.4, 1.6),
				CFrame = CFrame.new(x, 1.2, z),
				Color = Color3.fromRGB(82, 60, 42),
				Material = Enum.Material.Wood,
				CanCollide = true,
			}, workspace)
			newPart({
				Name = "PewBack",
				Size = Vector3.new(9, 0.9, 0.25),
				CFrame = CFrame.new(x, 1.65, z + 0.8),
				Color = Color3.fromRGB(82, 60, 42),
				Material = Enum.Material.Wood,
				CanCollide = true,
			}, workspace)
		end
	end
	newPart({
		Name = "Altar",
		Size = Vector3.new(8, 1.6, 2.4),
		CFrame = CFrame.new(-235, 0.8, -60),
		Color = Color3.fromRGB(104, 84, 62),
		Material = Enum.Material.Wood,
		CanCollide = true,
	}, workspace)
	makeFood(Vector3.new(-237, 1.6, -60), "medkit")
	makeFood(Vector3.new(-233, 1.6, -60), "medkit")
	makeFlashlightPickup(Vector3.new(-238, 1.55, -60))
	newPart({
		Name = "Steeple",
		Size = Vector3.new(10, 6, 10),
		CFrame = CFrame.new(-235, 17, -60),
		Color = Color3.fromRGB(120, 116, 108),
		Material = Enum.Material.Slate,
		CanCollide = true,
	}, workspace)
	newPart({
		Name = "SteepleRoof",
		Size = Vector3.new(12, 0.6, 12),
		CFrame = CFrame.new(-235, 20.3, -60),
		Color = Color3.fromRGB(60, 58, 56),
		Material = Enum.Material.Slate,
		CanCollide = true,
	}, workspace)
	makeLamp(Vector3.new(-235, 8, -75), 1.6, 30)

	for index, spot in ipairs({
		Vector2.new(-262, -40), Vector2.new(-252, -46), Vector2.new(-270, -52),
		Vector2.new(-256, -30), Vector2.new(-244, -38), Vector2.new(-268, -30),
		Vector2.new(-250, -22), Vector2.new(-262, -18),
	}) do
		makeTombstone(spot.X, spot.Y, index * 17)
	end

	----------------------------------------------------------------
	-- WAREHOUSE (minigun + cash)
	----------------------------------------------------------------
	buildBuilding(235, 130, 46, 32, 13, Color3.fromRGB(86, 88, 92), Color3.fromRGB(40, 42, 46))
	makeSign("WAREHOUSE", Vector3.new(235, 16, 114), 16)
	makeGunRack("minigun", Vector3.new(222, 0, 138))
	makeCashStash(Vector3.new(248, 0, 140), 80, "warehouse_cash")
	makeTable(235, 120, 8, 3, 2.3)
	makeFood(Vector3.new(235, 2.45, 120), "medkit")
	for _, spot in ipairs({
		Vector2.new(218, 120), Vector2.new(220, 126), Vector2.new(250, 118), Vector2.new(252, 126),
	}) do
		newPart({
			Name = "WarehouseCrate",
			Size = Vector3.new(5, 5, 5),
			CFrame = CFrame.new(spot.X, 2.5, spot.Y),
			Color = Color3.fromRGB(104, 78, 50),
			Material = Enum.Material.Wood,
			CanCollide = true,
		}, workspace)
	end
	makeLamp(Vector3.new(235, 10, 130), 1.8, 34)

	----------------------------------------------------------------
	-- MILITARY CHECKPOINT (RPG)
	----------------------------------------------------------------
	makeSign("CHECKPOINT", Vector3.new(40, 9, 286), 16)
	makeTent(40, 300)
	makeGunRack("rpg", Vector3.new(40, 0, 300))
	for _, offset in ipairs({
		Vector2.new(20, 292), Vector2.new(20, 296), Vector2.new(60, 292), Vector2.new(60, 296),
	}) do
		newPart({
			Name = "CheckpointSandbag",
			Size = Vector3.new(3, 1.05, 1.5),
			CFrame = CFrame.new(offset.X, 0.55, offset.Y),
			Color = Color3.fromRGB(140, 128, 96),
			Material = Enum.Material.Fabric,
			CanCollide = true,
		}, workspace)
	end
	for _, spot in ipairs({ Vector2.new(28, 306), Vector2.new(52, 306) }) do
		newPart({
			Name = "AmmoCrate",
			Size = Vector3.new(4, 3, 3),
			CFrame = CFrame.new(spot.X, 1.5, spot.Y),
			Color = Color3.fromRGB(76, 88, 60),
			Material = Enum.Material.Metal,
			CanCollide = true,
		}, workspace)
	end
	makeFood(Vector3.new(28, 3.0, 306), "medkit")

	----------------------------------------------------------------
	-- MERCY HOSPITAL (mutant zone)
	----------------------------------------------------------------
	local hospitalX, hospitalZ = 0, -260
	buildBuilding(hospitalX, hospitalZ, 64, 44, 14, Color3.fromRGB(198, 202, 202), Color3.fromRGB(72, 80, 84), {
		doorNorth = true,
		mutant = true,
		population = 14,
	})
	makeSign("MERCY HOSPITAL", Vector3.new(hospitalX, 18, hospitalZ + 22), 22)
	State.hospitalCenter = Vector3.new(hospitalX, 0, hospitalZ)

	-- red cross over the north entrance
	newPart({
		Name = "HospitalCrossV",
		Size = Vector3.new(2.4, 7, 0.5),
		CFrame = CFrame.new(hospitalX, 9.5, hospitalZ + 22.3),
		Color = Color3.fromRGB(220, 50, 50),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	newPart({
		Name = "HospitalCrossH",
		Size = Vector3.new(7, 2.4, 0.5),
		CFrame = CFrame.new(hospitalX, 9.5, hospitalZ + 22.3),
		Color = Color3.fromRGB(220, 50, 50),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	-- reception and loot
	makeTable(hospitalX, hospitalZ + 12, 22, 3, 2.4)
	makeFoodOnTable("medkit", hospitalX - 7, hospitalZ + 12, 2.4)
	makeFoodOnTable("medkit", hospitalX + 7, hospitalZ + 12, 2.4)
	makeTable(hospitalX + 26, hospitalZ + 14, 4, 3, 1.8)
	makeFlashlightPickup(Vector3.new(hospitalX + 26, 1.825, hospitalZ + 14))

	-- beds
	for _, x in ipairs({ -24, -14, 14, 24 }) do
		for _, z in ipairs({ hospitalZ - 8, hospitalZ - 16 }) do
			newPart({
				Name = "HospitalBedFrame",
				Size = Vector3.new(3.4, 0.8, 6.2),
				CFrame = CFrame.new(x, 0.7, z),
				Color = Color3.fromRGB(120, 130, 135),
				Material = Enum.Material.Metal,
				CanCollide = true,
			}, workspace)
			newPart({
				Name = "HospitalMattress",
				Size = Vector3.new(3.0, 0.45, 5.6),
				CFrame = CFrame.new(x, 1.3, z),
				Color = Color3.fromRGB(225, 225, 220),
				Material = Enum.Material.Fabric,
				CanCollide = true,
			}, workspace)
		end
	end
	makeFoodOnTop("medkit", -24, hospitalZ - 8, 1.525)
	makeFoodOnTop("medkit", 24, hospitalZ - 16, 1.525)

	-- operating area
	newPart({
		Name = "OperatingTable",
		Size = Vector3.new(8, 1.4, 4),
		CFrame = CFrame.new(hospitalX, 0.7, hospitalZ - 18),
		Color = Color3.fromRGB(150, 160, 165),
		Material = Enum.Material.Metal,
		CanCollide = true,
	}, workspace)
	makeFoodOnTop("medkit", hospitalX - 1.5, hospitalZ - 18, 1.4)
	makeLamp(Vector3.new(hospitalX, 8.5, hospitalZ - 18), 1.5, 26)
	makeCashStash(Vector3.new(hospitalX - 28, 0, hospitalZ + 16), 100, "hospital_cash")
	makeGunRack("smg", Vector3.new(hospitalX + 24, 0, hospitalZ + 4))
	makeLamp(Vector3.new(hospitalX - 16, 8, hospitalZ + 6), 1.4, 28)

	-- blood
	for _, offset in ipairs({
		Vector2.new(-18, 2), Vector2.new(12, -2), Vector2.new(4, -12), Vector2.new(20, -14),
	}) do
		newPart({
			Name = "Blood",
			Size = Vector3.new(math.random(3, 6), 0.06, math.random(2, 5)),
			CFrame = CFrame.new(hospitalX + offset.X, 0.33, hospitalZ + offset.Y),
			Color = Color3.fromRGB(90, 18, 18),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	----------------------------------------------------------------
	-- RANDOM TOWN: 15 extra buildings placed fresh every server
	----------------------------------------------------------------
	local blockers = {
		{ minX = -76, maxX = 76, minZ = -116, maxZ = -18 },
		{ minX = -372, maxX = -258, minZ = 14, maxZ = 106 },
		{ minX = -278, maxX = -236, minZ = -58, maxZ = -12 },
		{ minX = 22, maxX = 74, minZ = 280, maxZ = 320 },
		{ minX = -178, maxX = -142, minZ = 220, maxZ = 270 },
		{ minX = 4, maxX = 32, minZ = -34, maxZ = -6 },
		{ minX = 5, maxX = 97, minZ = 37, maxZ = 53 },
		{ minX = -101, maxX = -5, minZ = 7, maxZ = 23 },
		{ minX = 5, maxX = 123, minZ = 147, maxZ = 163 },
		{ minX = -203, maxX = -187, minZ = 114, maxZ = 142 },
		{ minX = 4, maxX = 166, minZ = 227, maxZ = 243 },
		{ minX = -152, maxX = -5, minZ = 247, maxZ = 263 },
		{ minX = -254, maxX = -61, minZ = -112, maxZ = -96 },
		{ minX = 5, maxX = 42, minZ = 292, maxZ = 308 },
		{ minX = -10, maxX = 10, minZ = -244, maxZ = -104 },
		{ minX = -14, maxX = 14, minZ = 86, maxZ = 114 },
		{ minX = -14, maxX = 14, minZ = 156, maxZ = 184 },
		{ minX = -114, maxX = -86, minZ = 66, maxZ = 94 },
		{ minX = 86, maxX = 114, minZ = 66, maxZ = 94 },
		{ minX = -164, maxX = -136, minZ = -34, maxZ = -6 },
		{ minX = 136, maxX = 164, minZ = -34, maxZ = -6 },
		{ minX = -104, maxX = -76, minZ = -154, maxZ = -126 },
		{ minX = 76, maxX = 104, minZ = -154, maxZ = -126 },
		{ minX = -214, maxX = -186, minZ = -74, maxZ = -46 },
		{ minX = 186, maxX = 214, minZ = -74, maxZ = -46 },
		{ minX = -64, maxX = -36, minZ = 186, maxZ = 214 },
	}
	for _, box in ipairs(State.buildings) do
		table.insert(blockers, {
			minX = box.minX - 8, maxX = box.maxX + 8,
			minZ = box.minZ - 8, maxZ = box.maxZ + 8,
		})
	end

	local placedRects = {}
	local function overlaps(a, b)
		return a.minX < b.maxX and a.maxX > b.minX and a.minZ < b.maxZ and a.maxZ > b.minZ
	end

	local function findSpot(width, depth)
		for _ = 1, 500 do
			local cx = math.random(-415, 415)
			local cz = math.random(-415, 415)
			local rect = {
				minX = cx - width * 0.5 - 9,
				maxX = cx + width * 0.5 + 9,
				minZ = cz - depth * 0.5 - 9,
				maxZ = cz + depth * 0.5 + 9,
			}
			if rect.minX > -480 and rect.maxX < 480 and rect.minZ > -480 and rect.maxZ < 480
				and not (rect.maxX > -22 and rect.minX < 22)
				and not (rect.maxZ > 96 and rect.minZ < 124) then
				local blocked = false
				for _, box in ipairs(blockers) do
					if overlaps(rect, box) then
						blocked = true
						break
					end
				end
				if not blocked then
					for _, box in ipairs(placedRects) do
						if overlaps(rect, box) then
							blocked = true
							break
						end
					end
				end
				if not blocked then
					table.insert(placedRects, rect)
					return cx, cz
				end
			end
		end
		return nil, nil
	end

	for index, def in ipairs(NEW_TOWN) do
		local cx, cz = findSpot(def.w, def.d)
		if not cx then
			local lot = FALLBACK_LOTS[index] or FALLBACK_LOTS[1]
			cx, cz = lot[1], lot[2]
			table.insert(placedRects, {
				minX = cx - def.w * 0.5 - 9, maxX = cx + def.w * 0.5 + 9,
				minZ = cz - def.d * 0.5 - 9, maxZ = cz + def.d * 0.5 + 9,
			})
		end
		def.place(cx, cz)
	end

	-- map sign outside the gate
	newPart({
		Name = "MapSignPost",
		Size = Vector3.new(0.5, 5, 0.5),
		CFrame = CFrame.new(18, 2.5, -20),
		Color = Color3.fromRGB(70, 52, 36),
		Material = Enum.Material.Wood,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	makeSign("TOWN CHANGES EVERY SERVER - FOLLOW THE GLOWING SIGNS\nHOSPITAL SOUTH - CHECKPOINT FAR NORTH", Vector3.new(18, 5.6, -20), 16)
	local mapLight = newPart({
		Name = "MapSignLamp",
		Size = Vector3.new(1, 0.6, 0.4),
		CFrame = CFrame.new(18, 6.8, -20),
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
	-- RANDOM NATURE
	----------------------------------------------------------------
	local natureRects = {}
	local function findNatureSpot(size)
		for _ = 1, 100 do
			local x = math.random(-465, 465)
			local z = math.random(-465, 465)
			local rect = {
				minX = x - size, maxX = x + size,
				minZ = z - size, maxZ = z + size,
			}
			if rect.maxX > -22 and rect.minX < 22 then
				continue
			end
			if rect.maxZ > 96 and rect.minZ < 124 then
				continue
			end
			local blocked = false
			for _, box in ipairs(blockers) do
				if overlaps(rect, box) then
					blocked = true
					break
				end
			end
			if not blocked then
				for _, box in ipairs(placedRects) do
					if overlaps(rect, box) then
						blocked = true
						break
					end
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

	for _ = 1, 38 do
		local x, z = findNatureSpot(4)
		if x then
			makeTree(x, z)
		end
	end
	for _ = 1, 22 do
		local x, z = findNatureSpot(2.5)
		if x then
			makeBush(x, z)
		end
	end
	for _ = 1, 16 do
		local x, z = findNatureSpot(3)
		if x then
			makeRock(x, z)
		end
	end

	-- lake
	newPart({
		Name = "Lake",
		Size = Vector3.new(100, 0.25, 80),
		CFrame = CFrame.new(-315, 0.12, 60),
		Color = Color3.fromRGB(42, 76, 96),
		Material = Enum.Material.Glass,
		Transparency = 0.2,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	----------------------------------------------------------------
	-- ZOMBIE SPAWNS
	----------------------------------------------------------------
	State.spawnPoints = {
		Vector3.new(0, 0, 100),
		Vector3.new(0, 0, 170),
		Vector3.new(-100, 0, 80),
		Vector3.new(100, 0, 80),
		Vector3.new(-150, 0, -20),
		Vector3.new(150, 0, -20),
		Vector3.new(-90, 0, -140),
		Vector3.new(90, 0, -140),
		Vector3.new(-200, 0, -60),
		Vector3.new(200, 0, -60),
		Vector3.new(-50, 0, 200),
	}
end

----------------------------------------------------------------
-- PLAYERS
----------------------------------------------------------------
local function applyPermanentStats(player, humanoid)
	if not humanoid then
		return
	end
	local permanentHealth = (State.permHealth[player] or 0) * 25
	local runHealth = (State.hpLevel[player] or 0) * 25
	humanoid.MaxHealth = 100 + permanentHealth + runHealth
	humanoid.Health = humanoid.MaxHealth
	humanoid.WalkSpeed = 16 + (State.permSpeed[player] or 0) * 2
	State.maxSlots[player] = 2 + (State.permSlots[player] or 0)
end

local function onCharacterAdded(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		applyPermanentStats(player, humanoid)
		humanoid.Died:Connect(function()
			if State.survivalStart[player] then
				State.bestSurvival[player] = math.max(
					State.bestSurvival[player] or 0,
					os.clock() - State.survivalStart[player]
				)
			end
			State.survivalStart[player] = nil
			if State.lobbySpawn then
				player.RespawnLocation = State.lobbySpawn
			end
		end)
	end
	if State.flashlight[player] then
		attachFlashlight(player)
	end

	State.loadout[player] = State.loadout[player] or { "pistol" }
	if #State.loadout[player] == 0 then
		State.loadout[player] = { "pistol" }
	end
	if not State.weapon[player] or not loadoutHas(State.loadout[player], State.weapon[player]) then
		State.weapon[player] = bestCarried(State.loadout[player])
	end
	equipWeapon(player, State.weapon[player])

	if State.lobbySpawn and player.RespawnLocation == State.lobbySpawn then
		State.survivalStart[player] = nil
		task.delay(0.5, function()
			showMessage(player, "YOU DIED - SPIN FOR A SKIN OR RETURN TO TOWN", 4)
		end)
	elseif not State.survivalStart[player] then
		State.survivalStart[player] = os.clock()
	end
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
	State.maxSlots[player] = 2 + (State.permSlots[player] or 0)

	player.CameraMode = Enum.CameraMode.LockFirstPerson
	if State.baseSpawn then
		player.RespawnLocation = State.baseSpawn
	end

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character)
	end

	makeHUD(player)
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
	local steps = math.floor(maxSurvivalSeconds() / CONFIG.ambientGrowthInterval)
	return math.min(CONFIG.hordeSafetyLimit, CONFIG.ambientStart + steps * CONFIG.ambientGrowthAmount)
end

local function interiorTargetFor(building)
	local maxTarget = building.population or CONFIG.interiorPerBuilding
	local steps = math.floor(maxSurvivalSeconds() / CONFIG.interiorGrowthInterval)
	return math.min(maxTarget, CONFIG.interiorStart + steps)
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
			if not zombie.dead and zombie.kind == "ambient" and not zombie.isBoss then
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
				for _ = 1, math.min(CONFIG.ambientSpawnGroup, missing) do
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
				elseif nearest <= CONFIG.interiorActivateRange and not State.hordePopulated[building] then
					local target = interiorTargetFor(building)
					local want = target - alive
					if want > 0 then
						local spawned = spawnInteriorBatch(building, want)
						if spawned > 0 then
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
			if State.totalKills >= State.nextEndlessBoss then
				State.nextEndlessBoss += 2000
				spawnBoss("boss3")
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
								humanoid:TakeDamage(CONFIG.poisonDamage)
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

local savePlayer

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

	local data = {
		coins = stats.Coins.Value,
		bestSurvival = State.bestSurvival[player] or 0,
		ownedSkins = skins,
		skin = State.skin[player],
		flashlight = State.flashlight[player] == true,
		permSpeed = State.permSpeed[player] or 0,
		permHealth = State.permHealth[player] or 0,
		permSlots = State.permSlots[player] or 0,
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
		State.maxSlots[player] = 2 + (State.permSlots[player] or 0)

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
		end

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
		notify(player, "TYPE A USERNAME")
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
	ClockTime = 14,
	Brightness = 3,
	Ambient = Color3.fromRGB(110, 120, 140),
	OutdoorAmbient = Color3.fromRGB(140, 150, 170),
	FogColor = Color3.fromRGB(170, 190, 210),
	FogStart = 200,
	FogEnd = 1000,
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

local function tweenLighting(settings, isNight)
	for property, value in pairs(settings) do
		TweenService:Create(Lighting, TweenInfo.new(8, Enum.EasingStyle.Sine), { [property] = value }):Play()
	end
	if State.atmosphere then
		TweenService:Create(State.atmosphere, TweenInfo.new(8, Enum.EasingStyle.Sine), {
			Density = isNight and 0.45 or 0.28,
			Haze = isNight and 2.2 or 1.4,
		}):Play()
	end
end

local function startDayNight()
	State.dayNumber = 1

	local function applyPhase(phase)
		State.phase = phase
		local isNight = phase == "night"
		State.phaseEndsAt = os.clock() + (isNight and NIGHT_LENGTH or DAY_LENGTH)
		tweenLighting(isNight and NIGHT_LIGHTING or DAY_LIGHTING, isNight)
		if isNight then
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
-- BOOT
----------------------------------------------------------------
buildWorld()
buildLobby()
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
swapEvent.OnServerEvent:Connect(cycleWeapon)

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
	end
end)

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
	State.permSpeed[player] = nil
	State.permHealth[player] = nil
	State.permSlots[player] = nil
	State.maxSlots[player] = nil
	State.saveDisabled[player] = nil
end)

task.spawn(function()
	while true do
		updateHUD()
		task.wait(0.2)
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		updateLeaderboards()
	end
end)

task.spawn(startSurvival)

RunService.Heartbeat:Connect(function(delta)
	local now = os.clock()

	if State.spinDisplay then
		local display = State.spinDisplay
		display.model:PivotTo(CFrame.new(display.position) * CFrame.Angles(0, now * 1.6, 0))
	end

	for _, light in ipairs(State.fireLights) do
		local base = light:GetAttribute("BaseBrightness") or 2.2
		light.Brightness = base + math.noise(now * 2.5) * 0.45
	end

	-- turrets
	for _, turret in ipairs(State.turrets) do
		if now >= turret.retargetAt then
			turret.retargetAt = now + 0.15
			local best = nil
			local bestDistance = nil
			local range = turretRange()
			for _, zombie in ipairs(State.zombies) do
				if not zombie.dead and zombie.kind ~= "interior" then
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
				damageZombie(target, turretDamage(), turret.owner)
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
				damageZombie(zombie, wireContactDamage(), wire.owner)
				if zombie.dead then
					table.remove(State.zombies, index)
					continue
				end
			end
		end

		local targetPlayer = nil
		local targetDistance = nil
		local aggroRange = zombie.isBoss and 200
			or (zombie.kind == "interior" and 30 or CONFIG.zombieAggroRange)
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root then
				local hidden = zombie.kind ~= "interior"
					and ((State.wallAlive and insideBase(root.Position)) or insideBuilding(root.Position))
				if not hidden then
					local distance = (root.Position - position).Magnitude
					if distance < aggroRange and (not targetDistance or distance < targetDistance) then
						targetPlayer = player
						targetDistance = distance
					end
				end
			end
		end

		local targetPoint = nil
		local targetKind = nil
		local targetWire = nil

		if targetPlayer then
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
		else
			local point, structureDistance, kind, wire = nearestStructure(position)
			if point and structureDistance < 95 then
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
			firePoisonBall(zombie, targetPlayer)
		end

		local flat = Vector3.new(targetPoint.X - position.X, 0, targetPoint.Z - position.Z)
		local distance = flat.Magnitude

		if targetKind == "wire" and targetWire and not targetWire.dead and distance < 3.5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				damageWire(targetWire, zombie.structureDamage or CONFIG.zombieWireDamage)
			end
		elseif targetKind == "wall" and State.wallAlive and distance < 3.5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				damageWall(zombie.structureDamage or CONFIG.zombieWallDamage)
			end
		elseif targetKind == "player" and distance < 5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				local targetCharacter = targetPlayer.Character
				local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
				local canHit = true
				if zombie.kind == "interior" and targetCharacter then
					local root = targetCharacter:FindFirstChild("HumanoidRootPart")
					local b = zombie.building
					canHit = root ~= nil
						and root.Position.X > b.minX - 1 and root.Position.X < b.maxX + 1
						and root.Position.Z > b.minZ - 1 and root.Position.Z < b.maxZ + 1
				end
				if canHit and targetHumanoid and targetHumanoid.Health > 0 then
					targetHumanoid:TakeDamage(zombie.damage)
				end
			end
		elseif distance > 0.5 then
			local direction = flat.Unit
			local moveSpeed = zombie.speed
			if zombie.variant == "sprinter" and targetKind == "player" then
				if now >= (zombie.nextSprint or 0) then
					zombie.sprintUntil = now + 1.8
					zombie.nextSprint = now + 5
				end
				if now < (zombie.sprintUntil or 0) then
					moveSpeed = zombie.sprintSpeed or CONFIG.sprinterBurstSpeed
				end
			end
			local step = math.min(moveSpeed * delta, distance)

			if zombie.kind == "interior" then
				local b = zombie.building
				local newX = math.clamp(position.X + direction.X * step, b.innerMinX + 0.8, b.innerMaxX - 0.8)
				local newZ = math.clamp(position.Z + direction.Z * step, b.innerMinZ + 0.8, b.innerMaxZ - 0.8)
				local bob = math.sin(now * 7 + zombie.bobSeed) * 0.1
				zombie.model:PivotTo(CFrame.lookAt(
					Vector3.new(newX, zombie.baseY + bob, newZ),
					Vector3.new(newX, zombie.baseY + bob, newZ) + direction
				))
			else
				local newPosition = nil
				local moveDirection = direction
				for _, angle in ipairs({ 0, 0.65, -0.65, 1.35, -1.35 }) do
					local candidateDirection = angle == 0 and direction or rotateFlat(direction, angle)
					local candidate = position + candidateDirection * step
					if not insideBuilding(candidate) then
						newPosition = candidate
						moveDirection = candidateDirection
						break
					end
				end

				if newPosition then
					local bob = math.sin(now * 7 + zombie.bobSeed) * 0.12
					zombie.model:PivotTo(CFrame.lookAt(
						Vector3.new(newPosition.X, zombie.baseY + bob, newPosition.Z),
						Vector3.new(newPosition.X, zombie.baseY + bob, newPosition.Z) + moveDirection
					))
				end
			end
		end
	end
end)
