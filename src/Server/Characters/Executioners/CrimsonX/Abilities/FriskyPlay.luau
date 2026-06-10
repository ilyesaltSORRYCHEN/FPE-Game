--!strict

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local CrimsonXFolder = Shared.Characters.Executioners.CrimsonX
local UtilFolder = Shared.Utilities
const Services = Shared.Services

local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)

local VFX = CrimsonXFolder.VFX
local Sounds = CrimsonXFolder.Sounds
local Models = CrimsonXFolder.Models
local Dependencies = CrimsonXFolder.Dependencies

local Network = require(Dependencies["CrimsonX.Network"])

local MaxClones = 4

Network.packets.Frisky_Play.listen(function(_, Player)
	local Character = Player.Character
	
	if not Character then
		return
	end
	
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Animator = Humanoid:FindFirstChildOfClass("Animator") :: Animator
	
	local SideIndex = 1
	local Index = 1
	local UpdatedCFrame = Root:GetPivot()
	
	local CloneFolder = Instance.new("Folder")
	CloneFolder.Parent = workspace.Map.Game.Objects
	
	for i = 1, MaxClones do
		local NewClone = Models:FindFirstChildOfClass("Model"):Clone()
		
		local RootClone = NewClone:FindFirstChild("HumanoidRootPart")
		local HumanoidClone = NewClone:FindFirstChild("Humanoid")
		local AnimatorClone = HumanoidClone:FindFirstChildOfClass("Animator")
		
		local FriskyStance = AnimatorClone:LoadAnimation(CrimsonXFolder.Animations.Moveset.FriskyStance)
		FriskyStance.Looped = true
		
		
		RootClone.Anchored = true
		NewClone.Parent = CloneFolder
		Utilities:VFX(NewClone.VFX, true)
		Utilities:VFX(NewClone.VFX.Attachment, true)
		SoundUtilities.PlaySound(RootClone, Sounds.Moveset.Beacon.Teleport, true)
		FriskyStance:Play()
		
		
		SideIndex *= -1
		print(SideIndex)
		
		if i % 2 == 1 then
			Index += 1
		end
		
		local Offset = (Index * 4) * SideIndex
		
		UpdatedCFrame = UpdatedCFrame * CFrame.new(Offset, 0, 0)
		RootClone.CFrame = UpdatedCFrame
		
		task.wait(0.45)
	end
	
	task.delay(12, function()
		CloneFolder:Destroy()
	end)
end)

return 0