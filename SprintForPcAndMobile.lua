local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local isActive = false
local boostSpeed = 6
local maxStamina = 100
local stamina = 100
local drainRate = 22
local regenRate = 16
local canSprint = true

local oldGui = playerGui:FindFirstChild("DoorsSprintSystemGui")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DoorsSprintSystemGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local barBg = Instance.new("Frame")
barBg.Name = "SprintBarBackground"
barBg.Size = UDim2.new(0, 150, 0, 9)
barBg.Position = UDim2.new(1, -170, 1, -14)
barBg.BackgroundColor3 = Color3.fromRGB(25, 20, 18)
barBg.BackgroundTransparency = 0.2
barBg.BorderSizePixel = 0
barBg.Parent = screenGui

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 5)
barCorner.Parent = barBg

local barStroke = Instance.new("UIStroke")
barStroke.Color = Color3.fromRGB(255, 225, 180)
barStroke.Thickness = 1.5
barStroke.Parent = barBg

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 225, 180)
barFill.BorderSizePixel = 0
barFill.Parent = barBg

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 5)
fillCorner.Parent = barFill

local mobileButton = nil

local function updateVisuals()
	local ratio = math.clamp(stamina / maxStamina, 0, 1)
	barFill.Size = UDim2.new(ratio, 0, 1, 0)
	
	if not canSprint then
		barFill.BackgroundColor3 = Color3.fromRGB(180, 75, 75)
	elseif isActive then
		barFill.BackgroundColor3 = Color3.fromRGB(255, 240, 200)
	else
		barFill.BackgroundColor3 = Color3.fromRGB(210, 180, 140)
	end

	if mobileButton then
		local targetColor = isActive and Color3.fromRGB(180, 130, 70) or Color3.fromRGB(30, 25, 22)
		mobileButton.BackgroundColor3 = targetColor
	end
end

local function toggleSprint(state)
	if state == nil then
		state = not isActive
	end
	if state and (not canSprint or stamina <= 5) then
		return
	end
	isActive = state
	updateVisuals()
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Q then
		toggleSprint()
	end
end)

if isMobile then
	mobileButton = Instance.new("TextButton")
	mobileButton.Name = "ActionButton"
	mobileButton.Size = UDim2.new(0, 65, 0, 65)
	mobileButton.Position = UDim2.new(1, -210, 1, -255)
	mobileButton.BackgroundColor3 = Color3.fromRGB(30, 25, 22)
	mobileButton.BackgroundTransparency = 0.25
	mobileButton.Text = "SPRINT\n(Q)"
	mobileButton.TextColor3 = Color3.fromRGB(255, 225, 180)
	mobileButton.Font = Enum.Font.Oswald
	mobileButton.TextSize = 18
	mobileButton.Parent = screenGui

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 12)
	uiCorner.Parent = mobileButton

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(255, 225, 180)
	uiStroke.Thickness = 2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = mobileButton

	mobileButton.MouseButton1Click:Connect(function()
		toggleSprint()
	end)
end

RunService.Heartbeat:Connect(function(deltaTime)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")

	local isMoving = humanoid and humanoid.MoveDirection.Magnitude > 0
	local isBlocked = not humanoid or not rootPart or humanoid.Health <= 0 or humanoid.Sit or rootPart.Anchored or (character and character:GetAttribute("Hiding"))

	if isActive and not isBlocked and isMoving and stamina > 0 then
		rootPart.CFrame = rootPart.CFrame + (humanoid.MoveDirection * boostSpeed * deltaTime)
		stamina = math.max(0, stamina - drainRate * deltaTime)
		if stamina <= 0 then
			isActive = false
			canSprint = false
		end
	else
		if isActive and (isBlocked or stamina <= 0) then
			isActive = false
		end
		stamina = math.min(maxStamina, stamina + regenRate * deltaTime)
		if stamina >= 25 then
			canSprint = true
		end
	end

	updateVisuals()
end)
