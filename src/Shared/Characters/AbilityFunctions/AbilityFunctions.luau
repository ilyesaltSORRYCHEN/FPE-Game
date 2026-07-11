--!strict

--[[
    Module for ability systems, 
    these should be called on components

    author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared

local Characters        = Shared.Characters
local AbilityStructs    = require(Characters.AbilityStructs)
local Utilities         = require(Shared.Utilities.Utilities)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)


local EcsAbilitySystems = {}


--[[
    A highlight effect.
	@param character Model Although it's a model, this would work on baseparts or non-character models.
]]
function EcsAbilitySystems.Flash(character : Model, flashData : AbilityStructs.Flash)
	flashData.FlashCount 		= flashData.FlashCount 	  or 1
	flashData.WaitBetweenFlash = flashData.WaitBetweenFlash or 1
	flashData.Sound			= flashData.Sound			  or Shared.Assets.Sounds.SFX.Bleep
	local root = character:FindFirstChild('HumanoidRootPart') :: BasePart

	task.spawn(function()
		for i = 1, flashData.FlashCount :: number do 
			---TODO: I dont like this function, at all.
			Utilities:Flash(character, {
				Color = {
					Fill    = flashData.Color;
					Outline = flashData.OutlineColor
				};
				Tween = {
					FadeTime = flashData.FlashDuration
				};
				Transparency = {
					Fill    = flashData.Transparency;
					Outline = flashData.OutlineTransparency
				}
			})

			if root then 
				SoundUtilities.PlaySound(root, flashData.Sound :: Sound, true)
			end;
			
			if flashData.SpeedIncreasePerFlash then 
				task.wait(math.clamp(flashData.WaitBetweenFlash :: number - flashData.SpeedIncreasePerFlash, 0.05, math.huge))
			else 
				task.wait(flashData.WaitBetweenFlash)
			end;
		end;
	end)
end;


type ComponentName = AbilityStructs.ComponentName

return EcsAbilitySystems