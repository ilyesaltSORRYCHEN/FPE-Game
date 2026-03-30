local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ModuleLoader		= require(ReplicatedStorage.Shared.FuckassModuleLoader)
local Server			= game.ServerScriptService.Server

ModuleLoader.Load(Server)