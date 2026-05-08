local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local ModuleLoader		= require(ReplicatedStorage.Shared.ModuleLoader)
local Server			= ServerScriptService.Server

ModuleLoader.Load(Server)