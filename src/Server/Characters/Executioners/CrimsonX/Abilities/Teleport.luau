--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CrimsonX_Fx = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Fx"])
local CrimsonX_Network = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Network"])
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local AbilityPacketsHandlerServer = require(ServerScriptService.Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local ServerTypes = require(ServerScriptService.Server.Types)

local CharacterWorld = CharacterManager.GetWorld()

local Teleport = {}

local AbilityConfig: ServerTypes.AbilityConfig = {
	AbilityName = "Teleport",
	Cooldown = 2,
	Duration = 2.15
}

function Teleport.InitAbility(characterObject: ServerTypes.RuntimeCharacterObject)
    local char = characterObject.Character
    local plr = characterObject.Player
    local root = char.PrimaryPart :: BasePart
    if not root then return end

    local actor = characterObject.ActorEntity :: jecs.Entity
    local beacons = CharacterWorld:get(actor, ServerComponents.Beacons) :: {ServerComponents.Beacon}
    
	local function abilityStart(beaconId: number)
        local beacon = beacons[beaconId]
        
        task.delay(2.5 - math.clamp(plr:GetNetworkPing(), 0, .2), function()
            root.CFrame = beacon.CFrame :: CFrame
            CrimsonX_Network.packets.TeleportDone.sendTo(nil, plr)
            beacons[beaconId] = nil -- just in case im setting this to nil although it it already gonna be nilled at beacon.DamageComponent:Destroy()
            CrimsonX_Fx.Teleport.PlayFx(char, beaconId)
            beacon.DamageComponent:Destroy()
        end)
    end
    local function abilityValidate(beaconId: number): boolean
        return beacons[beaconId] ~= nil
    end
    AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, CrimsonX_Network.packets.AbilityPacket_Teleport, AbilityConfig)(abilityStart, nil, abilityValidate)
end

return Teleport