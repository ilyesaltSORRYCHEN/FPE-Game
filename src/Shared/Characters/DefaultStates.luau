--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Shared 			= ReplicatedStorage.Shared
local UtilFolder = Shared.Utilities

local Types		  		= require(Shared.Types)

local Utilities = require(UtilFolder.Utilities)

local States = {}

local function PreserveAnimations(GivenAnimator : Animator)
	for _, Anim : AnimationTrack in GivenAnimator:GetPlayingAnimationTracks() do 
		Anim:Stop()
	end
end

--Get the default states for survivor's Statemachine
function States.GetStates(Statemachine : Types.StateMachine<"Idle" | "Ability">, Character : Model, Animations : {[any] : any}, actorMultipliers: Types.CharacterActorMultipliers)
	local Humanoid  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid
	local Animator : Animator = Humanoid:WaitForChild("Animator") 	:: Animator

	local States = {
		{
			["Name"] = "Idle";
			["Duration"] = 0;
			
			["Started"] = function()
				if Animations.Jump and Animations.Jump.IsPlaying then 
					Animations.Jump:Stop();
				end;
				
				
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
			end;
			
			["Enter"] = function(Old_State : Types.State) : (boolean)
				if Old_State.Name == "Idle" then
					return false :: (boolean); 
				end;

				return true :: (boolean);
			end;
		};
		{
			["Name"] 	 = "Ability";
			["Duration"] = 0;
			
			["Started"] = function(Info : Types.UsingAbilityState)
				if not Info.WalkSpeed then 
					actorMultipliers.Speed:AddMultiplier("State_AbilityStarted", 0)
					-- local NewMultiplier = Utilities:NewMultiplier(Character, "Speed", "State_AbilityStarted", 0)
					-- task.delay(Info.AbilityDuration or 0, function()
					-- 	NewMultiplier:Destroy()
					-- end)
				else
					actorMultipliers.Speed:AddMultiplier("State_AbilityStarted", Info.WalkSpeed / Humanoid:GetAttribute("BaseSpeed") :: number)
				end;
			end;

			["Enter"]   = function(Old_State : Types.State, Info : Types.UsingAbilityState) : (boolean)
				if Old_State.Name == "UsingAbility" or Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then
					return false;
				end;

				if Info then
					if Info.WalkSpeed then 
						-- local NewMultiplier = Utilities:NewMultiplier(Character, "Speed", "State_AbilityEnter", Info.WalkSpeed / Humanoid:GetAttribute("BaseSpeed"))
						-- task.delay(Info.AbilityDuration or 0, function()
						-- 	NewMultiplier:Destroy()
						-- end)
						--actorMultipliers.Speed:AddMultiplier("State_AbilityStarted", 0)

					end;
					if Info.JumpPower then 
						Humanoid.JumpPower = Info.JumpPower :: number
					end;

					if not Info.PreserveAnimations then
						PreserveAnimations(Animator)
					end
				else
					PreserveAnimations(Animator)
				end
				
				Statemachine.States.Ability.Duration = Info and Info.AbilityDuration or 0

				return true
			end;

			["Completed"] = function()
				Statemachine:Switch("Idle")
			end;
		};
	}
	
	return States

end

return States