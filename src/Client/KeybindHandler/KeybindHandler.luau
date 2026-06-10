--!strict
--[[
    Module for handling ability keybinds/input-methods
	Pretty much just iterates through InputHandlerObject's and 
	runs callbacks when inputs are fired.

	author: @awsomegamoraing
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
	_assets = {};
};


--[[const KEYBIND_ADDED_SIGNAL = Signal.new()() :: Signal.Signal<{InputHandlerObject}>

KEYBIND_ADDED_SIGNAL:Connect(function(binds : {InputHandlerObject})]]

function KeybindHandler.SetBinds(Context : string, GivenInput : InputHandlerObject) : AbilityButtonData
	local Device = CurrentDevice:GetDevice()
	
	local PlayerKeybinds = SettingsHandler:Get("Keybinds")
	local KeybindObject = KeybindService:Get(Context, GivenInput.Value)
	
	local FinalData = {
		Name = KeybindObject.Name;
		Index = GivenInput.Value;
		InputObjects = {};
	}
	
	if PlayerKeybinds and KeybindObject then
		if KeybindObject then
			for _, BindObject: InputBinding in KeybindObject:GetChildren() do
				BindObject.PrimaryModifier = Enum.KeyCode[(PlayerKeybinds[BindObject.Name][Context][GivenInput.Index]).Name]
				BindObject.KeyCode = Enum.KeyCode[(PlayerKeybinds[BindObject.Name][Context][GivenInput.Index]).Name]
				table.insert(FinalData.InputObjects, BindObject)
			end
			
			KeybindHandler._connections[GivenInput.Value] = KeybindObject.Pressed:Connect(function()
				GivenInput.OnTriggered(GivenInput.Value)
			end)
			
			KeybindHandler._assets[GivenInput.Value] = KeybindObject;
		end
	end
	
	
	local MouseButtonBinds = {
		["MouseLeftButton"] = "LMB";
		["MouseRightButton"] = "RMB";
		["MouseMiddleButton"] = "MMB";
	}
	

	local function IsMouseButtonKeybind(KeyCode) : string
		for Bind, BindName in MouseButtonBinds do
			if KeyCode == Bind then
				return BindName :: string
			else
				return KeyCode
			end
		end
	end
	
	local function DeviceChanged()
		local KeyCode = (Device == "Gamepad" and KeybindObject.Gamepad or KeybindObject.Keyboard).KeyCode.Name
		FinalData.Keybind = IsMouseButtonKeybind(KeyCode)
	end
	
	DeviceChanged()
	KeybindService:Enable(GivenInput.Value)
	FinalData.DeviceChanged = CurrentDevice.Changed:Connect(DeviceChanged)
	
	return FinalData
end


function KeybindHandler.Clear(Context : string)
	KeybindService:Disable(Context)
	Utilities.DisconnectConnections(KeybindHandler._connections)
	table.clear(KeybindHandler._assets)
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



