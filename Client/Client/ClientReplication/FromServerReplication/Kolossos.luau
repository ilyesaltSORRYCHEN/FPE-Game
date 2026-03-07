local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ReplicationServices = require(script.Parent.Parent.ReplicationServices)
local SharedTypes		  = require(game.ReplicatedStorage.Shared.SharedTypes)
local Utilities			  = ReplicationServices.Utilities

local KolossosReplication = {}

--i need ur help to move all the functions



--[[
	Kolossos block
]]
KolossosReplication["Kolossos Block"] = function(Kolossos	   : SharedTypes.LivingEntity)
	
	Utilities:Flash(Kolossos, SharedFlashInfoObjects["Block Flash"])
end



return KolossosReplication
