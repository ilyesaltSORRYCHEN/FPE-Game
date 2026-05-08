--!strict


--[[
    The data used for Cream[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Cream.Config"])


const WORLD             = jecs.world()
const Cream_ENTITY   = WORLD:entity()
const ABILITIES 		= {"Laugh", "Beacon", "Seek", "Frisky"} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local CreamData = {
};



--[[
    Sets all component data
]]
function CreamData.construct(root : BasePart, animationTracks : CreamAnimationTracks)
	---Set the world entity components, and call the systems.
	CreamData.Entity = Cream_ENTITY
	CreamData.World  = WORLD
end;

--[[
	Returns the ECS world used by Cream.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function CreamData:GetWorld() : (jecs.World?)
	return CreamData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by Cream.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function CreamData:GetEntity() : (jecs.Entity?)
	return CreamData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to Cream's ability name array.
]]
function CreamData:GetAbilities() : ({CreamAbilities})
	return ABILITIES :: ({CreamAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type CreamAnimationFolders = "Moveset"
export type CreamAbilities = "Laugh" | "Beacon" | "Seek" | "Frisky"
export type CreamAnimationTracks = {Moveset : {}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return CreamData
