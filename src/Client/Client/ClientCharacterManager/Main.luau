--!strict

--[[
	𝕒𝕝𝕒𝕟 𝕨𝕙𝕒𝕥 𝕥𝕙𝕖 𝕗𝕦𝕔𝕜 𝕒𝕣𝕖 𝕨𝕖 𝕘𝕠𝕚𝕟𝕘 𝕥𝕠 𝕕𝕠.
	
	The class for handling the client's character.
	author: bread
]]


type CharacterClassObject = (setmetatable<{}, {
		__index : MainCharacterClass
}>)

type ConnectionDict<T = number> = {[T] : RBXScriptConnection}

type CharacterConnectionHolder = {
	_connections : ConnectionDict<string>;
	Destroy 	 : (self : CharacterConnectionHolder) -> ()
};

---Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
---local Players			= game:GetService('Players')


local Shared 			= ReplicatedStorage.Shared
local Packages			= Shared.Packages
local MotionHandlers	= Shared.ClientSystems.Character.MotionHandlers

local Types		     = require("../ClientCharacterManager/ClientCharacterTypes")
local CharacterData  = require(script.Parent.Dependencies["ClientCharacter.CharacterData"]) :: {[Types.CharacterType] : {[Types.CharacterName] : any}}
local JanitorModule  = require(Packages.Janitor) 
local Statemachine   = require(Packages.StateMachine.StateMachine)
local SharedTypes	 = require(Shared.Types)
local SoundUtilities = require(Shared.Utilities.SoundUtilities)
local BetterAnimate  = require(MotionHandlers.BetterAnimate.BetterAnimate)
---local MovementHandler = require(MotionHandlers.BaseMovement.BaseMovement)

---Misc configurations
const INITIAL_STATE = `Idle`



local MainCharacterClass = {
	Camera	  		 = (workspace.CurrentCamera) :: Camera,
	Character 		 = (nil :: any) :: Model,
	Humanoid		 = (nil :: any) :: Humanoid,
	HumanoidRootPart = (nil :: any) :: BasePart,
	StateMachine     = (nil :: any) :: SharedTypes.StateMachine<string>,
	AnimationTracks  = (nil :: any) :: BetterAnimate.AnimationTracks<>,
	_janitor   = JanitorModule.new()
};


--- Disconnects the CharacterConnectionHolder's connections.
local function _disconnectConnections(self : CharacterConnectionHolder) : ()
	for _, Connection in self._connections do 
		Connection:Disconnect()
	end;
end;

--[[
	Method to set up the character events that are constant across a certain type.
	For example, survivors will always be able to roll.
	@within MainCharacterClass
	@param self MainCharacterClass
]]
function MainCharacterClass.SetupCharConnections(self : MainCharacterClass, CharacterName : Types.CharacterName, CharacterType : Types.CharacterType) : (CharacterConnectionHolder)
	--- events n such	
	local _connections : ConnectionDict<string> = {};
	
	return {
		_connections = _connections;
		Destroy 	 = _disconnectConnections;
	};
end;



--[[
	Effectively acts as old actor system's create() function.
	@within MainCharacterClass
	@param Player Player   	   - The Player.
	@param NextActor ActorInfo - The next actor(character) to switch to.
]]
function MainCharacterClass.new(Player : Player, NextActor : Types.ActorInfo) : (CharacterClassObject)
	local self : CharacterClassObject = setmetatable({}, {__index = MainCharacterClass, 
		__call = function(_self : CharacterClassObject, ...)
			---local AbilityName = (...)
			
		end,
		
	});
	local CharacterName : Types.CharacterName   = NextActor.Name
	local Janitor 		: JanitorModule.Janitor = self._janitor
	

	---Referencing character instances
	
	local Char : Model		 	 = Player.Character :: Model
	---lets set it before we yield the
	---current thread, so it can still safely be accessed from anywhere.
	MainCharacterClass.Character = Char :: Model
	local Humanoid : Humanoid 	 = Char:WaitForChild("Humanoid", 3) 		:: Humanoid 
	local Cam					 = workspace.CurrentCamera :: Camera
	local Animator : Animator	 = Humanoid:WaitForChild("Animator", 3) 	:: Animator
	local Root	   : BasePart	 = Char:WaitForChild("HumanoidRootPart", 3) :: BasePart
	

	---Folders/instances
	
	local ActorTypeFolder : Folder = Shared.Characters:FindFirstChild(NextActor.Type) :: Folder
	local ActorFolder : Folder = ActorTypeFolder:FindFirstChild(NextActor.Name) :: Folder
	local Animations  : Folder = ActorFolder:FindFirstChild("Animations") :: Folder
	local Sounds	  : Folder = ActorFolder:FindFirstChild("Sounds") 	  :: Folder
	
	---Creating objects & loading animations/modules
	local ActorData			   = CharacterData[NextActor.Type][CharacterName] :: {[any] : any, GetStates : () -> any}
	local Tracks			   = BetterAnimate.LoadAnimations(Animator, Animations)
	local MovementTracks	   = Tracks.Movement
	local Statemachine = Statemachine.new()
	
	if ActorData.GetStates then 
		Statemachine:CreateStates(ActorData.GetStates(), INITIAL_STATE)
	else 
		Statemachine:CreateStates(CharacterData.Executioner, INITIAL_STATE)
	end;
	
	---Setting table references
	MainCharacterClass.StateMachine = Statemachine :: SharedTypes.StateMachine<string>
	MainCharacterClass.Humanoid 	= Humanoid
	MainCharacterClass.HumanoidRootPart = Root
	MainCharacterClass.Camera			= Cam 
	MainCharacterClass.AnimationTracks	= Tracks :: BetterAnimate.AnimationTracks<>
	Cam.CameraSubject = Humanoid
	
	if NextActor.OnSwitchSound then 
		---TODO: iirc i only did this to silence the unused variable linter warning
		SoundUtilities.PlaySound(Root, NextActor.OnSwitchSound, true);
	end;

	---Now lets initialize the animations
	BetterAnimate.new(Char, MovementTracks :: any)
	
	---TODO:KOLOSSOS_TESTING_ZONE_TO_BE_REMOVED.
	---TBR: Statemachine:CreateStates({{Name = "Idle", Enter = function() return true end}}, "Idle")
	Tracks.Movement.Walk.Priority = Enum.AnimationPriority.Movement
	Tracks.Movement.Idle.Priority = Enum.AnimationPriority.Idle

	--[[TBR: MovementHandler.SprintHandler(Statemachine :: SharedTypes.StateMachine<string>, Char, {Run = Tracks.Movement.Run}, Sounds.Movement.Step, {Stats = {Speed = Humanoid.WalkSpeed, SprintSpeed = 50}})
	Tracks.Movement.Walk:GetMarkerReachedSignal("step"):Connect(function()
		if not Tracks.Movement.Run.IsPlaying then
			SoundUtilities.PlaySound(Root, Sounds.Movement.Step, true)
		end;
	end)]]
	
	
	--[[Tracks.Movement.Idle:GetMarkerReachedSignal("step"):Connect(function()
		SoundUtilities.PlaySound(Root, Sounds.Movement.IdleTap, true)
	end)
	
	Humanoid.Jumping:Connect(function()
		SoundUtilities.PlaySound(Root, Sounds.Movement.Jump, true)
	end)]]

	---TODO:TBR_THIS_IS_ONLY_FOR_KOLOSSOS
	BetterAnimate:SetSpeed(0.5)
	BetterAnimate:SetScale(20)
	local _characterEvents = (Janitor:Add(MainCharacterClass:SetupCharConnections(CharacterName, NextActor.Type))) 
	
	return (self) :: (CharacterClassObject);
end;



--[[
	Destroys connections and whatnot of the current actor.
	@within MainCharacterClass
	@param self MainCharacterClass
]]
function MainCharacterClass.Destroy(self : MainCharacterClass)
	self._janitor:Cleanup()
end;


export type MainCharacterClass = typeof(MainCharacterClass)

--[[
	DEPRECATED/UNUSED :
	@within MainCharacterClass
	@private
	
	Creates the velocity controllers for 
	the character.
	
function MainCharacterClass._createVelocityController(self : MainCharacterClass)
	if not self.Character then 
		warn(debug.traceback(`No character found when attempting to create velocities ::`))
	end;
	local Velocity = Instance.new("LinearVelocity")
	
end;
]]


return MainCharacterClass