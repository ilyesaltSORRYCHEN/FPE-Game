local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local AbilityFunctions = require(ReplicatedStorage.Shared.Characters.AbilityFunctions.AbilityFunctions)
local SoundUtilities = require(script.Parent.SoundUtilities)
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)

local localPlayer = Players.LocalPlayer -- nil on the server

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
    AbilityFunctions.Flash(modelSource, extraData)
end)

GeneralFx.Sound = FxService.CreateFxObjectWithModelSource(true, {
	Sound = Bytenet.inst :: Sound | Folder,
	IsPlay = Bytenet.optional(Bytenet.bool),
	DoNotCache = Bytenet.optional(Bytenet.bool)
})(function(modelSource: Model, timeSinceRequest: number, extraData: { DoNotCache: boolean?, IsPlay: boolean?, Sound: Folder | Sound })
	SoundUtilities.PlaySound(modelSource.PrimaryPart, extraData.Sound, extraData.IsPlay or true, extraData.DoNotCache)
end)

GeneralFx.Static = FxService.CreateFxObject(true, {
	StaticUI = Bytenet.inst :: ScreenGui,
	Time = Bytenet.float32
})(function(timeSinceRequest: number, extraData)
	local duration = extraData.Time

	local staticUI = extraData.StaticUI:Clone()
	staticUI.Parent = localPlayer.PlayerGui

	local staticModule = staticUI:FindFirstChild("Static")
	if staticModule then
		local static = require(staticModule :: any) :: {Init: () -> ()}
		if static.Init then
			task.spawn(static.Init)
		else
			warn(`No .Init for module in {staticUI.Name}`)
		end
	else
		warn(`No static module for {staticUI.Name}`)
	end
	
	staticUI.ImageLabel.ImageTransparency = 0
	staticUI.ImageLabel.Visible = true

	TweenService:Create(staticUI.ImageLabel, TweenInfo.new(duration), {
		["ImageTransparency"] = 1;
	}):Play()
	task.wait(duration)
	staticUI:Destroy()
end)

return GeneralFx