--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players 			= game:GetService("Players")

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamDependencies = CreamFolder.Dependencies
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local CreamMovesetSoundsFolder = CreamFolder.Sounds.Moveset

local CreamData	= require(CreamDependencies["Cream.Data"])
local Network 	= require(CreamDependencies["Cream.Network"])


Network.packets.Command.listen(function(Data, Player)
	-- Move Le cheese to the new position
	if not Data.Heal and Data.TargetInstance and Data.TargetInstance:GetAttribute("IsGround") then
		print("[Cream] Used ability Command + M1. Nothing coded for now")
	end
	
	-- Start the Heal sequence of cheese
	if Data.Heal and Data.TargetInstance and AbilityUtils.CheckIfInstanceIsPlayer(Data.TargetInstance) then
		print("[Cream] Used ability Command + M2. Heal started")
		-- TODO: CD check here

		local Character = Data.TargetInstance:FindFirstAncestorOfClass("Model") :: Model
		if not Character then warn("[Server] Couldn't find Character for Cream Command heal") return end
		local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
		local SendData : any = {}
		-- TODO: Check if target is still in range from cheese
		for _ = 1, 10 do
			if Humanoid.Health >= Humanoid.MaxHealth then
				break
			end

			-- TODO: Change the glide woosh sfx to the actual healing sfx
			local HealedAmount = AbilityUtils.Heal(Character, CreamData.HealingPrayerAmount, CreamMovesetSoundsFolder.Glide.Woosh)
			if HealedAmount then
				SendData.HealAmount = HealedAmount
			else
				SendData.HealAmount = 0
			end			
			Network.packets.ServerHeal.sendTo(SendData, Player)
			task.wait(1)
		end
	end
end)

return 0