--!strict

--[[
    Initializes Tails, the dependencies shouldn't
    be used outside of this.

	author: @awsomegameoraing
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService('UserInputService')
local TweenService		= game:GetService('TweenService')
local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Tails = script.Parent

local AnimationsTracks   = Tails.Animations
local Dependencies = Tails.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["Tails.Data"])
local Network      = require(Dependencies["Tails.Network"])
const CONFIG	   = require(Dependencies["Tails.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)


local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local TailsInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
};

local Passives = {
	FlyAmount = 100;
	Flying = false;
}


local function ClampFlight(Origin : number, Amount : number)
	return math.clamp(Origin + Amount, -1, 15)
end


function TailsInit:UseAbility(characterClassObject : ClientTailsObject, abilityName : Data.TailsAbilities)
	local Statemachine = characterClassObject.StateMachine 
	if Statemachine:IsState("Ability") or Statemachine:IsState("Stunned") then
		return;
	end;

	if TailsInit[abilityName] then 
		TailsInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;


function Passives:UpdateFlying(Origin : number, Velocity : BodyVelocity)
	--	if GlideTrack and not GlideTrack.IsPlaying then GlideTrack:Play() end
	
	Velocity.Velocity = (workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)) + Vector3.new(0, Origin, 0)
	
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then 
		Origin = ClampFlight(Origin, 0.05)
	else 
		Origin = ClampFlight(Origin, -0.05)
	end
end


function Passives:Fly(root : BasePart, Connections : {RBXScriptConnection}, GlideTrack : AnimationTrack)
	local character = root.Parent :: Model
	if not character then return nil end
	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid
	if not humanoid then return nil end
	
	local IsAirborne = false :: boolean
	
	local FlightConnection : RBXScriptConnection
	local YAxis			= 0
	
	
	





	local Velocity : BodyVelocity = Utilities.Make("BodyVelocity", {
		MaxForce = Vector3.new(9000, 9000, 9000) * 1000;
		Parent = nil;
	}) :: BodyVelocity

	table.insert(Connections, humanoid.StateChanged:Connect(function(_, newState : Enum.HumanoidStateType)
		if newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Freefall then
			IsAirborne = true
		else
			IsAirborne = false
		end
	end) :: RBXScriptConnection)

	--[[table.insert(Connections, UserInputService.InputBegan:Connect(function(InputObject)
		if InputObject.KeyCode == Enum.KeyCode.Space then
			Velocity.Parent = root
			local FlightConnection : RBXScriptConnection? = nil
			local FlightConnection = RunService.RenderStepped:Connect(function(dt)
				if not IsAirborne then
					Velocity.Parent = nil
					--					GlideTrack:Stop(0.2)
					if FlightConnection then
						FlightConnection:Disconnect()
						FlightConnection = nil
					end
					return
				end
			end)
		end
		return
	end))]]
	
	table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
		if IsAirborne then
			Velocity.Parent = nil
			self:UpdateFlying(YAxis, Velocity)
			return
		end
	end))
	
	return nil
end


function TailsInit:Init(characterClassObject : ClientTailsObject, animationTracks : Data.TailsAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	Passives:Fly(characterClassObject.HumanoidRootPart, self.Connections, nil)

	return self.Connections :: {RBXScriptConnection};
end;

type ClientTailsObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.TailsAnimationTracks>


return TailsInit