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

local MetalSonicInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
	["Charge"]   = function(characterClassObject : ClientMetalSonicObject, MetalSonicWorld : jecs.World, MetalSonicEntity : jecs.Entity)
		--CHARGE_PACKET.send("Laugh Start")
		local character       = characterClassObject.Character
		local humanoid        = characterClassObject.Humanoid
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		
		
		local Player = Players:GetPlayerFromCharacter(character) :: Player
		local Mouse = Player:GetMouse() :: Mouse
		local CursorHandler = require(Player.PlayerScripts.Client.CursorHandler) :: {ForceShiftlock : (bool : boolean) -> ()}
		
		
		statemachine:Switch("Ability", Data.Charge.State)
		
		local ChargeConnection : RBXScriptConnection
		local TurningConnection : RBXScriptConnection
		
		local NewAttachment = Instance.new("Attachment")
		NewAttachment.Parent = root

		--EcsSystems.Flash(character, MetalSonicWorld:get(MetalSonicEntity, Data.Charge.Flash) :: Components.FlashComponent)
		local LinearVelocity = Instance.new("LinearVelocity")
		LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		LinearVelocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
		LinearVelocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
		LinearVelocity.Attachment0 = root.RootAttachment
		LinearVelocity.Parent = character
		LinearVelocity.MaxForce = math.huge
		LinearVelocity.Enabled = false
		
		if not character or not root or not statemachine then return end
		
		CursorHandler.ForceShiftlock(true)
		TurningToMouse = true
		
		ChargeConnection = RunService.RenderStepped:Connect(function()
			if not character or not root or not statemachine or not LinearVelocity then return end
			humanoid:Move(root.CFrame.LookVector * 15, false)
		end)

		TurningConnection = RunService.RenderStepped:Connect(function()
			if TurningToMouse then
				humanoid.AutoRotate = false
				root.CFrame = root.CFrame:Lerp(CFrame.new(root.Position, Vector3.new(Mouse.Hit.Position.X, root.Position.Y, Mouse.Hit.Position.Z)), 0.25 / 2)
			else
				humanoid.AutoRotate = true
			end
		end)
		
		statemachine.OnSwitched:Once(function()
			TurningToMouse = false
			CursorHandler.ForceShiftlock(false)
			ChargeConnection:Disconnect()
			TurningConnection:Disconnect()
			LinearVelocity:Destroy()
			NewAttachment:Destroy()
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
	
	
	--[[local IK = Utilities.Make("IKControl", {Type = Enum.IKControlType.LookAt, Weight = 0.3, Parent = Root, ChainRoot = Actor.Rig:FindFirstChild("Torso2", true),
		EndEffector = Character:FindFirstChild("Head", true), Target = CamControlPart
	})  :: IKControl

	IK.Enabled = true]]
	

	return self.Connections :: {RBXScriptConnection};
end;

type ClientMetalSonicObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.MetalSonicAnimationTracks>


return MetalSonicInit