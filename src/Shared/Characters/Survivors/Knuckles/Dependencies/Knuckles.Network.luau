--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local ShadowPackets = pcall(function()
	return Bytenet.defineNamespace("Knuckles Moveset Packets",
		function()
			return {
				packets = {
					["Punch"] = Bytenet.definePacket({
						value = Bytenet.struct({
							Duration = Bytenet.optional(Bytenet.float64);
						});
					});
				};
			}
		end)
	end)



return ShadowPackets