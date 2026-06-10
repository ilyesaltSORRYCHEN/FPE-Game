--!strict


--[[
    The data used for MetalSonic[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["MetalSonic.Config"])


local CharacterFolder = script.Parent.Parent
local MetalSonicSounds = CharacterFolder.Sounds


const WORLD             = jecs.world()
const METALSONIC_ENTITY   = WORLD:entity()
const ABILITIES 		= {"Charge"}

local MetalSonicData = {
	["Charge"] = {
		---TODO: So, components should actually be inside their own module too because
		---a copy is made when calling the world:set() method 
		["Flash"]    = WORLD:component()    :: jecs.Component<Components.FlashComponent>;
		["Velocity"] = WORLD:component() :: jecs.Component<Components.VelocityComponent>;
		["State"]	 = {
			AbilityDuration    = CONFIG.CHARGE_DURATION;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
};



--[[
    Sets all component data
]]
function MetalSonicData.construct(root : BasePart, animationTracks : MetalSonicAnimationTracks)
	local Charge = MetalSonicData.Charge

	MetalSonicData.Entity = METALSONIC_ENTITY
	MetalSonicData.World  = WORLD
	
	WORLD:set(METALSONIC_ENTITY, Charge.Flash, {
		FlashCount = 4;
		WaitBetweenFlash = 0.2;
		Sound			 = MetalSonicSounds.Moveset.Charge.Charge;
		SpeedIncreasePerFlash = 0;
	} :: Components.FlashComponent)
end;

--[[
	Returns the ECS world used by MetalSonic.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function MetalSonicData:GetWorld() : (jecs.World?)
	return MetalSonicData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by MetalSonic.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function MetalSonicData:GetEntity() : (jecs.Entity?)
	return MetalSonicData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to MetalSonic's ability name array.
]]
function MetalSonicData:GetAbilities() : ({MetalSonicAbilities})
	return ABILITIES :: ({MetalSonicAbilities});
end;


type ComponentName     = string
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"
type MetalSonicAnimationFolders = "Moveset"
export type MetalSonicAbilities = "Laugh" | "Beacon" | "Seek" | "Frisky"
export type MetalSonicAnimationTracks = {Moveset : {}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return MetalSonicData
