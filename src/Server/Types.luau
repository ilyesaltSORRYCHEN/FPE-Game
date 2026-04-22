--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Types				= require(ReplicatedStorage.Shared.Types)

export type CharacterData<SkinNames = "Default"> = {
	---Ok, skin packs are just a table holding references
	---to some folders
	---we'll make use of this in another module in the future 
	Skins : {
		[SkinNames] : SkinPack
	};
	---Type as in - Survivor or Executioner.
	Type  	  : Types.ChararacterType;
	---The max hp a character can have, can be used for validation.
	MaxHealth : number;
	---Humanoid properties
	BaseSpeed : number;
	BaseJump  : number
};

export type DefaultCharacterData = {
	Skins : {
		[string] : SkinPack
	};
	Type : Types.ChararacterType;
	MaxHealth : number;
	BaseSpeed : number;
	BaseJump  : number;
}

export type SkinPack = {
	Model 	   : Model?;
	Animations : Folder?;
	Sounds 	   : Folder?;
	Price 	   : number?;
};

return 0
