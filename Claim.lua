-- Claim Fixed (V2.5)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local ASSET_ID = "rbxassetid://12868453366"
local DURATION = 17
local PREPARE_TIME = 5
local WATCH_SHAKE_INTENSITY = 0.12

local rng = Random.new()

local latestRoomNumber = ReplicatedStorage.GameData.LatestRoom.Value
local currentRoom = workspace.CurrentRooms:FindFirstChild(tostring(latestRoomNumber))

if not currentRoom then
    return
end

local objects = game:GetObjects(ASSET_ID)
local entity = objects[1]
if not entity then
    return
end

entity.Name = "Claim"
entity.Parent = workspace

local entrance = currentRoom:FindFirstChild("RoomEntrance")
local exit = currentRoom:FindFirstChild("RoomExit")
local centerPos

if entrance and exit then
    local midPoint = entrance.Position:Lerp(exit.Position, 0.5)
    centerPos = Vector3.new(midPoint.X, entrance.Position.Y + 3.5, midPoint.Z)
else
    local roomCF, roomSize = currentRoom:GetBoundingBox()
    centerPos = Vector3.new(roomCF.Position.X, roomCF.Position.Y, roomCF.Position.Z)
end

for _, obj in ipairs(entity:GetDescendants()) do
    if obj:IsA("BasePart") then
        obj.Anchored = true
        obj.CanCollide = false
    end
end

if entrance then
    entity:PivotTo(CFrame.lookAt(centerPos, Vector3.new(entrance.Position.X, centerPos.Y, entrance.Position.Z)))
else
    entity:PivotTo(CFrame.new(centerPos))
end

local idleSound = entity:FindFirstChild("Idle", true)
local cueSound = entity:FindFirstChild("Cue", true)

if idleSound and idleSound:IsA("Sound") then
    idleSound:Stop()
    idleSound.Playing = false
end

if cueSound and cueSound:IsA("Sound") then
    cueSound:Stop()
    cueSound.Looped = false
    cueSound:Play()
end

task.spawn(function()
    local scream = Instance.new("Sound")
    scream.Parent = workspace
    scream.Name = "Scream"
    scream.SoundId = "rbxassetid://91143975055"
    scream.Volume = 0.5
    scream.PlaybackSpeed = 0.9

    local dist1 = Instance.new("DistortionSoundEffect", scream)
    dist1.Level = 1
    local pitch1 = Instance.new("PitchShiftSoundEffect", scream)
    pitch1.Octave = 0.5

    scream:Play()
    game.Debris:AddItem(scream, 6)

    task.wait(PREPARE_TIME)

    local spawnSound = Instance.new("Sound")
    spawnSound.Parent = workspace
    spawnSound.Name = "Spawn"
    spawnSound.SoundId = "rbxassetid://911413"
    spawnSound.PlaybackSpeed = 0.9
    spawnSound.Volume = 5
    spawnSound:Play()
    game.Debris:AddItem(spawnSound, 5)

    if idleSound and idleSound:IsA("Sound") and entity and entity.Parent then
        idleSound:Play()
    end
end)

local function canSeePlayer(originPos, targetChar)
    local hrp = targetChar:FindFirstChild("HumanoidRootPart")
    local head = targetChar:FindFirstChild("Head")
    if not hrp then return false end

    local targetPoints = {hrp.Position}
    if head then
        table.insert(targetPoints, head.Position)
    end

    for _, point in ipairs(targetPoints) do
        local currentOrigin = originPos
        local ignoreList = {entity, targetChar}
        local blocked = false

        for _ = 1, 10 do
            local rayParams = RaycastParams.new()
            rayParams.FilterDescendantsInstances = ignoreList
            rayParams.FilterType = Enum.RaycastFilterType.Exclude

            local direction = point - currentOrigin
            local result = workspace:Raycast(currentOrigin, direction, rayParams)

            if not result then
                return true
            end

            local hitPart = result.Instance
            if hitPart.Transparency >= 0.95 and not hitPart.CanCollide then
                table.insert(ignoreList, hitPart)
                currentOrigin = result.Position + direction.Unit * 0.05
            else
                blocked = true
                break
            end
        end

        if not blocked then
            return true
        end
    end

    return false
end

local isActive = false
local killed = false

task.delay(PREPARE_TIME, function()
    if not entity or not entity.Parent then return end
    isActive = true
end)

local shakeConn
shakeConn = RunService.RenderStepped:Connect(function()
    if not entity or not entity.Parent or killed then
        if shakeConn then shakeConn:Disconnect() end
        return
    end

    if isActive and workspace.CurrentCamera then
        local rx = rng:NextNumber(-WATCH_SHAKE_INTENSITY, WATCH_SHAKE_INTENSITY)
        local ry = rng:NextNumber(-WATCH_SHAKE_INTENSITY, WATCH_SHAKE_INTENSITY)
        local rz = rng:NextNumber(-WATCH_SHAKE_INTENSITY, WATCH_SHAKE_INTENSITY)
        workspace.CurrentCamera.CFrame *= CFrame.Angles(math.rad(rx * 5), math.rad(ry * 5), math.rad(rz * 5))
    end
end)

local connection
connection = RunService.Heartbeat:Connect(function()
    if not entity or not entity.Parent or killed then
        if connection then connection:Disconnect() end
        return
    end

    if not isActive then return end

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")

    if hrp and hum and hum.Health > 0 then
        local isHiding = char:GetAttribute("Hiding") == true
        if isHiding then return end

        local entityPos = entity:GetPivot().Position

        if canSeePlayer(entityPos, char) then
            killed = true
            hum.Health = 0
        end
    end
end)

task.delay(DURATION, function()
    if shakeConn then shakeConn:Disconnect() end
    if connection then connection:Disconnect() end
    if entity then entity:Destroy() end
end)
