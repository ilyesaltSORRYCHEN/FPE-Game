--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local Shared = ReplicatedStorage.Shared

local MetalSonicFolder	 = Shared.Characters.Survivors.MetalSonic
local jecs 		  = require(Shared.Packages.Jecs.jecs)
local ServerTypes = require(ServerScriptService.Server.Types)

local MetalSonic = {}

MetalSonic.Data = {
	Type  	  = "Survivor";

	Skins 	  = {
		Default = {
			Model 		= MetalSonicFolder.Models:FindFirstChildWhichIsA("Model");
		}

	}
} :: ServerTypes.DefaultCharacterData

function MetalSonic.GetAbilityModules(): {ModuleScript}
	return script.Parent.Abilities:GetChildren() :: {ModuleScript}
end


function MetalSonic.Init(characterWorld : jecs.World)
	local metalEnttiy = characterWorld:entity()
	
	return metalEnttiy
end

return MetalSonic
