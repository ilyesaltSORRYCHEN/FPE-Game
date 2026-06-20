local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

export type PlayerDataInterface<T = number> = {
	Rings : T;
	Level : T;
	Characters : {
		Survivors : CharacterData;
		Executioners : CharacterData;
	};
	Settings : {
		
	};
};

type CharacterData = {SurvivorCosmetics | ExecutionerCosmetics}

type SurvivorCosmetics = {
	Top : string;
	Body : string;
	Bottom : string;
	Accessories : string;
	Color : string;
	Emotes : string;
	Outfits : string;
}	

type ExecutionerCosmetics = {
	Skin : string;
	Alt : string;
	Emotes : string;
}

return 0;