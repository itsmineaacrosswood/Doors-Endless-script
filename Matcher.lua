-- Matcher Fixed (V2.4)

local v1 = loadstring(game:HttpGet('https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Entity%20Spawner/V2/Source.lua'))().Create
local v2 = {
    Entity = {
        Name = 'Matcher',
        Asset = 'rbxassetid://13197669694',
        HeightOffset = 0,
    },
}
local v3 = {
    Flicker = {
        Enabled = true,
        Duration = 0.5,
    },
    Shatter = true,
    Repair = true,
}

v2.Lights = v3
v2.Earthquake = {Enabled = false}
v2.CameraShake = {
    Enabled = true,
    Range = 70,
    Values = {
        7,
        16,
        0,
        0.5,
    },
}
v2.Movement = {
    Speed = 90,
    Delay = 3,
    Reversed = false,
}
v2.Rebounding = {
    Enabled = false,
    Type = 'Ambush',
    Min = 2,
    Max = 4,
    Delay = 7,
}
v2.Damage = {
    Enabled = true,
    Range = 40,
    Amount = 100,
}
v2.Crucifixion = {
    Enabled = true,
    Range = 40,
    Resist = false,
    Break = true,
}
v2.Death = {
    Type = 'Guiding',
    Hints = {
        'You dead to who called Matcher (e.d. FIXED)',
        'Ты даун',
        'Хера ты умер, пидор, он ещё изичнее чем Рибаунт',
        'Иди домой снова',
    },
    Cause = '',
}

local v4 = v1(v2)

v4:SetCallback('OnSpawned', function()
    print('Entity has spawned')
    local v6 = Instance.new('Sound')

    v6.Parent = game.Workspace
    v6.Name = 'Scream'
    v6.SoundId = 'rbxassetid://12544525055'
    v6.Volume = 5
    v6.PlaybackSpeed = 0.9

    local v7 = Instance.new('DistortionSoundEffect')

    v7.Parent = v6
    v7.Level = 1

    local v8 = Instance.new('DistortionSoundEffect')

    v8.Parent = v6
    v8.Level = 1

    local v9 = Instance.new('PitchShiftSoundEffect')

    v9.Parent = v6
    v9.Octave = 0.5

    local v10 = Instance.new('PitchShiftSoundEffect')

    v10.Parent = v6
    v10.Octave = 0.5

    local v11 = Instance.new('PitchShiftSoundEffect')

    v11.Parent = v6
    v11.Octave = 0.5
    v6.Volume = 0.1

    v6:Play()
    wait(3)

    local v17 = Instance.new('Sound')

    v17.Parent = game.Workspace
    v17.Name = 'Spawn'
    v17.SoundId = 'rbxassetid://0'
    v17.PlaybackSpeed = 1
    v17.Volume = 5

    v17:Play()
end)
v4:SetCallback('OnStartMoving', function()
    print('Entity has started moving')
end)
v4:SetCallback('OnEnterRoom', function(p18, p19)
    if p19 == true then
        print('Entity has entered room: ' .. p18.Name .. ' for the first time')
    else
        print('Entity has entered room: ' .. p18.Name .. ' again')
    end
end)
v4:SetCallback('OnLookAt', function(p20)
    if p20 == true then
        print('Player is looking at entity')
    else
        print('Player view is obstructed by something')
    end
end)
v4:SetCallback('OnRebounding', function(p21)
    if p21 == true then
        print('Entity has started rebounding')
    else
        print('Entity has finished rebounding')
    end
end)
v4:SetCallback('OnDespawning', function()
    print('Entity is despawning')
    
    local latestRoomValue = game.ReplicatedStorage.GameData.LatestRoom.Value
    local currentRoom = workspace.CurrentRooms:FindFirstChild(tostring(latestRoomValue))
    
    if currentRoom and currentRoom:FindFirstChild("Door") then
        local door = currentRoom.Door
        if door:FindFirstChild("ClientOpen") then
            door.ClientOpen:FireServer()
        end
    end
end)
v4:SetCallback('OnDespawned', function()
    print('Entity has despawned')
end)
v4:SetCallback('OnDamagePlayer', function(p23)
    if p23 == 0 then
        print('Entity has killed the player')
        local vu1 = Instance.new('ScreenGui')
        local vu2 = Instance.new('Frame')
        local v3 = Instance.new('ImageLabel')

        vu1.Name = 'JumpscareGui'
        vu1.IgnoreGuiInset = true
        vu1.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        vu1.Parent = game.Players.LocalPlayer:WaitForChild('PlayerGui')
        vu2.Name = 'Background'
        vu2.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        vu2.BorderSizePixel = 0
        vu2.Size = UDim2.new(1, 0, 1, 0)
        vu2.ZIndex = 999
        v3.Name = 'Face'
        v3.AnchorPoint = Vector2.new(0.5, 0.5)
        v3.BackgroundTransparency = 1
        v3.Position = UDim2.new(0.5, 0, 0.5, 0)
        v3.ResampleMode = Enum.ResamplerMode.Pixelated
        v3.Size = UDim2.new(0, 150, 0, 150)
        v3.Image = 'rbxassetid://11263840386'
        vu2.Parent = vu1
        v3.Parent = vu2

        local v4 = Instance.new('Sound')

        v4.Parent = workspace
        v4.Name = 'MyEarsBurn'
        v4.SoundId = 'rbxassetid://131082829387722'
        v4.PlaybackSpeed = 1
        v4.Volume = 5

        task.spawn(function()
            while vu1.Parent do
                vu2.BackgroundColor3 = Color3.fromRGB(255, 0, 0)

                task.wait(math.random(25, 100) / 1000)

                vu2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

                task.wait(math.random(25, 100) / 1000)
            end
        end)
        game.TweenService:Create(v3, TweenInfo.new(0.6), {
            Size = UDim2.new(0, 1850, 0, 1050),
            ImageTransparency = 0,
        }):Play()
        v4:Play()
        task.wait(0.7)

        local v8 = vu1

        vu1.Destroy(v8)
    else
        print('Entity has damaged the player')
    end
end)
v4:Run()
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
wait(2)
