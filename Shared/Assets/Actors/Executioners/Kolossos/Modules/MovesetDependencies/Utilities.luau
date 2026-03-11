local UserInputService 	  = game:GetService('UserInputService')
local RunService	 	  = game:GetService('RunService')
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')

local Shared 			  = ReplicatedStorage.Shared
local Services			  = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)

local Utilities			  = Services.Utilities
local SharedTypes		  = require(Shared.SharedTypes)
local SoundUtilities	  = require(Shared.Utilities.SoundUtilities)
local Flashes			  = require(Shared.SharedObjects.FlashInfoObjects)
local CameraFuncs		  = Services.CameraFunctions
local SharedStates		  = Services.StateObjectHelpers


local ActionRemote	 	  = Shared.Remotes.Action
local StateRemote		  = Shared.Remotes.State
local Replicator		  = Shared.Remotes.Replicator
local Sounds			  = script.Parent.Parent.Parent.Sounds
local ChargeVfx			= script.Parent.Parent.Parent.Vfx.Charge



local KolossosMovesetUtils = {}


--[[
	Update function for Kolossos's climb.
]]
function KolossosMovesetUtils._updateclimb(Root : BasePart, Velocity : BodyVelocity, ClimbTrack : AnimationTrack) : ()
	if not ClimbTrack.IsPlaying then ClimbTrack:Play() end
	local IsHoldingW, IsHoldingS = UserInputService:IsKeyDown(Enum.KeyCode.W), UserInputService:IsKeyDown(Enum.KeyCode.S)

	if IsHoldingW then 
		if Velocity.Parent ~= Root or Velocity.Velocity ~= Vector3.new(0, 70, 0) then
			Velocity.Parent = Root
			if not ClimbTrack.IsPlaying or ClimbTrack.Speed <= 0.5 then ClimbTrack:AdjustSpeed(1) end
			Velocity.Velocity = Vector3.new(0, 70, 0)
		end
	elseif IsHoldingS then
		if Velocity.Parent ~= Root or Velocity.Velocity ~= Vector3.new(0, -50, 0) then
			if ClimbTrack.Speed ~= -1 then  ClimbTrack:Play() ClimbTrack:AdjustSpeed(-1)  end
			Velocity.Velocity = Vector3.new(0, -50, 0)
			Velocity.Parent = Root
		end
	elseif not IsHoldingW and not IsHoldingS then
		if ClimbTrack.Speed ~= 0 then ClimbTrack:AdjustSpeed(0)  end
		Velocity.Velocity = Vector3.new(0, 0, 0)
	end
end



function KolossosMovesetUtils._grabpunchvfx(Victim : Model)
	local Effect = ChargeVfx.ChargeVFX:Clone()
	Effect.Parent = Victim.PrimaryPart
	Effect.Blood.Enabled = true
	Effect.Wind.Enabled  = true
	Effect.Wind:Emit(1)
	Effect.Blood:Emit(45)
	task.delay(0.2, function()
		Effect:Destroy()
	end)
end;


--[[
	The cframe logic/collision handling for Kolossos's grab hold.
	@param Actor - Player's Actor object.
	@param Armbone - The Kolossos's Arm bone
	@param GrabConnections - Table of RBXScriptConnections to be disconnected when grab ends.
]]
function KolossosMovesetUtils._grabpart2logic(Actor : SharedTypes.Actor<string>, ArmBone : Bone, VictimRoot : BasePart, GrabConnections : {[number] : RBXScriptConnection}, EndGrab)
	
	if Actor.StateMachine:IsState("Stunned") then 
		Utilities.DisconnectConnections(GrabConnections)
		ActionRemote:FireServer("Grab End")
		return
	end
end


function KolossosMovesetUtils._setchargevfx(Kolossos : Model)
	local Effect = ChargeVfx.ChargeVFX:Clone()
	Effect.Parent = Kolossos:FindFirstChild("Arm2.R" , true)
	Effect.Wind.Enabled = true
end;


--[[
	End's Kolossos's grab.
]]
function KolossosMovesetUtils._endgrab(Actor : SharedTypes.Actor<string>, FadeOutGrabAmbient : Tween, VictimRoot : BasePart, GrabConnections : {[number] : RBXScriptConnection})
	local AnimationTracks 			   = Actor.AnimationTracks
	local HeadIK     : IKControl 	   = Actor.Rig:FindFirstChildWhichIsA("IKControl", true) :: IKControl
	local GrabTrack	 : AnimationTrack  = AnimationTracks.Grab
	local Punch		 : AnimationTrack  = AnimationTracks.Punch
	local GrabEnd	 : AnimationTrack  = AnimationTracks["Grab End"]

	CameraFuncs.Zoom(workspace.CurrentCamera, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), 100)
	FadeOutGrabAmbient:Play()
	
	Utilities		.DisconnectConnections(GrabConnections)
	task.delay(0.4, function()
		ActionRemote	:FireServer("Grab End", game.Players.LocalPlayer:GetMouse().Hit)
	end)
	GrabTrack		:Stop(0.5)
	Punch			:Stop(0.3)
	GrabEnd			:Play(nil, 8, 1)
	GrabEnd:AdjustWeight(2, GrabEnd.Length / 1.6)
	HeadIK.Enabled = false
	VictimRoot.CanCollide = true
	
	
	Actor.StateMachine:Switch('UsingAbility', {AbilityDuration = 1, PreserveAnimations =  true, WalkSpeed = 16})
end


function KolossosMovesetUtils.WallHitWithVictimsChargeEnd(Actor : SharedTypes.Actor<string>, Velocity : BodyVelocity, ArmBone : Bone, FadeOutRoar : Tween, Connection : RBXScriptConnection, ChargeConnections)
	local Root 	   	   : BasePart 		= Actor.Rig.HumanoidRootPart
	local WallSlam	   : AnimationTrack = Actor.AnimationTracks.Slam
	local ChargeImpale : AnimationTrack = Actor.AnimationTracks.ImpaleRun
	task.delay(0.35, function()
		Utilities:Flash(Root.Parent, Flashes["Grab Flash"])
		SoundUtilities.PlaySound(Root, Sounds.Charge["Charge End"], true)
		ActionRemote:FireServer("Kolossos Charge End", Sounds.Charge["Charge End"])
	end)
	--Root.Parent:FindFirstChild("ChargeVFX", true):Destroy()
	WallSlam	:Play(nil, 5, 1)
	FadeOutRoar:Play()
	Velocity    :Destroy()
	Connection  :Disconnect()
	ChargeImpale:Stop()
	Actor.StateMachine:Switch("UsingAbility", {AbilityDuration = WallSlam.Length - 0.15, PreserveAnimations = SharedStates.UsingAbilityPreserveAnims})
end

function KolossosMovesetUtils.ChargeHitHandler(Actor : SharedTypes.Actor<string>, ArmBone : Bone, Params : RaycastParams, PunchShake, Char , ChargeConnections : {[number] : RBXScriptConnection}, Hits)
	local Kolossos = Actor.Rig
	local ChargeTrack  : AnimationTrack = Actor.AnimationTracks.ChargeRun
	local ChargeImpale : AnimationTrack = Actor.AnimationTracks.ImpaleRun


	if ChargeTrack.IsPlaying then ChargeTrack:Stop() end
--	Kolossos:FindFirstChild("Blood", true).Enabled = true
	SoundUtilities.PlaySound(Kolossos.HumanoidRootPart, Sounds.M1Land, true)
	ChargeImpale:Play(0.5, 7, 1)
	table.insert(Hits, Char)

	local VictimRoot : BasePart = Char.HumanoidRootPart
	Params.FilterDescendantsInstances = {Kolossos, Char}
	PunchShake:ShakeOnce(5, 10, 0.1, 0.2)
	ActionRemote:FireServer("Kolossos Charge Hit", Char)
	

	return
end



return KolossosMovesetUtils
