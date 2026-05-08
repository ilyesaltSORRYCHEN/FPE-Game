--!strict
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local ServerScriptService  = game:GetService('ServerScriptService')

local CrimsonXFolder	 = ReplicatedStorage.Shared.Characters.Executioner.CrimsonX
local ServerTypes		 = require(ServerScriptService.Server.Types)

local CrimsonXServerData : ServerTypes.DefaultCharacterData = {
	MaxHealth = 3e25;
	BaseSpeed = 47;
	BaseJump  = 80;
	Type  	  = "Executioner";
	Skins 	  = {
		Default = {
			Model = CrimsonXFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds= CrimsonXFolder.Sounds;
			PetModel = nil
		}
		
	}
} :: ServerTypes.DefaultCharacterData


return CrimsonXServerData
