--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local PetNetwork = require(ReplicatedStorage.Shared.Characters.Network.EcsSystemsNetworks.PetNetwork)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local CharacterSystemsManager = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.CharacterSystemsManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local ServerTypes = require(ServerScriptService.Server.Types)


CharacterSystemsManager.RegisterInitSystem(ServerComponents.Pet :: ServerComponents.PetComponent)(function(Entity: jecs.Entity, CharacterObject: ServerTypes.RuntimeCharacterObject, PetData: ServerComponents.Pet)
    local hrp = CharacterObject.Character.PrimaryPart :: BasePart
    
    local petModel = PetData.PetModel:Clone()
    petModel:PivotTo(hrp.CFrame * PetData.CFrameOffset)

    local motor = Instance.new("Motor6D")
    motor.Part0 = hrp
    motor.Part1 = petModel.PrimaryPart
    motor.C0 = PetData.CFrameOffset
    motor.Parent = petModel

    petModel.Parent = workspace.Map.Game.Objects
    

    PetData.PetModel = petModel

    PetNetwork.packets.MovePet.sendTo({
        PetModel = petModel,
        CFrameOffset = PetData.CFrameOffset,
        Speed = PetData.Speed or 100,
        BobbingSpeed = PetData.BobbingSpeed or 0,
        BobbingRange = PetData.BobbingRange or 0,
        PetMotor6D = motor
    }, CharacterObject.Player)
end)