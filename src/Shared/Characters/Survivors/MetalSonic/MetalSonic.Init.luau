--!strict

--[[
    Initializes MetalSonic, the dependencies shouldn't
    be used outside of this.

	author: @cpuregister
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService('UserInputService')
local Client			= Players.LocalPlayer.PlayerScripts:WaitForChild("Client")
local Shared            = ReplicatedStorage.Shared

local UtilFolder = Shared.Utilities

local MetalSonic = script.Parent
local MetalSonicSounds = MetalSonic.Sounds

local Dependencies = MetalSonic.Dependencies

local Data         = require(Dependencies["MetalSonic.Data"])
local Network      = require(Dependencies["MetalSonic.Network"])
local MetalUtils   = require(Dependencies["MetalSonic.Utilities"])
const CONFIG	   = require(Dependencies["MetalSonic.Config"])

local Player	   = Players.LocalPlayer :: Player
local Mouse		   = Player and Player:GetMouse() :: Mouse
local Camera	   = workspace.CurrentCamera :: Camera

local Types        = require(Shared.Types)
local BaseNetwork  = require(Shared.BaseNetwork)
local Utilities	        = require(UtilFolder.Utilities)
local SettingsHandler	= require(Client.SettingsHandler.SettingsHandler)
local AbilityPacketsHandler = require(Shared.Characters.Network.AbilityPacketsHandler)

-- Inputs
local PlayerKeybinds = SettingsHandler:Get("Keybinds")
local KeyboardBinds  = PlayerKeybinds["Keyboard"]["Abilities"] :: {[number] : Enum.KeyCode}
local GamepadBinds   = PlayerKeybinds["Gamepad"]["Abilities"]   :: {[number] : Enum.KeyCode}


local MetalSonicInit = {
	Connections = {["Packets"] = {}};
	
	RepairIndex = 0;
}


MetalSonicInit["Charge"]   = function(metalSonic : MetalSonic)
	local character       = metalSonic.Character
	local humanoid        = metalSonic.Humanoid
	local root            = metalSonic.HumanoidRootPart
	local stateMachine	  = metalSonic.StateMachine
	local animationTracks = metalSonic.AnimationTracks

	local chargeHitbox= Data:GetHitboxOf("Charge")
	local chargeData  = Data.Charge
	local chargeState = chargeData.State
	-- local ChargeZoom = Utilities:NewMultiplier(Character, "FieldOfView", "ChargeZoom", 1)
	-- local speedMultiplier = metalSonic.ActorMultipliers.Speed
	-- speedMultiplier:AddMultiplier("ChargeZoom", 1)
	
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	
	local timer			= 0
	local currentYSpeed = 0
	local chargeTimer   = 0
	local overdriveActive= false
	local rayTimer		 = 0
	
	local savedWalkSpeed = humanoid.WalkSpeed
	local savedJumpPower = humanoid.JumpPower
	local chargeLoop 	 = animationTracks.Moveset.ChargeLoop
	chargeLoop.Looped 	 = true ---so the animation keeps looping until stopped

	local _chargemain : RBXScriptConnection
	local _chargeconn : RBXScriptConnection
	---LinearVelocity removed by bread: Whats the point of it being there if its disabled in the spawned function anyways

	local _chargewindup : RBXScriptConnection
	_chargewindup = RunService.RenderStepped:Connect(function(dT)
		timer += dT

		if timer >= CONFIG.CHARGE_OVERDRIVE_TIME then
			overdriveActive = true
			_chargewindup:Disconnect()
			Utilities:Flash(character, chargeData.Flash)
			stateMachine:Switch("Idle")
		end
	end)

	local _cancelchargewindup : RBXScriptConnection
	_cancelchargewindup = MetalUtils.trackChargeCancel(GamepadBinds, KeyboardBinds, _chargewindup)

	-- CursorHandler.ForceShiftlock(true)
	animationTracks.Moveset.ChargeStart:Play()
	-- speedMultiplier:TweenMultiplier("ChargeZoom", .75, CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	
	Utilities.Tween(Camera, TweenInfo.new(0.6), {
				FieldOfView = Camera.FieldOfView - 10
			}, "Play")
	
	Network.packets["Charge Start"].send() -- send the packet to replicate effects
	stateMachine:Switch("Stunned",  chargeData["Windup State"])
	
	stateMachine.OnSwitched:Once(function()	
	 	stateMachine:Switch("Ability", chargeState)
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Charge, metalSonic)()
		chargeHitbox:Start(
			{
			 CFrameOffset = chargeData["Hitbox Offset"],
			 Size = Vector3.new(5, 5, 5)
			}, 
			chargeState.AbilityDuration,
			1 
		)

		Utilities.Tween(Camera, TweenInfo.new(0.6), {
				FieldOfView = Camera.FieldOfView + 15
			}, "Play")
		-- Disconnect the windup and cancel connections to remove the windup effect
		-- and prevent a player from canceling after the velocity starts
		_cancelchargewindup:Disconnect()
		_chargewindup:Disconnect()

		chargeLoop:Play()
		-- Set massless to true on all the character's
		-- parts to prevent velocity issues

		_chargemain = RunService.RenderStepped:Connect(function(dt)
			humanoid:Move(root.CFrame.LookVector * 150, false)
			root.CFrame = root.CFrame:Lerp(CFrame.new(root.Position, Vector3.new(Mouse.Hit.Position.X, root.Position.Y, Mouse.Hit.Position.Z)), 0.25 / 2)
			
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) and overdriveActive then
				currentYSpeed = math.min(currentYSpeed + CONFIG.ODC_ACCELERATE * dt, CONFIG.ODC_SPEED_Y)

				local vel = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(vel.X, currentYSpeed, vel.Z)
			else
				currentYSpeed = 0
			end

			rayTimer += dt
			if rayTimer < 0.05 then
				return
			end
			rayTimer = 0

			local origin = root.Position
			local direction = root.CFrame.LookVector * 1

			local result = workspace:Raycast(origin, direction, params)

			--- check for a raycast result to see if a victim was hit or a wall was crashed into.
			if result then
				local model = result.Instance:FindFirstAncestorOfClass("Model")

				if model and model:FindFirstChild("Humanoid") then
					MetalUtils.chargeHitHandle(model)
				else
					_chargemain:Disconnect()
					_chargeconn:Disconnect()
					chargeHitbox:Stop()
					MetalUtils.wallHitHandler(metalSonic, chargeState, result, animationTracks, root)
					Utilities:Flash(character, chargeData.Wall)
					stateMachine:Switch("Stunned", chargeData["Endlag State"])
					stateMachine.OnSwitched:Once(function()
						humanoid.WalkSpeed = savedWalkSpeed
					end)
					return
				end
			end
		end)



		---connection for ending charge
		_chargeconn = RunService.Heartbeat:Connect(function(dt)
			chargeTimer += dt
			if chargeTimer >= CONFIG.CHARGE_DURATION or not stateMachine:IsState("Ability") then
				---TODO: Add a zoom.
				chargeLoop:Stop()
				_chargeconn:Disconnect()
				_chargemain:Disconnect()
				overdriveActive = false
				humanoid.WalkSpeed = savedWalkSpeed -- set the walkspeed/jumppower back to what it was before	
				humanoid.JumpPower = savedJumpPower
				-- ChargeZoom:Destroy()
				---speedMultiplier:RemoveMultiplier("ChargeZoom")
				Utilities.SetModelProperties(character, "Massless", false, "BasePart")
				return
			end
			local cancelChargePacket = {Cancel = true}
			AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Charge, metalSonic)(cancelChargePacket)
		end)
		
	end)

	---ends the charge
	task.delay(chargeState.AbilityDuration + 1.5, function()			
		-- speedMultiplier:TweenMultiplier("ChargeZoom", 1, CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, true, true)
		-- TweenService:Create(ChargeZoom, TweenInfo.new(CONFIG.CHARGE_DELAY, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		-- 	Value = 1;
		-- }):Play()

		chargeLoop:Stop()
		---CursorHandler.ForceShiftlock(false)
		_chargeconn:Disconnect()
		_chargemain:Disconnect()
	end)	
end

MetalSonicInit["Self-Repair"] = function(metalSonic : MetalSonic)
	local character       = metalSonic.Character
	local root            = metalSonic.HumanoidRootPart
	local humanoid		  = metalSonic.Humanoid
	local stateMachine	  = metalSonic.StateMachine
	local animTracks = metalSonic.AnimationTracks
	local repairData = Data.Repair
	
	local repairStart = animTracks.Moveset.RepairStart
	repairStart.Priority = Enum.AnimationPriority.Action3
	
	local repairLoop = animTracks.Moveset.RepairLoop
	repairLoop.Priority = Enum.AnimationPriority.Action2
	repairLoop.Looped = true
	
	local repairEnd = animTracks.Moveset.RepairEnd
	repairEnd.Priority = Enum.AnimationPriority.Action2
	
	local repair = animTracks.Moveset.Repair
	repair.Priority = Enum.AnimationPriority.Action4
	if humanoid.Health == 100 then 
		return;
	end;

	local player = Players:GetPlayerFromCharacter(character) :: Player
		
	stateMachine:Switch("Ability", repairData.State)
	repairStart:Play()
	repairLoop:Play()
	
	BaseNetwork.Utilities.packets.Sound.send({
		Origin = root;
		Sound = MetalSonicSounds.Moveset.Repair.RepairStart;
		Play = true;
	}, player)
	
	task.wait(CONFIG.REPAIR_INTERVAL)

	repeat
		task.wait(CONFIG.REPAIR_INTERVAL)
	
		repair:Play()
		MetalSonicInit.RepairIndex += 1
		Utilities:Flash(character, repairData.Flash)
		Network.packets.Repair.send(CONFIG.HEAL_AMOUNT, player)
	until MetalSonicInit.RepairIndex >= CONFIG.REPAIR_MAX 
	
	
	BaseNetwork.Utilities.packets.Sound.send({
		Origin = root;
		Sound = MetalSonicSounds.Moveset.Repair.End;
		Play = true;
	})
	
	MetalSonicInit.RepairIndex = 0
	
	repairLoop:Stop()
	repairEnd:Play()
	
	stateMachine:Switch("Idle")
end

MetalSonicInit["Orb"] = function(metalSonic : MetalSonic)
	local rootPart            = metalSonic.HumanoidRootPart
	local stateMachine	  = metalSonic.StateMachine
	local animationTracks = metalSonic.AnimationTracks
		
	local OrbStartup = animationTracks.Moveset.OrbStartup
	OrbStartup.Looped = false
	OrbStartup:Play()
	
	stateMachine:Switch("Ability", Data.Orb.State)
	
	Network.packets.Orb.send({
		Delay = OrbStartup.Length;
		TargetPosition = Mouse.Hit.Position;
	}, Player)
	
	task.delay(OrbStartup.Length, function()		
		rootPart.AssemblyLinearVelocity = -rootPart.CFrame.LookVector * 100
	end)
end

function MetalSonicInit:UseAbility(metalSonic : MetalSonic, abilityName : Data.MetalSonicAbilities)
	local stateMachine = metalSonic.StateMachine 
	if stateMachine:IsState("Ability") or stateMachine:IsState("Stunned") then
		return
	end

	if MetalSonicInit[abilityName] then 
		MetalSonicInit[abilityName](metalSonic)
	end
end


--- Non-abilities:

MetalSonicInit.GetAbilities = Data.GetAbilities;

function MetalSonicInit:Init(metalSonic : MetalSonic, animationTracks : Data.MetalSonicAnimationTracks) : ({RBXScriptConnection})?
	local chargeHitbox = Data:GetHitboxOf("Charge")
	local chargeHitboxParams = OverlapParams.new()
	chargeHitboxParams.FilterType = Enum.RaycastFilterType.Include
	chargeHitboxParams.FilterDescendantsInstances = {workspace.Players.Executioners}
	chargeHitbox.HitboxParams.OriginPart 	= metalSonic.HumanoidRootPart
	chargeHitbox.HitboxParams.OverlapParams = chargeHitboxParams
	chargeHitbox.DisableVelocityPrediction 	= true
	chargeHitbox.OnHit:Connect(function(hit : any) 
		Network.packets["Charge Hit"].send(hit.Name)
	end)
	
	MetalSonicInit.Connections["Packets"]["Charge Hit"] = Network.packets["Charge Hit"].listen(function()
		
	end)
	MetalSonicInit.RepairIndex = 0

	
	return self.Connections :: {RBXScriptConnection}
end


type MetalSonic = Types.ClientCharacterObject<Data.MetalSonicAnimationTracks>

return MetalSonicInit