type KnucklesAbilities  = "Punch"
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared

local CooldownService   = require(Shared.Services.CooldownService)
local SharedTypes		= require(Shared.SharedTypes)

local KnucklesData = {
	["DisplayName"] = "Knuckles";
	["Description"] = "Sonic but red.";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

KnucklesData.Skills = {
	[1] = {
		["Cooldown"] = 15;
		["Id"]	 = "Punch";
		["Name"] = "Punch";
		["Keybind"]		= Enum.KeyCode.F;
		["AbilityIcon"] = "rbxassetid://";
	};
}

KnucklesData.Cooldowns = {
	["Punch"] = CooldownService.Construct(nil, 3, true);
}

KnucklesData.StateObjects = {
	["Punch"] = {
		Duration  = 0;
		WalkSpeed = 7;
		PreserveAnimations = true
	}
	
} :: {[KnucklesAbilities] : SharedTypes.UsingAbilityState}

KnucklesData.Stats = {
	["Speed"] = 8;
	["SprintSpeed"] = 40;
	["JumpPower"] = 60;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1;
	};
	["GlideTime"] = 5;
	["GlideSpeed"] = 40;
	["GlideDescent"] = -5;
	["PinDescent"] = -2;
	["MaxNbPin"] = 3;
	["PunchSpeed"] = 50;
	["PunchDuration"] = 1.5
}

return KnucklesData