--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local SharedCharacters = Shared.Characters

local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)
local Types = require(Shared.Types)

local ServerTypes = require(ServerScriptService.Server.Types)

const IS_DEBUG = false

local Characters = {} :: {[Types.CharacterName] : ServerTypes.DefaultCharacter}

for Type, IsEXE in pairs({ ["Survivors"] = false, ["Executioners"] = true }) do
	for _, Character : Folder in (script.Parent :: any)[Type]:GetChildren() do
		local sharedCharFolder = (SharedCharacters :: any)[Type]:FindFirstChild(Character.Name)
		if not sharedCharFolder then
			warn(`Please add a shared folder for {Character.Name}`)
			continue
		end
		if Character:IsA("Folder") and sharedCharFolder then

			local charInit = require((Character :: any)[`{Character.Name}.Init`]) :: ServerTypes.DefaultCharacter
			Characters[Character.Name :: Types.CharacterName] = charInit

			-- Init their respective Fx networks too
			local sharedCharInit = require((sharedCharFolder :: any)[`{Character.Name}.Init`]) :: {GetFxModule: () -> (ModuleScript)}
			if sharedCharInit.GetFxModule then
				local fxModule = sharedCharInit.GetFxModule()
				if typeof(fxModule) == "Instance" then
					local fxObjects = require(sharedCharInit.GetFxModule()) :: any
					FxService.Init(Character.Name, fxObjects)
				else
					print(`.GetFxModule() doesn't return a ModuleScript for {Character.Name}`)
				end
			else
				if IS_DEBUG then
					warn(`No .GetFxModule() method exists for {Character.Name}.Init`)
				end
			end

		end
		
	end

end

return Characters
