--!strict

--[[
	By Bread/Azazel (@chenerations on cord)
]]


type AnimationNames = "Climb" | "Run" | "Idle" | "Walk"
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')
local UserInputService    = game:GetService('UserInputService')
local RunService	   	  = game:GetService('RunService')

local Shared = ReplicatedStorage.Shared
local Assets = ReplicatedStorage.Shared.Assets
local Components = Assets.Actors.Components

local Services			  = require(Assets.Actors.CharacterUtils.CharacterKitServices)

local Utilities			   = Services.Utilities
local SoundUtilities	   = Services.SoundUtilities

local Movement			   = Services.Movement
local CameraFuncs		   = Services.CameraFunctions
local SharedStates		   = Services.StateObjectHelpers
local CameraShaker		   = Services.CameraShaker 
local SharedFlashObjects   = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	   = require(Shared.SharedTypes)

local Data				   = require(script.Parent.KolossosData)
local KolossosMovesetUtils = require(script.Parent.MovesetDependencies.Utilities)

local KolossosSounds			   = script.Parent.Parent.Sounds

local BlockSounds 		= KolossosSounds.Block
local GrabSounds 		= KolossosSounds.Grab
local ChargeSounds 		= KolossosSounds.Charge
local ChargeVfx			= script.Parent.Parent.Vfx.Charge



local Plr 	   = game.Players.LocalPlayer :: Player
local Cam	   = workspace.CurrentCamera  :: Camera
local PlrGui   = Plr and Plr.PlayerGui


--Initializing objects.a
local PuncHShake : any = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(camcf : CFrame)
	Cam.CFrame *= camcf
end)

PuncHShake:Start()

--Getting remotes.
local ActionRemote	 	  = Shared.Remotes.Action
local StateRemote		  = Shared.Remotes.State
local Replicator		  = Shared.Remotes.Replicator

local KolossosMoveset = {}

--Ability stats.
local CHARGE_SPEED 	  = 120	 


KolossosMoveset.IsGrabbing = false
KolossosMoveset.IsBlocking = false

--Get the length of a dictionairy.
local function DictLength(t : {any}) : (number) local len = 0 for _ in t do len += 1 end return len :: (number); end;

local function GetRandomAnim(Anims : {[any] : AnimationTrack}) : (AnimationTrack)
	local RandomVal = math.random(1, DictLength(Anims))
	local Iteration = 0
	for _, Track : AnimationTrack in Anims do 
		Iteration += 1
		if RandomVal == Iteration then 
			return Track :: (AnimationTrack);
		end;
	end;
	return Anims[1] :: (AnimationTrack);
end;


--[[
	Kolossos's Climb passive.
]]
function KolossosMoveset.Climb(Actor : SharedTypes.Actor<string>,  ClimbTrack : AnimationTrack)  : ({RBXScriptConnection}, {IsClimbing : boolean, ClimbForceStopped : boolean})
	local Character    = Actor.Rig
	local Statemachine = Actor.StateMachine
	local Hum  : Humanoid  = Character:WaitForChild("Humanoid") 		:: Humanoid
	local Root : BasePart  = Character:WaitForChild("HumanoidRootPart") :: BasePart
	local Connections: {RBXScriptConnection} = {}
	local IsAirborne = false

	table.insert(Connections, Hum.StateChanged:Connect(function(_, newState : Enum.HumanoidStateType)
		
		if newState == Enum.HumanoidStateType.Jumping
			or newState == Enum.HumanoidStateType.Freefall then
			IsAirborne = true
		else 
			IsAirborne = false
		end
	end)
	)

	
	--Inputs to change the hash table values, added to connections to disconnect later

	table.insert(Connections, ClimbTrack:GetMarkerReachedSignal("climb"):Connect(function()
		SoundUtilities.PlaySound(Root, KolossosSounds.Climb, true)
	end))

	--Creating raycastparams
	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {Character}

	local Velocity : BodyVelocity = Utilities.Make("BodyVelocity", {MaxForce = Vector3.new(0, 50000, 0) * 1000, Parent = workspace}) :: BodyVelocity
	
	--Lets keep track of the time elapsed so we can create effects at time intervals and not every frame
	local Now				    = workspace:GetServerTimeNow()
	--Cached Ladder from the climb truss effect
	local PlaySoundVector:Vector3 = Vector3.new(0, 20, 0)

	local ClimbData = {IsClimbing = false, ClimbForceStopped = false}
	
	table.insert(Connections, UserInputService.InputBegan:Connect(function(InputObject)
		
		if InputObject.KeyCode == Enum.KeyCode.Space then 
			if ClimbData.IsClimbing == false and Statemachine:IsState("UsingAbility") then return end
 			if ClimbData.IsClimbing then ClimbData.IsClimbing = false  Velocity.Parent = workspace ClimbTrack:Stop() return end
		end

		if InputObject.KeyCode == Enum.KeyCode.Space and IsAirborne then 
			task.spawn(function()
				if ClimbData.IsClimbing  then  return end 
				
				local ray = workspace:Raycast(Root.Position + Vector3.new(0, 2, 0), Root.CFrame.LookVector * 6, Params)
				if ray then 
					ClimbData.IsClimbing  = true
					Statemachine:Switch("UsingAbility")
					while task.wait(0.1) do
						if not ClimbData.IsClimbing  then Statemachine:Switch("Idle") Hum:ChangeState(Enum.HumanoidStateType.Jumping)  break end
						
						local Elapsed = workspace:GetServerTimeNow() - Now
						local ray 	  = workspace:Raycast(Root.Position, Root.CFrame.LookVector * 6, Params)
						
						if Statemachine:IsState("Stunned") then
							ClimbTrack:Stop() 
							Velocity.Parent 	  = workspace 
							ClimbData.IsClimbing  = false
							break 
						end
						if not ray then ClimbTrack:Stop() Velocity.Parent = workspace ClimbData.IsClimbing  = false Statemachine:Switch("Idle") Hum:ChangeState(Enum.HumanoidStateType.Jumping)  break end
						

						KolossosMovesetUtils._updateclimb(Root, Velocity, ClimbTrack)
					end
				end
				
			end)
		end

	end))
	
	return Connections, ClimbData;
end;



--[[
	Kolossos's block
	@param Actor  - Players' actor.
]]
function KolossosMoveset.Block(Actor : SharedTypes.Actor<string>, CooldownObj, DefaultCooldown : number) --StateMachine : Types.StateMachine, Animations : {Block : AnimationTrack}, Kolossos : Types.LivingEntity)
	--Task.Spawn, we don't want this to yield the ClientActor thread as it could cause problems when switching characters.
	task.spawn(function()
		if Actor.StateMachine:IsState("Stunned") or Actor.StateMachine:IsState("UsingAbility") or KolossosMoveset.IsGrabbing or KolossosMoveset.IsM1ing then
			return;
		end;
		
		CooldownObj:SetTimer(DefaultCooldown)
		ActionRemote:FireServer("Kolossos Block")
		KolossosMoveset.IsBlocking = true
		
		
		--Animations
		local Animator : Animator =  Actor.Rig:FindFirstChildWhichIsA("Animator", true) :: Animator
		local BlockTrack  		  =  Actor.AnimationTracks.Block   :: AnimationTrack
		local CounterTrack		  =  Actor.AnimationTracks.Counter :: AnimationTrack
		local Root				  =  Actor.Rig:FindFirstChild("HumanoidRootPart")	   :: BasePart?
		if not Root then
			return;
		end;
		

		local Connection : any?
		
		Actor.StateMachine:Switch('UsingAbility', {AbilityDuration = 2.5, PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, WalkSpeed = 4})
		BlockTrack:Play(0.2, nil, 1)
		
		Utilities:Flash(Actor.Rig :: Model)
		
		SoundUtilities.PlaySound(Root, BlockSounds.Block, true)
		
		--Actor.OnStunned fires before switching to the Stunned state.
		Connection = Actor.OnStunned:Once(function(From : any)
			if not From then return end 
			
			
			local Distance : number = (Root.Position - From.Position).Magnitude
			if Distance < 30 then
				ActionRemote:FireServer("Kolossos Counter", From.Parent)
				SoundUtilities.PlaySound(Root, BlockSounds.Counter, true)
			else 
				ActionRemote:FireServer("Kolossos Rock Throw", From.Parent)
				CounterTrack = Actor.AnimationTracks.RockThrow
			end
			
			
			Utilities.Tween(Root, TweenInfo.new(1), {CFrame = CFrame.lookAt(Root.Position, From.Position)}, "Play")
			
			task.delay(0.01, function()
				BlockTrack:Stop(0.6)
				CounterTrack:Play(0.6, 8, 1)
				Actor.StateMachine:Switch("Idle")
			end)
		end)
		
		--Lets yield until our state is switched by the connection above, and then return to idle.
		Actor.StateMachine.OnSwitched:Wait()
		
		BlockTrack:Stop(0.2)
		Connection:Disconnect()

		KolossosMoveset.IsBlocking = false
		Actor.StateMachine:Switch("Idle")
	end)
end;


--function to cancel charge and give endlag
local function _cancelcharge(Velocity : BodyVelocity, StateMachine : SharedTypes.StateMachine, KolossosRoar : Sound?, Connection : RBXScriptConnection): ()
	Velocity:Destroy()
	
	StateMachine:Switch("UsingAbility", {AbilityDuration = 2, WalkSpeed = 8, PreserveAnimations = true})	
	
	if KolossosRoar then 
		KolossosRoar:Stop()
	end;
	
	Connection:Disconnect()
end;

--Function to initialize Kolossos's M1s.
function KolossosMoveset.M1s(Actor : SharedTypes.Actor<string>) : (RBXScriptConnection)
	local Character	   : any					  = Actor.Rig
	local Mouse  	   : Mouse					  = Plr:GetMouse() :: Mouse
	local StateMachine : SharedTypes.StateMachine = Actor.StateMachine

	
	local CanPunch : boolean = true
	
	return Mouse.Button1Down:Connect(function()
		if not StateMachine:IsState("Idle") or KolossosMoveset.IsGrabbing or not CanPunch then return end
		local M1 		   : AnimationTrack	       	  = GetRandomAnim(Actor.AnimationTracks.M1s)
		M1.Priority = Enum.AnimationPriority.Action
		KolossosMoveset.IsM1ing = true
		CanPunch = false
		
		M1:Play(0.4, 4, 1)
		M1:AdjustWeight(8, 0.4)
		SoundUtilities.PlaySound(Character.HumanoidRootPart, KolossosSounds.M1s, true)
		
		task.delay(M1.Length / 3, function()
			M1:AdjustWeight(3, 0.4)
			ActionRemote:FireServer("Kolossos M1")
		end)
		
		task.delay(M1.Length + 0.3, function()
			KolossosMoveset.IsM1ing = false
		end)
		
		task.delay(2, function()
			CanPunch = true
		end)
	end) :: (RBXScriptConnection);
end;


function KolossosMoveset.Start(Actor : SharedTypes.Actor<string>) : ({RBXScriptConnection})
	local Connections : {RBXScriptConnection} = {}

	local Character : any = Actor.Rig :: any
	
	table.insert(Connections :: {any}, Actor.OnStunned:Connect(function(From : BasePart, StunnedObject : {StunDuration : number})
		if KolossosMoveset.IsBlocking then return end 
		Actor.StateMachine:Switch("Stunned", StunnedObject)
	end) :: any)
	
	local Root	:BasePart 	  = Character.HumanoidRootPart :: BasePart
	local BoneRoot :BasePart  = Character.RootPart		   :: BasePart

	local CamControlPart : BasePart = workspace:FindFirstChild("CamPart") :: BasePart? or Utilities.Make("Part", {CanCollide = false, Transparency = 1, CanQuery = false, Anchored = true, Parent = workspace, Name = "CamPart"}) :: BasePart

	
	
	--Set the footstep sounds for charge
	Movement.FootstepSounds(Actor.AnimationTracks.ChargeRun, KolossosSounds.Footsteps, Root) 
	Movement.FootstepSounds(Actor.AnimationTracks.ImpaleRun, KolossosSounds.Footsteps, Root)

	--Actor.StateMachine:Switch("Stunned" , {StunDuration = 4})

	--Start passives
	local ClimbConnection, ClimbData = KolossosMoveset.Climb(Actor, Actor.AnimationTracks.Climb)
	table.insert(Connections, KolossosMoveset.M1s(Actor))
	table.insert(Connections :: {any}, ClimbConnection :: any)
	
	--Set markersignals for punch animation to play the sound effect
	local Punch : AnimationTrack = Actor.AnimationTracks.Punch
	
	table.insert(Connections, Punch:GetMarkerReachedSignal("punch"):Connect(function()
		SoundUtilities.PlaySound(Root, KolossosSounds.Punch, true)
	end))
	
	local IK			 = Utilities.Make("IKControl", {Type = Enum.IKControlType.LookAt, Weight = 0.3, Parent = Root, ChainRoot = Actor.Rig:FindFirstChild("Torso2", true),
		EndEffector = BoneRoot:FindFirstChild("Head", true), Target = CamControlPart
	})  :: IKControl
	
	IK.Enabled = false
	
	
	table.insert(Connections, RunService.Heartbeat:Connect(function()
		CamControlPart.Position = Root.Position + Cam.CFrame.LookVector * 10 * Vector3.new(1, -0.7, 1)
	end))
	

	
	return Connections :: ({RBXScriptConnection});
end;

KolossosMoveset["Kolossos Indicator"] = function(Actor : SharedTypes.Actor<string>, CooldownObj, DefaultCooldown : number)
	--local Root : BasePart = Actor.Rig.HumanoidRootPart :: BasePart
	
	
	
end;


local GrabConnections = {}

KolossosMoveset["Grab"] = function(Actor : SharedTypes.Actor<string>, CooldownObj, DefaultCooldown : number)
	if Actor.StateMachine:IsState("UsingAbility") or Actor.StateMachine:IsState("Stunned") or KolossosMoveset.IsM1ing then return end
	KolossosMoveset.IsGrabbing = true

	CooldownObj:SetTimer(DefaultCooldown)
	ActionRemote:FireServer("Grab")	
	CameraFuncs.Zoom(Cam, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), 100)
	
	local Character  : any = Actor.Rig 
	local Root		= Character.HumanoidRootPart :: BasePart
	if not Root then return end
	
	local GrabLunge : AnimationTrack	 = Actor.AnimationTracks.GrabLunge
	GrabLunge:Play(nil, 8, 1)
	--GrabLunge:AdjustWeight(2, GrabLunge.Length)
	local Velocity   : BodyVelocity 		 = Utilities.Make("BodyVelocity", {MaxForce = Vector3.new(90000, 0, 90000) * 1000, Parent = Root}) :: BodyVelocity
	local Now		 : number				 = workspace:GetServerTimeNow()
	local Connection : RBXScriptConnection
	local Scalar	 : number				 = 100
	SoundUtilities.PlaySound(Root, GrabSounds["Grab Start"], true)
	
	Connection = RunService.Heartbeat:Connect(function()
		if Scalar <= 20 then  Velocity:Destroy() if not Actor.StateMachine:IsState("UsingAbility") then CameraFuncs.Zoom(Cam, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), 70) KolossosMoveset.IsGrabbing = false end Connection:Disconnect() return end
		if Velocity.Parent == Root then 
			Root.CFrame = CFrame.lookAt(Root.Position, Root.Position + (Cam.CFrame.LookVector * Vector3.new(1, 0, 1)))
		end;
		Velocity.Velocity = (Root.CFrame.LookVector * Scalar) :: Vector3
		Scalar -= 1 
	end)
	
	Utilities:Flash(Actor.Rig, SharedFlashObjects["Grab Flash"])
end


KolossosMoveset["Grab Part 2"] = function(Actor : SharedTypes.Actor<string> , VictimRoot : BasePart)
	--Actor Properties.
	local Character		: Model			= Actor.Rig
	local AnimationTracks				= Actor.AnimationTracks
	local StateMachine					= Actor.StateMachine
	
	--Animation tracks, and bones.
	local GrabTrack : AnimationTrack = AnimationTracks.Grab
	local Punch		: AnimationTrack = AnimationTracks.Punch
	local ArmBone						= Character:FindFirstChild("Arm2.R", true) :: Bone
	local HeadIk 		: IKControl		= Character:FindFirstChildWhichIsA("IKControl", true) :: IKControl
	local Root: BasePart = Character.HumanoidRootPart
	local GrabVelocity : BodyVelocity = Root:FindFirstChildWhichIsA("BodyVelocity", true) :: BodyVelocity
	
	if GrabVelocity then
		GrabVelocity:Destroy()
	end;
	HeadIk.Enabled = false
	KolossosMoveset.IsGrabbing = false
	
	local VictimChar				 = VictimRoot.Parent :: any
	local VictimHum : Humanoid		 = VictimChar:FindFirstChildWhichIsA("Humanoid")
	local GrabEnd   : AnimationTrack = AnimationTracks["Grab End"]
	Punch.Priority		   = Enum.AnimationPriority.Action2
	--Switch state, but SET walkspeed low
	Actor.StateMachine:Switch("UsingAbility", {AbilityDuration = 20, WalkSpeed = 7, PreserveAnimations = SharedStates.UsingAbilityPreserveAnims})
	
	
	local Hum : Humanoid = VictimChar:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	
	
	--Getting the sound effect and creating the fade out tween
	local GrabAmbient		 : Sound	 = SoundUtilities.PlaySound(VictimRoot, GrabSounds["Grab Ambient"]) :: Sound
	GrabAmbient.Volume = 1
	local FadeOutGrabAmbient : Tween 	 = Utilities.Tween(GrabAmbient, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0})
	
	FadeOutGrabAmbient.Completed:Once(function()
		GrabAmbient:Stop()
	end)
	
	Actor.AnimationTracks.GrabLunge:Stop()
	GrabAmbient:Play()
	GrabTrack:Play(nil, 8,  1)
	local PunchCount  : number	= 0
	local CanPunch	  : boolean = true
	
	table.insert(GrabConnections, RunService.RenderStepped:Connect(function()
		if not VictimChar or not VictimChar.Parent then 
			CanPunch = false
			KolossosMovesetUtils._endgrab(Actor, FadeOutGrabAmbient, VictimRoot, GrabConnections)
		end
		KolossosMovesetUtils._grabpart2logic(Actor, ArmBone, VictimRoot, GrabConnections)
	end))
	
	table.insert(GrabConnections :: {RBXScriptConnection}, StateMachine.OnSwitched:Once(function()
		CanPunch = false
		KolossosMovesetUtils._endgrab(Actor, FadeOutGrabAmbient, VictimRoot, GrabConnections)
	end) :: RBXScriptConnection)
	
	table.insert(GrabConnections, UserInputService.InputBegan:Connect(function(Inp : InputObject, gpe)
		if gpe then return end 
		if Inp.KeyCode == Data.Skills[3].Keybind then 
			KolossosMovesetUtils._endgrab(Actor, FadeOutGrabAmbient, VictimRoot, GrabConnections)
		end;
	end))
	
	table.insert(GrabConnections,  Plr:GetMouse().Button2Down:Connect(function()
		if not CanPunch then 
			return ;
		end;
		Actor.StateMachine:Switch("Idle")
	end))
	
	
	table.insert(GrabConnections, Plr:GetMouse().Button1Down:Connect(function()
		if not CanPunch then 
			return;
		end;
		local PunchedLessThan3Times : boolean = (PunchCount < 3) :: boolean
		
		if PunchedLessThan3Times then 
			if Punch.IsPlaying then 
				Punch:Stop(0.2)
			end;
			PunchCount += 1
			
			CanPunch = false
			task.delay(Punch.Length + 0.1, function()
				if PunchCount == 3 then 
					CanPunch = false
					KolossosMovesetUtils._endgrab(Actor, FadeOutGrabAmbient, VictimRoot, GrabConnections)
					return;
				end;
				CanPunch = true
			end)
			
			Cam.FieldOfView = 110
			CameraFuncs.Zoom(Cam, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), 100)
			ActionRemote:FireServer("Grab Punch")
			
			Punch:Play(nil, 12, 1)
			task.delay(0.1, function()
				Punch:AdjustWeight(1, Punch.Length / 1.3)
			end)
			KolossosMovesetUtils._grabpunchvfx(VictimChar)
		elseif PunchCount >= 3  then
			CanPunch = false
			KolossosMovesetUtils._endgrab(Actor, FadeOutGrabAmbient, VictimRoot, GrabConnections)
		end;
	end))
end;



local ChargeConnections = {}


local function updatepositions(t : {SharedTypes.LivingEntity})
	for index, entity in t do 
		t[index] = entity.HumanoidRootPart.CFrame :: any
	end
	return t;
end;


KolossosMoveset["Kolossos Charge"] = function(Actor : SharedTypes.Actor<string>, CooldownObj, DefaultCooldown) : (RBXScriptConnection?)
	local StateMachine = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") or StateMachine:IsState("Stunned")  or KolossosMoveset.IsM1ing or KolossosMoveset.IsGrabbing  then 
		return nil;
	end;
	CooldownObj:SetTimer(DefaultCooldown)

	local Hits: {any} = {}
	local Character	  : any				= Actor.Rig
	local Root		  :BasePart			= Character.PrimaryPart 				   :: BasePart
	local Now		   				    = workspace:GetServerTimeNow()
	local Hum		  : Humanoid		= Character.Humanoid
	local Animator    : Animator		= Character:FindFirstChildWhichIsA("Animator", true)
	local AnimationTracks				= Actor.AnimationTracks
	local ArmBone						= Actor.Rig:FindFirstChild("Arm2.R", true) :: Bone
	
	
	local ChargeWarn					= AnimationTracks.ChargeWarn :: AnimationTrack
	local ChargeTrack 					= AnimationTracks.ChargeRun  :: AnimationTrack
	local ChargeImpale  				= AnimationTracks.ImpaleRun  :: AnimationTrack
	local WallSlam : AnimationTrack		= AnimationTracks.Slam
	ChargeWarn.Priority  = Enum.AnimationPriority.Action
	ChargeTrack.Priority = Enum.AnimationPriority.Action
	
	local Velocity  :BodyVelocity 		= Utilities.Make("BodyVelocity", {Parent = Root, MaxForce = Vector3.new(90000, 0, 90000) * 500}) :: BodyVelocity
	local Connection:RBXScriptConnection
	
	--<WINDUP>--
	--FOV effect
	CameraFuncs.Zoom(Cam, TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 45)
	StateMachine:Switch("UsingAbility", {AbilityDuration = 2, AbilityName = "Charge"})
	--Fire to the server to replicate the effect to other clients
	ActionRemote:FireServer("Kolossos Charge")
	ChargeWarn:Play(0.1, 8, 1.2)
	SoundUtilities.PlaySound(Root, ChargeSounds["Charge Startup"], true) 
	Utilities:Flash(Character, SharedFlashObjects["Charge Flash"])
	task.wait(0.35)
	Utilities:Flash(Character, SharedFlashObjects["Charge Flash"])
	
	task.wait(0.3)
	
	
	--<ACTUAL CHARGE>
	--Switch to the Using Ability state on the statemachine, and pass ability information
	StateMachine:Switch("UsingAbility", {AbilityDuration = 8, AbilityName = "Charge", PreserveAnimations = SharedStates.UsingAbilityPreserveAnims})
	
	--Sound handling.
	local Roar = SoundUtilities.PlaySound(Root, ChargeSounds["Charge Rawrs"]) :: Sound
	Roar.TimePosition = 0
	Roar:Play()
	Roar.Volume = 1
	
	local FadeOutRoar = Utilities.Tween(Roar, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0})
	FadeOutRoar.Completed:Once(function()
		Roar:Stop()
	end)
	
	ChargeWarn:Stop(1)


	--Create Raycastparams
	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {Character}

	Root.CFrame = CFrame.new(Root.CFrame.Position, Root.CFrame.Position + (Cam.CFrame.LookVector * Vector3.new(1, 0, 1)))
	--FOV effect
	CameraFuncs.Zoom(Cam, TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 100)

	local now  = workspace:GetServerTimeNow()
	local drag = 0.1
	ChargeTrack:Play(1, 8, 1)
	--Vfx.Rocks(Kolossos, 5, 0.1)
	--KolossosMovesetUtils._setchargevfx(Character)
	Connection = RunService.RenderStepped:Connect(function(dt:number)
		local elapsed = workspace:GetServerTimeNow() - now
		local OutOfTime : boolean = (#Hits == 0 and elapsed > 6.5 or #Hits > 0 and elapsed > 4.5)

		--Ran out of charge time, and didn't claim any victims.
		if OutOfTime and #Hits == 0 then 
			
			ActionRemote:FireServer("Kolossos Charge End", updatepositions(Hits), true) 	
			Utilities:Flash(Character, SharedFlashObjects["Endlag Flash"])
			Velocity:Destroy()
			Connection:Disconnect() 
			ChargeTrack:Stop()
			Hits = {}
			StateMachine:Switch("Idle")
			
			return ;
			
			--Ran out of charge time, but claimed victims, lets go 2 da phase 2!!
		elseif OutOfTime and #Hits > 0 then 
			
			StateMachine:Switch("UsingAbility", {AbilityDuration = 2, WalkSpeed = 8, PreserveAnimations = true}) 
			KolossosMoveset["Charge Phase 2"](Actor, Velocity, Hits, Root.CFrame, ChargeConnections, Params)
			Connection:Disconnect()
			return;
		end;

		--If Kolossos gets stunned during charge, lets just end it.
		if StateMachine:IsState("Stunned") then 	
			ActionRemote:FireServer("Kolossos Charge End", Hits) Velocity:Destroy() Connection:Disconnect() ChargeTrack:Stop() ChargeImpale:Stop() Roar:Stop()
			return;
		end;

		Root.CFrame  	  = CFrame.lookAt(Root.Position, Root.Position + (Cam.CFrame.LookVector * Vector3.new(1, 0, 1))) :: CFrame
		Velocity.Velocity = (Root.CFrame.LookVector * (CHARGE_SPEED - (drag)))  :: Vector3
		drag += 0.05

		local ray = workspace:Raycast(Root.Position - Vector3.new(0, 2, 0), Root.CFrame.LookVector * 9, Params)

		if ray then
			
			
			local model = ray.Instance:FindFirstAncestorOfClass("Model")
			local humanoid = model and model:FindFirstChildWhichIsA("Humanoid")
			local Char = humanoid and model
			local IsACharacter = Char ~= nil
			
			if Char == workspace or Char == Character then return end
			if IsACharacter and not table.find(Hits :: {any}, Char) then 
				drag = 0
				KolossosMovesetUtils.ChargeHitHandler(Actor, ArmBone, Params, PuncHShake, Char, ChargeConnections, Hits :: any)
			end;
			
			
			if (#Hits == 0) :: boolean and not IsACharacter :: boolean then 
				FadeOutRoar:Play()
				ChargeTrack:Stop(0.25)
				SoundUtilities.PlaySound(Root, ChargeSounds["Charge End"], true)
				Utilities:Flash(Character, SharedFlashObjects["Endlag Flash"])
				_cancelcharge(Velocity, StateMachine, nil, Connection)
				return
				--Hit a wall with impaled victims
			elseif (#Hits > 0) :: boolean and not IsACharacter :: boolean then 
				
				KolossosMovesetUtils.WallHitWithVictimsChargeEnd(Actor, Velocity, ArmBone, FadeOutRoar, Connection, ChargeConnections)
			end

		end
	end)
	table.insert(ChargeConnections, Connection)
	return Connection :: RBXScriptConnection;
end;


KolossosMoveset["Charge Phase 2"] = function(Actor : SharedTypes.Actor<string>, ChargeVelocity : BodyVelocity, Hits : {SharedTypes.LivingEntity}, LastSavedCFrame : CFrame, ChargeConnections : {RBXScriptConnection}, ChargeRCParams : RaycastParams)
	--Client Actor already ensures these are loaded.
	--Any cast because I got lazy :p sorry.
	local Char : any = Actor.Rig :: any
	local Hum  : Humanoid  				= Char.Humanoid		    :: Humanoid
	local Root : BasePart 			    = Char.HumanoidRootPart :: BasePart
	--Method call is redundant, but I have to satisfy strict and like I said... I got lazy.
	local Animator    : Animator		= Hum:FindFirstChild("Animator") 			:: Animator

	local Now		   				    = workspace:GetServerTimeNow()
	
	--Lets grab the statemachine, and some important data.
	local StateMachine		= Actor.StateMachine
	local AnimationTracks	= Actor.AnimationTracks
	local ArmBone			= Actor.Rig:FindFirstChild("Arm2.R", true) :: Bone


	
	local ChargeImpale  				= AnimationTracks.ImpaleRun  :: AnimationTrack
	local WallSlam : AnimationTrack		= AnimationTracks.Slam		 :: AnimationTrack
	--Setting camera stuff
	 Hum.CameraOffset += Vector3.new(0, 2, -4)
	Cam.FieldOfView = 110
	CameraFuncs.Zoom(Cam, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 100)
	
	--Setting velocity and switching state, playing animation.
	ChargeVelocity.Velocity =  (Root.CFrame.LookVector * (CHARGE_SPEED)) :: Vector3
	ChargeImpale:Play(nil, 7, 1)
	StateMachine:Switch("UsingAbility", {AbilityDuration = 3, PreserveAnimations = true})
	
	Utilities:Flash(Char, SharedFlashObjects["Charge Phase 2 Flash"])
	
	local LastLookvector : Vector3 = Root.CFrame.LookVector
	
	local Roar 		  = SoundUtilities.PlaySound(Root, KolossosSounds["Charge"]["Charge Rawrs"]["Charge alt"])  :: Sound
	local FadeOutRoar = Utilities.Tween(Roar, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0})
	FadeOutRoar.Completed:Once(function()
		Roar:Stop()
	end)

	local Connection : RBXScriptConnection 
	local MouseHit = Plr:GetMouse().Hit
	Connection = RunService.RenderStepped:Connect(function()
		Root.CFrame = CFrame.lookAt(Root.Position, Root.Position + LastLookvector)
		--Root.CFrame = Root.CFrame:Lerp(CFrame.lookAt(Root.Position, Root.Position +  MouseHit.Position * Vector3.new(1, 0, 1)), 0.7)
		local ray = workspace:Raycast(Root.Position - Vector3.new(0, 2, 0), Root.CFrame.LookVector * 9, ChargeRCParams)

		if ray then 	
			local Model   	   = ray.Instance:FindFirstAncestorOfClass("Model")
			local Humanoid	   = Model and Model:FindFirstChildWhichIsA("Humanoid")
			local Char 		   = Humanoid and Model
			local IsACharacter = (Char ~= nil)
			if  not IsACharacter :: boolean then 
				CameraFuncs.Zoom(Cam, TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 100)
				KolossosMovesetUtils.WallHitWithVictimsChargeEnd(Actor, ChargeVelocity, ArmBone, FadeOutRoar, Connection, ChargeConnections)
			end
		end
		
		
	end)
	
	
	task.delay(1.9, function()
		if StateMachine:IsState("Stunned") or not StateMachine:IsState("UsingAbility") then
			return;
		end;
		StateMachine:Switch("Idle")
		
		--Disconnect connections, and fire to the server that charge has ended.
		Connection:Disconnect()
		ActionRemote:FireServer("Kolossos Charge End")
		ChargeVelocity:Destroy()
		Utilities.DisconnectConnections(ChargeConnections)
	
		--Stop the animations, reset the camera back to normal.
		Actor.AnimationTracks.ImpaleRun:Stop()
		Hum.CameraOffset = Vector3.zero
		CameraFuncs.Zoom(Cam, TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), 100)
	end)
end;



KolossosMoveset["Kolossos Charge End"] = function(Actor : SharedTypes.Actor<AnimationNames>)
	local Velocity  : BodyVelocity = Actor.Rig:FindFirstChildWhichIsA("BodyVelocity", true) :: BodyVelocity
	local ChargeImpale : AnimationTrack = Actor.AnimationTracks.ImpaleRun :: AnimationTrack
	local Charge : AnimationTrack = Actor.AnimationTracks.ChargeRun

	Utilities:Flash(Actor.Rig, SharedFlashObjects["Endlag Flash"])
	Velocity:Destroy()
	Utilities.DisconnectConnections(ChargeConnections)
	ChargeImpale:Stop()
	Charge:Stop()
	Actor.StateMachine:Switch("Idle")
end;


--[[
	Final notes : 
	-> I could have absolutely done this better, but it was rushed in a week.
	-> The server has to validate a LOOT of this.
]]

return KolossosMoveset