--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared

local Characters = Shared.Characters

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXDependencies = CrimsonXFolder.Dependencies
local DamageSystem = require(ServerScriptService.Server.Characters.AbilitySystems.DamageSystem)
local AbilityPacketsHandlerServer = require(ServerScriptService.Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local CharacterService = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterService)
local HurtboxService = require(ServerScriptService.Server.ServerSystems.HurtboxService.HurtboxService)
local HitboxEnum = require(ReplicatedStorage.Shared.Services.HitboxService.HitboxDependencies.HitboxEnum)
local HitboxService = require(ReplicatedStorage.Shared.Services.HitboxService.HitboxService)
local ServerTypes = require(ServerScriptService.Server.Types)
local CrimsonX_Network = require(CrimsonXDependencies["CrimsonX.Network"])

local MainAttack = {}

local AbilityConfig: ServerTypes.AbilityConfig = {
    AbilityName = "MainAttack",
    Duration = .2,
    Cooldown = 3
}

function MainAttack.init(CharacterObject: ServerTypes.RuntimeCharacterObject)
    local char = CharacterObject.Character
    local hrp = char.PrimaryPart :: BasePart

	local M1HitObject = HitboxService.new({
        Mode = HitboxEnum.Modes.Sphere,
        Target = HitboxEnum.Targets.Living,

        OriginPart = char:FindFirstChild("HumanoidRootPart") :: BasePart,
        OverlapParams = HurtboxService.HurtboxParams,

        VisualizeHitbox = true,
        SearchFunction = HurtboxService.GetModelFromHurtbox
    })

	M1HitObject.OnHit:Connect(function(hum: Humanoid)
        local hitChar = hum.Parent :: Model
        if not hitChar then return end
        if hitChar == char then return end

        local targetCharObj = CharacterService:GetCharacterFromCharacterModel(hitChar)
        if not targetCharObj then return end

        DamageSystem.DealDamage(targetCharObj, 67)
    end)

	CharacterObject.Janitor:Add(M1HitObject, "Destroy")

    local function AbilityStart(AbilityData: nil)
        M1HitObject:Start({
            PositionOffset = hrp.CFrame.LookVector * 2,
            Radius = 6.7
        })
    end

    local function AbilityStop(AbilityData: nil)
        M1HitObject:Stop()
    end

    AbilityPacketsHandlerServer.CreateAbilityListener("CrimsonX", CrimsonX_Network.packets.AbilityPacket_MainAttack, AbilityConfig)(AbilityStart, AbilityStop)
end

return MainAttack