local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Types				= require(ReplicatedStorage.Shared.Types)

export type DefaultCharacterData = {
	---Ok, skin packs are just a table holding references
	---to some folders
	---we'll make use of this in another module in the future 
	Skins : {
		Default : SkinPack
	};
	---Type as in - Survivor or Executioner.
	Type  	  : Types.CharacterType;
	---The max hp a character can have, can be used for validation.
	MaxHealth : number;
	---Humanoid properties
	BaseSpeed : number;
	BaseJump  : number
};

export type SkinPack = {
	Model 	   	: Model;
	Animations 	: Folder;
	Sounds 	   	: Folder;
	PetModel	: Model?
};


return 0
