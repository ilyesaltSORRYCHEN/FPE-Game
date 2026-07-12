--!strict
--!native

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local PetNetwork = require(ReplicatedStorage.Shared.Characters.Network.EcsSystemsNetworks.PetNetwork)

local petModels: {[number]: Model} = {}
local idleConns: {[number]: RBXScriptConnection} = {}
local movePetConns: {[number]: RBXScriptConnection} = {}

local t = 0

local function stopMovement(petId: number)
    if idleConns[petId] then
        idleConns[petId]:Disconnect()
        idleConns[petId] = nil
    end

    if movePetConns[petId] then
        movePetConns[petId]:Disconnect()
        movePetConns[petId] = nil
    end
end

PetNetwork.packets.CreatePet.listen(function(data)
    local id = data.PetId
    local petModelReference = data.PetModel
    local cf = data.InitialCf
    if not petModelReference then
        warn(`Cannot create pet model on the client as it doesn't exist on the client (should be visible to the client and server)`)
        return
    end
    local petModel = petModelReference:Clone()
    petModel:PivotTo(cf)
    if petModel.PrimaryPart then
        petModel.PrimaryPart.Anchored = true
    end
    petModel.Parent = workspace

    petModels[id] = petModel
end)

PetNetwork.packets.DestroyPet.listen(function(petId)
    stopMovement(petId)
    if petModels[petId] then
        petModels[petId]:Destroy()
    end
end)

PetNetwork.packets.StartIdle.listen(function(Data)
    stopMovement(Data.PetId)

    local petId = Data.PetId
    local petModel = petModels[petId]

    if not petModel then return end
    if not petModel.PrimaryPart then return end

    local CFrameOffset = Data.CFrameOffset

    local petSpeed = Data.Speed
    local bobbingSpeed = Data.BobbingSpeed
    local bobbingRange = Data.BobbingRange
    
    local character = Data.OwnerModel
    

    local petPosition = petModel.PrimaryPart.CFrame
    idleConns[petId] = RunService.Heartbeat:Connect(function(dt: number)
        if not petModel or not petModel.PrimaryPart then
            stopMovement(petId)
            return
        end

        local hrp = character.PrimaryPart :: BasePart
        if not hrp then 
            stopMovement(petId)
            return 
        end
        
        local targetPetCFrame = hrp.CFrame * CFrameOffset
        if bobbingSpeed ~= 0 and bobbingRange ~= 0 then
            targetPetCFrame *= CFrame.new(0, math.sin(t) * bobbingRange, 0)
        end
        local newPosition = TweenService:SmoothDamp(petPosition, targetPetCFrame, Vector3.zero, .01, petSpeed, dt)
        
        petModel.PrimaryPart.CFrame = newPosition

        petPosition = newPosition
        t += bobbingSpeed
    end)
end)

PetNetwork.packets.SetPetCFrame.listen(function(data)
    local primary = petModels[data.PetId].PrimaryPart
    if not primary then return end
    local cf = data.NewCFrame

    primary.CFrame = cf
end)

PetNetwork.packets.MovePet.listen(function(data)
    local petId = data.PetId

    stopMovement(petId)
    local petModel = petModels[petId]
    local primary = petModel.PrimaryPart
    if not primary then return end
    local oldCF = primary.CFrame

    local newCF = data.NewCFrame
    local timeTaken = (newCF.Position - oldCF.Position).Magnitude/data.Speed
    
    local t = 0

    movePetConns[petId] = RunService.Heartbeat:Connect(function(dt: number)
        if not petModel or not petModel.PrimaryPart then
            stopMovement(petId)
            return
        end

        if t >= timeTaken then
            primary.CFrame = newCF;
            movePetConns[petId]:Disconnect()
            movePetConns[petId] = nil
            return
        end
        primary.CFrame = oldCF:Lerp(newCF, t/timeTaken)
        t += dt
    end)
end)

PetNetwork.packets.StopMovement.listen(function(petModel)
    stopMovement(petModel)
end)

PetNetwork.packets.MovePetCFrameOwnerOffset.listen(function(data, player: Player)
    local petModel = petModels[data.PetId]
    local primary = petModel.PrimaryPart
    if not primary then return end
    local ownerModel = data.OwnerModel
    if not ownerModel then return end

    local petId = data.PetId
    local petSpeed = data.Speed
    local cframeOffset = data.CFrameOFfset
    
    local petPosition = primary.CFrame
    movePetConns[petId] = RunService.Heartbeat:Connect(function(dt: number)
        if not petModel.PrimaryPart then
            stopMovement(petId)
            return
        end

        local ownerPrimary = ownerModel.PrimaryPart :: BasePart
        if not ownerPrimary then 
            stopMovement(petId)
            return 
        end

        local targetPetCFrame = ownerPrimary.CFrame * cframeOffset

        local newPosition = TweenService:SmoothDamp(petPosition, targetPetCFrame, Vector3.zero, .01, petSpeed, dt)
        
        petModel.PrimaryPart.CFrame = newPosition

        petPosition = newPosition

    end)
end)