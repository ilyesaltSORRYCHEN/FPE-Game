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

local CharacterServices   = require(Assets.Actors.CharacterUtils.CharacterKitServices) 
local SharedTypes 	 	  = require(Shared.SharedTypes)
local FSMTypes			  = require(Shared.Services.StateMachine.Components.Types)
local SharedFlashObjects  = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	  = require(Shared.SharedTypes)

local CameraShaker		  = CharacterServices.CameraShaker
local Movement			  = CharacterServices.Movement
local CameraFuncs		  = CharacterServices.CameraFunctions
local SoundUtilities	  = CharacterServices.SoundUtilities
local BetterAnimate		  = CharacterServices.BetterAnimate
local SharedStates		  = CharacterServices.StateObjectHelpers
local Utilities			  = CharacterServices.Utilities

local Data				  = require(script.Parent["2011xData"])
local Plr 				  = game.Players.LocalPlayer :: Player
local PlrGui			  = Plr.PlayerGui
local Cam				  = workspace.CurrentCamera :: Camera

local _2011xSounds	= script.Parent.Parent.Sounds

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


local function ToggleVisibility(X : Model, toggle : boolean) : ()
	Utilities.forEach(X:GetDescendants(), function(Part : BasePart)
		if Part:IsA("BasePart") and not Part.Name:find("Root") then 
			Utilities.Tween(Part, TweenInfo.new(0.8), {Transparency = toggle and 0 or 1})
		end;
	end)
end;

function Moveset.Start(Actor : SharedTypes.DefaultExeClientActor)
	local Connections : {RBXScriptConnection} = {}
	local Abilities : Frame =  PlrGui:WaitForChild("GameUI"):WaitForChild("Game"):WaitForChild("Abilities") 
	Abilities.Visible = true
	local AbilityIcons = Abilities:WaitForChild("Bar")
	
	
	
	--Actor.StateMachine:Switch("Stunned" , {StunDuration = 4})
	


	return Connections :: ({RBXScriptConnection})
end;



function Moveset.Charge(Actor : SharedTypes.DefaultExeClientActor, CooldownObject : SharedTypes.CooldownObject, DefaultCD : number)
	local StateMachine 	   = Actor.StateMachine
	if StateMachine:IsState("UsingAbility") then 
		return;
	end;
	
	local _11xCharacter    = Actor.Rig
	local ChargeSounds	   = _2011xSounds.Charge
	local Root 	   : BasePart = _11xCharacter:FindFirstChild("HumanoidRootPart")
	local Hum	   : Humanoid = _11xCharacter:FindFirstChildWhichIsA("Humanoid", true)
	if not Root then 
		return;
	end;
	
	--Switching state, creating space in memory for the charge connection (holy overcomplicated explanation.)
	local ChargeConnection : RBXScriptConnection
	StateMachine:Switch('UsingAbility', Data.StateObjects["Charge Startup"])
	StateMachine.OnSwitched:Once(function()
		CooldownObject:SetTimer(DefaultCD)
	end)
	for I = 1, 3, 1 do 
		Utilities:Flash(_11xCharacter, Data.Flashes.Charge)
		SoundUtilities.PlaySound(Root, ChargeSounds["Charge Startup"], true)
		ActionRemote:FireServer("Charge Startup")
		
		task.wait(2 - I / 2)
	end;
	StateMachine:Switch('UsingAbility', Data.StateObjects.Charge)
	
--	ActionRemote:FireServer("Charge")
	SoundUtilities.PlaySound(Root, ChargeSounds.Charge, true)
	Actor.AnimationTracks.Charge.Looped = true
	Actor.AnimationTracks.Charge:Play(nil, 6, 1)
	local now = workspace:GetServerTimeNow()
	
	Hum:ChangeState(Enum.HumanoidStateType.Physics)
	
	ChargeConnection = RunService.Heartbeat:Connect(function()
		if workspace:GetServerTimeNow() - now > 6 then 
			Actor.AnimationTracks.Charge:Stop()
			StateMachine:Switch("Idle")
			ChargeConnection:Disconnect()
			Hum:ChangeState(Enum.HumanoidStateType.Running)
			return;
		end;
		if not Root then 
			ChargeConnection:Disconnect() 
			return;
		end;
		
		Root.AssemblyLinearVelocity = workspace.CurrentCamera.CFrame.LookVector 
		
	end)
end;



return Moveset