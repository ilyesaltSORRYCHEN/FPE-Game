--!strict
--[[
	Library of functions that can be fed into certain states for specific behavior.
]]

local StateHelpers = {}



--[[
	To make it so that the core animations continue playing whilst in the usingability state, with the exception of the run animation/
	@param Animator - The Character's Animator.
	@return Boolean 
]]
function StateHelpers.UsingAbilityPreserveAnims(Animator : Animator) : (boolean)
	for _, Animation : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
			if Animation.Name == "Run" then 
				Animation:Stop()
			end
		end
	return true :: (boolean);
end;





return StateHelpers
