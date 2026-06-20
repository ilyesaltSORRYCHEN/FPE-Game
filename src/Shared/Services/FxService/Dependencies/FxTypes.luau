
-- Fx data to be sent
export type GenericFxData<T> = {
    TimeSent: number,
    ExtraData: T
}

export type ModelFxData<T> = GenericFxData<T> & {ModelSource: Model}

-- Fx object
export type FxObject<T> = {
    PlayFx: (extraData: T, exception: Player?) -> (),
    _packetId: number,
}

export type FxModelObject<T> = {
    PlayFx: (modelSource: Model, extraData: T, exception: Player?) -> (),
    _packetId: number,
}

-- packet info to be translated later
export type FxPacketInfo<T> = {
    reliablityType: "reliable" | "unreliable",
    value: T
}

return 0