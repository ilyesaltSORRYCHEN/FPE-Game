--!strict


--[[
    The data used for Shadow[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Shadow.Config"])


local CharacterFolder = script.Parent.Parent
local ShadowSounds = CharacterFolder.Sounds


const WORLD             = jecs.world()
const Shadow_ENTITY   = WORLD:entity()
const ABILITIES 		= {}

local ShadowData = {};



--[[
    Sets all component data
]]
function ShadowData.construct(root : BasePart, animationTracks : ShadowAnimationTracks)
	local Charge = ShadowData.Charge

	ShadowData.Entity = Shadow_ENTITY
	ShadowData.World  = WORLD
	
	WORLD:set(Shadow_ENTITY, Charge.Flash, {
		FlashCount = 4;
		WaitBetweenFlash = 0.2;
		Sound			 = ShadowSounds.Moveset.Charge.Charge;
		SpeedIncreasePerFlash = 0;
	} :: Components.FlashComponent)
end;

--[[
	Returns the ECS world used by Shadow.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function ShadowData:GetWorld() : (jecs.World?)
	return ShadowData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by Shadow.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function ShadowData:GetEntity() : (jecs.Entity?)
	return ShadowData.Entity :: (jecs.Entity?)
end;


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
