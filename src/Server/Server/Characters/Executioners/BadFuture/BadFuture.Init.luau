--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local Shared = ReplicatedStorage.Shared

local ServerTypes = require(ServerScriptService.Server.Types)

local BadFutureFolder = Shared.Characters.Executioners.BadFuture
local Network = require(BadFutureFolder.Dependencies["BadFuture.Network"])

local BadFuture = {}

BadFuture.Data = {
	MaxHealth = 3e25;

	WalkSpeed = 8;
	RunSpeed = 28;
	JumpPower  = 80;

	Type  	  = "Executioner";

	Skins = {
		Default = {
			Model = BadFutureFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds = BadFutureFolder.Sounds;
		}
	};
} :: ServerTypes.CharacterData

return BadFuture
