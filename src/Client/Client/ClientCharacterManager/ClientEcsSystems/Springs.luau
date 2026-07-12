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
local Client = script.Parent.Parent.Parent

local UtilFolder = Shared.Utilities
local Assets = Shared.Assets

local SpringHandlerFolder = Client.Environment.SpringHandler
local SpringAnimations = SpringHandlerFolder.Animations
local Utilities = require(ReplicatedStorage.Shared.Utilities.Utilities)
local SpringHandler = require(SpringHandlerFolder.SpringHandler)

local Network = require(Shared.BaseNetwork)

const DEBUG = false

function SpringModule:Init()
	Network.Map.packets.Springs.listen(function(GivenSprings, Player)
		if #GivenSprings == 0 then
			return
		end
		
		local CurrentSprings = {}
		
		local IdleAnimation = SpringAnimations:FindFirstChild("Idle")
		local TriggerAnimation = SpringAnimations:FindFirstChild("Trigger")
		
		for _, SpringData in GivenSprings do
			local NewSpringPad = Assets.VFX.SpringPad:Clone()
			local root = NewSpringPad:FindFirstChild("RootPart") :: BasePart

			if DEBUG and not root then
				warn(`Spring at {SpringData.CFrame.Position} doesn't have a part named RootPart.`)
			end

			NewSpringPad.PrimaryPart = root or NewSpringPad:FindFirstChildOfClass("BasePart") :: BasePart
			NewSpringPad:PivotTo(SpringData.CFrame * CFrame.new(0, 0.75, 0))
			NewSpringPad.Parent = workspace.Map.Game.Springs
			
			local Power = SpringData.Power or Vector3.new(0, 75, 0)
			local Cooldown = SpringData.Cooldown or 5
			local LandingSpot = SpringData.LandingSpot

			NewSpringPad:SetAttribute("Power", Power)
			NewSpringPad:SetAttribute("Cooldown", Cooldown)
			
			if LandingSpot then
				local p1 = Utilities.CreateInvisPart()
				p1.CanQuery = true
				p1.Transparency = .5
				p1.Position = NewSpringPad:GetPivot().Position
				p1.Parent = NewSpringPad

				local a1 = Instance.new("Attachment")
				a1.Name = "a1"
				a1.Parent = p1

				local p2 = Utilities.CreateInvisPart()
				p2.CanQuery = true
				p2.Transparency = .5
				p2.Position = LandingSpot
				p2.Parent = NewSpringPad

				local a2 = Instance.new("Attachment")
				a2.Name = "a2"
				a2.Parent = p2

				local pathLink = Instance.new("PathfindingLink")
				pathLink.Archivable = true
				pathLink.Label = "SpringJump"
				pathLink.Attachment0 = a1
				pathLink.Attachment1 = a2
				pathLink.IsBidirectional = false
				pathLink.Parent = NewSpringPad
				
			elseif DEBUG then
				warn(`Consider placing an attachment called LandingSpot for the spring at {SpringData.CFrame.Position} for pathfinding`)
			end

			local Color = Power.Y >= Vector3.new(0, 120, 0).Y and Color3.fromRGB(195, 40, 3) or Color3.fromRGB(255, 175, 0)
			NewSpringPad.Base.Color = Color
			
			local AnimationController = NewSpringPad.AnimationController
			local IdleTrack = AnimationController.Animator:LoadAnimation(IdleAnimation)
			IdleTrack.Priority = Enum.AnimationPriority.Idle
			IdleTrack.Looped = true
			IdleTrack:Play()
			
			table.insert(CurrentSprings, NewSpringPad)
		end
		
		local Connection = RunService.Heartbeat:Connect(function()
			for _, Spring : typeof(Assets.VFX.SpringPad) in CurrentSprings do
				SpringHandler:Check(Spring)
			end
		end)
		
		task.spawn(function()
			repeat
				task.wait()
			until not workspace.Map.Game:FindFirstChildOfClass("Model")
			Connection:Disconnect()
		end)
	end)
end

return SpringModule