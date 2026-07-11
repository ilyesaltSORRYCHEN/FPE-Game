--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityPacketsUtility = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local _, MetalSonicPackets = pcall(function()
	return Bytenet.defineNamespace("MetalSonic Moveset Packets",
		function()
			return {
				packets = {
					["AbilityPacket_Charge"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.nothing);
					
					["Charge"] = Bytenet.definePacket({
						value = Bytenet.struct({
							Duration = Bytenet.optional(Bytenet.float64);
							Delay = Bytenet.optional(Bytenet.float64);
							Cancel = Bytenet.optional(Bytenet.bool)
						});
					});
					["Orb"] = Bytenet.definePacket({
						value = Bytenet.struct({
							TargetPosition = Bytenet.vec3;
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