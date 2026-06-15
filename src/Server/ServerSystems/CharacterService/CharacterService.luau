--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptServ  = game:GetService('ServerScriptService')
local Players			= game:GetService('Players')
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared			= ReplicatedStorage.Shared
local Server			= ServerScriptServ.Server
--[[local Packages			= Shared.Packages
local Utilities			= Shared.Utilities]]
local Dependencies		= script.Parent.Dependencies


local SharedCharacters = Shared.Characters

require(ReplicatedStorage.Shared.Utilities.GeneralFx)

---local CharacterUtils	= require(Dependencies.CharacterServiceUtils)
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Entity = require(ReplicatedStorage.Shared.Packages.Chrono.Shared.Entity)
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local StateMachine = require(ReplicatedStorage.Shared.Packages.StateMachine.StateMachine)
local StateMachineTypes = require(ReplicatedStorage.Shared.Packages.StateMachine.Components.Types)
local CharacterCreator	= require(Dependencies.Factory)

local Types				= require(Shared.Types)
local Network			= require(Shared.BaseNetwork)
local ServerTypes		= require(Server.Types)
local Characters		= require(Server.Characters.CharacterRegistry)
local CharacterConfig	= require(Server.Characters.Config)
local CharacterSystemsManager = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.CharacterSystemsManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local HurtboxService = require(ServerScriptService.Server.ServerSystems.HurtboxService.HurtboxService)
local CharacterService_ServerDefaultStates = require(Dependencies.ServerDefaultStates)

---TODO:local EffectService		= require(Server.ServerSystems.StatusEffectService.EffectService)
---local Bytenet			= require(Packages["ByteNet-Max"].Bytenet)
---local Utilities			= require(Utilities.Utilities)

---Constants
const BLACKLISTED_CHARACTERS = CharacterConfig.BLACKLISTED_CHARACTERS
const INITIAL_STATE  = `Idle`
const CHARACTER_WORLD = jecs.world()

local CharacterService = {
	_activecharacterinstances = {
		
	} :: {[number] : ServerTypes.RuntimeCharacterObject};
	
}

CharacterService.__index = CharacterService

--[[
	Function used to pull a character data object,
	The solver thinks the Characters table doesn't support dynamic indexing, so we have to
	do this.
]]
local function getCharacter(characters: any, name: keyof<typeof(Characters)>) : {[any] : any, init: (jecs.World) -> (jecs.Entity), GetStates: () -> ({StateMachineTypes.State}), GetData: () -> (ServerTypes.DefaultCharacterData), GetAbilityModules: () -> ({ModuleScript})}
    return characters[name]
end

--[[
	Switches to a different character.
	@within CharacterService
	@param Player Player The player whose character you want to change.
	@param Character Types.CharacterName The name of the character.
	@return RuntimeCharacterObject A SF character instance
]]
function CharacterService.new(Player : Player, CharacterName : Types.CharacterName) : (ServerTypes.RuntimeCharacterObject?)
	if BLACKLISTED_CHARACTERS:IsBlacklisted(CharacterName) then 
		---self-explanatory, if this character is currently blacklisted
		---exit the function
		return nil;
	end;
	
	if CharacterService._activecharacterinstances[Player.UserId] then
		CharacterService.Destroy(CharacterService._activecharacterinstances[Player.UserId])
		CharacterService._activecharacterinstances[Player.UserId] = nil
	end
	
	local ActorClass = getCharacter(Characters, CharacterName)
	
	local Data : ServerTypes.DefaultCharacterData = ActorClass.Data or (ActorClass.GetData and ActorClass.GetData()) -- gonna eventually replace this with just ActorClass.GetData()
	assert(Data, `No data field for the actor {CharacterName}`)
	local CharacterInstance: ServerTypes.RuntimeCharacterObject = {} :: ServerTypes.RuntimeCharacterObject

	--Data:Init
	---Now, lets link the characters
	local NewCharacter = CharacterCreator.SetCharacter(Player, Data)
	NewCharacter:SetAttribute("Character", CharacterName)
	NewCharacter:SetAttribute("Type", Data.Type)

	-- Add chrono player entity
	NewCharacter.Archivable = true
	if not NewCharacter.PrimaryPart then
		NewCharacter.PrimaryPart = NewCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
	end

	local ChronoPlayerEntity = Entity.new("PLAYER", NewCharacter, nil, NewCharacter:GetPivot())
	Entity.SetNetworkOwner(ChronoPlayerEntity, Player)
	
	-- Add the player's hurtbox (to be used for lag comepensation)
	HurtboxService:AddPlayerHurtbox(NewCharacter, ChronoPlayerEntity)

	-- Construct Janitor
	local Janitor = Janitor.new()

	-- Set some stuff
	CharacterInstance.Player    = Player
	CharacterInstance.Character = NewCharacter
	CharacterInstance.CharacterName = CharacterName
	CharacterInstance.Type = Data.Type
	CharacterInstance.Multipliers = NewCharacter:FindFirstChild("Multipliers") :: Folder
	CharacterInstance.Janitor = Janitor
	CharacterInstance._chronoPlayerEntity = ChronoPlayerEntity

	-- Initialize the actor
	assert(ActorClass, `Actor with the type {Data.Type} and name {CharacterName} does not exist`)
	

	-- Initliaze the state machine
	local Statemachine: StateMachineTypes.StateMachine = StateMachine.new()
	
	if ActorClass.GetStates then 
		Statemachine:CreateStates(ActorClass.GetStates(), INITIAL_STATE)
	else 
		Statemachine:CreateStates(CharacterService_ServerDefaultStates.GetStates(Statemachine, NewCharacter) , INITIAL_STATE)
	end;

	CharacterInstance.StateMachine = Statemachine
	
	-- Initialize cooldown table (AbilityName -> Time when ability can be reused)
	local Cooldowns: {[string]: number} = {}

	CharacterInstance.Cooldowns = Cooldowns
	
	-- Initialize actor ecs entity
	local actorEntity
	if ActorClass.init then
		actorEntity = ActorClass.init(CHARACTER_WORLD) :: jecs.Entity

		CHARACTER_WORLD:set(actorEntity, ServerComponents.CharacterObject, CharacterInstance) -- Add extra component for all actors

		CharacterSystemsManager.Init(CHARACTER_WORLD, actorEntity)
	else
		warn(`No actor constructor (.init) exists for {CharacterName}`)
	end

	-- Set the actor ecs entity
	CharacterInstance.ActorEntity = actorEntity

	-- Initialize abilities
	if ActorClass.GetAbilityModules then
		local modules = ActorClass.GetAbilityModules()
		for _, v in modules do
			if not v:IsA("ModuleScript") then continue end;

			local abilityModule = require(v) :: {init: (ServerTypes.RuntimeCharacterObject) -> ()}
			if typeof(abilityModule) ~= "table" then continue end;
			
			if abilityModule.init then
				abilityModule.init(CharacterInstance)
			else
				warn(`No ability constructor (.init) exists for {abilityModule.Name}`)
			end
		end
	else
		warn(`No .GetAbilityModules method exists for {CharacterName}. (Please create the function in the init script and returns the children of the ability modules folder)`)
	end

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
	
	local Config = require(SharedCharacters[`{Data.Type}s`][CharacterName].Dependencies[`{CharacterName}.Config`]) :: Types.CharacterConfig
	
	Hum.JumpPower = Config.JUMP_POWER or 70
	Hum:SetAttribute("BaseJump", Config.JUMP_POWER)
	Hum:SetAttribute("BaseSpeed", Config.WALK_SPEED)
	
	-- Start the main loop
	Janitor:Add(RunService.Heartbeat:Connect(function(dt: number)
		(StateMachine :: StateMachineTypes.StateMachine):Update()
	end))

	CharacterService._activecharacterinstances[Player.UserId] = CharacterInstance

	local self = setmetatable(CharacterInstance, CharacterService) :: (ServerTypes.RuntimeCharacterObject)

	Player.CharacterRemoving:Once(function()
		if self._isDestroyed then return end
		self:Destroy()
	end)

	return self
end;

--[[
	Destroys the character.
	@within CharacterService
]]
function CharacterService.Destroy(self: ServerTypes.RuntimeCharacterObject)
	if self._isDestroyed then
		warn("Tried to destroy 2 times")
		return
	end
	self._isDestroyed = true
	self.Janitor:Destroy()
	if self.ActorEntity then
		CHARACTER_WORLD:delete(self.ActorEntity)
	end

	if self._chronoPlayerEntity then
		Entity.Destroy(self._chronoPlayerEntity)
	end
end

function CharacterService.SetNetworkOwner(self: ServerTypes.RuntimeCharacterObject, Player: Player?)
	local chronoEntity = self._chronoPlayerEntity
	Entity.SetNetworkOwner(chronoEntity, Player)
end

function CharacterService.GetWorld(): jecs.World
	return CHARACTER_WORLD
end

--[[
	@within CharacterService
	Applies a status effect to a character instance, the argument can also be a player.
	@param Victim Player | RuntimeCharacterObject The victim to give the effect to.
	@param Effect Types.EffectName The effect to apply.
]]
function CharacterService.ApplyEffect(Victim : Player | ServerTypes.RuntimeCharacterObject, Effect : Types.EffectName)


end;


--[[
	Returns the players' character instance.
	@param Player Player The player.
	@return RuntimeCharacterObject	
]]
function CharacterService:GetCharacterFromPlayer(Player: Player) : (ServerTypes.RuntimeCharacterObject?)
	return self._activecharacterinstances[Player.UserId] :: (ServerTypes.RuntimeCharacterObject?);
end;


--[[
	Returns the character model's character instance.
	@param Player Player The player.
	@return RuntimeCharacterObject	
]]
function CharacterService:GetCharacterFromCharacterModel(CharacterModel: Model) : (ServerTypes.RuntimeCharacterObject?)
	local plr = Players:GetPlayerFromCharacter(CharacterModel)
	if not plr then return nil end
	return self._activecharacterinstances[plr.UserId] :: (ServerTypes.RuntimeCharacterObject?);
end;

--[[
	Returns the character's player.
	@param Player RuntimeCharacterObject The Character.
	@return RuntimeCharacterObject	
]]
function CharacterService:GetPlayerFromCharacter(Character: ServerTypes.RuntimeCharacterObject) : (ServerTypes.RuntimeCharacterObject?)
	return self._activecharacterinstances[Players:GetPlayerFromCharacter(Character.Character)] :: (ServerTypes.RuntimeCharacterObject?);
end;

function CharacterService:Init()
	RunService.Heartbeat:Connect(function(dt: number)
		CharacterSystemsManager.Update(CHARACTER_WORLD, dt)
	end)
end

export type CharacterService = typeof(CharacterService)


return CharacterService