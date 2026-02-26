type EmoteObject = {
	Animation 	  : AnimationTrack,
	EmoteInfo 	  : {Purchased : boolean, Price : number, _walkspeed : number}
}
local emoteHandler = {}

emoteHandler.Emotes = {} :: {[number] : EmoteObject}



--Note for this function : Normally I wouldn't do this but I was pretty lazy so I just decided to use a cache.

--[[
	Play a given emote.
	
]]
function emoteHandler.PlayEmote(EmoteObject : EmoteObject, Hum : Humanoid?)
	local Animator : Animator? = Hum:FindFirstChildWhichIsA("Animator");
	if not Animator then return end
	
	Hum.WalkSpeed = EmoteObject.EmoteInfo._walkspeed or 8
	EmoteObject.Animation:Play()
end


return emoteHandler
