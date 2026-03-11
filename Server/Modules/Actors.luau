--!strict

local Actors = {
	["CurrentActors"] = {};
}


local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService	    = game:GetService("RunService")

local Shared		    = ReplicatedStorage.Shared

---TODO: Used to yield on the server lmao.
local Remotes   = Shared.Remotes
local Assets    = Shared.Assets


---Assets
local ActorsFolder = Assets.Actors
local Replicator   = Shared.Remotes.Replicator


local SharedTypes = require(Shared.SharedTypes)



---literally just returns a new string constant with s removed at the end.
---used for uhh like removing the s at the end of the actor's folder name like Survivors -> Survivor
--@return string
local function _formatchartype(str	: CharacterTypeWithAnS) : SharedTypes.ChararacterType
	if str == "Executioners" or str == "Survivors" then 
		return str;
	end;
	return ("%*s"):format(str) :: SharedTypes.ChararacterType
end;


--[[
	Returns the actor of the given Player.
	@param Plr - A given Player.
]]
function Actors.GetActorFromPlayer(Plr : Player) : ServerActor
	return Actors.CurrentActors[Plr] :: ServerActor;	
end;

if RunService:IsServer() then 
	Remotes.ActorHandler.OnServerEvent:Connect(function(_: Player, TargetPlayer : Player, Name: string, Type: CharacterTypeWithAnS)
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
	return (self.Type == characterType) :: (boolean)
end;



function Actors.Destroy(self : any, Player: Player)
	if Player and Actors.CurrentActors[Player] then
		Remotes.ActorHandler:FireAllClients("ActorRemoved", Actors.CurrentActors[Player])
		Actors.CurrentActors[Player] = nil
	end;
end;


function Actors:Create(Player: Player, Name: string, Type : CharacterTypeWithAnS)
	---Safety checks
	if not Player then
		return;
	end;
	local OldCharacter 		 = Player.Character;
	local OldHumanoid  		 = OldCharacter and OldCharacter:FindFirstChildWhichIsA("Humanoid")
	local OldRoot	  : BasePart = (OldCharacter and OldCharacter.PrimaryPart)	:: BasePart
	

	if OldHumanoid and OldHumanoid.Health > 0 and not Actors.CurrentActors[Player] then
		---TODO : Metatable might be useless, gotta look this over later.
		local NewActor : ServerActor = setmetatable({
			["Cooldowns"]= {};
			["Cache"]	 = {};
			["IsA"] 	 = Actors.IsA;
			["Destroy"]  = Actors.Destroy;
			["Is"]		 = Actors.Is
		}, Actors)
		
		Type = Type or ActorsFolder:FindFirstChild(Name, true).Parent.Name
		NewActor.Player = Player
		NewActor.Name = Name
		NewActor.Type = Type 
		local ActorTypeFolder = ActorsFolder:FindFirstChild(_formatchartype(NewActor.Type :: "Executioners" | "Survivors"))
		if not ActorTypeFolder then
			print(debug.traceback(`Actor creation error, {Name} is not a member of an actor type folder (Survivors/Executioners)`, 2))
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
		
		
		---Setting humanoid properties
		local CharacterStats = NewActor.Data and NewActor.Data.Stats
		
		if CharacterStats then
		---TODO : why is this so ugly.
			Humanoid.MaxHealth = CharacterStats.Health	    or Humanoid.MaxHealth
			Humanoid.WalkSpeed = CharacterStats.Speed       or Humanoid.WalkSpeed
			Humanoid.JumpPower = CharacterStats.JumpPower   or Humanoid.JumpPower
			Humanoid.Health    = Humanoid.MaxHealth
			Humanoid.UseJumpPower = true
		end
		---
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

type CharacterTypeWithAnS = "Survivors" | "Executioners"

return Actors