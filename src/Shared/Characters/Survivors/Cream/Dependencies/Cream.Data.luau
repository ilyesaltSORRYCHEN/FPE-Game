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
	"Command";
	"HealingPrayer"
}

const CreamData = {
	MAX_HEALTH = 100;
	WALK_SPEED = 8;
	RUN_SPEED = 34;
	JUMP_POWER = 100;
	ANIMATION_SPEED = {
		RUN = 1.05;
	};
	CheeseHp = 50;
	CheeseNbLife = 1;
	CheeseHealCD = 25;
	
	HealingPrayerAmount = 5;
	HealingPrayerRange = 50;

	GlideSpeed = 40;
	GlideDescent = 10;

	ADRENALINE_DURATION = 10;
	ADRENALINE_COOLDOWN = 10;
	ADRENALINE_NB_CHARGE = 1;
	
	["HealingPrayer"] = {
		["State"]	 = {
			AbilityDuration    	= 10;
			PreserveAnimations 	= true;
		} :: Types.UsingAbilityState;
	};
};
CreamData.ADRENALINE_SPEED = CreamData.RUN_SPEED * 3; -- for 300% as in the doc
CreamData["Adrenaline Rush"] = {
	["State"]	 = {
		AbilityDuration    	= 10;
		PreserveAnimations 	= true;
		WalkSpeed = CreamData.ADRENALINE_SPEED;
	} :: Types.UsingAbilityState;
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
type AbilityAnimations = "Glide" | "AdrenalineRush" | "HealingPrayer"
export type CreamAbilities = "Adrenaline Rush" | "Command" | "HealingPrayer"
export type CreamAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return CreamData
