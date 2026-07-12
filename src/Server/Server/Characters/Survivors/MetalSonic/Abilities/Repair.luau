--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local MetalSonicFolder = Shared.Characters.Survivors.MetalSonic
local UtilFolder = Shared.Utilities
const Services = Shared.Services

local GeneralFX = require(UtilFolder.GeneralFx)
local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)
local AbilityUtils = require(UtilFolder.AbilityUtilities)

local Sounds = MetalSonicFolder.Sounds
local Dependencies = MetalSonicFolder.Dependencies

local Network = require(Dependencies["MetalSonic.Network"])

local RepairSounds = Sounds.Moveset.Repair

Network.packets.Repair.listen(function(addedHealth, Player)
	local character = Player.Character
	
	if not character then
		return
	end	
	AbilityUtils.Heal(character, addedHealth, RepairSounds.Heal)
end)

return nil