local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	["Survivors"] = {
		"Cream";
		"MetalSonic";
		"Shadow";
	};
	["Executioners"] = {
		"CrimsonX";
	};
} :: {
		["Executioners" | "Survivors"] : {Types.CharacterName}
	}