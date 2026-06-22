--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local types = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet.types)
local FxTypes = require(ReplicatedStorage.Shared.Services.FxService.Dependencies.FxTypes)

--[[
    This service is basically used to handle networking between the server and the client in order to generate fx

    author: memes
]]

const IS_SERVER = RunService:IsServer()

local FxService = {}

local GlobalPackets: {[number]: types.Packet<any>} = {}

local PacketId = 1

type FxObjectCallback<T, U...> = (fxCallback: (timeSinceRequest: number, extraData: T) -> (U...)) -> (FxTypes.FxObject<T, U...>)

--[[
	Creates and returns an Fx object. This object can be used to play vfx, sfx, or other stuff on the client only. The object returned can be used for both client and server to play an effect.
	@method CreateFxObject<T>
	@within FxService

    @param isReliable boolean -- Whether the fx uses a reliable remote or unreliable remote. (Use unreliable if you're frequently playing the vfx and don't really care if a packet fails to arrive)
    @param extraDataType T -- The bytenet type of the extra data. E.g. {field1 = Bytenet.float32, field2 = {field3 = Bytenet.uint8}}, Bytenet.float32, Bytenet.inst, etc. Do NOT use Bytenet.struct else you're gonna get an error
    @param fxCallback (timeSinceRequest: boolean, extraData: T) -> () -- The callback which will be executed when the FX is played. The time since request was initiated and extra data are passed into this callback.
]]
function FxService.CreateFxObject<T, U...>(isReliable: boolean, extraDataType: T): FxObjectCallback<T, U...>
    local function callback<U...>(fxCallback: (timeSinceRequest: number, extraData: T) -> (U...)): FxTypes.FxObject<T, U...>

        local packInfo = {
            reliablityType = isReliable and "reliable" or "unreliable",
            value = {
                TimeSent = Bytenet.float32,
                ExtraData = extraDataType
            }
        }

        
        local currentPacketId = PacketId
        PacketId += 1

        if IS_SERVER then
            local function playFx(extraData: T, specificPlayer: Player?, isSpecificException: boolean?)
                local pack = GlobalPackets[currentPacketId]

                if specificPlayer then
                    if isSpecificException then
                        pack.sendToAllExcept({
                            TimeSent = workspace:GetServerTimeNow(),
                            ExtraData = extraData
                        }, specificPlayer)
                    else
                        pack.sendTo({
                            TimeSent = workspace:GetServerTimeNow(),
                            ExtraData = extraData
                        }, specificPlayer)
                    end
                else
                    pack.sendToAll({
                        TimeSent = workspace:GetServerTimeNow(),
                        ExtraData = extraData
                    })
                end

            end
            return {
                PlayFx = playFx,
                OnFxPlayed = nil :: any, -- this signal shouldn't exist like this on the server I think
                _packetListener = nil :: any,
                _packetInfo = packInfo,
                _packetId = currentPacketId
            }
        else
            local onFxPlayed = Signal.new()

            local function listen(data: FxTypes.GenericFxData<T>)
                onFxPlayed:Fire(fxCallback(workspace:GetServerTimeNow() - data.TimeSent, data.ExtraData))
            end

            local function playFx(self, extraData: T)
                onFxPlayed:Fire(fxCallback(0, extraData))
            end

            return {
                PlayFx = playFx,
                OnFxPlayed = onFxPlayed,
                _packetListener = listen,
                _packetInfo = packInfo,
                _packetId = currentPacketId
            }
        end
    end
    
    return callback
end

-- Since we might create a lot of FX centered around models, might as well just do this.

--[[
	Creates and returns an Fx object with a source model (which will be helpful for stuff like playing fx relative to a character's position).
	@method CreateFxObjectWithModelSource<T>
	@within FxService

    @param isReliable boolean -- Whether the fx uses a reliable remote or unreliable remote. (Use unreliable if you're frequently playing the vfx and don't really care if a packet fails to arrive)
    @param extraDataType T -- The bytenet type of the extra data. E.g. {field1 = Bytenet.float32, field2 = {field3 = Bytenet.uint8}}, Bytenet.float32, Bytenet.inst, etc. Do NOT use Bytenet.struct else you're gonna get an error
    @param fxCallback (timeSinceRequest: boolean, extraData: T) -> () -- The callback which will be executed when the FX is played. The time since request was initiated and extra data are passed into this callback.
]]
function FxService.CreateFxObjectWithModelSource<T>(isReliable: boolean, extraDataType: T)
    local function callback<U...>(FxCallback: (modelSource: Model, timeSinceRequest: number, extraData: T) -> (U...)): FxTypes.FxModelObject<T, U...>

        local object = FxService.CreateFxObject(isReliable, {
            ModelSource = Bytenet.inst :: Model,
            ExtraData = extraDataType
        })(function(timeSinceRequest: number, extraData: { ExtraData: T, ModelSource: Model })
            return FxCallback(extraData.ModelSource, timeSinceRequest, extraData.ExtraData)
        end)

        local function playFx(modelSource: Model, extraData: T, specificPlayer: Player?, isSpecificException: boolean?)
            object.PlayFx({
                ModelSource = modelSource,
                ExtraData = extraData
            }, specificPlayer, isSpecificException)
        end

        return {
            PlayFx = playFx,
            OnFxPlayed = object.OnFxPlayed,
            _packetListener = object._packetListener,
            _packetInfo = object._packetInfo,
            _packetId = object._packetId
        }
    end
    
    return callback
end

--[[
	Initializes the given Fx Objects and set up their networking. This should be called on both client and server.
	@method Init
	@within FxService

    @param fxObjects {[string]: FxObject<any>} -- The Fx objects to be initialized
    @param debugName string? -- If an error occurs during initialization, this name will be used to give more helpful outputs.
]]
function FxService.Init(uniqueName: string, fxObjects: {[string]: FxTypes.FxObject<any>})
    -- Check if table is empty
    if next(fxObjects) == nil then
        warn(`No fx object exists for {uniqueName}, run context in {IS_SERVER and "server" or "client"}`)
        return
    end

    local success, err = pcall(function()
        local namespace = Bytenet.defineNamespace(uniqueName, function()
            local fxPackets = {}
            for name, object in fxObjects do
                
                local validBytenetPacketInfo: types.packetProps<any> = {}
                local fxPacketInfo: FxTypes.FxPacketInfo<any> = object._packetInfo

                validBytenetPacketInfo.reliabilityType = fxPacketInfo.reliablityType

                local packetInfoValue = fxPacketInfo.value

                -- This is basically a tree traversal problem, so W recursion
                local function translate(extraData: {[any]: any})

                    -- All plain bytenet types have a "read" or "write" index
                    if extraData["read"] then
                        return extraData
                    else
                        -- otherwise, extraData gotta be a table of bytenet types, which will be translated to a bytenet struct
                        local bytenetStruct = {}
                        for name, value in extraData do
                            bytenetStruct[name] = translate(value)
                        end
                        --print(bytenetStruct)
                        return Bytenet.struct(bytenetStruct)
                    end
                end

                validBytenetPacketInfo.value = translate(packetInfoValue)
                local validPacket = Bytenet.definePacket(validBytenetPacketInfo)
                fxPackets[name] = validPacket
            end

            return {
                packets = fxPackets
            }
        end)
        
        if IS_SERVER then
            for name, packet in namespace.packets do
                local obj = fxObjects[name]
                GlobalPackets[obj._packetId] = packet
            end
        else
            for name, object in fxObjects do
                namespace.packets[name].listen(object._packetListener)
            end
        end
    end)

    if not success then
        warn(`An error occured while trying to set up the FX network for {uniqueName} where the run context is {IS_SERVER and "Server" or "Client"}. Make sure .Init() is called on both server and client to successfully set up the network.`)
        print("If your vfx is called only on the client, you probably don't need to use this module (unless we add more features beyond the networking aspect)")
        print(err)
    end
end

return FxService