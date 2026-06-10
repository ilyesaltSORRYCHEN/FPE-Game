--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local Shared = ReplicatedStorage.Shared
local CrimsonX_Types = require(script.Parent["CrimsonX.Types"])
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local ServerTypes = require(ServerScriptService.Server.Types)

local CrimsonXFolder = Shared.Characters.Executioners.CrimsonX

local CrimsonX = {}

local CrimsonXData = {
	Type  	  = "Executioner";
	
	Skins = {
		Default = {
			Model  = CrimsonXFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds = CrimsonXFolder.Sounds;
		}
	};
}

function CrimsonX.GetData(): ServerTypes.DefaultCharacterData
	return CrimsonXData :: ServerTypes.DefaultCharacterData
end

function CrimsonX.GetAbilityModules(): {ModuleScript}
	return script.Parent.Abilities:GetChildren() :: {ModuleScript}
end



function CrimsonX.init(CharacterWorld: jecs.World): CrimsonX_Types.CrimsonXEcsEntity
	local CrimsonXEntity = CharacterWorld:entity()
	
	return CrimsonXEntity
end

return CrimsonX