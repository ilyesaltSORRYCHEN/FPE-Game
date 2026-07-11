--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityPacketsUtility = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Services = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet = Services.Bytenet

local s, CrimsonXPackets = pcall(function()
	return Bytenet.defineNamespace("CrimsonX Moveset Packets",
		function()
			return {
				packets = {
					["AbilityPacket_MainAttack"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.nothing); -- "AbilityPacket_" is an important prefix that means this is the packet name that will be fired immediately when a move is pressed
					
					["AbilityPacket_Laugh"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.nothing);
					
					["AbilityPacket_PlaceBeacon"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.cframe);
					
					["AbilityPacket_Teleport"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.uint32);

					["AbilityPacket_Seek"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.string);

					["AbilityPacket_FriskyPlay"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.nothing),

					["PlaceBeacon"] = Bytenet.definePacket({
						value = Bytenet.struct({
							CFrame = Bytenet.cframe;
							BeaconType = Bytenet.string;
							Delay = Bytenet.int16;
						})
					});
					
					["Teleport"] = Bytenet.definePacket({
						value = Bytenet.inst :: Model;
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
if not s then
	warn(`An error has occured with setting up the network of CrimsonX`)
	print(CrimsonXPackets)
end
return CrimsonXPackets