--!strict
--!optimize 2

--[[
    Initializes Kolossos, the dependencies shouldn't
    be used outside of this.

	author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService		= game:GetService('RunService')
local Shared            = ReplicatedStorage.Shared



local Dependencies = script.Parent.Dependencies
local Characters   = Shared.Characters
local Types        = require(Shared.Types)
local Data         = require(Dependencies["Kolossos.Data"])
local KoloNetwork  = require(Dependencies["Kolossos.Network"])
const CONFIG	   = require(Dependencies["Kolossos.Config"])

local AbilityFuncs = require(Characters.AbilityFunctions.AbilityFunctions)
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)
local AbilityPacketsHandler = require(Characters.Network.AbilityPacketsHandler)

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)

local KoloPackets  = KoloNetwork.packets
local KolossosSounds	= script.Parent.Sounds ---TODO: No instances in vsc;
local ChargeSounds	= KolossosSounds:FindFirstChild("Charge") :: {[any] : any}
local ChargeWarn	= ChargeSounds:FindFirstChild("Warn")

local KolossosInit = {
	GetAbilities = Data.GetAbilities;
	["Charge"]   = function(characterClassObject : ClientKolossosObject)
		local animationTracks = characterClassObject.AnimationTracks
		---local animator		  = characterClassObject.Humanoid:FindFirstChildWhichIsA("Animator") :: Animator
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine

		local ChargeStartup = animationTracks.Moveset.Charge.ChargeStartup
		local ChargeRun	    = animationTracks.Moveset.Charge.ChargeRun
		---local ImpaleRun     = animationTracks.Moveset.Charge.ChargeImpale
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

		task.delay(ChargeStartup.Length * 4.1, function()
			_velocityconn = AbilityUtils.DashVelocity(root, "Follow Camera", CONFIG.CHARGE_SPEED, Data.Charge.State.AbilityDuration)
			breathingSound = SoundUtilities.PlaySound(root, ChargeSounds.Breathing) :: Sound
			breathingSound:Play()
			SoundUtilities.PlaySound(root, ChargeSounds.Roar, true)
			ChargeRun:Play(nil, 9, 0.5)
			AbilityPacketsHandler.FireAbility(KoloPackets.AbilityPacket_Charge, characterClassObject)("Charge Begin")
		end)

		AbilityFuncs.Flash(character, Data.Charge.Flash)
	end;
	["Grab"] = function(characterClassObject : ClientKolossosObject, kolossosWorld : jecs.World, kolossosEntity : jecs.Entity)
		local grabAnimation = characterClassObject.AnimationTracks.Moveset.Grab.Grab
		local statemachine  = characterClassObject.StateMachine
		local root			= characterClassObject.HumanoidRootPart

		statemachine:Switch("Ability", Data.Grab.State)

		grabAnimation.Priority = Enum.AnimationPriority.Action
		grabAnimation:Play(nil, 5, 0.4)
		grabAnimation.Looped = false
		AbilityUtils.DashVelocity(root, "Follow Camera", CONFIG.GRAB_SPEED, Data.Grab.State.AbilityDuration, true)
		AbilityFuncs.Flash(characterClassObject.Character, Data.Grab.Flash)
	end,
};




function KolossosInit:UseAbility(characterClassObject : ClientKolossosObject, abilityName : Data.KolossosAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if KolossosInit[abilityName] then 
		KolossosInit[abilityName](characterClassObject)
	else
		-- If the ability name is not found, use the default (which is directly firing off the ability packet)
		local mainPacket = (KoloPackets)[`AbilityPacket_{abilityName}`]
		if not mainPacket then
			warn(`No ability packet found for {abilityName} for {characterClassObject.Character.Name}`)
			return
		end
		AbilityPacketsHandler.FireAbility(mainPacket, characterClassObject)()
	end;
end;



function KolossosInit:Init(characterClassObject : ClientKolossosObject, animationTracks : Data.KolossosAnimationTracks)  
	if RunService:IsServer() then 
		return;
	end;
	
	local movesetAnimationTracks=  animationTracks.Moveset
	local root					= characterClassObject.HumanoidRootPart
	local humanoid				= characterClassObject.Humanoid
	local grabTracks			= movesetAnimationTracks.Grab
	local chargeTracks			= movesetAnimationTracks.Charge

	grabTracks.Grab:GetMarkerReachedSignal("hit"):Connect(function()
		AbilityPacketsHandler.FireAbility(KoloPackets.AbilityPacket_Grab, characterClassObject)("Grab Begin")
	end)

	chargeTracks.ChargeStartup:GetMarkerReachedSignal("danger"):Connect(function()
		SoundUtilities.PlaySound(root, ChargeWarn, true)
	end)

	grabTracks.Grab:GetMarkerReachedSignal("step"):Connect(function()
		if (humanoid.FloorMaterial ~= Enum.Material.Air) then 
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end;
	end)

	chargeTracks.ChargeRun:GetMarkerReachedSignal("step"):Connect(function()
		if (humanoid.FloorMaterial ~= Enum.Material.Air) then 
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end;
	end)

	chargeTracks.ChargeImpale:GetMarkerReachedSignal("step"):Connect(function()
		if (humanoid.FloorMaterial ~= Enum.Material.Air) then 
			SoundUtilities.PlaySound(root, ChargeSounds.Step, true, true)
		end;
	end)

	characterClassObject.Animate:SetSpeed(CONFIG.ANIMATION_SPEED)
	characterClassObject.Animate:SetScale(20)
end;

type ClientKolossosObject = Types.ClientCharacterObject<Data.KolossosAnimationTracks>

return KolossosInit