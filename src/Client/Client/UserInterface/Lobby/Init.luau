--!strict

local Lobby = {}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Network = require(Shared.BaseNetwork)

local Assets = Shared.Assets
local Sounds = Assets.Sounds


local TextTweenDuration = 0.65
local MinimumLowTick = 15


Lobby.Debounce = false


function Lobby:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera :: Camera
	local MainUI = PlayerGui:WaitForChild("MainUI", 15) :: typeof(PlayerGui.MainUI)
	
	local Frame = MainUI:WaitForChild("Lobby", 15) :: typeof(MainUI.Lobby)
	Frame.Visible = false
	
	Lobby.Frame = Frame
	
	
	local TimeLabel = Frame.Time
	local StatusLabel = Frame.Status
	
	
	
	local function OpenMainMenu()
		
	end
	
	
	
	
	function Lobby.OpenMenu()
		Frame.Visible = true
		
		Network.Players.packets.Status.send("Playing", Player)
		
		Camera.CameraSubject = Player.Character
		Camera.CameraType = Enum.CameraType.Custom
	end
	
	
	
	
	
	workspace:GetAttributeChangedSignal("Time"):Connect(function()
		TimeLabel.Text = workspace:GetAttribute("Time")
		
		if workspace:GetAttribute("Time") <= MinimumLowTick then
			TimeLabel.TextColor3 = Color3.new(1, 0, 0.2)
			TweenService:Create(TimeLabel, TweenInfo.new(TextTweenDuration), {
				["TextColor3"] = Color3.new(1, 1, 1);
			}):Play()
			Sounds.SFX.UI.Bleep:Play()
		end
	end)
	
	
	
	workspace:GetAttributeChangedSignal("Status"):Connect(function()
		local Status = `< {workspace:GetAttribute("Status")} >`
		
		StatusLabel.MaxVisibleGraphemes = 0
		StatusLabel.Text = Status
		
		TweenService:Create(StatusLabel, TweenInfo.new(TextTweenDuration), {
			["MaxVisibleGraphemes"] = #Status;
		}):Play()
		
		task.delay(TextTweenDuration, function()
			StatusLabel.MaxVisibleGraphemes = -1
		end)
	end)
end

return Lobby