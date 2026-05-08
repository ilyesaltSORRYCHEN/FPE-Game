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
	for _, Character : Folder in pairs(Characters[Type]:GetChildren()) do
		if Character:IsA("Folder") and not Character:GetAttribute("Ignore") then
			CurrentCharacters[Type][Character.Name] = require(Character[`{Character.Name}.Init`]) :: ExecutionerData
		end
	end
end

return CurrentCharacters
	
	
--[[{
	
		TODO:
		Maybe we can do
		function CharacterData.SetUpData(CHARACTER_LIST)
			for _, Exe in CHARACTER_LIST do 
				---add them to characterdata hashtable
				
				else 
				---debug info
			end;
		end;
		
	
	["Executioner"] = {
		["Kolossos"] = require(Exes.Kolossos["Kolossos.Init"])
	};
	
	
}]]
