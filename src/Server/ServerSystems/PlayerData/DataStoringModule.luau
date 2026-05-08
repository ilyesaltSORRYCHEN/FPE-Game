--!strict




local Players			  = game:GetService("Players")
local RunService 		  = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Server			  = ServerScriptService.Server
local ServerPackages	  = Server.ServerPackages


local PlayerDataTemplate = require(script.Parent.PlayerDataTemplate)
local ProfileStore 		 = require(ServerPackages.ProfileStore.ProfileStore)

const DATA_STORE_KEY = if RunService:IsStudio() then "TempForStudio" else "ActualGameKey"
const DEFAULT_PLAYER_DATA = {
	ExeChance = 0,
	Rings 	  = 0,
	Milestone_Level = 0
} :: PlayerDataTemplate.PlayerDataInterface<number>;



local PlayerStore = ProfileStore.New(DATA_STORE_KEY, DEFAULT_PLAYER_DATA :: any)
local Profiles : { [Player]: ProfileStore.Profile<PlayerDataTemplate.PlayerDataInterface<number>> } = {}


local DataHandler = {}


function DataHandler:Init()
	for _, player in Players:GetPlayers() do
		task.spawn(DataHandler.LoadProfile, player)
	end;

	Players.PlayerAdded:Connect(DataHandler.LoadProfile)
	Players.PlayerRemoving:Connect(DataHandler.RemoveProfile)
end;

function DataHandler.LoadProfile(player: Player)
	local profile = PlayerStore:StartSessionAsync(tostring(player.UserId), {
		Cancel = function() : (boolean)
			return (player.Parent ~= Players) :: (boolean);
		end,
	}) :: (ProfileStore.Profile<PlayerDataTemplate.PlayerDataInterface<number>>)
	
	if not profile then
		player:Kick("Couldn't load player profile, please rejoin");
	end;
	
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	
	profile.OnSessionEnd:Connect(function()
		Profiles[player] = nil
		player:Kick("Profile session ended, please rejoin")
	end)
	
	if player.Parent == Players then
		Profiles[player] = profile
	else
		profile:EndSession()
	end;
end;

--[[
	Remove a ProfileStore profile from the registered profiles 
	hash table.
]]
function DataHandler.RemoveProfile(player: Player)
	local profile = Profiles[player]
	if profile then
		profile:EndSession()
	end;
end;


--[[
	Get a players' data.
	If the profile doesn't exist, it will
	return nil.
]]
function DataHandler.GetData(player: Player) : (Data?)
	local profile = Profiles[player]

	if not profile then 
		return nil;
	end;

	print("Caught data for player: "..player.Name.." with data: ", profile.Data)
	return profile.Data :: Data
end;

--[[
	Increment specific data.
]]
function DataHandler.IncrementValue(player : Player, dataName : DataFields, value : number) : (boolean)

	local data = DataHandler.GetData(player)
	if not data then
		return false;
	end;
	
	data[dataName] += value
	return true;
end;

--[[
	Set a datastore value.
]]
function DataHandler.SetValue(player : Player, dataName : DataFields, value : any)
	local data = DataHandler.GetData(player)
	if not data then
		return false;
	end;
	data[dataName] = value
	return true;
end;




const MAIN_FUNCTIONS = {
	["INCR"] 	= DataHandler.IncrementValue,
	["SET"] 	= DataHandler.SetValue,
	["GET"] 	= DataHandler.GetData
}



const objectfordatatype = (...) :: ProfileStore.Profile<PlayerDataTemplate.PlayerDataInterface<number>>
type Data				= typeof(objectfordatatype.Data)
type DataFields 		= keyof<Data>

--[[
	@deprecated
	Increment / Set / Get value to a player's ProfileStore
	@param userId number The player's userId
	@param cmd string The command used (INCR / SET / GET)
	@param dataName string The name of the datastore (Check PlayerDataTemplate for keys name's)
	@param value number The value used
	@return boolean true if the command was found and exectued correctly, false otherwise

function Shared.ModifyData(player: Player, cmd : string, dataName : string, value)
	local profile = Profiles[player]
	if not profile then return end

	for cmd_name, func in utils_function_list do
		if cmd == cmd_name then
			return func(player, dataName, value)
		end
	end
	return false
end]]


return DataHandler
