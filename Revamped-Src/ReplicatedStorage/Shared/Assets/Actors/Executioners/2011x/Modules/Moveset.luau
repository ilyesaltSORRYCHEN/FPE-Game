--!strict
type _2011xAnimationNames = "Run" | "Idle" | "Walk" | "ChargeLoop" | "M1s" | "Fall" | "Holding" | "StunLoop" | "StunStart" | "Invisibility" | "Rage" | "Emotes" | "Charge"


local UserInputService    = game:GetService("UserInputService")
local RunService 		  = game:GetService("RunService")
local TweenService        = game:GetService("TweenService")
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')

local Shared			  = ReplicatedStorage.Shared
local Assets			  = Shared.Assets
local Libraries			  = Shared.Libraries
local Remotes			  = Shared.Remotes

local SharedTypes 	 	  = require(Shared.SharedTypes)
local FSMTypes			  = require(Shared.Services.StateMachine.Components.Types)
local SharedFlashObjects  = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	  = require(Shared.SharedTypes)
local CameraShaker		  = require(Shared.ClientSystems.Character.CameraShaker)
local Movement			  = require(Assets.Actors.Components.Movement)
local CameraFuncs		  = require(Assets.Actors.Components.CameraFuncs)
local SoundUtilities	  = require(Assets.Actors.Components.SoundUtilities)


local Utilities			  = require(Libraries.Utilities)

local Data				  = require(script.Parent.Data)
local Plr 				  = game.Players.LocalPlayer :: Player
local PlrGui			  =  Plr.PlayerGui
local Cam				  = workspace.CurrentCamera :: Camera

local MainCameraShake = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(camcf : CFrame)
	Cam.CFrame *= camcf
end)

MainCameraShake:Start()

local ActionRemote	 	  = Remotes.Action
local StateRemote		  = Remotes.State
local Replicator		  = Remotes.Replicator




local Moveset = {}
Moveset.isInvis = false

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

function Moveset.Start(Actor : SharedTypes.Actor<_2011xAnimationNames>)
	local Connections : {RBXScriptConnection} = {}
	local Abilities : Frame =  PlrGui:WaitForChild("GameUI"):WaitForChild("Game"):WaitForChild("Abilities") 
	Abilities.Visible = true
	local AbilityIcons = Abilities:WaitForChild("Bar")

	table.insert(Connections :: {any}, Actor.OnStunned:Connect(function(From : BasePart, StunnedObject : {StunDuration : number})
		Actor.StateMachine:Switch("Stunned", StunnedObject)

	end) :: any)

	--Actor.StateMachine:Switch("Stunned" , {StunDuration = 4})

	--Start passives
	table.insert(Connections :: any, Moveset.M1s(Actor))



	return Connections :: ({RBXScriptConnection})
end

local ChargeConnections = {}


function Moveset.M1s(Actor : SharedTypes.Actor<_2011xAnimationNames>) : (RBXScriptConnection?)
	local Mouse        = Plr:GetMouse()
	local Character    = Actor.Rig			:: any
	local StateMachine = Actor.StateMachine
	
	local M1s : {[string] : AnimationTrack}	       = Actor.AnimationTracks.M1s :: {[string] : AnimationTrack}
	for _, Track : AnimationTrack in M1s do 
		Track.Priority = Enum.AnimationPriority.Action
	end
	
	if Moveset.isInvis == true then return nil end
	
	local CanPunch = true

	return Mouse.Button1Down:Connect(function()
		if not StateMachine:IsState("Idle") or not CanPunch then return end
		CanPunch = false
		local M1 = GetRandomAnim(M1s)
		M1:Play(nil, 3, 1.5)
		SoundUtilities.PlaySound(Character.HumanoidRootPart, Actor.Folder.Sounds.M1s, true)
		task.delay(M1.Length / 3, function()
			ActionRemote:FireServer("2011x M1")
		end)
		task.delay(2, function()
			CanPunch = true
		end)

	end) :: (RBXScriptConnection);
end;

Moveset["Charge"] = function(Actor : SharedTypes.Actor<_2011xAnimationNames>, CooldownObj, DefaultCooldown : number) : (RBXScriptConnection?)
	local StateMachine = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") or StateMachine:IsState("Stunned") or Moveset.isInvis == true then return end
	CooldownObj:SetTimer(DefaultCooldown)
	local Sounds						= Actor.Folder.Sounds
	local XExe							= Actor.Rig
	local Root:BasePart				    = XExe.PrimaryPart :: BasePart
	local Now		   				    = workspace:GetServerTimeNow()
	local Animator    : Animator		= XExe:FindFirstChildWhichIsA("Animator", true) :: Animator
	local AnimationTracks				= Actor.AnimationTracks
	local ArmBone						= XExe:FindFirstChild("LeftHand", true) :: Bone
	
	local ChargeTrack 					= AnimationTracks.Charge  :: AnimationTrack
	local HoldingTrack 					= AnimationTracks.Holding  :: AnimationTrack
	ChargeTrack.Priority = Enum.AnimationPriority.Action4
	HoldingTrack.Priority = Enum.AnimationPriority.Action4

	local Velocity:BodyVelocity 		= Utilities.Make("BodyVelocity", {Parent = Root, MaxForce = Vector3.new(90000, 90000, 90000) * 500}) :: BodyVelocity
	local Connection:RBXScriptConnection
	
	for i = 1, 3 do
		Utilities:Flash(XExe, SharedFlashObjects["Charge Flash"])
		SoundUtilities.PlaySound(Root, Sounds["Charge Startup"], true) 
		task.wait(0.65)
	end
	
	task.wait(0.2)
	
	StateMachine:Switch("UsingAbility", {AbilityDuration = 8, AbilityName = "Charge"})
	local Roar : Sound = SoundUtilities.PlaySound(Root, Sounds["2011x charge"])  :: Sound
	Roar.TimePosition = 0
	Roar:Play()
	Roar.Volume = 1
	local FadeOutRoar = Utilities.Tween(Roar, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0})
	FadeOutRoar.Completed:Once(function()
		Roar:Stop()
	end)
	
	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {XExe}

	Root.CFrame = CFrame.new(Root.CFrame.Position, Root.CFrame.Position + (Cam.CFrame.LookVector))
	
	local now  = workspace:GetServerTimeNow()
	local drag = 0.1
	local hitOnce = false

	ChargeTrack:Play(0.1, 99, 1)
	local Hits: {Model} 				= {}

	--Charge Runservice connection.
	Connection = RunService.RenderStepped:Connect(function(dt:number)
		local Elapsed = workspace:GetServerTimeNow() - now

		if Elapsed > 6.5 and #Hits == 0 then
			StateMachine:Switch("Idle")
			return
		end

		if StateMachine:IsState("Stunned") ::boolean then Velocity:Destroy() Connection:Disconnect() end
		
		if hitOnce == false then
			Root.CFrame  	  = CFrame.lookAt(Root.Position, Root.Position + (Cam.CFrame.LookVector)) :: CFrame
			Velocity.Velocity = (Root.CFrame.LookVector * (110 - drag)) :: Vector3
			drag += 0.115
		end

		local ray = workspace:Raycast(Root.Position - Vector3.new(0, 4, 0), Root.CFrame.LookVector * 6, Params)

		if ray then
			local model = ray.Instance:FindFirstAncestorOfClass("Model")
			local humanoid = model and model:FindFirstChildWhichIsA("Humanoid")
			local Char = humanoid and model
			local IsACharacter = Char ~= nil

			if Char == workspace or Char == XExe then return end
			if IsACharacter and not table.find(Hits, Char) then 
				if hitOnce then return end
				hitOnce = true
				if ChargeTrack.IsPlaying then ChargeTrack:Stop() end
				Velocity:Destroy()
				HoldingTrack:Play() -- 1.12
				Root.CFrame = Root.CFrame * CFrame.Angles(Root.CFrame.X, 180, Root.CFrame.Z)
				
				table.insert(Hits, Char)

				local VictimRoot : BasePart = Char.HumanoidRootPart :: BasePart
				drag = 0
				Params.FilterDescendantsInstances = {XExe, Char}
				MainCameraShake:ShakeOnce(5, 10, 0.1, 0.2)
				ActionRemote:FireServer("2011x Charge Hit", Char)
				
				HoldingTrack:GetMarkerReachedSignal("throw"):Once(function()
					MainCameraShake:ShakeOnce(5, 10, 0.1, 0.2)
					
					for i, connection : RBXScriptConnection in ChargeConnections do 
						connection:Disconnect()
						ChargeConnections[i] = nil
					end
					
					ActionRemote:FireServer("2011x Charge End", Hits, true) Velocity:Destroy() Connection:Disconnect() ChargeTrack:Stop() Hits = {}
					ChargeTrack:Stop()
					Hits = {}
					Utilities.DisconnectConnections(ChargeConnections)
					SoundUtilities.PlaySound(Root, Sounds.WallSlam, true)
					Utilities.forEach(Hits, function(Char : SharedTypes.LivingEntity)
						Char.HumanoidRootPart.CanCollide = true
					end)
				end)

				table.insert(ChargeConnections, 
					RunService.RenderStepped:Connect(function()
						for _, Part in Char:GetDescendants() do 
							if Part:IsA("BasePart") then 
								Part.CanCollide = false
							end
						end
						
						VictimRoot.CFrame = ArmBone.CFrame
					end))

				return
			end
		end
	end)
	
	task.wait(8)
	
	ActionRemote:FireServer("2011x Charge End", Hits, true) Velocity:Destroy() Connection:Disconnect() ChargeTrack:Stop() Hits = {}
	ChargeTrack:Stop()
	
	return Connection :: (RBXScriptConnection);
end;

Moveset["Invisible"] = function(Actor : SharedTypes.Actor<_2011xAnimationNames>, CooldownObj, DefaultCooldown : number)
	local StateMachine = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") or StateMachine:IsState("Stunned") or Moveset.isInvis == true then return end
	CooldownObj:SetTimer(DefaultCooldown)
	local Hits: {Model} 				= {}
	local Sounds						= Actor.Folder.Sounds
	local XExe							= Actor.Rig
	local Root:BasePart				    = XExe.PrimaryPart :: BasePart
	local Now		   				    = workspace:GetServerTimeNow()
	local Animator    : Animator		= XExe:FindFirstChildWhichIsA("Animator", true) :: Animator
	local AnimationTracks				= Actor.AnimationTracks
	
	local InvisAmn = 15
	local CurAmn = 0
	
	for i, MeshPart in XExe:GetDescendants() do 
		if MeshPart:IsA("MeshPart") then 
			MeshPart.Transparency = 0.99999
		end
	end
	
	XExe.InvisHL.Enabled = true
	XExe.HumanoidRootPart.InvisBar.Enabled = true
	Moveset.isInvis = true
	
	ActionRemote:FireServer("2011x Invis", InvisAmn)
	
	while CurAmn < InvisAmn do
		CurAmn += 1
		wait(1)
	end
	
	XExe.InvisHL.Enabled = false
	XExe.HumanoidRootPart.InvisBar.Enabled = false
	Moveset.isInvis = false
	
	for i, MeshPart in XExe:GetDescendants() do 
		if MeshPart:IsA("MeshPart") then 
			MeshPart.Transparency = 0
		end
	end
	
	return
end

Moveset["God Trickery"] = function(Actor : SharedTypes.Actor<_2011xAnimationNames>, CooldownObj, DefaultCooldown : number)
	local StateMachine = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") or StateMachine:IsState("Stunned") or Moveset.isInvis == true then return end
	CooldownObj:SetTimer(DefaultCooldown)
	local Hits: {Model} 				= {}
	local Sounds						= Actor.Folder.Sounds
	local XExe							= Actor.Rig
	local Root:BasePart				    = XExe.PrimaryPart :: BasePart
	local Now		   				    = workspace:GetServerTimeNow()
	local Animator    : Animator		= XExe:FindFirstChildWhichIsA("Animator", true) :: Animator
	local AnimationTracks				= Actor.AnimationTracks
	
	local InfoTween = TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, false, 0)
	
	StateMachine:Switch("UsingAbility", {AbilityDuration = 2.24, AbilityName = "GodTrickery"})

	for i, MeshPart in XExe:GetDescendants() do 
		if MeshPart:IsA("MeshPart") then
			local InvisTween = TweenService:Create(MeshPart, InfoTween, {Transparency = 1})
			InvisTween:Play()
		end
	end
	
	Moveset.isInvis = true
	
	wait(1.5)
	
	local RandomSurvivor = workspace.Players.Survivors:GetChildren()[math.random(1, #workspace.Players.Survivors:GetChildren())]
	
	local RandomSurvivorRoot = RandomSurvivor.PrimaryPart :: BasePart
	
	Root:PivotTo(RandomSurvivorRoot.CFrame * CFrame.new(0, 0, 5))
	Root.Anchored = true
	
	Moveset.isInvis = false
	
	for i, MeshPart in XExe:GetDescendants() do 
		if MeshPart:IsA("MeshPart") then
			MeshPart.Transparency = 0
		end
	end
	
	XExe.GTHL.Enabled = true
	
	wait(0.74)
	
	local Tween = TweenService:Create(Root, TweenInfo.new(0.25), {CFrame = RandomSurvivorRoot.CFrame})
	Tween:Play()
	
	RandomSurvivor.Humanoid.Health -= 25
	
	Tween.Completed:Once(function()
		XExe.GTHL.Enabled = false
		Root.Anchored = false
	end)
	
	return
end

return Moveset