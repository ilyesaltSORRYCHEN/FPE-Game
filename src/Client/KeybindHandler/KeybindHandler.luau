--!strict
--[[
    Module for handling ability keybinds/input-methods
	Pretty much just iterates through InputHandlerObject's and 
	runs callbacks when inputs are fired.

	author: @awsomegamoraing
	
	modified further by memes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")


---Dependencies
local Shared            = ReplicatedStorage.Shared
local Packages          = Shared.Packages

local Utilities			= require(Shared.Utilities.Utilities)
local Signal            = require(Packages.Signal)

local Client = script.Parent.Parent
local SettingsHandler	= require(Client.SettingsHandler.SettingsHandler)
local CurrentDevice = require(Client.Device)

local KeybindService = require(Shared.Services.KeybindService.KeybindService)

local KeybindHandler = {
	_connections = {} :: {RBXScriptConnection};
	_device	   = ... :: (CurrentDevice.DeviceType);
};


--[[const KEYBIND_ADDED_SIGNAL = Signal.new()() :: Signal.Signal<{InputHandlerObject}>

KEYBIND_ADDED_SIGNAL:Connect(function(binds : {InputHandlerObject})]]

function KeybindHandler.SetBinds(Context : string, GivenInput : InputHandlerObject) : AbilityButtonData
	local device = CurrentDevice:GetDevice()
	
	local playerKeybinds = SettingsHandler:Get("Keybinds")
	local keybindObject = KeybindService:Get(Context, GivenInput.Value)
	
	local finalData = {
		Name = keybindObject.Name;
		Index = GivenInput.Value;
		InputObjects = {};
	}
	
	if playerKeybinds and keybindObject then
		if keybindObject then
			for _, BindObject: InputBinding in keybindObject:GetChildren() do
				BindObject.PrimaryModifier = Enum.KeyCode[(playerKeybinds[BindObject.Name][Context][GivenInput.Index]).Name]
				BindObject.KeyCode = Enum.KeyCode[(playerKeybinds[BindObject.Name][Context][GivenInput.Index]).Name]
				table.insert(finalData.InputObjects, BindObject)
			end

			local conn = keybindObject.Pressed:Connect(function()
				GivenInput.OnTriggered(GivenInput.Value)
			end)

			table.insert(KeybindHandler._connections, conn)
			
			-- table.insert(KeybindHandler._assets, KeybindObject)
		end
	end
	
	
	local mouseButtonBinds: {[string]: string} = {
		["MouseLeftButton"] = "LMB";
		["MouseRightButton"] = "RMB";
		["MouseMiddleButton"] = "MMB";
	}
	

	local function IsMouseButtonKeybind(keyCode) : string
		for bind, bindName in mouseButtonBinds do
			if keyCode == bind then
				return bindName :: string
			else
				return keyCode
			end
		end
		return ""
	end
	
	local function DeviceChanged()
		local keyCode = (device == "Gamepad" and keybindObject.Gamepad or keybindObject.Keyboard).KeyCode.Name
		finalData.Keybind = IsMouseButtonKeybind(keyCode)
	end
	
	DeviceChanged()
	KeybindService:Enable(GivenInput.Value)
	finalData.DeviceChanged = CurrentDevice.Changed:Connect(DeviceChanged)
	
	return (finalData :: any) :: AbilityButtonData
end


function KeybindHandler.Clear(Context : string)
	KeybindService:Destroy(Context)
	Utilities.DisconnectConnections(KeybindHandler._connections)
	
	-- for _, v in KeybindHandler._assets do
	-- 	v:Destroy()
	-- end
end


export type InputHandlerObject<T = string> = {
	OnTriggered : (T) -> ();
	OnReleased : (T) -> ()?;
	Value 		: T; ---Value to pass to the callback function 
	Index 		: number?; ---Index of the keybind, used for switching keybinds.
};

export type AbilityButtonData = {
	InputObject : InputObject;
	Keybind : string;
	Index : number;
	DeviceChanged : RBXScriptConnection?;
}

type Keybinds = {string}


return KeybindHandler



