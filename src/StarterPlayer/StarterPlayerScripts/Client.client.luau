--[[
	Client: aiming and firing.

	The server owns damage and cooldowns. This script only works out the
	world point under the crosshair and sends it over a RemoteEvent while
	the mouse (or a touch) is held down. It also owns the camera feel:
	first person, a sniper-style zoom while aiming, and the red target
	crosshair over zombies.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local shootEvent = ReplicatedStorage:WaitForChild("Shoot")
local swapEvent = ReplicatedStorage:WaitForChild("SwapGun")
local sprintEvent = ReplicatedStorage:WaitForChild("Sprint")
local aimEvent = ReplicatedStorage:WaitForChild("Aim")
local placeEvent = ReplicatedStorage:WaitForChild("PlaceWood")
local modEvent = ReplicatedStorage:WaitForChild("ModAction")

-- Weapon mod panel reference (filled in once the HUD has loaded) so the M key
-- can toggle the panel from anywhere.
local modPanelRef = nil
local function toggleModPanel()
	if modPanelRef then
		modPanelRef.Visible = not modPanelRef.Visible
	end
end

-- Build mode state (toggled with B or the mobile BUILD button).
local buildMode = false
local rotSteps = 0
local lastPlace = 0
local ghost = nil

-- Phones and tablets get big on-screen FIRE / SWAP / RUN / AIM buttons instead
-- of tapping anywhere on the screen (which would fight with the camera).
local isTouchDevice = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- Camera: first person everywhere, except the death lobby where the server
-- sets LobbyThirdPerson and the camera pulls back to classic third person.
local LOBBY_MIN_ZOOM = 8
local LOBBY_MAX_ZOOM = 12

local function applyCameraMode()
	local inLobby = player:GetAttribute("LobbyThirdPerson") == true
	if inLobby then
		if player.CameraMode ~= Enum.CameraMode.Classic then
			player.CameraMode = Enum.CameraMode.Classic
		end
		if player.CameraMaxZoomDistance ~= LOBBY_MAX_ZOOM then
			player.CameraMaxZoomDistance = LOBBY_MAX_ZOOM
		end
		if player.CameraMinZoomDistance ~= LOBBY_MIN_ZOOM then
			player.CameraMinZoomDistance = LOBBY_MIN_ZOOM
		end
	else
		if player.CameraMode ~= Enum.CameraMode.LockFirstPerson then
			player.CameraMode = Enum.CameraMode.LockFirstPerson
		end
		if player.CameraMinZoomDistance ~= 0.5 then
			player.CameraMinZoomDistance = 0.5
		end
		if player.CameraMaxZoomDistance ~= 0.5 then
			player.CameraMaxZoomDistance = 0.5
		end
	end
end

applyCameraMode()
player:GetAttributeChangedSignal("LobbyThirdPerson"):Connect(applyCameraMode)
player:GetPropertyChangedSignal("CameraMode"):Connect(applyCameraMode)
player:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(applyCameraMode)
player:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(applyCameraMode)
player.CharacterAdded:Connect(applyCameraMode)

local FIRE_INTERVAL = 0.04
local MAX_RANGE = 400

local holding = false
local lastShot = 0

local holdingSprint = false
local function setSprint(wants)
	if holdingSprint == wants then
		return
	end
	holdingSprint = wants
	sprintEvent:FireServer(wants)
end

local aiming = false
local function setAim(wants)
	if aiming == wants then
		return
	end
	aiming = wants
	aimEvent:FireServer(wants)
end

-- Dying clears sprint / aim on the server; make sure the client agrees and
-- the zoom snaps back on respawn.
player.CharacterAdded:Connect(function()
	if aiming then
		aiming = false
		aimEvent:FireServer(false)
	end
	if holdingSprint then
		holdingSprint = false
		sprintEvent:FireServer(false)
	end
end)

local function toolEquipped()
	local character = player.Character
	return character ~= nil and character:FindFirstChild("Gun") ~= nil
end

local function aimPoint()
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local viewport = camera.ViewportSize
	local ray = camera:ScreenPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local character = player.Character
	params.FilterDescendantsInstances = character and { character } or {}
	local result = workspace:Raycast(ray.Origin, ray.Direction * MAX_RANGE, params)
	if result then
		return result.Position
	end
	return ray.Origin + ray.Direction * MAX_RANGE
end

local function tryFire()
	if buildMode then
		return
	end
	if not holding or not toolEquipped() then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local now = os.clock()
	if now - lastShot < FIRE_INTERVAL then
		return
	end
	local point = aimPoint()
	if not point then
		return
	end
	lastShot = now
	shootEvent:FireServer(point)
end

-- Build mode: a translucent wooden plank follows the camera aim point and
-- snaps flat to whatever surface you look at. R (or SWAP on touch) rotates it
-- in 45 degree steps; clicking fires PlaceWood with the hit point + normal and
-- the server does all the validation and creates the real anchored plank.
local function ensureGhost()
	if ghost and ghost.Parent then
		return ghost
	end
	local g = Instance.new("Part")
	g.Name = "BuildGhost"
	g.Size = Vector3.new(6, 1.3, 0.45)
	g.Anchored = true
	g.CanCollide = false
	g.CanQuery = false
	g.CastShadow = false
	g.Material = Enum.Material.SmoothPlastic
	g.Color = Color3.fromRGB(198, 164, 116)
	g.Transparency = 0.5
	g.Parent = workspace
	ghost = g
	return g
end

local function computeBuildHit()
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local viewport = camera.ViewportSize
	local ray = camera:ScreenPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclusions = {}
	local character = player.Character
	if character then
		table.insert(exclusions, character)
	end
	if ghost then
		table.insert(exclusions, ghost)
	end
	params.FilterDescendantsInstances = exclusions
	local result = workspace:Raycast(ray.Origin, ray.Direction * 22, params)
	if not result then
		return nil
	end
	return result.Position, result.Normal
end

local function attemptPlace()
	if not buildMode then
		return
	end
	local now = os.clock()
	if now - lastPlace < 0.25 then
		return
	end
	local hitPos, hitNormal = computeBuildHit()
	if not hitPos or not hitNormal then
		return
	end
	lastPlace = now
	placeEvent:FireServer(hitPos, hitNormal, rotSteps)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.B then
		buildMode = not buildMode
		rotSteps = 0
		if not buildMode and ghost then
			ghost.Transparency = 1
		end
		return
	end
	if buildMode and input.KeyCode == Enum.KeyCode.R then
		rotSteps = (rotSteps + 1) % 8
		return
	end
	if input.KeyCode == Enum.KeyCode.M then
		toggleModPanel()
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(true)
		return
	end
	if input.KeyCode == Enum.KeyCode.Q then
		swapEvent:FireServer()
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		if player:GetAttribute("LobbyThirdPerson") ~= true then
			setAim(true)
		end
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or (input.UserInputType == Enum.UserInputType.Touch and not isTouchDevice) then
		if buildMode then
			attemptPlace()
			return
		end
		holding = true
		tryFire()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(false)
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		setAim(false)
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or (input.UserInputType == Enum.UserInputType.Touch and not isTouchDevice) then
		holding = false
	end
end)

RunService.RenderStepped:Connect(tryFire)

-- Team panel buttons. The panel itself is built by the server script.
local playerGui = player:WaitForChild("PlayerGui")
local hud = playerGui:WaitForChild("ZombieWaveHUD")
local teamPanel = hud:WaitForChild("TeamPanel")
local teamEvent = ReplicatedStorage:WaitForChild("TeamAction")
local nameBox = teamPanel:WaitForChild("NameBox")

local function sendTeamRequest()
	teamEvent:FireServer("send", nameBox.Text)
end

teamPanel:WaitForChild("Send").Activated:Connect(sendTeamRequest)
nameBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		sendTeamRequest()
	end
end)
teamPanel:WaitForChild("Accept").Activated:Connect(function()
	teamEvent:FireServer("accept")
end)
teamPanel:WaitForChild("Decline").Activated:Connect(function()
	teamEvent:FireServer("decline")
end)
teamPanel:WaitForChild("Leave").Activated:Connect(function()
	teamEvent:FireServer("leave")
end)
teamPanel:WaitForChild("Follow").Activated:Connect(function()
	teamEvent:FireServer("follow")
end)

-- Weapon mod panel. The panel itself is built by the server; clicking the
-- MODS line (or pressing M) opens it, clicking a carried mod asks the server
-- to attach it to the current gun, and REMOVE puts a slot's mod back in the bag.
local modPanel = hud:WaitForChild("ModPanel")
modPanelRef = modPanel
hud:WaitForChild("ModsLine").Activated:Connect(toggleModPanel)
for _, slot in ipairs({ "sight", "muzzle", "grip", "rounds" }) do
	local row = modPanel:WaitForChild("SlotRow_" .. slot)
	local removeButton = row:WaitForChild("Remove_" .. slot)
	removeButton.Activated:Connect(function()
		modEvent:FireServer("remove", slot)
	end)
end
for index = 1, 8 do
	local bagButton = modPanel:WaitForChild("Bag_" .. index)
	bagButton.Activated:Connect(function()
		modEvent:FireServer("attach", index)
	end)
end

-- Mobile touch controls: hold FIRE to shoot, tap SWAP to cycle guns, hold RUN
-- to sprint, hold AIM to zoom in.
local function makeRoundButton(gui, name, text, size, position, color)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = position
	button.Size = size
	button.BackgroundColor3 = color
	button.BackgroundTransparency = 0.28
	button.BorderSizePixel = 0
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	button.TextStrokeTransparency = 0.35
	button.Font = Enum.Font.GothamBlack
	button.TextScaled = true
	button.Active = true
	button.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = button

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 24
	limit.Parent = button

	return button
end

if isTouchDevice then
	local gui = Instance.new("ScreenGui")
	gui.Name = "MobileControls"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = playerGui

	local fireButton = makeRoundButton(
		gui,
		"FireButton",
		"FIRE",
		UDim2.fromOffset(132, 132),
		UDim2.new(1, -34, 1, -58),
		Color3.fromRGB(210, 60, 50)
	)
	local swapButton = makeRoundButton(
		gui,
		"SwapButton",
		"SWAP",
		UDim2.fromOffset(92, 92),
		UDim2.new(1, -54, 1, -206),
		Color3.fromRGB(60, 90, 140)
	)
	local runButton = makeRoundButton(
		gui,
		"RunButton",
		"RUN",
		UDim2.fromOffset(96, 96),
		UDim2.new(1, -188, 1, -58),
		Color3.fromRGB(60, 150, 110)
	)
	local aimButton = makeRoundButton(
		gui,
		"AimButton",
		"AIM",
		UDim2.fromOffset(84, 84),
		UDim2.new(1, -192, 1, -164),
		Color3.fromRGB(205, 150, 50)
	)
	local buildButton = makeRoundButton(
		gui,
		"BuildButton",
		"BUILD",
		UDim2.fromOffset(84, 84),
		UDim2.new(1, -292, 1, -164),
		Color3.fromRGB(160, 132, 92)
	)
	buildButton.Activated:Connect(function()
		buildMode = not buildMode
		rotSteps = 0
		if not buildMode and ghost then
			ghost.Transparency = 1
		end
	end)

	local function releaseFire()
		holding = false
		fireButton.BackgroundTransparency = 0.28
	end

	fireButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if buildMode then
				attemptPlace()
				return
			end
			holding = true
			fireButton.BackgroundTransparency = 0.08
			tryFire()
		end
	end)
	fireButton.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			releaseFire()
		end
	end)
	fireButton.MouseLeave:Connect(releaseFire)
	swapButton.Activated:Connect(function()
		if buildMode then
			rotSteps = (rotSteps + 1) % 8
			return
		end
		swapEvent:FireServer()
	end)

	local function releaseRun()
		setSprint(false)
		runButton.BackgroundTransparency = 0.28
	end

	runButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			setSprint(true)
			runButton.BackgroundTransparency = 0.08
		end
	end)
	runButton.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			releaseRun()
		end
	end)
	runButton.MouseLeave:Connect(releaseRun)

	local function releaseAim()
		setAim(false)
		aimButton.BackgroundTransparency = 0.28
	end

	aimButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if player:GetAttribute("LobbyThirdPerson") ~= true then
				setAim(true)
				aimButton.BackgroundTransparency = 0.08
			end
		end
	end)
	aimButton.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			releaseAim()
		end
	end)
	aimButton.MouseLeave:Connect(releaseAim)

	local hint = hud:FindFirstChild("Hint")
	if hint then
		hint.Text = "HOLD FIRE - TAP SWAP - HOLD RUN - HOLD AIM - TAP BUILD (FIRE PLACES, SWAP ROTATES) - TAP MODS TO OPEN"
	end
end

-- Aim-down-sights: zoom the camera toward a per-gun field of view and show the
-- scope reticle while Right mouse / AIM is held.
local BASE_FOV = 70
local AIM_FOV = {
	pistol = 52,
	smg = 52,
	viper = 54,
	magnum = 44,
	shotgun = 54,
	rifle = 40,
	carbine = 42,
	autoshotgun = 54,
	flamethrower = 58,
	frostcannon = 58,
	crossbow = 34,
	sniper = 26,
	lmg = 44,
	minigun = 54,
	tesla = 44,
	railgun = 30,
	plasma = 42,
	grenadelauncher = 46,
	rpg = 44,
	rocketpod = 46,
	doomsday = 42,
}

local scopeGui = Instance.new("ScreenGui")
scopeGui.Name = "AimReticle"
scopeGui.ResetOnSpawn = false
scopeGui.IgnoreGuiInset = true
scopeGui.DisplayOrder = 16
scopeGui.Enabled = false
scopeGui.Parent = playerGui

local scopeRoot = Instance.new("Frame")
scopeRoot.Name = "ScopeRoot"
scopeRoot.Size = UDim2.fromScale(1, 1)
scopeRoot.BackgroundTransparency = 1
scopeRoot.Parent = scopeGui

local function makeReticleBar(size, offset)
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Size = size
	bar.Position = UDim2.new(0.5, offset.X, 0.5, offset.Y)
	bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bar.BackgroundTransparency = 0.2
	bar.BorderSizePixel = 0
	bar.Parent = scopeRoot
	return bar
end
makeReticleBar(UDim2.fromOffset(2, 14), Vector2.new(0, -36))
makeReticleBar(UDim2.fromOffset(2, 14), Vector2.new(0, 36))
makeReticleBar(UDim2.fromOffset(14, 2), Vector2.new(-36, 0))
makeReticleBar(UDim2.fromOffset(14, 2), Vector2.new(36, 0))
local scopeDot = makeReticleBar(UDim2.fromOffset(4, 4), Vector2.new(0, 0))
scopeDot.BackgroundColor3 = Color3.fromRGB(255, 120, 90)

local function updateAimCamera(delta)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local activeAim = aiming and player:GetAttribute("LobbyThirdPerson") ~= true
	local targetFov = BASE_FOV
	if activeAim then
		-- Sight mods shrink the aimed field of view (ScopeZoom < 1 = more zoom).
		local baseFov = AIM_FOV[player:GetAttribute("EquippedWeapon") or "pistol"] or 50
		local zoom = tonumber(player:GetAttribute("ScopeZoom")) or 1
		targetFov = math.clamp(baseFov * zoom, 12, 75)
	end
	if math.abs(camera.FieldOfView - targetFov) > 0.05 then
		camera.FieldOfView = camera.FieldOfView + (targetFov - camera.FieldOfView) * math.min(1, delta * 12)
	end
	if scopeGui.Enabled ~= activeAim then
		scopeGui.Enabled = activeAim
	end
end
RunService.RenderStepped:Connect(updateAimCamera)

-- Build mode preview: keep the ghost plank glued to the aimed surface.
RunService.RenderStepped:Connect(function()
	if not buildMode then
		if ghost and ghost.Transparency ~= 1 then
			ghost.Transparency = 1
		end
		return
	end
	local g = ensureGhost()
	local hitPos, hitNormal = computeBuildHit()
	if not hitPos or not hitNormal then
		g.Transparency = 1
		return
	end
	local n = hitNormal
	if n.Magnitude < 0.1 then
		n = Vector3.new(0, 1, 0)
	end
	n = n.Unit
	local base
	if math.abs(n.Y) > 0.7 then
		local xAxis = Vector3.new(1, 0, 0) - n * n.X
		if xAxis.Magnitude < 0.1 then
			xAxis = Vector3.new(0, 0, 1) - n * n.Z
		end
		xAxis = xAxis.Unit
		local yAxis = n:Cross(xAxis).Unit
		base = CFrame.fromMatrix(hitPos + n * 0.24, xAxis, yAxis, n)
	else
		local up = Vector3.new(0, 1, 0)
		local yAxis = up - n * up:Dot(n)
		if yAxis.Magnitude < 0.05 then
			yAxis = Vector3.new(0, 0, 1) - n * n.Z
		end
		yAxis = yAxis.Unit
		local xAxis = yAxis:Cross(n).Unit
		base = CFrame.fromMatrix(hitPos + n * 0.24, xAxis, yAxis, n)
	end
	g.CFrame = base * CFrame.Angles(0, 0, math.rad(rotSteps * 45))
	g.Transparency = 0.5
end)

-- Crosshair turns red and slightly larger when aimed at a zombie, and hides
-- while the scope reticle is up. Zombie models carry the "Zombie" attribute.
local crosshair = hud:WaitForChild("Crosshair")
local function refreshCrosshair()
	local character = player.Character
	local camera = workspace.CurrentCamera
	if not camera or not character then
		return
	end
	local viewport = camera.ViewportSize
	if viewport.X <= 0 or viewport.Y <= 0 then
		return
	end
	local ray = camera:ScreenPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(ray.Origin, ray.Direction * MAX_RANGE, params)
	local onZombie = false
	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		onZombie = model ~= nil and model:GetAttribute("Zombie") == true
	end
	crosshair.BackgroundColor3 = onZombie and Color3.fromRGB(255, 84, 64) or Color3.fromRGB(255, 255, 255)
	crosshair.Size = onZombie and UDim2.fromOffset(7, 7) or UDim2.fromOffset(5, 5)
	crosshair.BackgroundTransparency = scopeGui.Enabled and 1 or 0.2
end
RunService.RenderStepped:Connect(refreshCrosshair)

----------------------------------------------------------------
-- UNKNOWN mystery client: closing notes, "is the player looking straight at
-- it?" detection, cave darkness / cold mood grade and quiet ambient wind.
----------------------------------------------------------------
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local unknownAction = ReplicatedStorage:WaitForChild("UnknownAction")

-- Close the scrap-of-paper overlay by clicking it.
local noteOverlay = hud:WaitForChild("NoteOverlay")
noteOverlay.Activated:Connect(function()
	unknownAction:FireServer("closeNote")
end)

-- Track the figure and the hidden cave as the server creates them.
local unknownEntity = nil
local unknownCaveModel = nil
local function trackMysteryChild(child)
	if child:IsA("Model") then
		if child:GetAttribute("UnknownEntity") == true then
			unknownEntity = child
		elseif child:GetAttribute("UnknownCave") == true then
			unknownCaveModel = child
		end
	end
end
for _, child in ipairs(workspace:GetChildren()) do
	trackMysteryChild(child)
end
workspace.ChildAdded:Connect(trackMysteryChild)
workspace.ChildRemoved:Connect(function(child)
	if child == unknownEntity then
		unknownEntity = nil
	end
	if child == unknownCaveModel then
		unknownCaveModel = nil
	end
end)

-- Quiet looping wind (public domain Roblox audio, played locally only).
local windSound = Instance.new("Sound")
windSound.Name = "UnknownAmbientWind"
windSound.SoundId = "rbxassetid://687874741"
windSound.Looped = true
windSound.Volume = 0.22
windSound.PlaybackSpeed = 0.9
windSound.Parent = SoundService
windSound:Play()

-- Local colour grade: dark and desaturated inside the cave, a little colder
-- whenever the figure is nearby. Never touches the replicated day/night sky.
local moodEffect = Instance.new("ColorCorrectionEffect")
moodEffect.Name = "UnknownMood"
moodEffect.Enabled = false
moodEffect.Parent = Lighting
local mood = { brightness = 0, contrast = 0, saturation = 0, r = 1, g = 1, b = 1 }

local function insideHiddenCave(pos)
	if not unknownCaveModel or not unknownCaveModel.Parent then
		return false
	end
	local cx = unknownCaveModel:GetAttribute("CaveX") or 0
	local cz = unknownCaveModel:GetAttribute("CaveZ") or 0
	local dx = unknownCaveModel:GetAttribute("CaveDirX") or 0
	local dz = unknownCaveModel:GetAttribute("CaveDirZ") or -1
	local depth = unknownCaveModel:GetAttribute("CaveDepth") or 21
	local halfW = unknownCaveModel:GetAttribute("CaveHalfWidth") or 8.3
	local px, pz = pos.X - cx, pos.Z - cz
	local inward = -(px * dx + pz * dz)
	if inward < -0.6 or inward > depth then
		return false
	end
	if pos.Y < -1 or pos.Y > 11.5 then
		return false
	end
	local lateral = -px * dz + pz * dx
	return math.abs(lateral) < halfW
end

-- "Directly looking at it": the camera centre sits on the figure's head (a
-- ~5.4 degree cone) at a sane distance with nothing solid in between. While
-- it hides behind a tree trunk the trunk blocks this ray, so it can't be
-- blinked away until it actually peeks out.
local unknownReportedId = -1
local unknownLastReport = 0
local function checkUnknownLook(camera)
	if not unknownEntity or not unknownEntity.Parent then
		return
	end
	local id = unknownEntity:GetAttribute("UnknownId")
	if type(id) ~= "number" then
		return
	end
	local now = os.clock()
	-- Report straight away the first time, then re-confirm every 0.3s while the
	-- camera stays on it (so a look reported during the server's brief
	-- spawn grace is sent again and never lost).
	if id == unknownReportedId and now - unknownLastReport < 0.3 then
		return
	end
	local character = player.Character
	local focus = unknownEntity:FindFirstChild("Head") or unknownEntity.PrimaryPart
	if not character or not focus then
		return
	end
	local camPos = camera.CFrame.Position
	local toTarget = focus.Position - camPos
	local dist = toTarget.Magnitude
	if dist < 1.5 or dist > 165 then
		return
	end
	local dir = toTarget / dist
	if camera.CFrame.LookVector:Dot(dir) < 0.9955 then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, unknownEntity }
	local hit = workspace:Raycast(camPos, dir * (dist - 2), params)
	if hit then
		return
	end
	unknownReportedId = id
	unknownLastReport = now
	unknownAction:FireServer("look", id)
end

local moodClock = 0
RunService.RenderStepped:Connect(function(delta)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	checkUnknownLook(camera)

	moodClock += delta
	if moodClock < 0.08 then
		return
	end
	local step = moodClock
	moodClock = 0
	local camPos = camera.CFrame.Position
	local inCave = insideHiddenCave(camPos)
	local nearEntity = false
	if unknownEntity and unknownEntity.Parent then
		local focus = unknownEntity:FindFirstChild("Head") or unknownEntity.PrimaryPart
		if focus and (focus.Position - camPos).Magnitude < 95 then
			nearEntity = true
		end
	end
	local tB, tC, tS, tR, tG, tBl = 0, 0, 0, 1, 1, 1
	if inCave then
		-- thick darkness inside the cave: dim, cold and nearly colourless
		tB, tC, tS, tR, tG, tBl = -0.2, 0.14, -0.5, 0.76, 0.8, 0.98
	end
	if nearEntity then
		tB -= 0.035
		tS -= 0.2
		tR -= 0.08
		tG -= 0.055
	end
	tR = math.clamp(tR, 0, 1)
	tG = math.clamp(tG, 0, 1)
	tBl = math.clamp(tBl, 0, 1)
	local alpha = math.min(1, step * 2.4)
	mood.brightness += (tB - mood.brightness) * alpha
	mood.contrast += (tC - mood.contrast) * alpha
	mood.saturation += (tS - mood.saturation) * alpha
	mood.r += (tR - mood.r) * alpha
	mood.g += (tG - mood.g) * alpha
	mood.b += (tBl - mood.b) * alpha
	local active = math.abs(mood.brightness) > 0.004 or math.abs(mood.saturation) > 0.004
		or math.abs(mood.contrast) > 0.004 or math.abs(mood.r - 1) > 0.004
		or math.abs(mood.g - 1) > 0.004 or math.abs(mood.b - 1) > 0.004
	if active or moodEffect.Enabled then
		moodEffect.Enabled = active
		moodEffect.Brightness = mood.brightness
		moodEffect.Contrast = mood.contrast
		moodEffect.Saturation = mood.saturation
		moodEffect.TintColor = Color3.new(mood.r, mood.g, mood.b)
	end
	-- wind is a bit muffled and quieter inside the cave
	local targetWind = inCave and 0.11 or 0.22
	windSound.Volume += (targetWind - windSound.Volume) * math.min(1, step * 2.2)
end)
