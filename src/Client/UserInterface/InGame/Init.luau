--!strict

local InGame = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Utilities = require(Shared.Utilities.Utilities)

local Characters = Shared.Characters


local Dependencies = script.Parent.Dependencies
local Viewport = require(Dependencies.Viewport)
local Abilities = require(Dependencies.Abilities)

local KeybindHandler = require(script.Parent.Parent.Parent.KeybindHandler.KeybindHandler)

function InGame:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse = Player:GetMouse() :: Mouse
	local PlayerGui = Player.PlayerGui

	local Camera = workspace.Camera :: Camera

	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)

	local Frame = GameUI.Game
	Frame.Visible = false
	
	local Main = Frame.Main
	local Escape = Frame.Escape
	local Info = Frame.Info
	
	
	InGame.Frame = Frame
	
	
	workspace:GetAttributeChangedSignal("Time"):Connect(function()
		Main.Timer.Text = Utilities:FormatTime(workspace:GetAttribute("Time"))
		--[[if workspace:GetAttribute("Time") <= 80 then
			Main.Visible = false
			Escape.Visible = true
		else
			Main.Visible = true
			Escape.Visible = false
		end]]
	end)
end



function InGame.Update(Enabled : boolean, AbilityNames : {}?)
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	
	local MainUI = PlayerGui:WaitForChild("MainUI", 15) :: typeof(PlayerGui.MainUI)
	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)
	
	local Frame = InGame.Frame
	
	GameUI.Character:ClearAllChildren()
	
	MainUI.Enabled = not Enabled
	GameUI.Enabled = Enabled
	Frame.Visible = Enabled
	
	if Enabled then
		Viewport.New(Frame.Info.CharacterViewport)
		Abilities.Update(Frame.Hotbar.Container, AbilityNames)
	end
end



return InGame