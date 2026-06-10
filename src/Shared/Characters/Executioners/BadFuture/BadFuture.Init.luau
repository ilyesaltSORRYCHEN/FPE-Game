--!strict

--[[
    Initializes BadFuture, the dependencies shouldn't
    be used outside of this.

	author: @chenerations
]]

const Players		    = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService		= game:GetService("RunService")

const Shared            = ReplicatedStorage.Shared


const Dependencies = script.Parent.Dependencies
const CharacterEcs = Shared.Characters.CharactersEcs
const EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
const Components   = require(CharacterEcs.Components.Components)
const Types        = require(Shared.Types)

const Data         = require(Dependencies["BadFuture.Data"])
const Network      = require(Dependencies["BadFuture.Network"])
const CONFIG	   = require(Dependencies["BadFuture.Config"])
const AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)

const PHASE_PACKET     = Network.packets.Phase

local BadFutureInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {};	
};


function BadFutureInit.Phase(characterClassObject : ClientBadFutureObject, badFutureWorld : jecs.World, badFutureEntity : jecs.Entity)
	local animator		  = characterClassObject.Humanoid:FindFirstChildWhichIsA("Animator") :: Animator
	local character       = characterClassObject.Character
	local root            = characterClassObject.HumanoidRootPart
	local statemachine	  = characterClassObject.StateMachine
	
	local Player = Players:GetPlayerFromCharacter(character) :: Player
	
	BadFutureInit.CurrentPhase += 1
	
	if BadFutureInit.CurrentPhase > 3 then
		BadFutureInit.CurrentPhase = 1
	end
	
	PHASE_PACKET.send(BadFutureInit.CurrentPhase, Player)
end


function BadFutureInit:UseAbility(characterClassObject : ClientBadFutureObject, abilityName : Data.BadFutureAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;
	
	if BadFutureInit[abilityName] then 
		BadFutureInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;



function BadFutureInit:Init(characterClassObject : ClientBadFutureObject, animationTracks : Data.BadFutureAnimationTracks)  
	if RunService:IsServer() then 
		return;
	end;
	
	BadFutureInit.CurrentPhase = 1
end;

type ClientBadFutureObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.BadFutureAnimationTracks>

return BadFutureInit