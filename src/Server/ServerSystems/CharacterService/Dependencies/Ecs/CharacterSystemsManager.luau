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

const CharacterWorld: jecs.World = jecs.world()

local Manager = {}
Manager.CharacterWorld = CharacterWorld

local InitSystems: {InitSystem<any>} = {}
local LoopingSystems: {LoopingSystem<any>} = {}

function Manager.RegisterInitSystem<T, U...>(Component: jecs.Component<T>, ...: jecs.Component<any>)
    local otherComponents = {...}

    local function callback(SystemCallback: (CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T, ...jecs.Component<any>) -> ())
        table.insert(InitSystems, {
            Component = Component,
            SystemCallback = SystemCallback,
            OtherComponents = otherComponents
        })
    end

    return callback
end

function Manager.OnComponentChange<T>(component: jecs.Component<T>)
    local function callback(OnChangeCallback: (newData: T, characterObject: ServerTypes.RuntimeCharacterObject) -> ())
        CharacterWorld:set(component, jecs.OnChange, function(entity, id, newData)
            local characterObject = CharacterWorld:get(entity, ServerComponents.CharacterObject) :: ServerTypes.RuntimeCharacterObject
            if not characterObject then return end
            OnChangeCallback(newData, characterObject)
        end)
    end

    return callback
end

function Manager.InitSystems(Entity: jecs.Entity)
    local characterObject = CharacterWorld:get(Entity, ServerComponents.CharacterObject) :: ServerTypes.RuntimeCharacterObject
    if not characterObject then
        warn(`No character object exists, failed initializing ecs entity`)
        return
    end

    for _, system: InitSystem<any> in InitSystems do
        local component = system.Component
        local data = CharacterWorld:get(Entity, component)
        if not data then continue end

        local otherComponentsData: {jecs.Component<any>?} = {}
        for i, otherComponent in system.OtherComponents do
            otherComponentsData[i] = CharacterWorld:get(Entity, otherComponent)
        end
        
        system.SystemCallback(characterObject, data, table.unpack(otherComponentsData))
    end
end

function Manager.RegisterLoopingSystem<T>(Component: jecs.Component<T>, Priority: number?, ...: jecs.Component<any>)
    Priority = Priority or 0
    local otherComponents = {...}

    local function callback(SystemCallback: (CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T, dt: number, ...any) -> ())
        table.insert(LoopingSystems, {
            Component = Component,
            SystemCallback = SystemCallback,
            Priority = Priority :: number,
            OtherComponents = otherComponents
        })

        -- Sort in descending order of priority
        table.sort(LoopingSystems, function(a: LoopingSystem<any>, b: LoopingSystem<any>)
            return (a.Priority :: number) > (b.Priority :: number)
        end)
    end
    
    return callback
end

function Manager.Update(dt: number)
    for _, system: LoopingSystem<any> in LoopingSystems do
        
        for e, characterObject, componentData in CharacterWorld:query(ServerComponents.CharacterObject, system.Component) do
            local otherComponentsData: {any} = {}
            for i, otherComponent in system.OtherComponents do
                otherComponentsData[i] = CharacterWorld:get(e, otherComponent)
            end

            system.SystemCallback(characterObject, componentData, dt, table.unpack(otherComponentsData))
        end

    end
end

type InitSystem<T> = {
    Component: jecs.Component<T>,
    SystemCallback: (CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T, ...any) -> (),
    OtherComponents: {jecs.Component<any>}
}

type OnChange<T> = {
    Component: jecs.Component<T>,
    OnChangeCallback: (newData: T, characterObject: ServerTypes.RuntimeCharacterObject) -> ()
}

type LoopingSystem<T> = {
    Component: jecs.Component<T>,
    SystemCallback: (CharacterObject: ServerTypes.RuntimeCharacterObject, ComponentData: T, dt: number, ...any) -> (),
    Priority: number?,
    OtherComponents: {jecs.Component<any>}
}

return Manager