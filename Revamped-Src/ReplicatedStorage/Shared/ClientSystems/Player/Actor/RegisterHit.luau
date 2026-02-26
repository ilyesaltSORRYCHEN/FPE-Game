local HitEffect = {}

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:FindFirstChild("Assets")
local Modules = ReplicatedStorage:FindFirstChild("Modules")

local Sounds = Assets:FindFirstChild("Sounds")
local UI = Assets:FindFirstChild("UI")

local CustomHitSound = Sounds.SFX:FindFirstChild("CustomHitSound")

local Util = require(Modules.Util)
local Network = require(Modules.Network)

HitEffect.Metadata = {}

function HitEffect.Start(Self)
	local Player = Players.LocalPlayer
	local Character = Player.Character
	local Camera = workspace.CurrentCamera
	local GameUI = Player.PlayerGui:WaitForChild("GameUI")
	local Humanoid = Character and Character:FindFirstChild("Humanoid")

	local FOVFactor = Util:CreateFactor(Character, "FieldOfView", 1, "Hit")

	local HitScreenEffect = Instance.new("ColorCorrectionEffect")
	HitScreenEffect.Name = "HitScreenEffect"
	HitScreenEffect.Parent = Lighting

	Network:Set("HitboxEffect", "r", function(EffectType)
		if EffectType == "Kill" then
			Util:CreateScreenEffect({
				["Saturation"] = 0.5;
				["Color"] = Color3.fromRGB(170, 50, 50);
				["Blur"] = 8;
				["Tween"] = true;
				["Duration"] = 1.2;
			})

			FOVFactor.Value = 0.75

			TweenService:Create(FOVFactor, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Value"] = 1;
			}):Play()
		elseif EffectType == "CustomSound" then
			if CustomHitSound.IsLoaded then
				CustomHitSound:Play()
			end
		else
			Util:CreateScreenEffect({
				["Saturation"] = 0.2;
				["Color"] = Color3.fromRGB(255, 180, 180);
				["Blur"] = 4;
				["Tween"] = true;
				["Duration"] = 0.65;
			})

			FOVFactor.Value = 0.9

			TweenService:Create(FOVFactor, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Value"] = 1;
			}):Play()
		end
	end)
end

function HitEffect.Destroy(_)
	Network:Remove("HitboxEffect", "r")
	Network:Remove("DamageIndicator", "r")
	Lighting:FindFirstChild("HitScreenEffect"):Destroy()
end

return HitEffect