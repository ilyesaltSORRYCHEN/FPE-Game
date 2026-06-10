local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared


local Assets = Shared.Assets
local Sounds = Assets.Sounds


local Tweens = {}

Tweens.OriginalPositions = {}
Tweens.Duration = 0.25


--[[
	Checks if the Button is already on the Table.
	@param Button GuiButton - The Button to check.
]]
local function CheckIfOnTable(Button : GuiButton)
	if not Tweens.OriginalPositions[Button.Name] then
		Tweens.OriginalPositions[Button.Name] = Button.Position
	end
end

--[[
	Makes a Menu Button Tweens Outwards.
]]
function Tweens.ButtonTweenOut(Button : GuiButton)
	CheckIfOnTable(Button)
	TweenService:Create(Button, TweenInfo.new(Tweens.Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		["Position"] = UDim2.fromScale(Tweens.OriginalPositions[Button.Name].X.Scale - 0.025, Tweens.OriginalPositions[Button.Name].Y.Scale);
	}):Play()
	Sounds.SFX.UI.Bleep:Play()
end

--[[
	Makes a Menu Button Tweens Back to it's Original Position.
]]
function Tweens.ButtonTweenBack(Button : GuiButton)
	CheckIfOnTable(Button)
	TweenService:Create(Button, TweenInfo.new(Tweens.Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		["Position"] = UDim2.fromScale(Tweens.OriginalPositions[Button.Name].X.Scale, Tweens.OriginalPositions[Button.Name].Y.Scale);
	}):Play()
end

return Tweens