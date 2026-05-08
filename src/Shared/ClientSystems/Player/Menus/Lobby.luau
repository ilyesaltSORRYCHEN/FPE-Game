export type MenuType = {
	Frame : Frame;
	Loaded : boolean;
} 



local Menu = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds

function Menu:Init()
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera
	local MainGui = PlayerGui:WaitForChild("Lobby", 15)
	
	local Frame = script.Lobby:Clone()
	Menu.Frame = Frame
	
	Frame.Parent = MainGui
	Frame.Visible = false
	
	local function OpenMainMenu()
		
	end
	
	function Menu.OpenMenu()
		Frame.Visible = true
		
		Camera.CameraSubject = Player.Character
		Camera.CameraType = Enum.CameraType.Custom
	end
end

return Menu :: (MenuType)