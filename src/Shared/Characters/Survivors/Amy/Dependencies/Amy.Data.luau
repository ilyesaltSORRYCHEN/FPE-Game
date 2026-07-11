--!strict


--[[
    The data used for Amy[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies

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