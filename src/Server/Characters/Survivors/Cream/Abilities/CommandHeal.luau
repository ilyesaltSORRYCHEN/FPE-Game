--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamDependencies = CreamFolder.Dependencies

local Network = require(CreamDependencies["Cream.Network"])


function CheckIfInstanceIsPlayer(TargetInstance: Instance): boolean
	if TargetInstance:IsA("Model") then
		local Humanoid = TargetInstance:FindFirstChildOfClass("Humanoid")
		if Humanoid then
			return true
		end
	end
	return false
end

Network.packets.Command.listen(function(Data, Player)
	-- Move Le cheese to the new position
	if Data.NewCheesePosition and Data.TargetInstance and Data.TargetInstance:GetAttribute("IsGround") then
		print("[Cream] Used ability Command + M1. Nothing coded for now")
	end
	
	-- Start the Heal sequence of cheese
	if Data.Heal == true and Data.TargetInstance and CheckIfInstanceIsPlayer(Data.TargetInstance) then
		print("[Cream] Used ability Command + M2. Nothing coded for now")
	end
end)

return 0