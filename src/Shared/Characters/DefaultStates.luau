--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
function States.GetStates(Statemachine : Types.StateMachine<"Idle" | "Ability">, Character : Model, Animations : {[any] : any})
	local Humanoid  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid
	local Animator : Animator = Humanoid:WaitForChild("Animator") 	:: Animator

	local States = {
		{
			["Name"] = "Idle";
			["Enter"] = function(Old_State : Types.State) : (boolean)
				if Old_State.Name == "Idle" then
					return false :: (boolean); 
				end;

				return true :: (boolean);
			end;

			["Started"] = function()
				if Animations.Jump and Animations.Jump.IsPlaying then 
					Animations.Jump:Stop();
				end;
				
				local Multipliers = Character:FindFirstChild("Multipliers") :: Folder
				
				if Multipliers then 
					for _, MultiplierType in Multipliers:GetChildren() do
						for _, AbilityMultiplier in MultiplierType:GetChildren() do
							if AbilityMultiplier.Name:find("State") then
								AbilityMultiplier:Destroy()
							end
						end
					end
				else 
					print(`no multipliers found`)
				end;
			end;

			["Duration"] = 0
		};
		{
			["Name"] 	 = "Ability";
			["Duration"] = 0;
			
			["Started"] = function(Info : Types.UsingAbilityState)
				if not Info.WalkSpeed then 
					local NewMultiplier = Utilities:NewMultiplier(Character, "Speed", "State_AbilityStarted", 0)
					task.delay(Info.AbilityDuration or 0, function()
						NewMultiplier:Destroy()
					end)
				end;
			end;

			["Enter"]   = function(Old_State : Types.State, Info : Types.UsingAbilityState) : (boolean)
				if Old_State.Name == "UsingAbility" or Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then
					return false;
				end;

				if Info then
					if Info.WalkSpeed then 
						local NewMultiplier = Utilities:NewMultiplier(Character, "Speed", "State_AbilityEnter", Info.WalkSpeed / Humanoid:GetAttribute("BaseSpeed"))
						task.delay(Info.AbilityDuration or 0, function()
							NewMultiplier:Destroy()
						end
						)
					end;
					if Info.JumpPower then 
						Humanoid.JumpPower = Info.JumpPower :: number
					end;

					if typeof(Info.PreserveAnimations) == "function" then 
						Info.PreserveAnimations(Animator)
					end;

					if Info.PreserveAnimations then
						if typeof(Info.PreserveAnimations) == "function" then 
							Info.PreserveAnimations(Animator)
						else
							PreserveAnimations(Animator)
						end
					else
						PreserveAnimations(Animator)
					end;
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