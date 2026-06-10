--!strict
--!native

--[[
	Finite state machine.
	Made by some guy I forgot, functionality added by psych(bread)
]]
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Types  = require(script.Parent.Components.Types)

--[[
	(not on visual studio code so cant do example part properly)
	Example use: 
	
	Each state has a name, an enter function to validate switching to that state, and a started state. Completed and Exit are unnecessary.
	local States = {
		{
		Name = "Idle",
		
		--Here you get the old state as a parameter, so for example if you're already in this state you dont switch to it
		--The varargs are passed to both the enter and the started function
		Enter = function(old_state : types.State, ...) 
			if old_state.Name == "StateThatIDontWannaBeIn" then return end;
			
			return true;
		end;
		
		Started = function(...)
		
		end
		
		}
	
	}
	
	
	
	local Statemachine  = StateManager.New()

	Statemachine:CreateStates(States, "Idle")
	
	RunService.RenderStepped:Connect(function()
		Statemachine:Update()
	end)

]]

local StateMachines = {}

type State = Types.State

--[[
	Constructor
	@return returns a statemachine object.
]]
function StateMachines.new(): (Types.StateMachine)
	local StateMachine  = setmetatable({CurrentState = "", States = {}, Paused = false, _duration = 0, OnSwitched = Signal.new()}, {__index = StateMachines})
	
	return StateMachine :: (Types.StateMachine);
end;


--[[
	Switch with a guard clause
	@param self - dear god am I gonna specify what self is in every method? YOU KNOW WHAT IT IS.
	@param Next_State_Name - The name of the next state;
]]
function StateMachines.GuardClauseSwitch(self : Types.StateMachine, Next_State_Name: string) 
	if self.CurrentState ~= Next_State_Name then 
		self:Switch(Next_State_Name)
	end;
end;


--[[
	Create the states.
	@param self - Fuck this.
	@param States - The input states for the statemachine.
	@param InitialStateName - The initial state.
]]
function StateMachines.CreateStates(self : Types.StateMachine, States: {State}, InitialStateName: string): ()
	for _, StateObject : any in States do 
		self.States[StateObject.Name] = StateObject
	end;
	self._starttime   = workspace:GetServerTimeNow()
	
	
	self.CurrentState = if InitialStateName then self.States[InitialStateName].Name else nil
end;



--[[
	Returns whether the statemachine is inside of the given state.
	@param self  - jjfzl;kcxjxl;zkmlbkmzgflkmzfd.
	@param State - A given state.
]]
function StateMachines.IsState(self : Types.StateMachine, State:string): (boolean)
	return (self.CurrentState == State) :: (boolean);
end;


--[[
	Switch the statemachines state. Varargs are arguments that will be passed to the next states Started() function
	@param Next_State_Name - The name of the next state.
]]
function StateMachines.Switch<T...>(self : Types.StateMachine, Next_State_Name: string, ExtraData: any): (boolean)
	local Next_State:State 	  		= self.States[Next_State_Name]
	if not Next_State then print(`No state named {Next_State}`); return false; end

	local Old_State_Name :string 		 = self.CurrentState 		   :: string
	local Old_State		 :State 		 = self.States[Old_State_Name] :: State
	
	
	local valid : boolean 
	if Next_State.Enter then 
		valid = Next_State.Enter(Old_State :: State, ExtraData) 
	end
	
	if valid then 
		local exitFunc = self.States[self.CurrentState].Exited
		if exitFunc then
			exitFunc(Next_State)
		end
		
		self.CurrentState = Next_State.Name
		self._duration 	  = Next_State.Duration
		
		self._starttime   = workspace:GetServerTimeNow()
		
		self.OnSwitched:Fire(Next_State)
		if Next_State.Started then
			Next_State.Started(ExtraData)
		end
	else 
		self.CurrentState = Old_State_Name
	end;
	
	return valid
end;

--[[
	Update the state machine. Must be inside of a runservice loop. 
	@param self - the state machine object.
]]
function StateMachines.Update(self: Types.StateMachine)
	
	if self._duration == 0 then return end 
	if self.CurrentState == nil then return end
	
	
	local ActualNow = workspace:GetServerTimeNow() 
	local Elapsed   = ActualNow - self._starttime 
	if Elapsed > self._duration then 
		local Current_State:State = self.States[self.CurrentState]
		
		if Current_State.Completed then 
			Current_State.Completed() 
		-- else 
		-- 	self:Switch(self.CurrentState)
		end;
	end;
	
end;


--[[
	Destroy the statemachine, just clears the object hash table.
]]
function StateMachines:Destroy()
	for key, val : any in self  do 
		self[key] = nil
	end;
end;



return StateMachines
