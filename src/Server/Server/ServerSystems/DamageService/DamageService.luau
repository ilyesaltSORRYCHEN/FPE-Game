--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local DamageSource = require(ServerScriptService.Server.ServerSystems.DamageService.Dependencies.DamageSource)
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local HurtboxService = require(ServerScriptService.Server.ServerSystems.HurtboxService.HurtboxService)
local DamagableObject = require(ServerScriptService.Server.ServerSystems["DamageService"].Dependencies.DamagableObject)
local DamageTypes = require(ServerScriptService.Server.ServerSystems["DamageService"].Dependencies.DamageTypes)
local ServerTypes = require(ServerScriptService.Server.Types)

local Service = {}

local DamagableObjects: {[BasePart]: DamageTypes.DamagableObject} = {}
local DamagableObjectId = 0

function Service.CreateDamagableObject(maxHealth: number, originPart: BasePart): DamageTypes.DamagableObject
    local damagableObject = DamagableObject.new(maxHealth, tostring(DamagableObjectId))
    DamagableObjects[originPart] = damagableObject

    damagableObject.Destroyed:Connect(function()
        DamagableObjects[originPart] = nil
    end)
    DamagableObjectId += 1
    return damagableObject
end

function Service.CreateBasicDamagableObject(maxHealth: number, originPart: BasePart, hurtboxSize: Vector3, hitboxType: Enum.PartType?, cframeOffset: CFrame?): (DamageTypes.DamagableObject, number)
    local damagableObject = Service.CreateDamagableObject(maxHealth, originPart)
    
    local hurtboxId = HurtboxService:Add({
        OriginPart = originPart,
        PartType = hitboxType or Enum.PartType.Block,
        Size = hurtboxSize,
        CFrameOffset = cframeOffset
    })
    
    return damagableObject, hurtboxId
end

function Service.CreatePlayerDamagableObject(maxHealth: number, character: Model, chronoPlayerEntity: Chrono.Entity, size: Vector3?, cframeOffset: CFrame?): (DamageTypes.DamagableObject, number)
    if not character.PrimaryPart then
        warn(`Couldn't create damagable object for {character.Name} as it lacks a primary part (No HumanoidRootPart)`)
        return nil :: any, nil :: any
    end
    local originPart = character.PrimaryPart :: BasePart

    local damagableObject = Service.CreateDamagableObject(maxHealth, originPart)
    local hurtboxId = HurtboxService:AddPlayerHurtbox(character, chronoPlayerEntity, cframeOffset, size)
	
    return damagableObject, hurtboxId
end

function Service.CreateDamageSource<T>(type: ServerTypes.DamageSourceTypes, source: T): DamageTypes.DamageSource<T>
    return DamageSource.new(type, source)
end

function Service.GetDamagableObjectFromHurtPart(hurtPart: BasePart): DamageTypes.DamagableObject?
    local originPart = HurtboxService.GetOriginPartFromHurtbox(hurtPart)
    if not originPart then
        return nil
    end
    return DamagableObjects[originPart]
end

function Service.GetDamagableObjectFromOriginPart(originPart: BasePart): DamageTypes.DamagableObject?
    return DamagableObjects[originPart]
end

return Service