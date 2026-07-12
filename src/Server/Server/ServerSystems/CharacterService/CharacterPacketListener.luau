local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players			= game:GetService('Players')

local Network		   = require(ReplicatedStorage.Shared.BaseNetwork)

local MainFolder = script.Parent
local CharacterService = require(MainFolder.CharacterService)
local EmotesHandler = require(MainFolder.Dependencies.EmoteHandler)

local CharacterPackets = Network.Character.packets
local PanelPackets = Network.Panel.packets

local CharServiceInit = {}

--[[
	Initializes the packet listeners for
	character creation.
]]
function CharServiceInit:Init()
	CharacterPackets["Request Switch"].listen(function(CharName, Plr : Player)
		CharacterService.new(Plr, CharName)
	end)
	
	CharacterPackets["Request Emote"].listen(function(Emotename, Player)
		EmotesHandler:Play(Player, Emotename)
	end)

	PanelPackets["Set Character"].listen(function(Data, Staff : Player)
		CharacterService.new(Players:FindFirstChild(Data.Victim) :: Player, Data.CharName)
	end)
end;


return CharServiceInit
