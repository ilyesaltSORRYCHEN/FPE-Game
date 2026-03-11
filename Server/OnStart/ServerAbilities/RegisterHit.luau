--!strict



--[[
	Module for handling hits.
	
	example : 
	
	Hitbox.OnTriggered:Connect(function(Attacker : Types.LivingEntity, Victim : Types.LivingEntity)
	
		--this function will automatically look over victim's round attributes (burning, countering, etc), if you pass a HitRegisterObject - you can force the damage to be dealt anyways
		RegisterHit.Register(Attacker, Victim, 35)
	
	end)
]]

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players			= game:GetService('Players')
local ServerScriptService = game:GetService('ServerScriptService')

local Shared		     = ReplicatedStorage.Shared
local Types				 = require(Shared.SharedTypes)
local ServerActorService = require(ServerScriptService.Server.Modules.Actors)
local State	  		     = Shared.Remotes.State
local Action	  		 = Shared.Remotes.Action

local _defaultcounterstun : Types.StunObject =  {StunDuration = 6, StunName = "Default Counter", ForceStun = true,  Knockback = 5} :: Types.StunObject

local RegisterHit = {}




local CONDITIONS : Conditions  = {
	["Countering"] = function(Attacker : Model, Victim : Model) : (boolean)
		local VictimPlr = Players:GetPlayerFromCharacter(Victim)
		if not VictimPlr then 
			return true;
		end;
		
		Action:FireClient(VictimPlr, "Counter Land")
		Victim:SetAttribute("Countering", nil)
		
		
		State:FireClient(Players:GetPlayerFromCharacter(Attacker), "Stunned", _defaultcounterstun)
		return false :: (boolean)
	end,	
}


--Iterates through all attributes/states and returns whether a given character is in one.
local function _statehandler(DamageObject : number | HitRegisterObject, Attacker : Model, Victim : Model) : (boolean)
	local BypassEffects = typeof(DamageObject) == "table" and DamageObject.BypassStatus

	for ConditionName, ConditionFn in CONDITIONS do 
		local HasEffect : boolean? = Victim:GetAttribute(ConditionName)

		if HasEffect then 
			if BypassEffects then 
				return true :: (boolean);
			end;

			return ConditionFn(Attacker, Victim) :: (boolean);
		end;
	end;

	return true :: (boolean)
end;


--[[
	Register's a hit to a victim.
]]
function RegisterHit.Register(Attacker : Model, Victim : Model, Damage : number | HitRegisterObject) : ()
	local VictimPlr = Players:GetPlayerFromCharacter(Victim)
	local VictimHum : Humanoid? = Victim.Humanoid :: Humanoid?
	
	if not VictimHum then 
		return;
	end;
	local Actor : ServerActorService.ServerActor = ServerActorService.GetActorFromPlayer(VictimPlr)
	
	if Actor then 
		print(Actor.Name)
		if Actor:IsA("Executioner") then 
			print('stunned')
			State:FireClient(VictimPlr, "Stunned", {StunDuration = (Damage / 10), ForceStun = true})	
		end;
	end;

	if _statehandler(Damage, Attacker, Victim) then 
		VictimHum.Health -= if typeof(Damage) == "table" then Damage.Damage else Damage
	end;
end;


type HitRegisterObject = {
	ApplyStatusEffect : any,
	BypassStatus : boolean,
	Damage		 : number,
	
}

type Conditions = {
	[Types.ServerCharacterAttributes] : (Attacker : Model, Victim : Model) -> (boolean)
}

return RegisterHit
