--!strict
--!optimize 2

--[[
    The data used for MetalSonic[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared
local Services			= Shared.Services

---Dependencies
local HitboxEnum	= require(Services.HitboxService.HitboxDependencies.HitboxEnum)
local HitboxService = require(Services.HitboxService.HitboxService)
local Types		   = require(Shared.Types)
const CONFIG 	   = require(script.Parent["MetalSonic.Config"])

const ABILITIES 		= {"Charge"; "Orb"; "Self-Repair"}


local MetalSonicData = {
	["Charge"] = {
		["Windup State"] = {
			StunDuration = 1,
		} :: Types.StunStateData;
		
		["Endlag State"] = {
			StunDuration = 2;
		} :: Types.StunStateData;

		["State"]	 = {
			WalkSpeed = CONFIG.CHARGE_SPEED;
			AbilityDuration    = CONFIG.CHARGE_DURATION;
			PreserveAnimations = true;
			IgnoreMultipliers  = true;
		} :: Types.AbilityStateData;

		["Hitbox Offset"] = CFrame.new(0, 0, -2);
		["Hitbox"] = HitboxService.new({
       		Mode   = HitboxEnum.Modes.Box;
        	Target = HitboxEnum.Targets.Entity;

		---OriginPart = rootPart; Assigned when charge is used.

        	VisualizeHitbox = true;
			SearchFunction  = function(hit : BasePart) : (Model?)
				print(hit.Name)
				local hitCharacter = hit:FindFirstAncestorOfClass("Model")
				if hitCharacter == workspace then
					return nil;
				end;
				
				return hitCharacter
			end;
   		 });

		["Flash"] = {Color = {
			Fill    = Color3.new(1, 0.117647, 0);
			Outline = Color3.new(1, 1, 1)
		};
			Tween = {
				FadeTime = 1
			};
			Transparency = {
				Fill    = 0;
				Outline = 0
			}};

		["Wall"] = {Color = {
			Fill    = Color3.new(0.211765, 0.211765, 0.211765);
			Outline = Color3.new(1, 1, 1)
		};
			Tween = {
				FadeTime = 0.25
			};
			Transparency = {
				Fill    = 0;
				Outline = 0
			}}
	};
	["Repair"] = {

		["State"]	 = {
			AbilityDuration    = CONFIG.REPAIR_INTERVAL * CONFIG.REPAIR_MAX;
			PreserveAnimations = true;
		} :: Types.AbilityStateData;

		["Flash"] = {
			Color = {
				Fill    = Color3.new(0, 1, 0);
				Outline = Color3.new(1, 1, 1)
			};
			Tween = {
				FadeTime = 0.75
			};
			Transparency = {
				Fill    = 0;
				Outline = 0
			}
		}

	};
	["Orb"] = {

		["State"]	 = {
			AbilityDuration    = CONFIG.ORBSTARTUP;
			PreserveAnimations = true;
		} :: Types.AbilityStateData;
		
	};
}




--[[
	Returns metal's ability names as an array of strings.
]]
function MetalSonicData:GetAbilities() : ({MetalSonicAbilities})
	return ABILITIES
end

function MetalSonicData:GetHitboxOf(abilityName : MetalSonicAbilities) : (HitboxService.Hitbox)
	return MetalSonicData[abilityName] and MetalSonicData[abilityName]["Hitbox"]
end

type ComponentName     = string
type PrimitiveAnimations = "Idle" | "Walk" | "Run" | "Jump" | "Fall" | "Roll"
type AbilityAnimations = "ChargeStart" | "ChargeLoop" | "Repair" | "RepairStart" | "RepairLoop" | "RepairEnd" | "OrbStartup"
export type MetalSonicAbilities 	  = "Charge" | "Orb" | "Self-Repair"
export type MetalSonicAnimationTracks = {Moveset : {[AbilityAnimations] : AnimationTrack}, Movement : {[PrimitiveAnimations] : AnimationTrack}}


return MetalSonicData