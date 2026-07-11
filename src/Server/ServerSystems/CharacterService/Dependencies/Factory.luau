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
	local NewCharacter = DefaultSkin.Model:Clone() :: Model
	local OldChar	   = Player.Character :: Model
	
	local OldCharPosition = OldChar:GetPivot();
	local AnimSaves = OldChar:FindFirstChild("AnimSaves") :: Instance
	
	if OldChar then 
		OldChar:Destroy()
	end
	
	if AnimSaves then
		AnimSaves:Destroy()
	end
	
	NewCharacter:PivotTo(OldCharPosition)
	
	NewCharacter.Parent = workspace.Players:FindFirstChild(`{Data.Type}s`)
	
	---Set the character, and then send the packet to
	---the client that they successfully switched characters (although this is in characterservice's constructor, not here)
	
	NewCharacter:SetAttribute("Skin", NewCharacter.Name)
	
	NewCharacter.Name = Player.Name
	Player.Character = NewCharacter
	NewCharacter.Parent = workspace.Players:FindFirstChild(`{Data.Type}s`)
	
	NewCharacter:PivotTo(OldCharPosition)
	
	return NewCharacter :: (Model);
end;



return CharacterFactory
