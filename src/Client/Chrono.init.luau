local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Config = Chrono.Config

Config.RegisterEntityType("PLAYER", {
    TICK_RATE = 1 / 40,
    FULL_ROTATION = true,
    MODEL_REPLICATION_MODE = "NATIVE"
})

Chrono.Start() -- I decided to not put this in an :init function cause I want chrono to be among the first to start

print("CHRONO STARTED ON CLIENT")

return 0