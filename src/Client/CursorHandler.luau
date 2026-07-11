--!strict
local Cursor = {}


local Players   	   = game:GetService('Players')
local RunService 	   = game:GetService('RunService')
local TweenService	   = game:GetService('TweenService')
local UserInputService = game:GetService('UserInputService')


local SettingsHandler = require(script.Parent.SettingsHandler.SettingsHandler)

Cursor.ShiftlockEnabled = false
Cursor.ForcedShiftlock  = false

local function UpdateShiftlock()
	if Cursor.ShiftlockEnabled or Cursor.ForcedShiftlock then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		return;
	end;
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

function Cursor:Init()
	task.spawn(function()
		local player		 = Players.LocalPlayer :: Player
		local playerGui		 = player.PlayerGui
		playerGui:WaitForChild("MouseUI",7)
		
		
		local crosshair		 = playerGui:WaitForChild("MouseUI"):WaitForChild("Crosshair") :: typeof(playerGui.MouseUI.Crosshair)			 
		local mouse			 = player:GetMouse()
		UserInputService.MouseIconEnabled = false


		---Configurations
		crosshair.Shiftlock.Image = SettingsHandler:Get("Mouse_Icon").Value


		SettingsHandler.OnSettingChanged:Connect(function(settingName : SettingsHandler.SettingName, newValue : string)
			if settingName ~= "Mouse_Icon" then
				return;
			end;
			crosshair.Shiftlock.Image = newValue
		end)

		UserInputService.InputBegan:Connect(function(Input)
			if Input.KeyCode == Enum.KeyCode.LeftControl then 
				Cursor.ShiftlockEnabled = not Cursor.ShiftlockEnabled
				UpdateShiftlock()
			end;
		end)



		local isTweening = false

		RunService.RenderStepped:Connect(function()
			crosshair.Regular.Position = crosshair.Regular.Position:Lerp(UDim2.new(0, mouse.X, 0, mouse.Y), 0.5)
			crosshair.Shiftlock.Position  = crosshair.Shiftlock.Position:Lerp(UDim2.new(0, mouse.X, 0, mouse.Y), 0.5)
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and not isTweening then
				isTweening = true
				crosshair.Shiftlock.Visible = true
				crosshair.Regular.Visible = false
				crosshair.Shiftlock.ImageTransparency = 1
				
				TweenService:Create(crosshair.Shiftlock, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					["Rotation"] = -180;
					["ImageTransparency"] = 0;
				}):Play()
				
				return
			end
			
			if UserInputService.MouseBehavior == Enum.MouseBehavior.Default and isTweening  then
				isTweening = false
				crosshair.Regular.Visible = true
				
				TweenService:Create(crosshair.Shiftlock, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					["Rotation"] = 0;
					["ImageTransparency"] = 1;
				}):Play()
			end
		end)
	end)
end

function Cursor.ForceShiftlock(bool : boolean)
	Cursor.ForcedShiftlock = bool
	UpdateShiftlock()
end

return Cursor