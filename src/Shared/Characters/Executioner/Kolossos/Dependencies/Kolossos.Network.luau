--!strict
local Services		  = require(game.ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet
local KolossosPackets = 
	Bytenet.defineNamespace("Kolossos Moveset Packets",
		function()
			return {
				packets = {
				["Charge"] = Bytenet.definePacket(
					{value = Bytenet.string :: "Charge Begin" | "Charge End"}
				);}
				
			}
		end)



return KolossosPackets
