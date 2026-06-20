--!strict


--[[
    The data used for Knuckles[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Knuckles.Config"])


local CharacterFolder = script.Parent.Parent
local KnucklesSounds = CharacterFolder.Sounds


const WORLD             = jecs.world()
const Knuckles_ENTITY   = WORLD:entity()
const ABILITIES 		= {}

local KnucklesData = {};



--[[
    Sets all component data
]]
function KnucklesData.construct(root : BasePart, animationTracks : KnucklesAnimationTracks)
	KnucklesData.Entity = Knuckles_ENTITY
	KnucklesData.World  = WORLD
end;

--[[
	Returns the ECS world used by Knuckles.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function KnucklesData:GetWorld() : (jecs.World?)
	return KnucklesData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by Knuckles.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function KnucklesData:GetEntity() : (jecs.Entity?)
	return KnucklesData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to Knuckles's ability name array.
]]
function KnucklesData:GetAbilities() : (KnucklesAbilities)
	return ABILITIES :: (KnucklesAbilities);
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"

type PunchAnims = "Punch" | "WalkPunch" | "Punching" | "MegatonHook"
type ClimbAnims = "WallIdle" | "WallJump" | "Climb" | "Glide"
type KolossosAnims = "Kolossosslam" | "KolossosFall" | "KolossosThrow"

type AbilityAnimations = PunchAnims | ClimbAnims | KolossosAnims

export type KnucklesAbilities = keyof<typeof(ABILITIES)>
export type KnucklesAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}

return KnucklesData