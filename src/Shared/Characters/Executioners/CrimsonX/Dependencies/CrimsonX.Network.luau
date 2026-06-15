--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityPacketsUtility = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Services = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet = Services.Bytenet

local _, CrimsonXPackets = pcall(function()
	return Bytenet.defineNamespace(
		"CrimsonX Moveset Packets",
		function()
			return {
				packets = {
					["AbilityPacket_MainAttack"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.nothing); -- "AbilityPacket_" is an important prefix that means this is the packet name that will be fired immediately when a move is pressed
					
					["Laugh"] = Bytenet.definePacket({
						value = Bytenet.struct({
							state = Bytenet.string;
						})
					});
					
					["PlaceBeacon"] = Bytenet.definePacket({
						value = Bytenet.struct({
							CFrame = Bytenet.cframe;
							BeaconType = Bytenet.string;
							Delay = Bytenet.int16;
						})
					});
					
					["Teleport"] = Bytenet.definePacket({
						value = Bytenet.struct({
							Beacon = Bytenet.inst :: Model;
							Delay = Bytenet.int16;
						})
					});
					
					["Seek"] = Bytenet.definePacket({
						value = Bytenet.float64;
					});
					
					["Frisky_Play"] = Bytenet.definePacket({
						value = Bytenet.nothing;
					})
				},
			}
		end)
end)

return CrimsonXPackets