
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Config = Chrono.Config

Config.RegisterEntityType("PLAYER", {
	TICK_RATE = 1 / 40,
	FULL_ROTATION = false,
	STORE_SNAPSHOTS = true,
	MODEL_REPLICATION_MODE = "NATIVE"
	
})

Chrono.Start()

print("CHRONO STARTED ON SERVER")

return 0