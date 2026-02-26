local CooldownService = require(game.ReplicatedStorage.Shared.Services.CooldownService)
local TailsData = {
	["DisplayName"] = "Tails";
	["Description"] = "Exe victim LOL";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

TailsData.Stats = {
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1.2;
	};
}

TailsData.Cooldowns = {
	["Tails Fly"] = CooldownService.Construct(nil, 2, true)
}


TailsData.Stats = {
		["Speed"] = 7;
		["SprintSpeed"] = 34;
		["JumpPower"] = 60;
		["AnimTransition"] = {
			["Fade"] = 0.2;
			["Speed"] = 1;
		};
	}

TailsData.Skills = {
	[1] = { 
		["Cooldown"] = 35;
		["Id"]	 = "Tails Fly";
		["Name"] = "Fly";
		["Keybind"]		= Enum.KeyCode.E
	};
	
}

return TailsData