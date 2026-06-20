--!strict

local SettingsHandler = {}

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService		= game:GetService('TweenService')

local Shared = ReplicatedStorage.Shared
local Packages = Shared.Packages

local Network = require(Shared.BaseNetwork)

local Signal	   = require(Packages.Signal)
const Constants    = require(Shared.Constants)
const PLR_SETTINGS = Constants["Player Settings"]
const CHAR_SETTINGS = Constants["Character Settings"]

local Camera	   = workspace.CurrentCamera :: Camera

local OnSettingChanged = Signal.new() :: Signal.Signal<SettingName, any>

SettingsHandler._settings = {
	Field_Of_View = {
		Value   = PLR_SETTINGS.DEFAULT_FOV;
		Changed = function(self : {Value : number, _lasttween : Tween})
			if self._lasttween then
				self._lasttween:Cancel()
				return;
			end;

			self._lasttween = TweenService:Create(Camera, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {FieldOfView = self.Value})
			self._lasttween:Play()
		end;
		_lasttween = ...;
	} :: SettingType;
	Keybinds = {
		Keyboard = {
			Abilities = {
				Enum.KeyCode.MouseLeftButton; -- MainAbility (M1)
				Enum.KeyCode.E; -- Ability 1
				Enum.KeyCode.Q; -- Ability 2
				Enum.KeyCode.F; -- Ability 3
				Enum.KeyCode.R; -- Ability 4
				Enum.KeyCode.MouseRightButton; -- Ability 5 / Alt (M2)
			};
			Emotes = Enum.KeyCode.G;
			Sprinting = Enum.KeyCode.LeftShift;
		};
		Gamepad = {
			Abilities = {
				Enum.KeyCode.ButtonR2; -- MainAbility (M1)
				Enum.KeyCode.ButtonL1; -- Ability 1
				Enum.KeyCode.ButtonR1; -- Ability 2
				Enum.KeyCode.ButtonX; -- Ability 3
				Enum.KeyCode.ButtonY; -- Ability 4
				Enum.KeyCode.ButtonL2; -- Ability 5 / Alt (M2)
			};
			Emotes = Enum.KeyCode.DPadUp;
			Sprinting = Enum.KeyCode.ButtonL2;
		};
	};
	Mouse_Icon = {
		Value = "rbxassetid://90965485528887";
		Changed = function(self, NewCursor : string)
			self.Value = NewCursor
		end;
	} :: SettingType;
	Accessiblity = {
		Flashing_Lights = {
			Value = true;
			Changed = function(self)
				self.Value = not self.Value
			end;
		};
		Static = {
			Value = true;
			Changed = function(self)
				self.Value = not self.Value
			end;
		};
		Subtitles = { -- For Character Voicelines
			Value = true;
			Changed = function(self)
				self.Value = not self.Value
			end;
		};
		Custom_HitSound = {
			Value = "rbxassetid://0";
			Changed = function(self, NewSoundID : string)
				if NewSoundID ~= "" then
					self.Value = NewSoundID
				else
					self.Value = "rbxassetid://0"
				end
			end;
		}
	} :: {SettingType};
	Video = {
		Low_Quality = {
			Value = false;
			Changed = function(self : BoolValue)
				self.Value = not self.Value
			end;
		};
	} :: {SettingType};
	Audio = {
		Music = {
			Value = 100;
			Changed = function(self : NumberValue, NewValue : number)
				self.Value = NewValue
			end;
		};
		SFX = {
			Value = 100;
			Changed = function(self : NumberValue, NewValue : number)
				self.Value = NewValue
			end;
		};
		Voices = {
			Value = 100;
			Changed = function(self : NumberValue, NewValue : number)
				self.Value = NewValue
			end;
		};
	} :: {SettingType};
};

SettingsHandler.OnSettingChanged = OnSettingChanged
--SettingsHandler._settings["Field Of View"]:Changed()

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
function SettingsHandler:Get(settingName : SettingName, secondaryValue : KeybindName?) : (any)
	local FinalValue = SettingsHandler._settings[settingName]

	if secondaryValue then
		FinalValue = FinalValue[secondaryValue]
	end

	return FinalValue :: (any);
end;


OnSettingChanged:Connect(function(settingName : SettingName, newValue : any)
	SettingsHandler._settings[settingName]:Changed(newValue)
	Network.Settings.packets.Changed.send({
		Name = settingName;
		NewValue = newValue;
	})
end)

export type SettingName = keyof<typeof(SettingsHandler._settings)>


type SettingType = {
	Value : ValueTypes;
	Changed : (self : {Value : ValueTypes, OldValue : ValueTypes}, NewValue : ValueTypes?) -> ();
}


type KeybindName = keyof<typeof(SettingsHandler._settings.Keybinds)>
type ValueTypes = string | number | boolean

return SettingsHandler
