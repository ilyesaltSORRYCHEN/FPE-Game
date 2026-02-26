--!nocheck

local Actors = {
	["CurrentActors"] = {};
}

local CharacterStats = {
	["Survivor"] = {
		["Health"] = 100;
		["Speed"] = 10;
		["SprintSpeed"] = 32;
		["JumpPower"] = 55;
		["AnimTransition"] = {
			["Fade"] = 0.3;
			["Speed"] = 1;
		};
	};
	["Executioner"] = {
		["Health"] = 1.797693e308;
		["Speed"] = 10;
		["SprintSpeed"] = 36;
		["JumpPower"] = 65;
		["AnimTransition"] = {
			["Fade"] = 0.3;
			["Speed"] = 1;
		};
	};
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService	    = game:GetService("RunService")

local Shared		    = ReplicatedStorage.Shared

local Libraries = Shared:WaitForChild("Libraries")
local Remotes   = Shared:WaitForChild("Remotes")
local Assets    = Shared:WaitForChild("Assets")

local ActorsFolder = Assets:WaitForChild("Actors")
local Sounds = Assets:WaitForChild("Sounds")
local Components = ActorsFolder:WaitForChild("Components")

local SharedTypes = require(Shared.SharedTypes)
local Replicator  = Shared.Remotes.Replicator

--[[
	Returns the actor of the given Player.
	@param Plr - A given Player.
]]
function Actors.GetActorFromPlayer(Plr : Player) : SharedTypes.Actor
	return Actors.CurrentActors[Plr] :: SharedTypes.Actor;	
end


function Actors:Create(Player: Player, Name: string, Type: string)
	local Util = require(Libraries.Utilities)
	
	if Player and Player.Character and Player.Character.Humanoid.Health > 0 and not Actors.CurrentActors[Player] then
		local NewActor = setmetatable({
			["Cooldowns"] = {};
			["Cache"] = {};
		}, Actors)
		
		NewActor.Player = Player
		NewActor.Name = Name
		NewActor.Type = Type
		NewActor.Folder = ActorsFolder[("%*s"):format(Type)][Name]
		
		
		if NewActor.Folder.Modules:FindFirstChild("Data") then
			NewActor.Data = Util:CopyTable(require(NewActor.Folder.Modules.Data))
		else
			NewActor.Data = nil
		end
		
		local NewRig = NewActor.Folder:FindFirstChild("Rig"):Clone() :: Model
		local Humanoid = NewRig:WaitForChild("Humanoid") :: Humanoid
		NewRig.Name = Name
		
		NewActor.Rig = NewRig
		
		local OldCharacter = Player.Character
		local OldCharacterPosition = Player.Character.PrimaryPart.Position
		
		if OldCharacter then
			OldCharacter:Destroy()
		end
		
		for i, Stat in pairs(CharacterStats[Type]) do
			if not NewActor.Data.Stats then
				NewActor.Data.Stats = {}
			end
			if not NewActor.Data.Stats[i] then
				NewActor.Data.Stats[i] = Stat
			end
		end
		
		Player.Character = NewActor.Rig
		NewRig.PrimaryPart.Position = OldCharacterPosition
		NewRig.Parent = workspace.Players[("%*s"):format(Type)]
		
		if NewActor.Type == "Executioner" then 
			if RunService:IsServer() then 
				local FireAll = require(game.ServerScriptService.Server.Modules.Utilities.FireAll)
				local ChaseOst = NewActor.Folder.Sounds.ChaseOsts:FindFirstChildWhichIsA("Sound") :: Sound
				FireAll.FireAllWithException(Replicator, Player, "Start Tracking Chase Ost", Player.Character, ChaseOst, ChaseOst:GetAttribute("StartTimePosition"))
			end
		end
		
		Humanoid.MaxHealth = NewActor.Data.Stats.Health
		Humanoid.Health = Humanoid.MaxHealth
		Humanoid.WalkSpeed = NewActor.Data.Stats.Speed
		Humanoid.UseJumpPower = true
		Humanoid.JumpPower = NewActor.Data.Stats.JumpPower
		
		local NewActorCopy = Util:CopyTable(NewActor)
		Remotes.ActorHandler:FireAllClients("ActorAdded", NewActorCopy)
		
		Actors.CurrentActors[Player] = NewActor
	end
end

function Actors:Destroy(Player: Player)
	if Player and Actors.CurrentActors[Player] then
		Actors.CurrentActors[Player] = nil
	end
end

return Actors