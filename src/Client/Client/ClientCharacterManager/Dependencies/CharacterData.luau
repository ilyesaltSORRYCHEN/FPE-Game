--!strict

local ReplicatedStorage = game:GetService('ReplicatedStorage')

local FxService = require(ReplicatedStorage.Shared.Services.FxService.FxService)
local Types				= require(ReplicatedStorage.Shared.Types)

local Characters		= ReplicatedStorage.Shared.Characters :: Folder


type ExecutionerData = {
	States : {[any] : Types.State};
};


local CurrentCharacters = {}

const IS_DEBUG = false

for Type, IsEXE in pairs({["Survivor"] = false, ["Executioner"] = true}) do
	CurrentCharacters[Type] = {}
	for _, Character : Folder in Characters:WaitForChild(`{Type}s`):GetChildren() do
		if Character:IsA("Folder") and not Character:GetAttribute("Ignore") then
			local charInit = require(Character:WaitForChild(`{Character.Name}.Init`)) :: {GetFxModule: () -> (ModuleScript)}
			CurrentCharacters[Type][Character.Name] = charInit
			
			if charInit.GetFxModule then
				local fxModule = charInit.GetFxModule()
				if typeof(fxModule) == "Instance" then
					local fxObjects = require(charInit.GetFxModule()) :: any
					FxService.Init(Character.Name, fxObjects)
				else
					print(`.GetFxModule() doesn't return a ModuleScript for {Character.Name} on the client`)
				end
			else
				if IS_DEBUG then
					warn(`No .GetFxModule() method exists for {Character.Name}.Init on the client`)
				end
			end
			
		end
	end
end

return CurrentCharacters