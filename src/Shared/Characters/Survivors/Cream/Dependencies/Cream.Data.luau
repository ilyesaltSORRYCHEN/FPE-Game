--!strict


--[[
    The data used for Cream[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies

local Types		   = require(Shared.Types)
const CONFIG 	   = require(script.Parent["Cream.Config"])


const Abilities = {
	"Adrenaline Rush";
	"Command";
	"HealingPrayer"
}

const CreamData = {
	["HealingPrayer"] = {
		["State"]	 = {
			PreserveAnimations 	= true;
		} :: Types.AbilityStateData;
	};
	["Adrenaline Rush"] = {
		["State"]	 = {
			AbilityDuration    	= CONFIG.ADRENALINE_DURATION;
			PreserveAnimations 	= true;
			WalkSpeed = CONFIG.ADRENALINE_SPEED;
		} :: Types.AbilityStateData;
	};
	["Adrenaline Rush Recovery"] = {
		["State"]	 = {
			AbilityDuration    	= CONFIG.ADRENALINE_RECOVERY_DURATION;
			PreserveAnimations 	= true;
			WalkSpeed = CONFIG.ADRENALINE_RECOVERY_SPEED;
		} :: Types.AbilityStateData;
	};
};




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
