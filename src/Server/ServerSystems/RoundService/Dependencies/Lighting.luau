--!strict

local LightingService = {}


local Terrain = workspace:FindFirstChild("Terrain")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

function LightingService:Apply(Assets : Types.MapData)
	if Assets then
		
		Lighting:ClearAllChildren()
		Terrain:ClearAllChildren()
		
		for _, Asset : Instance in Assets:GetChildren() do
			local NewLightingInstance : Instance = Asset:Clone()
			
			if not Asset:IsA("ModuleScript") then
				if not Asset:IsA("Clouds") then
					NewLightingInstance.Parent = Lighting
				else
					NewLightingInstance.Parent = workspace.Terrain
				end
			else
				for Property : string, Value : any in require(Asset) do
					if Lighting[Property] and Value then
						Lighting[Property] = Value
					end
				end
			end
		end
	end
end

return LightingService