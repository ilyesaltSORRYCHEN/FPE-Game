--!strict
--!optimize 2
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared
local Types				= require(Shared.Types)
local SoundUtilities    = require(Shared.Utilities.SoundUtilities)


---we write these functions here to abstract away connecting functions to humanoid
---signals, setting AnimationTrack priorities, etc.

local ClientCharacterUtils = {}


---TODO: Unfinished type
--[[
	Hook functions to walk anim
]]
function ClientCharacterUtils.SetStepSignals(movementTracks : Types.MovementTracks, humanoid : Humanoid, statemachine : any, rootPart : BasePart, footsteps : any)
	for _, markerName : string in {"Step", "step"} do
		movementTracks.Walk:GetMarkerReachedSignal(markerName):Connect(function()
			if humanoid.FloorMaterial ~= Enum.Material.Air and not movementTracks.Run.IsPlaying and not statemachine:IsState("Ability") then
				SoundUtilities.PlaySound(rootPart, footsteps, true)
			end;
		end)
	end
end;

--[[
    Set the movement AnimationTrack's priorities to the defaults (Idle/Movement).
]]
function ClientCharacterUtils.SetMovementTrackPriorities(movementTracks : Types.MovementTracks)
	movementTracks.Idle.Priority = Enum.AnimationPriority.Idle
	movementTracks.Idle.Looped = true

	movementTracks.Walk.Priority = Enum.AnimationPriority.Movement
	movementTracks.Walk.Looped = true
end;

--[[
    Set up the default humanoid connections.
]]
function ClientCharacterUtils.SetUpHumanoidConnections(humanoid : Humanoid, root : BasePart, MovementSounds : any)
	humanoid.StateChanged:Connect(function()
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	end)

	humanoid.Jumping:Connect(function()
		SoundUtilities.PlaySound(root, MovementSounds.Jump, true)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)

		task.delay(1.5, function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end)
	end)
end;



return ClientCharacterUtils
