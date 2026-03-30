--!strict

local ServerScriptService  = game:GetService('ServerScriptService')
local Server			= ServerScriptService.Server
local ServerTypes		= require(Server.Types)

--[[
	Literally just a function to abstract away character-switching
]]



local CharacterFactory = {}



--[[
	Sets the players' character using a given characterdata
	and then returns the new character.
]]
function CharacterFactory.SetCharacter(Player : Player, Data : ServerTypes.DefaultCharacterData) : (Model)
	local DefaultSkin  = Data.Skins.Default
	local NewCharacter = DefaultSkin.Model:Clone()
	local OldChar	   = Player.Character
	if OldChar then 
		OldChar:Destroy()
	end;
	
	---Set the character, and then send the packet to
	---the client that they successfully switched characters (although this is in characterservice's constructor, not here)
	Player.Character = NewCharacter
	NewCharacter.Parent = workspace
	return NewCharacter :: (Model);
end;



return CharacterFactory
