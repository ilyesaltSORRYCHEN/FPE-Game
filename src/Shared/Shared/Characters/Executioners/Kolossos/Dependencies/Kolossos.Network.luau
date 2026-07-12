--!strict
--!optimize 2
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared			= ReplicatedStorage.Shared

local Services		  		= require(Shared.SharedServices)
local AbilityPacketsUtility = require(Shared.Characters.Network.AbilityPacketsHandler)
local Bytenet		  = Services.Bytenet

type ChargeStates = "Charge Begin" | "Charge End"
type GrabStates   = "Grab Begin" | "Grab End"

return Bytenet.defineNamespace("Kolossos Moveset Packets",
	function()
		return {
			packets = {
				["AbilityPacket_Charge"] = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.string :: ChargeStates),
				["AbilityPacket_Grab"]	 = AbilityPacketsUtility.CreateAbilityPacket(Bytenet.string :: GrabStates)
			};
		}
	end)



