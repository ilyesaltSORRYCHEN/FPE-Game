--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CrimsonFolder = ReplicatedStorage.Shared.Characters.Executioner.CrimsonX
local ServerTypes = require(game.ServerScriptService.Server.Types)

local CrimsonServerData: ServerTypes.DefaultCharacterData = {
	MaxHealth = 3e25,
	BaseSpeed = 47,
	BaseJump = 80,
	Type = "Executioner",
	Skins = {
		Default = {
			Model = CrimsonFolder.Models:FindFirstChildWhichIsA("Model"),
			Sounds = CrimsonFolder.Sounds,
		},
	},
} :: ServerTypes.DefaultCharacterData

return CrimsonServerData
