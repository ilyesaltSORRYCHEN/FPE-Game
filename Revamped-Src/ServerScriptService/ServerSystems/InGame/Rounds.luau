--!strict

--[[
	local RoundTimer = require(game.ReplicatedStorage.Modules.RoundTimer)
	
	RoundTimer.Start(15)
	

	
]]
local ReplicatedStorage	    = game:GetService('ReplicatedStorage')
local ServerScriptService	= game:GetService('ServerScriptService')

local Replicator		= ReplicatedStorage.Remotes.Replicator

local Types	  		    = require(ReplicatedStorage.SharedTypes) 
local Signal	  		= require(ServerScriptService.Modules.HitboxModule.HitboxService.Signal) 

local RoundStates		= {"Intermission", "Selection", "In Round", "Aftergame"}

--[[
	Cycles the round's state into the next one.
]]
local function CycleRoundState(RoundTimer : any) : ()
	local NextRoundState : string = RoundStates[(table.find(RoundStates, RoundTimer.RoundState) + 1) :: number]

	RoundTimer.RoundState = NextRoundState :: string
end


local RoundTimer   = {}

RoundTimer.OnRoundStateSwitched = Signal.new() :: typeof(Signal.new())
RoundTimer.TimeRemaining = 1
RoundTimer._paused 		 = false
RoundTimer.RoundState	 = "Intermission" :: string


--[[
	Start the timer.
	@param amount
]]
function RoundTimer.Start(amount : number)
	RoundTimer.TimeRemaining = amount :: number

	task.spawn(function()
		for i = amount :: number, 0, -1 do

			--TODO : Could be better
			if RoundTimer._paused then repeat task.wait() until not RoundTimer._paused end

			if RoundTimer.TimeRemaining <= 0 then 
				CycleRoundState(RoundTimer)
				RoundTimer.OnRoundStateSwitched:Fire(RoundTimer.RoundState)
				RoundTimer._paused = true
			end

			Replicator:FireAllClients("Update Timer", RoundTimer.TimeRemaining)

			task.wait(1)
			RoundTimer.TimeRemaining -= 1
		end
	end)
end

--[[
	Set the round's timer.
	@param Time - The time to set the Round's Timer to.
]]
function RoundTimer.SetTime(Time : number)
	RoundTimer.TimeRemaining = Time
end

--[[
	Toggles the Round's timer being paused.
	
]]
function RoundTimer.Toggle(Toggle : boolean)
	RoundTimer._paused = Toggle
end;

--[[
	Returns whether the round's timer is currently paused.
]]
function RoundTimer.IsPaused() : (boolean)
	return (RoundTimer._paused == true) :: (boolean);
end;

type RoundState = "Intermission" | "Selection" | "In Round" | "Aftergame"

return RoundTimer