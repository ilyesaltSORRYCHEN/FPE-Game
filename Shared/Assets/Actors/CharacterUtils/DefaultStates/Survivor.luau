--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared 			= ReplicatedStorage.Shared

local Types		  		= require(Shared.Services.StateMachine.Components.Types)
local Functions   		= require(Shared.Utilities.Utilities)

local States = {}

--Get the default states for survivor's Statemachine
function States.RefreshStates(Data, Statemachine : Types.StateMachine, Character : Model, Animations : any)
	local Hum  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid
	local Animator : Animator = Hum:WaitForChild("Animator") 	:: Animator

	local LastWalkSpeedTween : Tween?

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

				if Animations.Jump and Animations.Jump.IsPlaying then Animations.Jump:Stop() end

				Hum.JumpPower = Data.Stats.JumpPower
				Hum.WalkSpeed = Data.Stats.Speed
			end;

			["Duration"] = 0
		};
		{
			Name 	 = "UsingAbility";
			Duration = 0;
			Started = function(Info : UsingAbilityStateInfo)
				if Info and Info.WalkSpeed then return end
				Hum.WalkSpeed = 0
			end,
			Enter   = function(Old_State : Types.State, Info: UsingAbilityStateInfo?):boolean
				if Old_State.Name == "UsingAbility" or Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then return false end

				if Info and Info.WalkSpeed then Hum.WalkSpeed = Info.WalkSpeed end
				if Info and Info.JumpPower then Hum.JumpPower = Info.JumpPower end

				if Info and Info.PreserveAnimations and typeof(Info.PreserveAnimations) == "function" then 
					Info.PreserveAnimations(Hum:FindFirstChildWhichIsA('Animator'))
				end

				if not Info or not Info.PreserveAnimations then
					for _, Anim : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
						Anim:Stop()
					end

				end

				Statemachine.States["UsingAbility"].Duration = Info and Info.AbilityDuration or 0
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