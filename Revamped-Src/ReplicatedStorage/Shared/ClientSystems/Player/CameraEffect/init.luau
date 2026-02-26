--To initialize camera effects and whatnot, having it in a module makes it easier for us to temporarily stop the effects from other scripts.
type EffectNames	   = "Movement Bobbing"
local RunService 	   = game:GetService("RunService")

local Players 		   = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Player 		   = Players.LocalPlayer

local Camera		  = workspace.CurrentCamera


local function lerp(a : number, b : number, r : number) : (number)
	return a + (b - a) * r :: (number);
end;

local camEffects    = script.CameraEffects
local CameraBobbing = require(camEffects.CameraBobbing)
local module = {}

module._activeeffects = {}

function module.Init(_)
	local Connection = CameraBobbing(module._activeeffects, lerp)
	
	Player.CharacterAdded:Connect(function()
		
		if Connection then Connection:Disconnect() end
		Connection = CameraBobbing(module._activeeffects, lerp)
	end)
end

--[[
	
]]
function module.ToggleEffects(Effects : {[EffectNames] : boolean})
	for effectname : EffectNames, Enabled : boolean in Effects do 
		if module._activeeffects[effectname] then 
			module._activeeffects[effectname] = Enabled
		end
	end
	
end

return module
