-- Blink Fixed (V5)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local ASSET_ID = "rbxassetid://12257435720"
local HEIGHT_OFFSET = 4.5
local INITIAL_DELAY = 2
local MIN_PHASE_TIME = 1
local MAX_PHASE_TIME = 10
local REACTION_TIME = 0.5
local MOVE_TOLERANCE = 0.08
local WATCH_SHAKE_INTENSITY = 0.12

local rng = Random.new()
local gameData = ReplicatedStorage:FindFirstChild("GameData")
local latestRoomObj = gameData and gameData:FindFirstChild("LatestRoom")
if not latestRoomObj then return end

local spawnRoomNum = latestRoomObj.Value
local currentRooms = workspace:FindFirstChild("CurrentRooms")
local currentRoom = currentRooms and currentRooms:FindFirstChild(tostring(spawnRoomNum))
if not currentRoom then return end

local okLoad, objects = pcall(function() return game:GetObjects(ASSET_ID) end)
if not okLoad or not objects or not objects[1] then return end

local entity = objects[1]
entity.Name = "Blink"
entity.Parent = workspace

if entity:IsA("BasePart") then
    entity.Anchored = true
    entity.CanCollide = false
end
for _, part in ipairs(entity:GetDescendants()) do
    if part:IsA("BasePart") then
        part.Anchored = true
        part.CanCollide = false
    end
end

local core = (entity.Name == "Core" and entity) or entity:FindFirstChild("Core", true)
local screamSound = (core and core:FindFirstChild("Scream")) or entity:FindFirstChild("Scream", true)

local entrance = currentRoom:FindFirstChild("RoomEntrance")
local exit = currentRoom:FindFirstChild("RoomExit")
local centerPos

if entrance and exit then
    local mid = (entrance.Position + exit.Position) / 2
    centerPos = Vector3.new(mid.X, mid.Y + (HEIGHT_OFFSET - 3.5), mid.Z)
else
    local okBox, roomCF, roomSize = pcall(function() return currentRoom:GetBoundingBox() end)
    if okBox and roomCF and roomSize then
        centerPos = Vector3.new(roomCF.Position.X, roomCF.Position.Y - (roomSize.Y / 2) + HEIGHT_OFFSET, roomCF.Position.Z)
    else
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        centerPos = hrp and (hrp.Position + Vector3.new(0, 2, -10)) or Vector3.new(0, 5, 0)
    end
end

local heightAdd = 2
if entity:IsA("Model") then
    local okSize, _, modelSize = pcall(function() return entity:GetBoundingBox() end)
    if okSize and modelSize then heightAdd = modelSize.Y / 2 - 1 end
elseif entity:IsA("BasePart") then
    heightAdd = entity.Size.Y / 2
end

if entity:IsA("PVInstance") then
    entity:PivotTo(CFrame.new(centerPos + Vector3.new(0, heightAdd, 0)))
elseif entity:IsA("BasePart") then
    entity.CFrame = CFrame.new(centerPos + Vector3.new(0, heightAdd, 0))
end

local function getEntityPosition()
    if core and core:IsA("BasePart") then return core.Position
    elseif entity:IsA("PVInstance") then return entity:GetPivot().Position
    elseif entity:IsA("BasePart") then return entity.Position end
    return centerPos
end

local function canSeePlayer(char, targetPart)
    local origin = getEntityPosition()
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {entity, char}
    rayParams.IgnoreWater = true
    return workspace:Raycast(origin, targetPart.Position - origin, rayParams) == nil
end

task.spawn(function()
    local lights = {}
    for _, obj in ipairs(currentRoom:GetDescendants()) do
        if obj:IsA("Light") and obj.Enabled then table.insert(lights, obj) end
    end
    for i = 1, 6 do
        for _, l in ipairs(lights) do l.Enabled = not l.Enabled end
        task.wait(0.08)
    end
    for _, l in ipairs(lights) do l.Enabled = true end
end)

task.spawn(function()
    local ok, CameraShaker = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker", 2)) end)
    if ok and CameraShaker then
        local cam = workspace.CurrentCamera
        local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf) cam.CFrame = cam.CFrame * shakeCf end)
        shaker:Start()
        shaker:ShakeOnce(7, 16, 0, 0.5)
    end
end)

task.spawn(function()
    local scream = Instance.new("Sound", workspace)
    scream.Name = "SpawnScream"
    scream.SoundId = "rbxassetid://12544525055"
    scream.Volume = 0.1
    scream.PlaybackSpeed = 0.9
    for i = 1, 2 do Instance.new("DistortionSoundEffect", scream).Level = 1 end
    for i = 1, 3 do Instance.new("PitchShiftSoundEffect", scream).Octave = 0.5 end
    scream:Play()
    task.wait(3)
    scream:Destroy()
end)

local function triggerJumpscare()
    local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
    gui.Name = "JumpscareGui"
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local bg = Instance.new("Frame", gui)
    bg.Name = "Background"
    bg.BackgroundColor3 = Color3.fromRGB(3, 25, 99)
    bg.BorderSizePixel = 0
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.ZIndex = 999

    local face = Instance.new("ImageLabel", bg)
    face.Name = "Face"
    face.AnchorPoint = Vector2.new(0.5, 0.5)
    face.BackgroundTransparency = 1
    face.Position = UDim2.new(0.5, 0, 0.5, 0)
    face.ResampleMode = Enum.ResamplerMode.Pixelated
    face.Size = UDim2.new(0, 150, 0, 150)
    face.Image = "rbxassetid://12544525055"

    local sound = Instance.new("Sound", workspace)
    sound.Name = "MyEarsBurn"
    sound.SoundId = "rbxassetid://131082829387722"
    sound.PlaybackSpeed = 1
    sound.Volume = 5

    task.spawn(function()
        while gui.Parent do
            bg.BackgroundColor3 = Color3.fromRGB(3, 25, 99)
            task.wait(math.random(25, 100) / 1000)
            bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            task.wait(math.random(25, 100) / 1000)
        end
    end)

    TweenService:Create(face, TweenInfo.new(0.6), {Size = UDim2.new(0, 1850, 0, 1050), ImageTransparency = 0}):Play()
    sound:Play()
    task.wait(0.7)
    gui:Destroy()
    sound:Destroy()
end

local active, isWatching, canCheckMove, killed, lastPos = true, false, false, false, nil
local shakeConn, moveConn, roomConn

shakeConn = RunService.RenderStepped:Connect(function()
    if not active or not entity or not entity.Parent or killed then
        if shakeConn then shakeConn:Disconnect() end
        return
    end
    if isWatching and workspace.CurrentCamera then
        local rx = rng:NextNumber(-WATCH_SHAKE_INTENSITY, WATCH_SHAKE_INTENSITY)
        local ry = rng:NextNumber(-WATCH_SHAKE_INTENSITY, WATCH_SHAKE_INTENSITY)
        local rz = rng:NextNumber(-WATCH_SHAKE_INTENSITY, WATCH_SHAKE_INTENSITY)
        workspace.CurrentCamera.CFrame *= CFrame.Angles(math.rad(rx * 5), math.rad(ry * 5), math.rad(rz * 5))
    end
end)

moveConn = RunService.Heartbeat:Connect(function()
    if not active or not entity or not entity.Parent or killed then
        if moveConn then moveConn:Disconnect() end
        return
    end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")
    local hum = char and char:FindFirstChild("Humanoid")
    local isHiding = char and char:GetAttribute("Hiding")
    if not hrp or not hum or hum.Health <= 0 then return end

    if isWatching and canCheckMove and not isHiding then
        if canSeePlayer(char, head or hrp) and lastPos then
            if (hrp.Position - lastPos).Magnitude > MOVE_TOLERANCE or hum.MoveDirection.Magnitude > 0 then
                killed = true
                active = false
                if screamSound then screamSound:Stop() end
                hum.Health = 0
                task.spawn(triggerJumpscare)
                return
            end
        end
        lastPos = hrp.Position
    else
        lastPos = hrp.Position
    end
end)

task.spawn(function()
    task.wait(INITIAL_DELAY)
    while active and entity and entity.Parent and not killed do
        if screamSound then screamSound.TimePosition = 0 screamSound:Play() end
        isWatching = true
        canCheckMove = false
        task.wait(REACTION_TIME)
        if not active or killed then break end

        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        lastPos = hrp and hrp.Position or nil
        canCheckMove = true

        local watchDuration = rng:NextNumber(MIN_PHASE_TIME, MAX_PHASE_TIME)
        local elapsed = 0
        while elapsed < watchDuration and active and not killed do
            task.wait(0.05)
            elapsed += 0.05
        end
        if not active or killed then break end

        if screamSound then screamSound.TimePosition = 0 screamSound:Play() end
        isWatching = false
        canCheckMove = false

        local safeDuration = rng:NextNumber(MIN_PHASE_TIME, MAX_PHASE_TIME)
        elapsed = 0
        while elapsed < safeDuration and active and not killed do
            task.wait(0.05)
            elapsed += 0.05
        end
    end
end)

roomConn = latestRoomObj.Changed:Connect(function(newRoomNum)
    if newRoomNum > spawnRoomNum then
        active = false
        isWatching = false
        if roomConn then roomConn:Disconnect() end
        if moveConn then moveConn:Disconnect() end
        if shakeConn then shakeConn:Disconnect() end
        if screamSound then screamSound:Stop() end
        if entity then entity:Destroy() end
    end
end)
