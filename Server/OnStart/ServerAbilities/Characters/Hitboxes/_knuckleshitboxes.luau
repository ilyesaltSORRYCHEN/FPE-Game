local ServerScriptService = game:GetService('ServerScriptService')
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')
local Players			  = game:GetService('Players')

local Server			  = ServerScriptService.Server
local Shared			  = ReplicatedStorage.Shared


local ActionRemote    = Shared.Remotes.Action
local Replicator      = Shared.Remotes.Replicator
local State      	  = Shared.Remotes.State

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)


local SharedTypes     = require(Shared.SharedTypes)
local Utilities		  = CharacterServices.Utilities
local SoundUtilities  = CharacterServices.SoundUtilities
local AbilityFuncs    = CharacterServices.AbilityUtilities


local FireAll		  = require(Server.Modules.Utilities.FireAll)
local HitboxModule    = require(Shared.Services.HitboxService.HitboxService)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)
local ServerSettings  = require(script.Parent.Parent.Parent.Parent.ServerSettings)

local KnuxSounds	  = Shared.Assets.Actors.Survivors.Knuckles.Sounds


local _knuckleshitboxes = {}


_knuckleshitboxes.Punch = HitboxModule.New({HitboxCFrame = CFrame.new(0, 0, -4), HitboxSize = Vector3.new(8, 8, 8)}, ServerSettings._VisualizeHitbox, 1, "Living")


_knuckleshitboxes.Punch.OnTriggered:Connect(function(Attacker : SharedTypes.LivingEntity, Victim : SharedTypes.LivingEntity)
	local VictimPlr = game.Players:GetPlayerFromCharacter(Victim)
	
	FireAll.FireAllWithException(Replicator, nil, "Default Hit", Victim.HumanoidRootPart, KnuxSounds["Punch Hit"])
	if VictimPlr then 
		State:FireClient(VictimPlr, "Stunned", {StunDuration = 5, StunName = "Knuckles Punch"}, Victim.HumanoidRootPart)
	end;
end)



return _knuckleshitboxes
