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
local RunService = game:GetService("RunService")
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
local Utilities 	 = require(Shared.Utilities.Utilities)
local SoundUtilities = require(Shared.Utilities.SoundUtilities)

local BetterAnimate  = require(MotionHandlers.BetterAnimate.BetterAnimate)
local MovementHandler = require(MotionHandlers.BaseMovement.BaseMovement)
local KeybindHandler  = require(script.Parent.Parent.KeybindHandler.KeybindHandler)

---Misc configurations
const INITIAL_STATE  = `Idle`
const DEFAULT_STATES = require("./Dependencies/ClientCharacter.DefaultStates")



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
		__call = function(_self : CharacterClassObject, abilityName : string)
			---technically using the varargs here performs worse 
			---since the compiler uses more instructions to prepare them, and we're only gonna use 
			---the first argument anyways 
			CharacterData[NextActor.Type][NextActor.Name]:UseAbility(MainCharacterClass, abilityName);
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
	local Animator : Animator	 = Humanoid:WaitForChild("Animator", 3) 	:: Animator
	local Root	   : BasePart	 = Char:WaitForChild("HumanoidRootPart", 3) :: BasePart
	local Cam					 = workspace.CurrentCamera :: Camera


	---Folders/instances
	local ActorTypeFolder : Folder = Shared.Characters:FindFirstChild(NextActor.Type) :: Folder
	local ActorFolder : Folder = ActorTypeFolder:FindFirstChild(NextActor.Name) :: Folder
	local Animations  : Folder = ActorFolder:FindFirstChild("Animations") :: Folder
	local Sounds	  : Folder = ActorFolder:FindFirstChild("Sounds") 	  :: Folder
	
	local ActorDependencies : Folder = ActorFolder:FindFirstChild("Dependencies") :: Folder
	
	local ActorConfig : {} = require(ActorDependencies:FindFirstChild(`{NextActor.Name}.Config`))

	---Creating objects & loading animations/modules
	local ActorInit			   = CharacterData[NextActor.Type][CharacterName] :: {[any] : any, GetStates : () -> any}
	local Tracks			   = BetterAnimate.LoadAnimations(Animator, Animations)
	local MovementTracks	   = Tracks.Movement 
	local Statemachine = Statemachine.new()
	
	---Passing states to the machine
	if ActorInit.GetStates then 
		Statemachine:CreateStates(ActorInit.GetStates(), INITIAL_STATE)
	else 
		Statemachine:CreateStates(DEFAULT_STATES.RefreshStates(Statemachine :: SharedTypes.StateMachine<"Idle" | "Ability">, Char :: Model, MovementTracks :: {[any] : any}) :: any, INITIAL_STATE)
	end;
	
	
	Janitor:Add(RunService.RenderStepped:Connect(function()
		Statemachine:Update() 
	end))

	--[[
		Calls the UseAbility method 
	]]
	local function OnKeybindPressed(abilityName : string)
		ActorInit:UseAbility(MainCharacterClass, abilityName);
	end;

	---inputs for abilities.
	local InputTrackObjects : {KeybindHandler.InputHandlerObject<>} = {}
	
	for _, AbilityName : string in ActorInit:GetAbilities() do 
		table.insert(InputTrackObjects, {Value = AbilityName, OnTriggered = OnKeybindPressed} :: KeybindHandler.InputHandlerObject<>)
	end;

	KeybindHandler.TrackInputs(InputTrackObjects)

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
	local BetterAnimate = BetterAnimate.new(Char, MovementTracks :: any)
	MainCharacterClass.Animate = BetterAnimate
	
	
	local ActorConnections = ActorInit:Init(MainCharacterClass, Tracks)
	Tracks.Movement.Walk.Priority = Enum.AnimationPriority.Movement
	Tracks.Movement.Idle.Priority = Enum.AnimationPriority.Idle

	
	
	local MovementSounds = Sounds:FindFirstChild("Movement") :: any
	
	MovementHandler.SprintHandler(Statemachine :: SharedTypes.StateMachine<"Idle" | "Ability">, Char, {
		Run = MovementTracks.Run :: AnimationTrack}, MovementSounds.Step, {
		Stats = {
			Speed = ActorConfig.BASE_SPEED or Humanoid.WalkSpeed;
			SprintSpeed = ActorConfig.SPRINT_SPEED or 50;
			AnimationSpeed = type(ActorConfig.ANIMATION_SPEED) == "table" and ActorConfig.ANIMATION_SPEED.RUN or ActorConfig.ANIMATION_SPEED or 1;
		}
	})
	
	Tracks.Movement.Walk:GetMarkerReachedSignal("step"):Connect(function()
		if not MovementTracks.Run.IsPlaying and not Statemachine:IsState("Ability") then
			SoundUtilities.PlaySound(Root, MovementSounds.Step, true)
		end;
	end)


	--[[Tracks.Movement.Idle:GetMarkerReachedSignal("step"):Connect(function()
		SoundUtilities.PlaySound(Root, MovementSounds.IdleTap, true)
	end)]]
	
	Humanoid.Jumping:Connect(function()
		SoundUtilities.PlaySound(Root, MovementSounds.Jump, true)
	end)
	
	local _characterEvents = (Janitor:Add(MainCharacterClass:SetupCharConnections(CharacterName, NextActor.Type))) 
	
	Player.CharacterRemoving:Connect(function()
		Utilities.DisconnectConnections(ActorConnections)
		return
	end)
	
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