--!strict


--[[
    The data used for BadFuture[ability components, constants, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["BadFuture.Config"])

--local Sounds			= script.Parent.Parent.Sounds


const WORLD             = jecs.world()
const BadFuture_ENTITY   = WORLD:entity()
const ABILITIES 		= {
	"Phase";
} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local BadFutureData = {
	["Phase"] = {
		["State"]	 = {
			AbilityDuration    = CONFIG.PHASE_COOLDOWN;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
};



--[[
    Sets all component data
]]
function BadFutureData.construct(root : BasePart, animationTracks : BadFutureAnimationTracks)
	BadFutureData.Entity = BadFuture_ENTITY
	BadFutureData.World  = WORLD
end;


--[[
	Returns the ECS world used by BadFuture.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function BadFutureData:GetWorld() : (jecs.World?)
	return BadFutureData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by BadFuture.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function BadFutureData:GetEntity() : (jecs.Entity?)
	return BadFutureData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to BadFuture's ability name array.
]]
function BadFutureData:GetAbilities() : ({BadFutureAbilities})
	return ABILITIES :: ({BadFutureAbilities});
end;


type ComponentName     = string
type ChargeAnimations 		  = "ChargeHit" | "ChargeRun" | "ChargeStartup" | "ChargeImpale"
type GrabAnimations			  = "Grab"
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type BadFutureAnimationFolders = "Moveset"
export type BadFutureAbilities = "Charge" | "Grab"
export type BadFutureAnimationTracks = {Moveset : {["Charge"] : {[ChargeAnimations] : AnimationTrack}, ["Grab"] : {[GrabAnimations] : AnimationTrack}}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return BadFutureData
