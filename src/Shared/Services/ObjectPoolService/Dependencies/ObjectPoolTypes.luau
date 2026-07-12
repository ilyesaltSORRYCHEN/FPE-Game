--!strict

export type Pool = {
    InstanceReference: Model | BasePart,
    InstanceArray: {Model | BasePart},
    InstancesUsedSet: {[Model | BasePart]: boolean},
    Container: Instance
}

return 0