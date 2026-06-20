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
const ABILITIES 		= {"Charge"; "Self-Repair"}

local MetalSonicData = {
	["Charge"] = {
		["Flash"]    = WORLD:component()    :: jecs.Component<Components.FlashComponent>;
		["State"]	 = {
			WalkSpeed = CONFIG.CHARGE_SPEED;
			AbilityDuration    = CONFIG.CHARGE_DURATION;
			PreserveAnimations = true;
		} :: Types.UsingAbilityState;
	};
	["Repair"] = {
		["Flash"]    = WORLD:component()    :: jecs.Component<Components.FlashComponent>;
		["State"]	 = {
			AbilityDuration    = CONFIG.REPAIR_INTERVAL * CONFIG.REPAIR_MAX;
			PreserveAnimations = true;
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
		Sound			 = MetalSonicSounds.Moveset.Charge.Start;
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
function MetalSonicData:GetAbilities() : (keyof<typeof(ABILITIES)>)
	return ABILITIES :: (keyof<typeof(ABILITIES)>);
end;


type ComponentName     = string
type PrimitiveAnimations = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"
type AbilityAnimations = "ChargeStart" | "ChargeLoop" | "Repair" | "RepairStart" | "RepairLoop" | "RepairEnd"

export type MetalSonicAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return MetalSonicData