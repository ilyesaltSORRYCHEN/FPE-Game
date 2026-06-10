--!strict
--!native

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local PetNetwork = require(ReplicatedStorage.Shared.Characters.Network.EcsSystemsNetworks.PetNetwork)
local MainCharacterClass = require(Players.LocalPlayer.PlayerScripts.Client.ClientCharacterManager.Main)


local conn: RBXScriptConnection?
local t = 0
PetNetwork.packets.MovePet.listen(function(Data)
    if conn then
        conn:Disconnect()
    end

    local characterObject = MainCharacterClass.GetCharacterObject()
    while characterObject == nil do
       characterObject = MainCharacterClass.GetCharacterObject()
        task.wait()
    end
    
    local petModel = Data.PetModel :: Model
    local CFrameOffset = Data.CFrameOffset
    local petMotor = Data.PetMotor6D :: Motor6D
    local petSpeed = Data.Speed
    local bobbingSpeed = Data.BobbingSpeed
    local bobbingRange = Data.BobbingRange

    if not petModel or not petMotor then return end
    if not petModel.PrimaryPart then return end

    local character = characterObject.Character

    local petPosition = petModel.PrimaryPart.CFrame

    conn = RunService.Heartbeat:Connect(function(dt: number)
        if not petModel then
            (conn :: RBXScriptConnection):Disconnect()
            return
        end

        local hrp = character.PrimaryPart :: BasePart
        local petPrimary = petModel.PrimaryPart :: BasePart

        if not hrp or not petPrimary then
            (conn :: RBXScriptConnection):Disconnect()
            return
        end
        local charCFrame = hrp.CFrame

        local targetPetCFrame = hrp.CFrame * CFrameOffset
        if bobbingSpeed ~= 0 and bobbingRange ~= 0 then
            targetPetCFrame *= CFrame.new(0, math.sin(t) * bobbingRange, 0)
        end
        local newPosition = TweenService:SmoothDamp(petPosition, targetPetCFrame, Vector3.zero, .01, petSpeed, dt)
        
        petMotor.C0 = charCFrame:ToObjectSpace(newPosition)
        petPosition = newPosition

        t += bobbingSpeed
    end)
end)