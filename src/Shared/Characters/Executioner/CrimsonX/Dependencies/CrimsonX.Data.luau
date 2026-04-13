--!strict


--[[
    The data used for CrimsonX[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["CrimsonX.Config"])

local Sounds			= script.Parent.Parent.Sounds


const WORLD             = jecs.world()
const CrimsonX_ENTITY   = WORLD:entity()
const ABILITIES 		= {"Charge", "Grab"} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local CrimsonXData = {
	["Charge"] = {
		---TODO: So, components should actually be inside their own module too because
		---a copy is made when calling the world:set() method 
		["Flash"]    = Components.Flash    :: jecs.Component<Components.FlashComponent>;
		["Velocity"] = Components.Velocity :: jecs.Component<Components.VelocityComponent>;
		["State"]	 = {
			AbilityDuration    = CONFIG.CHARGE_PHASE1_DURATION;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
};



--[[
    Sets all component data
]]
function CrimsonXData.construct(root : BasePart, animationTracks : CrimsonXAnimationTracks)
	---Set the world entity components, and call the systems.
	local Charge = CrimsonXData.Charge
	CrimsonXData.Entity = CrimsonX_ENTITY
	CrimsonXData.World  = WORLD
	WORLD:set(CrimsonX_ENTITY, Charge.Flash, {
		FlashCount = 4;
		WaitBetweenFlash = 0.5;
		Sound			 = Sounds["Charge Warn"];
		SpeedIncreasePerFlash = 0.15;
	} :: Components.FlashComponent)

	WORLD:set(CrimsonX_ENTITY, Charge.Velocity, {
		Velocity = Vector3.new(50, 0, 50);
		Drift    = true;
		DriftRoughness = 15
	} :: Components.VelocityComponent)  
end;


--[[
	Returns the ECS world used by CrimsonX.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function CrimsonXData:GetWorld() : (jecs.World?)
	return CrimsonXData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by CrimsonX.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function CrimsonXData:GetEntity() : (jecs.Entity?)
	return CrimsonXData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to CrimsonX's ability name array.
]]
function CrimsonXData:GetAbilities() : ({CrimsonXAbilities})
	return ABILITIES :: ({CrimsonXAbilities});
end;


type ComponentName     = string
type ChargeAnimations 		  = "ChargeHit" | "ChargeRun" | "ChargeStartup" | "ChargeImpale"
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type CrimsonXAnimationFolders = "Moveset"
export type CrimsonXAbilities = "Charge" | "Grab"
export type CrimsonXAnimationTracks = {Moveset : {["Charge"] : {[ChargeAnimations] : AnimationTrack}}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return CrimsonXData
