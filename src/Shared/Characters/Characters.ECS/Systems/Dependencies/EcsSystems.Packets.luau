--!strict
--[[
    Module for holding packet-data related to ecs ability systems.
    For example, the packet for flashes.

    author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared
local Bytenet           = require(Shared.Packages["ByteNet-Max"].Bytenet)

return {
	Effects = Bytenet.defineNamespace("Ability Effects", function()  
		return {
			packets = {
			["Flash"] = Bytenet.definePacket({
				value = Bytenet.string 
			})
		}
		};
	end)
};