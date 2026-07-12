--!strict

local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local Server = ServerScriptService.Server
local Shared = ReplicatedStorage.Shared

local ServerComponents = require(Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local jecs = require(Shared.Packages.Jecs.jecs)
local ServerTypes		 = require(Server.Types)

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamModels = CreamFolder.Models

local Cream = {}

Cream.Data = {
	Type  	  = "Survivor";
	Skins 	  = {
		Default = {
			Model 		= CreamFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds		= CreamFolder.Sounds;
			PetModel 	= CreamFolder.Models.Cheese.Default;
		}
	};
	CheesePosition = nil;
} :: ServerTypes.DefaultCharacterData

local cheesyCheese = CreamModels.Cheese:FindFirstChildOfClass("Model") :: Model

function Cream.GetAbilityModules(): {ModuleScript}
	return script.Parent.Abilities:GetChildren() :: {ModuleScript}
end

function Cream.InitActor(CharacterWorld: jecs.World): jecs.Entity<any>
	local entity = CharacterWorld:entity()

	CharacterWorld:set(entity, ServerComponents.Pet, {
		PetModel = cheesyCheese,
		PetState = "Idle" :: "Idle",
		IdleCFrameOffset = CFrame.new(-2, 2, 2),
		Speed = 100,
		BobbingSpeed = .04,
		BobbingRange = .5
	})

	return entity
end

return Cream
