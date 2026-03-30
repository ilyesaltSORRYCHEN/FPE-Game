local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Jecs				= require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local World = Jecs.world()


local MovementStorage = {
	construct = function()
		
	end,
	
};


--[[
	

]]
function MovementStorage.Init(self : MovementStorage, Character : Model)
	local CharId 		= World:entity() 
	
	local CharComponent = World:component()
	World:set(CharId, CharComponent, Character)
end;



 


type MovementStorage = typeof(MovementStorage)

return MovementStorage
