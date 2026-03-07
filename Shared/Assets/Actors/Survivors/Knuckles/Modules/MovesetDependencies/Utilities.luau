local UserInputService 	  = game:GetService('UserInputService')
local RunService	 	  = game:GetService('RunService')
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')

local Shared			= ReplicatedStorage.Shared

local CharacterServices  = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)
local Utilities			  = CharacterServices.Utilities
local SoundUtilities	  = CharacterServices.SoundUtilities
local CameraFuncs		  = CharacterServices.CameraFunctions
local SharedStates		  = CharacterServices.StateObjectHelpers
local BetterAnimate		  = CharacterServices.BetterAnimate
local SharedFlashObjects  = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes		  = require(Shared.SharedTypes)


local ActionRemote	 	  = Shared.Remotes.Action
local StateRemote		  = Shared.Remotes.State
local Replicator		  = Shared.Remotes.Replicator
local Sounds			  = script.Parent.Parent.Parent.Sounds

local KnucklesVfx		 = script.Parent.Parent.Parent.Vfx

local KnucklesMovesetUtils = {}


--[[
	Update function for Knux's Wall pin.
]]
function KnucklesMovesetUtils.UpdateWallPinned(Root : BasePart, Velocity : BodyVelocity, WallPinnedTrack : AnimationTrack, PinDescent : number, rayResult) : ()
	if not WallPinnedTrack.IsPlaying then WallPinnedTrack:Play() end

	if Velocity.Parent ~= Root or Velocity.Velocity ~= Vector3.new(0, PinDescent, 0) then
		if WallPinnedTrack.Speed ~= 1 then WallPinnedTrack:Play() WallPinnedTrack:AdjustSpeed(1) end
		Velocity.Parent = Root
		Velocity.Velocity = Vector3.new(0, PinDescent, 0)
		-- Makes knux look away from wall
		Root.CFrame = CFrame.lookAt(Root.Position, Root.Position + rayResult.Normal)
	end
end


--[[
	Update function for Knux's Glide.
]]
function KnucklesMovesetUtils.UpdateGlide(Root : BasePart, Velocity : BodyVelocity, GlideTrack : AnimationTrack, GlideDescent : number, GlideSpeed : number) : ()
	if not GlideTrack.IsPlaying then GlideTrack:Play() end
	local forwardVelocity = Root.CFrame.LookVector * GlideSpeed

	if Velocity.Parent ~= Root then
		if GlideTrack.Speed ~= 1 then GlideTrack:Play() GlideTrack:AdjustSpeed(1) end
		Velocity.Parent = Root
	end
	
	Velocity.Velocity = Vector3.new(forwardVelocity.X, GlideDescent, forwardVelocity.Z)
end;


--Removes the punch vfx.
function KnucklesMovesetUtils.RemovePunchVfx(Knuckles : SharedTypes.LivingEntity) : ()
	Utilities.forEach(Knuckles:GetDescendants(), function(_Instance : Instance)
		if not _Instance:GetAttribute("VFX") then 
			return;
		end;

		_Instance:Destroy()
	end)
end;



--Ends knuckles's punch
function KnucklesMovesetUtils.EndPunch(Knuckles  : SharedTypes.LivingEntity, AnimTracks, StateMachine, CooldownObject, Duration : number, DefaultFov : number, PunchInputConnection :  RBXScriptConnection, PunchChargeConnection : RBXScriptConnection, inputconn : RBXScriptConnection)
	inputconn:Disconnect()
	BetterAnimate:SetTracks("Idle", AnimTracks.Default.Idle)
	BetterAnimate:SetTracks("Walk", AnimTracks.Default.Walk)
	Utilities:Flash(Knuckles, SharedFlashObjects["Sonic Flash"])
	StateMachine:Switch("Idle")
	PunchInputConnection:Disconnect()
	PunchChargeConnection:Disconnect()
	KnucklesMovesetUtils.RemovePunchVfx(Knuckles)
	CooldownObject:SetTimer(Duration)
	CameraFuncs.Zoom(workspace.CurrentCamera,  TweenInfo.new(0.9, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), DefaultFov)
end;



function KnucklesMovesetUtils.SetPunchVfx(Hand : BasePart)
	local FxClone = KnucklesVfx.Punch:Clone()

	for _, Effect in FxClone:GetChildren() do 
		Effect.Parent = Hand
	end;
end

return KnucklesMovesetUtils
