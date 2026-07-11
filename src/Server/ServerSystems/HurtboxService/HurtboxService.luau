--!strict

--[[
    Service for managing hurtboxes, used for server-side validation to ensure hit was successful
    Author: memes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Types = require(ReplicatedStorage.Shared.Types)
local Entity = Chrono.Entity
local HurtboxTypes = require(ServerScriptService.Server.ServerSystems.HurtboxService.Dependencies.HurtboxTypes)

const MAX_LATENCY = 0.1
const MAX_INTERP_DELAY = 0.1
const VISUALIZE = false

local HurtboxService = {}

local HurtboxId = 0

local MainHurtboxFolder = workspace:WaitForChild("HurtboxFolder") :: Folder

local HurtboxIdToHurtboxObject: {[number]: HurtboxObject} = {}

local OriginPartToEntity: {[BasePart]: Chrono.Entity} = {}

type HurtboxObject = {
    Hurtbox: BasePart,
    HurtboxData: HurtboxTypes.HurtboxData,
    HurtboxFolder: Folder?
}

local function getHurtboxIdFromPart(hurtPart: BasePart): number?
    local name = hurtPart.Name
    if name:len() < 9 then return nil end
    local hId = tonumber(name:sub(9))
    return hId
end

local function UpdateHurtbox(hurtPart: BasePart, data: HurtboxTypes.HurtboxData, attacker: Types.ClientData?)
    local originPart = data.OriginPart

    local originCFrame: CFrame = originPart.CFrame
    local offset: CFrame = data.CFrameOffset or CFrame.new()

    -- Change the origin CFrame to be in favour of the attacker's if the origin part is a player's hurtbox
    local defenderEntity = OriginPartToEntity[originPart]
    if attacker and defenderEntity then
        local latency = math.clamp(workspace:GetServerTimeNow() - attacker.ClientSendTime, 0, MAX_LATENCY)
        local interpDelay = math.clamp(attacker.InterpolationDelay, 0, MAX_INTERP_DELAY)

        local totalDelay = latency + interpDelay

        originCFrame = Entity.GetAt(defenderEntity, os.clock() - totalDelay) or originPart.CFrame
    end

    local newCF = originCFrame * offset
    hurtPart.CFrame = newCF
end

function HurtboxService:AddPlayerHurtbox(Character: Model, ChronoPlayerEntity: Chrono.Entity, CFrameOffset: CFrame?, Size: Vector3?): number
    local originPart = Character.PrimaryPart :: BasePart
    
    if OriginPartToEntity[originPart] then
        warn(`Tried to add a second player hitbox to {Character.Name}`)
        return -1
    end

    OriginPartToEntity[originPart] = ChronoPlayerEntity;
	
	originPart.Destroying:Connect(function()
		OriginPartToEntity[originPart] = nil
	end)

    local size = Size or Character:GetExtentsSize() -- If no size provided, just use the model's size

    return HurtboxService:Add({
        OriginPart = originPart,
        Size = size,
        CFrameOffset = CFrameOffset,
        PartType = Enum.PartType.Block
    }, true)
end

function HurtboxService:Add(HurtboxData: HurtboxTypes.HurtboxData, isCreateHurtboxFolder: boolean?): number
    local currentHurtboxId = HurtboxId

    -- Create the hurtbox part
    local hurtPart = Instance.new("Part")
    hurtPart.Transparency = VISUALIZE and .5 or 1
    hurtPart.Color = Color3.new(1,0,0)
    hurtPart.Anchored = true
    hurtPart.Size = HurtboxData.Size
    hurtPart.Shape = HurtboxData.PartType
	hurtPart.Name = `Hurtbox_{currentHurtboxId}`
	hurtPart:AddTag("CantTouch")
    hurtPart.CanCollide = false
    
    local hurtPartCopies: {BasePart} = {}

    -- Place copies of this character's hurtbox part to every other character's hurtbox folder (except this one's character folder which we haven't created yet)
    for _, folder in MainHurtboxFolder:GetChildren() :: {Folder} do
        local clone = hurtPart:Clone()
        table.insert(hurtPartCopies, clone)
        clone.Parent = folder
    end

    local hurtboxFolder
    if isCreateHurtboxFolder then
        -- Create hurtbox folder for this character
        hurtboxFolder = Instance.new("Folder")
        hurtboxFolder.Name = tostring(currentHurtboxId)
        hurtboxFolder.Parent = MainHurtboxFolder

        -- Place other character's hurtboxes into this character's hurtbox folder
        for _, obj in HurtboxIdToHurtboxObject do
            local p = obj.Hurtbox:Clone()
            obj.HurtboxData.OriginPart.Destroying:Connect(function()
                p:Destroy()
            end)
            p.Parent = hurtboxFolder
        end
    end
    


    HurtboxData.OriginPart.Destroying:Connect(function()
        -- Set ts to nil
        HurtboxIdToHurtboxObject[currentHurtboxId] = nil

        -- Delete the hurtbox copies from other character folders
        for _, clone in hurtPartCopies do
            clone:Destroy()
        end
        table.clear(hurtPartCopies)

        -- Delete the character folder along with the hurtbox parts of other characters inside it
        if hurtboxFolder then
            hurtboxFolder:Destroy()
        end

        -- Delete hurtbox part
        hurtPart:Destroy()
    end)

    local hurtboxObject: HurtboxObject = {
        Hurtbox = hurtPart,
        HurtboxData = HurtboxData,
        HurtboxFolder = hurtboxFolder
    }

    HurtboxIdToHurtboxObject[currentHurtboxId] = hurtboxObject

    HurtboxId += 1
    return currentHurtboxId
end

function HurtboxService:Update(AttackerHurtboxId: number, AttackerLagData: Types.ClientData?)

    local object = HurtboxIdToHurtboxObject[AttackerHurtboxId]
    if not object then
        warn(`The attacker hurtbox id {AttackerHurtboxId} doesn't have a corresponding hurtbox object, meaning it already got destroyed`)
        return
    end
    if not object.HurtboxFolder then
        return
    end
    for _, part in object.HurtboxFolder:GetChildren() :: {BasePart} do
        UpdateHurtbox(part, HurtboxIdToHurtboxObject[getHurtboxIdFromPart(part) :: number].HurtboxData, AttackerLagData)
    end

end

function HurtboxService.GetOriginPartFromHurtbox(hurtPart: BasePart): BasePart?
    local hId = getHurtboxIdFromPart(hurtPart)
    if not hId then
        return nil
    end
    local object = HurtboxIdToHurtboxObject[hId]
    if not object then
        return nil
    end

    local origin = object.HurtboxData.OriginPart
    return origin
end

function HurtboxService.GetModelFromHurtbox(hurtPart: BasePart): Model?
    local hId = getHurtboxIdFromPart(hurtPart)
    
    if not hId then
        return nil
    end
    local object = HurtboxIdToHurtboxObject[hId]
    if not object then
        return nil
    end

    local origin = object.HurtboxData.OriginPart
    return origin:FindFirstAncestorOfClass("Model")
end

local paramsCache: {[number]: OverlapParams} = {}

function HurtboxService.GetOverlapParamsFromId(hurtboxId: number): OverlapParams
    local cached = paramsCache[hurtboxId]
    if cached then
        return cached
    end

    local obj = HurtboxIdToHurtboxObject[hurtboxId]
    if not obj then
        warn(`The hurtbox id {hurtboxId} doesn't have a corresponding hurtbox object, meaning it already got destroyed`)
        return nil :: any
    end

    if not obj.HurtboxFolder then
        warn(`The hurtbox id {hurtboxId} doesn't have a hurtbox folder`)
        return nil :: any
    end

    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = {obj.HurtboxFolder}
    paramsCache[hurtboxId] = params

    return params
end

function HurtboxService.GetMainHurtboxFolder(): Folder
    return MainHurtboxFolder
end
return HurtboxService