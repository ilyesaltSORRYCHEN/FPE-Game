local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared



return {
	["NPCService"] = require(Shared.Services.NpcService.NpcService)
	---["RoundHandler"]   = require(Services.RoundCycleService.Init)
	
}
