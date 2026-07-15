--!strict

--[[
    Initializes Knuckles, the dependencies shouldn't
    be used outside of this.
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local UserInputService  = game:GetService('UserInputService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')
local Client			= Players.LocalPlayer.PlayerScripts:WaitForChild("Client")
local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Knuckles = script.Parent

local AnimationsTracks   = Knuckles.Animations
local Dependencies = Knuckles.Dependencies

local Types         = require(Shared.Types)
local Data          = require(Dependencies["Knuckles.Data"])
local KnuxUtilities = require(Dependencies["Knuckles.Utilities"])
local Network       = require(Dependencies["Knuckles.Network"])
const CONFIG	    = require(Dependencies["Knuckles.Config"])

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)
local SettingsHandler	= require(Client.SettingsHandler.SettingsHandler)

-- Inputs
local PlayerKeybinds = SettingsHandler:Get("Keybinds")
local KeyboardBinds  = PlayerKeybinds["Keyboard"]["Abilities"] :: {[number] : Enum.KeyCode}
local GamepadBinds   = PlayerKeybinds["Gamepad"]["Abilities"]   :: {[number] : Enum.KeyCode}

local KnucklesInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
	
	PunchCharges = 0;
};

KnucklesInit["Punch"] = function(knuxObj : ClientKnucklesObject)
	local character       = knuxObj.Character
	local humanoid     	  = knuxObj.Humanoid
	local root            = knuxObj.HumanoidRootPart
	local stateMachine	  = knuxObj.StateMachine
	local animTracks      = knuxObj.AnimationTracks
	
	local Punching	      = animTracks.Moveset.Punching
	Punching.Priority = Enum.AnimationPriority.Action4
	Punching.Looped = false
	
	local IdlePunching    = animTracks.Moveset.IdlePunch
	local WalkPunching    = animTracks.Moveset.WalkPunch
	
	local timer = 0
	local _ChargeConn : RBXScriptConnection
	local _UISConn : RBXScriptConnection
	local _Animate : RBXScriptConnection
	
	KnucklesInit.PunchCharges = 0
	
	stateMachine:Switch("Ability",Data.Punch.State)
	
	_Animate = KnuxUtilities.controlAnimate(knuxObj)
	
	_ChargeConn = RunService.Heartbeat:Connect(function(dt)
		timer += dt
		
		if timer >= CONFIG.PUNCHPHASES.PHASE2 then
			KnucklesInit.PunchCharges = 2
		elseif timer >= CONFIG.PUNCHPHASES.PHASE1 then
			KnucklesInit.PunchCharges = 1
		else
			KnucklesInit.PunchCharges = 0
		end
	end)
	
	_UISConn = UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then
			return
		end
		
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == GamepadBinds[1] then
			_ChargeConn:Disconnect()
			_UISConn:Disconnect()
			_Animate:Disconnect()
			
			root.AssemblyLinearVelocity = root.CFrame.LookVector * 100 + Vector3.new(0, 75, 0)
			
			WalkPunching:Stop()
			IdlePunching:Stop()
			Punching:Play()
			
			stateMachine:Switch("Idle")
		end
	end)
end

function KnucklesInit:UseAbility(characterClassObject : ClientKnucklesObject, abilityName : Data.KnucklesAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if KnucklesInit[abilityName] then 
		KnucklesInit[abilityName](characterClassObject)
	end;
end;


function KnucklesInit:Init(characterClassObject : ClientKnucklesObject, animationTracks : Data.KnucklesAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Character = characterClassObject.Character
	local Root = characterClassObject.HumanoidRootPart	

	return self.Connections :: {RBXScriptConnection};
end;

type ClientKnucklesObject = Types.ClientCharacterObject<Data.KnucklesAnimationTracks>


return KnucklesInit