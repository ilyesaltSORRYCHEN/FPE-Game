--[[Module for storing Kolossos's Old versions of his abilities.
	Latest Change : 2/21/2026 Set the old charge before increasing the windup and changing sfx on new one



local ReplicatedStorage	  = game:GetService('ReplicatedStorage')
local UserInputService    = game:GetService('UserInputService')
local RunService	   	  = game:GetService('RunService')

local Assets = ReplicatedStorage.Assets

local FSMTypes			  = require(ReplicatedStorage.Libraries.StateMachine.Types)
local Utilities			  = require(ReplicatedStorage.Libraries.Utilities)
local SoundUtilities	  = require(ReplicatedStorage.Assets.Actors.Components.SoundUtilities)
local SharedFlashObjects  = require(ReplicatedStorage.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	  = require(ReplicatedStorage.SharedTypes)
local Movement			  = require(Assets.Actors.Components.Movement)
local CameraFuncs		  = require(Assets.Actors.Components.CameraFuncs)
local SharedStates		  = require(Assets.Actors.Components.StateHelpers)
local CameraShaker		  = require(ReplicatedStorage.ClientSystems.Character.CameraShaker)
local Data				  = require(script.Parent.Data)
local KolossosMovesetUtils = require(script.Utilities)


local ActionRemote	 	  = ReplicatedStorage.Remotes.Action
local StateRemote		  = ReplicatedStorage.Remotes.State
local Replicator		  = ReplicatedStorage.Remotes.Replicator

local VaultedKolosssosAbilities = {}

VaultedKolosssosAbilities["Kolossos Charge"] = function(Actor : SharedTypes.Actor<string>, CooldownObj, DefaultCooldown, KolossosMoveset)
	local StateMachine = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") or StateMachine:IsState("Stunned")  or KolossosMoveset.IsM1ing or KolossosMoveset.IsGrabbing  then return end
	CooldownObj:SetTimer(DefaultCooldown)

	local Hits: {Model} = {}
	local Kolossos						= Actor.Rig
	local Root:BasePart				    = Kolossos.PrimaryPart
	local Now		   				    = workspace:GetServerTimeNow()
	local Animator    : Animator		= Kolossos:FindFirstChildWhichIsA("Animator", true)
	local AnimationTracks				= Actor.AnimationTracks
	local ArmBone						=  Actor.Rig:FindFirstChild("Arm2.R", true) :: Bone


	local ChargeWarn					= AnimationTracks.ChargeWarn :: AnimationTrack
	local ChargeTrack 					= AnimationTracks.ChargeRun  :: AnimationTrack
	local ChargeImpale  				= AnimationTracks.ImpaleRun  :: AnimationTrack
	local WallSlam : AnimationTrack		= AnimationTracks.Slam
	ChargeTrack.Priority = Enum.AnimationPriority.Action

	local Velocity:BodyVelocity 		= Utilities.Make("BodyVelocity", {Parent = Root, MaxForce = Vector3.new(90000, 0, 90000) * 500})
	local Connection:RBXScriptConnection
	--FOV effect
	CameraFuncs.Zoom(workspace.CurrentCamera, TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 45)
	StateMachine:Switch("UsingAbility", {AbilityDuration = 2, AbilityName = "Charge"})
	--Fire to the server to replicate the effect to other clients
	ActionRemote:FireServer("Kolossos Charge")
	ChargeWarn:Play(0.1, 8, 1.2)
	SoundUtilities.PlaySound(Root, Sounds["Charge Startup"], true) 
	Utilities:Flash(Kolossos, SharedFlashObjects["Charge Flash"])
	task.wait(0.2)
	Utilities:Flash(Kolossos, SharedFlashObjects["Charge Flash"])

	task.wait(0.15)

	--Switch to the Using Ability state on the statemachine, and pass ability information
	StateMachine:Switch("UsingAbility", {AbilityDuration = 8, AbilityName = "Charge", PreserveAnimations = SharedStates.UsingAbilityPreserveAnims})
	local Roar = SoundUtilities.PlaySound(Root, Sounds["Kolossos charge"]) 
	Roar.TimePosition = 0
	Roar:Play()
	Roar.Volume = 1
	local FadeOutRoar = Utilities.Tween(Roar, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0})
	FadeOutRoar.Completed:Once(function()
		Roar:Stop()
	end)

	ChargeWarn:Stop()


	--Create Raycastparams
	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {Kolossos}

	Root.CFrame = CFrame.new(Root.CFrame.Position, Root.CFrame.Position + (workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)))

	--FOV effect
	CameraFuncs.Zoom(workspace.CurrentCamera, TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 70)

	local now  = workspace:GetServerTimeNow()
	local drag = 0.1

	ChargeTrack:Play(0.35, 8, 1)
	--Vfx.Rocks(Kolossos, 5, 0.1)

	Connection = RunService.RenderStepped:Connect(function(dt:number)
		local Elapsed = workspace:GetServerTimeNow() - now

		if Elapsed > 6.5 and #Hits == 0 then 

			ActionRemote:FireServer("Kolossos Charge End", Hits, true) 	
			Utilities:Flash(Kolossos, SharedFlashObjects["Endlag Flash"])
			Velocity:Destroy()
			Connection:Disconnect() 
			ChargeTrack:Stop()
			Hits = {}
			StateMachine:Switch("Idle")
			return 
		elseif Elapsed > 6.5 and #Hits > 0 then 

			StateMachine:Switch("UsingAbility", {AbilityDuration = 2, WalkSpeed = 8, PreserveAnimations = true}) 
			KolossosMoveset["Charge Phase 2"](Actor, Velocity, Hits, Root.CFrame, ChargeConnections, Params)
			Connection:Disconnect()
			return
		end

		if StateMachine:IsState("Stunned")::boolean then 	ActionRemote:FireServer("Kolossos Charge End", Hits) Velocity:Destroy() Connection:Disconnect() ChargeTrack:Stop() ChargeImpale:Stop() Roar:Stop()	Utilities.DisconnectConnections(ChargeConnections) return end

		Root.CFrame  	  = CFrame.lookAt(Root.Position, Root.Position + (workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1))) :: CFrame
		Velocity.Velocity = (Root.CFrame.LookVector * (_chargespeed - (drag)))  :: Vector3
		drag += 0.05

		local ray = workspace:Raycast(Root.Position - Vector3.new(0, 2, 0), Root.CFrame.LookVector * 9, Params)

		if ray then


			local model = ray.Instance:FindFirstAncestorOfClass("Model")
			local humanoid = model and model:FindFirstChildWhichIsA("Humanoid")
			local Char = humanoid and model
			local IsACharacter = Char ~= nil

			if Char == workspace or Char == Kolossos then return end
			if IsACharacter and not table.find(Hits, Char) then 
				drag = 0
				KolossosMovesetUtils.ChargeHitHandler(Actor, ArmBone, Params, PuncHShake, Char, ChargeConnections, Hits)
			end


			if (#Hits == 0) :: boolean and not IsACharacter :: boolean then 
				FadeOutRoar:Play()
				ChargeTrack:Stop(0.25)
				SoundUtilities.PlaySound(Root, Sounds.WallSlam, true)
				Utilities:Flash(Kolossos, SharedFlashObjects["Endlag Flash"])
				CancelCharge(Velocity, StateMachine, nil, Connection)
				return

					--Hit a wall with impaled victims
			elseif (#Hits > 0) :: boolean and not IsACharacter :: boolean then 

				KolossosMovesetUtils.WallHitWithVictimsChargeEnd(Actor, Velocity, ArmBone, FadeOutRoar, Connection, ChargeConnections, Hits)
			end

		end
	end)

	return Connection
end

return VaultedKolosssosAbilities]]