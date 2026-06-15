local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)
local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)

local GeneralFx = {}

GeneralFx.Flash = FxService.CreateFxObjectWithModelSource(true, Bytenet.nothing)(function(modelSource: Model, timeSinceRequest: number, extraData: nil)
    local Data = {} -- temporarily until it's decided how the flash settings are gonna look like
    -- copied from utilities
    local ExistingHighlight = modelSource:FindFirstChild("Flash") :: Highlight

	local HighlightParams = {
		["Tween"] = {
			["FadeTime"] = Data and Data.Tween and Data.Tween.FadeTime or 0.6,
			["Delay"] = Data and Data.Tween and Data.Tween.Delay or 0,
		},
		["Color"] = {
			["Fill"] = Data and Data.Color and Data.Color.Fill or Color3.new(1, 0, 0),
			["Outline"] = Data and Data.Color and Data.Color.Outline or Color3.new(1, 1, 1),
		},
		["Transparency"] = {
			["Fill"] = Data and Data.Transparency and Data.Transparency.Fill or 0.5,
			["Outline"] = Data and Data.Transparency and Data.Transparency.Outline or 0,
		},
		["Depth"] = Data and Data.Depth or Enum.HighlightDepthMode.Occluded,
	}

	if ExistingHighlight and ExistingHighlight.FillTransparency >= 1 and ExistingHighlight.OutlineTransparency >= 1 then
		ExistingHighlight:Destroy()
	else
		local NewHighlight = Instance.new("Highlight")

		NewHighlight.Name = "Flash"
		NewHighlight.FillColor = HighlightParams.Color.Fill
		NewHighlight.OutlineColor = HighlightParams.Color.Outline
		NewHighlight.DepthMode = HighlightParams.Depth
		NewHighlight.Parent = modelSource

		ExistingHighlight = NewHighlight
	end

	ExistingHighlight.FillTransparency = HighlightParams.Transparency.Fill
	ExistingHighlight.OutlineTransparency = HighlightParams.Transparency.Outline

	task.delay(HighlightParams.Tween.Delay, function()
		TweenService:Create(
			ExistingHighlight,
			TweenInfo.new(HighlightParams.Tween.FadeTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{
				["FillTransparency"] = 1,
				["OutlineTransparency"] = 1,
			}
		):Play()
		task.delay(HighlightParams.Tween.FadeTime, function()
			if ExistingHighlight then
				ExistingHighlight:Destroy()
			end
		end)
	end)
end)

FxService.Init(GeneralFx)

return GeneralFx