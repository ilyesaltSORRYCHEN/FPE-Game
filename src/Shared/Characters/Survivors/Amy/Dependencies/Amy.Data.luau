--!strict


--[[
    The data used for Amy[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Amy.Config"])


local CharacterFolder = script.Parent.Parent
local AmySounds = CharacterFolder.Sounds


const WORLD             = jecs.world()
const Amy_ENTITY   = WORLD:entity()
const ABILITIES 		= {}

local AmyData = {};



--[[
    Sets all component data
]]
function AmyData.construct(root : BasePart, animationTracks : AmyAnimationTracks)
	AmyData.Entity = Amy_ENTITY
	AmyData.World  = WORLD
end;

--[[
	Returns the ECS world used by Amy.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function AmyData:GetWorld() : (jecs.World?)
	return AmyData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by Amy.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function AmyData:GetEntity() : (jecs.Entity?)
	return AmyData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to Amy's ability name array.
]]
function AmyData:GetAbilities() : (AmyAbilities)
	return ABILITIES :: (AmyAbilities);
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"

type PunchAnims = "Punch" | "WalkPunch" | "Punching" | "MegatonHook"
type ClimbAnims = "WallIdle" | "WallJump" | "Climb" | "Glide"
type KolossosAnims = "Kolossosslam" | "KolossosFall" | "KolossosThrow"

type AbilityAnimations = PunchAnims | ClimbAnims | KolossosAnims

export type AmyAbilities = keyof<typeof(ABILITIES)>
export type AmyAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}

return AmyData