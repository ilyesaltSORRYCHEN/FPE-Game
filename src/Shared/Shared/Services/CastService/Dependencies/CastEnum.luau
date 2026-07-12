--!strict

export type Raycast = "Raycast"
export type Spherecast = "Spherecast"
export type Blockcast = "Blockcast"

export type Living = "Living"
export type Object = "Object"

type CastModes = {
    read Raycast: Raycast,
    read Spherecast: Spherecast,
    read Blockcast: Blockcast
}

type CastTargets = {
    read Living: Living,
    read Object: Object
}

export type CastMode = Raycast | Spherecast | Blockcast
export type CastTarget = Living | Object

local modes: CastModes = {
    Raycast = "Raycast",
    Spherecast = "Spherecast",
    Blockcast = "Blockcast"
}

local targets: CastTargets = {
    Living = "Living",
    Object = "Object"
}

table.freeze(modes)
table.freeze(targets)

local Enums = {}

Enums.Modes = modes
Enums.Targets = targets

return Enums