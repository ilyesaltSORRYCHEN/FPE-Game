--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players			= game:GetService('Players')

local Shared 			= ReplicatedStorage.Shared
local Types 			= require(Shared.Types)

local Plr	: Player	= Players.LocalPlayer :: Player

local SharedNetwork = require(Shared.BaseNetwork)
local ClientCharacter = require(script.Parent.Parent.Main)
local TerrorRadiusService = require(ReplicatedStorage.Shared.ClientSystems.TerrorRadiusService.TerrorRadiusService)

--maybe this sucks and should be somewhere else. not sure
SharedNetwork.Character.packets["Switch Approved"].listen(function(actorInfo)
	print("Switch Approved received")
	ClientCharacter.new(Plr, actorInfo :: Types.ActorInfo)
	if actorInfo.Type == "Survivor" then
		TerrorRadiusService:SetExecutioner("CrimsonX")
		TerrorRadiusService:Start()
	end
end)

SharedNetwork.Character.packets.CancelAbility.listen(function(data, player: Player)
	local characterObject = ClientCharacter.GetCharacterObject()
	if characterObject then
		characterObject.ActorInit:CancelAbility(characterObject, data.AbilityName)
	end
end)