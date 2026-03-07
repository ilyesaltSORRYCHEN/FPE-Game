local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Shared			  = ReplicatedStorage.Shared
local Server			  = ServerScriptService.Server

local ActionRemote    = Shared.Remotes.Action
local Replicator	  = Shared.Remotes.Replicator
local State	  		  = Shared.Remotes.State


local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)
--local KillHandler	  = require(game.ServerScriptService.Modules.KillHandler)
local FlashInfoObj	  = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes	  = require(Shared.SharedTypes)
local ActorService	  = require(ServerScriptService.Server.Modules.Actors)
local SoundUtils	  = CharacterServices.SoundUtilities
local Utilities		  = CharacterServices.Utilities

local FireAll		  = require(Server.Modules.Utilities.FireAll)
local PlayerServData  = require(Server.Modules.ServerPlayerHandler)
local Ragdolling	  = require(Server.Modules.Utilities.TimedRagdolls)

local Exes			  = script.Parent.Characters.Executioner
local Survivors		  = script.Parent.Characters.Survivor


local GameCharacters = {
	["Kolossos"] = require(Exes.Kolossos);
	["2011x"]    = require(Exes["2011x"]);
	["Shadow"]   = require(Survivors.Shadow);
	["Sonic"]   = require(Survivors.Sonic);
	["Knuckles"]   = require(Survivors.Knuckles);
	["Eggman"]   = require(Survivors.Eggman);
};


local Make			  = Utilities.Make



local ServerAbilities = {}


ServerAbilities["Footstep"] = function(Plr : Player, FootstepSound : Sound)
	FireAll.FireAllWithException(Replicator, Plr, "Footstep", Plr.Character.PrimaryPart, FootstepSound)
end



ServerAbilities["Exe Stun"] = function(Plr : Player)
	local Actor = ActorService.GetActorFromPlayer(Plr)
	local StunSounds  = Actor.Folder.Sounds.Stuns
	if StunSounds then 
		FireAll.FireAllWithException(Replicator, Plr, "Exe Stun", Plr.Character, StunSounds)
	end
end


ServerAbilities["Emote"] = function(Plr : Player, EmoteName : string, EmoteSound : Sound)
	local Root : BasePart? = Plr.Character.PrimaryPart
	local EmoteSong : Sound = SoundUtils.PlaySound(Root,
		EmoteSound)
	EmoteSong.Name = EmoteName
	EmoteSong:Play()
end



ServerAbilities["Emote End"] = function(Plr : Player, EmoteName : string)
	local Root : BasePart? = Plr.Character.PrimaryPart
	local EmoteSong = Root:FindFirstChild(EmoteName)
	EmoteSong:Stop()
end




ActionRemote.OnServerEvent:Connect(function(Plr : Player, AbilityName : string, ...)
	local Actor : SharedTypes.ServerActor = ActorService.GetActorFromPlayer(Plr) :: SharedTypes.ServerActor
	if GameCharacters[Actor.Name] and GameCharacters[Actor.Name][AbilityName] then 
		GameCharacters[Actor.Name][AbilityName](Plr, ...)
		return;
	end;

	local ActorAbility = Actor and ServerAbilities[Actor.Name] or nil

	if ActorAbility and ActorAbility[AbilityName] then
		ActorAbility[AbilityName](Plr, ...)
		return;
	end;
	
	local GeneralAction = ServerAbilities[AbilityName]
	if GeneralAction then 
		GeneralAction(Plr, ...)
		return;
	end;
	
	Plr:Kick(`Action does not exist.`)
end)

return ServerAbilities
