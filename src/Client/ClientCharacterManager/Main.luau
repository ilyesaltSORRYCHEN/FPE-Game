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


local Manager = script.Parent
local Client = Manager.Parent
local Dependencies = Manager.Dependencies
local BaseMovement = Dependencies.BaseMovement

local UserInterface	= Client.UserInterface


local BaseNetwork = require(ReplicatedStorage.Shared.BaseNetwork)
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Holder = require(ReplicatedStorage.Shared.Packages.Chrono.Shared.Holder)
local MultiplierService = require(ReplicatedStorage.Shared.Services.MultiplierService.MultiplierService)

local InGameUI = require(UserInterface.InGame.Init)
local Settings = require(UserInterface.Settings.Init)

local Types		     = require(Shared.Types)

local RollModule = require(BaseMovement.RollModule)
local MovementHandler = require(BaseMovement.BaseMovement)

local JanitorModule  = require(Packages.Janitor) 
local Statemachine   = require(Packages.StateMachine.StateMachine)

local Utilities 	 = require(Shared.Utilities.Utilities)
local SoundUtilities = require(Shared.Utilities.SoundUtilities)

local BetterAnimate  = require(Dependencies.BetterAnimate.BetterAnimate)
local ClientCharacterUtils = require(Dependencies.ClientCharacterUtils)
local CharacterData  = require(Dependencies.CharacterData) :: {[Types.CharacterType] : {[Types.CharacterName] : any}}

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

MainClass.MainCharacter = nil :: Types.ClientCharacterObject<any,any,any>? ---bread: wtf is the point of this
MainClass.IsDestroyed = false
--[[
	Effectively acts as old actor system's create() function.
	@within MainCharacterClass
	@param Player Player   	   - The Player.
	@param NextActor ActorInfo - The next actor(character) to switch to.
]]
function MainClass.new(Player : Player, NextActor : Types.ActorInfo)
	if MainClass.MainCharacter then
		warn(`{Player.Name} is already on a character.`)
		return;
	end;
	
	local characterName  = NextActor.Name
	local janitor 		 = JanitorModule.new()

	local sfClientCharacter = {} :: Types.ClientCharacterObject<any, Types.DefaultStates, Types.DefaultStateData>
	MainClass.MainCharacter = sfClientCharacter

	sfClientCharacter.Initializing = true

	---Referencing character instances

	local character   = Player.Character :: Model
	---lets set it before we yield the
	---current thread, so it can still safely be accessed from anywhere.
	sfClientCharacter.Character = character :: Model
	
	local humanoid = character:WaitForChild("Humanoid", 3) 		:: Humanoid 
	local animator = humanoid:WaitForChild("Animator", 3) 	:: Animator
	local rootPart = character:WaitForChild("HumanoidRootPart", 3) :: BasePart
	local camera   = workspace.CurrentCamera :: Camera

	---Folders/instances
	local actorTypeFolder = Shared.Characters:FindFirstChild(`{NextActor.Type}s`) :: Folder
	local ActorFolder 	  = actorTypeFolder:FindFirstChild(NextActor.Name) :: Folder
	local Animations      = ActorFolder:FindFirstChild("Animations")  :: Folder
	local Sounds	      = ActorFolder:FindFirstChild("Sounds") 	  :: Folder
	
	local actorDependencies = ActorFolder:FindFirstChild("Dependencies") :: Folder
	
	local actorConfig = require(actorDependencies:FindFirstChild(`{characterName}.Config`) :: ModuleScript) :: Types.CharacterConfig

	
	character.Archivable = true
	character.PrimaryPart = rootPart
	
	---Creating objects & loading animations/modules
	local ChronoPlayerEntity   = Holder.GetEntityFromPlayer(Player)
	while ChronoPlayerEntity == nil do
		ChronoPlayerEntity = Holder.GetEntityFromPlayer(Player)
		task.wait()
	end

	local actor			   = CharacterData[NextActor.Type][characterName] :: {[any] : any, GetStates : () -> any}
	local tracks		   = BetterAnimate.LoadAnimations(animator, Animations)
	local movementTracks   = tracks.Movement 
	local movementSounds   = Sounds:FindFirstChild("Movement") :: Folder
	local footsteps		   = movementSounds:FindFirstChild("Footsteps") 		   or movementSounds:FindFirstChild("Step") :: Folder
	local runFootsteps	   = footsteps:FindFirstChild("RunFootsteps") :: Folder 	   or footsteps :: Folder
	local walkFootsteps	   = movementSounds:FindFirstChild("Walkfootsteps") :: Folder or footsteps :: Folder
	
	local statemachine = Statemachine.new() :: Types.DefaultStateMachine

	local actorMultipliers = {      -- by memes
		Speed = MultiplierService.new(humanoid:GetAttribute("BaseSpeed") :: number? or StarterPlayer.CharacterWalkSpeed, function(newValue: number)
			humanoid.WalkSpeed = newValue
		end),

		FieldOfView = MultiplierService.new(camera:GetAttribute("BaseFOV") :: number? or 70, function(newValue: number)
			camera.FieldOfView = newValue
		end)
	}

	sfClientCharacter.ActorMultipliers = actorMultipliers

	---Passing states to the machine
	if actor.GetStates then 
		statemachine:CreateStates(actor.GetStates(), INITIAL_STATE)
	else 
		statemachine:CreateStates(DEFAULT_STATES.GetStates(statemachine, character :: Model, movementTracks :: {[any] : any}, actorMultipliers) :: any, INITIAL_STATE)
	end;
	
	
	janitor:Add(RunService.RenderStepped:Connect(function()
		statemachine:Update() 
	end))
	
	---inputs for abilities.
	local abilityInputs : {KeybindHandler.InputHandlerObject<>} = {}
	
	for bindIndex, abilityName : string in actor:GetAbilities() do 
		table.insert(abilityInputs, KeybindHandler.SetBinds(INITIAL_KEYBIND_CONTEXT, {
			Index = bindIndex + 1;
			Value = abilityName;
			OnTriggered = function()
				actor:UseAbility(sfClientCharacter, abilityName)
			end;
		}) :: KeybindHandler.InputHandlerObject<>)
	end;
	
	
	InGameUI.Update(true, abilityInputs)
	Settings.EnableButton(true)

	---Setting table references
	sfClientCharacter.StateMachine = statemachine
	sfClientCharacter.Humanoid 	= humanoid
	sfClientCharacter.HumanoidRootPart = rootPart
	sfClientCharacter.Camera			= camera 
	sfClientCharacter.AnimationTracks	= tracks :: BetterAnimate.AnimationTracks<>
	sfClientCharacter.ChronoPlayerEntity = ChronoPlayerEntity :: Chrono.Entity
	sfClientCharacter.Abilities = actor
	sfClientCharacter.IsSprinting = MainClass.IsSprinting
	sfClientCharacter._janitor = janitor

	camera.CameraSubject = humanoid
	
	local rollActor = RollModule.Setup(sfClientCharacter :: Types.ClientCharacterObject<any,any,any>, NextActor.Type) :: RBXScriptConnection
	
	---referenced in the table so animations can be scaled inside of abilities
	local betterAnimate = BetterAnimate.new(character, movementTracks :: any)
	sfClientCharacter.Animate = betterAnimate
	
	
	local actorConnections = actor:Init(sfClientCharacter, tracks)
	tracks.Movement.Idle.Priority = Enum.AnimationPriority.Idle
	tracks.Movement.Idle.Looped = true
	
	tracks.Movement.Walk.Priority = Enum.AnimationPriority.Movement
	tracks.Movement.Walk.Looped = true
	
	
	const RUN_ANIM_SPEED	= actorConfig.ANIMATION_SPEED and actorConfig.ANIMATION_SPEED.RUN or 1
	const RUN_HANDLER_STATS = table.freeze({
		WalkSpeed = actorConfig.WALK_SPEED or humanoid.WalkSpeed;
		RunSpeed  = actorConfig.RUN_SPEED or 50;
		AnimationSpeed = RUN_ANIM_SPEED :: number 
	})
	
	MovementHandler.RunHandler(statemachine, character, movementTracks.Run, runFootsteps, RUN_HANDLER_STATS, actorMultipliers)
	ClientCharacterUtils.SetStepSignals(movementTracks, humanoid, statemachine, rootPart, walkFootsteps)
	ClientCharacterUtils.SetMovementTrackPriorities(movementTracks)
	ClientCharacterUtils.SetUpHumanoidConnections(humanoid, rootPart, movementSounds)
	
	
	local _characterEvents = janitor:Add(MainClass.SetupCharConnections())
	
	Player.CharacterRemoving:Once(function()
		table.clear(abilityInputs)
		Settings.EnableButton(false)
		MainClass.Destroy()
		Utilities.DisconnectConnections(actorConnections)
		janitor:Cleanup()
		janitor:Destroy()
		if rollActor then
			rollActor:Disconnect()
		end;
	end)
	
	sfClientCharacter.Initializing = false
end;



function MainClass:IsSprinting() : (boolean)
	return MovementHandler.Sprinting
end;

--[[
	Destroys connections and whatnot of the current actor.
	@within MainCharacterClass
	@param self MainCharacterClass
]]
function MainClass:Destroy()
	local mainCharacter = MainClass.MainCharacter
	if not mainCharacter then
		return;
	end;
	if mainCharacter.Initializing then
		warn("Player cannot be destroyed as they're still being initialized (don't call destroy immediately after new)")
		return;
	end;
	
	MainClass.MainCharacter = nil
	KeybindHandler.Clear(INITIAL_KEYBIND_CONTEXT)
	InGameUI.Update(false)
end;

function MainClass:GetCharacter(): Types.ClientCharacterObject<any,any,any>
	return MainClass.MainCharacter :: Types.ClientCharacterObject<any,any,any>
end;

export type MainCharacterClass = typeof(MainClass)


return MainClass