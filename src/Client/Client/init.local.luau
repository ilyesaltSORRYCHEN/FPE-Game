local ReplicatedStorage = game:GetService('ReplicatedStorage')

local ModuleLoader		= require(ReplicatedStorage.Shared.ModuleLoader)
local PlayerSystems		= ReplicatedStorage.Shared.ClientSystems.Player

task.spawn(ModuleLoader.Load, PlayerSystems)
task.spawn(ModuleLoader.Load, script)

--[[local CharacterManager = require(script.ClientCharacterManager.Main)

CharacterManager.new(game.Players.LocalPlayer, {Type = "Survivor",
	Name = "Sonic"
})]]