--!strict

--[[
    Initializes CrimsonX, the dependencies shouldn't
    be used outside of this.

	author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService		= game:GetService('RunService')
local Shared            = ReplicatedStorage.Shared


local Dependencies = script.Parent.Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["CrimsonX.Data"])
local Network      = require(Dependencies["CrimsonX.Network"])
const CONFIG	   = require(Dependencies["CrimsonX.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

Network = Network.packets
---local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)


local CrimsonXSounds	= script.Parent:FindFirstChild("Sounds") :: Folder ---TODO: No instances in vsc;
---wont be constant because skins can change the sounds.
---local ChargeWarn		= CrimsonXSounds:FindFirstChild("Danger") :: Sound ---yk that little WHOOSH sound that plays
--when CrimsonX is in the charge startup? that.


---Constants (in this case, ability network packets)
const LAUGH_PACKET     = Network.Laugh

local CrimsonXInit = {
	GetAbilities = Data.GetAbilities;
	["Charge"]   = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		LAUGH_PACKET.send("Laugh Begin")
		local animationTracks = characterClassObject.AnimationTracks
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine

		local ChargeSounds	= CrimsonXSounds:FindFirstChild("Charge") :: {[any] : any}
		local ChargeStartup = animationTracks.Moveset.Charge.ChargeStartup
		local ChargeRun	    = animationTracks.Moveset.Charge.ChargeRun
		local ImpaleRun     = animationTracks.Moveset.Charge.ChargeImpale
		local _velocityconn
		local breathingSound : Sound
		statemachine:Switch("Ability", Data.Charge.State)

		statemachine.OnSwitched:Once(function()
			if breathingSound then
				breathingSound:Destroy()
			end;
			if _velocityconn then
				_velocityconn:Destroy()
			end;
			ChargeRun:Stop()
		end)



		ChargeStartup.Looped = false
		ChargeRun.Looped	 = true
		ChargeStartup:Play(0.25, 9, 0.25)
		SoundUtilities.PlaySound(root, ChargeSounds.Startup, true)
		--[[ChargeStartup:GetMarkerReachedSignal("danger"):Connect(function()
			SoundUtilities.PlaySound(root, ChargeWarn, true)
		end)]]
		ChargeRun:GetMarkerReachedSignal("step"):Connect(function()
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end)

		task.delay(ChargeStartup.Length * 4.1, function()
			_velocityconn = AbilityUtils.DashVelocity(root, "Follow Camera", CONFIG.CHARGE_SPEED, Data.Charge.State.AbilityDuration)
			breathingSound = SoundUtilities.PlaySound(root, ChargeSounds.Breathing) :: Sound
			breathingSound:Play()
			SoundUtilities.PlaySound(root, ChargeSounds.Roar, true)
			ChargeRun:Play(nil, 9, 0.5)
		end)

		ImpaleRun:GetMarkerReachedSignal("step"):Connect(function()
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end)


		EcsSystems.Flash(character, CrimsonXWorld:get(CrimsonXEntity, Data.Charge.Flash) :: Components.FlashComponent)
	end;
};




function CrimsonXInit:UseAbility(characterClassObject : ClientCrimsonXObject, abilityName : Data.CrimsonXAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if CrimsonXInit[abilityName] then 
		CrimsonXInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;



function CrimsonXInit:Init(root : BasePart, animationTracks : Data.CrimsonXAnimationTracks)  
	if RunService:IsServer() then 
		return;
	end;

	Data.construct(root, animationTracks)
end;

type ClientCrimsonXObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CrimsonXAnimationTracks>




return CrimsonXInit