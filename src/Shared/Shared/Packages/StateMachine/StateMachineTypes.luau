
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

export type State = {
	Name		  : string;
	Duration  	  : number;
	Started   	  :	(
		(ExtraData: any) -> ()
	)?;
	Enter	 	  : ((LastState: State, any) -> boolean)?;
	Completed	  : (() -> ())?;
	Exited		  : ((LastState:State) -> ())?
}



export type StateMachine = {_duration:number,
	CurrentState: string?,
	States : {[string | any] : State}, 
	Paused : boolean,
	
	GuardClauseSwitch : (
		self 	  : StateMachine, 
		nextState : string) -> (),
	
	Switch  :(
		self : StateMachine, 
		nextStateName : string, 
		stateData : any) -> (boolean), 
	
	IsState : (self:StateMachine, stateName:string) -> (),
	SetDuration: (self: StateMachine, duration: number) -> (),
	CreateStates: (self: StateMachine, States: {State}, InitialStateName:string) -> (),
	Update : (self: StateMachine) -> (),
	Destroy: (self : StateMachine) -> (),
	OnSwitched : Signal.Signal<State>,
	Destroying : Signal.Signal<number>,
	_starttime : number,
	_creationtime : number
}

return 0;