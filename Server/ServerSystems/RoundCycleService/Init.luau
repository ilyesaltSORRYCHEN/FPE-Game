local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Replicator		= ReplicatedStorage.Shared.Remotes.Replicator
local Dependencies	    = script.Parent.Dependencies
local MapHandler		= require(Dependencies.MapHandler)
local RoundTimer		= require(Dependencies.RoundTimer)



local RoundInit			= {}


local RoundStateFunctions = {
	["Selection"] = function() : ()
		MapHandler.SelectMap()
		Replicator:FireAllClients("Selection Began", MapHandler.CurrentMap.Name, true)
		RoundTimer.Start(25)
	end,

}

RoundTimer.OnRoundStateSwitched:Connect(function(RoundState : string)
	RoundStateFunctions[RoundState]()
end)

---Initalizes the server round cycle.
---@param initialRoundTime - A time to start the timer with, holy tongue twister.
function RoundInit.Init(initialRoundTime : number?)
	initialRoundTime = initialRoundTime or 30;
	
	RoundTimer.Start(initialRoundTime)
end;


return RoundInit