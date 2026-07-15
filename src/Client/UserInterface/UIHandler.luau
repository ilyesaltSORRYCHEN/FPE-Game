local Handler = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

local characterTypeColors = {
	Survivor = Color3.fromRGB(110, 150, 255);
	Executioner = Color3.fromRGB(255, 0, 55);
}

Handler.healthColors = {
	Full = Color3.fromRGB(85, 170, 130);
	Low = Color3.fromRGB(255, 50, 50);
}

function Handler:GetCharacterTypeColor(characterType : Types.CharacterType) : Color3
	return characterTypeColors[characterType] or characterTypeColors.Survivor
end

return Handler