--!strict

--[[
    Initializes Cream, the dependencies shouldn't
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

local Cream = script.Parent

local AnimationsTracks   = Cream.Animations
local Dependencies = Cream.Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["Cream.Data"])
local Network      = require(Dependencies["Cream.Network"])
const CONFIG	   = require(Dependencies["Cream.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

--Network = Network.packets
local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local CreamVFX = Cream.VFX

---wont be constant because skins can change the sounds.
---local ChargeWarn		= CreamSounds:FindFirstChild("Danger") :: Sound ---yk that little WHOOSH sound that plays
--when Cream is in the charge startup? that.


---Constants (in this case, ability network packets)
--const CHARGE_PACKET     = Network.Laugh
--const BEACON_PACKET     = Network.Beacon

local CreamInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
};

local Passives = {
	CheeseModel = nil :: Model?;
	CheeseTarget = nil :: BasePart?;
	IsCheeseAlive = true;
	CheeseHp = CONFIG.CheeseHp;
	CheeseNbLife = CONFIG.CheeseNbLife;
	IsGliding = false;
}



function CreamInit:UseAbility(characterClassObject : ClientCreamObject, abilityName : Data.CreamAbilities)
	local Statemachine = characterClassObject.StateMachine 
	if Statemachine:IsState("Ability") or Statemachine:IsState("Stunned") then
		return;
	end;

	if CreamInit[abilityName] then 
		CreamInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;


function Passives:UpdateGliding(character : Model, root : BasePart, Velocity : BodyVelocity, GlideTrack : AnimationTrack)
--	if GlideTrack and not GlideTrack.IsPlaying then GlideTrack:Play() end
	local glideSpeed = CONFIG.GlideSpeed
	local glideDescent = CONFIG.GlideDescent
	local lookVector = root.CFrame.LookVector
	
	root.CFrame = CFrame.new(root.Position, root.Position + lookVector)

	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {character}
	local ray = workspace:Raycast(root.Position, root.CFrame.LookVector * 4, Params)
	if ray then
		Velocity.Velocity = Vector3.new(0, -glideDescent, 0)
	else
		Velocity.Velocity = Vector3.new(lookVector.X * glideSpeed, -glideDescent, lookVector.Z * glideSpeed)
	end

end


function Passives:Glide(root : BasePart, GlideTrack : AnimationTrack, Connections : {RBXScriptConnection}) : {RBXScriptConnection}?
	local character = root.Parent :: Model
	if not character then return nil end
	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid
	if not humanoid then return nil end
	local IsAirborne = false :: boolean
	
	local Velocity : BodyVelocity = Utilities.Make("BodyVelocity", {MaxForce = Vector3.new(50000, 50000, 50000) * 1000, Parent = nil}) :: BodyVelocity

	table.insert(Connections, humanoid.StateChanged:Connect(function(_, newState : Enum.HumanoidStateType)
		if newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Freefall then
			IsAirborne = true
		else
			IsAirborne = false
		end
	end) :: RBXScriptConnection)

	table.insert(Connections, UserInputService.InputBegan:Connect(function(InputObject)
		if self.IsGliding and InputObject.KeyCode == Enum.KeyCode.Space then
			self.IsGliding = false
			return
		end
		if not self.IsGliding and InputObject.KeyCode == Enum.KeyCode.Space and IsAirborne then
			self.IsGliding = true
			Velocity.Parent = root

			local GlideConnection : RBXScriptConnection? = nil
			local GlideConnection = RunService.Heartbeat:Connect(function(dt)
				if not self.IsGliding or not IsAirborne then
					self.IsGliding = false
					Velocity.Parent = nil
--					GlideTrack:Stop(0.2)
					if GlideConnection then
						GlideConnection:Disconnect()
						GlideConnection = nil
					end
					return
				end
				self:UpdateGliding(character, root, Velocity, GlideTrack)
			end)
		end
		return
	end))
	
	return Connections
end


function CreamInit:CheeseInit(root : BasePart, animationTracks : Data.CreamAnimationTracks)
	Passives.CheeseModel = CreamVFX.Cheese:Clone()
	if not Passives.CheeseModel then
		warn("[CREAM] Cheese model coundln't be initialized")
		return
	end

	Passives.CheeseTarget = root
	if not Passives.CheeseTarget then
		warn("[CREAM] Cheese target coundln't be initialized")
		return
	end

	Passives.CheeseModel.Parent = workspace.Map.Testing
	Passives.CheeseModel:PivotTo(Passives.CheeseTarget.CFrame)

	local Offset = CFrame.new(-2, 2, 2)
	local CheesePosition = Passives.CheeseTarget.CFrame * Offset

	Data.construct(Passives.CheeseTarget, animationTracks)

	table.insert(self.Connections :: {any}, RunService.Heartbeat:Connect(function(Elapsed)
		if Passives.IsCheeseAlive and Passives.CheeseModel then
			if not Passives.CheeseTarget then
				warn("[Cream] Can't find cheese target")
			else
				local TargetPosition = Passives.CheeseTarget.CFrame * Offset
				CheesePosition, _ = TweenService:SmoothDamp(CheesePosition, TargetPosition, Vector3.zero, 0.05, nil, Elapsed)
				Passives.CheeseModel:PivotTo(CheesePosition)
			end
		end
	end))
end


function CreamInit:Init(characterClassObject : ClientCreamObject, animationTracks : Data.CreamAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;

	self:CheeseInit(characterClassObject.HumanoidRootPart, animationTracks)
	characterClassObject.Animate:SetSpeed(CONFIG.ANIMATION_SPEED :: number)
	
	-- Passives init
	-- TODO: REPLACE animationTracks.Movement.Idle BY THE GLIDING ONE
	Passives:Glide(characterClassObject.HumanoidRootPart, animationTracks.Moveset.Glide, self.Connections)

	return self.Connections :: {RBXScriptConnection};
end;

type ClientCreamObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CreamAnimationTracks>


return CreamInit