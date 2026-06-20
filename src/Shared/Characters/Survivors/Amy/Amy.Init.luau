--!strict

--[[
    Initializes Amy, the dependencies shouldn't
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

local Amy = script.Parent

local AnimationsTracks   = Amy.Animations
local Dependencies = Amy.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["Amy.Data"])
local Network      = require(Dependencies["Amy.Network"])
const CONFIG	   = require(Dependencies["Amy.Config"])

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local AmyInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
};

function AmyInit:UseAbility(characterClassObject : ClientAmyObject, abilityName : Data.AmyAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if AmyInit[abilityName] then 
		AmyInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;


function AmyInit:Init(characterClassObject : ClientAmyObject, animationTracks : Data.AmyAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Character = characterClassObject.Character
	local Root = characterClassObject.HumanoidRootPart	

	return self.Connections :: {RBXScriptConnection};
end;

type ClientAmyObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.AmyAnimationTracks>


return AmyInit