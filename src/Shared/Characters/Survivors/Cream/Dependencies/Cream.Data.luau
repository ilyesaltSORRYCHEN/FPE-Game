--!strict


--[[
    The data used for Cream[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Cream.Config"])


const WORLD             = jecs.world()
const Cream_ENTITY   = WORLD:entity()
const Abilities = {
	"Adrenaline Rush";
}

const CreamData = {
	["Adrenaline Rush"] = {
		["State"]	 = {
			AbilityDuration    = CONFIG.ADRENALINE_DURATION;
			PreserveAnimations = true;
			WalkSpeed = CONFIG.ADRENALINE_SPEED;
		} :: Types.UsingAbilityState;
	};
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
	return Abilities :: ({CreamAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"
type AbilityAnimations = "Glide" | "AdrenalineRush"
export type CreamAbilities = "Adrenaline Rush"
export type CreamAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return CreamData
