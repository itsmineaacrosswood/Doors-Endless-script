-- OverseerEyes
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Overseer = Instance.new("Model")
Overseer.Parent = workspace
Overseer.Name = "Overseer"

local enableDamage = true
local no = false

local damage1 = Instance.new("Sound")
damage1.SoundId = "rbxassetid://5507830449"
damage1.PlaybackSpeed = 1.2
damage1.Volume = 0.7
damage1.Parent = Overseer

local damage2 = Instance.new("Sound")
damage2.SoundId = "rbxassetid://5507830815"
damage2.PlaybackSpeed = 1.2
damage2.Volume = 0.7
damage2.Parent = Overseer

local damage3 = Instance.new("Sound")
damage3.SoundId = "rbxassetid://5507829691"
damage3.PlaybackSpeed = 1.2
damage3.Volume = 0.7
damage3.Parent = Overseer

local sounds = {damage1, damage2, damage3}

local CameraShaker = require(ReplicatedStorage.CameraShaker)
local camera = workspace.CurrentCamera
local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
	camera.CFrame = camera.CFrame * shakeCf
end)
camShake:Start()

local currentLoadedRoom = workspace.CurrentRooms:FindFirstChild(tostring(ReplicatedStorage.GameData.LatestRoom.Value))
if not currentLoadedRoom then return end

local eyes = game:GetObjects("rbxassetid://12285389022")[1]
if not eyes then return end

local conn
conn = workspace.CurrentRooms.ChildAdded:Connect(function()
	enableDamage = false
	if Overseer then
		Overseer:Destroy()
	end
	if conn then
		conn:Disconnect()
	end
end)

local num = 0
if currentLoadedRoom:FindFirstChild("Nodes") then
	num = math.floor(#currentLoadedRoom.Nodes:GetChildren() / 2)
end

local baseCFrame = (num == 0 and currentLoadedRoom:FindFirstChild(currentLoadedRoom.Name) or currentLoadedRoom.Nodes:GetChildren()[num]).CFrame
eyes.CFrame = baseCFrame + Vector3.new(0, 7.5, 0)
eyes.Parent = Overseer

local function canEntitySeePlayer(targetChar)
	local head = targetChar:FindFirstChild("Head") or targetChar:FindFirstChild("HumanoidRootPart")
	if not head then return false end

	local origin = eyes.Position
	local direction = head.Position - origin

	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {Overseer, targetChar}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true

	local result = workspace:Raycast(origin, direction, rayParams)
	return result == nil
end

local function triggerDeathScreen()
	local mainUI = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("MainUI")
	local b = mainUI and mainUI:FindFirstChild("AltGuide")
	if not b then return end

	local roast = b.Over
	local Red = b.Pink
	b.HelpfulDialogue.Text = "You've been consumed by the Overseer Eyes."
	Red:Play()
	b.Visible = true
	TweenService:Create(b.Static, TweenInfo.new(1.5), {BackgroundTransparency = 0}):Play()
	TweenService:Create(b.Static.Static, TweenInfo.new(1.5), {ImageTransparency = 0.95}):Play()
	TweenService:Create(b, TweenInfo.new(1.5), {ImageTransparency = 0.4}):Play()
	task.wait(1.8)
	TweenService:Create(b.HelpfulDialogue, TweenInfo.new(0.7), {TextTransparency = 0}):Play()
	task.wait(2.5)
	TweenService:Create(b.HelpfulDialogue, TweenInfo.new(0.7), {TextTransparency = 1}):Play()
	task.wait(0.8)
	TweenService:Create(b.HelpfulDialogue, TweenInfo.new(0.7), {TextTransparency = 0}):Play()
	b.HelpfulDialogue.Text = "They want you to obey and look at them."
	task.wait(2.5)
	TweenService:Create(b.HelpfulDialogue, TweenInfo.new(0.7), {TextTransparency = 1}):Play()
	task.wait(0.8)
	TweenService:Create(b.HelpfulDialogue, TweenInfo.new(0.7), {TextTransparency = 0}):Play()
	b.HelpfulDialogue.Text = "If you don't look at them while they look at you, they will damage."
	task.wait(2.5)
	roast:Play()
	Red.TimePosition = 0
	Red:Stop()
	TweenService:Create(b, TweenInfo.new(1.5), {ImageTransparency = 1}):Play()
	TweenService:Create(b.HelpfulDialogue, TweenInfo.new(1.5), {TextTransparency = 1}):Play()
	TweenService:Create(b.Static, TweenInfo.new(1.5), {BackgroundTransparency = 1}):Play()
	TweenService:Create(b.Static.Static, TweenInfo.new(1.5), {ImageTransparency = 1}):Play()
end

local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hum and hum.Health <= 0 then
	no = true
end

while enableDamage and Overseer and Overseer.Parent do
	char = player.Character
	hum = char and char:FindFirstChildOfClass("Humanoid")

	if char and hum and hum.Health > 0 and not char:GetAttribute("Hiding") then
		if workspace.CurrentRooms:FindFirstChild("51") or workspace:FindFirstChild("SeekMoving") then
			enableDamage = false
			Overseer:Destroy()
			break
		end

		local _, onScreen = camera:WorldToScreenPoint(eyes.Position)
		local hasLineOfSight = canEntitySeePlayer(char)

		if not onScreen and hasLineOfSight then
			camShake:ShakeOnce(5, 15, 0.1, 1)
			hum.Health -= 3
			if not no then
				sounds[math.random(1, #sounds)]:Play()
			end
			if hum.Health <= 0 and not no then
				no = true
				local stats = ReplicatedStorage:FindFirstChild("GameStats")
				local playerStats = stats and stats:FindFirstChild("Player_" .. player.Name)
				if playerStats and playerStats:FindFirstChild("Total") and playerStats.Total:FindFirstChild("DeathCause") then
					playerStats.Total.DeathCause.Value = "Overseer Eyes"
				end
				task.spawn(function()
					task.wait(1.8)
					triggerDeathScreen()
				end)
			end
		end
	end
	task.wait(0.5)
end
