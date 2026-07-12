local Device = {}

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

function Device:Init()
	local DeviceChange = Instance.new("BindableEvent")
	DeviceChange.Parent = script
	
	local InputTypes = {
		"Keyboard";
		"Touch";
		"Gamepad1";
	}
	
	local PlatformTypes = {
		["Keyboard"] = "Keyboard";
		["Touch"] = "Mobile";
		["Gamepad1"] = "Gamepad";
	}
	
	Device.Changed = DeviceChange.Event
	Device.CurrentDevice = InputTypes[UserInputService:GetLastInputType().Name]
	
	UserInputService.LastInputTypeChanged:Connect(function(LastInput)
		if LastInput == Enum.UserInputType.Touch then
			LastInput = Enum.UserInputType[UserInputService.GamepadEnabled and "Gamepad1" or "Touch"]
		end
		
		local UpdatedDevice = PlatformTypes[LastInput.Name]
		
		if table.find(InputTypes, LastInput.Name) and Device.CurrentDevice ~= UpdatedDevice then
			Device.CurrentDevice = UpdatedDevice
		end
	end)
end

function Device:GetDevice() : DeviceType
	return self.CurrentDevice :: DeviceType
end

export type DeviceType = "Mobile" | "Gamepad" | "Keyboard"

return Device