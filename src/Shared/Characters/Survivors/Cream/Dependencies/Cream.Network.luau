--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
					["Command"] = Bytenet.definePacket({
						value = Bytenet.struct({
							TargetInstance = Bytenet.inst;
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
							LightBeamSwitch = Bytenet.bool;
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