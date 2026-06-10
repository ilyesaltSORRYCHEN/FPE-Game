--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local MetalSonicPackets = pcall(function()
	return Bytenet.defineNamespace("MetalSonic Moveset Packets",
		function()
			return {
				packets = {
					["Charge"] = Bytenet.definePacket(
						{value = Bytenet.string :: "Charge Start" | "Charge End" | "Charged"}
					);
				};
			}
		end)
	end)



return MetalSonicPackets