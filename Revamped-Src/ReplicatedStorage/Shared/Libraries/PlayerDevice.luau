local Device = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Libraries = ReplicatedStorage:FindFirstChild("Libraries")

function Device.Initalize(_)
	if RunService:IsClient() then
		local UserInputService = game:GetService("UserInputService")
		local Network = require(Libraries.Network)
		
		local BindableEvent = Instance.new("BindableEvent")
		BindableEvent.Parent = script
		
		local InputTypes = {
			"Keyboard";
			"Touch";
			"Gamepad1";
		}

		local InputTypeDevices = {
			["Keyboard"] = "PC";
			["Touch"] = "Mobile";
			["Gamepad1"] = "Console";
		}
		Device.Changed = BindableEvent.Event
		Device.Device = InputTypeDevices[UserInputService:GetLastInputType().Name]
		Network:FireServer("SetDevice", "r", Device.Device)

		UserInputService.LastInputTypeChanged:Connect(function(LastInput)
			if LastInput == Enum.UserInputType.Touch and UserInputService.GamepadEnabled then
				LastInput = Enum.UserInputType.Gamepad1
			end

			local SelectedInput = InputTypeDevices[LastInput.Name]
			if table.find(InputTypes, LastInput.Name) and Device.Device ~= SelectedInput then
				Device.Device = SelectedInput
				BindableEvent:Fire(SelectedInput)
				Network:FireServer("SetDevice", "r", SelectedInput)
			end
		end)
	else
		return
	end
end

function Device:GetDevice()
	return self.Device
end

return Device