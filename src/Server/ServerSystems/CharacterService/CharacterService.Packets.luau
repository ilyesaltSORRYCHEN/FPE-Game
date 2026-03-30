local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players			= game:GetService('Players')

local Network		   = require(ReplicatedStorage.Shared.BaseNetwork)
local CharacterService = require(script.Parent.CharacterService)

local CharacterPackets = Network.Character.packets

local CharServiceInit = {}

--[[
	Initializes the packet listeners for
	character creation.
]]
function CharServiceInit:Init()
	CharacterPackets["Request Switch"].listen(function(CharName, Plr : Player)
		CharacterService.new(Plr, CharName)
	end)
	
	Network.Panel.packets["Set Character"].listen(function(Data, Staff : Player)
		CharacterService.new(Players:FindFirstChild(Data.Victim) :: Player, Data.CharName)
	end)
end;


return CharServiceInit
