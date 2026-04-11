--!strict
--[[
    Module for handling ability keybinds/input-methods
	Pretty much just iterates through InputHandlerObject's and 
	runs callbacks when inputs are fired.

	author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")


---Dependencies
local Shared            = ReplicatedStorage.Shared
local Packages          = Shared.Packages

local Utilities			= require(Shared.Utilities.Utilities)
local Signal            = require(Packages.Signal)
local SettingsHandler	= require(script.Parent.Parent.SettingsHandler.SettingsHandler)

local KeybindHandler = {

	_inputconn = {} :: {RBXScriptConnection};
	_device	   = ... :: (Device)
};


const KEYBIND_ADDED_SIGNAL = Signal.new() :: Signal.Signal<{InputHandlerObject}>

KEYBIND_ADDED_SIGNAL:Connect(function(binds : {InputHandlerObject})
	Utilities.DisconnectConnections(KeybindHandler._inputconn)					
	
	for index : number, InputInformation : InputHandlerObject in binds do 
		table.insert(KeybindHandler._inputconn, UserInputService.InputBegan:Connect(function(inp)
			if inp.KeyCode == SettingsHandler:Get("Keybinds")[index] then
				InputInformation.OnTriggered(InputInformation.Value)
			end;
		end))
	end;
end)

--[[

]]
function KeybindHandler.TrackInputs(inputs : {InputHandlerObject})
	KEYBIND_ADDED_SIGNAL:Fire(inputs)
end;






export type InputHandlerObject<T = string> = {
	OnTriggered : (T) -> ();
	Value 		: T ---Value to pass to the callback function 
	---usually an ability name.
};
type Keybinds = {string}
type Device = "Mobile" | "Console" | "Desktop"

return KeybindHandler



