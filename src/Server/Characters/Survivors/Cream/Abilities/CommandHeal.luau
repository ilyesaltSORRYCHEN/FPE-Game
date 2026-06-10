--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamDependencies = CreamFolder.Dependencies

local Network = require(CreamDependencies["Cream.Network"])

Network.packets.command_heal.listen(function(Data, Player)
	
end)

return 0