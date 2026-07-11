--!strict
--!optimize 2

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ObjectPoolTypes = require(ReplicatedStorage.Shared.Services.ObjectPoolService.Dependencies.ObjectPoolTypes)

local ObjectPool = {}

local PoolId = 0
local Pools: {[number]: ObjectPoolTypes.Pool} = {}
local PoolCallbacks: {[number]: (Model | BasePart) -> ()} = {}

const FAR_CFRAME = CFrame.new(0, 1e8, 0)
const DEBUG = true

function ObjectPool.CreatePool(instanceReference: Model | BasePart, size: number, callback: (Model | BasePart) -> ()?, container: Instance?): number
    local currentPoolId = PoolId

    local instances = table.create(size) :: {Model | BasePart}
    if not container then
        container = Instance.new("Folder", workspace)
    end

    for i = 1, size do
        local clone = instanceReference:Clone();
        (clone :: BasePart):PivotTo(FAR_CFRAME)
        clone.Parent = container
        if DEBUG then
            clone:SetAttribute("PoolId", currentPoolId)
        end
        table.insert(instances, clone)
    end

    if callback then
        for i = 1, size do
            local clone = instances[i]
            callback(clone)
        end
        PoolCallbacks[currentPoolId] = callback
    end

    Pools[currentPoolId] = {
        InstanceReference = instanceReference,
        InstanceArray = instances,
        Container = container :: Instance
    }
    PoolId += 1

    return currentPoolId
end

function ObjectPool.GetObjectFromPool(poolId: number): Model | BasePart
    local pool = Pools[poolId]

    local instanceArray = pool.InstanceArray

    local index = #instanceArray
    
    if index == 0 then
        local instance = pool.InstanceReference:Clone()
        instance:PivotTo(FAR_CFRAME)
        instance.Parent = workspace

        local callback = PoolCallbacks[poolId]
        if callback then
            callback(instance)
        end

        if DEBUG then
            instance:SetAttribute("PoolId", poolId)
        end

        return instance
    end
    local instance = instanceArray[index]
    table.remove(instanceArray, index)
    return instance
end

function ObjectPool.ReturnObjectToPool(poolId: number, instance: Model | BasePart)
    local pool = Pools[poolId];

    if DEBUG then
        if instance:GetAttribute("PoolId") ~= poolId then
            warn(`Tried to return an object {instance.Name} that shouldn't be part of the object pool of id {PoolId}`)
        end
    end

    (instance :: BasePart):PivotTo(FAR_CFRAME)
    table.insert(pool.InstanceArray, instance)
end

function ObjectPool.DestroyPool(poolId: number, destroyContainer: boolean?)
    local pool = Pools[poolId]
    if destroyContainer then
        pool.Container:Destroy()
    else
        pool.Container:ClearAllChildren()
    end
    Pools[poolId] = nil
    PoolCallbacks[poolId] = nil
end

return ObjectPool