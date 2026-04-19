--!strict
local ServerTypes = require(game.ServerScriptService.Server.Types)

local Exes 		= script.Parent.Executioners
---local Survivors = script.Parent.Survivors


local Characters = {
	["Kolossos"] = require(Exes.Kolossos) :: ServerTypes.CharacterData<"Forest" | "Default">;

}


return Characters
