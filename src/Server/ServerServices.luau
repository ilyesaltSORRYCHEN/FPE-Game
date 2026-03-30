local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared



return {
	["NPCService"] = require(Shared.Services.NPC.NPCService)
	---["RoundHandler"]   = require(Services.RoundCycleService.Init)
	
}
