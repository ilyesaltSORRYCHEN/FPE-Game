local Character = {
	["DisplayName"] = "Metal Sonic";
	["Description"] = "Real sonic or something";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}


Character.Stats = {
	["Speed"] = 7;
	["SprintSpeed"] = 34;
	["JumpPower"] = 70;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1;
	};
}

Character.Skills = {
	[1] = { -- Links to the Ability in the Moveset so no need for Manual naming
		["Cooldown"] = 5;
		
	};
}

Character.Sounds = {
	["TerrorRadius"] = "rbxassetid://";
	["Chase"] = "rbxassetid://";
	["LastLife"] = "rbxassetid://";
}

return Character