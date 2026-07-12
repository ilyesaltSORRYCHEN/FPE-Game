--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local MultiplierTypes = require(ReplicatedStorage.Shared.Services.MultiplierService.Dependencies.MultiplierTypes)

export type DamageSourceTypes = "CharacterObject" | "Environment"

export type DamageSource<T> = {
    SourceType: DamageSourceTypes,
    get: () -> T,
    DamageMultiplier: MultiplierTypes.Multiplier,
    OnDamageDealt: Signal.Signal<number, string?>,

    Destroy: (DamageSource<T>) -> ()
}

export type DamagableObject = {
    MaxHealth: number,
    DamageMultiplier: MultiplierTypes.Multiplier, -- For things like a resistance effect
    IsDead: boolean,
    OnDamageTaken: Signal.Signal<number>,
    Died: Signal.Signal<>,
    Destroyed: Signal.Signal<>,
    CanDamage: ((damageAmount: number, damageSource: DamageSource<any>?) -> (boolean))?,
    Id: string?,
    _destroyed: boolean,
    _health: number,

    TakeDamage: (self: DamagableObject, damageAmount: number, damageSource: DamageSource<any>?) -> (),
    Destroy: (self: DamagableObject) -> ()
}

return 0