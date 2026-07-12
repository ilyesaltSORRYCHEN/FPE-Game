--!strict


--[[
    The data used for Shadow[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local CharacterFolder = script.Parent.Parent
local ShadowSounds = CharacterFolder.Sounds

const ABILITIES 		= {}

local ShadowData = {};




--[[
	Returns the constant reference to Shadow's ability name array.
]]
function ShadowData:GetAbilities() : ({ShadowAbilities})
	return ABILITIES :: ({ShadowAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"
type ShadowAnimationFolders = "Moveset"
export type ShadowAbilities = "Chaos Snap"
export type ShadowAnimationTracks = {Moveset : {}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return ShadowData
