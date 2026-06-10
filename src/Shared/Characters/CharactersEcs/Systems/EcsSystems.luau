--!strict

--[[
    Module for ability systems, 
    these should be called on components

    author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared

local CharacterEcs      = script.Parent.Parent
local Components        = require(CharacterEcs.Components.Components)
local jecs              = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local Utilities         = require(Shared.Utilities.Utilities)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)


local EcsAbilitySystems = {
	
};


--[[
	Returns an array of given components.
	@return {jecs.Component}
]]
function EcsAbilitySystems.GetComponents(c1 : ComponentName, c2 : ComponentName, c3 : ComponentName) : ({jecs.Component})
    const COMPONENTS = Components :: {[string] : jecs.Component}
	return {
		COMPONENTS[c1],
		COMPONENTS[c2],
		COMPONENTS[c3]
	};
end;




--[[
    A highlight effect.
	@param character Model Although it's a model, this would work on baseparts or non-character models.
]]
function EcsAbilitySystems.Flash(Character : Model, FlashComponent : Components.FlashComponent)
	FlashComponent.FlashCount 		= FlashComponent.FlashCount 	  or 1
	FlashComponent.WaitBetweenFlash = FlashComponent.WaitBetweenFlash or 1
	FlashComponent.Sound			= FlashComponent.Sound			  or Shared.Assets.Sounds.SFX.Bleep
	local root = Character:FindFirstChild('HumanoidRootPart') :: BasePart

	task.spawn(function()
		for i = 1, FlashComponent.FlashCount :: number do 
			---TODO: I dont like this function, at all.
			Utilities:Flash(Character, {
				Color = {
					Fill    = FlashComponent.Color;
					Outline = FlashComponent.OutlineColor
				};
				Tween = {
					FadeTime = FlashComponent.FlashDuration
				};
				Transparency = {
					Fill    = FlashComponent.Transparency;
					Outline = FlashComponent.OutlineTransparency
				}
			})

			if root then 
				SoundUtilities.PlaySound(root, FlashComponent.Sound :: Sound, true)
			end;
			
			if FlashComponent.SpeedIncreasePerFlash then 
				task.wait(math.clamp(FlashComponent.WaitBetweenFlash :: number - FlashComponent.SpeedIncreasePerFlash, 0.05, math.huge))
			else 
				task.wait(FlashComponent.WaitBetweenFlash)
			end;
		end;
	end)
end;


type ComponentName = Components.ComponentName

return EcsAbilitySystems