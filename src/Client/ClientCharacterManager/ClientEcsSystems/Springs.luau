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
		if #GivenSprings == 0 then
			return
		end
		
		local CurrentSprings = {}
		
		local IdleAnimation = SpringAnimations:FindFirstChild("Idle")
		local TriggerAnimation = SpringAnimations:FindFirstChild("Trigger")
		
		for _, SpringData in GivenSprings do
			local NewSpringPad = Assets.VFX.SpringPad:Clone()
			NewSpringPad.Parent = workspace.Map.Game.Springs
			
			local Power = SpringData.Power or Vector3.new(0, 75, 0)
			local Cooldown = SpringData.Cooldown or 5
			
			NewSpringPad:SetAttribute("Power", Power)
			NewSpringPad:SetAttribute("Cooldown", Cooldown)
			
			local Color = Power.Y >= Vector3.new(0, 120, 0).Y and Color3.fromRGB(195, 40, 3) or Color3.fromRGB(255, 175, 0)
			NewSpringPad:PivotTo(SpringData.CFrame * CFrame.new(0, 0.75, 0))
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