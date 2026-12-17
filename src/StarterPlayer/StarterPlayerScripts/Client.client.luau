--[[
	Client: aiming and firing.

	The server owns damage and cooldowns. This script only works out the
	world point under the crosshair and sends it over a RemoteEvent while
	the mouse (or a touch) is held down.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local shootEvent = ReplicatedStorage:WaitForChild("Shoot")
local swapEvent = ReplicatedStorage:WaitForChild("SwapGun")
local sprintEvent = ReplicatedStorage:WaitForChild("Sprint")

-- Phones and tablets get big on-screen FIRE / SWAP / RUN buttons instead of
-- tapping anywhere on the screen (which would fight with the camera).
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

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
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
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or (input.UserInputType == Enum.UserInputType.Touch and not isTouchDevice) then
		holding = true
		tryFire()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(false)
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

-- Mobile touch controls: hold FIRE to shoot, tap SWAP to cycle guns, hold RUN to sprint.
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

	local function releaseFire()
		holding = false
		fireButton.BackgroundTransparency = 0.28
	end

	fireButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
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

	local hint = hud:FindFirstChild("Hint")
	if hint then
		hint.Text = "HOLD FIRE TO SHOOT  -  TAP SWAP  -  HOLD RUN TO SPRINT"
	end
end

-- Crosshair turns red and slightly larger when aimed at a zombie.
-- Zombie models carry the "Zombie" attribute set by the server.
local crosshair = hud:WaitForChild("Crosshair")
local function refreshCrosshair()
	local camera = workspace.CurrentCamera
	local character = player.Character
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
end
RunService.RenderStepped:Connect(refreshCrosshair)
