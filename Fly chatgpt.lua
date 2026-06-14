local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "ChatGPT"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 140)
frame.Position = UDim2.new(0.5, -110, 0.5, -70)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
title.Text = "ChatGPT"
title.TextColor3 = Color3.new(1,1,1)
title.Parent = frame

local titleCorner = Instance.new("UICorner")
titleCorner.Parent = title

local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0.8, 0, 0, 50)
flyButton.Position = UDim2.new(0.1, 0, 0.45, 0)
flyButton.Text = "FLY OFF"
flyButton.TextColor3 = Color3.new(1,1,1)
flyButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
flyButton.Parent = frame

local buttonCorner = Instance.new("UICorner")
buttonCorner.Parent = flyButton

-- Перетаскивание окна
frame.Active = true
local dragging = false
local dragStart
local startPos

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

title.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	) then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

local flying = false
local flyForce
local flyGyro

local function toggleFly()
	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:WaitForChild("HumanoidRootPart")

	if not flying then
		flying = true

		flyForce = Instance.new("BodyVelocity")
		flyForce.MaxForce = Vector3.new(999999,999999,999999)
		flyForce.Velocity = Vector3.new(0,50,0)
		flyForce.Parent = hrp

		flyGyro = Instance.new("BodyGyro")
		flyGyro.MaxTorque = Vector3.new(999999,999999,999999)
		flyGyro.CFrame = hrp.CFrame
		flyGyro.Parent = hrp

		flyButton.Text = "FLY ON"
		flyButton.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
	else
		flying = false

		if flyForce then flyForce:Destroy() end
		if flyGyro then flyGyro:Destroy() end

		flyButton.Text = "FLY OFF"
		flyButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
	end
end

flyButton.MouseButton1Click:Connect(toggleFly)

RunService.RenderStepped:Connect(function()
	if flying and flyGyro and player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			flyGyro.CFrame = workspace.CurrentCamera.CFrame
		end
	end
end)
