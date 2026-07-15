--!strict

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

local BubbleFX = {} :: {thread}

local CrimsonFx = {}

local function CreateBubble(CF, StartSize, StartTr, EndSize, Time) -- Origin CFrame, Mesh ID, Start Size, Start Transparency, End Size, Time
	local Part = CrimsonXFolder.VFX.Bubble:Clone()
	Part.CFrame = CF
	Part.Anchored = true
	Part.CanCollide = false
	Part.Massless = true
	Part.Parent = workspace.Map.Game.Objects
	Part.Material = Enum.Material.Glass
	Part.Size = StartSize
	Part.Transparency = StartTr

	local RequiredHighlight = Instance.new("Highlight")
	RequiredHighlight.Enabled = false
	RequiredHighlight.Parent = Part

	Debris:AddItem(Part, Time)

	local Info = TweenInfo.new(
		Time, -- Length
		Enum.EasingStyle.Sine, -- Easing Style
		Enum.EasingDirection.Out, -- Easing Direction
		0, -- Times repeated
		false, -- Reverse
		0 -- Delay
	)

	local Goals =
		{
			Transparency = 1;
			Size = EndSize;
		}

	local Tween = TweenService:Create(Part, Info, Goals)

	Tween:Play()
end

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
	
	BubbleFX[id] = task.spawn(function()
		while task.wait(1) do
			if not BubbleFX[id] then
				break
			end
			CreateBubble(NewBeacon.PrimaryPart.CFrame, Vector3.new(0.1, 0.1, 0.1), 0.5, Vector3.new(10, 10, 10), 0.5)
		end
	end)
	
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
		coroutine.close(BubbleFX[beaconId])
		BubbleFX[beaconId] = nil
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

        RootClone.CFrame = CFrame.new(clonePos) * CFrame.Angles(0, randomizer:NextNumber(0, 2 * math.pi), 0)

        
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