--!strict

local Actors = {
	["CurrentActors"] = {};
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
local Util = require(Shared.Utilities.Utilities)

local Replicator  = Shared.Remotes.Replicator

--[[
	Returns the actor of the given Player.
	@param Plr - A given Player.
]]
function Actors.GetActorFromPlayer(Plr : Player) : ServerActor
	return Actors.CurrentActors[Plr] :: ServerActor;	
end;

if RunService:IsServer() then 
	Remotes.ActorHandler.OnServerEvent:Connect(function(_: Player, TargetPlayer : Player, Name: string, Type: string)
		if Actors.CurrentActors[TargetPlayer] then 
			Actors:Destroy(TargetPlayer)
		end;
		Actors:Create(TargetPlayer, Name, Type)
	end)
end;


function Actors.Is(self : SharedTypes.ServerActor, CharacterName : SharedTypes.CharacterName) : (boolean)
	return (self.Name == CharacterName) :: (boolean)
end;

--[[
	returns whether a given actor is Executioner or Survivor.
	@param characterType - The character type, defaults to survivor
]]
function Actors.IsA(self : SharedTypes.ServerActor, characterType : "Executioner" | "Survivor") : (boolean)
	return (self.Name == characterType) :: (boolean)
end;



function Actors.Destroy(self : any, Player: Player)
	if Player and Actors.CurrentActors[Player] then
		Remotes.ActorHandler:FireAllClients("ActorRemoved", Actors.CurrentActors[Player])
		Actors.CurrentActors[Player] = nil
	end;
end;

---literally just returns a new string constant with s removed at the end.
---used for uhh like removing the s at the end of the actor's folder name like Survivors -> Survivor
--@return string
local function _formatchartype(str	: "Executioners" | "Survivors") : SharedTypes.ChararacterType
	return ("%*s"):format(str) :: SharedTypes.ChararacterType
end;


function Actors:Create(Player: Player, Name: string, Type: "Executioners" | "Survivors")
	---Safety checks
	if not Player then
		return;
	end;
	local OldCharacter 		 = Player.Character;
	local OldHumanoid  		 = OldCharacter and OldCharacter:FindFirstChildWhichIsA("Humanoid")
	local OldRoot	  : BasePart = (OldCharacter and OldCharacter.PrimaryPart)	:: BasePart
	

	if OldHumanoid and OldHumanoid.Health > 0 and not Actors.CurrentActors[Player] then
		local NewActor : ServerActor = setmetatable({
			["Cooldowns"]= {};
			["Cache"]	 = {};
			["IsA"] 	 = Actors.IsA;
			["Destroy"]  = Actors.Destroy;
			["Is"]		 = Actors.Is
		}, Actors)
		
		NewActor.Player = Player
		NewActor.Name = Name
		NewActor.Type = Type
		
		local ActorTypeFolder = ActorsFolder:FindFirstChild(_formatchartype(Type :: "Executioners" | "Survivors"))
		if not ActorTypeFolder then
			print(debug.traceback(`Rare actor creation error, {Name} is not a member of an actor type folder (Survivors/Executioners)`, 2))
			return;
		end;
		
		
		NewActor.Folder = ActorTypeFolder:FindFirstChild(Name) :: Folder
		
		local CharacterFolder = NewActor.Folder
		if not CharacterFolder then 
			print(debug.traceback(`Actor creation error, no character folder for {Name} in (Survivors/Executioners)`, 2))
			return;
		end;

		local CharacterModules : Folder = CharacterFolder:FindFirstChild('Modules') :: Folder
		
		local CharacterDataModule = CharacterModules:FindFirstChild(`{NewActor.Name}Data`)

		if CharacterDataModule then
			---TODO : This used to copy the table, but why..? that just adds more load to the server.
			---we only use data module serversided to validate stuff.
			NewActor.Data = require(CharacterDataModule) :: any
		end;
		
		---Changing character.
		local DefaultRig : Model = CharacterFolder:FindFirstChild("Rig") :: Model
		local NewRig   = DefaultRig:Clone() :: Model
		local Humanoid = NewRig:WaitForChild("Humanoid") :: Humanoid
		NewRig.Name = Name
		NewActor.Rig = NewRig

		local OldCharacterPosition = OldRoot.Position
		
		if OldCharacter then
			OldCharacter:Destroy()
		end;
	
		Player.Character = NewActor.Rig
		NewRig.PrimaryPart.Position = OldCharacterPosition
		NewRig.Parent = workspace.Players:FindFirstChild(_formatchartype(Type))
		
		--[[ TODO: Needs to be changed.
		if NewActor.Type == "Executioner" then 
			if RunService:IsServer() then 
				local FireAll = require(game.ServerScriptService.Server.Modules.Utilities.FireAll)
				local ChaseOst = NewActor.Folder.Sounds.ChaseOsts:FindFirstChildWhichIsA("Sound") :: Sound
				FireAll.FireAllWithException(Replicator, Player, "Start Tracking Chase Ost", Player.Character, ChaseOst, ChaseOst:GetAttribute("StartTimePosition"))
			end;
		end;]]
		
		
		---Setting humanoid properties
		local CharacterStats = NewActor.Data.Stats
		
		
		Humanoid.MaxHealth = CharacterStats.Health	    or Humanoid.MaxHealth
		Humanoid.WalkSpeed = CharacterStats.Speed       or Humanoid.WalkSpeed
		Humanoid.JumpPower = CharacterStats.JumpPower   or Humanoid.JumpPower
		Humanoid.Health    = Humanoid.MaxHealth
		Humanoid.UseJumpPower = true
		
		Remotes.ActorHandler:FireClient(Player, "ActorAdded", NewActor)
		
		Actors.CurrentActors[Player] = NewActor
	end;
end;

type IsMethod = (self : ServerActor, characterName : SharedTypes.CharacterName) -> (boolean)
type IsAMethod = (self : ServerActor, characterType : SharedTypes.ChararacterType) -> (boolean)

export type  ServerActor<CharType = SharedTypes.ChararacterType> = {
	Name : string,
	Rig  : Model,
	Type : CharType,
	Data : any,
	Player : Player,
	Folder : any,
	IsA    : IsAMethod;
	Is     : IsMethod
}


return Actors