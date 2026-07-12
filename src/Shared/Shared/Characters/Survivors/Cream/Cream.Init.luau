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
local Client			= Players.LocalPlayer.PlayerScripts:WaitForChild("Client")
local ServerScriptService = game:GetService('ServerScriptService')

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Cream = script.Parent

local AnimationsTracks   = Cream.Animations
local Dependencies = Cream.Dependencies

local Types        = require(Shared.Types)
const CreamData         = require(Dependencies["Cream.Data"])
const Network      = require(Dependencies["Cream.Network"])
const CONFIG	   = require(Dependencies["Cream.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

const BaseNetwork  = require(Shared.BaseNetwork)

--Network = Network.packets
local UserInputService  = game:GetService('UserInputService')
local AbilityPacketsHandler = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)

local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local SettingsHandler	= require(Client.SettingsHandler.SettingsHandler)
local CursorHandler = require(Client.CursorHandler) :: {ForceShiftlock : (bool : boolean) -> ()}

local CreamSounds = Cream.Sounds
local SurvivorsFolder = workspace.Players.Survivors

-- Inputs
local PlayerKeybinds = SettingsHandler:Get("Keybinds")
local KeyboardBinds = PlayerKeybinds["Keyboard"]["Abilities"]
local GamepadBinds = PlayerKeybinds["Gamepad"]["Abilities"]

local Passives = {
	IsGliding = false :: boolean;
	AdrenalineHeal = 0 :: number;
	NbChargeAdrenaline = CONFIG.ADRENALINE_NB_CHARGE :: number;
	NbChargeCommandHeal = CONFIG.COMMAND_HEAL_NB_CHARGE :: number;
	NbLifeCheese = CONFIG.CHEESE_NB_LIFE :: number;
	CheeseHeal = 0 :: number;
	MovementContributions = {};
	CreamObject = nil :: ClientCreamObject?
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
	local ClosestDistance = CONFIG.HEALING_PRAYER_RANGE + 1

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
	Get the survivor the mouse of the player is looking at
	@param Character : Model
	@return RaycastResult?
]]
local function GetMousePosition(includeFolder: Folder?) : RaycastResult?
	local Camera = workspace.CurrentCamera
	local mousePos = UserInputService:GetMouseLocation()
	if not Camera or not mousePos then return nil end
	
	local Ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)

	local Params
	if includeFolder then
		Params = RaycastParams.new()
		Params.FilterType = Enum.RaycastFilterType.Include
		Params.FilterDescendantsInstances = {includeFolder}
	end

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
	["Adrenaline Rush"] = function(characterClassObject : ClientCreamObject)
		if Passives.NbChargeAdrenaline <= 0 then return end
		Passives.NbChargeAdrenaline -= 1
		
		local animationTracks = characterClassObject.AnimationTracks
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local humanoid		  = characterClassObject.Humanoid :: Humanoid
		
		local Player = Players:GetPlayerFromCharacter(character) :: Player
		local Mouse = Player:GetMouse() :: Mouse
		
		local AdrenalineRushTrack = animationTracks.Moveset.AdrenalineRush :: AnimationTrack
		AdrenalineRushTrack.Looped = true
		
		-- TODO: cd handler here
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
			local AdrenalineVelocity = Vector3.new(root.CFrame.LookVector.X * CONFIG.ADRENALINE_SPEED, 0, root.CFrame.LookVector.Z * CONFIG.ADRENALINE_SPEED)

			if Passives.IsGliding then
				Passives.MovementContributions["AdrenalineRush"] = AdrenalineVelocity
			else
				Passives.MovementContributions["AdrenalineRush"] = nil
			end
			humanoid:Move(root.CFrame.LookVector * CONFIG.ADRENALINE_SPEED, false)
		end)

		statemachine.OnSwitched:Once(function()
			if not character or not root or not statemachine then return end
			
			CursorHandler.ForceShiftlock(false)
			TurningToMouse = false
			AdrenalineRushTrack:Stop()
			Passives.MovementContributions["AdrenalineRush"] = nil
			RushConnection:Disconnect()
			LinearVelocity:Destroy()
			statemachine:Switch("Ability", CreamData["Adrenaline Rush Recovery"].State)
			return
		end)
	end;
	
	-- The CommandHeal ability function
	["Command"] = function(characterClassObject : ClientCreamObject)
		local Character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local humanoid		  = characterClassObject.Humanoid :: Humanoid

		local Player = Players:GetPlayerFromCharacter(Character) :: Player

		if not Character or not root or not humanoid or not Player then return end
		-- local SendData : any = {}
		-- TODO: Probably change the input handling for better versatility
		local TempConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local MousePosition = GetMousePosition()
				if not MousePosition then return end
				-- SendData.TargetInstance = MousePosition.Instance
				-- SendData.NewCheesePosition = MousePosition.Position
				-- SendData.Heal = false

				-- Network.packets.Command.send({
				-- 	TargetInstance = MousePosition.Instance,
				-- 	NewCheesePosition = nil,
				-- 	Heal = false
				-- })
				AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Command, characterClassObject)({
					TargetInstance = MousePosition.Instance,
					NewCheesePosition = MousePosition.Position,
					Heal = false
				})
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				local MousePosition = GetMousePosition(SurvivorsFolder)
				if not MousePosition then return end
				-- SendData.TargetInstance = MousePosition.Instance
				-- SendData.NewCheesePosition = nil
				-- SendData.Heal = true

				-- Network.packets.Command.send({
				-- 	TargetInstance = MousePosition.Instance,
				-- 	NewCheesePosition = nil,
				-- 	Heal = true
				-- })
				if Passives.NbChargeCommandHeal > 0 then
					AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Command, characterClassObject)({
						TargetInstance = MousePosition.Instance,
						NewCheesePosition = MousePosition.Position,
						Heal = true
					})
				end
			end
			--Network.packets.Command.send(SendData, Player) Commented out by memes (you probably don't want to send this every input)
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
	["HealingPrayer"] = function(characterClassObject : ClientCreamObject)
		local AnimationTracks = characterClassObject.AnimationTracks
		local Character       = characterClassObject.Character
		local Root            = characterClassObject.HumanoidRootPart
		local Humanoid		  = characterClassObject.Humanoid :: Humanoid
		local Player = Players:GetPlayerFromCharacter(Character) :: Player
		local StateMachine	  = characterClassObject.StateMachine
		local HealingPrayerTrack = AnimationTracks.Moveset.HealingPrayer :: AnimationTrack
		HealingPrayerTrack.Looped = true

		if not Character or not Root or not Humanoid or not Player then return end

		-- TODO: CD check here

		local TempConnection : RBXScriptConnection
		TempConnection = UserInputService.InputBegan:Connect(function(Input, GameProcessed)
			if GameProcessed then return end

			if Input.KeyCode == KeyboardBinds[4] or Input.KeyCode == GamepadBinds[4] then
				if IsHealingPrayerActive then
					IsHealingPrayerActive = false
					StateMachine:Switch("Idle")
					return
				end
			end
		end)

		local MousePosition = GetMousePosition(SurvivorsFolder)

		if not MousePosition or
			not MousePosition.Instance or
			not AbilityUtils.CheckIfInstanceHasHumanoid(MousePosition.Instance) or
			MousePosition.Instance:FindFirstAncestorOfClass("Model") == Character then
			-- TODO: put a little CD here for missing (like 1 to 3 seconds)
			return
		end

		-- local TargetPlayer = GetClosestHealNeedingPlayer(Root)
		local TargetCharacter = MousePosition.Instance.Parent :: Model
		local SendData : any = {}

		Network.packets.StartHealingPrayer.listenOnce(function(Data)
			IsHealingPrayerActive = true
			HealingPrayerTrack:Play()
			StateMachine:Switch("Ability", CreamData["HealingPrayer"].State)
			Humanoid.JumpPower = 0

			StateMachine.OnSwitched:Once(function()
				if not Character or not Root or not StateMachine then return end
				HealingPrayerTrack:Stop()
				IsHealingPrayerActive = false
				TempConnection:Disconnect()
				SendData.TargetCharacter = TargetCharacter
				SendData.IsHealingPrayerActive = false
				Humanoid.JumpPower = CONFIG.JUMP_POWER
				Network.packets.HealingPrayer.send(SendData, Player)
				return
			end)

			Network.packets.EndHealingPrayer.listenOnce(function(Data)
				StateMachine:Switch("Idle")
			end)

			SendData.TargetCharacter = TargetCharacter
			SendData.IsHealingPrayerActive = true
			Network.packets.HealingPrayer.send(SendData, Player)
		end)
		
		SendData.TargetCharacter = TargetCharacter
		Network.packets.ConfirmTargetHealingPrayer.send(SendData, Player)
	end;
};


function CreamInit:UseAbility(characterClassObject : ClientCreamObject, abilityName : CreamData.CreamAbilities)
	local Statemachine = characterClassObject.StateMachine 
	if Statemachine:IsState("Ability") or Statemachine:IsState("Stunned") then
		return;
	end;
	if CreamInit[abilityName] then 
		CreamInit[abilityName](characterClassObject)
	end;
end;

function Passives:ServerCallListens()
	Network.packets.ServerHeal.listen(function(Data)
		if Passives.NbChargeAdrenaline <= 0 then
			Passives.AdrenalineHeal += Data.HealAmount
			if Passives.AdrenalineHeal >= 100 then
				Passives.NbChargeAdrenaline += 1
				Passives.AdrenalineHeal = 0
			end
		end

		if not Passives.CreamObject then warn("[Cream] CreamObject wasn't set in passives") return end
		Network.packets.sendCheeseState.listenOnce(function(data)
			Passives.IsCheeseAlive = data.IsCheeseAlive
		end)
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_checkCheeseState, Passives.CreamObject)(nil)

		task.wait(0.5)

		if not Passives.IsCheeseAlive and Passives.NbLifeCheese > 0 then
			Passives.CheeseHeal += Data.HealAmount
			if Passives.CheeseHeal >= 100 then
				Passives.CheeseHeal = 0
				Passives.NbLifeCheese -= 1
				Passives.IsCheeseAlive = true
				AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_cheeseChangeState, Passives.CreamObject)({
					NewState = "Idle"
				})
			end
		end
	end)

	Network.packets.RemoveCommandHealCharge.listen(function(Data)
		Passives.NbChargeCommandHeal -= 1

		-- TEMPORARY CD HANDLER FOR COMMAND HEAL CHARGES
		task.delay(CONFIG.COMMAND_HEAL_CD, function()
			Passives.NbChargeCommandHeal += 1
		end)
	end)
end


function Passives:UpdateGliding(character : Model, root : BasePart, Velocity : BodyVelocity, GlideTrack : AnimationTrack, dt : number)
	if GlideTrack and not GlideTrack.IsPlaying then
		GlideTrack:Play()
	end

	local alpha = math.clamp(dt * 5, 0, 1)
	local glideSpeed = CONFIG.GLIDE_SPEED
	local glideDescent = CONFIG.GLIDE_DESCENT
	local lookVector = root.CFrame.LookVector

	root.CFrame = CFrame.new(root.Position, root.Position + lookVector)

	local AddedVelocity = Vector3.zero
	for _, vel in pairs(self.MovementContributions) do
		AddedVelocity += vel
	end

	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = {character}
	local ray = workspace:Raycast(root.Position, root.CFrame.LookVector * 4, Params)
	if ray then
		Velocity.Velocity = Vector3.new(0, -glideDescent, 0)
	else
		local MinVelocity = Vector3.new(lookVector.X * glideSpeed, -glideDescent, lookVector.Z * glideSpeed)
		local TargetVelocity = Vector3.new((lookVector.X * glideSpeed) + AddedVelocity.X, -glideDescent, (lookVector.Z * glideSpeed) + AddedVelocity.Z)

		if AbilityUtils.GetCurrentVelocity(root).Magnitude < MinVelocity.Magnitude then
			Velocity.Velocity = MinVelocity
		else
			Velocity.Velocity = Velocity.Velocity:Lerp(TargetVelocity, alpha)
		end
	end
end


function Passives:Glide(root : BasePart, GlideTrack : AnimationTrack, Connections : {RBXScriptConnection}) : {RBXScriptConnection}?
	local character = root.Parent :: Model
	if not character then return nil end
	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid
	if not humanoid then return nil end
	local IsAirborne = false :: boolean

	local Velocity : BodyVelocity = Utilities.Make("BodyVelocity", {MaxForce = Vector3.new(50000, 50000, 50000) * 1000, Parent = nil}) :: BodyVelocity
	Velocity:SetAttribute("MovementSource", "Glide")

	GlideTrack.Priority = Enum.AnimationPriority.Action4

	table.insert(Connections, humanoid.StateChanged:Connect(function(_, newState : Enum.HumanoidStateType)
		IsAirborne = newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Freefall and true or false
	end) :: RBXScriptConnection)

	table.insert(Connections, UserInputService.InputBegan:Connect(function(InputObject)
		if self.IsGliding and InputObject.KeyCode == Enum.KeyCode.Space then
			self.IsGliding = false
			return
		end
		if not self.IsGliding and InputObject.KeyCode == Enum.KeyCode.Space and IsAirborne then
			self.IsGliding = true
			Velocity.Parent = root
			Velocity.Velocity = Vector3.zero

			local GlideConnection : RBXScriptConnection? = nil
			GlideConnection = RunService.Heartbeat:Connect(function(dt)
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
				self:UpdateGliding(character, root, Velocity, GlideTrack, dt)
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
	
	characterClassObject.Animate:SetSpeed(CONFIG.ANIMATION_SPEED)
	
	TurningToMouse = false
	
	-- Passives init
	Passives:Glide(Root, animationTracks.Moveset.Glide, self.Connections)
	Passives.CreamObject = characterClassObject
	Passives:ServerCallListens()
	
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

type ClientCreamObject = Types.ClientCharacterObject<CreamData.CreamAnimationTracks>


return CreamInit