--!strict

--[[
    Initializes Cream, the dependencies shouldn't
    be used outside of this.

	author: @sanshack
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
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
const Data         = require(Dependencies["Cream.Data"])
const Network      = require(Dependencies["Cream.Network"])
const CONFIG	   = require(Dependencies["Cream.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

const BaseNetwork  = require(Shared.BaseNetwork)

--Network = Network.packets
local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local CreamSounds = Cream.Sounds

local Passives = {
	IsGliding = false;
}

local TurningToMouse = false

local CreamInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
	CheeseTarget = nil :: Player?;
	CommandSelect = nil :: Player?;

	["Adrenaline Rush"] = function(characterClassObject : ClientCreamObject, CreamWorld : jecs.World, CreamEntity : jecs.Entity)
		local animationTracks = characterClassObject.AnimationTracks
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local humanoid		  = characterClassObject.Humanoid :: Humanoid
		
		local Player = Players:GetPlayerFromCharacter(character) :: Player
		local Mouse = Player:GetMouse() :: Mouse
		local CursorHandler = require(Player.PlayerScripts.Client.CursorHandler) :: {ForceShiftlock : (bool : boolean) -> ()}
		
		local AdrenalineRushTrack = animationTracks.Moveset.AdrenalineRush :: AnimationTrack
		AdrenalineRushTrack.Looped = true
		
		statemachine:Switch("Ability", Data["Adrenaline Rush"].State)
		if not character or not root or not statemachine then return end

		local RushConnection : RBXScriptConnection
		local TurningConnection : RBXScriptConnection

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
		
		CursorHandler.ForceShiftlock(true)
		
		TurningToMouse = true
		AdrenalineRushTrack:Play()
		
		AdrenalineRushTrack:GetMarkerReachedSignal("Step"):Connect(function()
			if humanoid.FloorMaterial == Enum.Material.Air then return end
			BaseNetwork.Utilities.packets.Sound.send({
				Sound = CreamSounds.Moveset.AdrenalineRush.Step;
				Origin = root;
				Play = true;
			}, Player)
		end)
		
		RushConnection = RunService.RenderStepped:Connect(function()
			if not character or not root or not statemachine or not LinearVelocity then return end
			humanoid:Move(root.CFrame.LookVector * Data.ADRENALINE_SPEED, false)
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
			if not character or not root or not statemachine then return end
			
			CursorHandler.ForceShiftlock(false)
			TurningToMouse = false
			AdrenalineRushTrack:Stop()
			TurningConnection:Disconnect()
			RushConnection:Disconnect()
			LinearVelocity:Destroy()
			return
		end)
	end;
	
	-- The CommandHeal ability function TODO: Check holding the button
	["Command"] = function(characterClassObject : ClientCreamObject, CreamWorld : jecs.World, CreamEntity : jecs.Entity)
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local humanoid		  = characterClassObject.Humanoid :: Humanoid
		if not character or not root or not humanoid or not Camera or not LocalPlayer then return end


		local SendData : any = {} 
		UserInputService.InputBegan:Once(function(input, gameProcessed)
			if gameProcessed then return end

			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local mousePos = UserInputService:GetMouseLocation()

				local Ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)

				local Params = RaycastParams.new()
				Params.FilterType = Enum.RaycastFilterType.Exclude
				Params.FilterDescendantsInstances = {LocalPlayer.Character}

				local MousePosition = workspace:Raycast(
					Ray.Origin,
					Ray.Direction * 1000,
					Params
				)
				if not MousePosition then return end

				SendData.TargetInstance = MousePosition.Instance
				SendData.NewCheesePosition = MousePosition.Position
				SendData.Heal = false
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				local mousePos = UserInputService:GetMouseLocation()

				local Ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)

				local Params = RaycastParams.new()
				Params.FilterType = Enum.RaycastFilterType.Exclude
				Params.FilterDescendantsInstances = {LocalPlayer.Character}

				local MousePosition = workspace:Raycast(
					Ray.Origin,
					Ray.Direction * 1000,
					Params
				)
				if not MousePosition then return end

				SendData.TargetInstance = MousePosition.Instance
				SendData.NewCheesePosition = nil
				SendData.Heal = true
			end
			Network.packets.Command.send(SendData, LocalPlayer)
		end)

	end;
};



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
	if GlideTrack and not GlideTrack.IsPlaying then
		GlideTrack:Play()
	end
	
	local glideSpeed = Data.GlideSpeed
	local glideDescent = Data.GlideDescent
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
	
	GlideTrack.Priority = Enum.AnimationPriority.Action4
	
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
					GlideTrack:Stop(0.2)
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

function CreamInit:Init(characterClassObject : ClientCreamObject, animationTracks : Data.CreamAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Player = Players:GetPlayerFromCharacter(characterClassObject.Character) :: Player
	
	characterClassObject.Animate:SetSpeed(Data.ANIMATION_SPEED)
	
	TurningToMouse = false
	
	-- Passives init
	-- TODO: REPLACE animationTracks.Movement.Idle BY THE GLIDING ONE
	Passives:Glide(characterClassObject.HumanoidRootPart, animationTracks.Moveset.Glide, self.Connections)
	
	Network.packets.cheese_init.send(nil, Player)
	
	return self.Connections :: {RBXScriptConnection};
end;

type ClientCreamObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CreamAnimationTracks>


return CreamInit