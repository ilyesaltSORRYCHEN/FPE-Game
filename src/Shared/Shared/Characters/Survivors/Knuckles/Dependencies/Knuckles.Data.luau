--!strict


--[[
    The data used for Knuckles[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies

local CharacterFolder = script.Parent.Parent
local KnucklesSounds = CharacterFolder.Sounds

const ABILITIES 		= {}

local KnucklesData = {};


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