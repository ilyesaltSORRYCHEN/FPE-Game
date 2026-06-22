local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local types = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet.types)

-- Fx data to be sent
export type GenericFxData<T> = {
    TimeSent: number,
    ExtraData: T
}

export type ModelFxData<T> = GenericFxData<T> & {ModelSource: Model}

export type FxObject<T, U...> = {
    PlayFx: (extraData: T, specificPlayer: Player?, isSpecificPlayerAnException: boolean?) -> (),
    OnFxPlayed: Signal.Signal<U...>,
    _packetListener: (GenericFxData<T>) -> (),
    _packetInfo: FxPacketInfo<T>,
    _packetId: number
}

export type FxModelObject<T, U...> = {
    PlayFx: (modelSource: Model, extraData: T, specificPlayer: Player?, isSpecificPlayerAnException: boolean?) -> (),
    OnFxPlayed: Signal.Signal<U...>,
    _packetListener: (GenericFxData<T>) -> (),
    _packetInfo: FxPacketInfo<T>,
    _packetId: number
}

-- packet info to be translated later
export type FxPacketInfo<T> = {
    reliablityType: "reliable" | "unreliable",
    value: T
}

return 0