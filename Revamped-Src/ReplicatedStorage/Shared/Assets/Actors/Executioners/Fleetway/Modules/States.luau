--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared 			= ReplicatedStorage.Shared

local Types		  		= require(Shared.Services.StateMachine.Components.Types)
local Functions   		= require(Shared.Libraries.Utilities)
local Data		  		= require(script.Parent.Data)

local _FleetwayStates = {}

--Get the states for 11x's Statemachine
function _FleetwayStates.RefreshStates(Statemachine : Types.StateMachine, Character : {HumanoidRootPart : BasePart, Humanoid : Humanoid}, Animations : AnimationTracks)
	local Hum  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid

	local IDLE_ANIMATION = Animations.Idle
	local LastWalkSpeedTween : Tween?
	
	local States = {
		{
			["Name"] = "Idle";
			["Enter"] = function(Old_State : Types.State) : (boolean)
				if Old_State.Name == "Idle" then
					return nil 
				end

				return true
			end;

			["Started"] = function()
				Hum.JumpPower = 70
				Hum.WalkSpeed = 16
				IDLE_ANIMATION.Looped = true
				IDLE_ANIMATION:Play(0.1)
			end;
			
			["Duration"] = 0
		};
		{
			["Name"] = "Moving";
			
			["Enter"] = function(LastState : Types.State)
				return true
			end;
			
			["Started"] = function(MovementState : "RunState" | "WalkState")
				--if LastWalkSpeedTween then LastWalkSpeedTween:Cancel() Hum.WalkSpeed = 12 end
				if MovementState == "RunState" then 
					--RunTween:Play()
					--LastWalkSpeedTween = RunTween
					Hum.WalkSpeed = Data.Stats.SprintSpeed
				else
					Hum.WalkSpeed = Data.Stats.Speed
				end
				IDLE_ANIMATION:Stop(0.1)
			end;
			
			["Duration"] = 0
		};
	}
	return States

end

return _FleetwayStates
