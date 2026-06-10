--!strict


--[[
    The data used for Tails[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Tails.Config"])


const WORLD             = jecs.world()
const Tails_ENTITY   = WORLD:entity()
const ABILITIES 		= {} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local TailsData = {
};



--[[
    Sets all component data
]]
function TailsData.construct(root : BasePart, animationTracks : TailsAnimationTracks)
	---Set the world entity components, and call the systems.
	TailsData.Entity = Tails_ENTITY
	TailsData.World  = WORLD
end;

--[[
	Returns the ECS world used by Tails.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function TailsData:GetWorld() : (jecs.World?)
	return TailsData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by Tails.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function TailsData:GetEntity() : (jecs.Entity?)
	return TailsData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to Tails's ability name array.
]]
function TailsData:GetAbilities() : ({TailsAbilities})
	return ABILITIES :: ({TailsAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type TailsAnimationFolders = "Moveset"
export type TailsAbilities = "Cannon" | "Fly"
export type TailsAnimationTracks = {Moveset : {}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return TailsData
