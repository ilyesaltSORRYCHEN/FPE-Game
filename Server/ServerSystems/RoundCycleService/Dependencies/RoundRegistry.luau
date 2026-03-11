--[[
	A registry between all round-related services that contains data/values 
	such as the active players in a round, the active exes, etc.
	This also acts as a class for "In-Round Player" instances.
]]

local RoundRegistry = {}



---Returns a new in-round player instance
function RoundRegistry.new(player : Player) : (setmetatable<PlayerInRoundObject, {__index : RoundRegistry}>)
	local self : PlayerInRoundObject = {player = player}
	RoundRegistry["Players In Round"][player.Name] = {
		LockedCharacter = "";
		Actor			= nil
		
	}
	
	
	
	return setmetatable(self, {
		__index = RoundRegistry;
	}) :: (setmetatable<PlayerInRoundObject, {__index : RoundRegistry}>)
end;

RoundRegistry["Players In Round"] = {
	
};

RoundRegistry["Claimed Characters"] = {
	
	
};

type PlayerInRoundObject = {}
type RoundRegistry		 = typeof(RoundRegistry)

return RoundRegistry
