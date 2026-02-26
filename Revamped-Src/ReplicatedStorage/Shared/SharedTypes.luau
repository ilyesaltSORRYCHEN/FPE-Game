local ReplicatedStorage = game:GetService('ReplicatedStorage')
local CooldownService = require(ReplicatedStorage.Shared.Services.CooldownService)
local Signal 		  = require(game.ReplicatedStorage.Shared.Packages.Signal)

local TypeSignal = Signal.new()
type DefaultAnims		   = "Walk" | "Run" | "Idle"

type ConnectionDictionairy = {[string] : RBXScriptConnection}
type Initializer<T>		   = {Create : (_ : Actor<T>, Character : LivingEntity) -> (), Destroy : (_ : Actor<T>) -> ()}

export type ChararacterType = "Executioner" | "Survivor"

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
	PrimaryPart		 : BasePart?
} 


export type MapName = "You Can't Run" | "Green Hill" | "Not Perfect" | "Test"

export type StunObject = {
	StunDuration : number,
	OnStunBegan  : (EXE : LivingEntity) -> (),
	ForceStun	 : boolean,
	StunName	 : string
}



export type CooldownObject = CooldownService.CooldownObject
type Animations<T> = {[T] : AnimationTrack | any}
type Sounds	    = {[string] : Sound | any}
type Emotes		= Folder

export type Actor<T> = {
	Connections  : ConnectionDictionairy,
	StateMachine : StateMachine,
	AnimationTracks   : {[T] : AnimationTrack},
	Initializer  : Initializer<T>,
	Rig			 : Model,
	Folder		 : {Animations : Animations<T>, 
					Sounds : Sounds, 
					EmoteEffects : Emotes	},
	OnStunned	 : typeof(TypeSignal)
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
	Play  : (Actor : Actor<T>) -> (), 
	Price : number;
	Name  : T;
	Icon  : string
};

type PreserveAnimations = boolean | (Animator : Animator) -> (boolean)


--Default using ability state.
export type UsingAbilityState = {
	WalkSpeed		   : number?,
	JumpPower		   : number,
	PreserveAnimations : PreserveAnimations
	
}

export type StateMachine = {_duration:number,
	_starttime		 : number,
	CurrentState	 : string,
	States			 : {State}, 
	Paused			 : boolean,
	GuardClauseSwitch: (self:StateMachine, Next_State:string) -> (),
	Switch			 : <T...>(self:StateMachine, Next_state: string, T...) -> (boolean), 
	IsState			 : (self:StateMachine, StateName:string) -> (boolean),
	CreateStates	 : (self: StateMachine, States: {State}, InitialStateName:string) -> (),
	Update 			 : (self: StateMachine) -> (),
	OnSwitched 		 : typeof(Signal)
}

return 0;