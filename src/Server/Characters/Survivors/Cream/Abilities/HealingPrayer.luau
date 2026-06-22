--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players 			= game:GetService("Players")
local TweenService		= game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamDependencies = CreamFolder.Dependencies
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local CreamMovesetSoundsFolder = CreamFolder.Sounds.Moveset

local CreamData	= require(CreamDependencies["Cream.Data"])
local Network 	= require(CreamDependencies["Cream.Network"])

local Beam : Beam? = nil


function DestroyLightBeam()
	if not Beam then return end
	Beam:Destroy()
	Beam = nil
end


function LightBeam(Origin : BasePart, Target : BasePart)
	if not Beam then
		Beam = Instance.new("Beam")
		Beam.Enabled = true
		Beam.Transparency = NumberSequence.new(0)
		Beam.Width0 = 1
		Beam.Width1 = 1
		Beam.LightEmission = 1
		Beam.LightInfluence = 1
		Beam.Parent = Origin
		Beam.Color = ColorSequence.new(Color3.fromRGB(0, 255, 0))
		Beam.Texture = "rbxassetid://12788868051"
		Beam.TextureMode = Enum.TextureMode.Stretch
		Beam.TextureLength = 5
		Beam.TextureSpeed = 0.6
		Beam.FaceCamera = true
	end
	
	Beam.Attachment0 = Instance.new("Attachment", Origin)
	Beam.Attachment1 = Instance.new("Attachment", Target)
end


Network.packets.HealingPrayer.listen(function(Data, Player)
	if not Data.LightBeamSwitch then
		DestroyLightBeam()
		return
	end

	-- Start the Heal sequence of Cream
	local Character = Player.Character :: Model
	if not Character then warn("[Server] Couldn't find Character for Cream HealingPrayer") return end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	if not Humanoid or not Root then return end

	local TargetCharacter = Data.TargetCharacter :: Model
	local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
	local TargetRoot = TargetCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
	if not TargetCharacter or not TargetHumanoid then return end

	print("[Server] Used ability HealingPrayer. Heal started")

	-- TODO: Link Beam thingy, idk how to do it, i'll look into it
	task.spawn(function()
		LightBeam(Root, TargetRoot)
	end)

	local SendData : any = {}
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