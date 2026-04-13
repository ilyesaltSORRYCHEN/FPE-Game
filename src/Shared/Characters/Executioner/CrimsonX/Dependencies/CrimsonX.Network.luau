--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services		  = require(ReplicatedStorage.Shared.SharedServices)
local Bytenet		  = Services.byt

local CrimsonXPackets = 
	Bytenet.defineNamespace("CrimsonX Moveset Packets",
		function()
			return {
				packets = {
					["Laugh"] = Bytenet.definePacket(
						{
							value = Bytenet.string :: "Laugh Begin" | "Laugh End"
						});
				}

			}
		end)


return CrimsonXPackets