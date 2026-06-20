local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
export type State = {
	Name		  : string;
	Duration  	  : number;
	Started   	  :	((ExtraData: any) -> ())?;
	Enter	 	  : ((LastState: State, any) -> boolean)?;
	Completed	  :  (() -> ())?;
	Exited		  : ((LastState:State) -> ())?
}



export type StateMachine = {_duration:number,
	_starttime:number,
	CurrentState: string?,
	States: {[string | any] : State}, 
	Paused:boolean,
	GuardClauseSwitch: (self:StateMachine, Next_State:string) -> (),
	Switch:(self:StateMachine, Next_state: string, ExtraData: any) -> (boolean), 
	IsState:(self:StateMachine, StateName:string) -> (),
	CreateStates: (self: StateMachine, States: {State}, InitialStateName:string) -> (),
	Update : (self: StateMachine) -> (),
	OnSwitched : Signal.Signal<State>
}

return 0;