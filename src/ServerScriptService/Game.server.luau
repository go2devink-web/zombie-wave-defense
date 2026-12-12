--[[
	ZOMBIE WAVE DEFENSE
	One server script that builds the whole game, then runs it.

	The map, the zombies, the rifle, the upgrade pads and the HUD are all
	created at run time, so the place file only has to carry the scripts.
	Everything worth tuning lives in CONFIG below.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

Players.RespawnTime = 4
Players.CharacterAutoLoads = true

----------------------------------------------------------------
-- CONFIG: the knobs you'd actually want to turn
----------------------------------------------------------------
local CONFIG = {
	startingCoins = 60,
	coinsPerKill = 6,
	waveBonusBase = 12,
	waveBonusPerWave = 3,

	firstWaveDelay = 10,
	betweenWaves = 8,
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

	baseDamage = 18,
	baseCooldown = 0.28,
	cooldownStep = 0.03,
	minCooldown = 0.12,
	gunRange = 300,
	maxDamageLevel = 6,
	maxFireLevel = 4,
	maxHealthLevel = 4,

	wallMaxHP = 1000,
	wallRepairPerWave = 120,
	wallRepairAmount = 350,

	damageCost = 60,
	fireCost = 60,
	healthCost = 50,
	repairCost = 60,
}

local GOLD = Color3.fromRGB(255, 214, 110)
local WHITE = Color3.fromRGB(240, 240, 240)
local GREEN = Color3.fromRGB(110, 230, 130)
local YELLOW = Color3.fromRGB(250, 210, 90)
local RED = Color3.fromRGB(255, 95, 85)

local ZOMBIE_TORSO = Color3.fromRGB(92, 112, 82)
local ZOMBIE_SKIN = Color3.fromRGB(118, 138, 92)
local ZOMBIE_LEG = Color3.fromRGB(64, 76, 58)
local WOOD = Color3.fromRGB(104, 78, 50)

local State = {
	wave = 0,
	phase = "prepare",
	statusText = "DEFEND THE BASE",

	wallHP = CONFIG.wallMaxHP,
	wallAlive = true,

	zombies = {},
	zombieByModel = {},
	spawnPoints = {},
	barriers = {},
	fireLights = {},

	shotCooldown = {},
	damageLevel = {},
	fireLevel = {},
	hpLevel = {},
	buyCooldown = {},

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

local function cooldownFor(player)
	local level = State.fireLevel[player] or 0
	return math.max(CONFIG.minCooldown, CONFIG.baseCooldown - level * CONFIG.cooldownStep)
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

local function insideBase(position)
	return position.Z < -33 and position.Z > -105 and math.abs(position.X) < 62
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

	local coins = makeHUDLabel(
		gui, "Coins",
		UDim2.fromScale(0.985, 0.015), UDim2.new(0.26, 0, 0.05, 0),
		22, Enum.TextXAlignment.Right
	)
	coins.AnchorPoint = Vector2.new(1, 0)
	coins.TextColor3 = GOLD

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
	hint.Text = "AIM WITH THE CROSSHAIR  -  HOLD CLICK / TAP TO FIRE"

	State.hud[player] = {
		gui = gui,
		wave = wave,
		info = info,
		wall = wall,
		hp = hp,
		coins = coins,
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
	for player, hud in pairs(State.hud) do
		if player.Parent and hud.gui.Parent then
			if State.phase == "prepare" then
				hud.wave.Text = "GET READY"
				hud.info.Text = "THE HORDE ARRIVES SOON"
			elseif State.phase == "cleared" then
				hud.wave.Text = "WAVE " .. State.wave .. " CLEARED"
				hud.info.Text = "SPEND COINS AT THE GLOWING PADS"
			else
				hud.wave.Text = "WAVE " .. State.wave
				hud.info.Text = "ZOMBIES LEFT: " .. alive
			end

			if State.wallAlive then
				local fraction = math.clamp(State.wallHP / CONFIG.wallMaxHP, 0, 1)
				hud.wall.Text = string.format("WALL  %d / %d", math.max(0, math.ceil(State.wallHP)), CONFIG.wallMaxHP)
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

			local stats = getStats(player)
			hud.coins.Text = "COINS  " .. (stats and stats.Coins.Value or 0)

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

----------------------------------------------------------------
-- THE BARRICADE
----------------------------------------------------------------
local function refreshBarrier()
	local fraction = math.clamp(State.wallHP / CONFIG.wallMaxHP, 0, 1)
	for _, barrier in ipairs(State.barriers) do
		if State.wallAlive then
			barrier.Transparency = 0
			barrier.CanCollide = true
			barrier.CanQuery = true
			barrier.Color = WOOD:Lerp(Color3.fromRGB(150, 40, 30), 1 - fraction)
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
		bobSeed = math.random() * 100,
		dead = false,
	}
	table.insert(State.zombies, zombie)
	State.zombieByModel[model] = zombie
end

local function nearestBarrierPoint(position)
	local bestPoint = Vector3.new(0, 1.3, -35)
	local bestDistance = math.huge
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
		end
	end
	return bestPoint, bestDistance
end

----------------------------------------------------------------
-- THE RIFLE
----------------------------------------------------------------
local function fireTracer(from, to)
	local distance = (to - from).Magnitude
	if distance < 0.2 then
		return
	end
	local tracer = newPart({
		Name = "Tracer",
		Size = Vector3.new(0.12, 0.12, distance),
		CFrame = CFrame.lookAt(from + (to - from) * 0.5, to),
		Color = Color3.fromRGB(255, 232, 150),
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

local function giveGun(player, character)
	if character:FindFirstChild("Rifle") then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		humanoid = character:WaitForChild("Humanoid", 5)
	end
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Rifle"
	tool.RequiresHandle = true
	tool.CanBeDropped = false

	newPart({
		Name = "Handle",
		Size = Vector3.new(0.3, 0.3, 1.8),
		Color = Color3.fromRGB(48, 50, 58),
		Material = Enum.Material.Metal,
		CanCollide = false,
		Massless = true,
		Anchored = false,
		CastShadow = true,
	}, tool)

	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then
		tool.Parent = backpack
		if humanoid.Health > 0 then
			pcall(function()
				humanoid:EquipTool(tool)
			end)
		end
	else
		tool.Parent = character
	end
end

local function shoot(player, aimPoint)
	if typeof(aimPoint) ~= "Vector3" then
		return
	end
	local character = player.Character
	if not character or not character:FindFirstChild("Rifle") then
		return
	end
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid or humanoid.Health <= 0 then
		return
	end

	local now = os.clock()
	if now - (State.shotCooldown[player] or 0) < cooldownFor(player) then
		return
	end

	local offset = aimPoint - head.Position
	if offset.Magnitude < 0.1 or offset.Magnitude > 600 then
		return
	end

	State.shotCooldown[player] = now
	local direction = offset.Unit

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }

	local result = workspace:Raycast(head.Position, direction * CONFIG.gunRange, params)
	local hitPosition = result and result.Position or (head.Position + direction * CONFIG.gunRange)

	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		local zombie = model and State.zombieByModel[model]
		if zombie and not zombie.dead then
			local damage = CONFIG.baseDamage + (State.damageLevel[player] or 0) * 6
			damageZombie(zombie, damage, player)
		end
	end

	fireTracer(head.Position + direction * 2, hitPosition)
end

----------------------------------------------------------------
-- UPGRADE PADS
----------------------------------------------------------------
local SHOP_ITEMS = {
	repair = {
		name = "REPAIR WALL",
		blurb = "+" .. CONFIG.wallRepairAmount .. " HP - rebuilds if broken",
		cost = CONFIG.repairCost,
		color = Color3.fromRGB(70, 190, 100),
	},
	damage = {
		name = "DAMAGE +6",
		blurb = "More damage per shot",
		cost = CONFIG.damageCost,
		color = Color3.fromRGB(220, 85, 60),
	},
	fire = {
		name = "FIRE RATE",
		blurb = "Shoot faster",
		cost = CONFIG.fireCost,
		color = Color3.fromRGB(230, 170, 50),
	},
	health = {
		name = "MAX HEALTH +25",
		blurb = "Heals you on purchase",
		cost = CONFIG.healthCost,
		color = Color3.fromRGB(80, 145, 225),
	},
}

local function notify(player, text)
	showMessage(player, text, 1.6)
end

local function purchase(player, key)
	local stats = getStats(player)
	if not stats then
		return
	end
	local now = os.clock()
	if (State.buyCooldown[player] or 0) > now then
		return
	end
	State.buyCooldown[player] = now + 0.4

	local item = SHOP_ITEMS[key]
	if not item then
		return
	end
	if stats.Coins.Value < item.cost then
		notify(player, "NEED " .. item.cost .. " COINS")
		return
	end

	if key == "damage" and (State.damageLevel[player] or 0) >= CONFIG.maxDamageLevel then
		notify(player, "DAMAGE IS MAXED")
		return
	end
	if key == "fire" and (State.fireLevel[player] or 0) >= CONFIG.maxFireLevel then
		notify(player, "FIRE RATE IS MAXED")
		return
	end
	if key == "health" and (State.hpLevel[player] or 0) >= CONFIG.maxHealthLevel then
		notify(player, "HEALTH IS MAXED")
		return
	end
	if key == "repair" and State.wallAlive and State.wallHP >= CONFIG.wallMaxHP then
		notify(player, "WALL IS ALREADY FULL")
		return
	end

	stats.Coins.Value -= item.cost

	if key == "repair" then
		if not State.wallAlive then
			State.wallAlive = true
			State.wallHP = CONFIG.wallMaxHP
			refreshBarrier()
			announce("WALL REBUILT")
		else
			State.wallHP = math.min(CONFIG.wallMaxHP, State.wallHP + CONFIG.wallRepairAmount)
			refreshBarrier()
			notify(player, "WALL REPAIRED")
		end
	elseif key == "damage" then
		State.damageLevel[player] = (State.damageLevel[player] or 0) + 1
		notify(player, "DAMAGE LEVEL " .. (State.damageLevel[player] + 1))
	elseif key == "fire" then
		State.fireLevel[player] = (State.fireLevel[player] or 0) + 1
		notify(player, "FIRE RATE LEVEL " .. (State.fireLevel[player] + 1))
	elseif key == "health" then
		State.hpLevel[player] = (State.hpLevel[player] or 0) + 1
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.MaxHealth += 25
			humanoid.Health += 25
		end
		notify(player, "MAX HEALTH UP")
	end
end

local function makeShopPad(key, position)
	local item = SHOP_ITEMS[key]
	local pad = newPart({
		Name = "Shop_" .. key,
		Size = Vector3.new(7, 0.6, 7),
		CFrame = CFrame.new(position),
		Color = item.color,
		Material = Enum.Material.Neon,
		Transparency = 0.1,
		CanCollide = true,
	}, workspace)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Sign"
	billboard.Size = UDim2.fromOffset(210, 100)
	billboard.StudsOffset = Vector3.new(0, 3.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 80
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
	stroke.Color = item.color
	stroke.Thickness = 2
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -12, 0.46, 0)
	title.Position = UDim2.fromOffset(6, 6)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Text = item.name
	title.Parent = frame
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 22
	titleLimit.Parent = title

	local price = Instance.new("TextLabel")
	price.Size = UDim2.new(1, -12, 0.28, 0)
	price.Position = UDim2.new(0, 6, 0.44, 0)
	price.BackgroundTransparency = 1
	price.Font = Enum.Font.GothamBlack
	price.TextScaled = true
	price.TextColor3 = GOLD
	price.Text = item.cost .. " COINS"
	price.Parent = frame
	local priceLimit = Instance.new("UITextSizeConstraint")
	priceLimit.MaxTextSize = 20
	priceLimit.Parent = price

	local blurb = Instance.new("TextLabel")
	blurb.Size = UDim2.new(1, -12, 0.22, 0)
	blurb.Position = UDim2.new(0, 6, 0.72, 0)
	blurb.BackgroundTransparency = 1
	blurb.Font = Enum.Font.Gotham
	blurb.TextScaled = true
	blurb.TextColor3 = Color3.fromRGB(180, 186, 198)
	blurb.Text = item.blurb
	blurb.Parent = frame
	local blurbLimit = Instance.new("UITextSizeConstraint")
	blurbLimit.MaxTextSize = 13
	blurbLimit.Parent = blurb

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 18
	click.Parent = pad
	click.MouseClick:Connect(function(player)
		purchase(player, key)
	end)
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

	Lighting.ClockTime = 18.2
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(70, 72, 84)
	Lighting.OutdoorAmbient = Color3.fromRGB(86, 90, 110)
	Lighting.FogColor = Color3.fromRGB(26, 30, 42)
	Lighting.FogStart = 90
	Lighting.FogEnd = 340
	Lighting.GlobalShadows = true

	newPart({
		Name = "Ground",
		Size = Vector3.new(240, 2, 240),
		CFrame = CFrame.new(0, -1, 0),
		Color = Color3.fromRGB(34, 42, 36),
		Material = Enum.Material.Grass,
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
			Color = Color3.fromRGB(22, 30, 24),
			Material = Enum.Material.Grass,
		}, workspace)
	end

	newPart({
		Name = "BaseFloor",
		Size = Vector3.new(126, 0.3, 74),
		CFrame = CFrame.new(0, 0.15, -68),
		Color = Color3.fromRGB(66, 58, 46),
		Material = Enum.Material.Sand,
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
	table.insert(State.fireLights, fireLight)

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

	local treeSpots = {
		Vector3.new(-86, 0, 46), Vector3.new(-64, 0, 74), Vector3.new(-38, 0, 108),
		Vector3.new(76, 0, 58), Vector3.new(92, 0, 22), Vector3.new(50, 0, 104),
		Vector3.new(-104, 0, -28), Vector3.new(100, 0, -52), Vector3.new(-72, 0, 24),
	}
	for _, spot in ipairs(treeSpots) do
		local height = math.random(9, 15)
		local tree = newPart({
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
		tree.CanQuery = false
	end

	local rockSpots = {
		Vector3.new(-54, 0, 64), Vector3.new(34, 0, 88), Vector3.new(88, 0, -12),
		Vector3.new(-94, 0, 6), Vector3.new(12, 0, 110), Vector3.new(-110, 0, 66),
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
	local humanoid = character:WaitForChild("Humanoid")
	local bonus = (State.hpLevel[player] or 0) * 25
	humanoid.MaxHealth = 100 + bonus
	humanoid.Health = 100 + bonus
	giveGun(player, character)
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

		State.wallHP = math.min(CONFIG.wallMaxHP, State.wallHP + CONFIG.wallRepairPerWave)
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

makeShopPad("repair", Vector3.new(-27, 0.3, -84))
makeShopPad("damage", Vector3.new(-9, 0.3, -84))
makeShopPad("fire", Vector3.new(9, 0.3, -84))
makeShopPad("health", Vector3.new(27, 0.3, -84))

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
		light.Brightness = 2.4 + math.noise(now * 2.5) * 0.6
	end

	for index = #State.zombies, 1, -1 do
		local zombie = State.zombies[index]
		if zombie.dead then
			table.remove(State.zombies, index)
			continue
		end

		local position = zombie.model:GetPivot().Position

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
		if targetPlayer then
			targetPoint = targetPlayer.Character.HumanoidRootPart.Position
			targetKind = "player"
		elseif State.wallAlive then
			targetPoint = nearestBarrierPoint(position)
			targetKind = "wall"
		else
			targetPoint = Vector3.new(0, 2.6, -62)
			targetKind = "wander"
		end

		local flat = Vector3.new(targetPoint.X - position.X, 0, targetPoint.Z - position.Z)
		local distance = flat.Magnitude

		if targetKind == "wall" and distance < 3.5 then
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
