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


Network.packets.HealingPrayer.listen(function(Data, Player)
	-- Start the Heal sequence of Cream
	local Character = Player.Character :: Model
	if not Character then warn("[Server] Couldn't find Character for Cream HealingPrayer") return end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	if not Humanoid or not Root then return end

	local TargetCharacter = Data.ClosestPlayer.Character :: Model
	local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
	local SendData : any = {}

	print("[Server] Used ability HealingPrayer. Heal started")


	-- TODO: Link Beam thingy, idk how to do it, i'll look into it

	-- TODO: Change the glide woosh sfx to the actual healing sfx
	local HealedAmount = AbilityUtils.Heal(TargetCharacter, CreamData.HealingPrayerAmount, CreamMovesetSoundsFolder.Glide.Woosh)
	if HealedAmount then
		SendData.HealAmount = HealedAmount
	else
		SendData.HealAmount = 0
	end
	Network.packets.ServerHeal.sendTo(SendData, Player)
end)

return 0