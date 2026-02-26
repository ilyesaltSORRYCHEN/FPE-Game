local Command = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Source    = ReplicatedStorage.Shared:FindFirstChild("Source")
local Libraries = ReplicatedStorage.Shared:WaitForChild("Libraries")

local Actors = require(Libraries.Actors)

function Command.Activate(_, Player : Player, Character : string, Type : string)
	if not Player or not Character or not Type then return end
	
	Actors:Destroy(Player)
	Actors:Create(Player, Character, Type)
end

return Command
