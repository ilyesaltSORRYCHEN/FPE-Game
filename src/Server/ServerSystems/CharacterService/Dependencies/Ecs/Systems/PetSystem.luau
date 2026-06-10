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

    -- PetNetwork.packets.SetPetCFrame.listen(function(CF: CFrame, player: Player)
    --     if player ~= CharacterObject.Player then return end
    --     if not petModel then return end

    --     if (hrp.Position - CF.Position).Magnitude > 20 then
    --         return
    --     end
    --     petModel:PivotTo(CF)
    -- end)

    PetNetwork.packets.MovePet.sendTo({
        PetModel = petModel,
        CFrameOffset = PetData.CFrameOffset,
        Speed = PetData.Speed or 100,
        BobbingSpeed = PetData.BobbingSpeed or 0,
        BobbingRange = PetData.BobbingRange or 0,
        PetMotor6D = motor
    }, CharacterObject.Player)
end)

-- CharacterSystemsManager.RegisterLoopingSystem(ServerComponents.Pet :: ServerComponents.PetComponent)(function(Entity: jecs.Entity, CharacterObject: ServerTypes.RuntimeCharacterObject, PetData: ServerComponents.Pet, dt: number)
--     local char = CharacterObject.Character
--     local petModel = PetData.PetModel

--     local charPrimary = char.PrimaryPart
--     local petPrimary = petModel.PrimaryPart
--     if not charPrimary or not petPrimary then return end

--     local charCFrame = charPrimary.CFrame
--     local petCFrame  = petPrimary.CFrame

--     local TargetCF = charCFrame * PetData.CFrameOffset

--     -- Snap the pet into position if the distance is large
--     if (charCFrame.Position - petCFrame.Position).Magnitude > 30 then
--         petModel:PivotTo(TargetCF)
--         return
--     end

--     local petCF = TweenService:SmoothDamp(petCFrame, TargetCF, Vector3.zero, .05, nil, dt)
--     petModel:PivotTo(petCF)
-- end)