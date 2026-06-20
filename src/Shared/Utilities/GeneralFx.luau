local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EcsSystems = require(ReplicatedStorage.Shared.Characters.CharactersEcs.Systems.EcsSystems)
local SoundUtilities = require(script.Parent.SoundUtilities)
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)

local GeneralFx = {}

GeneralFx.Flash = FxService.CreateFxObjectWithModelSource(true, {
	SpeedIncreasePerFlash = Bytenet.optional(Bytenet.float32),
	WaitBetweenFlash      = Bytenet.optional(Bytenet.float32),
	FlashCount            = Bytenet.optional(Bytenet.uint8), -- hopefully we won't need to flash more than 255 times
	FlashDuration         = Bytenet.optional(Bytenet.float32),
	Color                 = Bytenet.optional(Bytenet.color3),
	OutlineColor          = Bytenet.optional(Bytenet.color3),
	Transparency          = Bytenet.optional(Bytenet.float32),
	OutlineTransparency   = Bytenet.optional(Bytenet.float32),
	Sound                 = Bytenet.optional(Bytenet.inst)
})(function(modelSource: Model, timeSinceRequest: number, extraData)
    EcsSystems.Flash(modelSource, extraData)
end)

GeneralFx.Sound = FxService.CreateFxObjectWithModelSource(true, {
	Sound = Bytenet.inst :: Sound | Folder,
	IsPlay = Bytenet.optional(Bytenet.bool),
	DoNotCache = Bytenet.optional(Bytenet.bool)
})(function(modelSource: Model, timeSinceRequest: number, extraData: { DoNotCache: boolean?, IsPlay: boolean?, Sound: Folder | Sound })
	SoundUtilities.PlaySound(modelSource.PrimaryPart, extraData.Sound, extraData.IsPlay or true, extraData.DoNotCache)
end)

return GeneralFx