--!strict

--[[
    Initializes MetalSonic, the dependencies shouldn't
    be used outside of this.

	author: @awsomegamoraing
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService('UserInputService')
local TweenService		= game:GetService('TweenService')
local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Packages = Shared.Packages
local UtilFolder = Shared.Utilities

local Sounds = Assets.Sounds

local MetalSonic = script.Parent
local MetalSonicSounds = MetalSonic.Sounds

local AnimationsTracks   = MetalSonic.Animations
local Dependencies = MetalSonic.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)

local Data         = require(Dependencies["MetalSonic.Data"])
local Network      = require(Dependencies["MetalSonic.Network"])
const CONFIG	   = require(Dependencies["MetalSonic.Config"])

local Types        = require(Shared.Types)
local AbilityUtils = require(UtilFolder.AbilityUtilities)
local BaseNetwork  = require(Shared.BaseNetwork)
local jecs              = require(Packages.Jecs.jecs)
local Signal        = require(Packages.Signal)
local SoundUtilities	= require(UtilFolder.SoundUtilities)
local Utilities	        = require(UtilFolder.Utilities)
local SprintHandler = require(Shared.ClientSystems.MotionHandlers.BaseMovement.BaseMovement)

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
	
	RepairIndex = 0;
	IsRepairing = false;
	
	["Charge"]   = function(characterClassObject : ClientMetalSonicObject, MetalSonicWorld : jecs.World, MetalSonicEntity : jecs.Entity)
		local Character       = characterClassObject.Character
		local humanoid        = characterClassObject.Humanoid
		local root            = characterClassObject.HumanoidRootPart
		local StateMachine	  = characterClassObject.StateMachine
		local animationtracks = characterClassObject.AnimationTracks
		
		local Player = Players:GetPlayerFromCharacter(Character) :: Player
		local Mouse = Player:GetMouse() :: Mouse
		local CursorHandler = require(Player.PlayerScripts.Client.CursorHandler) :: {ForceShiftlock : (bool : boolean) -> ()}
		
		local State = Data.Charge.State
		-- local ChargeZoom = Utilities:NewMultiplier(Character, "FieldOfView", "ChargeZoom", 1)
		local speedMultiplier = characterClassObject.ActorMultipliers.Speed
		speedMultiplier:AddMultiplier("ChargeZoom", 1)

		local ChargeStartTrack = animationtracks.Moveset.ChargeStart
		local ChargeTrack = animationtracks.Moveset.ChargeLoop
		ChargeTrack.Looped = true
		
		local LinearVelocity = Instance.new("LinearVelocity")
		local ChargeConnection : RBXScriptConnection
		
		--EcsSystems.Flash(Character, MetalSonicWorld:get(MetalSonicEntity, Data.Charge.Flash) :: Components.FlashComponent)
		StateMachine:Switch("Ability", Data.Charge.State)
		CursorHandler.ForceShiftlock(true)
		animationtracks.Moveset.ChargeStart:Play()

		speedMultiplier:TweenMultiplier("ChargeZoom", .75, CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		-- TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		-- 	Value = 0.75;
		-- }):Play() -- memes tagged
		
		Network.packets.Charge.send({
			Delay = CONFIG.CHARGE_DELAY;
			Duration = State.AbilityDuration;
		}, Player)
		
		task.delay(CONFIG.CHARGE_DELAY, function()
			if not Character or not root or not StateMachine then return end
			
			LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
			LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
			LinearVelocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
			LinearVelocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
			LinearVelocity.Attachment0 = root.RootAttachment
			LinearVelocity.Parent = Character
			LinearVelocity.MaxForce = math.huge
			LinearVelocity.Enabled = false
			
			speedMultiplier:TweenMultiplier("ChargeZoom", 1.5, CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, true, true)
			-- TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			-- 	Value = 1.5;
			-- }):Play()
			
			ChargeTrack:Play()
			SetMass(Character, true)
			TurningToMouse = true
			ChargeConnection = RunService.RenderStepped:Connect(function()
				if not Character or not root or not StateMachine or not LinearVelocity then return end
				humanoid:Move(root.CFrame.LookVector * 150, false)
			end)
		end)
		
		task.delay(State.AbilityDuration - (State.AbilityDuration / State.AbilityDuration), function()
			if not Character or not root or not StateMachine then return end
			
			speedMultiplier:TweenMultiplier("ChargeZoom", 1, CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, true, true)
			-- TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			-- 	Value = 1;
			-- }):Play()
			
			ChargeTrack:Stop()
			TurningToMouse = false
			CursorHandler.ForceShiftlock(false)
			ChargeConnection:Disconnect()
			LinearVelocity:Destroy()
			return
		end)
		
		StateMachine.OnSwitched:Once(function()
			if not Character or not root or not StateMachine then return end
			
			-- ChargeZoom:Destroy()
			speedMultiplier:RemoveMultiplier("ChargeZoom")
			SetMass(Character, false)
			return
		end)
	end;
};

MetalSonicInit["Self-Repair"] = function(characterClassObject : ClientMetalSonicObject, MetalSonicWorld : jecs.World, MetalSonicEntity : jecs.Entity)
	local Character       = characterClassObject.Character
	local Root            = characterClassObject.HumanoidRootPart
	local StateMachine	  = characterClassObject.StateMachine
	local Animationtracks = characterClassObject.AnimationTracks
	
	local RepairStart = Animationtracks.Moveset.RepairStart
	RepairStart.Priority = Enum.AnimationPriority.Action3
	
	local RepairLoop = Animationtracks.Moveset.RepairLoop
	RepairLoop.Priority = Enum.AnimationPriority.Action2
	RepairLoop.Looped = true
	
	local RepairEnd = Animationtracks.Moveset.RepairEnd
	RepairEnd.Priority = Enum.AnimationPriority.Action2
	
	local Repair = Animationtracks.Moveset.Repair
	Repair.Priority = Enum.AnimationPriority.Action4
	

	local Player = Players:GetPlayerFromCharacter(Character) :: Player
	local DividedInterval = CONFIG.REPAIR_INTERVAL / 2 -- This is so the transitioning is more quicker and perceivable
	
	if not Character or not Root or not StateMachine then return end
	
	StateMachine:Switch("Ability", Data.Repair.State)
	RepairStart:Play()
	RepairLoop:Play()
	
	BaseNetwork.Utilities.packets.Sound.send({
		Origin = Root;
		Sound = MetalSonicSounds.Moveset.Repair.RepairStart;
		Play = true;
	}, Player)
	
	MetalSonicInit.IsRepairing = true
	
	repeat
		if not Character or not Root or not StateMachine then return end
		
		task.wait(DividedInterval) -- First Wait Half (1/2)
		if not Character or not Root or not StateMachine then return end
		
		Repair:Play()
		MetalSonicInit.RepairIndex += 1
		Network.packets.Repair.send(CONFIG.HEAL_AMOUNT, Player) -- Maybe change this later so it uses a heal function that Cream also uses?
		
		task.wait(DividedInterval) -- Last Wait Half (2/2)
	until MetalSonicInit.RepairIndex >= CONFIG.REPAIR_MAX or not MetalSonicInit.IsRepairing
	
	if not Character or not Root or not StateMachine then return end -- sorry for the spam but we need this incase the character is destroyed
	
	BaseNetwork.Utilities.packets.Sound.send({
		Origin = Root;
		Sound = MetalSonicSounds.Moveset.Repair.End;
		Play = true;
	}, Player)
	
	MetalSonicInit.RepairIndex = 0
	MetalSonicInit.IsRepairing = false
	
	RepairLoop:Stop()
	RepairEnd:Play()
	
	StateMachine:Switch("Idle")
end

function MetalSonicInit:UseAbility(characterClassObject : ClientMetalSonicObject, abilityName : Data.MetalSonicAbilities)
	local StateMachine = characterClassObject.StateMachine 
	if StateMachine:IsState("Ability") then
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
	
	MetalSonicInit.RepairIndex = 0
	MetalSonicInit.IsRepairing = false
	
	self.Connections.Sprint = RunService.RenderStepped:Connect(function()
		if not SprintHandler.Sprinting then
			BaseNetwork.Utilities.packets.VFX.send({
				Origin = Character.VFX.Rocket;
				EmitAmount = false;
			})
			return
		end
		BaseNetwork.Utilities.packets.VFX.send({
			Origin = Character.VFX.Rocket;
			EmitAmount = true;
		})
	end)
	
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