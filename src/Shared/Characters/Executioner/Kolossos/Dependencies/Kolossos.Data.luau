--!strict


--[[
    The data used for Kolossos[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local Components   = require(CharacterEcs.Components.Components) 
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Kolossos.Config"])

---Assets
local Sounds			= script.Parent.Parent.Sounds


const WORLD             = jecs.world()
const KOLOSSOS_ENTITY   = WORLD:entity()
const ABILITIES 		= {"Charge", "Grab"} ---sort-of counts as configuration, since if you remove
---an ability from this array, it'll be disabled.

local KolossosData = {
	["Charge"] = {
		---a copy is made when calling the world:set() method 
		["Flash"]    = WORLD:component()    :: jecs.Component<Components.FlashComponent>;
		["Velocity"] = WORLD:component()    :: jecs.Component<Components.VelocityComponent>;
		["State"]	 = {
			AbilityDuration    = CONFIG.CHARGE_PHASE1_DURATION;
			PreserveAnimations = true
		} :: Types.UsingAbilityState;
	};
	["Grab"] = {
		["Flash"]  = WORLD:component() :: jecs.Component<Components.FlashComponent>;
		["State"]  = {
			AbilityDuration = CONFIG.GRAB_DURATION
		} :: Types.UsingAbilityState
	};
};



--[[
    Sets all component data.
]]
function KolossosData.construct(root : BasePart, animationTracks : KolossosAnimationTracks)
	----reference charge/grab data
	local Charge = KolossosData.Charge
	local Grab   = KolossosData.Grab

	---so that you cant access these objects without having called construct first.
	KolossosData.Entity = KOLOSSOS_ENTITY
	KolossosData.World  = WORLD

	---not configurable because it'd go out of sync with the sound
	---although in the future we want support for dynamic mutation based on the animation speed.
	WORLD:set(KOLOSSOS_ENTITY, Charge.Flash, {
		FlashCount = 4; 
		WaitBetweenFlash = 0.5;
		Sound			 = Sounds["Charge Warn"];
		SpeedIncreasePerFlash = 0.15;
	} :: Components.FlashComponent)

	WORLD:set(KOLOSSOS_ENTITY, Charge.Velocity, {
		Velocity = Vector3.new(50, 0, 50);
		Drift    = true;
		DriftRoughness = 15
	} :: Components.VelocityComponent)  

		
	WORLD:set(KOLOSSOS_ENTITY, Grab.Flash, {
		FlashCount    = 1;
		FlashDuration = 0.2;
		Sound		  = Sounds["KolossosSounds.Deprecated"].Danger,
		Color 		  = CONFIG.GRAB_COLOR
	} :: Components.FlashComponent)
end;


--[[
	Returns the ECS world used by Kolossos.
	@return jecs.World? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function KolossosData:GetWorld() : (jecs.World?)
	return KolossosData.World :: (jecs.World?)
end;

--[[
	Returns the ECS entity used by Kolossos.
	@return jecs.Entity? Make sure you've called construct() before calling this method, 
	or it will return nil.
]]
function KolossosData:GetEntity() : (jecs.Entity?)
	return KolossosData.Entity :: (jecs.Entity?)
end;


--[[
	Returns the constant reference to Kolossos's ability name array.
]]
function KolossosData:GetAbilities() : ({KolossosAbilities})
	return ABILITIES :: ({KolossosAbilities});
end;


type ComponentName     = string
type ChargeAnimations 		  = "ChargeHit" | "ChargeRun" | "ChargeStartup" | "ChargeImpale"
type GrabAnimations			  = "Grab"
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type KolossosAnimationFolders = "Moveset"
export type KolossosAbilities = "Charge" | "Grab"
export type KolossosAnimationTracks = {Moveset : {["Charge"] : {[ChargeAnimations] : AnimationTrack}, ["Grab"] : {[GrabAnimations] : AnimationTrack}}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return KolossosData
