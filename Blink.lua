-- Blink Fixed (V5)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera

local camShake
local okShaker, CameraShaker = pcall(function()
	return require(ReplicatedStorage:WaitForChild("CameraShaker", 2))
end)
if okShaker and CameraShaker then
	camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
		cam.CFrame = cam.CFrame * shakeCf
	end)
end

local function playDeathScreen()
	local playerGui = player:WaitForChild("PlayerGui")
	local noor = playerGui:FindFirstChild("Noor")
	local altGuide = noor and noor:FindFirstChild("AltGuide")

	if altGuide then
		local roast = altGuide:FindFirstChild("Over")
		local red = altGuide:FindFirstChild("Pink")
		local dialogue = altGuide:FindFirstChild("HelpfulDialogue")
		local static = altGuide:FindFirstChild("Static")
		local staticImg = static and static:FindFirstChild("Static")

		if dialogue then dialogue.Text = "You Died to Blink." end
		if red and red:IsA("Sound") then red:Play() end
		altGuide.Visible = true

		if static then TweenService:Create(static, TweenInfo.new(1.5), {BackgroundTransparency = 0}):Play() end
		if staticImg then TweenService:Create(staticImg, TweenInfo.new(1.5), {ImageTransparency = 0.95}):Play() end
		TweenService:Create(altGuide, TweenInfo.new(1.5), {ImageTransparency = 0.4}):Play()

		task.wait(1.8)
		if dialogue then TweenService:Create(dialogue, TweenInfo.new(0.7), {TextTransparency = 0}):Play() end
		task.wait(2.5)
		if dialogue then TweenService:Create(dialogue, TweenInfo.new(0.7), {TextTransparency = 1}):Play() end
		task.wait(0.8)
		if dialogue then
			dialogue.Text = "You must get to the next room to get rid of it."
			TweenService:Create(dialogue, TweenInfo.new(0.7), {TextTransparency = 0}):Play()
		end
		task.wait(2.5)
		if dialogue then TweenService:Create(dialogue, TweenInfo.new(0.7), {TextTransparency = 1}):Play() end
		task.wait(0.8)
		if dialogue then
			dialogue.Text = "Don't Move when Blink's eye is open."
			TweenService:Create(dialogue, TweenInfo.new(0.7), {TextTransparency = 0}):Play()
		end
		task.wait(2.5)
		if roast and roast:IsA("Sound") then roast:Play() end
		if red and red:IsA("Sound") then
			red.TimePosition = 0
			red:Stop()
		end
		TweenService:Create(altGuide, TweenInfo.new(1.5), {ImageTransparency = 1}):Play()
		if dialogue then TweenService:Create(dialogue, TweenInfo.new(1.5), {TextTransparency = 1}):Play() end
		if static then TweenService:Create(static, TweenInfo.new(1.5), {BackgroundTransparency = 1}):Play() end
		if staticImg then TweenService:Create(staticImg, TweenInfo.new(1.5), {ImageTransparency = 1}):Play() end
	else
		local gui = Instance.new("ScreenGui")
		gui.Name = "BlinkGuidingLight"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.Parent = playerGui

		local bg = Instance.new("Frame")
		bg.Size = UDim2.new(1, 0, 1, 0)
		bg.BackgroundColor3 = Color3.fromRGB(0, 14, 36)
		bg.BackgroundTransparency = 1
		bg.Parent = gui

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(0.8, 0, 0.2, 0)
		label.Position = UDim2.new(0.1, 0, 0.4, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.Oswald
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(160, 225, 255)
		label.TextTransparency = 1
		label.Parent = bg

		TweenService:Create(bg, TweenInfo.new(1.2), {BackgroundTransparency = 0.25}):Play()
		local messages = {
			"You Died to Blink.",
			"You must get to the next room to get rid of it.",
			"Don't Move when Blink's eye is open."
		}
		for _, msg in ipairs(messages) do
			label.Text = msg
			TweenService:Create(label, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
			task.wait(2.4)
			TweenService:Create(label, TweenInfo.new(0.6), {TextTransparency = 1}):Play()
			task.wait(0.7)
		end
		TweenService:Create(bg, TweenInfo.new(1.2), {BackgroundTransparency = 1}):Play()
		task.wait(1.3)
		gui:Destroy()
	end
end

task.wait(0.5)

local gameData = ReplicatedStorage:FindFirstChild("GameData")
local latestRoomVal = gameData and gameData:FindFirstChild("LatestRoom")
if not latestRoomVal then return end

local spawnRoomNum = latestRoomVal.Value
local currentLoadedRoom = workspace.CurrentRooms:FindFirstChild(tostring(spawnRoomNum))
if not currentLoadedRoom then return end

local okObj, objects = pcall(function()
	return game:GetObjects("rbxassetid://12621816107")
end)
if not okObj or not objects or not objects[1] then return end

local eyes = objects[1]
eyes.Name = "Blink"

local pitches = {0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.07}
local checkIntervals = {0.1, 0.2, 0.3, 0.4, 0.5, 0.05, 0.3, 0.4, 0.5, 0.3, 0.4, 0.5}
local closedDurations = {2.5, 3.5, 5, 7, 4, 3, 8, 10, 9}

local spawnCFrame
local nodesFolder = currentLoadedRoom:FindFirstChild("Nodes")
if nodesFolder and #nodesFolder:GetChildren() > 0 then
	local children = nodesFolder:GetChildren()
	local midNode = children[math.max(1, math.floor(#children / 2))]
	spawnCFrame = midNode.CFrame + Vector3.new(0, 3, 0)
else
	local entrance = currentLoadedRoom:FindFirstChild("RoomEntrance")
	local exit = currentLoadedRoom:FindFirstChild("RoomExit")
	if entrance and exit then
		spawnCFrame = CFrame.new((entrance.Position + exit.Position) / 2 + Vector3.new(0, 3, 0))
	else
		local roomPart = currentLoadedRoom:FindFirstChild(currentLoadedRoom.Name) or currentLoadedRoom.PrimaryPart
		spawnCFrame = roomPart and (roomPart.CFrame + Vector3.new(0, 3, 0)) or CFrame.new(0, 5, 0)
	end
end

if eyes:IsA("BasePart") then
	eyes.Anchored = true
	eyes.CanCollide = false
	eyes.CFrame = spawnCFrame
elseif eyes:IsA("PVInstance") then
	for _, p in ipairs(eyes:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	eyes:PivotTo(spawnCFrame)
end

eyes.Parent = workspace

local roomConn
roomConn = latestRoomVal.Changed:Connect(function(newVal)
	if newVal > spawnRoomNum then
		if roomConn then roomConn:Disconnect() end
		if eyes and eyes.Parent then eyes:Destroy() end
	end
end)

local initSound = eyes:FindFirstChild("Initiate", true)
if initSound and initSound:IsA("Sound") then initSound:Play() end

local blinkSound1 = Instance.new("Sound")
blinkSound1.Parent = eyes
blinkSound1.SoundId = "rbxassetid://9120572970"
blinkSound1.Volume = 7

local blinkSound2 = Instance.new("Sound")
blinkSound2.Parent = eyes
blinkSound2.SoundId = "rbxassetid://9119294536"
blinkSound2.Volume = 7

blinkSound1:Play()
blinkSound2:Play()

local changeSound = eyes:FindFirstChild("Change", true)
if changeSound and changeSound:IsA("Sound") then changeSound:Play() end

local deathSound = Instance.new("Sound")
deathSound.Parent = workspace
deathSound.Name = "BlinkDie"
deathSound.SoundId = "rbxassetid://5867708670"
deathSound.Volume = 0.7
deathSound.PlaybackSpeed = 2

local distort = Instance.new("DistortionSoundEffect")
distort.Level = 0.9
distort.Parent = deathSound

local eq = Instance.new("EqualizerSoundEffect")
eq.HighGain = -60
eq.MidGain = 0
eq.LowGain = 0
eq.Parent = deathSound

local function isOtherEntityActive()
	local blockedEntities = {"SeekMoving", "AmbushMoving", "RushMoving", "Bound", "Matcher"}
	for _, name in ipairs(blockedEntities) do
		if workspace:FindFirstChild(name) then return true end
	end
	local blockedAmbiences = {"Ambience_FigureEnd", "Ambience_FigureStart", "Ambience_Figure", "Ambience_Seek", "Ambience_Ambush"}
	for _, name in ipairs(blockedAmbiences) do
		local amb = workspace:FindFirstChild(name)
		if amb and amb:IsA("Sound") and amb.Playing then return true end
	end
	return false
end

local dead = false
local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hum and hum.Health <= 0 then dead = true end

local att = eyes:FindFirstChild("Attachment", true)
local closeEmitter = att and att:FindFirstChild("Close")
local openEmitter = att and att:FindFirstChild("Open")
local mainSound = eyes:FindFirstChild("Sound", true)

task.wait(1)

while eyes and eyes.Parent and not dead do
	if closeEmitter then closeEmitter.Enabled = false end
	if openEmitter then openEmitter.Enabled = true end

	blinkSound1:Play()
	blinkSound2:Play()
	if changeSound and changeSound:IsA("Sound") then changeSound:Play() end

	task.wait(1.2)
	if not eyes or not eyes.Parent or dead then break end

	for _ = 1, 20 do
		if not eyes or not eyes.Parent or dead then break end

		local c = player.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local isHiding = c and c:GetAttribute("Hiding") == true

		if h and h.Health > 0 and not isHiding and h.MoveDirection.Magnitude > 0 then
			if not dead and not isOtherEntityActive() then
				dead = true
				h:TakeDamage(1000)
				deathSound:Play()
				Debris:AddItem(deathSound, 4)

				local stats = ReplicatedStorage:FindFirstChild("GameStats")
				local pStats = stats and stats:FindFirstChild("Player_" .. player.Name)
				local total = pStats and pStats:FindFirstChild("Total")
				local cause = total and total:FindFirstChild("DeathCause")
				if cause then cause.Value = "Blink" end

				task.wait(1.8)
				playDeathScreen()
				break
			end
		end

		if mainSound and mainSound:IsA("Sound") then
			mainSound.PlaybackSpeed = pitches[math.random(1, #pitches)]
		end
		if camShake then
			camShake:Start()
			camShake:ShakeOnce(5, 15, 0.1, 1)
		end

		task.wait(checkIntervals[math.random(1, #checkIntervals)])
	end

	if dead or not eyes or not eyes.Parent then break end

	if openEmitter then openEmitter.Enabled = false end
	if closeEmitter then closeEmitter.Enabled = true end
	if changeSound and changeSound:IsA("Sound") then changeSound:Play() end

	task.wait(closedDurations[math.random(1, #closedDurations)])
end
 Blink Fixed (V5)
