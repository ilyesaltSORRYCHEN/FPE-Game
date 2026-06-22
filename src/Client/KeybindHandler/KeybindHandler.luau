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

			local conn = KeybindObject.Pressed:Connect(function()
				GivenInput.OnTriggered(GivenInput.Value)
			end)

			table.insert(KeybindHandler._connections, conn)
			
			-- table.insert(KeybindHandler._assets, KeybindObject)
		end
	end
	
	
	local MouseButtonBinds: {[string]: string} = {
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
		return ""
	end
	
	local function DeviceChanged()
		local KeyCode = (Device == "Gamepad" and KeybindObject.Gamepad or KeybindObject.Keyboard).KeyCode.Name
		FinalData.Keybind = IsMouseButtonKeybind(KeyCode)
	end
	
	DeviceChanged()
	KeybindService:Enable(GivenInput.Value)
	FinalData.DeviceChanged = CurrentDevice.Changed:Connect(DeviceChanged)
	
	return (FinalData :: any) :: AbilityButtonData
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



