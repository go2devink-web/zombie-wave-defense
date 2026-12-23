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
local teamEvent = ReplicatedStorage:WaitForChild("TeamAction")

-- Food & water pouch remote (filled in once the HUD is loaded; Z / X and the
-- two food slot buttons use it).
local foodEvent = nil

-- Weapon mod panel reference (filled in once the HUD has loaded) so the M key
-- can toggle the panel from anywhere.
local modPanelRef = nil
local teamPanelRef = nil
local function toggleModPanel()
	if modPanelRef then
		modPanelRef.Visible = not modPanelRef.Visible
	end
end

-- Survivor Challenges panel reference (opened from the fort's CHALLENGE BOARD
-- pad). While it is open, clicks and taps go to the panel, not to the gun.
local challengePanelRef = nil
local function challengePanelOpen()
	return challengePanelRef ~= nil and challengePanelRef.Visible
end

-- Overhead map (N / click the compass strip) and Crafting Bench (C / click the
-- CRAFT line) references, filled in once the HUD / map blocks load. Both pause
-- firing while open, just like the Challenge Board.
local overheadMapActive = false
local mapToggleRef = nil
local function overheadMapOpen()
	return overheadMapActive
end
local function toggleOverheadMap()
	if mapToggleRef then
		mapToggleRef()
	end
end
local craftPanelRef = nil
local function craftPanelOpen()
	return craftPanelRef ~= nil and craftPanelRef.Visible
end
local function toggleCraftPanel()
	if not craftPanelRef then
		return
	end
	local opening = not craftPanelRef.Visible
	if opening then
		if overheadMapOpen() then
			toggleOverheadMap()
		end
		if challengePanelOpen() then
			local challengeEvent = ReplicatedStorage:FindFirstChild("ChallengeAction")
			if challengeEvent then
				challengeEvent:FireServer("close")
			end
		end
		if modPanelRef then
			modPanelRef.Visible = false
		end
		if teamPanelRef then
			teamPanelRef.Visible = false
		end
	end
	craftPanelRef.Visible = opening
	local craftEvent = ReplicatedStorage:FindFirstChild("CraftAction")
	if craftEvent then
		craftEvent:FireServer(opening and "open" or "close")
	end
end

-- Team finder panel (v64): the TEAM button or T toggles a centered panel.
-- It replaces the old always-on side panel; the server fills the player rows.
-- (teamPanelRef itself is declared near modPanelRef so toggleCraftPanel sees it.)
local function teamPanelOpen()
	return teamPanelRef ~= nil and teamPanelRef.Visible
end
local function toggleTeamPanel()
	if not teamPanelRef then
		return
	end
	local opening = not teamPanelRef.Visible
	if opening then
		if overheadMapOpen() then
			toggleOverheadMap()
		end
		if challengePanelOpen() then
			local challengeEvent = ReplicatedStorage:FindFirstChild("ChallengeAction")
			if challengeEvent then
				challengeEvent:FireServer("close")
			end
		end
		if modPanelRef then
			modPanelRef.Visible = false
		end
		if craftPanelRef and craftPanelRef.Visible then
			craftPanelRef.Visible = false
			local craftEvent = ReplicatedStorage:FindFirstChild("CraftAction")
			if craftEvent then
				craftEvent:FireServer("close")
			end
		end
	end
	teamPanelRef.Visible = opening
	if opening then
		teamEvent:FireServer("refresh")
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

-- Camera: first person everywhere, except the death lobby (LobbyThirdPerson)
-- and while you are downed (Downed) - both pull the camera back to classic
-- third person so you can see your character waiting for a revive.
local LOBBY_MIN_ZOOM = 8
local LOBBY_MAX_ZOOM = 12

local function thirdPersonActive()
	return player:GetAttribute("LobbyThirdPerson") == true or player:GetAttribute("Downed") == true
end

local function applyCameraMode()
	local inLobby = thirdPersonActive()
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
player:GetAttributeChangedSignal("Downed"):Connect(applyCameraMode)
player:GetPropertyChangedSignal("CameraMode"):Connect(applyCameraMode)
player:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(applyCameraMode)
player:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(applyCameraMode)
player.CharacterAdded:Connect(applyCameraMode)

-- v68: hide the OS mouse pointer during first-person play, so the only aiming
-- point on screen is the centre dot crosshair. The pointer is shown whenever
-- it is actually needed for clicking or third-person viewing: in the death
-- lobby, while downed or dead/respawning, and while a clickable panel is open
-- (challenge board, crafting bench, weapon mods, team finder, overhead map,
-- and the lobby upgrade menu via LobbyThirdPerson). Only MouseIconEnabled is
-- changed; camera mode, mouse-look and firing are untouched. Touch devices get
-- no mouse icon anyway, so they are left alone.
do
	local function mousePointerNeeded()
		if thirdPersonActive() then
			return true
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return true
		end
		if challengePanelOpen() or craftPanelOpen() or teamPanelOpen() or overheadMapOpen() then
			return true
		end
		if modPanelRef ~= nil and modPanelRef.Visible then
			return true
		end
		return false
	end
	RunService.RenderStepped:Connect(function()
		local show = isTouchDevice or mousePointerNeeded()
		if UserInputService.MouseIconEnabled ~= show then
			UserInputService.MouseIconEnabled = show
		end
	end)
	UserInputService.MouseIconEnabled = isTouchDevice or mousePointerNeeded()
end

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

-- Throwables (shuriken, daggers, molotov) are thrown once per click / tap
-- instead of auto-repeating while the button is held, so you never dump a
-- whole bundle by accident.
local THROW_WEAPONS = { shuriken = true, dagger = true, molotov = true }
local throwConsumed = false
player:GetAttributeChangedSignal("EquippedWeapon"):Connect(function()
	throwConsumed = false
end)

-- 1-9 jump straight to a loadout slot; G drops the weapon in your hands.
local SLOT_KEYS = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
}

local function tryFire()
	if buildMode then
		return
	end
	if player:GetAttribute("Downed") == true then
		return
	end
	if challengePanelOpen() or craftPanelOpen() or overheadMapOpen() or teamPanelOpen() then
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
	local equipped = player:GetAttribute("EquippedWeapon") or ""
	local isThrow = THROW_WEAPONS[equipped] == true
	if isThrow and throwConsumed then
		return
	end
	local point = aimPoint()
	if not point then
		return
	end
	lastShot = now
	if isThrow then
		throwConsumed = true
	end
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
	if input.KeyCode == Enum.KeyCode.C then
		toggleCraftPanel()
		return
	end
	if input.KeyCode == Enum.KeyCode.N then
		toggleOverheadMap()
		return
	end
	if input.KeyCode == Enum.KeyCode.T then
		toggleTeamPanel()
		return
	end
	if input.KeyCode == Enum.KeyCode.Z then
		if foodEvent then
			foodEvent:FireServer("use", 1)
		end
		return
	end
	if input.KeyCode == Enum.KeyCode.X then
		if foodEvent then
			foodEvent:FireServer("use", 2)
		end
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
	local slotNumber = SLOT_KEYS[input.KeyCode]
	if slotNumber then
		swapEvent:FireServer(slotNumber)
		return
	end
	if input.KeyCode == Enum.KeyCode.G then
		swapEvent:FireServer("drop")
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		if not thirdPersonActive() then
			setAim(true)
		end
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or (input.UserInputType == Enum.UserInputType.Touch and not isTouchDevice) then
		if challengePanelOpen() or craftPanelOpen() or overheadMapOpen() or teamPanelOpen() then
			return
		end
		if buildMode then
			attemptPlace()
			return
		end
		holding = true
		throwConsumed = false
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

-- Team finder (v64). The panel itself is built by the server script; the TEAM
-- button (top-right) or T opens it. Typing in SearchBox filters the player
-- rows locally; INVITE / ACCEPT send a TeamAction for that row's player.
local playerGui = player:WaitForChild("PlayerGui")
local hud = playerGui:WaitForChild("ZombieWaveHUD")
local teamPanel = hud:WaitForChild("TeamPanel")
teamPanelRef = teamPanel
hud:WaitForChild("TeamButton").Activated:Connect(toggleTeamPanel)
teamPanel:WaitForChild("TeamClose").Activated:Connect(function()
	teamPanel.Visible = false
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
do
	local searchBox = teamPanel:WaitForChild("SearchBox")
	local list = teamPanel:WaitForChild("PlayerList")
	local emptyLabel = list:WaitForChild("TeamEmpty")
	local rows = {}
	for index = 1, 7 do
		local row = list:WaitForChild("PlayerRow" .. index)
		rows[index] = row
		row:WaitForChild("Invite").Activated:Connect(function()
			local action = row:GetAttribute("Action")
			local target = row:GetAttribute("TargetName")
			if action == "invite" and type(target) == "string" and target ~= "" then
				teamEvent:FireServer("send", target)
			elseif action == "accept" then
				teamEvent:FireServer("accept")
			end
		end)
	end
	local function trimmedQuery()
		local query = string.lower(searchBox.Text or "")
		return query:match("^%s*(.-)%s*$") or query
	end
	local function applyTeamFilter()
		local query = trimmedQuery()
		local shown = 0
		for _, row in ipairs(rows) do
			if row:GetAttribute("Used") == true then
				local key = row:GetAttribute("SearchKey") or ""
				local hit = query == "" or string.find(key, query, 1, true) ~= nil
				row.Visible = hit
				if hit then
					shown += 1
				end
			else
				row.Visible = false
			end
		end
		emptyLabel.Visible = shown == 0
		emptyLabel.Text = query ~= "" and "NO PLAYERS MATCH YOUR SEARCH" or "NO OTHER PLAYERS IN THIS SERVER YET"
	end
	searchBox:GetPropertyChangedSignal("Text"):Connect(applyTeamFilter)
	searchBox.FocusLost:Connect(function(enterPressed)
		if not enterPressed then
			return
		end
		if trimmedQuery() == "" then
			return
		end
		for _, row in ipairs(rows) do
			if row.Visible and row:GetAttribute("Action") == "invite" then
				local target = row:GetAttribute("TargetName")
				if type(target) == "string" and target ~= "" then
					teamEvent:FireServer("send", target)
					break
				end
			end
		end
	end)
	teamPanel:GetAttributeChangedSignal("RefreshSeq"):Connect(applyTeamFilter)
	applyTeamFilter()
end

-- Lobby UI (v66): built by the server inside the HUD and shown only while the
-- server marks you as in the lobby (LobbyThirdPerson). The skin buttons fire
-- spin / cycle; UPGRADES toggles the server-filled upgrade menu (rows fire
-- upgrade with their key); PLAY returns to the infected town. The menu closes
-- again whenever the lobby UI hides or any purchase/play runs.
do
	local lobbyEvent = ReplicatedStorage:WaitForChild("LobbyAction")
	local lobbyUi = hud:WaitForChild("LobbyUI")
	local upgradeMenu = lobbyUi:WaitForChild("UpgradeMenu")
	lobbyUi:WaitForChild("SkinSpin").Activated:Connect(function()
		lobbyEvent:FireServer("spin")
	end)
	lobbyUi:WaitForChild("SkinLocker").Activated:Connect(function()
		lobbyEvent:FireServer("cycle")
	end)
	lobbyUi:WaitForChild("UpgradeToggle").Activated:Connect(function()
		upgradeMenu.Visible = not upgradeMenu.Visible
	end)
	for _, key in ipairs({ "speed", "health", "slots", "damage" }) do
		upgradeMenu:WaitForChild("Upgrade_" .. key).Activated:Connect(function()
			lobbyEvent:FireServer("upgrade", key)
		end)
	end
	lobbyUi:WaitForChild("PlayButton").Activated:Connect(function()
		upgradeMenu.Visible = false
		lobbyEvent:FireServer("play")
	end)
	lobbyUi:GetPropertyChangedSignal("Visible"):Connect(function()
		if not lobbyUi.Visible then
			upgradeMenu.Visible = false
		end
	end)
end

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

-- SURVIVOR CHALLENGES panel (built by the server inside the HUD): tab buttons,
-- claim / equip rows, claim-all, pager and close all just tell the server what
-- was clicked over the ChallengeAction remote; the server redraws the panel.
do
	local challengeEvent = ReplicatedStorage:WaitForChild("ChallengeAction")
	local panel = hud:WaitForChild("ChallengePanel")
	challengePanelRef = panel
	panel:WaitForChild("ChallengeTabDaily").Activated:Connect(function()
		challengeEvent:FireServer("tab", "daily")
	end)
	panel:WaitForChild("ChallengeTabWeekly").Activated:Connect(function()
		challengeEvent:FireServer("tab", "weekly")
	end)
	panel:WaitForChild("ChallengeTabAchievements").Activated:Connect(function()
		challengeEvent:FireServer("tab", "achievements")
	end)
	panel:WaitForChild("ChallengeTabTitles").Activated:Connect(function()
		challengeEvent:FireServer("tab", "titles")
	end)
	panel:WaitForChild("ChallengeTabIndex").Activated:Connect(function()
		challengeEvent:FireServer("tab", "index")
	end)
	panel:WaitForChild("ChallengeClose").Activated:Connect(function()
		challengeEvent:FireServer("close")
	end)
	panel:WaitForChild("ChallengeClaimAll").Activated:Connect(function()
		challengeEvent:FireServer("claimAll")
	end)
	panel:WaitForChild("ChallengePrev").Activated:Connect(function()
		challengeEvent:FireServer("page", -1)
	end)
	panel:WaitForChild("ChallengeNext").Activated:Connect(function()
		challengeEvent:FireServer("page", 1)
	end)
	for index = 1, 10 do
		panel:WaitForChild("ChallengeRow" .. index).Activated:Connect(function()
			challengeEvent:FireServer("claimRow", index)
		end)
	end
end

-- CRAFTING BENCH panel (built by the server inside the HUD, v56). C or the
-- CRAFT line toggles it; recipe rows ask the server to craft, PLACE rows ask
-- the server to drop that trap ~3.7 studs ahead and then close the panel.
do
	local craftEvent = ReplicatedStorage:WaitForChild("CraftAction")
	local panel = hud:WaitForChild("CraftPanel")
	craftPanelRef = panel
	hud:WaitForChild("CraftLine").Activated:Connect(toggleCraftPanel)
	panel:WaitForChild("CraftClose").Activated:Connect(function()
		panel.Visible = false
		craftEvent:FireServer("close")
	end)
	for _, trapId in ipairs({ "beartrap", "landmine", "teslacoil", "sentry" }) do
		panel:WaitForChild("CraftRow_" .. trapId).Activated:Connect(function()
			craftEvent:FireServer("craft", trapId)
		end)
		panel:WaitForChild("PlaceRow_" .. trapId).Activated:Connect(function()
			panel.Visible = false
			local camera = workspace.CurrentCamera
			local look = camera and camera.CFrame.LookVector or Vector3.new(0, 0, 1)
			craftEvent:FireServer("place", trapId, Vector3.new(look.X, 0, look.Z))
		end)
	end
	craftEvent:FireServer("open")
end

-- FOOD & WATER POUCH (v58): Z / X eat or drink from the two carried slots;
-- clicking / tapping the on-screen slot buttons does the same.
do
	foodEvent = ReplicatedStorage:WaitForChild("FoodAction")
	local slot1 = hud:WaitForChild("FoodSlot1")
	local slot2 = hud:WaitForChild("FoodSlot2")
	slot1.Activated:Connect(function()
		foodEvent:FireServer("use", 1)
	end)
	slot2.Activated:Connect(function()
		foodEvent:FireServer("use", 2)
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
	limit.MaxTextSize = 16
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
	local dropButton = makeRoundButton(
		gui,
		"DropButton",
		"DROP",
		UDim2.fromOffset(76, 76),
		UDim2.new(1, -392, 1, -164),
		Color3.fromRGB(130, 92, 92)
	)
	dropButton.Activated:Connect(function()
		swapEvent:FireServer("drop")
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
			throwConsumed = false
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
			if not thirdPersonActive() then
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
		hint.Text = "HOLD FIRE - TAP SWAP - TAP DROP - HOLD RUN - HOLD AIM - TAP BUILD - TAP MODS - TAP CRAFT LINE = CRAFT - TAP COMPASS = MAP - TAP FOOD SLOTS = EAT / DRINK"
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
	local activeAim = aiming and not thirdPersonActive()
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
-- v68: the dot is also hidden whenever the mouse pointer takes over (third
-- person in the lobby, downed, or dead/respawning), so first-person play shows
-- only the dot and the lobby/downed view shows only the mouse pointer.
local crosshair = hud:WaitForChild("Crosshair")
local crosshairRayParams = RaycastParams.new()
crosshairRayParams.FilterType = Enum.RaycastFilterType.Exclude
local crosshairNextRayAt = 0
local function refreshCrosshair()
	local character = player.Character
	local camera = workspace.CurrentCamera
	if not camera or not character then
		crosshair.BackgroundTransparency = 1
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local showDot = humanoid ~= nil and humanoid.Health > 0 and not thirdPersonActive()
	local dotVisible = showDot and not scopeGui.Enabled
	if not dotVisible then
		if crosshair.BackgroundTransparency ~= 1 then
			crosshair.BackgroundTransparency = 1
		end
		crosshairNextRayAt = 0
		return
	end
	if crosshair.BackgroundTransparency ~= 0.2 then
		crosshair.BackgroundTransparency = 0.2
	end
	-- v69: the dot-aim raycast runs about 10 times a second instead of every
	-- frame (and never while the dot is hidden), saving a raycast + model
	-- lookup per frame with no visible change to the red-over-zombie dot.
	local now = os.clock()
	if now < crosshairNextRayAt then
		return
	end
	crosshairNextRayAt = now + 0.09
	local viewport = camera.ViewportSize
	if viewport.X <= 0 or viewport.Y <= 0 then
		return
	end
	local ray = camera:ScreenPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
	crosshairRayParams.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(ray.Origin, ray.Direction * MAX_RANGE, crosshairRayParams)
	local onZombie = false
	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		onZombie = model ~= nil and model:GetAttribute("Zombie") == true
	end
	crosshair.BackgroundColor3 = onZombie and Color3.fromRGB(255, 84, 64) or Color3.fromRGB(255, 255, 255)
	crosshair.Size = onZombie and UDim2.fromOffset(7, 7) or UDim2.fromOffset(5, 5)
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

-- v60: client-side audio trim. Wind, rain and thunder share this 0.75 gain
-- (about 25% quieter) to match the server's SFX.masterGain = 0.75.
local MASTER_AUDIO_GAIN = 0.75

-- Quiet looping wind (public domain Roblox audio, played locally only).
local windSound = Instance.new("Sound")
windSound.Name = "UnknownAmbientWind"
windSound.SoundId = "rbxassetid://687874741"
windSound.Looped = true
windSound.Volume = 0.22 * MASTER_AUDIO_GAIN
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
	local targetWind = (inCave and 0.11 or 0.22) * MASTER_AUDIO_GAIN
	windSound.Volume += (targetWind - windSound.Volume) * math.min(1, step * 2.2)
end)

----------------------------------------------------------------
-- DYNAMIC WEATHER (client): rain streaks, drifting fog wisps, ash + embers,
-- looping rain audio, and lightning flashes + thunder rumbles driven by the
-- server's workspace attributes "Weather" and "LightningSeq".
----------------------------------------------------------------
local TweenService = game:GetService("TweenService")
local weather = workspace:GetAttribute("Weather") or "clear"

local function makeWeatherPart(name, size, color, material, transparency)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Transparency = transparency or 0
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = CFrame.new(0, -1000, 0)
	return part
end

-- 1) Rain: 56 pooled glowing streaks recycled in a box around the camera (v69: was 80).
local rainModel = Instance.new("Model")
rainModel.Name = "LocalRain"
local rainDrops = {}
for _ = 1, 56 do
	local part = makeWeatherPart("RainStreak", Vector3.new(0.05, 2.6, 0.05), Color3.fromRGB(158, 186, 214), Enum.Material.Neon, 0.5)
	part.Parent = rainModel
	table.insert(rainDrops, { part = part, x = 0, y = -1000, z = 0, speed = 70, live = false })
end

-- 2) Overcast fog: 10 big soft translucent puffs drifting around the camera.
local mistModel = Instance.new("Model")
mistModel.Name = "LocalMist"
local mistPuffs = {}
for _ = 1, 10 do
	local part = makeWeatherPart("MistWisp", Vector3.new(12, 0.6, 12), Color3.fromRGB(196, 202, 210), Enum.Material.SmoothPlastic, 0.9)
	part.Parent = mistModel
	table.insert(mistPuffs, { part = part, x = 0, y = 0, z = 0, drift = 1.6, bob = 0, live = false })
end

-- 3) Ash fall: 40 slow grey flakes + 10 glowing drifting embers (v69: was 52 + 12).
local ashModel = Instance.new("Model")
ashModel.Name = "LocalAsh"
local ashFlakes = {}
for index = 1, 50 do
	local isEmber = index > 40
	local size = isEmber and (0.1 + math.random() * 0.06) or (0.16 + math.random() * 0.2)
	local part = makeWeatherPart(
		isEmber and "Ember" or "AshFlake",
		Vector3.new(size, size, size),
		isEmber and Color3.fromRGB(255, 124, 46)
			or Color3.fromRGB(150 + math.random(-16, 12), 144 + math.random(-14, 10), 136 + math.random(-12, 10)),
		isEmber and Enum.Material.Neon or Enum.Material.SmoothPlastic,
		isEmber and 0.05 or 0.15
	)
	part.Parent = ashModel
	table.insert(ashFlakes, {
		part = part,
		ember = isEmber,
		x = 0, y = -1000, z = 0,
		ts = math.random() * 6.28,
		drift = (math.random() - 0.5) * 1.6,
		fall = isEmber and (2.4 + math.random() * 2.2) or (5 + math.random() * 4.5),
		live = false,
	})
end

-- Sounds (verified public-domain Roblox audio: "Rain Loop" + "ThunderCloseDist").
local rainSound = Instance.new("Sound")
rainSound.Name = "WeatherRainLoop"
rainSound.SoundId = "rbxassetid://132152136"
rainSound.Looped = true
rainSound.Volume = 0
rainSound.Parent = SoundService
rainSound:Play()

local thunderSound = Instance.new("Sound")
thunderSound.Name = "WeatherThunder"
thunderSound.SoundId = "rbxassetid://167060276"
thunderSound.Looped = false
thunderSound.Volume = 0.4 * MASTER_AUDIO_GAIN
thunderSound.Parent = SoundService

-- Lightning flash overlay (screen-space white pulse; never blocks input).
local flashGui = Instance.new("ScreenGui")
flashGui.Name = "WeatherLightning"
flashGui.ResetOnSpawn = false
flashGui.IgnoreGuiInset = true
flashGui.DisplayOrder = 30
flashGui.Parent = playerGui
local flashFrame = Instance.new("Frame")
flashFrame.Name = "Flash"
flashFrame.Size = UDim2.fromScale(1, 1)
flashFrame.BackgroundColor3 = Color3.fromRGB(214, 228, 255)
flashFrame.BackgroundTransparency = 1
flashFrame.BorderSizePixel = 0
flashFrame.Active = false
flashFrame.Parent = flashGui

-- Shelter detection: when there is a solid roof within 30 studs above the
-- camera (or we are in the hidden cave) rain/ash streaks are hidden and the
-- rain and thunder sound a little muffled.
local weatherSheltered = false
local weatherRayClock = 0
local weatherRayParams = RaycastParams.new()
weatherRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function refreshWeatherSheltered(camera, dt)
	weatherRayClock += dt
	if weatherRayClock < 0.2 then
		return
	end
	weatherRayClock = 0
	local pos = camera.CFrame.Position
	local ch = player.Character
	weatherRayParams.FilterDescendantsInstances = ch and { ch } or {}
	local hit = workspace:Raycast(pos, Vector3.new(0, 36, 0), weatherRayParams)
	weatherSheltered = (hit ~= nil and hit.Distance < 30) or insideHiddenCave(pos)
end

local function lightningFlash(strength)
	flashFrame.BackgroundTransparency = 1 - 0.42 * strength
	TweenService:Create(flashFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
end

local function triggerLightning()
	local strength = weatherSheltered and 0.45 or 1
	lightningFlash(strength)
	if math.random() < 0.45 then
		task.delay(0.11, function()
			lightningFlash(strength * 0.7)
		end)
	end
	-- Thunder arrives a little after the flash, quieter when sheltering indoors.
	task.delay(0.25 + math.random() * 1.0, function()
		thunderSound.PlaybackSpeed = 0.72 + math.random() * 0.3
		thunderSound.Volume = (0.32 + math.random() * 0.16) * (weatherSheltered and 0.55 or 1) * MASTER_AUDIO_GAIN
		thunderSound.TimePosition = 0
		thunderSound:Play()
	end)
end

workspace:GetAttributeChangedSignal("Weather"):Connect(function()
	weather = workspace:GetAttribute("Weather") or "clear"
end)
workspace:GetAttributeChangedSignal("LightningSeq"):Connect(triggerLightning)

local function respawnDrop(drop, camPos, wind)
	drop.x = camPos.X + (math.random() - 0.5) * 64 - wind * 0.5
	drop.z = camPos.Z + (math.random() - 0.5) * 64
	drop.y = camPos.Y + 16 + math.random() * 20
	drop.speed = 62 + math.random() * 24
	drop.live = true
end

local function updateRain(dt, camPos, storm)
	local wind = math.sin(os.clock() * 0.45) * 5 + (storm and 15 or 8)
	local fallExtra = storm and 14 or 0
	for _, drop in ipairs(rainDrops) do
		if not drop.live then
			respawnDrop(drop, camPos, wind)
		end
		local fall = drop.speed + fallExtra
		drop.y -= fall * dt
		drop.x += wind * dt
		if drop.y < camPos.Y - 10 or math.abs(drop.x - camPos.X) > 42 or math.abs(drop.z - camPos.Z) > 40 then
			respawnDrop(drop, camPos, wind)
		end
		local height = storm and 3.2 or 2.6
		drop.part.Size = Vector3.new(0.05, height, 0.05)
		drop.part.CFrame = CFrame.new(drop.x, drop.y, drop.z) * CFrame.Angles(0, 0, -math.atan2(wind, fall))
	end
end

local function respawnPuff(puff, camPos)
	local angle = math.random() * math.pi * 2
	local r = 11 + math.random() * 30
	puff.x = camPos.X + math.cos(angle) * r
	puff.z = camPos.Z + math.sin(angle) * r
	puff.y = 0.9 + math.random() * 1.8
	puff.drift = (math.random() < 0.5 and -1 or 1) * (1.2 + math.random() * 1.6)
	puff.bob = math.random() * 6.28
	puff.live = true
end

local function updateMist(dt, camPos, now)
	for _, puff in ipairs(mistPuffs) do
		if not puff.live then
			respawnPuff(puff, camPos)
		end
		puff.x += puff.drift * dt
		if math.abs(puff.x - camPos.X) > 44 or math.abs(puff.z - camPos.Z) > 44 then
			respawnPuff(puff, camPos)
		end
		puff.part.CFrame = CFrame.new(puff.x, puff.y + math.sin(now * 0.6 + puff.bob) * 0.25, puff.z)
			* CFrame.Angles(0, now * 0.08 + puff.bob, 0)
	end
end

local function respawnAsh(flake, camPos)
	local angle = math.random() * math.pi * 2
	local r = math.random() * 26
	flake.x = camPos.X + math.cos(angle) * r
	flake.z = camPos.Z + math.sin(angle) * r
	flake.y = camPos.Y + (flake.ember and (2 + math.random() * 14) or (5 + math.random() * 18))
	flake.ts = math.random() * 6.28
	flake.live = true
end

local function updateAsh(dt, camPos, now)
	for _, flake in ipairs(ashFlakes) do
		if not flake.live then
			respawnAsh(flake, camPos)
		end
		flake.y -= flake.fall * dt
		flake.x += (flake.drift + math.sin(now * 1.3 + flake.ts) * 1.8) * dt
		flake.z += math.cos(now * 1.1 + flake.ts) * 1.4 * dt
		if flake.y < camPos.Y - 6 or math.abs(flake.x - camPos.X) > 34 or math.abs(flake.z - camPos.Z) > 34 then
			respawnAsh(flake, camPos)
		end
		flake.part.CFrame = CFrame.new(flake.x, flake.y, flake.z)
			* CFrame.Angles(now * (flake.ember and 1.1 or 1.9) + flake.ts, now * 0.8 + flake.ts, 0)
		if flake.ember then
			flake.part.Transparency = 0.05 + 0.25 * (0.5 + 0.5 * math.sin(now * 6 + flake.ts))
		end
	end
end

local rainActive = false
local mistActive = false
local ashActive = false
local weatherFxAccum = 0

RunService.RenderStepped:Connect(function(delta)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	refreshWeatherSheltered(camera, delta)
	local camPos = camera.CFrame.Position
	local isRain = weather == "rain" or weather == "thunderstorm"
	local storm = weather == "thunderstorm"
	local showRain = isRain and not weatherSheltered
	-- Mist puffs stay outdoors too: under a roof you just get the gloomier sky.
	local showMist = weather == "overcast" and not weatherSheltered
	local showAsh = weather == "ashfall" and not weatherSheltered

	if showRain ~= rainActive then
		rainActive = showRain
		rainModel.Parent = showRain and workspace or nil
		for _, drop in ipairs(rainDrops) do
			drop.live = false
		end
	end
	if showMist ~= mistActive then
		mistActive = showMist
		mistModel.Parent = showMist and workspace or nil
		for _, puff in ipairs(mistPuffs) do
			puff.live = false
		end
	end
	if showAsh ~= ashActive then
		ashActive = showAsh
		ashModel.Parent = showAsh and workspace or nil
		for _, flake in ipairs(ashFlakes) do
			flake.live = false
		end
	end
	-- v69: pooled weather parts update at 30 Hz instead of every frame; the
	-- accumulated dt keeps fall/drift speeds identical.
	weatherFxAccum += delta
	if weatherFxAccum >= 1 / 30 then
		local fxDelta = weatherFxAccum
		weatherFxAccum = 0
		if showRain then
			updateRain(fxDelta, camPos, storm)
		end
		if showMist then
			updateMist(fxDelta, camPos, now)
		end
		if showAsh then
			updateAsh(fxDelta, camPos, now)
		end
	end

	-- Smooth rain volume: louder in a storm, muffled under a roof / in the cave.
	local rainTarget = 0
	if isRain then
		rainTarget = (storm and 0.40 or 0.30) * (weatherSheltered and 0.4 or 1) * MASTER_AUDIO_GAIN
	end
	rainSound.Volume += (rainTarget - rainSound.Volume) * math.min(1, delta * 2.2)
	rainSound.PlaybackSpeed = storm and 1.06 or 1.0
end)

-- WEATHER THAT MATTERS (client): a compact badge under the left HUD column
-- (below the MODS line) showing the current weather and what it does, plus
-- the STORM CHARGE countdown and bar during thunderstorms. Hidden in clear
-- weather, in the lobby, while downed and underground - indoor zombies are
-- not affected by weather, same as the compass strip.
----------------------------------------------------------------
do
	local WEATHER_INFO = {
		overcast = {
			title = "OVERCAST FOG",
			effect = "ZOMBIES SPOT YOU AT 35% CLOSER RANGE",
			color = Color3.fromRGB(188, 202, 218),
		},
		rain = {
			title = "RAIN",
			effect = "ZOMBIES SPOT YOU AT 20% CLOSER RANGE\nFIRES BURN OUT 35% FASTER",
			color = Color3.fromRGB(124, 184, 246),
		},
		thunderstorm = {
			title = "THUNDERSTORM",
			effect = "LIGHTNING CHARGES ENERGY WEAPONS +35%",
			color = Color3.fromRGB(255, 224, 122),
		},
		ashfall = {
			title = "ASH FALL",
			effect = "COMPASS LANDMARKS ARE HIDDEN\nNO FORT / HOSPITAL / FOREST MARKERS",
			color = Color3.fromRGB(240, 184, 132),
		},
	}
	local STORM_CHARGE_SECONDS = 10
	local STORM_CHARGE_COLOR = Color3.fromRGB(140, 236, 255)

	local infoGui = Instance.new("ScreenGui")
	infoGui.Name = "WeatherInfoGui"
	infoGui.ResetOnSpawn = false
	infoGui.IgnoreGuiInset = true
	infoGui.DisplayOrder = 17
	infoGui.Parent = playerGui

	local badge = Instance.new("Frame")
	badge.Name = "WeatherBadge"
	badge.Position = UDim2.new(0.015, 0, 0.428, 0)
	badge.Size = UDim2.new(isTouchDevice and 0.28 or 0.24, 0, 0, 44)
	badge.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
	badge.BackgroundTransparency = 0.28
	badge.BorderSizePixel = 0
	badge.Active = false
	badge.Visible = false
	badge.Parent = infoGui

	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0, 6)
	badgeCorner.Parent = badge

	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.Color = Color3.fromRGB(120, 145, 155)
	badgeStroke.Thickness = 1
	badgeStroke.Transparency = 0.28
	badgeStroke.Parent = badge

	local accent = Instance.new("Frame")
	accent.Name = "Accent"
	accent.Position = UDim2.new(0, 0, 0, 4)
	accent.Size = UDim2.new(0, 3, 1, -8)
	accent.BackgroundColor3 = Color3.fromRGB(188, 202, 218)
	accent.BorderSizePixel = 0
	accent.Parent = badge
	local accentCorner = Instance.new("UICorner")
	accentCorner.CornerRadius = UDim.new(1, 0)
	accentCorner.Parent = accent

	local function badgeLabel(name, y, height, font, maxSize, minSize)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.Position = UDim2.new(0, 9, 0, y)
		label.Size = UDim2.new(1, -16, 0, height)
		label.BackgroundTransparency = 1
		label.Font = font
		label.TextScaled = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.Text = ""
		label.Parent = badge
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = maxSize
		limit.MinTextSize = minSize
		limit.Parent = label
		return label
	end
	local badgeTitle = badgeLabel("Title", 3, 13, Enum.Font.GothamBlack, 11, 8)
	local badgeEffect = badgeLabel("Effect", 17, 25, Enum.Font.GothamBold, 9, 7)
	badgeEffect.TextColor3 = Color3.fromRGB(224, 230, 238)
	local chargeLabel = badgeLabel("StormCharge", 43, 11, Enum.Font.GothamBold, 8, 7)
	chargeLabel.TextColor3 = STORM_CHARGE_COLOR
	chargeLabel.Visible = false

	local chargeBarBack = Instance.new("Frame")
	chargeBarBack.Name = "StormChargeBar"
	chargeBarBack.Position = UDim2.new(0, 9, 0, 56)
	chargeBarBack.Size = UDim2.new(1, -16, 0, 4)
	chargeBarBack.BackgroundColor3 = Color3.fromRGB(30, 38, 48)
	chargeBarBack.BorderSizePixel = 0
	chargeBarBack.Visible = false
	chargeBarBack.Parent = badge
	local chargeBarCorner = Instance.new("UICorner")
	chargeBarCorner.CornerRadius = UDim.new(1, 0)
	chargeBarCorner.Parent = chargeBarBack
	local chargeBarFill = Instance.new("Frame")
	chargeBarFill.Name = "Fill"
	chargeBarFill.Size = UDim2.fromScale(0, 1)
	chargeBarFill.BackgroundColor3 = STORM_CHARGE_COLOR
	chargeBarFill.BorderSizePixel = 0
	chargeBarFill.Parent = chargeBarBack
	local chargeFillCorner = Instance.new("UICorner")
	chargeFillCorner.CornerRadius = UDim.new(1, 0)
	chargeFillCorner.Parent = chargeBarFill

	local shownKind = nil
	local badgeColor = Color3.fromRGB(120, 145, 155)
	local chargeAttr = tonumber(workspace:GetAttribute("StormCharge")) or 0
	local chargeSyncAt = os.clock()
	local chargeFlash = 0
	local badgeAccum = 0

	workspace:GetAttributeChangedSignal("StormCharge"):Connect(function()
		chargeAttr = tonumber(workspace:GetAttribute("StormCharge")) or 0
		chargeSyncAt = os.clock()
	end)
	workspace:GetAttributeChangedSignal("StormChargeSeq"):Connect(function()
		chargeFlash = 1
	end)

	local function applyWeather(kind)
		shownKind = kind
		local info = WEATHER_INFO[kind]
		if not info then
			badge.Visible = false
			return
		end
		local storm = kind == "thunderstorm"
		badgeColor = info.color
		badgeTitle.Text = "WEATHER  -  " .. info.title
		badgeTitle.TextColor3 = info.color
		badgeEffect.Text = info.effect
		badgeEffect.Size = UDim2.new(1, -16, 0, storm and 13 or 25)
		accent.BackgroundColor3 = info.color
		badge.Size = UDim2.new(isTouchDevice and 0.28 or 0.24, 0, 0, storm and 64 or 44)
		chargeLabel.Visible = storm
		chargeBarBack.Visible = storm
		chargeBarFill.Visible = storm
		badgeStroke.Color = info.color
		badgeStroke.Thickness = 1
		badgeStroke.Transparency = 0.28
	end

	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		chargeFlash = math.max(0, chargeFlash - dt * 1.8)
		local kind = workspace:GetAttribute("Weather") or "clear"
		if kind ~= shownKind then
			applyWeather(kind)
		end
		local info = WEATHER_INFO[kind]
		if not info then
			if badge.Visible then
				badge.Visible = false
			end
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local panelOpen = overheadMapOpen() or craftPanelOpen() or challengePanelOpen() or teamPanelOpen()
			or (modPanelRef ~= nil and modPanelRef.Visible)
		local visible = humanoid ~= nil and humanoid.Health > 0 and root ~= nil
			and not thirdPersonActive() and root.Position.Y > -20 and not panelOpen
		-- v69: visibility is checked every frame, but the text/bar/stroke writes
		-- only need ~20 Hz.
		badgeAccum += dt
		if badge.Visible ~= visible then
			badge.Visible = visible
			badgeAccum = 1
		end
		if not visible or badgeAccum < 0.05 then
			return
		end
		badgeAccum = 0

		local storm = kind == "thunderstorm"
		-- Smooth countdown between the server's half-second StormCharge updates.
		local charge = math.max(0, chargeAttr - math.max(0, now - chargeSyncAt))
		local chargedOn = storm and charge > 0.05
		if chargedOn then
			local pct = math.clamp(charge / STORM_CHARGE_SECONDS, 0, 1)
			chargeLabel.Text = string.format("STORM CHARGE  %ds  -  ENERGY WEAPONS +35%%", math.ceil(charge - 0.05))
			chargeLabel.TextColor3 = STORM_CHARGE_COLOR
			chargeBarFill.Size = UDim2.fromScale(pct, 1)
			chargeBarFill.BackgroundColor3 = STORM_CHARGE_COLOR
		else
			chargeLabel.Text = "WAITING FOR A LIGHTNING STRIKE..."
			chargeLabel.TextColor3 = Color3.fromRGB(168, 178, 192)
			chargeBarFill.Size = UDim2.fromScale(0, 1)
		end
		-- A fresh strike flashes the badge outline cyan; while charged it keeps
		-- a steady electric tint so you know your energy gun is supercharged.
		local flashMix = math.clamp(chargeFlash, 0, 1)
		local lit = math.max(flashMix, chargedOn and 0.45 or 0)
		badgeStroke.Color = badgeColor:Lerp(STORM_CHARGE_COLOR, lit)
		badgeStroke.Thickness = 1.2 + 2.0 * flashMix
		badgeStroke.Transparency = 0.28 - 0.2 * flashMix
	end)
end

-- CURE PULSE (client): when the infection is ended the server bumps workspace
-- attribute "CurePulseSeq" (with CurePulseX / CurePulseZ at the beacon). Draw
-- two expanding cyan-green domes sweeping over the whole town plus a soft
-- green-white screen flash. Purely cosmetic and local to each player.
do
	local pulseGui = Instance.new("ScreenGui")
	pulseGui.Name = "CurePulseFlash"
	pulseGui.ResetOnSpawn = false
	pulseGui.IgnoreGuiInset = true
	pulseGui.DisplayOrder = 31
	pulseGui.Parent = playerGui
	local pulseFlash = Instance.new("Frame")
	pulseFlash.Name = "Flash"
	pulseFlash.Size = UDim2.fromScale(1, 1)
	pulseFlash.BackgroundColor3 = Color3.fromRGB(176, 255, 222)
	pulseFlash.BackgroundTransparency = 1
	pulseFlash.BorderSizePixel = 0
	pulseFlash.Active = false
	pulseFlash.Parent = pulseGui

	local function playCurePulse(x, z)
		local origin = Vector3.new(tonumber(x) or 0, 6, tonumber(z) or 0)
		for index = 1, 2 do
			local dome = Instance.new("Part")
			dome.Name = "CurePulseDome"
			dome.Shape = Enum.PartType.Ball
			dome.Anchored = true
			dome.CanCollide = false
			dome.CanQuery = false
			dome.CanTouch = false
			dome.CastShadow = false
			dome.Material = Enum.Material.Neon
			dome.Color = index == 1 and Color3.fromRGB(150, 255, 220) or Color3.fromRGB(120, 220, 255)
			dome.Transparency = 0.28
			dome.Size = Vector3.new(6, 6, 6)
			dome.CFrame = CFrame.new(origin)
			dome.Parent = workspace
			local grow = TweenService:Create(
				dome,
				TweenInfo.new(3.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, (index - 1) * 0.5),
				{ Size = Vector3.new(580, 580, 580), Transparency = 1 }
			)
			grow:Play()
			grow.Completed:Connect(function()
				dome:Destroy()
			end)
		end
		pulseFlash.BackgroundTransparency = 0.22
		TweenService:Create(pulseFlash, TweenInfo.new(2.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	end

	workspace:GetAttributeChangedSignal("CurePulseSeq"):Connect(function()
		playCurePulse(workspace:GetAttribute("CurePulseX"), workspace:GetAttribute("CurePulseZ"))
	end)
end

----------------------------------------------------------------
-- HIT FEEDBACK (client): a small white X flashes around the crosshair when
-- one of your shots / swings / throws damages a zombie, and turns red and
-- larger for a kill. Driven by the HitSeq / KillSeq player attributes that the
-- server bumps in damageZombie (only for direct player damage - never for
-- turrets, barbed wire, molotov fire pools or incendiary burn ticks).
----------------------------------------------------------------
do
	local hitGui = Instance.new("ScreenGui")
	hitGui.Name = "HitFeedback"
	hitGui.ResetOnSpawn = false
	hitGui.IgnoreGuiInset = true
	hitGui.DisplayOrder = 26
	hitGui.Parent = playerGui

	local marker = Instance.new("Frame")
	marker.Name = "Hitmarker"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Position = UDim2.fromScale(0.5, 0.5)
	marker.Size = UDim2.fromOffset(48, 48)
	marker.BackgroundTransparency = 1
	marker.BorderSizePixel = 0
	marker.Visible = false
	marker.Parent = hitGui

	local bars = {}
	for _, corner in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		local bar = Instance.new("Frame")
		bar.Name = "Tick"
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		bar.Rotation = (corner[1] == corner[2]) and -45 or 45
		bar.Parent = marker
		table.insert(bars, { frame = bar, ox = corner[1] * 10, oy = corner[2] * 10 })
	end

	local ENERGY_GUNS = { tesla = true, railgun = true, plasma = true, frostcannon = true }
	local hitStart = 0
	local hitIsKill = false
	local hitCharged = false

	local function triggerHit(isKill)
		local now = os.clock()
		-- STORM CHARGE (thunderstorm): hits from ENERGY weapons flash electric cyan.
		local equipped = player:GetAttribute("EquippedWeapon") or ""
		local charged = ENERGY_GUNS[equipped] == true
			and (tonumber(workspace:GetAttribute("StormCharge")) or 0) > 0
		if isKill then
			hitIsKill = true
			hitCharged = charged
			hitStart = now
		else
			-- A kill bump arrives right after its hit bump; do not downgrade it
			-- to a plain hit in that case.
			if hitIsKill and now - hitStart < 0.08 then
				return
			end
			hitIsKill = false
			hitCharged = charged
			hitStart = now
		end
	end

	player:GetAttributeChangedSignal("HitSeq"):Connect(function()
		triggerHit(false)
	end)
	player:GetAttributeChangedSignal("KillSeq"):Connect(function()
		triggerHit(true)
	end)

	RunService.RenderStepped:Connect(function()
		if hitStart <= 0 then
			return
		end
		local elapsed = os.clock() - hitStart
		local duration = hitIsKill and 0.42 or 0.24
		if elapsed >= duration then
			hitStart = 0
			marker.Visible = false
			return
		end
		local t = elapsed / duration
		local alpha = math.clamp((1 - t) * 1.2, 0, 1)
		local punch = math.min(1, t * 6)
		local chargedHit = hitCharged and not hitIsKill
		local scale = hitIsKill and (1.45 - 0.4 * punch) or ((chargedHit and 1.38 or 1.25) - 0.25 * punch)
		local color
		if hitIsKill then
			color = Color3.fromRGB(255, 110, 84)
		elseif chargedHit then
			color = Color3.fromRGB(132, 238, 255)
		else
			color = Color3.fromRGB(255, 255, 255)
		end
		local length = (hitIsKill and 13 or (chargedHit and 11.5 or 10)) * scale
		local thickness = hitIsKill and 3.5 or (chargedHit and 3.4 or 3)
		marker.Visible = true
		for _, entry in ipairs(bars) do
			entry.frame.Size = UDim2.fromOffset(thickness, length)
			entry.frame.Position = UDim2.new(0.5, entry.ox * scale, 0.5, entry.oy * scale)
			entry.frame.BackgroundColor3 = color
			entry.frame.BackgroundTransparency = 1 - alpha
		end
	end)
end

----------------------------------------------------------------
-- COMPASS + LANDMARK / OBJECTIVE MARKERS (client)
----------------------------------------------------------------
-- A slim strip above the hint line that shows which way you are facing
-- (N / NE / E / ...) and where the big fixed places are: FORT, HOSPITAL and
-- the North FOREST. During the End the Infection finale it also points at your
-- current goal (Cure Core, CURE LAB, SYNTHESIZER, Cure Serum, BEACON, carrier)
-- from the ObjectiveX / ObjectiveZ / ObjectiveLabel player attributes the
-- server sets in updateHUD. Hidden in the lobby and down in the bunker.
do
	local TextService = game:GetService("TextService")
	local SPAN_HALF = 68 -- degrees shown to either side of the centre notch

	local compassGui = Instance.new("ScreenGui")
	compassGui.Name = "CompassGui"
	compassGui.ResetOnSpawn = false
	compassGui.IgnoreGuiInset = true
	compassGui.DisplayOrder = 18
	compassGui.Parent = playerGui

	local STRIP_W = isTouchDevice and 250 or 340
	local STRIP_H = 28
	local strip = Instance.new("Frame")
	strip.Name = "Strip"
	strip.AnchorPoint = Vector2.new(0.5, 1)
	strip.Position = isTouchDevice and UDim2.new(0.5, 0, 1, -284) or UDim2.new(0.5, 0, 1, -54)
	strip.Size = UDim2.fromOffset(STRIP_W, STRIP_H)
	strip.BackgroundColor3 = Color3.fromRGB(10, 14, 18)
	strip.BackgroundTransparency = 0.32
	strip.BorderSizePixel = 0
	strip.Active = false
	strip.Parent = compassGui

	local stripCorner = Instance.new("UICorner")
	stripCorner.CornerRadius = UDim.new(0, 8)
	stripCorner.Parent = strip

	local stripStroke = Instance.new("UIStroke")
	stripStroke.Color = Color3.fromRGB(120, 145, 155)
	stripStroke.Thickness = 1
	stripStroke.Transparency = 0.62
	stripStroke.Parent = strip

	-- Centre notch: the exact direction the camera is facing.
	local notch = Instance.new("Frame")
	notch.Name = "Notch"
	notch.AnchorPoint = Vector2.new(0.5, 0)
	notch.Position = UDim2.new(0.5, 0, 0, 0)
	notch.Size = UDim2.fromOffset(2, 6)
	notch.BackgroundColor3 = Color3.fromRGB(255, 236, 200)
	notch.BackgroundTransparency = 0.3
	notch.BorderSizePixel = 0
	notch.ZIndex = 4
	notch.Parent = strip

	local function makeLabel(name, color, zindex, textSize)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextSize = textSize or 9
		label.TextColor3 = color
		label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		label.TextStrokeTransparency = 0.55
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.Size = UDim2.fromOffset(8, 13)
		label.Text = ""
		label.Visible = false
		label.ZIndex = zindex or 1
		label.Parent = strip
		return label
	end

	local widthCache = {}
	local function textWidth(text, size)
		local key = size .. "|" .. text
		local cached = widthCache[key]
		if cached then
			return cached
		end
		local ok, bounds = pcall(function()
			return TextService:GetTextSize(text, size, Enum.Font.GothamBold, Vector2.new(1000, 40))
		end)
		local width
		if ok and bounds then
			width = bounds.X
		else
			width = #text * size * 0.62
		end
		if #widthCache > 600 then
			table.clear(widthCache)
		end
		widthCache[key] = width
		return width
	end

	local function wrap180(angle)
		return ((angle + 180) % 360) - 180
	end

	-- North is +Z (the North Forest is north), east is +X - the same compass
	-- the map signs and the README use.
	local CARDINALS = {
		{ text = "N", bearing = 0, color = Color3.fromRGB(255, 150, 120), size = 10 },
		{ text = "NE", bearing = 45, color = Color3.fromRGB(160, 174, 184), size = 8 },
		{ text = "E", bearing = 90, color = Color3.fromRGB(232, 238, 242), size = 10 },
		{ text = "SE", bearing = 135, color = Color3.fromRGB(160, 174, 184), size = 8 },
		{ text = "S", bearing = 180, color = Color3.fromRGB(232, 238, 242), size = 10 },
		{ text = "SW", bearing = 225, color = Color3.fromRGB(160, 174, 184), size = 8 },
		{ text = "W", bearing = 270, color = Color3.fromRGB(232, 238, 242), size = 10 },
		{ text = "NW", bearing = 315, color = Color3.fromRGB(160, 174, 184), size = 8 },
	}
	local LANDMARKS = {
		{ text = "FORT", x = 0, z = -34, color = Color3.fromRGB(255, 196, 120) },
		{ text = "HOSPITAL", x = 0, z = -260, color = Color3.fromRGB(255, 140, 130) },
		{ text = "FOREST", x = 0, z = 286, color = Color3.fromRGB(150, 224, 170) },
	}

	local cardinalLabels = {}
	for index, info in ipairs(CARDINALS) do
		cardinalLabels[index] = makeLabel("Cardinal" .. index, info.color, 1, info.size)
	end
	local landmarkLabels = {}
	for index, info in ipairs(LANDMARKS) do
		landmarkLabels[index] = makeLabel("Landmark" .. index, info.color, 2, 9)
	end
	local waypointLabel = makeLabel("Waypoint", Color3.fromRGB(130, 255, 225), 3, 9)
	local ashLabel = makeLabel("AshfallNote", Color3.fromRGB(238, 184, 128), 4, 9)
	ashLabel.TextXAlignment = Enum.TextXAlignment.Center

	-- Clicking / tapping the compass strip opens the overhead map (N does the
	-- same on a keyboard).
	local mapLink = Instance.new("TextButton")
	mapLink.Name = "MapLink"
	mapLink.Size = UDim2.fromScale(1, 1)
	mapLink.BackgroundTransparency = 1
	mapLink.Text = ""
	mapLink.AutoButtonColor = false
	mapLink.BorderSizePixel = 0
	mapLink.Active = true
	mapLink.ZIndex = 8
	mapLink.Parent = strip
	mapLink.Activated:Connect(function()
		toggleOverheadMap()
	end)

	local function placeOnStrip(label, bearing, heading, text, baseColor, dist)
		local rel = wrap180(bearing - heading)
		local clamped = math.clamp(rel, -SPAN_HALF, SPAN_HALF)
		local shown = string.format("%s  %d", text, math.floor((dist or 0) + 0.5))
		if rel < -SPAN_HALF then
			shown = "< " .. shown
		elseif rel > SPAN_HALF then
			shown = shown .. " >"
		end
		local width = textWidth(shown, 9)
		local usable = STRIP_W * 0.5 - 32
		local centerX = STRIP_W * 0.5 + (clamped / SPAN_HALF) * usable
		local left = math.clamp(centerX - width * 0.5, 3, math.max(3, STRIP_W - width - 3))
		label.Text = shown
		label.Position = UDim2.fromOffset(left, 12)
		label.Size = UDim2.fromOffset(width + 4, 13)
		label.TextColor3 = baseColor
		label.TextTransparency = (rel < -SPAN_HALF or rel > SPAN_HALF) and 0.28 or 0
		label.Visible = true
	end

	local lastHeading = 0
	local cardinalWidths = {}
	for index, info in ipairs(CARDINALS) do
		cardinalWidths[index] = textWidth(info.text, info.size)
	end
	local compassAccum = 0
	RunService.RenderStepped:Connect(function(delta)
		local character = player.Character
		local camera = workspace.CurrentCamera
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not camera or not root or not humanoid or humanoid.Health <= 0
			or thirdPersonActive()
			or root.Position.Y < -20 then
			if compassGui.Enabled then
				compassGui.Enabled = false
			end
			compassAccum = 0
			return
		end
		if not compassGui.Enabled then
			compassGui.Enabled = true
			compassAccum = 0.05
		end
		-- v69: the compass strip only needs ~20 updates a second, not one per
		-- frame; cardinal label widths are precomputed once above.
		compassAccum += delta or 0
		if compassAccum < 0.05 then
			return
		end
		compassAccum = 0
		local look = camera.CFrame.LookVector
		if math.abs(look.X) + math.abs(look.Z) > 0.02 then
			lastHeading = math.deg(math.atan2(look.X, look.Z))
		end
		local heading = lastHeading
		local px, pz = root.Position.X, root.Position.Z

		for index, info in ipairs(CARDINALS) do
			local label = cardinalLabels[index]
			local rel = wrap180(info.bearing - heading)
			if math.abs(rel) <= SPAN_HALF then
				local usable = STRIP_W * 0.5 - 14
				local x = STRIP_W * 0.5 + (rel / SPAN_HALF) * usable
				local w = cardinalWidths[index]
				label.Text = info.text
				label.Position = UDim2.fromOffset(math.clamp(x - w * 0.5, 2, STRIP_W - w - 2), info.size >= 10 and 1 or 3)
				label.Size = UDim2.fromOffset(w + 4, 12)
				label.TextColor3 = info.color
				label.Visible = true
			else
				label.Visible = false
			end
		end

		-- ASH FALL hides the fixed FORT / HOSPITAL / FOREST landmarks and turns
		-- the strip ashen; the finale waypoint (if any) still works. The weather
		-- badge under the left HUD column explains why the landmarks vanished.
		local ashfall = workspace:GetAttribute("Weather") == "ashfall"
		local wlabel = player:GetAttribute("ObjectiveLabel")
		local wx = tonumber(player:GetAttribute("ObjectiveX"))
		local wz = tonumber(player:GetAttribute("ObjectiveZ"))
		local hasWaypoint = wlabel ~= nil and wx ~= nil and wz ~= nil

		if ashfall then
			for index = 1, #LANDMARKS do
				landmarkLabels[index].Visible = false
			end
			stripStroke.Color = Color3.fromRGB(214, 160, 118)
			stripStroke.Transparency = 0.3
			if hasWaypoint then
				ashLabel.Visible = false
			else
				local ashText = "ASH FALL  -  COMPASS LANDMARKS LOST"
				local aw = textWidth(ashText, 9)
				ashLabel.Text = ashText
				ashLabel.Size = UDim2.fromOffset(aw + 4, 13)
				ashLabel.Position = UDim2.fromOffset(math.floor((STRIP_W - aw) * 0.5), 12)
				ashLabel.TextColor3 = Color3.fromRGB(238, 184, 128)
				ashLabel.Visible = true
			end
		else
			ashLabel.Visible = false
			stripStroke.Color = Color3.fromRGB(120, 145, 155)
			stripStroke.Transparency = 0.62
			for index, info in ipairs(LANDMARKS) do
				local dx, dz = info.x - px, info.z - pz
				local dist = math.sqrt(dx * dx + dz * dz)
				local bearing = math.deg(math.atan2(dx, dz))
				placeOnStrip(landmarkLabels[index], bearing, heading, info.text, info.color, dist)
			end
		end

		if hasWaypoint then
			local dx, dz = wx - px, wz - pz
			local dist = math.sqrt(dx * dx + dz * dz)
			local bearing = math.deg(math.atan2(dx, dz))
			placeOnStrip(waypointLabel, bearing, heading, wlabel, Color3.fromRGB(130, 255, 225), dist)
			local offEdge = math.abs(wrap180(bearing - heading)) > SPAN_HALF
			local pulse = 0.5 + 0.5 * math.sin(os.clock() * 5)
			waypointLabel.TextTransparency = offEdge and 0.25 or (pulse * 0.22)
		else
			waypointLabel.Visible = false
		end
	end)
end

----------------------------------------------------------------
-- DOWNED OVERLAY (client): red pulsing screen edges while the server has you
-- downed (player attribute "Downed"), and a short green flash when you get
-- back up. The camera switches to third person and the crosshair hides through
-- the same attribute (see thirdPersonActive / refreshCrosshair above).
----------------------------------------------------------------
do
	local downGui = Instance.new("ScreenGui")
	downGui.Name = "DownedOverlay"
	downGui.ResetOnSpawn = false
	downGui.IgnoreGuiInset = true
	downGui.DisplayOrder = 27
	downGui.Enabled = false
	downGui.Parent = playerGui

	local edges = {}
	local function makeEdge(name, size, position, anchor)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.Size = size
		frame.Position = position
		frame.AnchorPoint = anchor or Vector2.new(0, 0)
		frame.BackgroundColor3 = Color3.fromRGB(130, 18, 12)
		frame.BackgroundTransparency = 0.72
		frame.BorderSizePixel = 0
		frame.Active = false
		frame.Parent = downGui
		table.insert(edges, frame)
	end
	makeEdge("Top", UDim2.fromScale(1, 0.16), UDim2.fromScale(0, 0))
	makeEdge("Bottom", UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 1), Vector2.new(0, 1))
	makeEdge("Left", UDim2.fromScale(0.1, 1), UDim2.fromScale(0, 0))
	makeEdge("Right", UDim2.fromScale(0.1, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0))

	local wasDowned = false
	local reviveFlashUntil = 0

	player:GetAttributeChangedSignal("Downed"):Connect(function()
		local downed = player:GetAttribute("Downed") == true
		if wasDowned and not downed then
			reviveFlashUntil = os.clock() + 0.55
		end
		wasDowned = downed
	end)

	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local downed = player:GetAttribute("Downed") == true
		if not downed and now >= reviveFlashUntil and not wasDowned and not downGui.Enabled then
			return
		end
		if downed then
			wasDowned = true
			downGui.Enabled = true
			local pulse = 0.5 + 0.5 * math.sin(now * 5.5)
			local transparency = 0.62 + pulse * 0.14
			for _, edge in ipairs(edges) do
				edge.BackgroundColor3 = Color3.fromRGB(130, 18, 12)
				edge.BackgroundTransparency = transparency
			end
		elseif now < reviveFlashUntil then
			downGui.Enabled = true
			local alpha = (reviveFlashUntil - now) / 0.55
			for _, edge in ipairs(edges) do
				edge.BackgroundColor3 = Color3.fromRGB(120, 235, 170)
				edge.BackgroundTransparency = 1 - alpha * 0.45
			end
		else
			if downGui.Enabled then
				downGui.Enabled = false
			end
			if wasDowned then
				wasDowned = false
			end
		end
	end)
end

----------------------------------------------------------------
-- LOW-HP WARNING + HIT DIRECTION (client)
-- Below 35% HP the screen edges pulse red like a heartbeat (faster and
-- deeper below 15% - "CRITICAL HEALTH") and a warning appears under the
-- crosshair. While downed the Downed overlay takes over. Every landed hit
-- also flashes the edges; when the server included HurtFromX / HurtFromZ
-- (bumped with HurtSeq), a red chevron around the crosshair points toward the
-- attacker for about a second - up to 4 at once, refreshed on every hit, and
-- it keeps tracking the source as you turn the camera.
----------------------------------------------------------------
do
	local WARN_FRACTION = 0.35
	local CRITICAL_FRACTION = 0.15
	local ARROW_LIFE = 0.95
	local ARROW_SLOTS = 4

	local lowGui = Instance.new("ScreenGui")
	lowGui.Name = "LowHealthWarning"
	lowGui.ResetOnSpawn = false
	lowGui.IgnoreGuiInset = true
	lowGui.DisplayOrder = 25
	lowGui.Parent = playerGui

	-- 1) Red screen-edge vignette: 4 edge frames with UIGradient fading toward
	-- the middle of the screen, so it reads as a soft vignette, not 4 bars.
	local function makeEdge(name, size, position, anchor, rotation)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.Size = size
		frame.Position = position
		frame.AnchorPoint = anchor
		frame.BackgroundColor3 = Color3.fromRGB(255, 60, 44)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Active = false
		frame.Parent = lowGui
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = rotation
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.45, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		gradient.Parent = frame
		return frame
	end
	local edgeTop = makeEdge("Top", UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0), Vector2.new(0, 0), 90)
	local edgeBottom = makeEdge("Bottom", UDim2.fromScale(1, 0.32), UDim2.fromScale(0, 1), Vector2.new(0, 1), 270)
	local edgeLeft = makeEdge("Left", UDim2.fromScale(0.24, 1), UDim2.fromScale(0, 0), Vector2.new(0, 0), 0)
	local edgeRight = makeEdge("Right", UDim2.fromScale(0.24, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180)
	local edges = { edgeTop, edgeBottom, edgeLeft, edgeRight }

	-- 2) Warning text: sits below the crosshair, outside the arrow ring.
	local warnTitle = Instance.new("TextLabel")
	warnTitle.Name = "WarningTitle"
	warnTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	warnTitle.Position = UDim2.new(0.5, 0, 0.5, 150)
	warnTitle.Size = UDim2.new(1, -60, 0, 32)
	warnTitle.BackgroundTransparency = 1
	warnTitle.Font = Enum.Font.GothamBlack
	warnTitle.TextScaled = true
	warnTitle.TextColor3 = Color3.fromRGB(255, 96, 78)
	warnTitle.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	warnTitle.TextStrokeTransparency = 1
	warnTitle.TextTransparency = 1
	warnTitle.Text = "LOW HEALTH"
	warnTitle.Visible = false
	warnTitle.Parent = lowGui
	local warnTitleLimit = Instance.new("UITextSizeConstraint")
	warnTitleLimit.MaxTextSize = 18
	warnTitleLimit.MinTextSize = 10
	warnTitleLimit.Parent = warnTitle

	local warnSub = Instance.new("TextLabel")
	warnSub.Name = "WarningSub"
	warnSub.AnchorPoint = Vector2.new(0.5, 0.5)
	warnSub.Position = UDim2.new(0.5, 0, 0.5, 178)
	warnSub.Size = UDim2.new(1, -30, 0, 22)
	warnSub.BackgroundTransparency = 1
	warnSub.Font = Enum.Font.GothamBold
	warnSub.TextScaled = true
	warnSub.TextColor3 = Color3.fromRGB(255, 226, 206)
	warnSub.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	warnSub.TextStrokeTransparency = 1
	warnSub.TextTransparency = 1
	warnSub.Text = ""
	warnSub.Visible = false
	warnSub.Parent = lowGui
	local warnSubLimit = Instance.new("UITextSizeConstraint")
	warnSubLimit.MaxTextSize = 10
	warnSubLimit.MinTextSize = 7
	warnSubLimit.Parent = warnSub

	-- 3) Hit-direction arrows: a red chevron per recent hit, drawn on a ring
	-- around the crosshair pointing outward toward the damage source.
	local arrowGui = Instance.new("ScreenGui")
	arrowGui.Name = "IncomingDamageArrows"
	arrowGui.ResetOnSpawn = false
	arrowGui.IgnoreGuiInset = true
	arrowGui.DisplayOrder = 28
	arrowGui.Parent = playerGui

	local function makeArrow(index)
		local holder = Instance.new("Frame")
		holder.Name = "HitArrow" .. index
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Size = UDim2.fromOffset(34, 34)
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Visible = false
		holder.Parent = arrowGui
		local function makeBar(name, offsetX, rotation)
			local bar = Instance.new("Frame")
			bar.Name = name
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.new(0.5, offsetX, 0.5, 0)
			bar.Size = UDim2.fromOffset(5, 21)
			bar.BackgroundColor3 = Color3.fromRGB(255, 92, 70)
			bar.BorderSizePixel = 0
			bar.Rotation = rotation
			bar.Parent = holder
			return bar
		end
		-- Left bar leans right (+42) and right bar leans left (-42): they meet
		-- at the top like a "^" chevron, so holder.Rotation = 0 points ahead.
		local barL = makeBar("BarL", -7, 42)
		local barR = makeBar("BarR", 7, -42)
		return {
			holder = holder,
			barL = barL,
			barR = barR,
			start = 0,
			fromX = 0,
			fromZ = 0,
			dmg = 0,
			active = false,
		}
	end

	local arrowSlots = {}
	for index = 1, ARROW_SLOTS do
		arrowSlots[index] = makeArrow(index)
	end
	local nextArrow = 1
	local lastHurtSeq = tonumber(player:GetAttribute("HurtSeq")) or 0
	local hitFlash = 0
	local smoothed = 0
	local textShown = 0
	local warnState = 0
	local lowHpFxActive = false

	RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local downed = player:GetAttribute("Downed") == true
		local inLobby = player:GetAttribute("LobbyThirdPerson") == true
		local alive = humanoid ~= nil and humanoid.Health > 0 and not downed and not inLobby

		-- A landed hit: flash the edges and, if the server sent a source
		-- position, start an arrow toward it.
		hitFlash = math.max(0, hitFlash - dt * 3.2)
		local hurtSeq = tonumber(player:GetAttribute("HurtSeq")) or 0
		if hurtSeq ~= lastHurtSeq then
			lastHurtSeq = hurtSeq
			hitFlash = 1
			local fx = tonumber(player:GetAttribute("HurtFromX"))
			local fz = tonumber(player:GetAttribute("HurtFromZ"))
			if fx and fz then
				local slot = arrowSlots[nextArrow]
				nextArrow = nextArrow % ARROW_SLOTS + 1
				slot.fromX = fx
				slot.fromZ = fz
				slot.dmg = tonumber(player:GetAttribute("HurtAmt")) or 0
				slot.start = now
				slot.active = true
			end
		end

		-- Low-HP state: 0 at full health, 0.35 just below 35%, 1 at 1 HP.
		local frac = 1
		if alive and humanoid.MaxHealth > 0 then
			frac = humanoid.Health / humanoid.MaxHealth
		end
		local target = 0
		if alive and frac < WARN_FRACTION then
			target = 0.35 + 0.65 * math.clamp(1 - frac / WARN_FRACTION, 0, 1)
		end
		if alive then
			smoothed += (target - smoothed) * math.min(1, dt * 5.5)
		else
			smoothed = 0
		end
		local textTarget = (alive and frac < WARN_FRACTION) and 1 or 0
		textShown += (textTarget - textShown) * math.min(1, dt * 8)
		if not alive then
			textShown = 0
		end

		-- v69: at full health with no hit flash or arrows, skip the per-frame
		-- beat maths, edge colours, warning layout and arrow math; clear the
		-- visuals once when fading to nothing.
		local anyArrow = false
		for _, slot in ipairs(arrowSlots) do
			if slot.active then
				anyArrow = true
				break
			end
		end
		if not anyArrow and (not alive or (smoothed < 0.001 and textShown < 0.02 and hitFlash < 0.001)) then
			if lowHpFxActive then
				lowHpFxActive = false
				smoothed = 0
				textShown = 0
				hitFlash = 0
				warnState = 0
				for _, edge in ipairs(edges) do
					edge.BackgroundTransparency = 1
				end
				warnTitle.Visible = false
				warnSub.Visible = false
				for _, slot in ipairs(arrowSlots) do
					slot.active = false
					slot.holder.Visible = false
				end
			end
			return
		end
		lowHpFxActive = true

		-- Double-beat "lub-dub" pulse; faster as health drops.
		local rate = 1.0 + 0.7 * smoothed
		local phase = (now * rate) % 1
		local beat = math.exp(-((phase - 0.08) / 0.06) ^ 2) + 0.62 * math.exp(-((phase - 0.27) / 0.08) ^ 2)
		beat = math.min(1, beat)

		local criticalMix = alive and math.clamp(1 - frac / CRITICAL_FRACTION, 0, 1) or 0
		local critical = alive and frac <= CRITICAL_FRACTION and frac < WARN_FRACTION
		local edgeColor = Color3.fromRGB(
			255,
			math.floor(74 - 36 * criticalMix),
			math.floor(58 - 30 * criticalMix)
		)
		local lowAlpha = smoothed * (0.40 + 0.55 * beat)
		local flashAlpha = hitFlash * 0.45
		local alpha = 0
		if alive then
			alpha = math.clamp(math.max(lowAlpha, flashAlpha), 0, 0.92)
		end
		for _, edge in ipairs(edges) do
			edge.BackgroundColor3 = edgeColor
			edge.BackgroundTransparency = 1 - alpha
		end

		-- Warning text + placement relative to the arrow ring.
		local camera = workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local arrowRadius = math.clamp(math.min(viewport.X, viewport.Y) * 0.155, 52, 112)
		local titleOffset = arrowRadius + 44
		warnTitle.Position = UDim2.new(0.5, 0, 0.5, titleOffset)
		warnSub.Position = UDim2.new(0.5, 0, 0.5, titleOffset + 28)
		local wantState = 0
		if alive and frac < WARN_FRACTION and textShown > 0.02 then
			wantState = critical and 2 or 1
		end
		if wantState ~= warnState then
			warnState = wantState
			if wantState == 2 then
				warnTitle.Text = "CRITICAL HEALTH"
				warnSub.Text = "FIND A MEDKIT NOW - ONE MORE HIT MAY DOWN YOU"
			elseif wantState == 1 then
				warnTitle.Text = "LOW HEALTH"
				warnSub.Text = "EAT FOOD OR GRAB A MEDKIT TO HEAL"
			end
		end
		local textAlpha = math.clamp(textShown * (0.72 + 0.28 * beat), 0, 1)
		local showText = textShown > 0.02
		warnTitle.Visible = showText
		warnSub.Visible = showText
		if showText then
			warnTitle.TextColor3 = Color3.fromRGB(
				255,
				math.floor(96 - 34 * criticalMix),
				math.floor(78 - 28 * criticalMix)
			)
			warnTitle.TextTransparency = 1 - textAlpha
			warnTitle.TextStrokeTransparency = 1 - textAlpha * 0.8
			warnSub.TextTransparency = 1 - textAlpha * 0.95
			warnSub.TextStrokeTransparency = 1 - textAlpha * 0.75
		end

		-- Hit-direction arrows (skipped when downed / dead / in the lobby).
		local canArrows = alive and camera ~= nil and root ~= nil
		for _, slot in ipairs(arrowSlots) do
			if slot.active then
				local elapsed = now - slot.start
				if elapsed >= ARROW_LIFE or not canArrows then
					slot.active = false
					slot.holder.Visible = false
				else
					local t = elapsed / ARROW_LIFE
					local dx = slot.fromX - root.Position.X
					local dz = slot.fromZ - root.Position.Z
					local mag = math.sqrt(dx * dx + dz * dz)
					local nx, nz = 0, 1
					if mag > 0.001 then
						nx, nz = dx / mag, dz / mag
					end
					local look = camera.CFrame.LookVector
					local flatLook = Vector3.new(look.X, 0, look.Z)
					if flatLook.Magnitude < 0.001 then
						flatLook = Vector3.new(0, 0, 1)
					end
					flatLook = flatLook.Unit
					local right = camera.CFrame.RightVector
					local flatRight = Vector3.new(right.X, 0, right.Z)
					if flatRight.Magnitude < 0.001 then
						flatRight = Vector3.new(1, 0, 0)
					end
					flatRight = flatRight.Unit
					local forwardDot = nx * flatLook.X + nz * flatLook.Z
					local rightDot = nx * flatRight.X + nz * flatRight.Z
					local rel = math.atan2(rightDot, forwardDot) -- 0 ahead, +pi/2 right
					local grow = 0.82 + 0.26 * math.min(1, t * 2.2)
					local px = math.sin(rel) * arrowRadius * grow
					local py = -math.cos(rel) * arrowRadius * grow
					local fade = math.clamp((1 - t) * 1.6, 0, 1)
					local punch = 1
						+ 0.35 * math.clamp(1 - t * 5, 0, 1)
						+ 0.22 * math.clamp(slot.dmg / 40, 0, 1)
					slot.holder.Position = UDim2.new(0.5, px, 0.5, py)
					slot.holder.Rotation = math.deg(rel)
					slot.holder.Visible = true
					slot.barL.Size = UDim2.fromOffset(5 * punch, 21 * punch)
					slot.barR.Size = UDim2.fromOffset(5 * punch, 21 * punch)
					slot.barL.Position = UDim2.new(0.5, -7 * punch, 0.5, 0)
					slot.barR.Position = UDim2.new(0.5, 7 * punch, 0.5, 0)
					slot.barL.BackgroundTransparency = 1 - fade
					slot.barR.BackgroundTransparency = 1 - fade
				end
			end
		end
	end)
end

----------------------------------------------------------------
-- OVERHEAD MAP (client, v56)
-- Press N or click / tap the compass strip to open a top-down map of the
-- neighbourhood: roads, park, forest, lake, graveyard and every building
-- (houses / shops / landmarks coloured by kind), with fixed landmark labels,
-- a live gold "you" arrow that moves and turns with you, and the mint finale
-- goal marker when there is one. The layout comes from the server (MapAction
-- "request" -> "data") because the 15 random buildings change every server.
-- Opening the map pauses firing while it is up; Esc-like close via N, the X
-- button, or clicking the dark backdrop.
----------------------------------------------------------------
do
	local MAP_W = 440
	local MAP_H = 616
	local WORLD_W = 480
	local WORLD_H = 672
	local PX_PER_STUD = MAP_W / WORLD_W -- 0.9167 px per stud on both axes
	local mapBounds = { minX = -240, maxX = 240, minZ = -330, maxZ = 342 }

	local AREA_COLORS = {
		fort = Color3.fromRGB(58, 54, 42),
		forest = Color3.fromRGB(26, 52, 38),
		park = Color3.fromRGB(30, 50, 36),
		graveyard = Color3.fromRGB(48, 46, 52),
		lake = Color3.fromRGB(28, 62, 92),
	}
	local BUILDING_COLORS = {
		house = Color3.fromRGB(96, 118, 140),
		shop = Color3.fromRGB(150, 134, 104),
		hospital = Color3.fromRGB(212, 86, 88),
		school = Color3.fromRGB(224, 168, 92),
		police = Color3.fromRGB(104, 156, 226),
		farm = Color3.fromRGB(216, 114, 84),
		kennel = Color3.fromRGB(148, 196, 148),
		diner = Color3.fromRGB(190, 160, 104),
		gas = Color3.fromRGB(190, 160, 104),
		warehouse = Color3.fromRGB(190, 160, 104),
	}
	local LABEL_COLORS = {
		gold = Color3.fromRGB(255, 214, 120),
		red = Color3.fromRGB(255, 140, 130),
		blue = Color3.fromRGB(140, 196, 255),
		orange = Color3.fromRGB(255, 162, 108),
		green = Color3.fromRGB(160, 236, 176),
		white = Color3.fromRGB(236, 240, 246),
		gray = Color3.fromRGB(176, 182, 194),
		road = Color3.fromRGB(200, 206, 216),
		forest = Color3.fromRGB(156, 216, 172),
	}
	local LABEL_SIZES = {
		big = { w = 108, h = 15, fs = 11 },
		mid = { w = 80, h = 12, fs = 9 },
		small = { w = 84, h = 10, fs = 8 },
		road = { w = 86, h = 9, fs = 7 },
		tiny = { w = 210, h = 9, fs = 7 },
	}

	local mapGui = Instance.new("ScreenGui")
	mapGui.Name = "OverheadMap"
	mapGui.ResetOnSpawn = false
	mapGui.IgnoreGuiInset = true
	mapGui.DisplayOrder = 24
	mapGui.Enabled = false
	mapGui.Parent = playerGui

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(4, 6, 10)
	backdrop.BackgroundTransparency = 0.35
	backdrop.BorderSizePixel = 0
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Active = true
	backdrop.Parent = mapGui
	backdrop.Activated:Connect(function()
		if overheadMapActive then
			mapToggleRef()
		end
	end)

	local holder = Instance.new("Frame")
	holder.Name = "MapHolder"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(500, 740)
	holder.BackgroundTransparency = 1
	holder.Parent = mapGui
	local holderScale = Instance.new("UIScale")
	holderScale.Scale = 0.9
	holderScale.Parent = holder

	local panel = Instance.new("Frame")
	panel.Name = "MapPanel"
	panel.Size = UDim2.fromScale(1, 1)
	panel.BackgroundColor3 = Color3.fromRGB(12, 16, 23)
	panel.BackgroundTransparency = 0.03
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Parent = holder
	local panelCorner = Instance.new("UICorner")
	panelCorner.CornerRadius = UDim.new(0, 16)
	panelCorner.Parent = panel
	local panelStroke = Instance.new("UIStroke")
	panelStroke.Color = Color3.fromRGB(140, 180, 200)
	panelStroke.Thickness = 2
	panelStroke.Transparency = 0.3
	panelStroke.Parent = panel

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Position = UDim2.fromOffset(28, 12)
	title.Size = UDim2.fromOffset(260, 30)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(232, 240, 248)
	title.Text = "TOWN MAP"
	title.Parent = panel
	local titleLimit = Instance.new("UITextSizeConstraint")
	titleLimit.MaxTextSize = 16
	titleLimit.Parent = title

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Position = UDim2.fromOffset(28, 42)
	subtitle.Size = UDim2.fromOffset(380, 16)
	subtitle.BackgroundTransparency = 1
	subtitle.Font = Enum.Font.GothamBold
	subtitle.TextScaled = true
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.TextColor3 = Color3.fromRGB(166, 178, 194)
	subtitle.Text = "FORT ZOMBIE  -  NEIGHBOURHOOD OVERHEAD  -  GOLD ARROW = YOU"
	subtitle.Parent = panel
	local subtitleLimit = Instance.new("UITextSizeConstraint")
	subtitleLimit.MaxTextSize = 9
	subtitleLimit.Parent = subtitle

	local closeButton = Instance.new("TextButton")
	closeButton.Name = "MapClose"
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, -18, 0, 14)
	closeButton.Size = UDim2.fromOffset(46, 34)
	closeButton.BackgroundColor3 = Color3.fromRGB(74, 34, 38)
	closeButton.BorderSizePixel = 0
	closeButton.Font = Enum.Font.GothamBlack
	closeButton.TextScaled = true
	closeButton.TextColor3 = Color3.fromRGB(255, 220, 214)
	closeButton.Text = "X"
	closeButton.AutoButtonColor = true
	closeButton.Active = true
	closeButton.Parent = panel
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton
	local closeLimit = Instance.new("UITextSizeConstraint")
	closeLimit.MaxTextSize = 12
	closeLimit.Parent = closeButton
	closeButton.Activated:Connect(function()
		if overheadMapActive then
			mapToggleRef()
		end
	end)

	local canvas = Instance.new("Frame")
	canvas.Name = "MapCanvas"
	canvas.Position = UDim2.fromOffset(30, 68)
	canvas.Size = UDim2.fromOffset(MAP_W, MAP_H)
	canvas.BackgroundColor3 = Color3.fromRGB(14, 18, 23)
	canvas.BackgroundTransparency = 0
	canvas.BorderSizePixel = 0
	canvas.ClipsDescendants = true
	canvas.Active = true
	canvas.Parent = panel
	local canvasCorner = Instance.new("UICorner")
	canvasCorner.CornerRadius = UDim.new(0, 8)
	canvasCorner.Parent = canvas
	local canvasStroke = Instance.new("UIStroke")
	canvasStroke.Color = Color3.fromRGB(80, 94, 110)
	canvasStroke.Thickness = 1.5
	canvasStroke.Transparency = 0.25
	canvasStroke.Parent = canvas

	local loadingLabel = Instance.new("TextLabel")
	loadingLabel.Name = "LoadingLabel"
	loadingLabel.Position = UDim2.new(0, 10, 0.46, 0)
	loadingLabel.Size = UDim2.new(1, -20, 0, 0.08)
	loadingLabel.BackgroundTransparency = 1
	loadingLabel.Font = Enum.Font.GothamBlack
	loadingLabel.TextScaled = true
	loadingLabel.TextColor3 = Color3.fromRGB(170, 190, 206)
	loadingLabel.Text = "MAP LOADING..."
	loadingLabel.ZIndex = 9
	loadingLabel.Parent = canvas
	local loadingLimit = Instance.new("UITextSizeConstraint")
	loadingLimit.MaxTextSize = 12
	loadingLimit.Parent = loadingLabel

	local staticLayer = Instance.new("Frame")
	staticLayer.Name = "StaticLayer"
	staticLayer.Size = UDim2.fromScale(1, 1)
	staticLayer.BackgroundTransparency = 1
	staticLayer.ZIndex = 2
	staticLayer.Parent = canvas

	local markerLayer = Instance.new("Frame")
	markerLayer.Name = "MarkerLayer"
	markerLayer.Size = UDim2.fromScale(1, 1)
	markerLayer.BackgroundTransparency = 1
	markerLayer.ZIndex = 5
	markerLayer.Parent = canvas

	local footer = Instance.new("TextLabel")
	footer.Name = "Footer"
	footer.Position = UDim2.fromOffset(28, 696)
	footer.Size = UDim2.fromOffset(444, 30)
	footer.BackgroundTransparency = 1
	footer.Font = Enum.Font.GothamBold
	footer.TextScaled = true
	footer.TextColor3 = Color3.fromRGB(166, 178, 194)
	footer.Text = "[N], X OR CLICK OUTSIDE TO CLOSE   -   GOLD = YOU   -   MINT DIAMOND = FINALE GOAL   -   [C] CRAFTING"
	footer.Parent = panel
	local footerLimit = Instance.new("UITextSizeConstraint")
	footerLimit.MaxTextSize = 8
	footerLimit.Parent = footer

	local function worldToPx(wx, wz)
		local u = (wx - mapBounds.minX) / (mapBounds.maxX - mapBounds.minX)
		local v = (mapBounds.maxZ - wz) / (mapBounds.maxZ - mapBounds.minZ)
		return u * MAP_W, v * MAP_H
	end

	local function addWorldRect(parent, wx, wz, ww, wd, color, transparency, zindex, name, cornerRadius)
		local left, top = worldToPx(wx - ww * 0.5, wz + wd * 0.5)
		local right, bottom = worldToPx(wx + ww * 0.5, wz - wd * 0.5)
		local wPx = math.max(2, math.floor((right - left) + 0.5))
		local hPx = math.max(2, math.floor((bottom - top) + 0.5))
		local frame = Instance.new("Frame")
		frame.Name = name or "Block"
		frame.Position = UDim2.fromOffset(math.floor(left + 0.5), math.floor(top + 0.5))
		frame.Size = UDim2.fromOffset(wPx, hPx)
		frame.BackgroundColor3 = color
		frame.BackgroundTransparency = transparency or 0
		frame.BorderSizePixel = 0
		frame.ZIndex = zindex or 1
		frame.Active = false
		frame.Parent = parent
		if cornerRadius then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, cornerRadius)
			corner.Parent = frame
		end
		return frame
	end

	-- Dynamic markers (created once; positioned every frame while the map is up).
	local playerMarker = Instance.new("Frame")
	playerMarker.Name = "PlayerMarker"
	playerMarker.AnchorPoint = Vector2.new(0.5, 0.5)
	playerMarker.Size = UDim2.fromOffset(34, 34)
	playerMarker.BackgroundTransparency = 1
	playerMarker.ZIndex = 6
	playerMarker.Visible = false
	playerMarker.Parent = markerLayer

	local playerRing = Instance.new("Frame")
	playerRing.Name = "Ring"
	playerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	playerRing.Position = UDim2.fromScale(0.5, 0.5)
	playerRing.Size = UDim2.fromOffset(16, 16)
	playerRing.BackgroundColor3 = Color3.fromRGB(255, 214, 110)
	playerRing.BackgroundTransparency = 0.55
	playerRing.BorderSizePixel = 0
	playerRing.ZIndex = 6
	playerRing.Parent = playerMarker
	local ringCorner = Instance.new("UICorner")
	ringCorner.CornerRadius = UDim.new(1, 0)
	ringCorner.Parent = playerRing
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Color = Color3.fromRGB(255, 226, 150)
	ringStroke.Thickness = 1.6
	ringStroke.Parent = playerRing

	local playerNeedle = Instance.new("Frame")
	playerNeedle.Name = "Needle"
	playerNeedle.AnchorPoint = Vector2.new(0.5, 1)
	playerNeedle.Position = UDim2.new(0.5, 0, 0.5, 2)
	playerNeedle.Size = UDim2.fromOffset(4, 16)
	playerNeedle.BackgroundColor3 = Color3.fromRGB(255, 214, 110)
	playerNeedle.BorderSizePixel = 0
	playerNeedle.ZIndex = 7
	playerNeedle.Parent = playerMarker

	local goalMarker = Instance.new("Frame")
	goalMarker.Name = "GoalMarker"
	goalMarker.AnchorPoint = Vector2.new(0.5, 0.5)
	goalMarker.Size = UDim2.fromOffset(13, 13)
	goalMarker.BackgroundColor3 = Color3.fromRGB(130, 255, 225)
	goalMarker.BackgroundTransparency = 0.05
	goalMarker.BorderSizePixel = 0
	goalMarker.Rotation = 45
	goalMarker.Visible = false
	goalMarker.ZIndex = 7
	goalMarker.Parent = markerLayer
	local goalStroke = Instance.new("UIStroke")
	goalStroke.Color = Color3.fromRGB(235, 255, 250)
	goalStroke.Thickness = 1.4
	goalStroke.Parent = goalMarker

	local goalLabel = Instance.new("TextLabel")
	goalLabel.Name = "GoalLabel"
	goalLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	goalLabel.Size = UDim2.fromOffset(108, 12)
	goalLabel.BackgroundTransparency = 1
	goalLabel.Font = Enum.Font.GothamBlack
	goalLabel.TextScaled = true
	goalLabel.TextColor3 = Color3.fromRGB(150, 255, 228)
	goalLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	goalLabel.TextStrokeTransparency = 0.2
	goalLabel.Visible = false
	goalLabel.ZIndex = 8
	goalLabel.Parent = markerLayer
	local goalLimit = Instance.new("UITextSizeConstraint")
	goalLimit.MaxTextSize = 9
	goalLimit.Parent = goalLabel

	local mapReady = false

	local function drawMap(data)
		if mapReady then
			return
		end
		if type(data.minX) == "number" and type(data.maxX) == "number"
			and type(data.minZ) == "number" and type(data.maxZ) == "number" then
			mapBounds.minX = data.minX
			mapBounds.maxX = data.maxX
			mapBounds.minZ = data.minZ
			mapBounds.maxZ = data.maxZ
		end
		-- Background forest/green base so gaps between areas read as grass.
		addWorldRect(staticLayer, 0, 6, WORLD_W, WORLD_H, Color3.fromRGB(21, 30, 25), 0, 0, "Base", 0)
		for _, area in ipairs(data.areas or {}) do
			addWorldRect(staticLayer, area.x, area.z, area.w, area.d,
				AREA_COLORS[area.k] or Color3.fromRGB(34, 42, 38), 0, 0, "Area_" .. tostring(area.k), 0)
		end
		for _, road in ipairs(data.roads or {}) do
			addWorldRect(staticLayer, road.x, road.z, road.w, road.d, Color3.fromRGB(76, 80, 90), 0, 1, "Road", 0)
		end
		for _, building in ipairs(data.buildings or {}) do
			addWorldRect(staticLayer, building.x, building.z, building.w, building.d,
				BUILDING_COLORS[building.k] or BUILDING_COLORS.shop, 0, 2, "Building_" .. tostring(building.k), 2)
		end
		for _, labelInfo in ipairs(data.labels or {}) do
			local px, py = worldToPx(labelInfo.x, labelInfo.z)
			local spec = LABEL_SIZES[labelInfo.s] or LABEL_SIZES.small
			local label = Instance.new("TextLabel")
			label.Name = "Label_" .. tostring(labelInfo.t)
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromOffset(px, py)
			label.Size = UDim2.fromOffset(spec.w, spec.h)
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.GothamBlack
			label.TextScaled = true
			label.TextColor3 = LABEL_COLORS[labelInfo.c] or LABEL_COLORS.white
			label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			label.TextStrokeTransparency = 0.2
			label.Text = labelInfo.t
			label.ZIndex = 3
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = spec.fs
			limit.MinTextSize = 6
			limit.Parent = label
			label.Parent = staticLayer
		end
		loadingLabel.Visible = false
		mapReady = true
	end

	local mapEvent = ReplicatedStorage:WaitForChild("MapAction", 20)
	local mapRequestedAt = 0
	local function requestMap()
		if mapEvent and not mapReady then
			mapRequestedAt = os.clock()
			mapEvent:FireServer("request")
		end
	end
	if mapEvent then
		mapEvent.OnClientEvent:Connect(function(action, data)
			if action == "data" and type(data) == "table" then
				drawMap(data)
			end
		end)
		requestMap()
	end

	mapToggleRef = function()
		overheadMapActive = not overheadMapActive
		mapGui.Enabled = overheadMapActive
		if overheadMapActive then
			if teamPanelRef and teamPanelRef.Visible then
				teamPanelRef.Visible = false
			end
			if craftPanelRef and craftPanelRef.Visible then
				craftPanelRef.Visible = false
				local craftEvent = ReplicatedStorage:FindFirstChild("CraftAction")
				if craftEvent then
					craftEvent:FireServer("close")
				end
			end
			if challengePanelOpen() then
				local challengeEvent = ReplicatedStorage:FindFirstChild("ChallengeAction")
				if challengeEvent then
					challengeEvent:FireServer("close")
				end
			end
			if not mapReady then
				requestMap()
			end
		end
	end

	RunService.RenderStepped:Connect(function()
		if not overheadMapActive then
			if playerMarker.Visible then
				playerMarker.Visible = false
				goalMarker.Visible = false
				goalLabel.Visible = false
			end
			return
		end
		local now = os.clock()
		local camera = workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
		holderScale.Scale = math.clamp(math.min(viewport.X * 0.94 / 500, viewport.Y * 0.94 / 740), 0.38, 1.08)
		if not mapReady and now - mapRequestedAt > 2 then
			requestMap()
		end

		-- Live player arrow (hidden in the lobby / off-map).
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local onMap = root ~= nil and hum ~= nil and hum.Health > 0
			and root.Position.X >= mapBounds.minX and root.Position.X <= mapBounds.maxX
			and root.Position.Z >= mapBounds.minZ and root.Position.Z <= mapBounds.maxZ
		playerMarker.Visible = onMap
		if onMap then
			local px, py = worldToPx(root.Position.X, root.Position.Z)
			playerMarker.Position = UDim2.fromOffset(px, py)
			local look = camera and camera.CFrame.LookVector or Vector3.new(0, 0, -1)
			if math.abs(look.X) + math.abs(look.Z) > 0.01 then
				playerMarker.Rotation = math.deg(math.atan2(look.X, look.Z))
			end
			local pulse = 0.5 + 0.5 * math.sin(now * 5)
			local ringSize = 16 + 4 * pulse
			playerRing.Size = UDim2.fromOffset(ringSize, ringSize)
			playerRing.BackgroundTransparency = 0.72 - 0.25 * pulse
		end

		-- Finale goal marker (ObjectiveX / ObjectiveZ / ObjectiveLabel).
		local wx = tonumber(player:GetAttribute("ObjectiveX"))
		local wz = tonumber(player:GetAttribute("ObjectiveZ"))
		local wlabel = player:GetAttribute("ObjectiveLabel")
		local goalOnMap = type(wlabel) == "string" and wlabel ~= "" and wx ~= nil and wz ~= nil
			and wx >= mapBounds.minX and wx <= mapBounds.maxX and wz >= mapBounds.minZ and wz <= mapBounds.maxZ
		goalMarker.Visible = goalOnMap
		goalLabel.Visible = goalOnMap
		if goalOnMap then
			local gx, gy = worldToPx(wx, wz)
			goalMarker.Position = UDim2.fromOffset(gx, gy)
			local s = 12 + 3 * (0.5 + 0.5 * math.sin(now * 4))
			goalMarker.Size = UDim2.fromOffset(s, s)
			goalLabel.Text = wlabel
			goalLabel.Position = UDim2.fromOffset(gx, math.clamp(gy - 17, 8, MAP_H - 8))
		end
	end)
end
