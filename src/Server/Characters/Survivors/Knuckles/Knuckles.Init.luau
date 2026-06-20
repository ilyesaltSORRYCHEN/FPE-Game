--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local ShadowFolder	 = ReplicatedStorage.Shared.Characters.Survivors.Knuckles
local ServerTypes		 = require(ServerScriptService.Server.Types)

local Knuckles = {}

Knuckles.Data = {
	Type  	  = "Survivor";

	Skins 	  = {
		Default = {
			Model 		= ShadowFolder.Models:FindFirstChildWhichIsA("Model");
		}

	}
} :: ServerTypes.DefaultCharacterData

return Knuckles
