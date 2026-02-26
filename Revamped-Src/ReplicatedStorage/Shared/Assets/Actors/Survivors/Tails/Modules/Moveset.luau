
type AnimationNames = "Climb" | "Run" | "Idle" | "Walk" | "Aimming" | "Dash" | "GunIdle" | "Shoot"
local ReplicatedStorage  = game:GetService('ReplicatedStorage')
local UserInputService   = game:GetService('UserInputService')
local RunService	     = game:GetService('RunService')

local Shared			 = ReplicatedStorage.Shared

local FSMTypes			 = require(Shared.Services.StateMachine.Components.Types)
local Utilities			 = require(Shared.Libraries.Utilities)
local SoundUtilities	 = require(Shared.Assets.Actors.Components.SoundUtilities)
local SharedFlashObjects = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	 = require(Shared.SharedTypes)
local Movement			 = require(Shared.Assets.Actors.Components.Movement)
local CameraFuncs		 = require(Shared.Assets.Actors.Components.CameraFuncs)
local SharedStates		 = require(Shared.Assets.Actors.Components.StateHelpers)

local ActionRemote	 	 = Shared.Remotes.Action
local StateRemote		 = Shared.Remotes.State
local Replicator		 = Shared.Remotes.Replicator



local TailsMoveset = {}




TailsMoveset["Tails Fly"] = function(Actor : SharedTypes.Actor, CooldownObj, DefaultCooldown : number)
	local StateMachine	  = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") then return end
	if not StateMachine:IsState("Idle") then return end
	local Char			  = Actor.Rig
	local Sounds		  = Actor.Folder.Sounds :: Folder
	local FlySound		  = Sounds.Fly 			:: Sound
	local Root : BasePart, Hum : Humanoid = Char.HumanoidRootPart, Char.Humanoid
	local GlideBar		  = Char:FindFirstChildWhichIsA("BillboardGui", true) :: BillboardGui
	local GlideBarStamina		  =  GlideBar:FindFirstChild("gren", true) :: Frame

	local GlideAnim 	  : AnimationTrack = Actor.AnimationTracks.Glide

	local Hum = Char.Humanoid

	local Attachment = Instance.new("Attachment", Root)

	local Velocity = Instance.new("LinearVelocity")
	Velocity.MaxForce = 99999
	Velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	Velocity.Attachment0 = Attachment
	Velocity.Parent = Root

	local Gyro = Instance.new("AlignOrientation")
	Gyro.Mode = Enum.OrientationAlignmentMode.OneAttachment
	Gyro.Attachment0 = Attachment
	Gyro.MaxTorque = 99999
	Gyro.Responsiveness = 200
	Gyro.CFrame = Root.CFrame 
	Gyro.Parent = Root

	GlideAnim:Play()


	local FlySound = SoundUtilities.PlaySound(Root, FlySound)
	FlySound:Play()
	if FlySound then FlySound.PlaybackSpeed = 1 end
	local StartTime = os.clock()
	local FlightTime = 10
	local Canceled = false
	local speedSmoothness = 0.03
	local turnSmoothness = 0.2
	local currentVerticalSpeed = 0

	Actor.StateMachine:Switch("UsingAbility", {PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, WalkSpeed = 7})

	local CancelConnection
	CancelConnection = UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if input.KeyCode == Enum.KeyCode.E then
			Canceled = true
		end
	end)
	

	while os.clock() - StartTime < FlightTime and not Canceled do
		local Delta = os.clock() - StartTime
		if Hum.FloorMaterial ~= Enum.Material.Air and Delta > 03 then
			break
		end

		local targetVertical = Velocity.VectorVelocity.Y
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			targetVertical = 11
		elseif Delta < 1 then
			targetVertical = 7
		else
			targetVertical = -12
		end

		currentVerticalSpeed = currentVerticalSpeed + (targetVertical - currentVerticalSpeed) * speedSmoothness

		local moveSpeed = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 45 or 33
		local targetDirection = Hum.MoveDirection * moveSpeed
		local currentV = Velocity.VectorVelocity

		Velocity.VectorVelocity = Vector3.new(
			currentV.X + (targetDirection.X - currentV.X) * speedSmoothness,
			currentVerticalSpeed,
			currentV.Z + (targetDirection.Z - currentV.Z) * speedSmoothness
		)

		if Hum.MoveDirection.Magnitude > 0 then
			local targetRotation = CFrame.lookAt(Vector3.zero, Hum.MoveDirection)
			Gyro.CFrame = Gyro.CFrame:Lerp(targetRotation, turnSmoothness)
		end

		task.wait()
	end

	CancelConnection:Disconnect()
	
	local EndStartTime = os.clock()
	local EndWait = (Canceled and 1 or 1.75)

	GlideAnim:AdjustSpeed(0.65)
	
	if FlySound then FlySound.PlaybackSpeed = 0.75 end

	while os.clock() - EndStartTime < EndWait do
		if Hum.FloorMaterial ~= Enum.Material.Air then break end

		local targetDirection = Hum.MoveDirection * 32
		local currentV = Velocity.VectorVelocity

		Velocity.VectorVelocity = Vector3.new(
			currentV.X + (targetDirection.X - currentV.X) * speedSmoothness,
			-6,
			currentV.Z + (targetDirection.Z - currentV.Z) * speedSmoothness
		)

		if Hum.MoveDirection.Magnitude > 0 then
			local targetRotation = CFrame.lookAt(Vector3.zero, Hum.MoveDirection)
			Gyro.CFrame = Gyro.CFrame:Lerp(targetRotation, turnSmoothness)
		end
		task.wait()
	end
	
	GlideAnim:Stop()
	
	if FlySound then FlySound:Stop() end
	Velocity:Destroy()
	Gyro:Destroy()
	Attachment:Destroy()
	
	Actor.StateMachine:Switch("Idle",  {PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, AbilityDuration = 0})
	
	local FinalCD = DefaultCooldown
	if Canceled then
		FinalCD = DefaultCooldown / 1.25
	end
	
	--use this for shortened cd when canceled (idk the actual amount)

	CooldownObj:SetTimer(FinalCD)
end




function TailsMoveset.Start(Actor : SharedTypes.Actor, SkillData)
	local Char	 			  = Actor.Rig
	local Hum : Humanoid	  = Char.Humanoid
	local HurtTrack	: AnimationTrack = Actor.AnimationTracks.Hitted
	local HP = Hum.Health
	
	
	Hum.HealthChanged:Connect(function(NewHealth : number)
		local DamageTaken : number = HP - NewHealth
		
		if DamageTaken >= 5 then 
			HurtTrack:Play();
		end;
		
		HP = NewHealth
	end)
	
	
end


return TailsMoveset