export type State = {
	Name		  : string;
	Duration  	  : number;
	Started   	  :	<T...>(T...) -> string;
	Enter	 	  : (LastState: State) -> boolean;
	Completed	  :  () -> ();
	Exited		  : (LastState:State) -> ()
}



export type StateMachine = {_duration:number,
	_starttime:number,
	CurrentState: string?,
	States: {[string | any] : State}, 
	Paused:boolean,
	GuardClauseSwitch: (self:StateMachine, Next_State:string) -> (),
	Switch:<T...>(self:StateMachine, Next_state: string, T...) -> (boolean), 
	IsState:(self:StateMachine, StateName:string) -> (),
	CreateStates: (self: StateMachine, States: {State}, InitialStateName:string) -> (),
	Update : (self: StateMachine) -> (),
	OnSwitched : any
}

return 0;