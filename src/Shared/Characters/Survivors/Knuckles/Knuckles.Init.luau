--!strict

--[[
    Initializes Knuckles, the dependencies shouldn't
    be used outside of this.

	author: @awsomegamoraing
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')
local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Knuckles = script.Parent

local AnimationsTracks   = Knuckles.Animations
local Dependencies = Knuckles.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["Knuckles.Data"])
local Network      = require(Dependencies["Knuckles.Network"])
const CONFIG	   = require(Dependencies["Knuckles.Config"])

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local KnucklesInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
};

function KnucklesInit:UseAbility(characterClassObject : ClientKnucklesObject, abilityName : Data.KnucklesAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if KnucklesInit[abilityName] then 
		KnucklesInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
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

type ClientKnucklesObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.KnucklesAnimationTracks>


return KnucklesInit