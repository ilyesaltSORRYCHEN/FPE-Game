--!strict

export type Box = "Box"
export type Sphere = "Sphere"

export type Entity = "Entity"
export type Object = "Object"

type HitboxModes = {
    read Box: Box,
    read Sphere: Sphere,
}

type HitboxTargets = {
    read Entity: Entity,
    read Object: Object
}

export type HitboxMode = Box | Sphere
export type HitboxTarget = Entity | Object

local modes: HitboxModes = {
    Box = "Box",
    Sphere = "Sphere",
}

local targets: HitboxTargets = {
    Entity = "Entity",
    Object = "Object"
}

table.freeze(modes)
table.freeze(targets)

local Enums = {}

Enums.Modes = modes
Enums.Targets = targets

return Enums