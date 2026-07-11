--!strict


--[[
    The data used for Tails[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const Characters = Shared.Characters
local AbilityStructs   = require(Characters.AbilityStructs) 
local Types		   = require(Shared.Types)
const CONFIG 	   = require(script.Parent["Tails.Config"])

const ABILITIES 		= {} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local TailsData = {};

--[[
	Returns the constant reference to Tails's ability name array.
]]
function TailsData:GetAbilities() : ({TailsAbilities})
	return ABILITIES :: ({TailsAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type TailsAnimationFolders = "Moveset"
export type TailsAbilities = "Cannon" | "Fly"
export type TailsAnimationTracks = {Moveset : {}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return TailsData
