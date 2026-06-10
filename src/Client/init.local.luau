local ReplicatedStorage = game:GetService('ReplicatedStorage')

local ModuleLoader		= require(ReplicatedStorage.Shared.ModuleLoader)

task.spawn(ModuleLoader.Load, script)