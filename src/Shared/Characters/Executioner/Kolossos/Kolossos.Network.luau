local Services		  = require(game.ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet
local KolossosPackets = 
	Bytenet.defineNamespace("Kolossos Moveset Packets",
		function()
			return {
				Bytenet.definePacket();
				
			}
		end;
	)
	


return KolossosPackets
