local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ContextService = game:GetService("ContextActionService")

local Flight = {}

local part = script.Parent
local player = Players.LocalPlayer
local char = player.Character

local human = char:FindFirstChildOfClass("Humanoid")
local bPos = part:WaitForChild("FlightPos")
local bGyro = part:WaitForChild("FlightGyro")
local speedVal = script:WaitForChild("Speed")

local flying = true
local dir = {}
local connections = {}
local antiLoop

local function Check()
	return script.Parent == part
end

function Flight:Stop()
	flying = false
	if human then human.PlatformStand = false end

	if bPos then bPos.MaxForce = 0 end
	if bGyro then bGyro.MaxTorque = 0 end

	for _, Signal in ipairs(connections) do
		Signal:Disconnect()
	end
	table.clear(connections)

	script:Destroy()
end

function Flight:Start()
	local curSpeed = 0
	local topSpeed = speedVal.Value
	local speedInc = topSpeed/25
	local camera = workspace.CurrentCamera
	local antiReLoop = {}
	antiLoop = antiReLoop

	table.insert(connections, speedVal.Changed:Connect(function(speed)
		topSpeed = speed
		speedInc = topSpeed/25
	end))

	bPos.Position = part.Position
	bPos.MaxForce = math.huge
	bGyro.CFrame = part.CFrame
	bGyro.MaxTorque = 9e9

	task.spawn(function()
		while flying and antiLoop == antiReLoop do
			if not Check() then break end

			local new = bGyro.CFrame.Rotation + bPos.Position
			if not dir.Forward and not dir.Backward and not dir.Up and not dir.Down and not dir.Left and not dir.Right then
				curSpeed = 1
			else
				if dir.Up then new *= CFrame.new(0, curSpeed, 0) curSpeed += speedInc end
				if dir.Down then new *= CFrame.new(0, -curSpeed, 0) curSpeed += speedInc end
				if dir.Forward then new += camera.CFrame.LookVector * curSpeed curSpeed += speedInc end
				if dir.Backward then new -= camera.CFrame.LookVector * curSpeed curSpeed += speedInc end
				if dir.Left then new *= CFrame.new(-curSpeed, 0, 0) curSpeed += speedInc end
				if dir.Right then new *= CFrame.new(curSpeed, 0, 0) curSpeed += speedInc end

				if curSpeed > topSpeed then curSpeed = topSpeed end
			end

			human.PlatformStand = true
			bPos.Position = new.Position

			if dir.Forward then
				bGyro.CFrame = camera.CFrame*CFrame.Angles(-math.rad(curSpeed*7.5), 0, 0)
			elseif dir.Backward then
				bGyro.CFrame = camera.CFrame*CFrame.Angles(math.rad(curSpeed*7.5), 0, 0)
			else
				bGyro.CFrame = camera.CFrame
			end

			RunService.PreRender:Wait()
		end
	end)
end

local function HandleInput(input, isGame, bool)
	if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
		if input.KeyCode == Enum.KeyCode.W then dir.Forward = bool
		elseif input.KeyCode == Enum.KeyCode.A then dir.Left = bool
		elseif input.KeyCode == Enum.KeyCode.S then dir.Backward = bool
		elseif input.KeyCode == Enum.KeyCode.D then dir.Right = bool
		elseif input.KeyCode == Enum.KeyCode.Space then dir.Up = bool
		end
	end
end

table.insert(connections, UserInputService.InputBegan:Connect(function(input, isGame)
	HandleInput(input, isGame, true)
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input, isGame)
	HandleInput(input, isGame, false)
end))

return Flight