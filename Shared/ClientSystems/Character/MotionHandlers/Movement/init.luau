--!strict


local RunService		: RunService		= game:GetService("RunService")
local ReplicatedStorage 				    = game:GetService("ReplicatedStorage")
local uis									= game:GetService('UserInputService')

local Shared 	= ReplicatedStorage.Shared


local SettingsModule = require(Shared.ClientSystems.Player.Settings.Settings)
local Functions      = require(Shared.Utilities.Utilities)
local SoundUtils	 = require(Shared.Utilities.SoundUtilities)
local Utilities		 = require(Shared.Utilities.Utilities)
local SharedTypes	 = require(Shared.SharedTypes)

local Action = Shared.Remotes.Action
local _insrt = table.insert

local MovementHandler = {}



function MovementHandler.RollHandler(Actor : SharedTypes.Actor<"Roll">
) : ({RBXScriptConnection}?)
	
	local Character : Model			 = Actor.Rig :: Model
	local Hum		: Humanoid 		 = Character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	local Root		: BasePart		 = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	local RollTrack : AnimationTrack = Actor.AnimationTracks.Roll
	local Connections : {RBXScriptConnection} = {}
	
	if not Hum then return nil  end 
	local _rollqueued
	
	
	--Queue a roll to happen..
	local function QueueRoll(Hum : Humanoid)
		if _rollqueued then return end 
		_rollqueued = true 
		
		local Connection : RBXScriptConnection
		Connection = Hum.StateChanged:Connect(function(_, State)
			if State ~= Enum.HumanoidStateType.Landed then return end 
			Root:ApplyImpulseAtPosition(Root.Position, Root.CFrame.LookVector * 50)
			
			RollTrack:Play(nil, 7, 1)
			task.delay(RollTrack.Length / 1.3, function()
				RollTrack:Stop(1)
			end)
			Connection:Disconnect()
			RollTrack.Ended:Once(function()
				_rollqueued = false
			end)
		end)
		
		
	end
	
	_insrt(Connections :: {any}, Hum.StateChanged:Connect(function(State : Enum.HumanoidStateType)
		if State == Enum.HumanoidStateType.Jumping then 
			task.delay(0.4, function()
				if Hum.FloorMaterial == Enum.Material.Air then 
				local ray = workspace:Raycast(Root.Position, Vector3.new(0, -9999999, 0), Utilities.GetRaycastParams(Character))
				if ray then 
					local distance : number = (ray.Position - Root.Position).Magnitude
					
					if distance >= 45 and not Actor.StateMachine:IsState("UsingAbility") then 
						QueueRoll(Hum)
						
					end					
					
				end
				end
			end)
		end
		
		
	end) :: any)
	
	
	return Connections :: ({RBXScriptConnection});
end;


--Deal with character movement animations
function MovementHandler.SprintHandler(
	StateMachine			: SharedTypes.StateMachine<string>, 
	Character				: Model, 
	Animations : {
		Sprint : AnimationTrack
	},
	FootstepSounds 			: Folder | Sound,
	Data : {[any] : any}) : ({[number] : RBXScriptConnection})
	
	Animations.Sprint.Priority = Enum.AnimationPriority.Action


	local Connections: {[number] : RBXScriptConnection} = {}

	local Hum		: Humanoid	    = Character:WaitForChild("Humanoid") :: Humanoid
	local Root		: BasePart      = Character:WaitForChild("HumanoidRootPart")						   :: BasePart
	local Animator  : Animator?  	= Hum:FindFirstChildWhichIsA("Animator")	   :: Animator
	local Cam 		: Camera?		= workspace.CurrentCamera 					   :: Camera?
	local SprintInputInfo               = {IsSprinting = false}
	local MovementStats = Data.Stats


	if FootstepSounds then
		MovementHandler.FootstepSounds(Animations.Sprint, FootstepSounds, Root, "Step", Animations)
		MovementHandler.FootstepSounds(Animations.Sprint, FootstepSounds, Root, "step", Animations)
	end
	
	
	--Guard clause
	if not MovementStats or not MovementStats.Speed then 
		return;
	end;
	
	table.insert(Connections, RunService.RenderStepped:Connect(function()
		local Speed 		 : number  = Hum.MoveDirection.Magnitude
		local IsHoldingShift : boolean = uis:IsKeyDown(Enum.KeyCode.LeftShift)
		local StopSprintConditions = Speed < 0.5 and StateMachine:IsState("Idle") or not IsHoldingShift and StateMachine:IsState("Idle") or Hum.FloorMaterial == Enum.Material.Air and StateMachine:IsState("Idle")
		
		
		
		if Speed > 0.5  and not Animations.Sprint.IsPlaying and StateMachine:IsState("Idle") and IsHoldingShift and Hum.FloorMaterial ~= Enum.Material.Air  then 
			
			if Data.DisplayName == "2011X" or Data.DisplayName == "Sonic" then 
				Animations.Sprint:Play(nil, nil, 2)
				Hum.WalkSpeed = MovementStats.SprintSpeed
			else 
				Animations.Sprint:Play()
				Hum.WalkSpeed = MovementStats.SprintSpeed
			end;
			
		elseif StopSprintConditions  and Hum.FloorMaterial ~= Enum.Material.Air then
			Hum.WalkSpeed = MovementStats.Speed :: number
			Animations.Sprint:Stop()
		elseif Hum.FloorMaterial == Enum.Material.Air then 
			Animations.Sprint:Stop()
		end;
		
	end))
	
	

	return  Connections :: {[number] : RBXScriptConnection};
end;



--[[
	Connects a signal to play sounds everytime the step animationevent is reached.
]]
function MovementHandler.FootstepSounds(Track : AnimationTrack, Sound : Folder | Sound, Origin : BasePart, stepOrStep : string?)
	local Connections = {}
	
	local Char					= Origin.Parent :: Model
	local Hum 		 : Humanoid = Char:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	stepOrStep = stepOrStep or "step"
	Connections[#Connections + 1] = Track:GetMarkerReachedSignal(stepOrStep):Connect(function()
		if Hum.FloorMaterial == Enum.Material.Air then return end
		SoundUtils.PlaySound(Origin, Sound, true)
		Action:FireServer("Footstep", Sound)
	end)
	
	

	Origin.Destroying:Once(function()
		Functions.DisconnectConnections(Connections)
	end)
end;


return MovementHandler
