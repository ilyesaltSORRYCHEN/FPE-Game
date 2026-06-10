--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local MetalSonicFolder	 = ReplicatedStorage.Shared.Characters.Survivors.MetalSonic
local ServerTypes		 = require(ServerScriptService.Server.Types)

local MetalSonic = {}

MetalSonic.Data = {
	Type  	  = "Survivor";

	Skins 	  = {
		Default = {
			Model 		= MetalSonicFolder.Models:FindFirstChildWhichIsA("Model");
		}

	}
} :: ServerTypes.DefaultCharacterData

return MetalSonic
