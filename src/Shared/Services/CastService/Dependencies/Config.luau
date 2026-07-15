local ReplicatedFirst = game:GetService("ReplicatedFirst")

export type FastCastConfig = {
    numWorkers: number,
    VMFolder: Folder,
    VMName: string,
    ContainerParent: Folder,
    VMContainerName: string,
    VMWorkerName: string,
    useBulkTo: boolean,
    FastCastEventsModule: ModuleScript,
    useObjectCache: boolean,
    Template: BasePart | Model,
    CacheSize: number,
    CacheHolder: Instance
}

local Config: FastCastConfig = {
    numWorkers             = 32,                               -- The number of worker VMs to create for this Caster. Must be greater than or equal to 1.
	VMFolder               = workspace.FastCastVMs,           -- The Folder in which to place the FastCastVMs Folder
	VMName                 = "coolvm",                        -- The name to give the FastCastVMs Folder containing worker scripts.
	ContainerParent        = workspace.FastCastVMContainers,  -- The parent Folder in which to place the worker VM Containers.
	VMContainerName        = "coolcontainer",                 -- The name to give to the Containers housing each worker VM.
	VMWorkerName           = "coolworker",                    -- The name to give each worker VM.
	useBulkTo              = true,                            -- Whether to enable BulkMoveTo for the [CosmeticBulletObjects](TypeDefinitions#CastRayInfo)
	FastCastEventsModule   = nil,                             -- The ModuleScript containing the FastCastEvents, A table of callback functions (events/hooks) used by ActiveCast..
	useObjectCache         = nil,                             -- Whether to use ObjectCache for the [Caster](TypeDefinitions#Caster)
	Template               = nil,                             -- The template object to use for the ObjectCache (if enabled)
	CacheSize              = nil,                             -- The size of the ObjectCache (if enabled)
	CacheHolder            = nil                              -- The Instance in which to place cached objects (if enabled)
}

table.freeze(Config)

return Config