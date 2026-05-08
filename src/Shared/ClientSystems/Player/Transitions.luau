--!strict

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds


local StaticSFX = Sounds.SFX.UI.Static


local Transitions = {}

Transitions.EpilepsyMode = false
Transitions.DEFAULT_TRANSITION_DURATION = 0.65

function Transitions:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	
	local NewGUI = script.Transitions:Clone() :: ScreenGui
	local StaticImage = NewGUI:WaitForChild("ImageLabel", 15) :: ImageLabel
	local StaticEffect = NewGUI:WaitForChild("Effect", 15) :: LocalScript
	
	Transitions.Gui = NewGUI
	NewGUI.Parent = PlayerGui
	
	StaticImage.BackgroundTransparency = 1
	StaticImage.ImageTransparency = 1
	StaticImage.Visible = true
	
	StaticEffect.Enabled = true
end


--[[
	Makes a Static Transition Appear on the Player's Screen.
]]
function Transitions:new(Info : {
	Duration : number | nil;
	OldMenu : string | nil;
	NewMenu : string | nil;
	})
	if Transitions.Gui then
		local FinalDuration = Info.Duration or Transitions.DEFAULT_TRANSITION_DURATION
		
		
		local Gui = Transitions.Gui :: ScreenGui
		local StaticImage = Gui:WaitForChild("ImageLabel", 15) :: ImageLabel
		
		
		-- OLD MENU
		if Info.OldMenu and Sounds.Music:FindFirstChild(Info.OldMenu) then
			local OldMenuMusic = Sounds.Music:WaitForChild(Info.OldMenu) :: Sound

			if OldMenuMusic:IsA("Sound") then
				OldMenuMusic:Stop()

				TweenService:Create(OldMenuMusic, TweenInfo.new(FinalDuration), {
					["Volume"] = 0;
				}):Play()
			end
		end
		
		
		-- NEW MENU
		if Info.NewMenu and Sounds.Music:FindFirstChild(Info.NewMenu) then
			local NewMenuMusic = Sounds.Music:WaitForChild(Info.NewMenu) :: Sound
			
			if NewMenuMusic:IsA("Sound") then
				NewMenuMusic.Volume = 0
				NewMenuMusic:Play()
				
				TweenService:Create(NewMenuMusic, TweenInfo.new(FinalDuration), {
					["Volume"] = 0.5;
				}):Play()
			end
		end
		
		
		
		if StaticSFX.IsLoaded then
			StaticSFX.Volume = 0.5
			StaticSFX:Play()
			TweenService:Create(StaticSFX, TweenInfo.new(FinalDuration), {
				["Volume"] = 0;
			}):Play()
			
			task.delay(FinalDuration, function()
				StaticSFX:Stop()
			end)
		end
		
		
		
		if Transitions.EpilepsyMode then
			StaticImage.ImageTransparency = 1
			StaticImage.BackgroundColor3 = Color3.new(0, 0, 0)
			StaticImage.BackgroundTransparency = 0
		else
			StaticImage.BackgroundTransparency = 1
			StaticImage.ImageTransparency = 0
		end
		
		
		
		TweenService:Create(StaticImage, TweenInfo.new(FinalDuration), {
			["BackgroundTransparency"] = 1;
			["ImageTransparency"] = 1;
		}):Play()
	end
end

return Transitions