--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local CooldownService = require(ReplicatedStorage.Shared.Services.CooldownService)
local Signal 		  = require(game.ReplicatedStorage.Shared.Packages.Signal)

local TypeSignal = Signal.new()
type DefaultAnims		   = "Walk" | "Run" | "Idle"

type ConnectionDictionairy = {[string] : RBXScriptConnection}

export type ChararacterType = "Executioner" | "Survivor"
export type Signal = Signal.Signal<any>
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

export type MapName = "You Can't Run" | "Green Hill" | "Not Perfect" | "Test"
export type CharacterName  = "2011x" | "Kolossos" | "Sonic" | "MetalSonic" | "Eggman" | "Amy" | "Tails" | "Knuckles" | "Blaze" | "Silver" 

export type StunObject = {
	StunDuration : number,
	ForceStun	 : boolean?,
	StunName	 : string;
	Knockback	 : number?
}


export type ServerCharacterAttributes = "Countering"

export type CooldownObject = CooldownService.CooldownObject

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


export type  ServerActor = {
	Name : string,
	Rig  : Model,
	Type : ChararacterType,
	Data : {[any] : any},
	Player : Player,
	Folder : {[any] : any}
}

export type AmbiguousEmoteObject<T> = {
	Play  : (Actor : Actor<T, any>) -> (), 
	Price : number;
	Name  : T;
	Icon  : string
};

type PreserveAnimations = boolean | (Animator : Animator) -> (boolean)


--Default using ability state.
export type UsingAbilityState = {
	WalkSpeed		   : number?,
	JumpPower		   : number,
	PreserveAnimations : PreserveAnimations,
	AbilityDuration	   : number
}

export type StateMachine<StateNames> = {_duration:number,
	_starttime		 : number,
	CurrentState	 : string,
	States			 : {State}, 
	Paused			 : boolean,
	GuardClauseSwitch: (self:StateMachine<StateNames>, Next_State:StateNames) -> (),
	Switch			 : <T...>(self:StateMachine<StateNames>, Next_state: StateNames, T...) -> (boolean), 
	IsState			 : (self: StateMachine<StateNames>, StateName: StateNames) -> (boolean),
	CreateStates	 : (self: StateMachine<StateNames>, States: {State}, InitialStateName:string) -> (),
	Update 			 : (self: StateMachine<StateNames>) -> (),
	OnSwitched 		 : Signal.Signal<any>
}


type Animations<T> = {[T] : AnimationTrack | any}
type Sounds	    = {[string] : Sound | any}
type Emotes		= Folder

type DefaultExeStates = "Idle" | "Stunned" | "UsingAbility"
type DefaultSurvivorStates = "Idle" | "UsingAbility"

export type DefaultExeStateMachine 		= StateMachine<DefaultExeStates>
export type DefaultSurvivorStateMachine = StateMachine<DefaultSurvivorStates>
export type DefaultExeClientActor 		= Actor<string, DefaultExeStates>
export type DefaultSurvivorClientActor  = Actor<string, DefaultSurvivorStates>


return 0;