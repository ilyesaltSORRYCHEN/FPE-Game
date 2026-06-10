--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Shared 			= ReplicatedStorage.Shared

local Types		  		= require(Shared.Types)
local ServerTypes       = require(ServerScriptService.Server.Types)
local StateMachineTypes = require(ReplicatedStorage.Shared.Packages.StateMachine.Components.Types)

local States = {}

--Get the default states for survivor's Statemachine
function States.GetStates(Statemachine : StateMachineTypes.StateMachine, Character : Model): {StateMachineTypes.State}
	local Hum  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid

	local States: {StateMachineTypes.State} = {
		{
			Name = "Idle";
			-- Enter = function(Old_State : Types.State) : (boolean)
			-- 	if Old_State.Name == "Idle" then
			-- 		return false :: (boolean); 
			-- 	end;

			-- 	return true :: (boolean);
			-- end;
		
			Duration = 0
		};
		{
			["Name"] 	 = "Ability";
			["Duration"] = 0;
			
			["Started"] = function(Info : {[any] : any})
			end;

			["Enter"]   = function(Old_State : Types.State, Info : ServerTypes.AbilityConfig) : (boolean)
				if Old_State.Name == "UsingAbility" or Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then
					return false;
				end;

				Statemachine.States.Ability.Duration = Info and (Info.Duration or 0) or 0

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