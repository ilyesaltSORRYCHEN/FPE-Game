--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local CreamFolder	 = ReplicatedStorage.Shared.Characters.Survivor.Cream
local ServerTypes		 = require(ServerScriptService.Server.Types)

local CreamServerData : ServerTypes.DefaultCharacterData = {
	MaxHealth = 100;
	BaseSpeed = 32;
	BaseJump  = 80;
	Type  	  = "Survivor";
	Skins 	  = {
		Default = {
			Model 		= CreamFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds		= CreamFolder.Sounds;
			PetModel 	= CreamFolder.VFX.Cheese
		}
		
	}
} :: ServerTypes.DefaultCharacterData


return CreamServerData
