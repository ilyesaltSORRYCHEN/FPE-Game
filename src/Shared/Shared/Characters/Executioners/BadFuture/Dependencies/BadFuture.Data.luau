--!strict


--[[
    The data used for BadFuture[ability components, constants, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies

local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["BadFuture.Config"])

--local Sounds			= script.Parent.Parent.Sounds


const ABILITIES 		= {
	"Phase";
} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local BadFutureData = {
	["Phase"] = {
		["State"]	 = {
			AbilityDuration    = CONFIG.PHASE_COOLDOWN;
			PreserveAnimations = true
		} :: Types.AbilityStateData;
	};
};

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

