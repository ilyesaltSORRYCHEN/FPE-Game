local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Shared			= ReplicatedStorage.Shared
local Server			= ServerScriptService.Server

local ActionRemote    = Shared.Remotes.Action
local Replicator	  = Shared.Remotes.Replicator
local State	  		  = Shared.Remotes.State

local EggmanVfx		  = Shared.Assets.Actors.Survivors.Eggman.Vfx
local ShieldVfx		  = EggmanVfx.Shield

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)
local FireAll		    = require(Server.Modules.Utilities.FireAll)

local Utilities		  = CharacterServices.Utilities

local EggmanMoveset = {}

EggmanMoveset["Shield"] 	= function(Plr : Player)
	local Eggman = Plr.Character
	FireAll.FireAllWithException(Replicator, Plr, "Eggman Shield", Plr.Character, ShieldVfx)
	Eggman:SetAttribute("Countering", true)
	task.delay(4, function()
		if Eggman:GetAttribute("Countering") then 
			FireAll.FireAllWithException(ActionRemote, nil, "Shield End")
			Eggman:SetAttribute("Countering", nil);
		end;
	end)
end;


return EggmanMoveset
