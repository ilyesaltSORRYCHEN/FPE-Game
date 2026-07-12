--!strict
--!optimize 2

--[[
	The Handler for the Springs In-Game.
	Author: @sanshack
]]

local SpringModule = {}

local Players			   	= game:GetService("Players")
local ReplicatedStorage	= game:GetService('ReplicatedStorage')
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local UtilFolder = Shared.Utilities
local Assets = Shared.Assets

local Utilities	= require(UtilFolder.Utilities)
local SoundUtilities	= require(UtilFolder.SoundUtilities)

local Sounds = Assets.Sounds

local springCDHandler = false -- Global cooldown for all springs

local function TweenCooldownHighlight(Highlight : Highlight, IsCooldown : boolean?)
	TweenService:Create(Highlight, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		FillTransparency = IsCooldown and 0.5 or 1;
		OutlineTransparency = IsCooldown and 0 or 1;
	}):Play()
end

local player 	= Players.LocalPlayer :: Player
local character = player.Character or player.CharacterAdded:Wait()

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Include
overlapParams.FilterDescendantsInstances = {character}

player.CharacterAdded:Connect(function(char: Model)
	overlapParams.FilterDescendantsInstances = {char}
	character = char
end)
function SpringModule:Check(Spring : typeof(Assets.VFX.SpringPad))	
	if springCDHandler then return end
	local characterNumberOfPartsInSpring = workspace:GetPartsInPart(Spring.Trigger, overlapParams)

	local springPower = Spring:GetAttribute("Power")
	
	if not springPower then
		warn("No SpringPower attribute (should be a Vector3!)")
		return
	end
	
	local trigger = Spring.Trigger :: BasePart
	
	if #characterNumberOfPartsInSpring > 0 then
		springCDHandler = true
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart

		TweenCooldownHighlight(Spring.Base.Highlight, true)
		
		SoundUtilities.PlaySound(trigger, Sounds.SFX.Spring, true)
		
		task.delay(Spring:GetAttribute("Cooldown"), function()
			TweenCooldownHighlight(Spring.Base.Highlight, false)
			springCDHandler = nil
		end)
		local linearVelo = Instance.new("LinearVelocity")
		linearVelo.Attachment0 = root:FindFirstChildOfClass("Attachment") :: Attachment
		linearVelo.RelativeTo = Enum.ActuatorRelativeTo.World
		linearVelo.VectorVelocity = Vector3.new(springPower.X, springPower.Y, springPower.Z)
		linearVelo.MaxForce = 100000
		linearVelo.Parent = root

		task.delay(.1, function()
			linearVelo:Destroy()
		end)

	end
end

return SpringModule