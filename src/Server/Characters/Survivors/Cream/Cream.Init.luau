--!strict

local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local ServerTypes		 = require(ServerScriptService.Server.Types)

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
		
	}
} :: ServerTypes.DefaultCharacterData

local cheesyCheese = CreamModels.Cheese:FindFirstChildOfClass("Model") :: Model

function Cream.init(CharacterWorld: jecs.World): jecs.Entity<any>
	local entity = CharacterWorld:entity()

	CharacterWorld:set(entity, ServerComponents.Pet, {
		PetModel = cheesyCheese,
		CFrameOffset = CFrame.new(-2, 2, 2),
		Speed = 100,
		BobbingSpeed = .04,
		BobbingRange = .5
	})

	return entity
end

return Cream
