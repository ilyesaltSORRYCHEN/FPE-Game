--!strict

--[[
    Initializes Shadow, the dependencies shouldn't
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

local Shadow = script.Parent

local AnimationsTracks   = Shadow.Animations
local Dependencies = Shadow.Dependencies
local Types        = require(Shared.Types)
local Data         = require(Dependencies["Shadow.Data"])
local Network      = require(Dependencies["Shadow.Network"])
const CONFIG	   = require(Dependencies["Shadow.Config"])

local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local ShadowInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {} :: {RBXScriptConnection};
};


function ShadowInit:UseAbility(characterClassObject : ClientShadow, abilityName : Data.ShadowAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if ShadowInit[abilityName] then 
		ShadowInit[abilityName](characterClassObject)
	end;
end;


function ShadowInit:Init(characterClassObject : ClientShadow, animationTracks : Data.ShadowAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Character = characterClassObject.Character
	local Root = characterClassObject.HumanoidRootPart	

	return self.Connections :: {RBXScriptConnection};
end;

type ClientShadow = Types.ClientCharacterObject<Types.DefaultStates, Types.AbilityStateData, Data.ShadowAnimationTracks>


return ShadowInit