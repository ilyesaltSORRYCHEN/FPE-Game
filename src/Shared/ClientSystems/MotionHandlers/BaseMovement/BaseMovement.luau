--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService('UserInputService')

local Shared 	= ReplicatedStorage.Shared
local UtilFolder = Shared.Utilities
local Packages = Shared.Packages
local Services = Shared.Services

local Network		= require(Shared.BaseNetwork)
local SharedTypes	 = require(Shared.Types)

local KeybindService = require(Services.KeybindService.KeybindService)
local Utilities		 = require(UtilFolder.Utilities)

local MovementHandler = {}


local function TweenFOV(Multiplier : NumberValue, Value : number)
	TweenService:Create(Multiplier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		["Value"] = Value;
	}):Play()
end

function MovementHandler.SprintHandler(
	StateMachine			: SharedTypes.StateMachine<"Idle" | "Ability">, 
	Character				: Model, 
	Animations              : { Run : AnimationTrack },
	FootstepSounds 			: Folder | Sound,
	Data                    : {[any] : any},
	actorMultipliers        : SharedTypes.CharacterActorMultipliers)

	Animations.Run.Priority = Enum.AnimationPriority.Action2
	
	local Connections: {RBXScriptConnection} = {}

	local Hum		: Humanoid	    = Character:WaitForChild("Humanoid") :: Humanoid
	local Root		: BasePart      = Character:WaitForChild("HumanoidRootPart")						   :: BasePart
	local Animator  : Animator?  	= Hum:FindFirstChildWhichIsA("Animator")	   :: Animator
	local MovementStats = Data.Stats :: {Speed : number, SprintSpeed : number, AnimationSpeed : number}
	
	--local SprintFOVMultiplier = Utilities:NewMultiplier(Character, "FieldOfView", "Sprint", 1)

	local speedMultipliers = actorMultipliers.Speed
	speedMultipliers:AddMultiplier("Sprint", 1)
	
	local fovMultipliers = actorMultipliers.FieldOfView
	fovMultipliers:AddMultiplier("Sprint", 1)

	for _, Step : "Step" | "step" in {"Step", "step"} do
		MovementHandler.FootstepSounds(Animations.Run, FootstepSounds, Root, Step, Animations)
	end
	local alreadySprinted = false
	table.insert(Connections, RunService.RenderStepped:Connect(function()
		local IsSprinting = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		local Speed 		 : number  = Hum.MoveDirection.Magnitude
		local Run = Animations.Run
		local StopSprintConditions = Speed < 0.5 and Run.IsPlaying and StateMachine:IsState("Idle") or not IsSprinting
		
		if Speed > 0.5  and not Run.IsPlaying and StateMachine:IsState("Idle") and IsSprinting and not alreadySprinted then 
			if Hum.FloorMaterial ~= Enum.Material.Air then
				Run:Play(nil, nil, MovementStats.AnimationSpeed or 1)
			end
			fovMultipliers:TweenMultiplier("Sprint", 1.15, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			speedMultipliers:ModifyMultiplier("Sprint", MovementStats.SprintSpeed / MovementStats.Speed)
			alreadySprinted = true
			return
		elseif StopSprintConditions and Hum.FloorMaterial ~= Enum.Material.Air and alreadySprinted then
			print("bo")
			fovMultipliers:TweenMultiplier("Sprint", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			speedMultipliers:ModifyMultiplier("Sprint", 1)
			Run:Stop()
			alreadySprinted = false
			return
		elseif Animations.Run.IsPlaying and StateMachine:IsState("Ability") or Hum.FloorMaterial == Enum.Material.Air and alreadySprinted then 
			fovMultipliers:TweenMultiplier("Sprint", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, true, true)
			Run:Stop()
			alreadySprinted = false
			return
		end;
	end))

	return Connections :: {[number] : RBXScriptConnection};
end;



--[[
	Connects a signal to play sounds everytime the step animationevent is reached.
]]
function MovementHandler.FootstepSounds(Track : AnimationTrack, Sound : Folder | Sound, Origin : BasePart, stepOrStep : string?)
	local Connections = {}
	
	local Char					= Origin.Parent :: Model
	local Player = Players:GetPlayerFromCharacter(Char)
	local Hum 		 : Humanoid = Char:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	stepOrStep = stepOrStep or "step"
	Connections[#Connections + 1] = Track:GetMarkerReachedSignal(stepOrStep):Connect(function()
		if Hum.FloorMaterial ~= Enum.Material.Air then
			Network.Utilities.packets.Sound.send({
				Origin = Origin;
				Sound = Sound;
				Play = true;
			}, Player)
		end
	end)
end;


return MovementHandler
