--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local Shared = ReplicatedStorage.Shared

local MetalSonicFolder	 = Shared.Characters.Survivors.MetalSonic
local jecs = require(Shared.Packages.Jecs.jecs)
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

function MetalSonic.Init(CharacterWorld: jecs.World)
	local MetalSonicXEntity = CharacterWorld:entity()
	
	
	
	return MetalSonicXEntity
end

return MetalSonic
