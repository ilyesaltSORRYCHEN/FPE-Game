--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local ShadowPackets = pcall(function()
	return Bytenet.defineNamespace("Knuckles Moveset Packets",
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



return ShadowPackets