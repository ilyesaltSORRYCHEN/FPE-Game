--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)


export type DamagableObject = {
    MaxHealth: number,
    IsDead: boolean,
    OnDamageTaken: Signal.Signal<number>,
    Died: Signal.Signal<>,
    Destroyed: Signal.Signal<>,
    _destroyed: boolean,
    _health: number,

    TakeDamage: (self: DamagableObject, amount: number) -> (),
    Destroy: (self: DamagableObject) -> ()
}

return 0