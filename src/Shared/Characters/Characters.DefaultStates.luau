--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared 			= ReplicatedStorage.Shared

local Types		  		= require(Shared.Types)

local States = {}

--Get the default states for survivor's Statemachine
function States.RefreshStates(Statemachine : Types.StateMachine<"Idle" | "Ability">, Character : Model, Animations : {[any] : any})
	local Hum  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid
	local Animator : Animator = Hum:WaitForChild("Animator") 	:: Animator
	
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

				Hum.JumpPower = 70
				Hum.WalkSpeed = 8
			end;

			["Duration"] = 0
		};
		{
			Name 	 = "Ability";
			Duration = 0;
			Started = function(Info : {[any] : any})
				if Info and Info.WalkSpeed then
					return;
				end;
				Hum.WalkSpeed = 0
			end,
			
			Enter   = function(Old_State : Types.State, Info : Types.UsingAbilityState) : (boolean)
					if Old_State.Name == "UsingAbility" or Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then
						return false;
					end;
					
					if Info then

					if Info.WalkSpeed then 
						Hum.WalkSpeed = Info.WalkSpeed :: number
					end;
					if  Info.JumpPower then 
						Hum.JumpPower = Info.JumpPower :: number
					end;
				
					if typeof(Info.PreserveAnimations) == "function" then 
						Info.PreserveAnimations(Hum:FindFirstChildWhichIsA('Animator') :: Animator)
					end;

					if not Info or not Info.PreserveAnimations then
						for _, Anim : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
							Anim:Stop()
						end;
					end;
				end;
				Statemachine.States["Ability"].Duration = Info and Info.AbilityDuration or 0

				return true
			end,

			Completed = function()
				Statemachine:Switch("Idle")
			end,
		} 
	}
	return States

end

return States