local ShadowAbilities = {}

local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Server			  = ServerScriptService.Server
local Shared			  = ReplicatedStorage.Shared

local ActionRemote    = Shared.Remotes.Action
local Replicator	  = Shared.Remotes.Replicator
local State	  		  = Shared.Remotes.State
local Hitboxes		  = script.Parent.Parent.Hitboxes
local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)

--local KillHandler	  = require(game.ServerScriptService.Modules.KillHandler)
local SharedTypes	  = require(Shared.SharedTypes)
local Utilities		  = CharacterServices.Utilities
local FireAll		  = require(Server.Modules.Utilities.FireAll)


--Character Hitboxes

local Shadow = require(Hitboxes._shadowhitboxes)


local Make			  = Utilities.Make

ShadowAbilities["Chaos Snap Start"] = function(Plr : Player)
	FireAll.FireAllWithException(Replicator, Plr, "Chaos Snap Start", Plr.Character, ReplicatedStorage.Assets.Actors.Survivors.Shadow.Vfx.Kick)
end

ShadowAbilities["Shadow Shot"] = function(Plr : Player, VictimExe : SharedTypes.LivingEntity)
	State:FireClient(Players:GetPlayerFromCharacter(VictimExe), "Stunned", {StunDuration = 1.25, StunName = "Shadow Bullet", ForceStun = true}, Shadow.HumanoidRootPart)
end

ShadowAbilities["Chaos Control"] = function(Plr : Player, VictimExe : SharedTypes.LivingEntity)
	local Char = Plr.Character
	if not Char then return end 
	local Root : BasePart = Char.PrimaryPart
	if not Root then return end
	local VictimRoot = VictimExe and VictimExe.HumanoidRootPart
	if not VictimRoot then return end
	Root.CFrame = VictimRoot.CFrame * CFrame.new(0, 2, 2)
	Shadow.ChaosControl:Start(Root, 2)
end

return ShadowAbilities