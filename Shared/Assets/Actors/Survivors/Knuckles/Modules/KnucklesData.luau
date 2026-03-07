type KnucklesAbilities  = "Punch" | "Counter"
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared
local CharacterServices  = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)


local CooldownService   = require(Shared.Services.CooldownService)
local SharedTypes		= require(Shared.SharedTypes)
local SharedStates		= CharacterServices.StateObjectHelpers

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
	[2] = {
		["Cooldown"] = 25;
		["Id"] = "Counter";
		["Name"] = "Counter";
		["Keybind"] = Enum.KeyCode.R;
		["AbilityIcon"] = "rbxassetid://";

	}
}




KnucklesData.Cooldowns = {
	["Punch"] = CooldownService.Construct(nil, 3, true);
	["Counter"] = CooldownService.Construct(nil, 3, true);
}

KnucklesData.StateObjects = {
	["Punch"] = {
		AbilityDuration  = 0;
		WalkSpeed = 7;
		PreserveAnimations = SharedStates.UsingAbilityPreserveAnims
	},
	["Counter"] = {
		AbilityDuration    = 0;
		PreserveAnimations = SharedStates.UsingAbilityPreserveAnims;
		WalkSpeed		   = 7;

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