--!strict
local Cursor = {}


local Players    = game:GetService('Players')
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService')
local UserInputService = game:GetService('UserInputService')

Cursor.ShiftlockEnabled = false
Cursor.ForcedShiftlock = false

local function UpdateShiftlock()
	if Cursor.ShiftlockEnabled or Cursor.ForcedShiftlock then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		return;
	end;
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

function Cursor:Init()
	task.spawn(function()
		local Player		 = Players.LocalPlayer :: Player
		local PlayerGui		 = Player.PlayerGui
		
		repeat
			task.wait()
		until PlayerGui:FindFirstChild("MouseUI")
		
		local Crosshair		 = PlayerGui:WaitForChild("MouseUI"):WaitForChild("Crosshair") :: typeof(PlayerGui.MouseUI.Crosshair)			 
		local Mouse			 = Player:GetMouse()
		UserInputService.MouseIconEnabled = false


		---Configurations
		local SettingsHandler = require(script.Parent.SettingsHandler.SettingsHandler)
		Crosshair.Shiftlock.Image = SettingsHandler:Get("Mouse_Icon").Value


		SettingsHandler.OnSettingChanged:Connect(function(settingName : SettingsHandler.SettingName, newValue : string)
			if settingName ~= "Mouse_Icon" then
				return;
			end;
			Crosshair.Shiftlock.Image = newValue
		end)

		UserInputService.InputBegan:Connect(function(Input)
			if Input.KeyCode == Enum.KeyCode.LeftControl then 
				Cursor.ShiftlockEnabled = not Cursor.ShiftlockEnabled
				UpdateShiftlock()
			end;
		end)



		local isTweening = false

		RunService.RenderStepped:Connect(function()
			Crosshair.Regular.Position = Crosshair.Regular.Position:Lerp(UDim2.new(0, Mouse.X, 0, Mouse.Y), 0.5)
			Crosshair.Shiftlock.Position  = Crosshair.Shiftlock.Position:Lerp(UDim2.new(0, Mouse.X, 0, Mouse.Y), 0.5)
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and not isTweening then
				isTweening = true
				Crosshair.Shiftlock.Visible = true
				Crosshair.Regular.Visible = false
				Crosshair.Shiftlock.ImageTransparency = 1
				
				TweenService:Create(Crosshair.Shiftlock, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					["Rotation"] = -180;
					["ImageTransparency"] = 0;
				}):Play()
				
				return
			end
			
			if UserInputService.MouseBehavior == Enum.MouseBehavior.Default and isTweening  then
				isTweening = false
				Crosshair.Regular.Visible = true
				
				TweenService:Create(Crosshair.Shiftlock, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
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