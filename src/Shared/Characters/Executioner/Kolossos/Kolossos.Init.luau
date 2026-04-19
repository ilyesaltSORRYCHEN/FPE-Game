--!strict

--[[
    Initializes Kolossos, the dependencies shouldn't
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
local Data         = require(Dependencies["Kolossos.Data"])
local Network      = require(Dependencies["Kolossos.Network"])
const CONFIG	   = require(Dependencies["Kolossos.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

Network = Network.packets
---local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)


local KolossosSounds	= script.Parent.Sounds 
---wont be constant because skins can change the sounds.
---local ChargeWarn		= KolossosSounds:FindFirstChild("Danger") :: Sound ---yk that little WHOOSH sound that plays
--when kolossos is in the charge startup? that.


---Constants (in this case, ability network packets)
const CHARGE_PACKET     = Network.Charge

local KolossosInit = {
	GetAbilities = Data.GetAbilities;
	["Charge"]   = function(characterClassObject : ClientKolossosObject, kolossosWorld : jecs.World, kolossosEntity : jecs.Entity)
		CHARGE_PACKET.send("Charge Begin")
		local animationTracks = characterClassObject.AnimationTracks
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine

		local ChargeSounds	= KolossosSounds:FindFirstChild("Charge") :: {[any] : any}
		local ChargeStartup = animationTracks.Moveset.Charge.ChargeStartup
		local ChargeRun	    = animationTracks.Moveset.Charge.ChargeRun
		local ImpaleRun     = animationTracks.Moveset.Charge.ChargeImpale
		local _velocityconn
		local breathingSound : Sound
		const STARTUP_ANIMATION_SPEED = 0.25 ---Self-explanatory
		const STARTUP_LEN_MULTIPLIER  = 4.1 ---The multiplier used for delaying the second part of charge, 
		---notice that STARTUP_ANIMATION_SPEED * STARTUP_LEN_MULTIPLIER =~ 1
		const VELOCITY_TYPE			  = "Follow Camera" :: AbilityUtils.VelocityType ---The velocity-type
		---used for charge, you can find more info @ AbilityUtils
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
		ChargeStartup:Play(0.25, 9, STARTUP_ANIMATION_SPEED)
		SoundUtilities.PlaySound(root, ChargeSounds.Startup, true)
		--[[ChargeStartup:GetMarkerReachedSignal("danger"):Connect(function()
			SoundUtilities.PlaySound(root, ChargeWarn, true)
		end)]]
		---TODO: Janitor
		ChargeRun:GetMarkerReachedSignal("step"):Connect(function()
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end)

		
		task.delay(ChargeStartup.Length * STARTUP_LEN_MULTIPLIER, function()
			_velocityconn  = AbilityUtils.DashVelocity(root, VELOCITY_TYPE, CONFIG.CHARGE_SPEED, Data.Charge.State.AbilityDuration)
			breathingSound = SoundUtilities.PlaySound(root, ChargeSounds.Breathing) :: Sound
			breathingSound:Play()
			SoundUtilities.PlaySound(root, ChargeSounds.Roar, true)
			ChargeRun:Play(nil, 9, 0.5)
		end)

		ImpaleRun:GetMarkerReachedSignal("step"):Connect(function()
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end)


		EcsSystems.Flash(character, kolossosWorld:get(kolossosEntity, Data.Charge.Flash) :: Components.FlashComponent)
	end;
	["Grab"] = function(characterClassObject : ClientKolossosObject, kolossosWorld : jecs.World, kolossosEntity : jecs.Entity)
		local grabAnimation = characterClassObject.AnimationTracks.Moveset.Grab.Grab
		local statemachine  = characterClassObject.StateMachine
		local root			= characterClassObject.HumanoidRootPart
		
		statemachine:Switch("Ability", Data.Grab.State)
		
		grabAnimation.Priority = Enum.AnimationPriority.Action
		grabAnimation:Play(nil, 5, 0.5)
		grabAnimation.Looped = false
		AbilityUtils.DashVelocity(root, "Follow Camera", CONFIG.GRAB_SPEED, Data.Grab.State.AbilityDuration, true)
		EcsSystems.Flash(characterClassObject.Character, kolossosWorld:get(kolossosEntity, Data.Grab.Flash) :: Components.FlashComponent)
	end,
};




function KolossosInit:UseAbility(characterClassObject : ClientKolossosObject, abilityName : Data.KolossosAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if KolossosInit[abilityName] then 
		KolossosInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;



function KolossosInit:Init(root : BasePart, animationTracks : Data.KolossosAnimationTracks)  
	if RunService:IsServer() then 
		return;
	end;

	Data.construct(root, animationTracks)
end;

type ClientKolossosObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.KolossosAnimationTracks>




return KolossosInit