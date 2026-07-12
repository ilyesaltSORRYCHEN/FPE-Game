--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local CrimsonXPackets = pcall(function()
	return Bytenet.defineNamespace("CrimsonX Moveset Packets",
		function()
			return {
				packets = {
					["Laugh"] = Bytenet.definePacket(
						{value = Bytenet.string :: "Laugh Start" | "Laugh End"}
					);
				};
			}
		end)
	end)



return CrimsonXPackets