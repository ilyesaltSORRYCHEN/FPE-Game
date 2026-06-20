--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local MetalSonicFolder = Shared.Characters.Survivors.MetalSonic
local UtilFolder = Shared.Utilities
const Services = Shared.Services

local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)

local Sounds = MetalSonicFolder.Sounds
local Dependencies = MetalSonicFolder.Dependencies

local Network = require(Dependencies["MetalSonic.Network"])

local RepairSounds = Sounds.Moveset.Repair

Network.packets.Repair.listen(function(AddedHealth, Player)
	local Character = Player.Character
	
	if not Character then
		return
	end
	
	local RootPart = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	
	SoundUtilities.PlaySound(RootPart, RepairSounds.Heal, true)
	Humanoid.Health += AddedHealth
end)

return 0