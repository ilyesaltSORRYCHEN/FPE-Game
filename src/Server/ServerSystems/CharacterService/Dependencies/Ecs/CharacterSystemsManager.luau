--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerComponents = require(script.Parent.ServerComponents)
local ServerTypes = require(ServerScriptService.Server.Types)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)

--[[
    Class for calling ecs systems to update and stuff

    author: memes
]]

local Manager = {}

local InitSystems: {System<any>} = {}
local LoopingSystems: {PrioritySystem<any>} = {}

function Manager.RegisterInitSystem<T>(Component: jecs.Component<T>)
    local function callback(SystemCallback: (Entity: jecs.Entity, CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T) -> ())
        table.insert(InitSystems, {
            Component = Component,
            SystemCallback = SystemCallback
        })
    end

    return callback
end

function Manager.InitSystems(CharacterWorld: jecs.World, Entity: jecs.Entity)
    for _, system: System<any> in InitSystems do
        local component = system.Component
        local data = CharacterWorld:get(Entity, component)
        if not data then continue end
        local characterObject = CharacterWorld:get(Entity, ServerComponents.CharacterObject) :: ServerTypes.RuntimeCharacterObject
        system.SystemCallback(Entity, characterObject, data, 0)
    end
end

function Manager.RegisterLoopingSystem<T>(Component: jecs.Component<T>, Priority: number?)
    Priority = Priority or 0

    local function callback(SystemCallback: (Entity: jecs.Entity, CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T, dt: number) -> ())
        table.insert(LoopingSystems, {
            Component = Component,
            SystemCallback = SystemCallback,
            Priority = Priority :: number
        })

        -- Sort in descending order of priority
        table.sort(LoopingSystems, function(a: PrioritySystem<any>, b: PrioritySystem<any>)
            return (a.Priority :: number) > (b.Priority :: number)
        end)
    end
    
    return callback
end

function Manager.Update(CharacterWorld: jecs.World, dt: number)
    for _, system: PrioritySystem<any> in LoopingSystems do
        
        for e, characterObject, componentData in CharacterWorld:query(ServerComponents.CharacterObject, system.Component) do
            system.SystemCallback(e, characterObject, componentData, dt)
        end

    end
end

type System<T> = {
    Component: jecs.Component<T>,
    SystemCallback: (Entity: jecs.Entity, CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T, dt: number) -> (),
}

type PrioritySystem<T> = System<T> & {Priority: number?}

return Manager
