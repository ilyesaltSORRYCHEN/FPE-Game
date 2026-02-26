local Debug = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

function Debug.Init()
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	local DebugUI = PlayerGui:WaitForChild("DebugUI")
	
	local Frame = script:FindFirstChildOfClass("Frame"):Clone()
	Debug.Frame = Frame
	
	Frame.Parent = DebugUI
	Frame.Visible = true
	
	local FpsLabel = Frame:WaitForChild("FPS")
	local VersionLabel = Frame:WaitForChild("Version")
	
	local FramesPerSecond = 0

	VersionLabel.Text = `SERVER VERSION: {game.PlaceVersion}`
	VersionLabel.Visible = true
	
	RunService.RenderStepped:Connect(function(DeltaTime)
		FramesPerSecond = 1 / DeltaTime
	end)
	
	
	while task.wait(1.5) do
		FpsLabel.Text = tostring(math.ceil(FramesPerSecond)) .. " FPS"
		if FramesPerSecond >= 60  then
			FpsLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
		elseif FramesPerSecond < 45 then
			FpsLabel.TextColor3 = Color3.fromRGB(255, 170, 50)
		elseif FramesPerSecond < 30 then
			FpsLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		end
	end
end

return Debug
