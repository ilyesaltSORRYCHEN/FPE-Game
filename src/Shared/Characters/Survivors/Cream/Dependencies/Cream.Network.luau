--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityPacketsHandler = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local success, CreamPackets = pcall(function()
	return Bytenet.defineNamespace(
		"Cream Moveset Packets",
		function()
			return {
				packets = {
					["cheese_init"] = Bytenet.definePacket({
						value = Bytenet.nothing;
					});
					["AbilityPacket_Command"] = AbilityPacketsHandler.CreateAbilityPacket(Bytenet.struct({
						TargetInstance = Bytenet.inst :: BasePart;
						NewCheesePosition = Bytenet.optional(Bytenet.vec3);
						Heal = Bytenet.bool;
					})),
					["Command"] = Bytenet.definePacket({
						value = Bytenet.struct({
							TargetInstance = Bytenet.inst :: BasePart;
							NewCheesePosition = Bytenet.optional(Bytenet.vec3);
							Heal = Bytenet.bool;
						})
					});
					["ServerHeal"] = Bytenet.definePacket({
						value = Bytenet.struct({
							HealAmount = Bytenet.int16;
						})
					});
					["HealingPrayer"] = Bytenet.definePacket({
						value = Bytenet.struct({
							TargetCharacter = Bytenet.inst;
							IsHealingPrayerActive = Bytenet.bool;
						})
					});
					["EndHealingPrayer"] = Bytenet.definePacket({
						value = Bytenet.nothing;
					});
					["StartHealingPrayer"] = Bytenet.definePacket({
						value = Bytenet.nothing;
					});
					["ConfirmTargetHealingPrayer"] = Bytenet.definePacket({
						value = Bytenet.struct({
							TargetCharacter = Bytenet.inst;
						})
					});
				};
			}
		end
	)
end)

if not success then
	warn(CreamPackets)
end

return CreamPackets