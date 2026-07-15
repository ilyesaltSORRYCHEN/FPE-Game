--!strict


--[[
    The data used for Knuckles[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies

local CharacterFolder = script.Parent.Parent
local KnucklesSounds = CharacterFolder.Sounds
local Types		   = require(Shared.Types)
const CONFIG 	   = require(script.Parent["Knuckles.Config"])

const ABILITIES 		= {"Punch"}

local KnucklesData = {
	["Punch"] = {
		["State"]	 = {
			WalkSpeed = CONFIG.WALK_SPEED;
			AbilityDuration    = 9999;
			PreserveAnimations = true;
			IgnoreMultipliers  = true;
		} :: Types.AbilityStateData;
	}	
};


--[[
	Returns the constant reference to Knuckles's ability name array.
]]
function KnucklesData:GetAbilities() : (KnucklesAbilities)
	return ABILITIES :: (KnucklesAbilities);
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"

type PunchAnims = "WalkPunch" | "IdlePunch" | "Punching" | "MegatonHook"

type AbilityAnimations = PunchAnims

export type KnucklesAbilities = keyof<typeof(ABILITIES)>
export type KnucklesAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}

return KnucklesData