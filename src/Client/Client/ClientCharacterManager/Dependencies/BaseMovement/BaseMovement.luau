--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService('UserInputService')

local Shared 	= ReplicatedStorage.Shared

local Types = require(ReplicatedStorage.Shared.Types)
local Network		= require(Shared.BaseNetwork)
local Utilities		 = require(Shared.Utilities.Utilities)
local SharedTypes	 = require(Shared.Types)

--[[
	Unused services:
	local KeybindService = require(Shared.Services.KeybindService.KeybindService)
	local SoundUtils	 = require(Shared.Utilities.SoundUtilities)
	local Default = require(ReplicatedStorage.Shared.Packages.Icon.Features.Themes.Default)
]]

local MovementHandler = {}


local function TweenFOV(multiplier : NumberValue, value : number)
	TweenService:Create(multiplier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		["Value"] = value;
	}):Play()
end;


function MovementHandler.RunHandler(
	statemachine : DefaultStateMachine, 
	character : Model,  
	runTrack : RunTrack, 
	footstepSounds : Sounds, 
	stats : RunHandlerStats, 
	actorMultipliers  : Types.CharacterActorMultipliers) : (Types.ConnectionArray)
	
	runTrack.Priority = Enum.AnimationPriority.Action2
	runTrack.Looped = true
	
	local _connections : Types.ConnectionArray = {}

	local humanoid		= character:WaitForChild("Humanoid") 		 :: Humanoid
	local rootPart		= character:WaitForChild("HumanoidRootPart") :: BasePart
	---UNUSED: local animator    	= humanoid:FindFirstChildWhichIsA("Animator"):: Animator

	local speedMultipliers = actorMultipliers.Speed
	speedMultipliers:AddMultiplier("Sprint", 1)

	local fovMultipliers = actorMultipliers.FieldOfView
	fovMultipliers:AddMultiplier("Sprint", 1)
	
	local estimatedSprintSpeed = stats.RunSpeed / stats.WalkSpeed

	for _, Step : "Step" | "step" in {"Step", "step"} do
		MovementHandler.FootstepSounds(runTrack, footstepSounds, rootPart, Step)
	end;
	
	MovementHandler.Sprinting = false
	local alreadySprinted = false

	table.insert(_connections, RunService.RenderStepped:Connect(function()
		local isHoldingShift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		local moveMagnitude  = humanoid.MoveDirection.Magnitude
		local stopSprint 	 = (moveMagnitude < 0.5 and runTrack.IsPlaying or not isHoldingShift)


		if moveMagnitude >= 0.5 and statemachine:IsState("Idle") and humanoid.FloorMaterial ~= Enum.Material.Air and isHoldingShift and not alreadySprinted then 
			--print("started sprint")
			runTrack:Play(nil, nil, stats.AnimationSpeed or 1)
			fovMultipliers:TweenMultiplier("Sprint", 1.15, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			speedMultipliers:ModifyMultiplier("Sprint", stats.RunSpeed / stats.WalkSpeed)
			alreadySprinted = true
			MovementHandler.Sprinting = true
			return;
		elseif (stopSprint and humanoid.FloorMaterial ~= Enum.Material.Air or statemachine:IsState("Ability")) and alreadySprinted then
			--print("stopped sprint")
			fovMultipliers:TweenMultiplier("Sprint", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			speedMultipliers:ModifyMultiplier("Sprint", 1)
			runTrack:Stop()
			alreadySprinted = false
			MovementHandler.Sprinting = false
			return;
		elseif alreadySprinted and runTrack.IsPlaying and humanoid.FloorMaterial == Enum.Material.Air then
			--print("on the air yet still sprinting")
			--fovMultipliers:TweenMultiplier("Sprint", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			runTrack:Stop()
			return;
		elseif alreadySprinted and not runTrack.IsPlaying and humanoid.FloorMaterial ~= Enum.Material.Air then
			--("back on floor yet still sprinting")
			--fovMultipliers:TweenMultiplier("Sprint", 1.15, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			runTrack:Play(nil, nil, stats.AnimationSpeed or 1)
			return;
		end;
	end))



	return  _connections;
end;



--[[
	Connects a signal to play sounds everytime the step animationevent is reached.
]]
function MovementHandler.FootstepSounds(track : WalkTrack, sound : Sounds, origin : BasePart, stepOrStep : StepMarker?)
	local _connections : Types.ConnectionArray  = {}

	local character	= origin.Parent :: Model
	local player    = Players:GetPlayerFromCharacter(character)
	local humanoid  = character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	stepOrStep = stepOrStep or "step"
	table.insert(_connections, track:GetMarkerReachedSignal(stepOrStep):Connect(function()
		if humanoid.FloorMaterial ~= Enum.Material.Air then
			Network.Utilities.packets.Sound.send({
				Origin = origin;
				Sound = sound;
				Play = true;
			}, player)
		end;
	end))
end;

type Sounds	  = (Sound | Folder)
type WalkTrack= AnimationTrack
type RunTrack = AnimationTrack
type DefaultStateMachine = SharedTypes.StateMachine<"Idle" | "Ability">
type StepMarker		 = ("step" | "Step")
type RunHandlerStats = (Types.SetReadOnly<{
	AnimationSpeed : number, 
	WalkSpeed : number, 
	RunSpeed  : number
}>)

return MovementHandler
