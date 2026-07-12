--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local ShadowFolder	 = ReplicatedStorage.Shared.Characters.Survivors.Shadow
local ServerTypes		 = require(ServerScriptService.Server.Types)

local Shadow = {}

Shadow.Data = {
	Type  	  = "Survivor";

	Skins 	  = {
		Default = {
			Model 		= ShadowFolder.Models:FindFirstChildWhichIsA("Model");
		}

	}
} :: ServerTypes.DefaultCharacterData

return Shadow
