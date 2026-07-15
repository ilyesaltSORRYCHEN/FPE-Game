--!strict
--!optimize 2

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Dependencies = script.Parent

local AbilityPacketsHandler = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Types = require(game.ReplicatedStorage.Shared.Types)
local KnucklesData	   = require(Dependencies["Knuckles.Data"])
local Network      = require(Dependencies["Knuckles.Network"])
const CONFIG 	   = require(Dependencies["Knuckles.Config"])

--[[
	Abstract away some of the semantics.
]]
local KnucklesUtilities = {}

function KnucklesUtilities.controlAnimate(knuxObj : ClientKnucklesObject)
	local char			= knuxObj.Character
	local humanoid		= knuxObj.Humanoid
	local stateMachine  = knuxObj.StateMachine
	local animTracks 	= knuxObj.AnimationTracks
	
	local WalkPunching = animTracks.Moveset.WalkPunch
	local IdlePunching = animTracks.Moveset.IdlePunch
	
	IdlePunching:Play(0.15)
	
	return humanoid.Running:Connect(function(speed : number)
		if speed > 0 then
			WalkPunching:Play(0.15)
			IdlePunching:Stop(0.15)
		else
			WalkPunching:Stop(0.15)
			IdlePunching:Play(0.15)
		end
	end)
end

type ClientKnucklesObject = Types.ClientCharacterObject<KnucklesData.KnucklesAnimationTracks>
type AbilState  = Types.AbilityStateData
type KnucklesAnims = KnucklesData.KnucklesAnimationTracks
type Binds 		= {Enum.KeyCode}

return KnucklesUtilities
