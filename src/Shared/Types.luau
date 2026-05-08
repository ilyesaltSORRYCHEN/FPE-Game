--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local Shared = ReplicatedStorage.Shared

local BetterAnimate   = require(Shared.ClientSystems.Character.MotionHandlers.BetterAnimate.BetterAnimate)
local CooldownService = require(Shared.Services.CooldownService.CooldownService)
local Signal 		  = require(Shared.Packages.Signal)

type DefaultAnims		   = "Walk" | "Run" | "Idle"

type ConnectionDictionairy = {[string] : RBXScriptConnection}

export type CharacterType = "Executioner" | "Survivor"

export type Signal = Signal.Signal<any>

export type AbilityComponent = "Velocity"

export type ClientCharacterObject<Statenames, Stateobjects, AnimationTracks> = {
	Camera	  		 : Camera;
	Character 		 : Model;
	Humanoid		 : Humanoid;
	HumanoidRootPart : BasePart;
	StateMachine     : StateMachine<Statenames, Stateobjects>;
	AnimationTracks  : AnimationTracks;
	Animate	 		 : BetterAnimate.BetterAnimationInstance;
};


export type State = {
	Name : string;
	Duration  	  : number;
	Started   	  :	 () -> string;
	Enter	 	  : (LastState: State) -> boolean;
	Completed	  :  () -> ();
	Exited		  : (LastState:State) -> ()
}

export type LivingEntity = {
	Humanoid		 : Humanoid,
	HumanoidRootPart : BasePart,
	FindFirstChild	 : (self : LivingEntity, Name : string, Recursive : boolean?) -> (Instance?),
	FindFirstChildWhichIsA	 : (self : LivingEntity, ClassName : string, Recursive : boolean?) -> (Instance?),
	GetAttribute	 : (self : LivingEntity, attribute : string) -> any?,
	PrimaryPart		 : BasePart?
} 

export type EffectName	   = "Heal" | "Burn" | "Bleed" | "Madness"
export type MapName 	   = "Prototype" | "Test"
export type CharacterName  = "2011x" | "Kolossos" | "Sonic" | "MetalSonic" | "Eggman" | "Amy" | "Tails" | "Knuckles" | "Blaze" | "Silver" | "Cream"

export type StunObject = {
	StunDuration : number,
	ForceStun	 : boolean?,
	StunName	 : string;
	Knockback	 : number?
}


export type ServerCharacterAttributes = "Countering"

export type CooldownObject = CooldownService.CooldownObject


export type ActorInfo = {
	OnSwitchSound : Sound;
	Name : CharacterName;
	Type : CharacterType;
}

export type Actor<T = string, StateNames = string> = {
	Connections  : ConnectionDictionairy,
	StateMachine : StateMachine<StateNames>,
	AnimationTracks   : {[T] : AnimationTrack},
	Rig			 : Model,
	Folder		 : {Animations : Animations<T>, 
					Sounds : Sounds, 
					EmoteEffects : Emotes	},
	OnStunned	 : Signal.Signal<any>
}


type PreserveAnimations = boolean | (Animator : Animator) -> (boolean)


--Default using ability state.
export type UsingAbilityState = {
	WalkSpeed		   : number?,
	JumpPower		   : number,
	PreserveAnimations : PreserveAnimations,
	AbilityDuration	   : number
}

export type StateMachine<StateNames, StateObject = any> = {_duration:number,
	_starttime		 : number,
	CurrentState	 : string,
	States			 : {[StateNames] : State}, 
	Paused			 : boolean,
	GuardClauseSwitch: (self:StateMachine<StateNames>, Next_State:StateNames) -> (),
	Switch			 : <T...>(self:StateMachine<StateNames>, Next_state: StateNames, StateObject) -> (boolean), 
	IsState			 : (self: StateMachine<StateNames>, StateName: StateNames) -> (boolean),
	CreateStates	 : (self: StateMachine<StateNames>, States: {State}, InitialStateName:string) -> (),
	Update 			 : (self: StateMachine<StateNames>) -> (),
	OnSwitched 		 : Signal.Signal<any>
}

--[[
	@Info
	local x : StateMachine<"UsingAbility", UsingAbilityState>
	x:Switch("UsingAbility", {}) ---autofills!!
]]
type Animations<T> = {[T] : AnimationTrack | any}
type Sounds	    = {[string] : Sound | any}
type Emotes		= Folder

export type DefaultExeStates = "Idle" | "Stunned" | "Ability"
export type DefaultSurvivorStates = "Idle" | "Ability"

export type DefaultExeStateMachine 		= StateMachine<DefaultExeStates>
export type DefaultSurvivorStateMachine = StateMachine<DefaultSurvivorStates>
export type DefaultExeClientActor 		= Actor<string, DefaultExeStates>
export type DefaultSurvivorClientActor  = Actor<string, DefaultSurvivorStates>


return 0;