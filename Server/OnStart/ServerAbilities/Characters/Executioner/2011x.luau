local XAbilities = {}


local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Shared			= ReplicatedStorage.Shared
local Server			= ServerScriptService.Server

local ActionRemote    = Shared.Remotes.Action
local Replicator	  = Shared.Remotes.Replicator
local State	  		  = Shared.Remotes.State
local Hitboxes		  = script.Parent.Parent.Hitboxes

local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)


--local KillHandler	  = require(game.ServerScriptService.Modules.KillHandler)
local FlashInfoObj	  = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes	  = require(Shared.SharedTypes)
local Utilities		  = CharacterServices.Utilities
local AbilityUtils    = CharacterServices.AbilityUtilities

local FireAll		  = require(Server.Modules.Utilities.FireAll)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)
local Ragdolling	  = require(Server.Modules.Utilities.TimedRagdolls)

--Hitboxes
local XHitboxes = require(Hitboxes._2011xhitboxes)

local XSounds		 = Shared.Assets.Actors.Executioners["2011x"].Sounds

local Make			  = Utilities.Make

XAbilities["2011x Charge Hit"] = function(Plr : Player, Victim : SharedTypes.LivingEntity)
	if not PlayerServData.Players[Plr.Name]["2011x Charge Hits"] then 
		PlayerServData.Players[Plr.Name]["2011x Charge Hits"] = {}
	end

	local VictimPlr 	 : Player 	= game.Players:GetPlayerFromCharacter(Victim)
	local VictimHumanoid : Humanoid = Victim.Humanoid
	local VictimRoot	 : BasePart = Victim.HumanoidRootPart
	--KillHandler.AttemptKill(Plr.Character, VictimRoot.Parent, 15)
	VictimHumanoid.Health -= 15
	--ChargeNetworkingX(Plr.Character.Folder.LeftHand, Victim.HumanoidRootPart)
	FireAll.FireAllWithException(Replicator, Plr, "2011x Charge Hit", Plr.Character, Victim.HumanoidRootPart)
	table.insert(PlayerServData.Players[Plr.Name]["2011x Charge Hits"], AbilityUtils.KeepCharacterConstrained(nil, Victim, CFrame.new(0.5, 0, 0)))
	
	Replicator:FireClient(Plr, "Blood")
	if VictimPlr then 
		Replicator:FireClient(VictimPlr, "Blood")
	end

end

XAbilities["Charge Startup"] = function(Plr : Player)
	FireAll.FireAllWithException(Replicator, Plr, "2011x Charge Startup", Plr.Character,XSounds.Charge["Charge Startup"])
end;

XAbilities["2011x Charge End"] = function(Plr : Player, Victims : {SharedTypes.LivingEntity})

end

XAbilities["2011x M1"] = function(Plr : Player)
	local char = Plr.Character 
	if not char then return end
	local Root : BasePart = char.HumanoidRootPart
	if not Root then return end

	FireAll.FireAllWithException(Replicator, Plr, "2011x M1", char)
	XHitboxes.M1.HitboxData.Params  = Utilities.GetOverlapParams(char)
	XHitboxes.M1:Start(Root, 0.2)
end

XAbilities["2011x Invis"] = function(Plr: Player, InvisAmn)
	local char = Plr.Character 
	if not char then return end
	local Root : BasePart = char.HumanoidRootPart
	if not Root then return end
	
	FireAll.FireAllWithException(Replicator, Plr, "2011x Invis", char)
end

return XAbilities