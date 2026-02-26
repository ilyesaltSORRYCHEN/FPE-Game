local SharedTypes   = require(game.ReplicatedStorage.SharedTypes)
local EggmanMoveset = {}


--[[
	Start function to start passives and whatnot
]]
function EggmanMoveset.Start(Actor : {Player : Player, Character : Model}, CharacterData )
	
end


EggmanMoveset["Jetpack Boost"] = function(Actor : SharedTypes.Actor, CooldownObject : {SetTimer : (self : any, Duration : number) -> ()}, DefaultDuration : number)
		
	
	
end



return EggmanMoveset
