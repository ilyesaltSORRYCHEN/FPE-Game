local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)
local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)

FxService.Init("General FX", GeneralFx)