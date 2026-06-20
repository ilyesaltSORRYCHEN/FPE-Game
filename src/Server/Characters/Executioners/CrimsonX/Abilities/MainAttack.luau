--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local Characters = Shared.Characters
local Services = Shared.Services
local UtilFolder = Shared.Utilities

local HitboxServiceFolder = Services.HitboxService

local Server = ServerScriptService.Server
local ServerCharacters = Server.Characters
local ServerSystems = Server.ServerSystems

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXDependencies = CrimsonXFolder.Dependencies

local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)
local SounndUtilities = require(UtilFolder.SoundUtilities)
local HitboxEnum = require(HitboxServiceFolder.HitboxDependencies.HitboxEnum)
local HitboxService = require(HitboxServiceFolder.HitboxService)

local DamageSystem = require(ServerCharacters.AbilitySystems.DamageSystem)
local AbilityPacketsHandlerServer = require(ServerCharacters.AbilityNetwork.AbilityPacketsHandlerServer)
local HurtboxService = require(ServerSystems.HurtboxService.HurtboxService)
local ServerTypes = require(Server.Types)
local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)

local CrimsonX_Network = require(CrimsonXDependencies["CrimsonX.Network"])

local MainAttack = {}

local AbilityConfig: ServerTypes.AbilityConfig = {
    AbilityName = "MainAttack",
    Duration = 0.35,
    Cooldown = 3
}

function MainAttack.InitAbility(CharacterObject: ServerTypes.RuntimeCharacterObject)
	local Character = CharacterObject.Character
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart

    local M1HitObject = HitboxService.new({
        Mode = HitboxEnum.Modes.Sphere;
        Target = HitboxEnum.Targets.Living;

		OriginPart = Root;
        OverlapParams = HurtboxService.GetOverlapParamsFromId(CharacterObject._hurtboxId);

        VisualizeHitbox = true;
        SearchFunction = HurtboxService.GetModelFromHurtbox;
    })

	M1HitObject.OnHit:Connect(function(hum: Humanoid)
        local hitChar = hum.Parent :: Model
        if not hitChar then return end
		if hitChar == Character then return end
        local targetCharObj = CharacterManager.GetCharacterFromCharacterModel(hitChar)
        if not targetCharObj then return end
        print(`Successfully hit {hitChar.Name}`)
        DamageSystem.DealDamage(targetCharObj, 67)
    end)

	CharacterObject.Janitor:Add(M1HitObject, "Destroy")

	local function AbilityStart(AbilityData: nil)
        GeneralFx.Sound.PlayFx(Character, {
            Sound = CrimsonXFolder.Sounds.Moveset.M1.Strike,
            IsPlay = true        })

        M1HitObject:Start({
			PositionOffset = Root.CFrame.LookVector * 3.5,
            Radius = 6.7
        })
    end

    local function AbilityStop(AbilityData: nil)
        M1HitObject:Stop()
    end

    AbilityPacketsHandlerServer.CreateAbilityListener(CharacterObject.CharacterName, CrimsonX_Network.packets.AbilityPacket_MainAttack, AbilityConfig)(AbilityStart, AbilityStop)
end

return MainAttack