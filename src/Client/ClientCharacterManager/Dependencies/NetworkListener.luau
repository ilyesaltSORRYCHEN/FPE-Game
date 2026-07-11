--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players			= game:GetService('Players')

local Shared 			= ReplicatedStorage.Shared
local Types 			= require(Shared.Types)

local Player	= Players.LocalPlayer :: Player

local ClientCharacterManager = script.Parent.Parent
local SharedNetwork = require(Shared.BaseNetwork)
local ClientCharacter = require(ClientCharacterManager.Main)
local TerrorRadiusService = require(ClientCharacterManager.Parent.TerrorRadiusService.TerrorRadiusService)

local characterPackets    = SharedNetwork.Character.packets

--maybe this sucks and should be somewhere else. not sure
characterPackets["Switch Approved"].listen(function(actorInfo)
	ClientCharacter.new(Player, actorInfo :: Types.ActorInfo)
	if actorInfo.Type == "Survivor" then 
		TerrorRadiusService:SetExecutioner("CrimsonX")
		TerrorRadiusService:Start()
	end;
end)

characterPackets.DestroyClientCharacter.listen(function()
	ClientCharacter:Destroy()
end)

characterPackets.CancelAbility.listen(function(data, player : Player)
	local severedCharacter = ClientCharacter:GetCharacter()
	if severedCharacter then
		severedCharacter.Abilities:CancelAbility(severedCharacter, data.AbilityName)
	end;
end)