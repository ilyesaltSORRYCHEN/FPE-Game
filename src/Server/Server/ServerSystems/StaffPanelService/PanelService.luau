local Players		   = game:GetService('Players')

local Server		   = game.ServerScriptService.Server
local Config		   = require(Server.Characters.Config)

local PanelDistributor = {}

Players.PlayerAdded:Connect(function(Player : Player)
	--if Config.STAFF[Player.UserId] then 
		script.Panel:Clone().Parent = Player:WaitForChild("PlayerGui")
	--end
end)


return PanelDistributor