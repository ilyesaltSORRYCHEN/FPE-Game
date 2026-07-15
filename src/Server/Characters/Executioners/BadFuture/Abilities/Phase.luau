--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage.Shared

local BadFutureFolder = Shared.Characters.Executioners.BadFuture
local UtilFolder = Shared.Utilities

local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)

local BadFutureSounds = BadFutureFolder.Sounds
local BadFutureDependencies = BadFutureFolder.Dependencies

local Network = require(BadFutureDependencies["BadFuture.Network"])



local RuntimeData = {}

local Debounce = 4

Network.packets.Phase.listen(function(Phase : number, Player : Player)
	local Character = Player.Character :: typeof(BadFutureFolder.Models.BadFuture)
	local Humanoid = Character.Humanoid
	local Animator = Humanoid.Animator
	
	
	for _, SurfaceGui in Character.Image:GetChildren() do
		for _, PhaseImage : ImageLabel in SurfaceGui:GetChildren() do
			if tonumber(PhaseImage.Name) ~= Phase then
				PhaseImage.Visible = false
			else
				PhaseImage.Visible = true
			end
		end
	end
end)