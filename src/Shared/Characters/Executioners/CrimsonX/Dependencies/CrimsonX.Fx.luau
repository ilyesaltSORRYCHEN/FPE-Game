--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)
local ObjectPoolService = require(ReplicatedStorage.Shared.Services.ObjectPoolService.ObjectPoolService)
local SoundUtilities = require(ReplicatedStorage.Shared.Utilities.SoundUtilities)
local Utilities = require(ReplicatedStorage.Shared.Utilities.Utilities)

local Shared = ReplicatedStorage.Shared

local Characters = Shared.Characters

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXSounds = CrimsonXFolder.Sounds

local Models = CrimsonXFolder.Models

local CrimsonCloneModel = Models:FindFirstChildOfClass("Model")

local CrimsonFx = {}

CrimsonFx.SummonBeacon = FxService.CreateFxObjectWithModelSource(true, {
    BeaconInstance = Bytenet.inst,
    Placement      = Bytenet.cframe,
    OwnerUsername  = Bytenet.playerName,
    BeaconId       = Bytenet.uint16,
    Seed           = Bytenet.uint8
})(function(modelSource: Model, timeSinceRequest: number, extraData)
    local id = extraData.BeaconId
    local ownerUserName = extraData.OwnerUsername

    local NewBeacon = extraData.BeaconInstance:Clone() :: Model
    NewBeacon.Name = `Beacon_{id}`
    NewBeacon.Parent = workspace.Map.Game.Objects
    NewBeacon:PivotTo(extraData.Placement)
    
    local behaviorModule = NewBeacon:FindFirstChild("Behavior")
    if behaviorModule then
        (require(behaviorModule) :: any).Init(extraData.Seed)
    end
    SoundUtilities.PlaySound(modelSource.PrimaryPart, CrimsonXSounds.Moveset.Beacon.Place2, true)
    return NewBeacon, id, ownerUserName
end)

local function destroyBeacon(beaconId: number)
    local beaconModel = workspace.Map.Game.Objects:FindFirstChild(`Beacon_{beaconId}`)
    if beaconModel then
        local behaviorScript = beaconModel:FindFirstChild("Behavior") :: ModuleScript
        if behaviorScript then
            local behavior = require(behaviorScript :: any) :: {Destroy: () -> ()}
            if behavior.Destroy then
                behavior.Destroy()
            else
                warn(`Might wanna add a .Destroy() method to {beaconModel.Name}`)
            end
        end
        beaconModel:Destroy()
    end
end

CrimsonFx.DestroyBeacon = FxService.CreateFxObject(true, Bytenet.uint16)(function(timeSinceRequest: number, beaconId: number)
    destroyBeacon(beaconId)
end)

CrimsonFx.Teleport = FxService.CreateFxObjectWithModelSource(true, Bytenet.uint16)(function(modelSource: Model, timeSinceRequest: number, beaconId: number)
    local root = modelSource.HumanoidRootPart :: BasePart

    SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Beacon.Teleport, true)
	SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Beacon.Appear, true)
	
	Utilities:VFX(root.TeleportVFX, 1)
    
	task.delay(1, function()
		if not root then return end
		
		local RandomVoiceline = Utilities:Randomize(CrimsonXSounds.Voicelines.Teleport:GetChildren()) :: Sound
		RandomVoiceline:Play()
	end)
    
end)

local crimsonClonesPoolId: number
if RunService:IsClient() then

    crimsonClonesPoolId = ObjectPoolService.CreatePool(CrimsonCloneModel, 20, function(clone)
        local HumanoidClone = clone:FindFirstChild("Humanoid") :: Humanoid
        local AnimatorClone = HumanoidClone:FindFirstChildOfClass("Animator") :: Animator
        local RootClone = clone:FindFirstChild("HumanoidRootPart") :: BasePart

        local FriskyStance = AnimatorClone:LoadAnimation(CrimsonXFolder.Animations.Moveset.FriskyStance)
        FriskyStance.Looped = true
        FriskyStance:Play()

        RootClone.Anchored = true

        Utilities:VFX(clone.VFX, true)
        Utilities:VFX(clone.VFX.Attachment, true)
    end)

end

CrimsonFx.SummonClone = FxService.CreateFxObject(true, {
    CloneIds       = Bytenet.array(Bytenet.uint16),
    CloneFolder    = Bytenet.inst :: Folder,
    ClonePositions = Bytenet.array(Bytenet.vec3),
    Seed           = Bytenet.uint8
})(function(timeSinceRequest, extraData)
    local cloneIds = extraData.CloneIds
    local clonePositions = extraData.ClonePositions

    local randomizer = Random.new(extraData.Seed)

    local clonesNum = #extraData.CloneIds
    if clonesNum == 0 then return end
    SoundUtilities.PlaySound(nil, CrimsonXSounds.Moveset.Beacon.Teleport, true)

    for i = 1, clonesNum do
        local cloneId = cloneIds[i]
        local clonePos = clonePositions[i]

        local clone = ObjectPoolService.GetObjectFromPool(crimsonClonesPoolId)
        clone.Name = `{cloneId}`
        clone.Parent = extraData.CloneFolder

        local RootClone = clone:FindFirstChild("HumanoidRootPart") :: BasePart
        -- local HumanoidClone = clone:FindFirstChild("Humanoid") :: Humanoid
        -- local AnimatorClone = HumanoidClone:FindFirstChildOfClass("Animator") :: Animator

        RootClone.CFrame = CFrame.new(clonePos) * CFrame.Angles(0, randomizer:NextNumber(0,2*math.pi), 0)

        
        -- local FriskyStance = AnimatorClone:LoadAnimation(CrimsonXFolder.Animations.Moveset.FriskyStance)
        -- FriskyStance.Looped = true
        -- RootClone.Anchored = true

        -- Utilities:VFX(clone.VFX, true)
        -- Utilities:VFX(clone.VFX.Attachment, true)
        -- FriskyStance:Play()
    end


end)

CrimsonFx.DestroyClone = FxService.CreateFxObject(true, {
    CloneId = Bytenet.uint16,
    CloneFolder = Bytenet.inst :: Folder
})(function(timeSinceRequest, extraData)
    local clone = extraData.CloneFolder:FindFirstChild(`{extraData.CloneId}`) :: Model
    if not clone then return end
    ObjectPoolService.ReturnObjectToPool(crimsonClonesPoolId, clone)
end)

CrimsonFx.DestroyAllClones = FxService.CreateFxObject(true, Bytenet.inst)(function(timeSinceRequest: number, cloneFolder)
    for _, v: Model in cloneFolder:GetChildren() do
        ObjectPoolService.ReturnObjectToPool(crimsonClonesPoolId, v)
    end
end)

return CrimsonFx