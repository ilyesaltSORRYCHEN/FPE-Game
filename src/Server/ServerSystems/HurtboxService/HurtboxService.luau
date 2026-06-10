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

local HurtboxService = {}

local HurtboxFolder = workspace:WaitForChild("HurtboxFolder")

local HurtboxToHurtboxData: {[BasePart]: HurtboxTypes.HurtboxData} = {}

local OriginPartToEntity: {[BasePart]: Chrono.Entity} = {}

local function UpdateHurtbox(Hurtbox: BasePart, Attacker: Types.ClientData?)
    local data = HurtboxToHurtboxData[Hurtbox]
    local originPart = data.OriginPart

    local originCFrame: CFrame = originPart.CFrame
    local offset: CFrame = data.CFrameOffset or CFrame.new()

    -- Change the origin CFrame to be in favour of the attacker's if the origin part is a player's hurtbox
    local defenderEntity = OriginPartToEntity[originPart]
    if Attacker and defenderEntity then
        local latency = math.clamp(workspace:GetServerTimeNow() - Attacker.ClientSendTime, 0, MAX_LATENCY)
        local interpDelay = math.clamp(Attacker.InterpolationDelay, 0, MAX_INTERP_DELAY)

        local totalDelay = latency + interpDelay

        originCFrame = Entity.GetAt(defenderEntity, os.clock() - totalDelay) or originPart.CFrame
    end

    local newCF = originCFrame * offset
    Hurtbox.CFrame = newCF
end

function HurtboxService:AddPlayerHurtbox(Character: Model, ChronoPlayerEntity: Chrono.Entity, CFrameOffset: CFrame?, Size: Vector3?)
    local originPart = Character.PrimaryPart :: BasePart
    
    if OriginPartToEntity[originPart] then
        warn(`Tried to add a second player hitbox to {Character.Name}`)
        return
    end

    OriginPartToEntity[originPart] = ChronoPlayerEntity;
	
	originPart.Destroying:Connect(function()
		OriginPartToEntity[originPart] = nil
	end)

    local size = Size or Character:GetExtentsSize() -- If no size provided, just use the model's size

    HurtboxService:Add({
        OriginPart = originPart,
        Size = size,
        CFrameOffset = CFrameOffset,
        PartType = Enum.PartType.Block
    })
end

function HurtboxService:Add(HurtboxData: HurtboxTypes.HurtboxData): BasePart
    local hurtPart = Instance.new("Part")
    hurtPart.Transparency = .5
    hurtPart.Color = Color3.new(1,0,0)
    hurtPart.Anchored = true
    hurtPart.Size = HurtboxData.Size
    hurtPart.Shape = HurtboxData.PartType
    hurtPart.CanCollide = false
    hurtPart.Parent = HurtboxFolder

    HurtboxToHurtboxData[hurtPart] = HurtboxData

    HurtboxData.OriginPart.Destroying:Connect(function()
        hurtPart:Destroy()
        HurtboxToHurtboxData[hurtPart] = nil
    end)

    return hurtPart
end

function HurtboxService:Update(AttackerLagData: Types.ClientData?, Hurtbox: BasePart?)
    if Hurtbox then
        UpdateHurtbox(Hurtbox, AttackerLagData)
        return
    end

    for hurtBox, hurtboxData in HurtboxToHurtboxData do
        UpdateHurtbox(hurtBox, AttackerLagData)
    end

end

function HurtboxService.GetOriginPartFromHurtbox(hurtbox: BasePart): BasePart?
    local data = HurtboxToHurtboxData[hurtbox]
    if not data then return nil end
    return data.OriginPart
end

function HurtboxService.GetModelFromHurtbox(hurtBox: BasePart): Model?
    local origin = HurtboxService.GetOriginPartFromHurtbox(hurtBox)
    if not origin then return nil end
    return origin:FindFirstAncestorOfClass("Model")
end

HurtboxService.HurtboxFolder = HurtboxFolder :: Folder

local params = OverlapParams.new()
params.FilterDescendantsInstances = {HurtboxFolder}
params.FilterType = Enum.RaycastFilterType.Include

HurtboxService.HurtboxParams = params

return HurtboxService