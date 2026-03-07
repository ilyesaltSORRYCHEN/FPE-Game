local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared


local CharacterServices  = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)

local SharedStates		= CharacterServices.StateObjectHelpers
local CooldownService   = require(Shared.Services.CooldownService)
local SharedTypes		= require(Shared.SharedTypes)

local EggmanData = {
	["DisplayName"] = "Eggman";
	["Description"] = "Fatty";
	["Icon"] = "rbxassetid://"
};


EggmanData.Skills = {
	[1] = {
		["Cooldown"] = 20;
		["Id"]	 = "Energy Shield";
		["Name"] = "Shield";
		["Keybind"]		= Enum.KeyCode.E;
		["AbilityIcon"] = "rbxassetid://";
	};
	[2] = {
		["Cooldown"] = 20;
		["Id"]	 = "Jetpack Boost";
		["Name"] = "Boost";
		["Keybind"]		= Enum.KeyCode.G;
		["AbilityIcon"] = "rbxassetid://";
	}
};

EggmanData.Flashes = {
	["Jetpack Boost"] =  {
			["Tween"] = {
				["FadeTime"] = 0.6,
				["Delay"] 	 = 0

			},
			["Color"] = {
				["Fill"] = Color3.new(1, 0.54902, 0),
				["Outline"] = Color3.new(0.615686, 0, 0)
			},
			["Transparency"] = {
				["Fill"] = 0,
				["Outline"] = 0
			}

	};
	["Energy Shield"] =  {
		["Tween"] = {
			["FadeTime"] = 0.2,
			["Delay"] 	 = 0

		},
		["Color"] = {
			["Fill"] = Color3.new(1, 1, 1),
			["Outline"] = Color3.new(0.552941, 0.552941, 0.552941)
		},
		["Transparency"] = {
			["Fill"] = 0,
			["Outline"] = 0
		}

	}
	
}


EggmanData.StateObjects = {
	["Jetpack Boost"] = {
		AbilityDuration  = 0;
		WalkSpeed = 7;
		PreserveAnimations = SharedStates.UsingAbilityPreserveAnims
	}
} 



EggmanData.Cooldowns = {
	["Energy Shield"] = CooldownService.Construct(nil, 3, true);
	["Jetpack Boost"] = CooldownService.Construct(nil, 3, true);
};



EggmanData.AbilityStates = {
	["Energy Shield"] = {
		AbilityDuration    = 5;
		PreserveAnimations = true;
		WalkSpeed = 16
	};
	["Jetpack Boost"] = {
		AbilityDuration    = 3;
		PreserveAnimations = true;
		WalkSpeed = 40 * 1.7
	};
	
}	:: {[EggmanAbilities] : SharedTypes.UsingAbilityState}



EggmanData.Stats = {
	["Walk Animation Scale"] = 4;
	["Speed"] = 8;
	["SprintSpeed"] = 40;
	["JumpPower"] = 60;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1;
	};
	["Jetpack Boost Duration"] = 4
}

type EggmanAbilities = "Energy Shield" | "Jetpack Boost"

return EggmanData
