local State			  = game.ReplicatedStorage.Shared.Remotes.State
local SharedTypes	  = require(game.ReplicatedStorage.Shared.SharedTypes)
type RagdollStateInfo = {
	RagdollDuration : number,
	Enter 			: <T...>(last_state : SharedTypes.State, T...) -> (boolean),
	Started			: <T...>(last_state : SharedTypes.State, T...) -> ()
	
	
}


local ClientRagdoll = {}


local function FilterForMotors(Character : Model) : (boolean)
	for _, Motor : Motor6D in Character:GetDescendants() do
		if not Motor:IsA("Motor6D") then 
			continue;
		end;
		return true :: (boolean);
	end;
	return false :: (boolean)
end;


local RagdollStateInfo : RagdollStateInfo = {
	RagdollDuration = 0,
	Enter = function(last_state : SharedTypes.State, StateMachine : SharedTypes.StateMachine, Character : Model) : (boolean)
		if StateMachine:IsState("Ragdolled") then return end
		
		if not FilterForMotors(Character :: Model) then 
			return false :: (boolean);
		end;
		
		
		return true :: (boolean);
	end,
	Started = function(last_state : SharedTypes.State, ...) 
		State:FireServer("Ragdolled")
	end,
	Completed = function()
		
	end,	
}


function ClientRagdoll.Construct(Actor : SharedTypes.Actor) : (RagdollStateInfo)
	Actor.StateMachine.States["Ragdolled"] = RagdollStateInfo
	
	return RagdollStateInfo :: (RagdollStateInfo);
end;


return ClientRagdoll
