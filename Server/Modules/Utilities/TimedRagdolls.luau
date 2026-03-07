--!strict
type RagdollInstance = {
	Task : thread,
	Cancel			: (self : RagdollInstance) -> ()
	
}

local Ragdoll      = require(game.ReplicatedStorage.Shared.Services.Ragdoll.Ragdoll)

local Ragdoller = {}



function Ragdoller.Ragdoll(Victim : Model, Duration : number, IFrames : boolean)
	Ragdoll:Enable(Victim :: Model)
	if IFrames then Victim:SetAttribute("IFrames", true) end
	local thread = task.delay(Duration, function()
		if IFrames and Victim:GetAttribute("Ragolled") == true then 
			Victim:SetAttribute("IFrames", false)
		end
		Ragdoll:Disable(Victim :: Model)
	end)
	
	return {
	Task = thread,
	Cancel = function()
		if IFrames and Victim:GetAttribute("Ragolled") == true then 
			Victim:SetAttribute("IFrames", false)
		end
		Ragdoll:Disable()
		
	end}
end





return Ragdoller
