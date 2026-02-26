--!strict
type KnuxAnimNames = "Climb" | "Run" | "Idle" | "Walk" | "punch" | "Glide" | "Climb" | "Jump" | "Fall" | "Punch" | "Focus"

local UserInputService   = game:GetService('UserInputService')
local RunService	     = game:GetService('RunService')
local ReplicatedStorage  = game:GetService('ReplicatedStorage')

local Shared 			 = ReplicatedStorage.Shared
local Assets			 = Shared.Assets
local Remotes			 = Shared.Remotes
local Actors			 = Assets.Actors
local MovesetComponents  = Actors.Components


local FSMTypes			 = require(Shared.Services.StateMachine.Components.Types)
local Utilities			 = require(Shared.Libraries.Utilities)
local SharedFlashObjects = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	 = require(Shared.SharedTypes)
local SoundUtilities	 = require(MovesetComponents.SoundUtilities)
local Movement			 = require(MovesetComponents.Movement)
local CameraFuncs		 = require(MovesetComponents.CameraFuncs)
local SharedStates		 = require(MovesetComponents.StateHelpers)
local BetterAnimate      = require(MovesetComponents.BetterAnimate)

local ActionRemote	 	 = Remotes.Action
local StateRemote		 = Remotes.State
local Replicator		 = Remotes.Replicator

local KnucklesMovesetUtils				 = require(script.Parent.MovesetDependencies.Utilities)
local Data				 = require(script.Parent.Data)

local KnucklesSounds	 = script.Parent.Parent.Sounds
local KnucklesVfx		 = script.Parent.Parent.Vfx

local Plr	= game.Players.LocalPlayer
local Mouse = Plr:GetMouse()
local Cam   = workspace.CurrentCamera

local KnucklesMoveset = {}




--[[
	Knux's Glide passive.
]]
function KnucklesMoveset.Glide(Actor : SharedTypes.Actor<KnuxAnimNames>)  : ({RBXScriptConnection}, {IsGliding: boolean, IsWallPinned: boolean, WallPinCount: number}, {})
	local Character = Actor.Rig
	local Statemachine = Actor.StateMachine
	local Hum  : Humanoid  = Character:WaitForChild("Humanoid")			:: Humanoid
	local Root : BasePart  = Character:WaitForChild("HumanoidRootPart") :: BasePart
	local Animations  = Actor.AnimationTracks
	local Connections: {RBXScriptConnection} = {}
	local IsAirborne = false
	local GlideData = {IsGliding = false, IsWallPinned = false, WallPinCount = 0}

	table.insert(Connections, Hum.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Jumping
			or newState == Enum.HumanoidStateType.Freefall then
			IsAirborne = true
		else 
			IsAirborne = false
			GlideData.WallPinCount = 0
		end
	end))

	--local WallPinnedTrack = Animations.WallPinned
	local WallPinnedTrack : AnimationTrack  = Animations.Climb :: AnimationTrack
	--local GlideTrack = Animations.Glide
	local GlideTrack 	  : AnimationTrack	= Animations.Glide		:: AnimationTrack

	--Creating raycastparams
	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {Character}

	local Velocity:BodyVelocity = Utilities.Make("BodyVelocity", {MaxForce = Vector3.new(50000, 50000, 50000) * 1000, Parent = workspace}) :: BodyVelocity

	-- knux stick to the wall
	table.insert(Connections, RunService.Heartbeat:Connect(function()
		if IsAirborne then
			if GlideData.IsWallPinned or GlideData.WallPinCount >= Data.Stats.MaxNbPin then return end
			local ray = workspace:Raycast(Root.Position, Root.CFrame.LookVector * 4, Params)

			if ray then
				local directionToLook = ray
				GlideData.WallPinCount += 1
				GlideData.IsWallPinned = true
				Hum.WalkSpeed = 0
				--SoundUtilities.PlaySound(Root, KnucklesSounds.WallPinned, true)
				KnucklesMovesetUtils.UpdateWallPinned(Root, Velocity, WallPinnedTrack, Data.Stats.PinDescent, directionToLook)
				task.wait(0.1)

				local WallPinConnection : RBXScriptConnection
				WallPinConnection = RunService.Heartbeat:Connect(function(dt)
					if not GlideData.IsWallPinned or not IsAirborne or not ray then
						Velocity.Parent = workspace
						GlideData.IsWallPinned = false
						Statemachine:Switch("Idle")
						WallPinnedTrack:Stop()
						WallPinConnection:Disconnect()
						return
					end
					KnucklesMovesetUtils.UpdateWallPinned(Root, Velocity, WallPinnedTrack, Data.Stats.PinDescent, directionToLook)
					ray = workspace:Raycast(Root.Position, -Root.CFrame.LookVector * 4, Params)
				end)
				return
			end
		end
	end))

	-- knux jump from wall pin
	table.insert(Connections, UserInputService.InputBegan:Connect(function(inp)
		if GlideData.IsGliding then return end
		if GlideData.IsWallPinned and inp.KeyCode == Enum.KeyCode.Space then
			GlideData.IsWallPinned = false

			WallPinnedTrack:Stop()
			GlideData.IsGliding = true
			local Elapsed = 0
			Hum.WalkSpeed = 2


			local GlideConnection
			GlideConnection = RunService.Heartbeat:Connect(function(dt)
				if GlideData.IsWallPinned or not GlideData.IsGliding or not IsAirborne or Data.Stats.GlideTime - Elapsed <= 0 then
					Velocity.Parent = workspace
					GlideData.IsGliding = false
					Statemachine:Switch("Idle")
					GlideTrack:Stop()		
					GlideConnection:Disconnect()
					return
				end

				if Elapsed >= 0.1 then
					KnucklesMovesetUtils.UpdateGlide(Root, Velocity, GlideTrack, Data.Stats.GlideDescent, Data.Stats.GlideSpeed)
				else
					KnucklesMovesetUtils.UpdateGlide(Root, Velocity, GlideTrack, 0, 150)
				end
				Elapsed += dt
			end)
		end
	end))
	return Connections :: {RBXScriptConnection}, GlideData :: any;
end;

--Initialize passives.
function KnucklesMoveset.Start(Actor : SharedTypes.Actor<KnuxAnimNames>, SkillData)
	KnucklesMoveset.Glide(Actor)
	
end



--It puts self as the first argument

local function _togglevelocityhumstates(Hum : Humanoid, Toggle : boolean) : ()
	Hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, Toggle)
	Hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, Toggle)
	Hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, Toggle)
end;

--[[
	Knuckles' punch.
]]
function KnucklesMoveset.Punch(Actor : SharedTypes.Actor<KnuxAnimNames>, 
	CooldownObj 	: SharedTypes.CooldownObject,
	DefaultDuration : number
	
)	 : (RBXScriptConnection?)
	local StateMachine = Actor.StateMachine
	local AnimTracks   = Actor.AnimationTracks
	
	--If we're on cooldown, or already using an ability, return.
	if CooldownObj:IsActive() or StateMachine:IsState("UsingAbility") then 
		return nil;
	end;
	StateMachine:Switch("UsingAbility", Data.StateObjects.Punch :: SharedTypes.UsingAbilityState)
	
	local Knuckles	 = Actor.Rig	:: SharedTypes.LivingEntity
	local Root		 = Knuckles.PrimaryPart :: BasePart
	local Hum		 = Knuckles.Humanoid	:: Humanoid
	
	ActionRemote:FireServer("Punch Start")
	Utilities:Flash(Knuckles, SharedFlashObjects["Grab Flash"])
	
	
	local Punch        : AnimationTrack     = AnimTracks.Punch.punch 			  :: AnimationTrack
	local PunchIdle    : AnimationTrack	    = AnimTracks.Focus.Idle 			  :: AnimationTrack
	local PunchWalk    : AnimationTrack	    = AnimTracks.Focus.Walk 			  :: AnimationTrack
	local SavedFov     : number = Cam.FieldOfView
	CameraFuncs.Zoom(Cam, TweenInfo.new(0.9, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 25)
	BetterAnimate:SetTracks("Idle", PunchIdle)
	BetterAnimate:SetTracks("Walk", PunchWalk)

	SoundUtilities.PlaySound(Root, KnucklesSounds["Knuckles Punch start"], true)
	
	local PunchCharge  : number = 0
	local PunchChargeConnection : RBXScriptConnection 
	local PunchInputConnection  : RBXScriptConnection
	local inputconn 		    : RBXScriptConnection
	
	inputconn = UserInputService.InputBegan:Connect(function(inp : InputObject)
		if inp.KeyCode == Data.Skills[1].Keybind then 
			KnucklesMovesetUtils.EndPunch(Knuckles, AnimTracks, StateMachine, CooldownObj, 6, SavedFov, PunchInputConnection, PunchChargeConnection, inputconn)
		end;
	end)
	
	PunchInputConnection = Mouse.Button1Down:Connect(function()
		inputconn:Disconnect()
		Punch:Play()
		_togglevelocityhumstates(Hum, false)
		Hum:ChangeState(Enum.HumanoidStateType.Physics)
		Root.AssemblyLinearVelocity =
			Root.CFrame.LookVector * 90 + Vector3.new(0, 50, 0)
		CameraFuncs.Zoom(Cam, TweenInfo.new(0.9, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 90)
		
		task.delay(1, function()
			_togglevelocityhumstates(Hum, true)
			
			Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			
			Root.AssemblyLinearVelocity = Vector3.zero
			task.wait(0.1)
		end)
		
		SoundUtilities.PlaySound(Root, KnucklesSounds.Grunt, true)
		ActionRemote:FireServer("Punch")
		CooldownObj:SetTimer(DefaultDuration)
		StateMachine:Switch("Idle")
		BetterAnimate:SetTracks("Idle", AnimTracks.Default.Idle)
		BetterAnimate:SetTracks("Walk", AnimTracks.Default.Walk)
		
		task.delay(0.9, function()
			CameraFuncs.Zoom(Cam, TweenInfo.new(0.9, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), SavedFov)
		end)
		
		KnucklesMovesetUtils.RemovePunchVfx(Knuckles)
		
		PunchInputConnection:Disconnect()
	end)

	--if it wasn't obvious Im rushing this a lot
	local Now		= workspace:GetServerTimeNow()
	PunchChargeConnection = RunService.RenderStepped:Connect(function()
		local Elapsed = workspace:GetServerTimeNow() - Now :: number
		PunchCharge = Elapsed
		
		if Elapsed >= 5 then 
			
			ActionRemote:FireServer("Punch Charged")
			Utilities:Flash(Knuckles, SharedFlashObjects["Charge Flash"])
			SoundUtilities.PlaySound(Root, KnucklesSounds["Charged Punch"], true)
			PunchChargeConnection:Disconnect()
			KnucklesMovesetUtils.SetPunchVfx(Knuckles.Hand1)
			KnucklesMovesetUtils.SetPunchVfx(Knuckles.Hand2)
			return;
		end;
		
		if not StateMachine:IsState("UsingAbility") then 
			PunchChargeConnection:Disconnect()
		end;
	end)
	
	
end;



return KnucklesMoveset