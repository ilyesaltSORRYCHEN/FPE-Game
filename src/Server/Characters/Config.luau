--!strict
local Types = require(game.ReplicatedStorage.Shared.Types)


return {
	---TODO: Object with binded methods in a configuration file,
	---non-idiomatic/not ideal.
	BLACKLISTED_CHARACTERS = {
		
		IsBlacklisted = function(self : any, characterName : Types.CharacterName) : (boolean)
			return (self[characterName])
		end,
		
	};
	STAFF = {
	["SuperSonicJoshua"] = "Owner";
	["Supr_Str"] 	   = "Head Developer";
	["PsychWardElite"] = "Head Developer";
	["Iuvantes"] 	   = "Head Developer";
	["IruazHack"]	   = "Head Developer";
	["Awsum"]		   = "Coder";
	
	};
	
	
	
	
}
