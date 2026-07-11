--!strict

local Settings = {}


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Packages = Shared.Packages

local Sounds = Assets.Sounds

local Icon = require(Packages.Icon)

local Transitions = require(script.Parent.Parent.Transitions)


local Client = script.Parent.Parent.Parent
local SettingsHandler = require(Client.SettingsHandler.SettingsHandler)


Settings.LastMenu = nil
Settings.Debounce = false
Settings.Open = false
Settings.Current = {}


function Settings:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	
	local MainUI = PlayerGui:WaitForChild("MainUI", 15) :: typeof(PlayerGui.MainUI)
	
	local Frame = MainUI:WaitForChild("Settings") :: typeof(MainUI.Settings)
	Frame.Visible = false
	
	Settings.Frame = Frame
	
	
	local function Return()
		local LastMenuModule = Settings.LastMenu.Location
		
		Settings.Open = false
		Frame.Visible = false
		Transitions.new({
			["OldMenu"] = script.Name;
			["NewMenu"] = Settings.LastMenu.Name;
		})
		
		if LastMenuModule.OpenMenu then
			LastMenuModule.OpenMenu()
		end
	end
	
	function Settings.OpenMenu()
		Settings.Open = not Settings.Open
		Frame.Visible = not Frame.Visible
	end
	
	--[[
	for Setting, Info in SettingsHandler._settings do
		for _, SettingData in Info do
			if type(SettingData) ~= "table" then
				
			else
				Settings.Current[Setting] = Info
			end
		end
	end
	]]
	
	local SettingsButton = Icon.new()
	Settings.UIButton = SettingsButton
	
	SettingsButton:setOrder(2)
	SettingsButton:setLabel("Settings")
	SettingsButton:oneClick(true)
	SettingsButton:bindEvent("deselected", Settings.OpenMenu)
	SettingsButton:setEnabled(false)
	
	Frame.Buttons.Return.MouseButton1Click:Connect(Return)
end

function Settings.EnableButton(Bool : boolean)
	Settings.UIButton:setEnabled(Bool)
end


return Settings