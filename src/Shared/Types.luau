--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local MultiplierTypes = require(ReplicatedStorage.Shared.Services.MultiplierService.Dependencies.MultiplierTypes)
local CooldownService = require(Shared.Services.CooldownService.CooldownService)
local Signal = require(Shared.Packages.Signal)

type DefaultAnims = "Walk" | "Run" | "Idle" | "Fall" | "Jump"

export type ConnectionDictionairy = { [string]: RBXScriptConnection }
export type ConnectionArray = { RBXScriptConnection }

export type CharacterType = "Executioner" | "Survivor"

export type Signal = Signal.Signal<any>

export type AbilityComponent = "Velocity" | "Flash"

export type CharacterActorMultipliers = {
	Speed: MultiplierTypes.Multiplier,
	FieldOfView: MultiplierTypes.Multiplier,
}

type ActorInit<T, U, V> = {
	UseAbility: (self: ActorInit<T, U, V>, characterObject: ClientCharacterObject<T, U, V>, abilityName: string) -> (),
	CancelAbility: (
		self: ActorInit<T, U, V>,
		characterObject: ClientCharacterObject<T, U, V>,
		abilityName: string,
		cancelReason: string?
	) -> (),
}

export type ClientCharacterObject<AnimationTracks, StateNames = DefaultStates, StateData = DefaultStateData> = {
	Initializing: boolean,
	Camera: Camera,
	Character: Model,
	Humanoid: Humanoid,
	HumanoidRootPart: BasePart,
	Abilities: ActorInit<AnimationTracks, StateNames, StateData>,
	StateMachine: StateMachine<StateNames, StateData>,
	AnimationTracks: AnimationTracks,
	Animate: any, -- should eventually be changed into "BetterAnimationInstance"
	ChronoPlayerEntity: Chrono.Entity,
	ActorMultipliers: CharacterActorMultipliers,
	IsSprinting: (self: ClientCharacterObject<AnimationTracks, StateNames, StateData>) -> boolean,
	_janitor: Janitor.Janitor,

	Destroy: () -> (),
}

export type CharacterConfig = {
	DISPLAY_NAME: string?,
	DISPLAY_ORDER: number,
	ICON: string,
	PRICE: number?,

	MAX_HEALTH: number,

	WALK_SPEED: number,
	RUN_SPEED: number,
	JUMP_POWER: number,

	ANIMATION_SPEED: {
		IDLE: number?,
		WALK: number?,
		RUN: number?,
		JUMP: number?,
		FALL: number?,
	}?,
}

export type State = {
	Name: string,
	Duration: number,
	Started: () -> string,
	Enter: (LastState: State) -> boolean,
	Completed: () -> (),
	Exited: (LastState: State) -> (),
}

export type LivingEntity = {
	Humanoid: Humanoid,
	HumanoidRootPart: BasePart,
	FindFirstChild: (self: LivingEntity, Name: string, Recursive: boolean?) -> Instance?,
	FindFirstChildWhichIsA: (self: LivingEntity, ClassName: string, Recursive: boolean?) -> Instance?,
	GetAttribute: (self: LivingEntity, attribute: string) -> any?,
	PrimaryPart: BasePart?,
}

export type EmoteConfig = {
	DisplayName: string?,
	Icon: string?,
	Description: string?,
	Price: number?,

	Sync: { CharacterName }?,

	Traversal: boolean? | {
		MovementSpeed: number?,
	}?,

	Properties: {
		Looped: boolean?,
		PlaybackSpeed: number?,
	}?,

	OnStart: (Character: LivingEntity) -> ()?,
}

export type SpringData = {
	CFrame: CFrame,
	Power: Vector3?,
	Cooldown: number?,
}

export type EffectName = "Heal" | "Burn" | "Bleed" | "Madness"
export type MapName = "Testing" | "GreenHill (OM)"
export type CharacterName = Executioners | Survivors

type Survivors = "Tails" | "Cream" | "MetalSonic"
type Executioners = "CrimsonX" | "Kolossos" | "BadFuture"

export type StunStateData = {
	StunDuration: number,
	ForceStun: boolean?,
	StunName: string,
	Knockback: number?,
}

export type ServerCharacterAttributes = "Countering"

export type CooldownObject = CooldownService.CooldownObject

export type ActorInfo = {
	OnSwitchSound: Sound,
	Name: CharacterName,
	Type: CharacterType,
}

export type Actor<TrackNames = string, StateNames = string, StateData = any> = {
	Connections: ConnectionDictionairy,
	StateMachine: StateMachine<StateNames, StateData>,
	AnimationTracks: { [TrackNames]: AnimationTrack },
	Rig: Model,
	Folder: { Animations: Animations<TrackNames>, Sounds: Sounds, EmoteEffects: Emotes },
	OnStunned: Signal.Signal<any>,
}

type PreserveAnimations = boolean

export type function AddValueToTable(key, value)
	const NEWTYPE = types.newtable()

	NEWTYPE:setproperty(types.copy(key), types.copy(value))
	return NEWTYPE
end

--[[
	Client's lag data used for lag compensation
]]
export type ClientData = {
	ClientSendTime: number,
	InterpolationDelay: number,
}

--[[
	Set all the properties in a table to read-only.
]]
export type function SetReadOnly(t)
	assert(t:is("table"), `Must pass a table to SetReadOnly`)

	local OutType = types.newtable()

	---copy over every readable property as read-only
	for Key, Value in t:properties() do
		if Value.read ~= nil then
			local Value = types.copy(Value.read)

			---recursive for nested tables
			if Value:is("table") then
				Value = SetReadOnly(Value)
			end

			OutType:setreadproperty(Key, Value)
		end
	end

	const INDEXER = t:readindexer()
	if INDEXER ~= nil then
		local Result = types.copy(INDEXER.result)

		---recursive for nested tables
		if Result:is("table") then
			Result = SetReadOnly(Result)
		end

		OutType:setreadindexer(INDEXER.index, Result)
	end

	---making sure to set the metatable.
	const METATABLE = t:metatable()
	if METATABLE ~= nil then
		OutType:setmetatable(types.copy(METATABLE))
	end

	return OutType
end

--Default using ability state.
export type AbilityStateData = {
	WalkSpeed: number?,
	JumpPower: number?,
	PreserveAnimations: PreserveAnimations?,
	AbilityDuration: number,
	ModifyMovement: boolean?,
	IgnoreMultipliers: boolean?,
}

export type StateMachine<StateNames, StateData> = {
	_duration: number,

	CurrentState: string?,
	States: { [string]: any },
	--[[GuardClauseSwitch: (
		self: StateMachine<StateNames, StateData>,
		nextState: string
	) -> (),]]

	Switch: (self: StateMachine<StateNames, StateData>, nextStateName: StateNames, stateData: StateData) -> (),

	IsState: (self: StateMachine<StateNames, StateData>, stateName: StateNames) -> boolean,

	SetDuration: (self: StateMachine<StateNames, StateData>, duration: number) -> (),

	CreateStates: (self: StateMachine<StateNames, StateData>, states: { State }, initialState: string) -> (),

	Update: (self: StateMachine<StateNames, StateData>) -> (),

	Destroy: (self: StateMachine<StateNames, StateData>) -> (),

	OnSwitched: Signal.Signal<State>,
	Destroying: Signal.Signal<number>,

	_starttime: number,
	read _creationtime: number,
}

--[[
	@Info
	local x : StateMachine<"UsingAbility", AbilityStateData>
	x:Switch("UsingAbility", {}) ---autofills!!
]]

type Animations<T> = { [T]: AnimationTrack | any }
type Sounds = { [string]: Sound | any }
type Emotes = Folder

export type DefaultStates = "Idle" | "Ability" | "Stunned"
export type DefaultStateData = AbilityStateData | StunStateData?

export type DefaultStateMachine = StateMachine<DefaultStates, DefaultStateData>

export type MovementTracks = {
	[DefaultAnims]: AnimationTrack,
}

export type AnimationTracks<Tracks = string, Movement = DefaultAnims> = {
	[Tracks]: AnimationTrack,
	Movement: { [Movement]: AnimationTrack },
}

local Types = {}
return Types
