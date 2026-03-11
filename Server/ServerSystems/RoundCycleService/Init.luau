local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players			= game:GetService('Players')

local Replicator		= ReplicatedStorage.Shared.Remotes.Replicator
local CharacterSelect	= ReplicatedStorage.Shared.Remotes.CharacterSelect

local Dependencies	    = script.Parent.Dependencies

local MapHandler		= require(Dependencies.MapHandler)
local RoundTimer		= require(Dependencies.RoundTimer)
local RoundRegistry		= require(Dependencies.RoundRegistry)
local ServerConfig		= require(game.ServerScriptService.Server.Config.Config)
local Actors			= require(game.ServerScriptService.Server.Modules.Actors)

--[[
	Returns a random item from an array.
	In this case, a player.
]]
local function RollExe(Plrs : {Player}) : (Player)
	return Plrs[math.random(1, #Plrs)] :: (Player)
end;


local RoundInit			= {}



local RoundStateFunctions = {
	["Selection"] = function() : ()
		MapHandler.SelectMap()
		local Exe : Player = RollExe(Players:GetPlayers())
		
		for _, Plr in Players:GetPlayers() do 
			RoundRegistry.new(Plr)
			if Plr == Exe then 
				Replicator:FireClient(Plr, "Selection Began", MapHandler.CurrentMap.Name, true, ServerConfig.CHARACTERS.EXECUTIONERS)
			else 
				Replicator:FireClient(Plr, "Selection Began", MapHandler.CurrentMap.Name, false, ServerConfig.CHARACTERS.SURVIVORS)
			end;
		end;
		
		RoundTimer.Start(15)
	end,
	["In Round"] = function()
		local RoundTime = 120
		
		for PlrName, PlrRoundObj : {LockedCharacter : string} in RoundRegistry["Players In Round"] do 
			local Plr : Player = Players:FindFirstChild(PlrName)
			Replicator:FireClient(Plr, "Loading Began", RoundRegistry["Claimed Characters"])
			print(PlrRoundObj.LockedCharacter)
			print(PlrName)
				if PlrName == Plr.Name then 
					print('creat'
					)
					Actors:Create(Plr, PlrRoundObj.LockedCharacter)
				end;
		end;
		
		
	end,

}


CharacterSelect.OnServerEvent:Connect(function(Player : Player, CharName : string)
	local PlayersInRound = RoundRegistry["Players In Round"]
	local ClaimedChars	 = RoundRegistry["Claimed Characters"]
	
	if PlayersInRound[Player.Name] and not ClaimedChars[CharName] then 
		PlayersInRound[Player.Name].LockedCharacter = CharName
		ClaimedChars[CharName] = Player.Name
		
		for _, Plr in Players:GetPlayers() do 
			if PlayersInRound[Plr.Name] then 
				CharacterSelect:FireClient(Plr, `Locked`, CharName, Player.Name)
			end;
		end;
	elseif ClaimedChars[CharName] then 
		CharacterSelect:FireClient(Player, "Failed To Lock")
	end;
end)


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