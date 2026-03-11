local KolossosServerAbilities = {}


local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Server			  = ServerScriptService.Server
local Shared			  = ReplicatedStorage.Shared
local Remotes			  = Shared.Remotes


local ActionRemote    = Remotes.Action
local Replicator	  = Remotes.Replicator
local State	  		  = Remotes.State
local Hitboxes		  = script.Parent.Parent.Hitboxes

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)


local FlashInfoObj	  = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes	  = require(Shared.SharedTypes)
local Utilities		  = CharacterServices.Utilities
local AbilityFuncs    = CharacterServices.AbilityUtilities

local HitRegister	  = require(Server.OnStart.ServerAbilities.RegisterHit)
local FireAll		  = require(Server.Modules.Utilities.FireAll)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)
local Ragdolling	  = require(Server.Modules.Utilities.TimedRagdolls)
local KillHandler	  = require(Server.Modules.KillHandler)


--Character Hitboxes
local KolossosHitboxes = require(Hitboxes._kolossoshitboxes)



local Make			  = Utilities.Make
local ChargeOffset	  = CFrame.Angles(math.rad(-90), math.rad(-150), math.rad(-150))


KolossosServerAbilities["Kolossos Block"] = function(Plr : Player, Victim : SharedTypes.LivingEntity)
	local Char = Plr.Character
	FireAll.FireAllWithException(Replicator, Plr, "Kolossos Block", Char)
end




KolossosServerAbilities["Kolossos Charge Hit"] = function(Plr : Player, Victim : SharedTypes.LivingEntity)
	if not PlayerServData.Players[Plr.Name]["Kolossos Charge Hits"] then 
		PlayerServData.Players[Plr.Name]["Kolossos Charge Hits"] = {}
	end

	local ChargeHits = PlayerServData.Players[Plr.Name]["Kolossos Charge Hits"]
	
	local VictimPlr 	 : Player 	= Players:GetPlayerFromCharacter(Victim)
	
	local VictimHumanoid : Humanoid = Victim.Humanoid
	local VictimRoot	 : BasePart = Victim.HumanoidRootPart
	
	local Attacker 	 	 : SharedTypes.LivingEntity	  = Plr.Character
	local KolossosArmBone: Bone  = Attacker:FindFirstChild("Arm2.R", true) :: Bone
	
	KillHandler.AttemptKill(Attacker, Victim, 15, function()
		FireAll.FireAllWithException(Replicator, Plr, "Kolossos Charge Hit", Attacker, VictimRoot)
		
		table.insert(PlayerServData.Players[Plr.Name]["Kolossos Charge Hits"], VictimRoot)
		local testmotor : Motor6D = Victim:FindFirstChild("Head", true) :: Motor6D
		
		if testmotor then 
			testmotor:Destroy()
		end;
		
		ActionRemote:FireClient(Plr, "Kolossos Charge End")
		FireAll.FireAllWithException(Replicator, Plr, "Kolossos Charge End", Attacker, ChargeHits)
		
		VictimHumanoid.Health -= 15
		Utilities.forEach(ChargeHits, function(Constraint : RigidConstraint, k : number)
			task.delay(2, function()
				Constraint:Destroy()
			end)
		end)
		return;
	end)

	
	HitRegister.Register(Attacker, Victim, 15)
	FireAll.FireAllWithException(Replicator, Plr, "Kolossos Charge Hit", Attacker, VictimRoot)
	table.insert(PlayerServData.Players[Plr.Name]["Kolossos Charge Hits"], AbilityFuncs.KeepCharacterConstrained(KolossosArmBone,
		Victim,
		ChargeOffset)
	)
	
	Replicator:FireClient(Plr, "Blood")
	if VictimPlr then 
		Replicator:FireClient(VictimPlr, "Blood")
	end;
end;


KolossosServerAbilities["Kolossos Charge End"] = function(Plr : Player, WallSlamSound : Sound)
	local ChargeHits = PlayerServData.Players[Plr.Name]["Kolossos Charge Hits"]
	if not ChargeHits then return end
	
	Utilities.forEach(ChargeHits, function(Constraint : RigidConstraint, k : number)
		local VictimChar 		  = Constraint.Attachment1.Parent.Parent
		local VictimRoot  		  = VictimChar.PrimaryPart :: BasePart
		local VictimHum : Humanoid = VictimChar:FindFirstChildWhichIsA("Humanoid")
		Constraint:Destroy()
	
		
		Ragdolling.Ragdoll(Constraint.Attachment1.Parent.Parent, 2, false)
		Utilities:Flash(Constraint.Attachment1.Parent.Parent, FlashInfoObj["Charge Phase 2 Flash"])
		if VictimRoot then 
			VictimRoot:SetNetworkOwner(nil)
			VictimRoot.AssemblyLinearVelocity = -Plr.Character.PrimaryPart.CFrame.LookVector * 30
		end;
		
		task.delay(2, function()
			VictimHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true) 
			VictimHum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
			VictimHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		end)
		ChargeHits[k] = nil
	end)

	FireAll.FireAllWithException(Replicator, Plr, "Kolossos Charge End", Plr.Character, WallSlamSound)
end;





KolossosServerAbilities["Grab"] = function(Plr : Player)
	local Char : SharedTypes.LivingEntity = Plr.Character
	local Root : BasePart
	if Char then 
		Root = Char.HumanoidRootPart;
	end;
	if not Root then return end
	FireAll.FireAllWithException(Replicator, Plr, "Grab", Char)
	KolossosHitboxes.Grab.HitboxData.Params  = Utilities.GetOverlapParams(Char)
	KolossosHitboxes.Grab:Start(Root, 1)
end;





KolossosServerAbilities["Grab Punch"] = function(Plr : Player)
	local Char : SharedTypes.LivingEntity = Plr.Character
	if not Char then return end
	local GrabWelds : {Weld} = PlayerServData.Players[Plr.Name]["Grab Hits"]
	local VictimRoot		= GrabWelds[1]:FindFirstAncestorOfClass("Model", true).PrimaryPart :: BasePart
	print(debug.traceback("", 2))
	if not VictimRoot then return end
	local Hum : Humanoid = VictimRoot.Parent:FindFirstChildWhichIsA("Humanoid")
	if not Hum then return end
	local HasKilled = false

	--[[KillHandler.AttemptKill(Plr.Character, VictimRoot.Parent, 15, function()
		HasKilled = true
		ServerAbilities["Grab End"](Plr)
	end)]]
	
	HitRegister.Register(Plr.Character, VictimRoot.Parent, 15)
	FireAll.FireAllWithException(Replicator, Plr, "Grab Punch", Char)

	if HasKilled then return end
	Replicator:FireClient(Plr, "Blood")
	local VictimPlr  : Player? = game.Players:GetPlayerFromCharacter(VictimRoot.Parent)
	
	

	if VictimPlr then 
		Replicator:FireClient(VictimPlr, "Blood")
	end;
end;




KolossosServerAbilities["Kolossos M1"] = function(Plr : Player)
	local char = Plr.Character 
	if not char then return end
	local Root : BasePart = char.HumanoidRootPart
	if not Root then return end


	FireAll.FireAllWithException(Replicator, Plr, "Kolossos M1", char)
	KolossosHitboxes.M1.HitboxData.Params  = Utilities.GetOverlapParams(char)
	KolossosHitboxes.M1:Start(Root, 0.4)	
end;

KolossosServerAbilities["Grab End"] = function(Plr : Player, MouseHit : CFrame)
	if not PlayerServData.Players[Plr.Name] then return end
	
	local GrabHits : {BasePart} = PlayerServData.Players[Plr.Name]["Grab Hits"]
	local AttackerRoot = Plr.Character.HumanoidRootPart
	--AttackerRoot:SetNetworkOwner(Plr)

	Utilities.forEach(GrabHits, function(Holder : RigidConstraint, key : number)
		local VictimRoot : BasePart = Holder.Attachment1.Parent
		local VictimChar = VictimRoot:FindFirstAncestorOfClass("Model")
		local VictimHum  = VictimChar:FindFirstChild("Humanoid") :: Humanoid
		local VictimPlr  = Players:GetPlayerFromCharacter(VictimChar)
		
		Holder:Destroy()
		
		VictimRoot:SetNetworkOwner(nil)
		Ragdolling.Ragdoll(VictimChar, 2, false)
		
		VictimChar:SetAttribute("IFrames", true) task.delay(3, function()
			VictimChar:SetAttribute("IFrames", false)
		end)
		
		Utilities:Flash(VictimChar, FlashInfoObj["Charge Phase 2 Flash"])
	
		
		
		FireAll.FireAllWithException(Replicator, Plr, "Grab End", Plr.Character, VictimRoot)
		GrabHits[key] = nil
	end);
	PlayerServData.Players[Plr.Name]["Grab Hits"] = {}

end;

KolossosServerAbilities["Kolossos Counter"] = function(Plr : Player, Victim : SharedTypes.LivingEntity)
	Victim.HumanoidRootPart:SetNetworkOwner(nil)
	Ragdolling.Ragdoll(Victim, 4)
	task.delay(4, function()
		Victim.HumanoidRootPart:SetNetworkOwner(game.Players:GetPlayerFromCharacter(Victim))
	end)
	FireAll.FireAllWithException(Replicator, Plr, "Kolossos Counter", Plr.Character)
end;

KolossosServerAbilities["Kolossos Rock Throw"] = function(Plr : Player, Victim : SharedTypes.LivingEntity)
	Ragdolling.Ragdoll(Victim, 7)
end


KolossosServerAbilities["Kolossos Charge"] = function(Plr : Player)
	local Char = Plr.Character
	if not Char then return end
	FireAll.FireAllWithException(Replicator, Plr, "Kolossos Charge", Char)

end



KolossosServerAbilities["Kolossos Block"] = function(Plr : Player, Victim : SharedTypes.LivingEntity)
	local Char = Plr.Character
	FireAll.FireAllWithException(Replicator, Plr, "Kolossos Block", Char)
	local VictimPlr = Players:GetPlayerFromCharacter(Victim)

	if VictimPlr then 
		State:FireClient(VictimPlr, "Idle")
	end
end



return KolossosServerAbilities
