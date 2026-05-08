--!strict


--[[
    The data used for CrimsonX[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["CrimsonX.Config"])

local Sounds			= script.Parent.Parent.Sounds


const WORLD             = jecs.world()
const CrimsonX_ENTITY   = WORLD:entity()
const ABILITIES 		= {"Laugh", "Beacon", "Seek", "Frisky"} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local CrimsonXData = {
	["Laugh"] = {
		["Flash"]    = Components.Flash    :: jecs.Component<Components.FlashComponent>;
		["State"]	 = {
			AbilityDuration    = CONFIG.LAUGH_DURATION;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
	["Beacon"] = {
		["State"]	 = {
			AbilityDuration    = CONFIG.BEACON_PLACE_DURATION;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
	["Seek"] = {
		["Flash"]    = Components.Flash    :: jecs.Component<Components.FlashComponent>;
		["State"]	 = {
			AbilityDuration    = CONFIG.SEEK_DURATION;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
};



--[[
    Sets all component data
]]
function CrimsonXData.construct(root : BasePart, animationTracks : CrimsonXAnimationTracks)
	---Set the world entity components, and call the systems.
	local Laugh = CrimsonXData.Laugh
	local Seek  = CrimsonXData.Seek
	CrimsonXData.Entity = CrimsonX_ENTITY
	CrimsonXData.World  = WORLD
	
	WORLD:set(CrimsonX_ENTITY, Laugh.Flash, {
		FlashCount = 1;
		WaitBetweenFlash = 0;
		Sound			 = Sounds.Voicelines.Laugh;
		SpeedIncreasePerFlash = 0;
	} :: Components.FlashComponent)
	
	WORLD:set(CrimsonX_ENTITY, Seek.Flash, {
		FlashCount = 1;
		WaitBetweenFlash = 0;
		Sound			 = Sounds.Moveset.M1.Strike;
		SpeedIncreasePerFlash = 0;
	} :: Components.FlashComponent)
end;

--[[
	Returns the ECS world used by CrimsonX.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function CrimsonXData:GetWorld() : (jecs.World?)
	return CrimsonXData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by CrimsonX.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function CrimsonXData:GetEntity() : (jecs.Entity?)
	return CrimsonXData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to CrimsonX's ability name array.
]]
function CrimsonXData:GetAbilities() : ({CrimsonXAbilities})
	return ABILITIES :: ({CrimsonXAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type CrimsonXAnimationFolders = "Moveset"
export type CrimsonXAbilities = "Laugh" | "Beacon" | "Seek" | "Frisky"
export type CrimsonXAnimationTracks = {Moveset : {
	["Laugh"] : {
		[any] : AnimationTrack
	};
	["Seek"] : {
		[any] : AnimationTrack
	};
	["BeaconPlace"] : {
		[any] : AnimationTrack
	};
	["PreTeleport"] : {
		[any] : AnimationTrack
	};
	["Teleport"] : {
		[any] : AnimationTrack
	};
}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return CrimsonXData
