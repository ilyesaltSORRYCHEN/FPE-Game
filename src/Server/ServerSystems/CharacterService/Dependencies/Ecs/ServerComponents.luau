local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local DamageTypes = require(ServerScriptService.Server.ServerSystems.DamagaService.Dependencies.DamageTypes)
local ServerTypes = require(ServerScriptService.Server.Types)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)

local Components = {}

Components.CharacterObject = jecs.component() :: jecs.Component<ServerTypes.RuntimeCharacterObject>
Components.Pet = jecs.component() :: PetComponent
Components.LaughMeter = jecs.component() :: LaughMeterComponent
Components.Beacons = jecs.component() :: jecs.Component<{Beacon}>

export type Pet = {
    PetModel: Model,
    CFrameOffset: CFrame,
    Speed: number?,
    BobbingSpeed: number?,
    BobbingRange: number?
}

export type LaughMeter = {
    CurrentAmount: number,
}

export type Beacon = {
    CFrame: CFrame,
    ClientModel: Model,
    DamageComponent: DamageTypes.DamagableObject
}

export type PetComponent = jecs.Component<Pet>
export type LaughMeterComponent = jecs.Component<LaughMeter>

return Components