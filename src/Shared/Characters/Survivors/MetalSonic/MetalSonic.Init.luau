--!strict

--[[
    Initializes MetalSonic, the dependencies shouldn't
    be used outside of this.

	author: @awsomegamoraing
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')
local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local MetalSonic = script.Parent

local AnimationsTracks   = MetalSonic.Animations
local Dependencies = MetalSonic.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["MetalSonic.Data"])
local Network      = require(Dependencies["MetalSonic.Network"])
const CONFIG	   = require(Dependencies["MetalSonic.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local TurningToMouse = false

local function SetMass(Character : Model, Bool : boolean)
	for _, Part in Character:GetDescendants() do
		if Part:IsA("BasePart") then
			Part.Massless = true
		end
	end
end

local MetalSonicInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
	
	["Charge"]   = function(characterClassObject : ClientMetalSonicObject, MetalSonicWorld : jecs.World, MetalSonicEntity : jecs.Entity)
		--CHARGE_PACKET.send("Laugh Start")
		local Character       = characterClassObject.Character
		local humanoid        = characterClassObject.Humanoid
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local animationtracks = characterClassObject.AnimationTracks
		
		local Player = Players:GetPlayerFromCharacter(Character) :: Player
		local Mouse = Player:GetMouse() :: Mouse
		local CursorHandler = require(Player.PlayerScripts.Client.CursorHandler) :: {ForceShiftlock : (bool : boolean) -> ()}
		
		local State = Data.Charge.State
		local ChargeZoom = Utilities:NewMultiplier(Character, "FieldOfView", "ChargeZoom", 1)
		
		local ChargeStartTrack = animationtracks.Moveset.ChargeStart
		local ChargeTrack = animationtracks.Moveset.ChargeLoop
		ChargeTrack.Looped = true
		
		local LinearVelocity = Instance.new("LinearVelocity")
		local ChargeConnection : RBXScriptConnection
		
		--EcsSystems.Flash(Character, MetalSonicWorld:get(MetalSonicEntity, Data.Charge.Flash) :: Components.FlashComponent)
		statemachine:Switch("Ability", Data.Charge.State)
		CursorHandler.ForceShiftlock(true)
		animationtracks.Moveset.ChargeStart:Play()
		TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Value = 0.75;
		}):Play()
		
		Network.packets.Charge.send({
			Delay = CONFIG.CHARGE_DELAY;
			Duration = State.AbilityDuration;
		}, Player)
		
		task.delay(CONFIG.CHARGE_DELAY, function()
			if not Character or not root or not statemachine then return end
			
			LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
			LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
			LinearVelocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
			LinearVelocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
			LinearVelocity.Attachment0 = root.RootAttachment
			LinearVelocity.Parent = Character
			LinearVelocity.MaxForce = math.huge
			LinearVelocity.Enabled = false
			
			TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 1.5;
			}):Play()
			
			ChargeTrack:Play()
			SetMass(Character, true)
			TurningToMouse = true
			ChargeConnection = RunService.RenderStepped:Connect(function()
				if not Character or not root or not statemachine or not LinearVelocity then return end
				humanoid:Move(root.CFrame.LookVector * 150, false)
			end)
		end)
		
		task.delay(State.AbilityDuration - (State.AbilityDuration / State.AbilityDuration), function()
			if not Character or not root or not statemachine then return end
			
			TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 1;
			}):Play()
			
			ChargeTrack:Stop()
			TurningToMouse = false
			CursorHandler.ForceShiftlock(false)
			ChargeConnection:Disconnect()
			LinearVelocity:Destroy()
			return
		end)
		
		statemachine.OnSwitched:Once(function()
			if not Character or not root or not statemachine then return end
			
			ChargeZoom:Destroy()
			SetMass(Character, false)
			return
		end)
	end;
};


function MetalSonicInit:UseAbility(characterClassObject : ClientMetalSonicObject, abilityName : Data.MetalSonicAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if MetalSonicInit[abilityName] then 
		MetalSonicInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;


function MetalSonicInit:Init(characterClassObject : ClientMetalSonicObject, animationTracks : Data.MetalSonicAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	TurningToMouse = false
	
	local Character = characterClassObject.Character
	local Root = characterClassObject.HumanoidRootPart
	local Humanoid = characterClassObject.Humanoid
	
	local Player = Players:GetPlayerFromCharacter(Character) :: Player
	local Mouse = Player:GetMouse() :: Mouse
	
	
	--[[local IK = Utilities.Make("IKControl", {Type = Enum.IKControlType.LookAt, Weight = 0.3, Parent = Root, ChainRoot = Actor.Rig:FindFirstChild("Torso2", true),
		EndEffector = Character:FindFirstChild("Head", true), Target = CamControlPart
	})  :: IKControl

	IK.Enabled = true]]
	
	
	
	self.Connections.Turning = RunService.RenderStepped:Connect(function()
		if TurningToMouse then
			Humanoid.AutoRotate = false
			Root.CFrame = Root.CFrame:Lerp(CFrame.new(Root.Position, Vector3.new(Mouse.Hit.Position.X, Root.Position.Y, Mouse.Hit.Position.Z)), 0.25 / 2)
		else
			Humanoid.AutoRotate = true
		end
	end)

	return self.Connections :: {RBXScriptConnection};
end;

type ClientMetalSonicObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.MetalSonicAnimationTracks>

return MetalSonicInit