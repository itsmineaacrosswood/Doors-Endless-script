-- Blink Fixed Legacy (V5)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera

local camShake
local okShaker, CameraShaker = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker", 2)) end)
if okShaker and CameraShaker then
	camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf) cam.CFrame *= cf end)
end

local function playDeathScreen()
	local pg = player:WaitForChild("PlayerGui")
	local noor = pg:FindFirstChild("Noor")
	local alt = noor and noor:FindFirstChild("AltGuide")
	if alt then
		local roast, red, dlg, st = alt:FindFirstChild("Over"), alt:FindFirstChild("Pink"), alt:FindFirstChild("HelpfulDialogue"), alt:FindFirstChild("Static")
		local stImg = st and st:FindFirstChild("Static")
		if dlg then dlg.Text = "You Died to Blink." end
		if red and red:IsA("Sound") then red:Play() end
		alt.Visible = true
		if st then TweenService:Create(st, TweenInfo.new(1.5), {BackgroundTransparency = 0}):Play() end
		if stImg then TweenService:Create(stImg, TweenInfo.new(1.5), {ImageTransparency = 0.95}):Play() end
		TweenService:Create(alt, TweenInfo.new(1.5), {ImageTransparency = 0.4}):Play()
		task.wait(1.8)
		if dlg then TweenService:Create(dlg, TweenInfo.new(0.7), {TextTransparency = 0}):Play() end
		task.wait(2.5)
		if dlg then TweenService:Create(dlg, TweenInfo.new(0.7), {TextTransparency = 1}):Play() end
		task.wait(0.8)
		if dlg then dlg.Text = "You must get to the next room to get rid of it." TweenService:Create(dlg, TweenInfo.new(0.7), {TextTransparency = 0}):Play() end
		task.wait(2.5)
		if dlg then TweenService:Create(dlg, TweenInfo.new(0.7), {TextTransparency = 1}):Play() end
		task.wait(0.8)
		if dlg then dlg.Text = "Don't Move when Blink's eye is open." TweenService:Create(dlg, TweenInfo.new(0.7), {TextTransparency = 0}):Play() end
		task.wait(2.5)
		if roast and roast:IsA("Sound") then roast:Play() end
		if red and red:IsA("Sound") then red.TimePosition = 0 red:Stop() end
		TweenService:Create(alt, TweenInfo.new(1.5), {ImageTransparency = 1}):Play()
		if dlg then TweenService:Create(dlg, TweenInfo.new(1.5), {TextTransparency = 1}):Play() end
		if st then TweenService:Create(st, TweenInfo.new(1.5), {BackgroundTransparency = 1}):Play() end
		if stImg then TweenService:Create(stImg, TweenInfo.new(1.5), {ImageTransparency = 1}):Play() end
	else
		local gui = Instance.new("ScreenGui", pg)
		gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn = "BlinkGuidingLight", true, false
		local bg = Instance.new("Frame", gui)
		bg.Size, bg.BackgroundColor3, bg.BackgroundTransparency = UDim2.new(1, 0, 1, 0), Color3.fromRGB(0, 14, 36), 1
		local lbl = Instance.new("TextLabel", bg)
		lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(0.8, 0, 0.2, 0), UDim2.new(0.1, 0, 0.4, 0), 1
		lbl.Font, lbl.TextScaled, lbl.TextColor3, lbl.TextTransparency = Enum.Font.Oswald, true, Color3.fromRGB(160, 225, 255), 1
		TweenService:Create(bg, TweenInfo.new(1.2), {BackgroundTransparency = 0.25}):Play()
		for _, msg in ipairs({"You Died to Blink.", "You must get to the next room to get rid of it.", "Don't Move when Blink's eye is open."}) do
			lbl.Text = msg
			TweenService:Create(lbl, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
			task.wait(2.4)
			TweenService:Create(lbl, TweenInfo.new(0.6), {TextTransparency = 1}):Play()
			task.wait(0.7)
		end
		TweenService:Create(bg, TweenInfo.new(1.2), {BackgroundTransparency = 1}):Play()
		task.wait(1.3)
		gui:Destroy()
	end
end

task.wait(0.5)

local gd = ReplicatedStorage:FindFirstChild("GameData")
local latestRoomVal = gd and gd:FindFirstChild("LatestRoom")
if not latestRoomVal then return end

local spawnRoomNum = latestRoomVal.Value
local room = workspace.CurrentRooms:FindFirstChild(tostring(spawnRoomNum))
if not room then return end

local okObj, objects = pcall(function() return game:GetObjects("rbxassetid://12621816107") end)
if not okObj or not objects or not objects[1] then return end

local eyes = objects[1]
eyes.Name = "Blink"

local pitches = {0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.07}
local intervals = {0.1, 0.2, 0.3, 0.4, 0.5, 0.05, 0.3, 0.4, 0.5, 0.3, 0.4, 0.5}
local closedTimes = {2.5, 3.5, 5, 7, 4, 3, 8, 10, 9}

local spawnCF
local nodes = room:FindFirstChild("Nodes")
if nodes and #nodes:GetChildren() > 0 then
	local ch = nodes:GetChildren()
	spawnCF = ch[math.max(1, math.floor(#ch / 2))].CFrame + Vector3.new(0, 3, 0)
else
	local ent, ext = room:FindFirstChild("RoomEntrance"), room:FindFirstChild("RoomExit")
	if ent and ext then
		spawnCF = CFrame.new((ent.Position + ext.Position) / 2 + Vector3.new(0, 3, 0))
	else
		local rp = room:FindFirstChild(room.Name) or room.PrimaryPart
		spawnCF = rp and (rp.CFrame + Vector3.new(0, 3, 0)) or CFrame.new(0, 5, 0)
	end
end

if eyes:IsA("BasePart") then
	eyes.Anchored, eyes.CanCollide, eyes.CFrame = true, false, spawnCF
elseif eyes:IsA("PVInstance") then
	for _, p in ipairs(eyes:GetDescendants()) do
		if p:IsA("BasePart") then p.Anchored, p.CanCollide = true, false end
	end
	eyes:PivotTo(spawnCF)
end
eyes.Parent = workspace

local function getEyePos()
	if eyes:IsA("BasePart") then return eyes.Position
	elseif eyes:IsA("PVInstance") then return eyes:GetPivot().Position end
	return spawnCF.Position
end

local function isHiding(char)
	if not char then return false end
	local attr = char:GetAttribute("Hiding")
	if attr ~= nil and attr ~= false then return true end
	local hv = char:FindFirstChild("Hiding")
	return hv and hv:IsA("BoolValue") and hv.Value == true
end

local function canSeePlayer(char)
	if not char or isHiding(char) then return false end
	local hrp, head = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("Head")
	if not hrp then return false end
	local origin = getEyePos()
	for _, pt in ipairs(head and {hrp.Position, head.Position} or {hrp.Position}) do
		local cur, ignore, blocked = origin, {eyes, char}, false
		for _ = 1, 10 do
			local rp = RaycastParams.new()
			rp.FilterType, rp.FilterDescendantsInstances, rp.IgnoreWater = Enum.RaycastFilterType.Exclude, ignore, true
			local dir = pt - cur
			local res = workspace:Raycast(cur, dir, rp)
			if not res then return true end
			local hit = res.Instance
			if hit.Transparency >= 0.95 and not hit.CanCollide then
				table.insert(ignore, hit)
				cur = res.Position + dir.Unit * 0.05
			else
				blocked = true
				break
			end
		end
		if not blocked then return true end
	end
	return false
end

local roomConn
roomConn = latestRoomVal.Changed:Connect(function(v)
	if v > spawnRoomNum then
		if roomConn then roomConn:Disconnect() end
		if eyes and eyes.Parent then eyes:Destroy() end
	end
end)

local initS = eyes:FindFirstChild("Initiate", true)
if initS and initS:IsA("Sound") then initS:Play() end

local s1 = Instance.new("Sound", eyes)
s1.SoundId, s1.Volume = "rbxassetid://9120572970", 7
local s2 = Instance.new("Sound", eyes)
s2.SoundId, s2.Volume = "rbxassetid://9119294536", 7
s1:Play()
s2:Play()

local chS = eyes:FindFirstChild("Change", true)
if chS and chS:IsA("Sound") then chS:Play() end

local dS = Instance.new("Sound", workspace)
dS.Name, dS.SoundId, dS.Volume, dS.PlaybackSpeed = "BlinkDie", "rbxassetid://5867708670", 0.7, 2
Instance.new("DistortionSoundEffect", dS).Level = 0.9
Instance.new("EqualizerSoundEffect", dS).HighGain = -60

local function otherEntity()
	for _, n in ipairs({"SeekMoving", "AmbushMoving", "RushMoving", "Bound", "Matcher"}) do
		if workspace:FindFirstChild(n) then return true end
	end
	for _, n in ipairs({"Ambience_FigureEnd", "Ambience_FigureStart", "Ambience_Figure", "Ambience_Seek", "Ambience_Ambush"}) do
		local a = workspace:FindFirstChild(n)
		if a and a:IsA("Sound") and a.Playing then return true end
	end
	return false
end

local dead = false
local hum0 = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if hum0 and hum0.Health <= 0 then dead = true end

local att = eyes:FindFirstChild("Attachment", true)
local closeEm, openEm, mainS = att and att:FindFirstChild("Close"), att and att:FindFirstChild("Open"), eyes:FindFirstChild("Sound", true)

task.wait(1)

while eyes and eyes.Parent and not dead do
	if closeEm then closeEm.Enabled = false end
	if openEm then openEm.Enabled = true end
	s1:Play()
	s2:Play()
	if chS and chS:IsA("Sound") then chS:Play() end
	task.wait(1.2)
	if not eyes or not eyes.Parent or dead then break end

	for _ = 1, 20 do
		if not eyes or not eyes.Parent or dead then break end
		local c = player.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 and h.MoveDirection.Magnitude > 0 and canSeePlayer(c) then
			if not dead and not otherEntity() then
				dead = true
				h:TakeDamage(1000)
				dS:Play()
				Debris:AddItem(dS, 4)
				local st = ReplicatedStorage:FindFirstChild("GameStats")
				local ps = st and st:FindFirstChild("Player_" .. player.Name)
				local tot = ps and ps:FindFirstChild("Total")
				local cs = tot and tot:FindFirstChild("DeathCause")
				if cs then cs.Value = "Blink" end
				task.wait(1.8)
				playDeathScreen()
				break
			end
		end
		if mainS and mainS:IsA("Sound") then mainS.PlaybackSpeed = pitches[math.random(1, #pitches)] end
		if camShake then camShake:Start() camShake:ShakeOnce(5, 15, 0.1, 1) end
		task.wait(intervals[math.random(1, #intervals)])
	end

	if dead or not eyes or not eyes.Parent then break end
	if openEm then openEm.Enabled = false end
	if closeEm then closeEm.Enabled = true end
	if chS and chS:IsA("Sound") then chS:Play() end
	task.wait(closedTimes[math.random(1, #closedTimes)])
end
