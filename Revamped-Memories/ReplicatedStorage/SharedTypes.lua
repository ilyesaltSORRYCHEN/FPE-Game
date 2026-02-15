local Signal = require(game.ReplicatedStorage.Libraries.Icon.Packages.GoodSignal)
local TypeSignal = Signal.new()
type DefaultAnims		   = "Walk" | "Run" | "Idle"

type ConnectionDictionairy = {[string] : RBXScriptConnection}
type Initializer		   = {Create : (_ : Actor, Character : LivingEntity) -> (), Destroy : (_ : Actor) -> ()}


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

	
}


export type MapName = "You Can't Run" | "Green Hill"

export type StunObject = {
	StunDuration : number,
	OnStunBegan  : (EXE : LivingEntity) -> (),
	ForceStun	 : boolean
}


export type Actor = {
	Connections  : ConnectionDictionairy,
	StateMachine : StateMachine,
	AnimationTracks   : {[DefaultAnims] : AnimationTrack},
	Initializer  : Initializer,
	Rig			 : LivingEntity,
	Folder		 : Folder,
	OnStunned	 : Signal?
	

}


export type StateMachine = {_duration:number,
	_starttime		 : number,
	CurrentState	 : string,
	States			 : {State}, 
	Paused			 : boolean,
	GuardClauseSwitch: (self:StateMachine, Next_State:string) -> (),
	Switch			 : <T...>(self:StateMachine, Next_state: string, T...) -> (boolean), 
	IsState			 : (self:StateMachine, StateName:string) -> (),
	CreateStates	 : (self: StateMachine, States: {State}, InitialStateName:string) -> (),
	Update 			 : (self: StateMachine) -> (),
	OnSwitched 		 : typeof(TypeSignal)
}

return 0;
