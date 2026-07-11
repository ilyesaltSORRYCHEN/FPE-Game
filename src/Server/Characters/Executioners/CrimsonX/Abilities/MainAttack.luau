--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local Characters = Shared.Characters
local Services = Shared.Services

local HitboxServiceFolder = Services.HitboxService

local Server = ServerScriptService.Server
local ServerCharacters = Server.Characters
local ServerSystems = Server.ServerSystems

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXDependencies = CrimsonXFolder.Dependencies

local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)
local HitboxEnum = require(HitboxServiceFolder.HitboxDependencies.HitboxEnum)
local HitboxService = require(HitboxServiceFolder.HitboxService)

local AbilityPacketsHandlerServer = require(ServerCharacters.AbilityNetwork.AbilityPacketsHandlerServer)
local HurtboxService = require(ServerSystems.HurtboxService.HurtboxService)
local ServerTypes = require(Server.Types)
local DamageService = require(ServerScriptService.Server.ServerSystems.DamageService.DamageService)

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
        Target = HitboxEnum.Targets.Entity;

		OriginPart = Root;
        OverlapParams = HurtboxService.GetOverlapParamsFromId(CharacterObject._hurtboxId);

        VisualizeHitbox = false;
        SearchFunction = DamageService.GetDamagableObjectFromHurtPart;
    })
    
	M1HitObject.OnHit:Connect(function(damagableComponent)
        if damagableComponent == CharacterObject.DamagableComponent then
            return
        end
        damagableComponent:TakeDamage(25, CharacterObject.DamageSourceComponent)
    end)

	local function abilityStart(AbilityData: nil)
        GeneralFx.Sound.PlayFx(Character, {
            Sound = CrimsonXFolder.Sounds.Moveset.M1.Strike,
        })
        
        M1HitObject:Start({
			PositionOffset = Root.CFrame.LookVector * 3.5,
            Radius = 6.7
        })
    end

    local function abilityStop(AbilityData: nil)
        M1HitObject:Stop()
    end

    local function abilityDestroy()
        M1HitObject:Destroy()
    end

    AbilityPacketsHandlerServer.CreateAbilityListener(CharacterObject, CrimsonX_Network.packets.AbilityPacket_MainAttack, AbilityConfig)(abilityStart, abilityStop, nil, abilityDestroy)
end

return MainAttack