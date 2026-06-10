--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players			= game:GetService('Players')


local Shared 			= ReplicatedStorage.Shared
local Types 			= require(Shared.Types)

local Plr	: Player	= Players.LocalPlayer :: Player

local SharedNetwork = require(Shared.BaseNetwork)

local ClientCharacter = require(script.Parent.Parent.Main)

SharedNetwork.Character.packets["Switch Approved"].listen(function(actorInfo)
	ClientCharacter.new(Plr, actorInfo :: Types.ActorInfo)
end)

SharedNetwork.Chase.packets.State.listen(function(IsChased)

	if IsChased then
		print("START CHASE")
	else
		print("STOP CHASE")
	end

end)