local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Ecs				= require(ReplicatedStorage.Shared.Packages.Jecs.jecs)

--[[
	Library of ECS-related utilities.
	
	author: @cpuregister (@chenerations on cord)

]]

local EcsUtils = {}

--[[
	A default constructor for ECS entities.
]]
function EcsUtils.construct(world : Ecs.World, ... : ComponentPack) : (Entity)
	local entity : Entity = world:entity()
	for _, componentPack : ComponentPack in {...} do 
		world:set(entity, componentPack.Component, componentPack.Value)
	end;

	return entity :: (Entity);
end;




--[[
	TODO : Unused
	Sets the components of one entity to another.
	@param world Ecs.World The ECS world.
	@param entity1 Entity The entity to get the components of.
	@param entity2 Entity The entity to give the components to.

function ECSUtils.CopyComponents(world : Ecs.World, entity1 : Entity, entity2 : Entity)
	world:children()
	
end;
]]



local PLACEHOLDER_WORLD = Ecs.world()
type Entity	   = typeof(PLACEHOLDER_WORLD:entity())
type Component = typeof(PLACEHOLDER_WORLD:component())
type ComponentPack = {Component : Component, Value : any}

type defaultConstruct<T = ComponentPack> = (world : Ecs.World, T) -> (Entity)

type EcsUtils 			  = {
	construct : defaultConstruct

};

return EcsUtils  :: (EcsUtils)