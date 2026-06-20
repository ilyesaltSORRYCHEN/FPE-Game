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

local ChargeSounds = Sounds.Moveset.Charge

Network.packets.Charge.listen(function(Data, Player)
	local Character = Player.Character :: ModelExample
	
	if not Character then
		return
	end
	
	local RootPart = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Torso = Character:FindFirstChild("Torso")
	
	SoundUtilities.PlaySound(RootPart, ChargeSounds.Charging, true)
	
	TweenService:Create(Torso.SurfaceAppearance, TweenInfo.new(1.5), {
		EmissiveStrength = 10;
		EmissiveTint = Color3.fromRGB(255, 65, 70);
	}):Play()
	
	task.delay(Data.Delay, function()
		SoundUtilities.PlaySound(RootPart, ChargeSounds.Release1, true)
		SoundUtilities.PlaySound(RootPart, ChargeSounds.Release2, true)
		SoundUtilities.PlaySound(RootPart, ChargeSounds.Release3, true)
	end)
	
	task.delay(Data.Duration, function()
		TweenService:Create(Torso.SurfaceAppearance, TweenInfo.new(1), {
			EmissiveStrength = 0;
			EmissiveTint = Color3.new(1, 1, 1);
		}):Play()
	end)
end)

type ModelExample = typeof(MetalSonicFolder.Models.MetalSonic)

return 0