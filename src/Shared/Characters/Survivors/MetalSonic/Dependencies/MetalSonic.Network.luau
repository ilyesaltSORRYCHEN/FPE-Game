--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityPacketsUtility = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)

local _, MetalSonicPackets = pcall(function()
	return Bytenet.defineNamespace("MetalSonic Moveset Packets",
		function()
			return {
				packets = {
					["AbilityPacket_Charge"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.optional(Bytenet.struct{
						Cancel = Bytenet.bool;
					}));
					
					["Charge Hit"] = Bytenet.definePacket({
						value = Bytenet.string;
					});
					["Charge Start"] = Bytenet.definePacket({
						value = Bytenet.nothing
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

export type ChargePacketData = {
	Cancel : boolean
}?


return MetalSonicPackets