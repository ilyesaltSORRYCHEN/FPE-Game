--!strict

--[[
	The Handler for the Springs In-Game.
	Author: @sanshack
]]

local SpringModule = {}

local Players			   	= game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage	= game:GetService('ReplicatedStorage')
local RunService	   	= game:GetService('RunService')
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local UtilFolder = Shared.Utilities
local Assets = Shared.Assets

local Network = require(Shared.BaseNetwork)
local Utilities	= require(UtilFolder.Utilities)
local SoundUtilities	= require(UtilFolder.SoundUtilities)

local Sounds = Assets.Sounds

local SpringCDHandler = false

local function TweenCooldownHighlight(Highlight : Highlight, IsCooldown : boolean?)
	TweenService:Create(Highlight, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		FillTransparency = IsCooldown and 0.5 or 1;
		OutlineTransparency = IsCooldown and 0 or 1;
	}):Play()
end

function SpringModule:Check(Spring : typeof(Assets.VFX.SpringPad))
	local Player 	= Players.LocalPlayer :: Player
	local Character = Player.Character
	
	if not Character then
		return
	end
	
	local Root : BasePart  = Character:FindFirstChild("HumanoidRootPart") :: BasePart

	local overlapParams = OverlapParams.new()
	overlapParams.FilterDescendantsInstances = {Character}
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	local CharacterNumberOfPartsInSpring = workspace:GetPartsInPart(Spring.Trigger, overlapParams)
	
	if SpringCDHandler then return end

	local SpringPower = Spring:GetAttribute("Power")
	
	if not SpringPower then
		warn("No SpringPower attribute (should be a Vector3)")
		return
	end
	
	local Trigger = Spring.Trigger :: BasePart
	
	if #CharacterNumberOfPartsInSpring > 0 then
		SpringCDHandler = true
		
		TweenCooldownHighlight(Spring.Base.Highlight, true)
		
		SoundUtilities.PlaySound(Trigger, Sounds.SFX.Spring, true)
		
		task.delay(Spring:GetAttribute("Cooldown"), function()
			TweenCooldownHighlight(Spring.Base.Highlight, false)
			SpringCDHandler = nil
		end)
		
		task.spawn(function()
			local Velocity : BodyVelocity = Utilities.Make("BodyVelocity", {
				MaxForce = Vector3.new(50000, 50000, 50000) * 1000;
				Parent = Root
			}) :: BodyVelocity
			
			Velocity.Velocity = Vector3.new(SpringPower.X, SpringPower.Y, SpringPower.Z)
			
			task.wait(0.1)
			
			Velocity:Destroy()
			return
		end)
	end
end

return SpringModule