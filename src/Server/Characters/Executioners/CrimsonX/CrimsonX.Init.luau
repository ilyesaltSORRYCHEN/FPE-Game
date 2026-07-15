--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local Shared = ReplicatedStorage.Shared
local CrimsonX_Config = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Config"])
local CrimsonX_Fx_ModuleScript = ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Fx"]
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local CrimsonX_Types = require(script.Parent["CrimsonX.Types"])
local jecs = require(Shared.Packages.Jecs.jecs)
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

function CrimsonX.GetFxModule(): ModuleScript
	return CrimsonX_Fx_ModuleScript
end

function CrimsonX.InitActor(charWorld: jecs.World): CrimsonX_Types.CrimsonXEcsEntity
	local crimsonEntity = charWorld:entity()
	
	charWorld:set(crimsonEntity, ServerComponents.LaughMeter, {
		CurrentAmount = 0
	})

	charWorld:set(crimsonEntity, ServerComponents.Beacons, {} :: {ServerComponents.Beacon})

	return crimsonEntity
end

return CrimsonX