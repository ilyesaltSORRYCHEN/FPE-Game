--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local PetNetwork = require(ReplicatedStorage.Shared.Characters.Network.EcsSystemsNetworks.PetNetwork)
local Utilities = require(ReplicatedStorage.Shared.Utilities.Utilities)
local CharacterSystemsManager = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.CharacterSystemsManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local ServerTypes = require(ServerScriptService.Server.Types)

local PetId = 0

CharacterSystemsManager.RegisterInitSystem(ServerComponents.Pet :: ServerComponents.PetComponent)(function(CharacterObject: ServerTypes.RuntimeCharacterObject, PetData: ServerComponents.Pet)
    local currentPetId = PetId % 65355
    PetId += 1
    local character = CharacterObject.Character
    local hrp = character.PrimaryPart
    if not hrp then
        warn(`Cannot create pet since character lacks a primary part`)
        return
    end
    local petPart = Utilities.CreateInvisPart()
    petPart.CFrame = hrp.CFrame * PetData.IdleCFrameOffset

    petPart.Anchored = false
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = petPart
    weld.Part1 = hrp
    weld.Parent = petPart

    petPart.Parent = workspace

    Players.PlayerAdded:Connect(function(plr: Player)
        PetNetwork.packets.CreatePet.sendTo({
            PetId = currentPetId,
            PetModel = PetData.PetModel,
            InitialCf = hrp.CFrame * PetData.IdleCFrameOffset
        }, plr)
        if PetData.PetState == "Idle" then
            PetNetwork.packets.StartIdle.sendTo({
                PetId = currentPetId,
                CFrameOffset = PetData.IdleCFrameOffset,
                OwnerModel = character,
                Speed = PetData.Speed or 100,
                BobbingSpeed = PetData.BobbingSpeed or 0,
                BobbingRange = PetData.BobbingRange or 0,
            }, plr)
        elseif PetData.PetState == "Free" then
            if PetData.OwnerModel and PetData.MoveCFrameOffset then
                PetNetwork.packets.MovePetCFrameOwnerOffset.sendToAll({
                    PetId = currentPetId,
                    OwnerModel = PetData.OwnerModel,
                    CFrameOFfset = PetData.MoveCFrameOffset,
                    Speed = PetData.Speed or 100
                })
            else
                if PetData.SnapTo then
                    PetNetwork.packets.SetPetCFrame.sendToAll({
                        PetId = PetData.PetId :: number,
                        NewCFrame = PetData.SnapTo
                    })
                end
                if PetData.MoveTo then
                    PetNetwork.packets.MovePet.sendToAll({
                        PetId = PetData.PetId :: number,
                        NewCFrame = PetData.MoveTo,
                        Speed = PetData.Speed or 100
                    })
                end
            end
            
        end
    end)

    PetData.PetServerPart = petPart
    PetData.PetId = currentPetId

    CharacterObject.Janitor:Add(function()
        PetNetwork.packets.DestroyPet.sendToAll(currentPetId)
        petPart:Destroy()
    end)

    PetNetwork.packets.CreatePet.sendToAll({
        PetId = currentPetId,
        PetModel = PetData.PetModel,
        InitialCf = hrp.CFrame * PetData.IdleCFrameOffset
    })

    PetData.PetState = "Idle"
    PetNetwork.packets.StartIdle.sendToAll({
        PetId = currentPetId,
        CFrameOffset = PetData.IdleCFrameOffset,
        OwnerModel = character,
        Speed = PetData.Speed or 100,
        BobbingSpeed = PetData.BobbingSpeed or 0,
        BobbingRange = PetData.BobbingRange or 0,
    })
    
end)

CharacterSystemsManager.OnComponentChange(ServerComponents.Pet)(function(newData: ServerComponents.Pet, characterObject: ServerTypes.RuntimeCharacterObject)
    local character = characterObject.Character
    local hrp = character.PrimaryPart
    if not hrp then
        warn(`Cannot successfully change pet component state as character lacks a primary part`)
        return
    end

    local newState = newData.PetState
    local petId = newData.PetId :: number

    if newState == "Idle" then
        newData.MoveTo = nil
        newData.SnapTo = nil
        newData.OwnerModel = nil
        newData.MoveCFrameOffset = nil
        
        local serverPart = newData.PetServerPart :: BasePart
        local oldWeld = serverPart:FindFirstChildOfClass("WeldConstraint")
        if oldWeld then
            oldWeld:Destroy()
        end

        serverPart.CFrame = hrp.CFrame * newData.IdleCFrameOffset
        serverPart.Anchored = false
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = serverPart
        weld.Part1 = hrp
        weld.Parent = serverPart
        

        print("switching to idle")
        PetNetwork.packets.StartIdle.sendToAll({
            PetId = petId,
            CFrameOffset = newData.IdleCFrameOffset,
            OwnerModel = character,
            Speed = newData.Speed or 100,
            BobbingSpeed = newData.BobbingSpeed or 0,
            BobbingRange = newData.BobbingRange or 0,
        })

    elseif newState == "Free" then
        PetNetwork.packets.StopMovement.sendToAll(petId)
        local serverPart = newData.PetServerPart :: BasePart

        local weld = serverPart:FindFirstChildOfClass("WeldConstraint") :: WeldConstraint
        if weld then
            weld:Destroy()
        end

        -- Code for handling logic when the OwnerModel has been set, so the pet moves relative to its owner model
        if newData.OwnerModel then
            local ownerPrimary = newData.OwnerModel.PrimaryPart
            if not ownerPrimary then
                warn(`Primary part doesn't exist for {newData.OwnerModel.Name}`)
                return
            end

            if newData.MoveCFrameOffset then
                serverPart.Anchored = false
                serverPart.CFrame = ownerPrimary.CFrame * newData.MoveCFrameOffset
                
                weld = Instance.new("WeldConstraint")
                weld.Part0 = serverPart
                weld.Part1 = ownerPrimary
                weld.Parent = serverPart

                weld.Part1 = ownerPrimary

                PetNetwork.packets.MovePetCFrameOwnerOffset.sendToAll({
                    PetId = petId,
                    OwnerModel = newData.OwnerModel,
                    CFrameOFfset = newData.MoveCFrameOffset,
                    Speed = newData.Speed or 100
                })
            else
                warn(`Cannot move pet to a position relative to the Owner Model as MoveCFrameOffset is nil`)
            end

            return
        end

        -- This is code for handling logic in the case the owner model has not been set, so the pet basically moves to specific positions now instead of relative to an owner

        serverPart.Anchored = true

        if newData.SnapTo then
            serverPart.CFrame = newData.SnapTo

            PetNetwork.packets.SetPetCFrame.sendToAll({
                PetId = newData.PetId :: number,
                NewCFrame = newData.SnapTo
            })
            newData.SnapTo = nil
        end

        if newData.MoveTo then
            serverPart.CFrame = newData.MoveTo -- For now it will be like this, but we MIGHT need to actually smoothly move it later
            PetNetwork.packets.MovePet.sendToAll({
                PetId = newData.PetId :: number,
                NewCFrame = newData.MoveTo,
                Speed = newData.Speed or 100
            })
            newData.MoveTo = nil
        end
    end
end)