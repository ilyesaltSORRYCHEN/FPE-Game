--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players			= game:GetService('Players')


local Shared 			= ReplicatedStorage.Shared
local Types 			= require(Shared.Types)
---local Packages			= Shared.Packages
local Plr	: Player	= Players.LocalPlayer :: Player

local SharedNetwork = require(Shared.BaseNetwork)
---local janitorModule = require(Packages.Janitor)
---local Bytenet		= require(Packages["ByteNet-Max"].Bytenet)

local ClientCharacter = require(script.Parent.Parent.Main)

SharedNetwork.Character.packets["Switch Approved"].listen(function(actorInfo : any)
	ClientCharacter.new(Plr, actorInfo :: Types.ActorInfo)
end)




return {
	--[[Movement = Bytenet.defineNamespace("Movement", function()
		return {
			packets = {
			---Bytenet.definePacket()	
			},
			queries = {
				PlayFootstep = Bytenet.defineQuery({
					request = Bytenet.struct({
						message = Bytenet.string
					})
				})
			}
		}
	end)]]
	
}