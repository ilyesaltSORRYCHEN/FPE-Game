local GetService = game.GetService
local Players	 = GetService(game, "Players") :: Players

local ServerPlayerHandler = {}
ServerPlayerHandler.Players = {}


Players.PlayerAdded:Connect(function(Plr : Player)
	ServerPlayerHandler.Players[Plr.Name] = {}
end)


--avoid  memory leak
Players.PlayerRemoving:Connect(function(Plr : Player)
	ServerPlayerHandler.Players[Plr.Name] = nil
end)





return ServerPlayerHandler
