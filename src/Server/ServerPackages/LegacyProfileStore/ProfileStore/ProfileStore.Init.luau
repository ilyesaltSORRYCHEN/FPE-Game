local RunService = game:GetService("RunService")

local Dependencies = script.Parent.Dependencies

local ProfileStore = require(Dependencies.ProfileStore)
local PlayerDataTemplate = require(Dependencies.Template)

local PlayerStore = {}

local function Get() : (boolean)
	return RunService:IsStudio() and "Testing" or "Live"
end

function PlayerStore.Init()
	local NewPlayerStore = ProfileStore.New()
end


return PlayerStore
