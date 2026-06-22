--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CrimsonX_Config = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Config"])
local CrimsonX_Network = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Network"])
local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)
local AbilityPacketsHandlerServer = require(ServerScriptService.Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local CrimsonX_Types = require(ServerScriptService.Server.Characters.Executioners.CrimsonX["CrimsonX.Types"])
local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local ServerTypes = require(ServerScriptService.Server.Types)

local CrimsonXShared = ReplicatedStorage.Shared.Characters.Executioners.CrimsonX
local CrimsonXSounds = CrimsonXShared.Sounds

local Laugh = {}

local AbilityConfig: ServerTypes.AbilityConfig = {
    AbilityName = "Laugh",
    Cooldown = 3,
    Duration = 1
}

local CharacterWorld = CharacterManager.GetWorld()

local AmountPerLaugh = CrimsonX_Config.AMOUNT_PER_LAUGH
local MaxAmount = CrimsonX_Config.MAX_LAUGH

function Laugh.InitAbility(characterObject: ServerTypes.RuntimeCharacterObject)
    local player = characterObject.Player
    local character = characterObject.Character
    local actor = characterObject.ActorEntity :: CrimsonX_Types.CrimsonXEcsEntity

    local function startAbility(abilityData: nil)
        GeneralFx.Sound.PlayFx(character, {
            Sound = CrimsonXSounds.Voicelines.Laugh
        }, player, true)
        
        local current = (CharacterWorld:get(actor, ServerComponents.LaughMeter) :: ServerComponents.LaughMeter).CurrentAmount
        local newAmount = math.min(current + AmountPerLaugh, MaxAmount)

        CharacterWorld:set(actor, ServerComponents.LaughMeter, {
            CurrentAmount = newAmount,
        })
    end

    AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, CrimsonX_Network.packets.AbilityPacket_Laugh, AbilityConfig)(startAbility)
end

return Laugh