--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared 			= ReplicatedStorage.Shared

local Types		  		= require(Shared.Services.StateMachine.Components.Types)
local Functions   		= require(Shared.Libraries.Utilities)
local Data		  		= require(script.Parent.Data)

local _BlazeStates = {}

--Get the states for 11x's Statemachine
function _BlazeStates.RefreshStates(Statemachine : Types.StateMachine, Character : {HumanoidRootPart : BasePart, Humanoid : Humanoid}, Animations : AnimationTracks)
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
				Hum.JumpPower = Data.Stats.JumpPower
				Hum.WalkSpeed = Data.Stats.Speed
				IDLE_ANIMATION.Looped = true
				IDLE_ANIMATION:Play(0.1)
			end;
			
			["Duration"] = 0
		}
	}
	return States

end



return _BlazeStates
