--!strict
--!optimize 2

--[[
	The Handler for the Rolling.
	Author: ilyes_4747alt
]]

-- TODO: Make it Calculate the distance from the Ground instead of Timer based

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

local RollModule = {}

local MinimumFallDistanceUntilRoll = 15

--[[
	Sets up the Spring for the given character.
	@within MainCharacterClass
	@param MainCharacterClass MainCharacterClass - The MainCharacterClass instance.
	@param CharacterType CharacterType - The type of character.
]]
function RollModule.Setup(MainCharacterClass: Types.ClientCharacterObject, CharacterType: Types.CharacterType): RBXScriptConnection?
	if CharacterType ~= "Survivor" then
		return nil
	end

	local Root = MainCharacterClass.HumanoidRootPart :: BasePart
	local Humanoid = MainCharacterClass.Humanoid :: Humanoid
	local AnimationTracks = MainCharacterClass.AnimationTracks

	local RollTrack = AnimationTracks.Movement and AnimationTracks.Movement.Roll
	if RollTrack then
		RollTrack.Looped = false
		RollTrack.Priority = Enum.AnimationPriority.Action4
	end

	local WasAirborne = false
	local HighestY = Root.Position.Y

	return RunService.RenderStepped:Connect(function()
		local Speed = Humanoid.MoveDirection.Magnitude
		local IsAirborne = Humanoid.FloorMaterial == Enum.Material.Air

		if IsAirborne then
			if not WasAirborne then
				HighestY = Root.Position.Y
			end

			HighestY = math.max(HighestY, Root.Position.Y)
			WasAirborne = true
		else
			if WasAirborne then
				local FallDistance = HighestY - Root.Position.Y

				if FallDistance >= MinimumFallDistanceUntilRoll and Speed > 0.5 then
					Root:ApplyImpulse(Root.CFrame.LookVector * 50)

					if RollTrack then
						RollTrack:Play()
					end
				end
			end

			WasAirborne = false
		end
	end)
end

return RollModule