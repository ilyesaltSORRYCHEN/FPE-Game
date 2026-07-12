--!strict


--[[
    The data used for CrimsonX[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local Characters   = Shared.Characters
local AbilityStructs   = require(Characters.AbilityStructs) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["CrimsonX.Config"])

local Sounds			= script.Parent.Parent.Sounds


const ABILITIES 		= {
	[0] = "MainAttack";
	"Laugh";
	"Beacon";
	"Seek";
	"Frisky Play";
} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local CrimsonXData = {
	["Laugh"] = {
		["Flash"]    =  {
			FlashCount = 1;
			WaitBetweenFlash = 0;
			Sound			 = Sounds.Voicelines.Laugh;
			SpeedIncreasePerFlash = 0;
		}   :: AbilityStructs.Flash;
		["State"]	 = {
			AbilityDuration    = CONFIG.LAUGH_DURATION;
			PreserveAnimations = true
		} :: Types.AbilityStateData;
	};
	["Beacon"] = {
		["State"]	 = {
			AbilityDuration    = CONFIG.BEACON_PLACE_DURATION;
			PreserveAnimations = true
		} :: Types.AbilityStateData;
	};
	["Seek"] = {
		["Flash"]    = {
			FlashCount = 1;
			WaitBetweenFlash = 0;
			Sound			 = Sounds.Moveset.M1.Strike;
			SpeedIncreasePerFlash = 0;
		}    :: AbilityStructs.Flash;
		["State"]	 = {
			AbilityDuration    = CONFIG.SEEK_DURATION;
			ModifyMovement = false,
			PreserveAnimations = true
		} :: Types.AbilityStateData;
	};
};



--[[
	Returns the constant reference to CrimsonX's ability name array.
]]
function CrimsonXData:GetAbilities() : ({CrimsonXAbilities})
	return ABILITIES :: ({CrimsonXAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type AbilityAnimations = "MainAttack" | "Laugh" | "Seek" | "BeaconPlace" | "BeaconTeleport" | "FriskyStance"
export type CrimsonXAbilities = "MainAttack" | "Laugh" | "Beacon" | "Seek" | "Frisky"
export type CrimsonXAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return CrimsonXData
