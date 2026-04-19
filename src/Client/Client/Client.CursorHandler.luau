--!strict

local Uis 		 = game:GetService('UserInputService')
local RunService = game:GetService('RunService')
local Players    = game:GetService("Players")

local Player		 = Players.LocalPlayer :: Player
local PlayerGui		 = Player.PlayerGui
local Crosshair		 = PlayerGui:WaitForChild("GameUI"):WaitForChild("Crosshair") :: typeof(PlayerGui.GameUI.Crosshair)			 
local Mouse			 = Player:GetMouse()
Uis.MouseIconEnabled     = false


---Configurations
local SettingsHandler = require(script.Parent.SettingsHandler.SettingsHandler)
Crosshair.Shiftlock.Image = SettingsHandler:Get("Mouse Icon").Value


SettingsHandler.OnSettingChanged:Connect(function(settingName : "Field Of View" | "Keybinds" | "Mouse Icon", newValue : string)
	if settingName ~= "Mouse Icon" then
		return;
	end;
	Crosshair.Shiftlock.Image = newValue
end)

--[[
	Actual logic
]]

local shiftlockEnabled = false

Uis.InputBegan:Connect(function(inp)
	if inp.KeyCode == Enum.KeyCode.LeftControl then 
		if Uis.MouseBehavior == Enum.MouseBehavior.LockCenter then
			Uis.MouseBehavior = Enum.MouseBehavior.Default
			shiftlockEnabled = false
			return;
		end;
		Uis.MouseBehavior = Enum.MouseBehavior.LockCenter
		shiftlockEnabled = true
	end;
end)



local isTweening = false
Crosshair.Parent.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

RunService.RenderStepped:Connect(function()
	Crosshair.Regular.Position = Crosshair.Regular.Position:Lerp(UDim2.new(0, Mouse.X, 0, Mouse.Y), 0.5)
	Crosshair.Shiftlock.Position  = Crosshair.Shiftlock.Position:Lerp(UDim2.new(0, Mouse.X, 0, Mouse.Y), 0.5)
	if Uis.MouseBehavior == Enum.MouseBehavior.LockCenter and not isTweening then
		isTweening = true
		Crosshair.Shiftlock.Visible = true
		Crosshair.Regular.Visible = false
		Crosshair.Shiftlock.ImageTransparency = 1
		game:GetService("TweenService"):Create(Crosshair.Shiftlock, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Rotation = -180;
			ImageTransparency = 0;
		}):Play()
		return
	end
	if Uis.MouseBehavior == Enum.MouseBehavior.Default and isTweening  then
		isTweening = false
		Crosshair.Regular.Visible = true
		game:GetService("TweenService"):Create(Crosshair.Shiftlock, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Rotation = 0;
			ImageTransparency = 1;
		}):Play()
	end
end)