--[[
	ZOMBIE WAVE DEFENSE
	One server script that builds the whole game, then runs it.

	Progression: kill zombies -> earn coins -> buy better guns (up to the RPG),
	build auto-turrets, lay barbed wire, and hold the barricade.
	Everything worth tuning lives in CONFIG / WEAPONS / WIRE_SLOTS below.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

Players.RespawnTime = 4
Players.CharacterAutoLoads = true

----------------------------------------------------------------
-- CONFIG
----------------------------------------------------------------
local CONFIG = {
	startingCoins = 100,
	coinsPerKill = 8,
	waveBonusBase = 15,
	waveBonusPerWave = 4,

	firstWaveDelay = 10,
	betweenWaves = 10,
	spawnInterval = 1.05,
	spawnIntervalMin = 0.4,

	baseZombieHP = 30,
	zombieHPPerWave = 9,
	baseZombieSpeed = 6,
	zombieSpeedPerWave = 0.3,
	maxZombieSpeed = 13,
	maxZombiesAlive = 30,
	zombieDamage = 14,
	zombieWallDamage = 4,
	zombieWireDamage = 8,

	wallMaxHP = 1000,
	wallRepairPerWave = 120,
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
}

----------------------------------------------------------------
-- CONTENT
----------------------------------------------------------------
local WEAPONS = {
	{
		id = "pistol",
		name = "PISTOL",
		cost = 0,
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
		cost = 150,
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
		cost = 300,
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
		cost = 500,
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
		cost = 900,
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
		cost = 2000,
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
	wave = 0,
	phase = "prepare",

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

	owned = {},
	weapon = {},
	damageLevel = {},
	fireLevel = {},
	hpLevel = {},
	shotCooldown = {},
	buyCooldown = {},

	wireSign = nil,
	turretSign = nil,
	hud = {},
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
	hint.Text = "COINS COME FROM KILLS  -  SPEND THEM ON THE GLOWING PADS"

	State.hud[player] = {
		gui = gui,
		wave = wave,
		info = info,
		wall = wall,
		hp = hp,
		wire = wire,
		coins = coins,
		weapon = weaponLabel,
		message = message,
		messageToken = 0,
	}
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
			if State.phase == "prepare" then
				hud.wave.Text = "GET READY"
				hud.info.Text = "THE HORDE ARRIVES SOON"
			elseif State.phase == "cleared" then
				hud.wave.Text = "WAVE " .. State.wave .. " CLEARED"
				hud.info.Text = "BUY GUNS, TURRETS, WIRE AND UPGRADES"
			else
				hud.wave.Text = "WAVE " .. State.wave
				hud.info.Text = "ZOMBIES LEFT: " .. alive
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

local function notify(player, text)
	showMessage(player, text, 1.6)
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
local function buildZombieModel()
	local model = Instance.new("Model")
	model.Name = "Zombie"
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

	local torso = add("Torso", Vector3.new(1.8, 1.8, 0.9), Vector3.new(0, 0, 0), ZOMBIE_TORSO)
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

local function coinPopup(position, amount)
	local anchor = newPart({
		Name = "CoinPopup",
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position + Vector3.new(0, 2.5, 0)),
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(90, 34)
	billboard.AlwaysOnTop = true
	billboard.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = GOLD
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.2
	label.Text = "+" .. amount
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

local function killZombie(zombie, player)
	if zombie.dead then
		return
	end
	zombie.dead = true
	local position = zombie.model:GetPivot().Position
	State.zombieByModel[zombie.model] = nil
	popEffect(position)
	zombie.model:Destroy()

	if player and player.Parent then
		local stats = getStats(player)
		if stats then
			stats.Coins.Value += CONFIG.coinsPerKill
			stats.Kills.Value += 1
			coinPopup(position, CONFIG.coinsPerKill)
		end
	end
end

local function damageZombie(zombie, amount, player)
	if zombie.dead then
		return
	end
	zombie.hp -= amount
	flashZombie(zombie)
	if zombie.hp <= 0 then
		killZombie(zombie, player)
	end
end

local function spawnZombie()
	if countAliveZombies() >= CONFIG.maxZombiesAlive then
		return
	end

	local base = State.spawnPoints[math.random(#State.spawnPoints)]
	local spawnX = math.clamp(base.X + math.random(-14, 14), -112, 112)
	local spawnZ = math.clamp(base.Z + math.random(-10, 10), -25, 112)

	local maxHP = CONFIG.baseZombieHP + State.wave * CONFIG.zombieHPPerWave
	local speed = math.min(CONFIG.maxZombieSpeed, CONFIG.baseZombieSpeed + State.wave * CONFIG.zombieSpeedPerWave)

	local model, torso, parts, colors = buildZombieModel()
	model.Parent = workspace
	model:PivotTo(CFrame.new(spawnX, 2.6, spawnZ))

	local zombie = {
		model = model,
		torso = torso,
		parts = parts,
		colors = colors,
		hp = maxHP,
		maxHP = maxHP,
		speed = speed,
		lastAttack = 0,
		wireTick = 0,
		bobSeed = math.random() * 100,
		dead = false,
	}
	table.insert(State.zombies, zombie)
	State.zombieByModel[model] = zombie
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

	newPart({
		Name = "Handle",
		Size = weapon.handleSize,
		Color = weapon.color,
		Material = Enum.Material.Metal,
		CanCollide = false,
		Massless = true,
		Anchored = false,
		CastShadow = true,
	}, tool)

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

local function buyWeapon(player, weaponId)
	local weapon = WEAPON_BY_ID[weaponId]
	if not weapon then
		return
	end
	State.owned[player] = State.owned[player] or {}

	if State.owned[player][weaponId] then
		State.weapon[player] = weaponId
		equipWeapon(player, weaponId)
		notify(player, weapon.name .. " EQUIPPED")
		return
	end

	if tryCharge(player, weapon.cost) then
		State.owned[player][weaponId] = true
		State.weapon[player] = weaponId
		equipWeapon(player, weaponId)
		notify(player, weapon.name .. " UNLOCKED")
	end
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
-- MAP
----------------------------------------------------------------
local function buildWorld()
	for _, child in ipairs(workspace:GetChildren()) do
		if child.Name == "Baseplate" or child:IsA("SpawnLocation") then
			child:Destroy()
		end
	end

	Lighting.ClockTime = 19
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(62, 66, 82)
	Lighting.OutdoorAmbient = Color3.fromRGB(82, 88, 112)
	Lighting.FogColor = Color3.fromRGB(22, 26, 38)
	Lighting.FogStart = 80
	Lighting.FogEnd = 380
	Lighting.GlobalShadows = true

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.32
	atmosphere.Offset = 0.2
	atmosphere.Color = Color3.fromRGB(70, 80, 100)
	atmosphere.Decay = Color3.fromRGB(30, 36, 52)
	atmosphere.Glare = 0.15
	atmosphere.Haze = 1.6
	atmosphere.Parent = Lighting

	newPart({
		Name = "Ground",
		Size = Vector3.new(240, 2, 240),
		CFrame = CFrame.new(0, -1, 0),
		Color = Color3.fromRGB(32, 40, 34),
		Material = Enum.Material.Grass,
	}, workspace)

	newPart({
		Name = "DirtPath",
		Size = Vector3.new(16, 0.16, 132),
		CFrame = CFrame.new(0, 0.08, 28),
		Color = Color3.fromRGB(62, 54, 40),
		Material = Enum.Material.Sand,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local borderSpecs = {
		{ size = Vector3.new(240, 26, 4), position = Vector3.new(0, 13, -118) },
		{ size = Vector3.new(240, 26, 4), position = Vector3.new(0, 13, 118) },
		{ size = Vector3.new(4, 26, 240), position = Vector3.new(-118, 13, 0) },
		{ size = Vector3.new(4, 26, 240), position = Vector3.new(118, 13, 0) },
	}
	for _, spec in ipairs(borderSpecs) do
		newPart({
			Name = "ForestWall",
			Size = spec.size,
			CFrame = CFrame.new(spec.position),
			Color = Color3.fromRGB(20, 28, 22),
			Material = Enum.Material.Grass,
		}, workspace)
	end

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

	-- gate sign above the barricade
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
	local signBoard = newPart({
		Name = "FortSign",
		Size = Vector3.new(18, 3.4, 0.5),
		CFrame = CFrame.new(0, 6.6, -35),
		Color = Color3.fromRGB(52, 38, 26),
		Material = Enum.Material.WoodPlanks,
		CanCollide = false,
		CanQuery = false,
	}, workspace)
	local signGui = Instance.new("BillboardGui")
	signGui.Size = UDim2.fromOffset(320, 64)
	signGui.AlwaysOnTop = true
	signGui.MaxDistance = 220
	signGui.Parent = signBoard
	local signLabel = Instance.new("TextLabel")
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.BackgroundTransparency = 1
	signLabel.Font = Enum.Font.GothamBlack
	signLabel.TextScaled = true
	signLabel.TextColor3 = Color3.fromRGB(255, 226, 160)
	signLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	signLabel.TextStrokeTransparency = 0.2
	signLabel.Text = "FORT ZOMBIE"
	signLabel.Parent = signGui
	local signLimit = Instance.new("UITextSizeConstraint")
	signLimit.MaxTextSize = 38
	signLimit.Parent = signLabel

	-- crates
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

	-- barrels
	for _, spot in ipairs({
		Vector3.new(-31, 0, -47),
		Vector3.new(33, 0, -44),
		Vector3.new(-6, 0, -76),
		Vector3.new(27, 0, -65),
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

	-- sandbag cover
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

	-- campfire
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

	-- wall torches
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

	-- lanterns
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
		local lamp = newPart({
			Name = "Lantern",
			Size = Vector3.new(1.4, 1.8, 1.4),
			CFrame = CFrame.new(x, 9.6, -48),
			Color = Color3.fromRGB(255, 210, 130),
			Material = Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		local lampLight = Instance.new("PointLight")
		lampLight.Brightness = 1.6
		lampLight.Range = 34
		lampLight.Color = Color3.fromRGB(255, 200, 140)
		lampLight.Parent = lamp
	end

	-- watchtower
	for _, offset in ipairs({
		Vector2.new(-4.2, -4.2),
		Vector2.new(4.2, -4.2),
		Vector2.new(-4.2, 4.2),
		Vector2.new(4.2, 4.2),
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
	newPart({
		Name = "TowerLamp",
		Size = Vector3.new(1, 1.2, 1),
		CFrame = CFrame.new(4, 9.4, -101),
		Color = Color3.fromRGB(255, 210, 130),
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	-- extra trees
	local treeSpots = {
		Vector3.new(-86, 0, 46), Vector3.new(-64, 0, 74), Vector3.new(-38, 0, 108),
		Vector3.new(76, 0, 58), Vector3.new(92, 0, 22), Vector3.new(50, 0, 104),
		Vector3.new(-104, 0, -28), Vector3.new(100, 0, -52), Vector3.new(-72, 0, 24),
		Vector3.new(-108, 0, 88), Vector3.new(106, 0, 96), Vector3.new(64, 0, 112),
		Vector3.new(-96, 0, 104), Vector3.new(108, 0, 12), Vector3.new(-112, 0, 30),
	}
	for _, spot in ipairs(treeSpots) do
		local height = math.random(9, 16)
		newPart({
			Name = "DeadTree",
			Size = Vector3.new(1.1, height, 1.1),
			CFrame = CFrame.new(spot.X, height * 0.5, spot.Z)
				* CFrame.Angles(math.rad(math.random(-6, 6)), math.random() * math.pi, math.rad(math.random(-6, 6))),
			Color = Color3.fromRGB(48, 38, 30),
			Material = Enum.Material.Wood,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
		newPart({
			Name = "Branch",
			Size = Vector3.new(0.5, 4.5, 0.5),
			CFrame = CFrame.new(spot.X + 1.2, height - 2.4, spot.Z)
				* CFrame.Angles(0, 0, math.rad(math.random(20, 40))),
			Color = Color3.fromRGB(48, 38, 30),
			Material = Enum.Material.Wood,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	-- bushes
	for _, spot in ipairs({
		Vector3.new(-74, 0, 60), Vector3.new(-55, 0, 86), Vector3.new(62, 0, 72),
		Vector3.new(86, 0, 42), Vector3.new(-90, 0, 8), Vector3.new(98, 0, -30),
		Vector3.new(-60, 0, 30), Vector3.new(40, 0, 96), Vector3.new(-20, 0, 84),
		Vector3.new(74, 0, 100),
	}) do
		newPart({
			Name = "Bush",
			Size = Vector3.new(math.random(3, 5), math.random(1.5, 3), math.random(3, 5)),
			CFrame = CFrame.new(spot.X, 0.8, spot.Z),
			Color = Color3.fromRGB(34, 62, 38),
			Material = Enum.Material.Grass,
			CanCollide = false,
			CanQuery = false,
		}, workspace)
	end

	-- pond
	newPart({
		Name = "Pond",
		Size = Vector3.new(22, 0.2, 16),
		CFrame = CFrame.new(-94, 0.1, 76),
		Color = Color3.fromRGB(42, 76, 96),
		Material = Enum.Material.Glass,
		Transparency = 0.25,
		CanCollide = false,
		CanQuery = false,
	}, workspace)

	local rockSpots = {
		Vector3.new(-54, 0, 64), Vector3.new(34, 0, 88), Vector3.new(88, 0, -12),
		Vector3.new(-94, 0, 6), Vector3.new(12, 0, 110), Vector3.new(-110, 0, 66),
		Vector3.new(-104, 0, 84), Vector3.new(82, 0, 34),
	}
	for _, spot in ipairs(rockSpots) do
		newPart({
			Name = "Rock",
			Size = Vector3.new(math.random(3, 5), math.random(2, 3), math.random(3, 5)),
			CFrame = CFrame.new(spot.X, 0.8, spot.Z),
			Color = Color3.fromRGB(78, 80, 82),
			Material = Enum.Material.Slate,
			CanCollide = true,
		}, workspace)
	end

	State.spawnPoints = {
		Vector3.new(0, 0, 95),
		Vector3.new(-70, 0, 92),
		Vector3.new(70, 0, 92),
		Vector3.new(-104, 0, 50),
		Vector3.new(104, 0, 50),
		Vector3.new(-104, 0, -10),
		Vector3.new(104, 0, -10),
		Vector3.new(-85, 0, 104),
		Vector3.new(85, 0, 104),
		Vector3.new(0, 0, 70),
	}
end

----------------------------------------------------------------
-- PLAYERS
----------------------------------------------------------------
local function onCharacterAdded(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		local bonus = (State.hpLevel[player] or 0) * 25
		humanoid.MaxHealth = 100 + bonus
		humanoid.Health = 100 + bonus
	end
	State.weapon[player] = State.weapon[player] or "pistol"
	equipWeapon(player, State.weapon[player])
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

	local wave = Instance.new("IntValue")
	wave.Name = "Wave"
	wave.Value = State.wave
	wave.Parent = leaderstats

	leaderstats.Parent = player

	player.CameraMode = Enum.CameraMode.LockFirstPerson

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character)
	end

	makeHUD(player)
	showMessage(player, "DEFEND THE BASE", 3)
end

----------------------------------------------------------------
-- ROUNDS
----------------------------------------------------------------
local function startWaves()
	task.wait(4)
	announce("DEFEND THE BASE!")
	task.wait(CONFIG.firstWaveDelay)

	while true do
		while #Players:GetPlayers() == 0 do
			task.wait(2)
		end

		State.wave += 1
		State.phase = "wave"
		for _, player in ipairs(Players:GetPlayers()) do
			local stats = getStats(player)
			if stats then
				stats.Wave.Value = State.wave
			end
		end
		announce("WAVE " .. State.wave .. " INCOMING")
		task.wait(3)

		local total = math.min(32, 3 + State.wave * 2)
		local interval = math.max(CONFIG.spawnIntervalMin, CONFIG.spawnInterval - State.wave * 0.05)
		for _ = 1, total do
			spawnZombie()
			task.wait(interval)
		end

		while countAliveZombies() > 0 do
			task.wait(0.4)
		end

		local bonus = CONFIG.waveBonusBase + State.wave * CONFIG.waveBonusPerWave
		for _, player in ipairs(Players:GetPlayers()) do
			local stats = getStats(player)
			if stats then
				stats.Coins.Value += bonus
			end
		end

		State.wallHP = math.min(State.wallMaxHP, State.wallHP + CONFIG.wallRepairPerWave)
		refreshBarrier()
		State.phase = "cleared"
		announce("WAVE " .. State.wave .. " CLEARED  -  +" .. bonus .. " COINS")
		task.wait(CONFIG.betweenWaves)
		State.phase = "prepare"
	end
end

----------------------------------------------------------------
-- BOOT
----------------------------------------------------------------
buildWorld()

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

local smgPad = makePad(Vector3.new(-40, 0.3, -80), Color3.fromRGB(90, 205, 210), function(player)
	buyWeapon(player, "smg")
end)
smgPad.title.Text = "SMG"
smgPad.price.Text = WEAPON_BY_ID.smg.cost .. " COINS"
smgPad.blurb.Text = "Fast, low damage"

local riflePad = makePad(Vector3.new(-20, 0.3, -80), Color3.fromRGB(150, 130, 240), function(player)
	buyWeapon(player, "rifle")
end)
riflePad.title.Text = "BATTLE RIFLE"
riflePad.price.Text = WEAPON_BY_ID.rifle.cost .. " COINS"
riflePad.blurb.Text = "Hard hits, medium speed"

local shotgunPad = makePad(Vector3.new(0, 0.3, -80), Color3.fromRGB(240, 130, 90), function(player)
	buyWeapon(player, "shotgun")
end)
shotgunPad.title.Text = "SHOTGUN"
shotgunPad.price.Text = WEAPON_BY_ID.shotgun.cost .. " COINS"
shotgunPad.blurb.Text = "8 pellets per blast"

local minigunPad = makePad(Vector3.new(20, 0.3, -80), Color3.fromRGB(230, 90, 140), function(player)
	buyWeapon(player, "minigun")
end)
minigunPad.title.Text = "MINIGUN"
minigunPad.price.Text = WEAPON_BY_ID.minigun.cost .. " COINS"
minigunPad.blurb.Text = "Endgame bullet hose"

local rpgPad = makePad(Vector3.new(40, 0.3, -80), Color3.fromRGB(160, 210, 90), function(player)
	buyWeapon(player, "rpg")
end)
rpgPad.title.Text = "RPG"
rpgPad.price.Text = WEAPON_BY_ID.rpg.cost .. " COINS"
rpgPad.blurb.Text = "Explosions. Final gun."

State.wireSign = makePad(Vector3.new(-48, 0.3, -88), Color3.fromRGB(190, 190, 200), buyWire)
refreshWireSign()

State.turretSign = makePad(Vector3.new(48, 0.3, -88), Color3.fromRGB(255, 120, 80), buyTurret)
refreshTurretSign()

local shootEvent = Instance.new("RemoteEvent")
shootEvent.Name = "Shoot"
shootEvent.Parent = ReplicatedStorage
shootEvent.OnServerEvent:Connect(shoot)

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
	State.hud[player] = nil
	State.shotCooldown[player] = nil
	State.damageLevel[player] = nil
	State.fireLevel[player] = nil
	State.hpLevel[player] = nil
	State.buyCooldown[player] = nil
	State.owned[player] = nil
	State.weapon[player] = nil
end)

task.spawn(function()
	while true do
		updateHUD()
		task.wait(0.2)
	end
end)

task.spawn(startWaves)

RunService.Heartbeat:Connect(function(delta)
	local now = os.clock()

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
				if not zombie.dead then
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

		-- barbed wire contact damage
		if now >= zombie.wireTick then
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
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root then
				local hiddenBehindWall = State.wallAlive and insideBase(root.Position)
				if not hiddenBehindWall then
					local distance = (root.Position - position).Magnitude
					if distance < 20 and (not targetDistance or distance < targetDistance) then
						targetPlayer = player
						targetDistance = distance
					end
				end
			end
		end

		local targetPoint
		local targetKind
		local targetWire = nil
		if targetPlayer then
			targetPoint = targetPlayer.Character.HumanoidRootPart.Position
			targetKind = "player"
		else
			local point, _, kind, wire = nearestStructure(position)
			if point then
				targetPoint = point
				targetKind = kind
				targetWire = wire
			else
				targetPoint = Vector3.new(0, 2.6, -62)
				targetKind = "wander"
			end
		end

		local flat = Vector3.new(targetPoint.X - position.X, 0, targetPoint.Z - position.Z)
		local distance = flat.Magnitude

		if targetKind == "wire" and targetWire and not targetWire.dead and distance < 3.5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				damageWire(targetWire, CONFIG.zombieWireDamage)
			end
		elseif targetKind == "wall" and State.wallAlive and distance < 3.5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				damageWall(CONFIG.zombieWallDamage)
			end
		elseif targetKind == "player" and distance < 5 then
			if now - zombie.lastAttack > 1.2 then
				zombie.lastAttack = now
				local targetCharacter = targetPlayer.Character
				local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
				if targetHumanoid and targetHumanoid.Health > 0 then
					targetHumanoid:TakeDamage(CONFIG.zombieDamage)
				end
			end
		elseif distance > 0.5 then
			local direction = flat.Unit
			local step = math.min(zombie.speed * delta, distance)
			local newPosition = position + direction * step
			local bob = math.sin(now * 7 + zombie.bobSeed) * 0.12
			zombie.model:PivotTo(CFrame.lookAt(
				Vector3.new(newPosition.X, 2.6 + bob, newPosition.Z),
				Vector3.new(newPosition.X, 2.6 + bob, newPosition.Z) + direction
			))
		end
	end
end)
