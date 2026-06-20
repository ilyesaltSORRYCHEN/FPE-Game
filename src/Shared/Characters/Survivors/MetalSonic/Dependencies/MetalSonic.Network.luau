--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local _, MetalSonicPackets = pcall(function()
	return Bytenet.defineNamespace("MetalSonic Moveset Packets",
		function()
			return {
				packets = {
					["Charge"] = Bytenet.definePacket({
						value = Bytenet.struct({
							Duration = Bytenet.float64;
							Delay = Bytenet.float64;
						});
					});
					["Repair"] = Bytenet.definePacket({
						value = Bytenet.int16;
					});
				};
			}
		end)
	end)



return MetalSonicPackets