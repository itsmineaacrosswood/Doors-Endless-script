-- Welcome
task.spawn(function()
    local caption = game.Players.LocalPlayer:WaitForChild("PlayerGui").MainUI.MainFrame.Caption
    caption.TextColor3 = Color3.fromRGB(176, 156, 2)

task.wait(1)    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("33829!@#&/¡@011937", true)
    
    game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
    
    caption.TextColor3 = Color3.fromRGB(255, 0, 0)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Endless Mode Initiated.", true)
    task.wait(4)
    
    caption.TextColor3 = Color3.fromRGB(255, 115, 115)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Made by Sunetax (Scripter & modeler) and Guestly (Scripter & Rebound modeler)", true)
    task.wait(3)
    
    caption.TextColor3 = Color3.fromRGB(164, 255, 156)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption("Help By Sunetax (@itsmineaacrosswood)", true)
end)

task.wait(1)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/SprintForPcAndMobile.lua"))()

task.wait(2)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/EndlessDoorsDoorModel"))()

task.wait(3)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/Effects"))()

-- Matcher
coroutine.wrap(function()
    while true do
        task.wait(100)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(0)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/Matcher.lua"))()
    end
end)()

-- Claim
coroutine.wrap(function()
    while true do
        task.wait(150)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(0)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/Claim.lua"))()
    end
end)()

-- Matcher
coroutine.wrap(function()
    while true do
        task.wait(210)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(0)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/Matcher.lua"))()
    end
end)()

-- Overseer Eyes
coroutine.wrap(function()
    while true do
        task.wait(270)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(0)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/OverseerEyes.lua"))()
    end
end)()

-- Blink
coroutine.wrap(function()
    while true do
        task.wait(330)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(0)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/Blink.lua"))()
    end
end)()

-- Rebound
coroutine.wrap(function()
    while true do
        task.wait(390)
        game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
        task.wait(0)
loadstring(game:HttpGet("https://raw.githubusercontent.com/itsmineaacrosswood/Doors-Endless-script/refs/heads/main/Rebound"))()
    end
end)()
