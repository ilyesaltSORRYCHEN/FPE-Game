--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local Types				= require(ReplicatedStorage.Shared.Types)

local Characters		= ReplicatedStorage.Shared.Characters
local Exes				= Characters.Executioner
type ExecutionerData = {
	States : {[any] : Types.State};
	
};



return {
	--[[
		TODO:
		Maybe we can do
		function CharacterData.SetUpData(CHARACTER_LIST)
			for _, Exe in CHARACTER_LIST do 
				---add them to characterdata hashtable
				
				else 
				---debug info
			end;
		end;
		
	]]
	["Executioner"] = {
		["Kolossos"] = require(Exes.Kolossos["Kolossos.Data"])
	};
}
