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
local ClientSystems = Shared.ClientSystems

local SpringHandlerFolder = ClientSystems.Environment.SpringHandler
local SpringAnimations = SpringHandlerFolder.Animations
local SpringHandler = require(SpringHandlerFolder.SpringHandler)

local Network = require(Shared.BaseNetwork)

function SpringModule:Init()
	Network.Map.packets.Springs.listen(function(GivenSprings, Player)
		local CurrentSprings = {}
		
		if #GivenSprings <= 0 then
			return
		end
		
		local IdleAnimation = SpringAnimations:FindFirstChild("Idle")
		local TriggerAnimation = SpringAnimations:FindFirstChild("Trigger")
		
		for _, SpringData in GivenSprings do
			local NewSpringPad = Assets.VFX.SpringPad:Clone()
			NewSpringPad.Parent = workspace.Map.Game.Springs
			
			NewSpringPad:SetAttribute("Power", SpringData.Power or Vector3.new(0, 75, 0))
			NewSpringPad:SetAttribute("Cooldown", SpringData.Cooldown or 5)
			
			local Color = NewSpringPad:GetAttribute("Power").Y >= Vector3.new(0, 120, 0).Y and Color3.fromRGB(195, 40, 3) or Color3.fromRGB(255, 175, 0)
			NewSpringPad:PivotTo(SpringData.CFrame * CFrame.new(0, 1.5, 0))
			NewSpringPad.Base.Color = Color
			
			local AnimationController = NewSpringPad.AnimationController
			local IdleTrack = AnimationController.Animator:LoadAnimation(IdleAnimation)
			IdleTrack.Priority = Enum.AnimationPriority.Idle
			IdleTrack.Looped = true
			IdleTrack:Play()
			
			local TriggerTrack = AnimationController.Animator:LoadAnimation(TriggerAnimation)
			TriggerTrack.Priority = Enum.AnimationPriority.Action
			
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