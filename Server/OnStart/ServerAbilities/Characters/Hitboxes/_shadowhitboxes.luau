local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local Shared			  = ReplicatedStorage.Shared
local Server			  = ServerScriptService.Server

local ActionRemote    = Shared.Remotes.Action
local Replicator      = Shared.Remotes.Replicator
local State      	  = Shared.Remotes.State
local ShadowSounds    = Shared.Assets.Actors.Survivors.Shadow.Sounds

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)


local SharedTypes     = require(Shared.SharedTypes)
local Utilities		  = CharacterServices.Utilities
local SoundUtilities  = CharacterServices.SoundUtilities
local HitboxModule    = require(Shared.Services.HitboxService.HitboxService)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)
local FireAll		  = require(Server.Modules.Utilities.FireAll)
local HitboxUtils	  = require(Server.Modules.Utilities.HitboxUtils)
local ServerSettings  = require(script.Parent.Parent.Parent.Parent.ServerSettings)

local ShadowHitboxes = {}


ShadowHitboxes.ChaosControl = HitboxModule.New({HitboxSize = Vector3.new(25, 25, 25), HitboxCFrame = CFrame.new(0, 0, 0)}, ServerSettings._VisualizeHitbox, 1, "Living")


ShadowHitboxes.ChaosControl.HitboxData.Params = HitboxUtils.ExeOnlyHitbox("OverlapParams")


ShadowHitboxes.ChaosControl.OnHitboxBegan:Connect(function()
	ShadowHitboxes.ChaosControl.HitboxData.Params = HitboxUtils.ExeOnlyHitbox("OverlapParams")
end)

ShadowHitboxes.ChaosControl.OnTriggered:Connect(function(Shadow : SharedTypes.LivingEntity, VictimEXE : SharedTypes.LivingEntity)
	local ExeHum  : Humanoid = VictimEXE:FindFirstChildWhichIsA("Humanoid")
	if ExeHum then 
		ExeHum.Health -=  25
	end;
	
	SoundUtilities.PlaySound(Shadow.HumanoidRootPart, ShadowSounds["CC hit"], true)
	State:FireClient(game.Players:GetPlayerFromCharacter(VictimEXE), "Stunned", {StunDuration = 3, StunName = "Shadow Chaos Control"}, Shadow.HumanoidRootPart)
	--FireAll.FireAllWithException(Replicator, nil)
end)



return ShadowHitboxes



