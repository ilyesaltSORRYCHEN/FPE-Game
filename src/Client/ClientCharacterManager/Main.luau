--!strict

--[[
	𝕒𝕝𝕒𝕟 𝕨𝕙𝕒𝕥 𝕥𝕙𝕖 𝕗𝕦𝕔𝕜 𝕒𝕣𝕖 𝕨𝕖 𝕘𝕠𝕚𝕟𝕘 𝕥𝕠 𝕕𝕠.
	
	The class for handling the client's character.
	author: bread
]]




type ConnectionDict<T = number> = {[T] : RBXScriptConnection}

type CharacterConnectionHolder = {
	_connections : ConnectionDict<string>;
	Destroy 	 : (self : CharacterConnectionHolder) -> ()
};

---Services
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
---local Players			= game:GetService('Players')


local Shared 			= ReplicatedStorage.Shared
local Packages			= Shared.Packages
local MotionHandlers	= Shared.ClientSystems.MotionHandlers


local Manager = script.Parent
local Client = Manager.Parent
local Dependencies = Manager.Dependencies

local UserInterface	= Client.UserInterface


local BaseNetwork = require(ReplicatedStorage.Shared.BaseNetwork)
local Holder = require(ReplicatedStorage.Shared.Packages.Chrono.Shared.Holder)
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local MultiplierService = require(ReplicatedStorage.Shared.Services.MultiplierService.MultiplierService)

local InGameUI = require(UserInterface.InGame.Init)
local Settings = require(UserInterface.Settings.Init)


local Types		     = require("../ClientCharacterManager/ClientCharacterTypes")
local CharacterData  = require(Dependencies.CharacterData) :: {[Types.CharacterType] : {[Types.CharacterName] : any}}
local RollModule = require(Dependencies.RollModule)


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
const INITIAL_KEYBIND_CONTEXT = `Abilities`
const DEFAULT_STATES = require(Shared.Characters.DefaultStates)

local MainClass = {}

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
function MainClass.SetupCharConnections()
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
function MainClass.new(Player : Player, NextActor : Types.ActorInfo)
	
	local CharacterName : Types.CharacterName   = NextActor.Name
	local Janitor 		: JanitorModule.Janitor = Janitor.new()

	local CharacterObject = {}

	CharacterObject.Camera = workspace.CurrentCamera
	CharacterObject._janitor = Janitor

	---Referencing character instances

	local Character : Model		 	 = Player.Character :: Model
	---lets set it before we yield the
	---current thread, so it can still safely be accessed from anywhere.
	CharacterObject.Character = Character :: Model
	
	local Humanoid : Humanoid 	 = Character:WaitForChild("Humanoid", 3) 		:: Humanoid 
	local Animator : Animator	 = Humanoid:WaitForChild("Animator", 3) 	:: Animator
	local Root	   : BasePart	 = Character:WaitForChild("HumanoidRootPart", 3) :: BasePart
	local Cam					 = workspace.CurrentCamera :: Camera

	---Folders/instances
	local ActorTypeFolder : Folder = Shared.Characters:FindFirstChild(`{NextActor.Type}s`) :: Folder
	local ActorFolder : Folder = ActorTypeFolder:FindFirstChild(NextActor.Name) :: Folder
	local Animations  : Folder = ActorFolder:FindFirstChild("Animations") :: Folder
	local Sounds	  : Folder = ActorFolder:FindFirstChild("Sounds") 	  :: Folder
	
	local ActorDependencies : Folder = ActorFolder:FindFirstChild("Dependencies") :: Folder
	
	local ActorConfig = require(ActorDependencies:FindFirstChild(`{CharacterName}.Config`)) :: Types.CharacterConfig

	Character.Archivable = true
	Character.PrimaryPart = Root
	
	---Creating objects & loading animations/modules
	local ChronoPlayerEntity   = Holder.GetEntityFromPlayer(Player)
	while ChronoPlayerEntity == nil do
		ChronoPlayerEntity = Holder.GetEntityFromPlayer(Player)
		task.wait()
	end
	local ActorInit			   = CharacterData[NextActor.Type][CharacterName] :: {[any] : any, GetStates : () -> any}
	local Tracks			   = BetterAnimate.LoadAnimations(Animator, Animations)
	local MovementTracks	   = Tracks.Movement 
	local Statemachine = Statemachine.new()
	--local ActorMultipliers = Multipliers.Start(Character:FindFirstChild("Multipliers") :: Folder) :: RBXScriptConnection

	local actorMultipliers = {      -- by memes
		Speed = MultiplierService.new(Humanoid:GetAttribute("BaseSpeed") :: number? or StarterPlayer.CharacterWalkSpeed, function(newValue: number)
			Humanoid.WalkSpeed = newValue
		end),

		FieldOfView = MultiplierService.new(Cam:GetAttribute("BaseFOV") :: number? or 70, function(newValue: number)
			Cam.FieldOfView = newValue
		end)
	}

	CharacterObject.ActorMultipliers = actorMultipliers

	---Passing states to the machine
	if ActorInit.GetStates then 
		Statemachine:CreateStates(ActorInit.GetStates(), INITIAL_STATE)
	else 
		Statemachine:CreateStates(DEFAULT_STATES.GetStates(Statemachine :: SharedTypes.StateMachine<"Idle" | "Ability">, Character :: Model, MovementTracks :: {[any] : any}, actorMultipliers) :: any, INITIAL_STATE)
	end;
	
	
	Janitor:Add(RunService.RenderStepped:Connect(function()
		Statemachine:Update() 
	end))
	
	---inputs for abilities.
	local InputTrackObjects : {KeybindHandler.InputHandlerObject<>} = {}
	
	for i, AbilityName : string in ActorInit:GetAbilities() do 
		--if ActorInit[AbilityName] then
			table.insert(InputTrackObjects, KeybindHandler.SetBinds(INITIAL_KEYBIND_CONTEXT, {
				Index = i + 1;
				Value = AbilityName;
				OnTriggered = function()
					ActorInit:UseAbility(CharacterObject, AbilityName)
				end;
			}) :: KeybindHandler.InputHandlerObject<>)
		--end
	end;
	

	InGameUI.Update(true, InputTrackObjects)
	Settings.EnableButton(true)

	---Setting table references
	CharacterObject.StateMachine = Statemachine :: SharedTypes.StateMachine<string>
	CharacterObject.Humanoid 	= Humanoid
	CharacterObject.HumanoidRootPart = Root
	CharacterObject.Camera			= Cam 
	CharacterObject.AnimationTracks	= Tracks :: BetterAnimate.AnimationTracks<>
	CharacterObject.ChronoPlayerEntity = ChronoPlayerEntity
	CharacterObject.ActorInit = ActorInit

	Cam.CameraSubject = Humanoid
	
	local RollActor = RollModule.Setup(CharacterObject :: SharedTypes.ClientCharacterObject<any,any,any>, NextActor.Type) :: RBXScriptConnection
	
	---Now lets initialize the animations
	local BetterAnimate = BetterAnimate.new(Character, MovementTracks :: any)
	CharacterObject.Animate = BetterAnimate
	
	
	local ActorConnections = ActorInit:Init(CharacterObject, Tracks) :: {RBXScriptConnection}
	Tracks.Movement.Idle.Priority = Enum.AnimationPriority.Idle
	Tracks.Movement.Idle.Looped = true
	
	Tracks.Movement.Walk.Priority = Enum.AnimationPriority.Movement
	Tracks.Movement.Walk.Looped = true
	
	
	local MovementSounds = Sounds:FindFirstChild("Movement") :: any
	local Footsteps = MovementSounds:FindFirstChild("Footsteps") or MovementSounds:FindFirstChild("Step") :: Folder
	
	MovementHandler.SprintHandler(Statemachine :: SharedTypes.StateMachine<"Idle" | "Ability">, Character, 
		{
			Run = MovementTracks.Run :: AnimationTrack
		}, 
		MovementSounds:FindFirstChild("RunFootsteps") or Footsteps, 
		{
			Stats = {
				Speed = ActorConfig.WALK_SPEED or Humanoid.WalkSpeed;
				SprintSpeed = ActorConfig.RUN_SPEED or 50;
				AnimationSpeed = type(ActorConfig.ANIMATION_SPEED) == "table" and ActorConfig.ANIMATION_SPEED.RUN or type(ActorConfig.ANIMATION_SPEED) == "number" and ActorConfig.ANIMATION_SPEED or 1;
			}
		}, 
		actorMultipliers)
	
	for _, StepMarker in {"Step", "step"} do
		Tracks.Movement.Walk:GetMarkerReachedSignal(StepMarker):Connect(function()
			if Humanoid.FloorMaterial ~= Enum.Material.Air and not MovementTracks.Run.IsPlaying and not Statemachine:IsState("Ability") then
				SoundUtilities.PlaySound(Root, MovementSounds:FindFirstChild("WalkFootsteps") or Footsteps, true)
			end;
		end)
	end
	
	Humanoid.StateChanged:Connect(function()
		Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
		Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	end)
	
	Humanoid.Jumping:Connect(function()
		SoundUtilities.PlaySound(Root, MovementSounds.Jump, true)
		Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		
		task.delay(1.5, function()
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end)
	end)
	
	local _characterEvents = Janitor:Add(MainClass.SetupCharConnections())
	
	Player.CharacterRemoving:Once(function()
		table.clear(InputTrackObjects)
		Settings.EnableButton(false)
		MainClass.Destroy()
		Utilities.DisconnectConnections(ActorConnections)
		if RollActor then
			RollActor:Disconnect()
		end
	end)

	MainClass.MainCharacter = CharacterObject
end;


--[[
	Destroys connections and whatnot of the current actor.
	@within MainCharacterClass
	@param self MainCharacterClass
]]
function MainClass.Destroy()
	local MainCharacter = MainClass.MainCharacter
	if not MainCharacter then return end
	MainCharacter._janitor:Cleanup()
	KeybindHandler.Clear(INITIAL_KEYBIND_CONTEXT)
	InGameUI.Update(false)
	MainCharacter = nil
	return
end;

function MainClass.GetCharacterObject(): SharedTypes.ClientCharacterObject<any,any,any>
	return MainClass.MainCharacter :: SharedTypes.ClientCharacterObject<any,any,any>
end

export type MainCharacterClass = typeof(MainClass)


return MainClass