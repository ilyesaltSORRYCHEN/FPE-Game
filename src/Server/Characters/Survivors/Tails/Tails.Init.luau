--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local TailsFolder	 = ReplicatedStorage.Shared.Characters.Survivors.Tails
local ServerTypes		 = require(ServerScriptService.Server.Types)

local Tails = {}

Tails.Data = {
	Type  	  = "Survivor";

	Skins 	  = {
		Default = {
			Model 		= TailsFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds		= TailsFolder.Sounds;
		}

	}
} :: ServerTypes.DefaultCharacterData

return Tails
