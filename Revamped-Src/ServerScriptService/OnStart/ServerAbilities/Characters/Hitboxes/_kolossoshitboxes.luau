local ServerScriptService = game:GetService('ServerScriptService')
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')

local Server			  = ServerScriptService.Server
local Shared			  = ReplicatedStorage.Shared
local ActionRemote    = Shared.Remotes.Action
local Replicator      = Shared.Remotes.Replicator

local SharedTypes     = require(Shared.SharedTypes)
local Utilities		  = require(Shared.Libraries.Utilities)
local SoundUtilities  = require(Shared.Assets.Actors.Components.SoundUtilities)
local AbilityFuncs    = require(Shared.Assets.Actors.Components.AbilityHelper)


local FireAll		  = require(Server.Modules.Utilities.FireAll)
local HitboxModule    = require(Server.Modules.HitboxModule.HitboxService)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)
local ServerSettings  = require(script.Parent.Parent.Parent.Parent.ServerSettings)

local Make			  = Utilities.Make

local rs			  = game:GetService('RunService') :: RunService

local GrabOffset	  = CFrame.Angles(math.rad(-90), math.rad(-150), math.rad(-150))



local KolossosHitboxes = {}



KolossosHitboxes.Grab = HitboxModule.New({HitboxCFrame = CFrame.new(0, 0, -2), HitboxSize = Vector3.new(9, 9, 9)}, ServerSettings._VisualizeHitbox, 1, "Living")
KolossosHitboxes.M1 = HitboxModule.New({HitboxCFrame = CFrame.new(0, 0, -4), HitboxSize = Vector3.new(8, 8, 8)}, ServerSettings._VisualizeHitbox, 4, "Living")

KolossosHitboxes.M1.VelocityPrediction = 4

--Fires when Kolossos's grab lands.
KolossosHitboxes.Grab.OnTriggered:Connect(function(Attacker : SharedTypes.LivingEntity, Victim : SharedTypes.LivingEntity)
	local Plr : Player = game.Players:GetPlayerFromCharacter(Attacker)
	
	--Lets make sure the attacking player is in the game before we continue.
	if not Plr then return end
	
	
	if not PlayerServData.Players[Plr.Name]["Grab Hits"] :: {BasePart} then 
		PlayerServData.Players[Plr.Name]["Grab Hits"] = {}
	end
	if #PlayerServData.Players[Plr.Name]["Grab Hits"] >= 1 then return end
	if Victim:GetAttribute("Ragdolled") then return end
	
	local KolossosArmBone: Bone  = Plr.Character:FindFirstChild("Arm2.R", true) :: Bone
	SoundUtilities.PlaySound(Attacker.HumanoidRootPart, Shared.Assets.Actors.Executioners.Kolossos.Sounds["Grab Land"], true)

	table.insert(PlayerServData.Players[Plr.Name]["Grab Hits"] :: {BasePart}, AbilityFuncs.KeepCharacterConstrained(KolossosArmBone,
	Victim,
	GrabOffset
	)
	)
	
	local VictimRoot : BasePart = Victim.HumanoidRootPart :: BasePart

	
	FireAll.FireAllWithException(Replicator, Plr, "Grab Land", Attacker)
	ActionRemote:FireClient(Plr, "Grab Part 2", VictimRoot)
end)


KolossosHitboxes.M1.OnTriggered:Connect(function(Attacker : SharedTypes.LivingEntity, Victim : SharedTypes.LivingEntity)
	local Plr : Player = game.Players:GetPlayerFromCharacter(Attacker)
	if not Plr then return end
	
	local VictimPlr : Player = game.Players:GetPlayerFromCharacter(Victim)
	if Victim:GetAttribute("Ragolled") or Victim:GetAttribute("IFrames") then return end
	local VictimHum : Humanoid = Victim.Humanoid
	
	if not VictimHum then return end
	--KillHandler.AttemptKill(Attacker, Victim, 55)
	VictimHum.Health -= 55
	
	Replicator:FireClient(Plr, "Kolossos M1 Land", Attacker)
	if VictimPlr then
		Replicator:FireClient(VictimPlr, "Kolossos M1 Land", Attacker)
	end
		
end)



return KolossosHitboxes
