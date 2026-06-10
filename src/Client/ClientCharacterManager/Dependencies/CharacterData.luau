--!strict

local ReplicatedStorage = game:GetService('ReplicatedStorage')

local Types				= require(ReplicatedStorage.Shared.Types)

local Characters		= ReplicatedStorage.Shared.Characters :: Folder


type ExecutionerData = {
	States : {[any] : Types.State};
};


local CurrentCharacters = {}


for Type, IsEXE in pairs({["Survivor"] = false, ["Executioner"] = true}) do
	CurrentCharacters[Type] = {}
	for _, Character : Folder in Characters:WaitForChild(`{Type}s`):GetChildren() do
		if Character:IsA("Folder") and not Character:GetAttribute("Ignore") then
			CurrentCharacters[Type][Character.Name] = require(Character:WaitForChild(`{Character.Name}.Init`)) :: ExecutionerData
		end
	end
end

return CurrentCharacters