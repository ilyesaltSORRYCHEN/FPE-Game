--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local KolossosPackets = pcall(function()
	return Bytenet.defineNamespace("Kolossos Moveset Packets",
		function()
			return {
				packets = {
					["Charge"] = Bytenet.definePacket({
						value = Bytenet.string :: "Charge Begin" | "Charge End"
					});
				};
			}
		end)
	end)



return KolossosPackets