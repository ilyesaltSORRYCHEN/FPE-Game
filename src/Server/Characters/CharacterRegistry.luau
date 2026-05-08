local Types		= require(game.ReplicatedStorage.Shared.Types)
local Exes 		= script.Parent.Executioners
--local Survivors = script.Parent.Survivors

local Characters = {} :: {[Types.CharacterName] : DefaultCharacterData}

for Type, IsEXE in pairs({["Survivors"] = false, ["Executioners"] = true}) do
	for _, Character in pairs(script.Parent[Type]:GetChildren()) do
		if not Character:IsA("ModuleScript") then continue end
		Characters[Character.Name] = require(Character) :: DefaultCharacterData
	end
end

type DefaultCharacterData = {
	---Ok, skin packs are just a table holding references
	---to some folders
	---we'll make use of this in another module in the future 
	Skins : {
		Default : SkinPack
	};
	---Type as in - Survivor or Executioner.
	Type  	  : Types.ChararacterType;
	---The max hp a character can have, can be used for validation.
	MaxHealth : number;
	
	---Humanoid properties.
	BaseSpeed : number;
	BaseJump  : number
};

type SkinPack = {
	Model 	   : Model;
	Animations : Folder;
	Sounds 	   : Folder;
	PetModel   : Model?
};

return Characters
