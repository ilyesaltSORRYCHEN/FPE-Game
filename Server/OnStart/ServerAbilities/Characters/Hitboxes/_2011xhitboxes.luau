local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local Server			  = ServerScriptService.Server
local Shared			  = ReplicatedStorage.Shared
local ActionRemote    = Shared.Remotes.Action
local Replicator      = Shared.Remotes.Replicator

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)

local SharedTypes     = require(Shared.SharedTypes)
local Utilities		  = CharacterServices.Utilities
local SoundUtilities  = CharacterServices.SoundUtilities
local FireAll		  = require(Server.Modules.Utilities.FireAll)
local HitboxModule    = require(Shared.Services.HitboxService.HitboxService)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)

local Make			  = Utilities.Make

local rs			  = game:GetService('RunService') :: RunService




local XHitboxes = {}

XHitboxes.M1 = HitboxModule.New({HitboxCFrame = CFrame.new(0, 0, -4), HitboxSize = Vector3.new(6, 6, 6)}, false, 4, "Living")

XHitboxes.M1.OnTriggered:Connect(function(Attacker : SharedTypes.LivingEntity, Victim : SharedTypes.LivingEntity)
	local Plr : Player = game.Players:GetPlayerFromCharacter(Attacker)
	if not Plr then return end
	
	local VictimPlr : Player = game.Players:GetPlayerFromCharacter(Victim)
	local VictimHum : Humanoid = Victim.Humanoid
	
	if not VictimHum then return end
	VictimHum.Health -= 40
	
	Replicator:FireClient(Plr, "2011x M1 Land", Attacker)
	if VictimPlr then
		Replicator:FireClient(VictimPlr, "2011x M1 Land", Attacker)
	end
		
end)



return XHitboxes
