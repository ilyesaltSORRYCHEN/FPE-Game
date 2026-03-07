local CooldownService = require(game.ReplicatedStorage.Shared.Services.CooldownService)
local ShadowData = {
	["DisplayName"] = "Shadow";
	["Description"] = "Edgelord";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

ShadowData.Stats = {
	["Speed"] = 7;
	["SprintSpeed"] = 40;
	["JumpPower"] = 60;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1.2;
	};
}


ShadowData.Cooldowns = {
	["Reload"] = CooldownService.Construct(nil, 3, true),
	["Chaos Control"] = CooldownService.Construct(nil, 3, true),
	["Dash"] = CooldownService.Construct(nil, 3, true),
	["Aim"] = CooldownService.Construct(nil, 2, true)
}

ShadowData.Skills = {
	{ 
		["Cooldown"] = 4;
		["Id"]	 = "Reload";
		["Name"] = "Reload";
		["Keybind"]		= Enum.KeyCode.R
	};
	{ 
		["Cooldown"] = 2;
		["Id"]	 = "Aim";
		["Name"] = "Aim";
		["Keybind"]		= Enum.KeyCode.T
	};
}

ShadowData.SecondSkillSet = {
	{
		["Cooldown"] = 4;
		["Id"]	 = "Dash";
		["Name"] = "Dash";
		["Keybind"]		= Enum.KeyCode.E
	};
	{ 
		["Cooldown"] = 15;
		["Id"]	 = "Chaos Control";
		["Name"] = "Chaos Control";
		["Keybind"]		= Enum.KeyCode.F
	};
	
}


return ShadowData