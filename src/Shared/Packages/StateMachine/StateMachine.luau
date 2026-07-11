--!strict
--!native

--[[
	Finite state machine.
]]
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Types  = require(script.Parent.StateMachineTypes)

--[[

	Each state has a name, an enter function to  switching to that state, and a started state. Completed and Exit are not required for a state machine.
	local states = {
		{
		Name = "Idle",
		
		--Here you get the old state as a parameter, so for example if you're already in this state you dont switch to it
		--The varargs are passed to both the enter and the started function
		Enter = function(old_state : types.State, ...) 
			if old_state.Name == "StateThatIDontWannaBeIn" then return end;
			
			return true;
		end;
		
		Started = function(...)
		
		end;
		Duration = 0
		}
	
	}
	
	
	
	local myStateMachine  = StateMachineClass.New()

	myStateMachine:CreateStates(states, "Idle")
	
	RunService.RenderStepped:Connect(function()
		Statemachine:Update()
	end)

]]

local StateMachineClass = {}


--[[
	Constructor
	@return returns a statemachine object.
]]
function StateMachineClass.new(): (StateMachine)
	local statemachine  = setmetatable({
		CurrentState = "", 
		States = {},
		OnSwitched = Signal.new(),
		Destroying = Signal.new(),
		_duration 	  = 0,
		_creationtime = workspace:GetServerTimeNow()
		}, {__index = StateMachineClass})
	
	return statemachine;
end;


--[[
	DEPRECATED:
    Never used/redundant abstraction
]]
@deprecated function StateMachineClass.GuardClauseSwitch(self : StateMachine, Next_State_Name: string) 
	if self.CurrentState ~= Next_State_Name then 
		self:Switch(Next_State_Name)
	end;
end;


--[[
	Feed states into the state machine
	should only be called once per state machine.
]]
function StateMachineClass.CreateStates(self : StateMachine, States: {State}, InitialStateName: string): ()
	for _, state in States do 
		self.States[state.Name] = state
	end;
	self._starttime   = workspace:GetServerTimeNow()
	
	self.CurrentState = if InitialStateName then self.States[InitialStateName].Name else nil
end;



--[[
	Returns whether the state machine is inside of a state.
]]
function StateMachineClass.IsState(self : StateMachine, state : string): (boolean)
	return (self.CurrentState == state ) ;
end;


--[[
	Switch the statemachines state. Varargs are arguments
	that will be passed to the next states Enter() and Started().
]]
function StateMachineClass.Switch<T...>(self : StateMachine, nextStateName: string, stateData: any?): (boolean)
	local nextState = self.States[nextStateName]
	if not nextState then ---prevent switching to a nonexistent state to avoid runtime errors
		print(`No state named {nextState}`);
		return false; 
	end;

	local oldStateName  = self.CurrentState 		   
	local oldState		= self.States[oldStateName] 
	
	
	local valid : boolean
	
	---Enter returns a boolean that the rest of the functon uses to iterate to the state
	if nextState.Enter then
		valid = nextState.Enter(oldState, stateData) 
	end
	
	
	if valid then 
		---check for an exit function
		local exitFunc = self.States[oldStateName].Exited
		if exitFunc then
			exitFunc(nextState)
		end;
		
		---update these values immediately after valid is true to avoid any race conditions
		self.CurrentState = nextState.Name
		self._duration 	  = nextState.Duration
		
		self._starttime   = workspace:GetServerTimeNow()
		self.OnSwitched:Fire(nextState)
		if nextState.Started then
			nextState.Started(stateData)
		end;
	else 
		self.CurrentState = oldStateName
	end;
	
	return valid
end;

--[[
	Set the duration of the state machine
	@param duration number -- The amount of seconds until the state has been completed. If set to 0, it will go on infinitely
]]
function StateMachineClass.SetDuration(self: StateMachine, duration: number)
	self._duration = duration
end

--[[
	Update the state machine. Must be inside of a runservice loop. 
	@param self - the state machine object.
]]
function StateMachineClass.Update(self: StateMachine)
	---_duration being 0 means that the StateMachine should stay in that state
	---until the host calls Switch()
	if self._duration == 0 then return end
	---guard clause to prevent a massive amount of runtime errors in the 
	---event that there's no CurrentState because this method is called through a per-frame callback
	if self.CurrentState == nil then return end
	
	local now = workspace:GetServerTimeNow() 
	local elapsed   = now - self._starttime 
	if elapsed > self._duration then 
		local currentState = self.States[self.CurrentState]
		
		if currentState.Completed then 
			currentState.Completed()
		end;
	end;
end;


--[[
	Destroy the statemachine, just clears the object hash table.
]]
function StateMachineClass.Destroy(self : StateMachine)
	local stateMachineLifetime = workspace:GetServerTimeNow() - self._creationtime :: number
	self.Destroying:Fire(stateMachineLifetime)
	table.clear(self)
end;

type State		  = Types.State
type StateMachine = Types.StateMachine


return StateMachineClass
