local CooldownService = require(game.ReplicatedStorage.Shared.Services.CooldownService)
local SonicData = {
	["DisplayName"] = "Sonic";
	["Description"] = "Go go, sonic!";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

SonicData.Stats = {
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1.2;
	};
}
SonicData.Cooldowns = {
	["Sonic Spindash"] = CooldownService.Construct(nil, 2, true),
	["Peelout"] = CooldownService.Construct(nil, 2, true)
}

SonicData.Stats = {
		["Walk Animation Scale"] = 2;
		["Speed"] = 7;
		["SprintSpeed"] = 42;
		["JumpPower"] = 60;
		["AnimTransition"] = {
			["Fade"] = 0.2;
			["Speed"] = 1;
		};
	}

SonicData.Skills = {
	[1] = { 
		["Cooldown"] = 15;
		["Id"]	 = "Sonic Spindash";
		["Name"] = "Spindash";
		["Keybind"]		= Enum.KeyCode.R
	};
	[2] = { 
		["Cooldown"] = 15;
		["Id"]	 = "Peelout";
		["Name"] = "Peel the fuck out.";
		["Keybind"]		= Enum.KeyCode.G
	};
}

return SonicData