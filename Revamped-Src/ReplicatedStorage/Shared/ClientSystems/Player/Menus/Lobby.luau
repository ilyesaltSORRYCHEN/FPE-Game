local Menu = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

function Menu.Init()
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	local MainGui = PlayerGui:WaitForChild("MainUI")
	
	local Frame = script:FindFirstChildOfClass("Frame"):Clone()
	Menu.Frame = Frame
	
	Frame.Parent = MainGui
	Frame.Visible = true
	
	ReplicatedStorage.Timer.Changed:Connect(function()
		if ReplicatedStorage.Timer.Value <= 10 then
			script.Bleep:Play()
			Frame.Time.TextColor3 = Color3.new(1, 0, 0)
			TweenService:Create(Frame.Time, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				["TextColor3"] = Color3.new(1, 1, 1);
			}):Play()
		end
		Frame.Time.Text = ReplicatedStorage.Timer.Value
	end)
end

return Menu
