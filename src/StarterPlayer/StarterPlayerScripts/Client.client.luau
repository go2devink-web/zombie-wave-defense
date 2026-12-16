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

-- Permanently first person: lock the camera on join, on every respawn, and
-- again if anything (a camera toggle, a script, a future update) changes it.
local function lockFirstPerson()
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

lockFirstPerson()
player:GetPropertyChangedSignal("CameraMode"):Connect(lockFirstPerson)
player:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(lockFirstPerson)
player:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(lockFirstPerson)
player.CharacterAdded:Connect(lockFirstPerson)

local FIRE_INTERVAL = 0.04
local MAX_RANGE = 400

local holding = false
local lastShot = 0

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
	if input.KeyCode == Enum.KeyCode.Q then
		swapEvent:FireServer()
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		holding = true
		tryFire()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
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
