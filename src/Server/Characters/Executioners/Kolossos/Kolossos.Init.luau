--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local KolossosFolder = ReplicatedStorage.Shared.Characters.Executioners.Kolossos
local Kolossos_Network = require(ReplicatedStorage.Shared.Characters.Executioners.Kolossos.Dependencies["Kolossos.Network"])
local ServerTypes = require(game.ServerScriptService.Server.Types)
local KolossosModels = KolossosFolder:FindFirstChild("Models") :: Folder

local Kolossos = {}

Kolossos.Data = {
	MaxHealth = 3e25;

	WalkSpeed = 8;
	RunSpeed = 28;
	JumpPower  = 80;

	Type = "Executioner",

	Skins = {
		Default = {
			Model = KolossosFolder.Models:FindFirstChildWhichIsA("Model");
			Sounds = KolossosFolder.Sounds;
		},
	},
} :: ServerTypes.CharacterData<Skins>

type Skins = "Forest" | "Default"

return Kolossos