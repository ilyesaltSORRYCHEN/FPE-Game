local Types		= require(game.ReplicatedStorage.Shared.Types)
local Exes 		= script.Parent.Executioners
local Survivors = script.Parent.Survivors


local Characters = {
	["Kolossos"] = require(Exes.Kolossos)

} :: {[Types.CharacterName] : DefaultCharacterData}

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
	Sounds 	   : Folder
};

return Characters
