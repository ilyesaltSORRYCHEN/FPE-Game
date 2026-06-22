--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)
local SoundUtilities = require(ReplicatedStorage.Shared.Utilities.SoundUtilities)
local Utilities = require(ReplicatedStorage.Shared.Utilities.Utilities)

local Shared = ReplicatedStorage.Shared

local Characters = Shared.Characters

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXSounds = CrimsonXFolder.Sounds

local CrimsonFx = {}

CrimsonFx.SummonBeacon = FxService.CreateFxObjectWithModelSource(true, {
    BeaconInstance = Bytenet.inst,
    Placement      = Bytenet.cframe,
    OwnerUsername  = Bytenet.string,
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

return CrimsonFx