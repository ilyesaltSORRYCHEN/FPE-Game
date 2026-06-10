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
					
					["command_heal"] = Bytenet.definePacket({
						value = Bytenet.string;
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