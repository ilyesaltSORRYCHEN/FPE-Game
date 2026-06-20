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

local AirDurationUntilRoll = 0.825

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

	local AirElapsed = 0
	local WasAirborne = false
	local ShouldRollOnLand = false

	return RunService.RenderStepped:Connect(function(DeltaTime)
		local Speed = Humanoid.MoveDirection.Magnitude
		local IsAirborne = Humanoid.FloorMaterial == Enum.Material.Air

		if IsAirborne then
			WasAirborne = true
			AirElapsed += DeltaTime

			if AirElapsed >= AirDurationUntilRoll then
				ShouldRollOnLand = true
			end
		else
			-- it will do a roll on Land
			if WasAirborne and ShouldRollOnLand and Speed > 0.5 then
				ShouldRollOnLand = false
				
				Root:ApplyImpulseAtPosition(Root.CFrame.LookVector * 50, Root.Position)

				if RollTrack then
					RollTrack:Play()
				end
			end

			WasAirborne = false
			AirElapsed = 0
		end
	end)
end

return RollModule