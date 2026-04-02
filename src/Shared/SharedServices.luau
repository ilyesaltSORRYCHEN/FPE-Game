--!strict

--[[
	Services module for deduplication
	If you need to change a module's location, you only have to change
	the path here and not in all scripts its required in.
]]

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared
local Packages			= Shared.Packages


return {
	["Bytenet"] = require(Packages["ByteNet-Max"].Bytenet);
	["Jecs"]    = require(Packages.Jecs.jecs);
	
	
}
