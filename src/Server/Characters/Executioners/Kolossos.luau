--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local KolossosFolder = ReplicatedStorage.Shared.Characters.Executioner.Kolossos
local ServerTypes = require(game.ServerScriptService.Server.Types)
local KolossosModels = KolossosFolder:FindFirstChild("Models") :: Folder

local KolossosServerData: ServerTypes.CharacterData<Skins> = {
	MaxHealth = 3e25,
	BaseSpeed = 47,
	BaseJump = 80,
	Type = "Executioner",
	Skins = {
		Default = {
			Model = KolossosFolder.Models:FindFirstChildWhichIsA("Model"),
			--Sounds= KolossosFolder.Sounds
			PetModel = nil,
		},
	},
} :: ServerTypes.CharacterData<Skins>

type Skins = "Forest" | "Default"

return KolossosServerData
