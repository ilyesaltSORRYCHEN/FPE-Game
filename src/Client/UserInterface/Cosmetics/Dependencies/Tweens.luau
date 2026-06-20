export type PropertyType = "Size" | "Position" | "Rotation" | "Color" | "CFrame" | "Volume"
export type GoalType = "number" | "UDim2" | "CFrame" | "Color"
export type DirectionType = "Left" | "Right"
export type EasingStyle = "Linear" | "Quad"
export type TweenTable = {
	Duration : number?;
	Repeat : boolean?;
	Reverse : boolean?;
	EasingStyle : EasingStyle?;
}

local Tweens = {}

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds


--[[
	A Basic Tweening function only used for the Shop Module.
]]
function Tweens.Default(Instance : (any?), Property : (PropertyType), Goal : (GoalType), TweenDataParams : (TweenTable)) : (Tween)
	local TweenData = {
		["EasingStyle"] = TweenDataParams.EasingStyle or "Quad";
		["Duration"] = TweenDataParams.Duration or 1;
		["Repeat"] = TweenDataParams.Repeat and -1 or 0;
		["Reverse"] = TweenDataParams.Reverse or false;
	}
	
	return TweenService:Create(Instance, TweenInfo.new(TweenData.Duration, Enum.EasingStyle[TweenData.EasingStyle], Enum.EasingDirection.InOut, TweenData.Repeat, TweenData.Reverse), {
		[Property] = Goal;
	})
end

--[[
	The Transitions used within the Shop Menu.
]]
function Tweens.Transition(Frame : Frame, Direction : DirectionType, Duration : number)
	if Direction ~= "Right" or Direction ~= "Left" then
		warn("Not a Valid Transition Direction!")
	else
		Frame.Visible = true
		Frame.Position = Direction == "Right" and UDim2.fromScale(1.4, 0) or UDim2.fromScale(0, 0)
		Tweens.Default(Frame, "Position", UDim2.fromScale(-1.4, 0), {Duration = 1}):Play()
		Sounds.SFX.Woosh2:Play()
	end
end

return Tweens