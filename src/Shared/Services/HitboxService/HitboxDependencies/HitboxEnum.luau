--!strict

export type Box = "Box"
export type Sphere = "Sphere"

export type Living = "Living"
export type Object = "Object"

type HitboxModes = {
    read Box: Box,
    read Sphere: Sphere,
}

type HitboxTargets = {
    read Living: Living,
    read Object: Object
}

export type HitboxMode = Box | Sphere
export type HitboxTarget = Living | Object

local modes: HitboxModes = {
    Box = "Box",
    Sphere = "Sphere",
}

local targets: HitboxTargets = {
    Living = "Living",
    Object = "Object"
}

table.freeze(modes)
table.freeze(targets)

local Enums = {}

Enums.Modes = modes
Enums.Targets = targets

return Enums