--!strict

--[[
	local RoundTimer = require(game.ReplicatedStorage.Modules.RoundTimer)
	
	RoundTimer.Start(15)
	

	
]]
local ReplicatedStorage	= game:GetService('ReplicatedStorage')
local Replicator	 	= ReplicatedStorage.Shared.Remotes.Replicator

local Types	  		    = require(ReplicatedStorage.Shared.SharedTypes) 
local Signal	  		= require(ReplicatedStorage.Shared.Packages.Signal) 

local RoundStates		= {"Intermission", "Selection", "In Round", "Aftergame"}


--[[
	Cycles the round's state into the next one.
]]
local function CycleRoundState(RoundTimer : any) : ()
	local NextRoundState : string = RoundStates[(table.find(RoundStates, RoundTimer.RoundState) + 1) :: number]

	RoundTimer.RoundState = NextRoundState :: string
end;



local RoundTimer   = {}


--Creating roundtimer properties.
RoundTimer.RoundSignals			= {} :: {[number] : Signal}
RoundTimer.OnRoundStateSwitched = (Signal.new() :: Signal)

RoundTimer.TimeRemaining = (1			  :: number)
RoundTimer._paused 		 = (false		  :: boolean)
RoundTimer.RoundState	 = ("Intermission" :: string)

--[[
	Start the timer.
	@param amount
]]
function RoundTimer.Start(amount : number)
	RoundTimer.TimeRemaining = amount :: number
	RoundTimer._paused = false
	print(`started :: {debug.traceback("Started timer from ", 2)}`)
	
	task.spawn(function()
		---Lets just use a for loop to increment down for now
		---I plan on improving this in the future(?)
		for i = amount :: number, 0, -1 do
			--TODO : Could be better
			if RoundTimer._paused :: boolean then
				repeat task.wait() until (not RoundTimer._paused) :: boolean 
			end;
			
			--If there's a set signal, lets fire it.
			if RoundTimer.RoundSignals[RoundTimer.TimeRemaining] then 
				RoundTimer.RoundSignals[RoundTimer.TimeRemaining]:Fire()
			end;
			
			if RoundTimer.TimeRemaining <= 0 then 
				CycleRoundState(RoundTimer)
				RoundTimer.OnRoundStateSwitched:Fire(RoundTimer.RoundState :: GetRoundState)
				
				
				break
			end;

			Replicator:FireAllClients("Update Timer", RoundTimer.TimeRemaining)

			task.wait(1)
			RoundTimer.TimeRemaining -= 1
		end;
	end)
end;


function RoundTimer:GetTimeReachedSignal(Time : number, F : () -> ())
	RoundTimer[Time] = Signal.new()
	RoundTimer[Time]:Connect(F)
end;

--[[
	Set the round's timer.
	@param Time - The time to set the Round's Timer to.
]]
function RoundTimer:SetTime(Time : number)
	RoundTimer.TimeRemaining = Time
end;

--[[
	Toggles the Round's timer being paused.
	
]]
function RoundTimer:Toggle(Toggle : boolean)
	RoundTimer._paused = Toggle
end;

--[[
	Returns whether the round's timer is currently paused.
]]
function RoundTimer:IsPaused() : (boolean)
	return (RoundTimer._paused == true) :: (boolean);
end;

--Just wanted an excuse to use type functions xd
--[[type function GetRoundState() : ("Intermission" | "Selection" | "In Round" | "Aftergame" )
	
end;]]

type Signal = Signal.Signal

return RoundTimer