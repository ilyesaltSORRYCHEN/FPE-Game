--!strict

--[[
    Initializes Cream, the dependencies shouldn't
    be used outside of this.

	author: @sanshack
]]

--[[
	IMPORTANT STUFF TO REMEMBER FOR CREAM (OR SHE PROBABLY WON'T WORK FULLY):
	- The "IsGround" attribute is used to determine if the mouse click is on the ground
	for cheese to move, and should be given to any baseparts that could be walkable.
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')
local Shared            = ReplicatedStorage.Shared
local Client			= game:GetService("StarterPlayer").StarterPlayerScripts.Client

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Cream = script.Parent

local AnimationsTracks   = Cream.Animations
local Dependencies = Cream.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
const CreamData         = require(Dependencies["Cream.Data"])
const Network      = require(Dependencies["Cream.Network"])
const CONFIG	   = require(Dependencies["Cream.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

const BaseNetwork  = require(Shared.BaseNetwork)

--Network = Network.packets
local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local SettingsHandler	= require(Client.SettingsHandler.SettingsHandler)

local CreamSounds = Cream.Sounds

-- Inputs
local PlayerKeybinds = SettingsHandler:Get("Keybinds")
local KeyboardBinds = PlayerKeybinds["Keyboard"]["Abilities"]
local GamepadBinds = PlayerKeybinds["Gamepad"]["Abilities"]

local Passives = {
	IsGliding = false :: boolean;
	AdrenalineHeal = 0 :: number;
	NbChargeAdrenaline = CreamData.ADRENALINE_NB_CHARGE :: number;
	CheeseHeal = 0 :: number;
}

local TurningToMouse = false

local IsHealingPrayerActive = false :: boolean


--[[
	Get the closest player to the root part
	@param Root : BasePart
	@return Player?
]]
function GetClosestHealNeedingPlayer(Root : BasePart) : Player?
	local ClosestPlayer = nil
	local ClosestDistance = CreamData.HealingPrayerRange + 1

	for _, Player in Players:GetPlayers() do
		local TargetCharacter = Player.Character :: Model
		local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid

		local NewDistance = AbilityUtils.GetDistanceBetweenPlayerFromRootPart(Root, Player)
		if TargetHumanoid.Health < TargetHumanoid.MaxHealth and NewDistance < ClosestDistance then
			ClosestPlayer = Player
			ClosestDistance = NewDistance
		end
	end
	return ClosestPlayer
end


--[[
	Get the instance the mouse of the player is looking at
	@param Character : Model
	@return RaycastResult?
]]
local function GetMousePosition(Character : Model) : RaycastResult?
	local Camera = workspace.CurrentCamera	
	local mousePos = UserInputService:GetMouseLocation()
	if not Camera or not mousePos then return nil end

	local Ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)

	local Params = RaycastParams.new()
	Params.FilterType = Enum.RaycastFilterType.Exclude
	Params.FilterDescendantsInstances = {Character}

	local MousePosition = workspace:Raycast(
		Ray.Origin,
		Ray.Direction * 1000,
		Params
	)
	if not MousePosition then return nil end
	
	return MousePosition
end


local CreamInit = {
	GetAbilities = CreamData.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
	CheeseTarget = nil :: Player?;
	CommandSelect = nil :: Player?;

	-- TODO: We should probably add a little number for the number of charges left around the CD UI like forsaken with Elliot rush hour
	["Adrenaline Rush"] = function(characterClassObject : ClientCreamObject, CreamWorld : jecs.World, CreamEntity : jecs.Entity)
		if Passives.NbChargeAdrenaline <= 0 then return end
		Passives.NbChargeAdrenaline -= 1
		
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
		
		statemachine:Switch("Ability", CreamData["Adrenaline Rush"].State)
		if not character or not root or not statemachine then return end

		local RushConnection : RBXScriptConnection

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
			humanoid:Move(root.CFrame.LookVector * CreamData.ADRENALINE_SPEED, false)
		end)

		statemachine.OnSwitched:Once(function()
			if not character or not root or not statemachine then return end
			
			CursorHandler.ForceShiftlock(false)
			TurningToMouse = false
			AdrenalineRushTrack:Stop()
			RushConnection:Disconnect()
			LinearVelocity:Destroy()
			return
		end)
	end;
	
	-- The CommandHeal ability function
	["Command"] = function(characterClassObject : ClientCreamObject, CreamWorld : jecs.World, CreamEntity : jecs.Entity)
		local Character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local humanoid		  = characterClassObject.Humanoid :: Humanoid

		local Player = Players:GetPlayerFromCharacter(Character) :: Player

		if not Character or not root or not humanoid or not Player then return end

		local SendData : any = {}
		-- TODO: Probably change the input handling for better versatility
		local TempConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end

			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local MousePosition = GetMousePosition(Character)
				if not MousePosition then return end

				SendData.TargetInstance = MousePosition.Instance
				SendData.NewCheesePosition = MousePosition.Position
				SendData.Heal = false
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				local MousePosition = GetMousePosition(Character)
				if not MousePosition then return end

				SendData.TargetInstance = MousePosition.Instance
				SendData.NewCheesePosition = nil
				SendData.Heal = true
			end
			Network.packets.Command.send(SendData, Player)
		end)

		local TempConnection2 : RBXScriptConnection
		TempConnection2 = UserInputService.InputEnded:Connect(function(input, gameProcessed)
			if gameProcessed then return end

			if input.KeyCode == KeyboardBinds[3] or input.KeyCode == GamepadBinds[3] then
				TempConnection:Disconnect()
				TempConnection2:Disconnect()
			end
		end)
	end;

	-- The HealingPrayer ability function
	["HealingPrayer"] = function(characterClassObject : ClientCreamObject, CreamWorld : jecs.World, CreamEntity : jecs.Entity)
		local AnimationTracks = characterClassObject.AnimationTracks
		local Character       = characterClassObject.Character
		local Root            = characterClassObject.HumanoidRootPart
		local Humanoid		  = characterClassObject.Humanoid :: Humanoid
		local Player = Players:GetPlayerFromCharacter(Character) :: Player
		local StateMachine	  = characterClassObject.StateMachine
		local HealingPrayerTrack = AnimationTracks.Moveset.HealingPrayer :: AnimationTrack
		HealingPrayerTrack.Looped = true

		if not Character or not Root or not Humanoid or not Player then return end

		local TempConnection : RBXScriptConnection
		TempConnection = UserInputService.InputBegan:Connect(function(Input, GameProcessed)
			if GameProcessed then return end

			if Input.KeyCode == KeyboardBinds[4] or Input.KeyCode == GamepadBinds[4] then
				if IsHealingPrayerActive then
					IsHealingPrayerActive = false
					TempConnection:Disconnect()
					return
				end
			end
		end)

		-- TODO: CD check here

		-- local TargetPlayer = GetClosestHealNeedingPlayer(Root)
		local MousePosition = GetMousePosition(Character)
		if not MousePosition or not MousePosition.Instance or not AbilityUtils.CheckIfInstanceIsPlayer(MousePosition.Instance) then
			-- TODO: put a little CD here for missing (like 1 to 3 seconds)
			return
		end

		local TargetCharacter = MousePosition.Instance.Parent :: Model
		local TargetPlayer = Players:GetPlayerFromCharacter(TargetCharacter) :: Player
		if TargetPlayer then
			local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
			local SendData : any = {}
			IsHealingPrayerActive = true

			HealingPrayerTrack:Play()
			StateMachine:Switch("Ability", CreamData["HealingPrayer"].State)
			Humanoid.JumpPower = 0
			
			StateMachine.OnSwitched:Once(function()
				if not Character or not Root or not StateMachine then return end
				HealingPrayerTrack:Stop()
				SendData.TargetCharacter = TargetCharacter
				SendData.LightBeamSwitch = false
				Humanoid.JumpPower = CreamData.JUMP_POWER
				Network.packets.HealingPrayer.send(SendData, Player)
				return
			end)
			
			for _ = 1, 10 do
				if TargetHumanoid.Health >= TargetHumanoid.MaxHealth or
					AbilityUtils.GetDistanceBetweenPlayerFromRootPart(Root, TargetPlayer) > CreamData.HealingPrayerRange or
					not IsHealingPrayerActive then
					IsHealingPrayerActive = false
					StateMachine:Switch("Idle")
					HealingPrayerTrack:Stop()
					-- TODO: CD start here
					break
				end
				SendData.TargetCharacter = TargetCharacter
				SendData.LightBeamSwitch = true
				Network.packets.HealingPrayer.send(SendData, Player)
				task.wait(1)
			end
		end
		-- TODO: CD start here
		IsHealingPrayerActive = false
	end;
};



function CreamInit:UseAbility(characterClassObject : ClientCreamObject, abilityName : CreamData.CreamAbilities)
	local Statemachine = characterClassObject.StateMachine 
	if Statemachine:IsState("Ability") or Statemachine:IsState("Stunned") then
		return;
	end;

	if CreamInit[abilityName] then 
		CreamInit[abilityName](characterClassObject, CreamData:GetWorld(), CreamData:GetEntity())
	end;
end;


function Passives:HealingCheck()
	Network.packets.ServerHeal.listen(function(Data)
		if Passives.NbChargeAdrenaline <= 0 then
			Passives.AdrenalineHeal += Data.HealAmount
			if Passives.AdrenalineHeal >= 100 then
				Passives.NbChargeAdrenaline += 1
				Passives.AdrenalineHeal = 0
			end
		end
		-- TODO: only if cheese is dead
		Passives.CheeseHeal += Data.HealAmount
		print(Passives.AdrenalineHeal)
	end)
end


function Passives:UpdateGliding(character : Model, root : BasePart, Velocity : BodyVelocity, GlideTrack : AnimationTrack)
	if GlideTrack and not GlideTrack.IsPlaying then
		GlideTrack:Play()
	end
	
	local glideSpeed = CreamData.GlideSpeed
	local glideDescent = CreamData.GlideDescent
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

function CreamInit:Init(characterClassObject : ClientCreamObject, animationTracks : CreamData.CreamAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Humanoid = characterClassObject.Humanoid
	local Root = characterClassObject.HumanoidRootPart
	
	local Player = Players:GetPlayerFromCharacter(characterClassObject.Character) :: Player
	local Mouse = Player:GetMouse() :: Mouse
	
	characterClassObject.Animate:SetSpeed(CreamData.ANIMATION_SPEED)
	
	TurningToMouse = false
	
	-- Passives init
	Passives:Glide(Root, animationTracks.Moveset.Glide, self.Connections)
	Passives:HealingCheck()
	
	Network.packets.cheese_init.send(nil, Player)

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

type ClientCreamObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, CreamData.CreamAnimationTracks>


return CreamInit