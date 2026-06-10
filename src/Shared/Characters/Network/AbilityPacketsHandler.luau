--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local InterpolationBuffer = require(ReplicatedStorage.Shared.Packages.Chrono.Client.InterpolationBuffer)
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local types = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet.types)
local Types = require(ReplicatedStorage.Shared.Types)

--[[
    A little abstraction layer for all abilities
    Author: memes
]]

local Handler = {}

local ClientDataStruct: Types.ClientData

function Handler:Init()
    ClientDataStruct = Bytenet.struct({
	    ClientSendTime = Bytenet.float32;
	    InterpolationDelay = Bytenet.float32;
    })
end

type Ability<T> = {
    ClientData: Types.ClientData,
    AbilityData: T
}
--[[
    Creates the Client-To-Server packet for abilities
    @method CreateAbilityPacket
	@within AbilityPacketsUtility

    @param AbilityData: T -- The struct containing relative data from the client to be used by the server for the ability e.g. mouse position
]]
function Handler.CreateAbilityPacket<T>(AbilityData: T): types.Packet<Ability<T>>
    local packet: types.Packet<Ability<T>> = Bytenet.definePacket({
        value = Bytenet.struct({
            ClientData = ClientDataStruct,
            AbilityData = AbilityData
        })
    })

    return packet
end

--[[
    Fires an ability from client to server to execute it
    @method CreateAbilityPacket
	@within AbilityPacketsUtility

    @param AbilityData: T -- The struct containing relative data from the client to be used by the server for the ability e.g. mouse position

]]
function Handler.FireAbility<T,U,V,W>(Packet: types.Packet<Ability<T>>, CharacterClassObject: Types.ClientCharacterObject<U,V,W>)
    local function Parameters(Params: T)
        local playerEntity = CharacterClassObject.ChronoPlayerEntity
        local interpDelay  = 0
        local clientClock = playerEntity._clientClock

        if clientClock then
            local interpBuffer = clientClock.buffer
            if interpBuffer then
                interpDelay = InterpolationBuffer.GetBuffer(interpBuffer, clientClock.tickRate) or 0
            end
        end
        local clientData: Types.ClientData = {
            ClientSendTime = workspace:GetServerTimeNow(),
            InterpolationDelay = interpDelay
        }
        local args: Ability<T> = {
            ClientData = clientData,
            AbilityData = Params
        }
        Packet.send(args)
    end

    return Parameters
end

return Handler