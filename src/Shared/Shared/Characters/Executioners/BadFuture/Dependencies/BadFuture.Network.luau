--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.Bytenet

local success, BadFuturePackets = pcall(function()
	return Bytenet.defineNamespace("BadFuture Moveset Packets",
		function()
			return {
				packets = {
					Phase = Bytenet.definePacket({
						value = Bytenet.float64;
					});
				};
			}
		end)
end)


if not success then
	warn(BadFuturePackets)
end

return BadFuturePackets