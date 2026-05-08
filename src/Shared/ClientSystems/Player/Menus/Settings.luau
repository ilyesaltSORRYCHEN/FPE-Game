local Settings = {}


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds


local Transitions = require(script.Parent.Parent.Transitions)


Settings.LastMenu = nil
Settings.Open = false


function Settings:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	
	local MainUI = PlayerGui:WaitForChild("Lobby", 15)
	
	local Frame = script:FindFirstChildOfClass("Frame"):Clone()
	Frame.Visible = false
	Frame.Parent = MainUI
	
	Settings.Frame = Frame
	
	
	local function Return()
		local LastMenuModule = Settings.LastMenu.Location
		
		Settings.Open = false
		Frame.Visible = false
		Transitions:new({
			["OldMenu"] = script.Name;
			["NewMenu"] = Settings.LastMenu.Name;
		})
		
		if LastMenuModule.OpenMenu then
			LastMenuModule.OpenMenu()
		end
	end
	
	function Settings.OpenMenu()
		Settings.Open = true
		Frame.Visible = true
	end
	
	Frame.Buttons.Return.MouseButton1Click:Connect(Return)
end


return Settings