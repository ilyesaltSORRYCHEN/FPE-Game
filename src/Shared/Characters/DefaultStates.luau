--!strict
--!optimize 2

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)
local States = {}

local function KillAnimations(animator: Animator)
	for _, track: AnimationTrack in animator:GetPlayingAnimationTracks() do
		track:Stop()
	end
end

--Get the default states for survivor's Statemachine
function States.GetStates(
	stateMachine: Types.DefaultStateMachine,
	character: Model,
	animations: { [any]: any },
	actorMultipliers: Types.CharacterActorMultipliers
)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local animator = humanoid:WaitForChild("Animator") :: Animator

	--- array indexes explicit for readability
	local states = {
		{
			["Name"] = "Idle",
			["Duration"] = 0,

			["Started"] = function()
				if animations.Jump and animations.Jump.IsPlaying then
					animations.Jump:Stop()
				end

				actorMultipliers.Speed:RemoveMultiplier("State_AbilityStarted", true)

				-- local Multipliers = Character:FindFirstChild("Multipliers") :: Folder

				-- if Multipliers then
				-- 	for _, MultiplierType in Multipliers:GetChildren() do
				-- 		for _, AbilityMultiplier in MultiplierType:GetChildren() do
				-- 			if AbilityMultiplier.Name:find("State") then
				-- 				AbilityMultiplier:Destroy()
				-- 			end
				-- 		end
				-- 	end
				-- else
				-- 	print(`no multipliers found`)
				-- end;
			end,

			["Enter"] = function(oldState: Types.State): boolean
				if oldState.Name == "Idle" then
					return false :: boolean
				end

				return true :: boolean
			end,
		},
		{
			["Name"] = "Ability",
			["Duration"] = 0,

			["Started"] = function(stateData: Types.AbilityStateData)
				if stateData.ModifyMovement == false then
					return
				end
				if stateData.WalkSpeed and not stateData.IgnoreMultipliers then
					actorMultipliers.Speed:AddMultiplier(
						"State_AbilityStarted",
						stateData.WalkSpeed / humanoid:GetAttribute("BaseSpeed") :: number
					)
				elseif stateData.WalkSpeed and stateData.IgnoreMultipliers then 
					humanoid.WalkSpeed = stateData.WalkSpeed
				elseif not stateData.WalkSpeed then
					actorMultipliers.Speed:AddMultiplier("State_AbilityStarted", 0)	
				end

				if stateData.JumpPower then
					humanoid.JumpPower = stateData.JumpPower :: number
				end
			end,

			["Enter"] = function(oldState: Types.State, stateData: Types.AbilityStateData): boolean
				if oldState.Name == "UsingAbility" or oldState.Name == "Stunned" or oldState.Name == "Endlag" then
					return false
				end

				if not stateData.PreserveAnimations then
					KillAnimations(animator)
				end

				stateMachine.States.Ability.Duration = stateData.AbilityDuration or 0

				return true
			end,

			["Completed"] = function()
				stateMachine:Switch("Idle")
			end,
		},
		{
			["Name"] = "Stunned",
			["Duration"] = 0,
			["Enter"] = function(oldState : Types.State, stateData: Types.StunStateData)
				stateMachine.States.Stunned.Duration = stateData.StunDuration

				if stateData.ForceStun then
					return true
				end

				return true
			end,
			["Started"] = function(stateData: Types.StunStateData)
				humanoid.WalkSpeed = 0
				humanoid.JumpPower = 0
			end,
			["Completed"] = function()
				stateMachine:Switch("Idle")
			end,
		},
	}

	return states
end

return States
