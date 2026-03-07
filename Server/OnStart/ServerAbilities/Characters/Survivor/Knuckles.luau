local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Shared			= ReplicatedStorage.Shared
local Server			= ServerScriptService.Server

local ActionRemote    = Shared.Remotes.Action
local Replicator	  = Shared.Remotes.Replicator
local State	  		  = Shared.Remotes.State

local KnuxVfx		  = Shared.Assets.Actors.Survivors.Knuckles.Vfx

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)

local Utilities		  = CharacterServices.Utilities
local FireAll		  = require(Server.Modules.Utilities.FireAll)



local KnucklesMoveset = {}

local KnuxHitboxes = require(Server.OnStart.ServerAbilities.Characters.Hitboxes._knuckleshitboxes)


KnucklesMoveset["Punch Start"] = function(Plr : Player)
	FireAll.FireAllWithException(Replicator, Plr, "Knuckles Punch Start", Plr.Character)
end;


--Knuckles' punch.
KnucklesMoveset["Punch"]  = function(Plr : Player)
	local AttackerRoot : BasePart = Plr.Character.PrimaryPart :: BasePart
	KnuxHitboxes.Punch.HitboxData.Params  = Utilities.GetOverlapParams(Plr.Character)
	KnuxHitboxes.Punch:Start(AttackerRoot, 1)
	FireAll.FireAllWithException(Replicator, Plr, "Knuckles Punch", Plr.Character)
end;



--Whenever punch gets charged.
KnucklesMoveset["Punch Charged"] = function(Plr : Player)
	FireAll.FireAllWithException(Replicator, Plr, "Knuckles Punch Charged", Plr.Character)
	
end;

KnucklesMoveset["Counter"] 	= function(Plr : Player)
	local Knuckles = Plr.Character
	FireAll.FireAllWithException(Replicator, Plr, "Knuckles Counter", Plr.Character)
	Knuckles:SetAttribute("Countering", true)
	task.delay(3, function()
		if Knuckles:GetAttribute("Countering") then 
			Knuckles:SetAttribute("Countering", nil);
		end;
	end)
end;


return KnucklesMoveset
