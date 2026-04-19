--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService		= game:GetService('TweenService')

local Packages			= ReplicatedStorage.Shared.Packages

local Signal	   = require(Packages.Signal)
const CONSTANTS    = require(ReplicatedStorage.Shared.Constants)
const PLR_SETTINGS = CONSTANTS["Player Settings"]
const CHAR_SETTINGS= CONSTANTS["Character Settings"]


local camera	   = workspace.CurrentCamera :: Camera

local SettingsHandler = {

	_settings = {
		["Field Of View"] 	 	 = {
			Value   = PLR_SETTINGS.DEFAULT_FOV;
			Changed = function(self : {Value : number, _lasttween : Tween})
				if self._lasttween then
					self._lasttween:Cancel()
					return;
				end;

				self._lasttween = TweenService:Create(camera, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {FieldOfView = self.Value})
				self._lasttween:Play()
			end,
			_lasttween = ...
		};
		["Keybinds"] = {
			Enum.KeyCode.E;
			Enum.KeyCode.Q;
			Enum.KeyCode.F;
			Enum.KeyCode.R
		};
		["Mouse Icon"] = {
			Value = "rbxassetid://90965485528887";
			Changed = function(self : {Value : string}, newCursor : string)
				self.Value = newCursor
			end,
		}
	};
};

local OnSettingChanged = Signal.new() :: Signal.Signal<SettingName, any>

SettingsHandler.OnSettingChanged = OnSettingChanged
SettingsHandler._settings["Field Of View"]:Changed()

--[[
	Set a given setting.
	@param value any This value must be the same datatype as the setting.
]]
function SettingsHandler:Set(settingName : SettingName, value : any)
	if SettingsHandler._settings[settingName] then 
		SettingsHandler._settings[settingName].Value = value
		OnSettingChanged:Fire(settingName, value)
	end;
end;


--[[
	Returns a given setting.
]]
function SettingsHandler:Get(settingName : SettingName) : (any)
	return SettingsHandler._settings[settingName] :: (any);
end;


OnSettingChanged:Connect(function(settingName : SettingName, newValue : any)
	SettingsHandler._settings[settingName]:Changed(newValue)
end)

type SettingName = keyof<typeof(SettingsHandler._settings)> 


return SettingsHandler
