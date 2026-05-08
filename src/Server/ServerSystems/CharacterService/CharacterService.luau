--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptServ  = game:GetService('ServerScriptService')
local Players			= game:GetService('Players')

local Shared			= ReplicatedStorage.Shared
local Server			= ServerScriptServ.Server
--[[local Packages			= Shared.Packages
local Utilities			= Shared.Utilities]]
local Dependencies		= script.Parent.Dependencies


---local CharacterUtils	= require(Dependencies.CharacterServiceUtils)
local CharacterCreator	= require(Dependencies["CharacterService.Factory"])

local Types				= require(Shared.Types)
local Network			= require(Shared.BaseNetwork)
local ServerTypes		= require(Server.Types)
local Characters		= require(Server.Characters.CharacterRegistry)
local CharacterConfig	= require(Server.Characters.Config)
---TODO:local EffectService		= require(Server.ServerSystems.StatusEffectService.EffectService)
---local Bytenet			= require(Packages["ByteNet-Max"].Bytenet)
---local Utilities			= require(Utilities.Utilities)

---Constants
const BLACKLISTED_CHARACTERS = CharacterConfig.BLACKLISTED_CHARACTERS


local CharacterService = {
	_activecharacterinstances = {
		
	} :: {[number] : RuntimeCharacterObject};
	
}


--[[
	Function used to pull a character data object,
	The solver thinks the Characters table doesn't support dynamic indexing, so we have to
	do this.
]]
local function getCharacter(characters: any, name: keyof<typeof(Characters)>) : (ServerTypes.DefaultCharacterData)
    return characters[name]
end

--[[
	Switches to a different character.
	@within CharacterService
	@param Player Player The player whose character you want to change.
	@param Character Types.CharacterName The name of the character.
	@return RuntimeCharacterObject A SF character instance
]]
function CharacterService.new(Player : Player, CharacterName : Types.CharacterName) : (RuntimeCharacterObject?)
	if BLACKLISTED_CHARACTERS:IsBlacklisted(CharacterName) then 
		---self-explanatory, if this character is currently blacklisted
		---exit the function
		return nil;
	end;
	
	local Data : ServerTypes.DefaultCharacterData = Characters[CharacterName] -- should be the actual survivor/executor object similar to the client. It must include an :init function
	if not Data then
		return nil;
	end;
	
	--Data:Init
	---Now, lets link the characters
	local NewCharacter = CharacterCreator.SetCharacter(Player, Data)

	---TODO: More data can be passed here!
	Network.Character.packets["Switch Approved"].sendTo({
		Name = CharacterName;
		Type = Data.Type;
	} :: Types.ActorInfo, Player)
	--[[
		for skinName in data.Skins do 
		If InventoryService:HasEquipped(player, skinName) then 
			local Model = Data.Skins[skinName]
		end;
		end;
	]]
	
	
	local Hum : Humanoid = NewCharacter:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	
	
	---Actually creating the object.
	local CharacterInstance : RuntimeCharacterObject = {
		Player 	  	  = Player;
		Character 	  = Player.Character :: Model;
		CharacterName = CharacterName;
		Pet			  = if Data.Skins.Default.PetModel then Data.Skins.Default.PetModel:Clone() else nil;
		---Character's type - "Executioner" or "Survivor"
		Type		  = Data.Type;
		---The health of the character, this DOES update whenever damage is taken
		---i guess it can sort of be considered an abstraction over hum.HealthChanged 
		Health		  = Data.MaxHealth;
		---TODO: Add a janitor
		_connections  = {} :: {RBXScriptConnection};
		_now 		  = workspace:GetServerTimeNow()
	};
	
	local Connections : {RBXScriptConnection} = CharacterInstance._connections
	
	---Setting humanoid properties, and 
	---keeping tracks of humanoid health in the object.
	Hum.JumpPower 				  = Data.BaseJump
	Connections[#Connections + 1] = Hum.HealthChanged:Connect(function(NewHealth : number)
		CharacterInstance.Health  = NewHealth
	end)
	
	--[[function CharacterInstance:Destroy()
		
	end;]]
	CharacterService._activecharacterinstances[Player.UserId] = CharacterInstance
	

	
	return CharacterInstance :: (RuntimeCharacterObject)
end;

--[[
	@within CharacterService
	Applies a status effect to a character instance, the argument can also be a player.
	@param Victim Player | RuntimeCharacterObject The victim to give the effect to.
	@param Effect Types.EffectName The effect to apply.
]]
function CharacterService.ApplyEffect(Victim : Player | RuntimeCharacterObject, Effect : Types.EffectName)


end;


--[[
	Returns the players' character instance.
	@param Player Player The player.
	@return RuntimeCharacterObject	
]]
function CharacterService:GetCharacterFromPlayer(Player: Player) : (RuntimeCharacterObject?)
	return self._activecharacterinstances[Player.UserId] :: (RuntimeCharacterObject?);
end;



--[[
	Returns the character's player.
	@param Player RuntimeCharacterObject The Character.
	@return RuntimeCharacterObject	
]]
function CharacterService:GetPlayerFromCharacter(Character: RuntimeCharacterObject) : (RuntimeCharacterObject?)
	return self._activecharacterinstances[Players:GetPlayerFromCharacter(Character.Character)] :: (RuntimeCharacterObject?);
end;





type RuntimeCharacterObject = {
	---PUBLIC: 
	Player 	  : Player;
	Character : Model;
	CharacterName : Types.CharacterName;
	Pet			  : Model?;
	Type 	 	  : Types.ChararacterType;
	Health 		  : number;
	---PRIVATE: 
	_connections  : {RBXScriptConnection};
	_now 		  : number
};

type CharacterService = typeof(CharacterService)


return CharacterService
