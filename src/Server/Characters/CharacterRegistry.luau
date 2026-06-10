--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local SharedCharacters = Shared.Characters

local Types = require(Shared.Types)

local ServerTypes = require(ServerScriptService.Server.Types)

local Characters = {} :: {[Types.CharacterName] : ServerTypes.DefaultCharacterData}

for Type, IsEXE in pairs({ ["Survivors"] = false, ["Executioners"] = true }) do
	for _, Character : Folder in script.Parent[Type]:GetChildren() do
		if Character:IsA("Folder") and SharedCharacters[Type]:FindFirstChild(Character.Name) then
			Characters[Character.Name] = require(Character[`{Character.Name}.Init`]) :: ServerTypes.DefaultCharacterData
		end
	end
end

return Characters
