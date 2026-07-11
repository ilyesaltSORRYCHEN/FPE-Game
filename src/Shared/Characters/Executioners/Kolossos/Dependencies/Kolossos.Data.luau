--!strict
--!optimize 2

--[[
    The data used for Kolossos[ability components, constants, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


---Dependencies
local Characters    = Shared.Characters
local AbilityStructs = require(Characters.AbilityStructs)
local Types		   = require(Shared.Types)
local jecs         = require(Shared.Packages.Jecs.jecs)
const CONFIG 	   = require(script.Parent["Kolossos.Config"])

--local Sounds			= script.Parent.Parent.Sounds


const ABILITIES 		= {"Charge", "Grab"} ---sort-of counts as configuration, since if you remove
const Sounds 			= script.Parent.Parent.Sounds
---an ability from this array, it'll be disabled.

local KolossosData = {
	["Charge"] = {

		["Flash"]    = {
			FlashCount = 4;
			WaitBetweenFlash = 0.5;
			Sound			 = Sounds:FindFirstChild("Startup", true);
			SpeedIncreasePerFlash = 0.15;
		}; 
		["Velocity"] = {
			Velocity = Vector3.new(50, 0, 50);
			Drift    = true;
			DriftRoughness = 15
		} ;
		["State"]	 = {
			AbilityDuration    = CONFIG.CHARGE_PHASE1_DURATION;
			PreserveAnimations = true
		} :: Types.AbilityStateData;
	};
	["Grab"] = {
		["Flash"]  = {
			FlashCount    = 1;
			FlashDuration = 0.6;
			Sound		  = Shared.Assets:FindFirstChild("Kolossos", true);
			Color 		  = CONFIG.GRAB_COLOR;
		};
		["State"]  = {
			AbilityDuration = CONFIG.GRAB_DURATION
		} :: Types.AbilityStateData;
		["Hitbox"] = {}
	};
};


--[[
	Returns the constant reference to Kolossos's ability name array.
]]
function KolossosData:GetAbilities() : ({KolossosAbilities})
	return ABILITIES :: ({KolossosAbilities});
end;


type ChargeAnimations 		  = "ChargeHit" | "ChargeRun" | "ChargeStartup" | "ChargeImpale"
type GrabAnimations			  = "Grab"
type PrimitiveAnimations 	  = "Idle" | "Walk" | "Run" | "Jump" | "Fall"
type KolossosAnimationFolders = "Moveset"
export type KolossosAbilities = "Charge" | "Grab"
export type KolossosAnimationTracks = {Moveset : {["Charge"] : {[ChargeAnimations] : AnimationTrack}, ["Grab"] : {[GrabAnimations] : AnimationTrack}}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return KolossosData
