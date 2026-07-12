--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptServ  = game:GetService('ServerScriptService')
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared			= ReplicatedStorage.Shared
local Server			= ServerScriptServ.Server
--[[local Packages			= Shared.Packages
local Utilities			= Shared.Utilities]]
local Dependencies		= script.Parent.Dependencies


local SharedCharacters = Shared.Characters

---local CharacterUtils	= require(Dependencies.CharacterServiceUtils)
local CharacterManager = require(script.Parent.CharacterManager)
local Entity = require(ReplicatedStorage.Shared.Packages.Chrono.Shared.Entity)
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local StateMachine = require(ReplicatedStorage.Shared.Packages.StateMachine.StateMachine)
local StateMachineTypes = require(ReplicatedStorage.Shared.Packages.StateMachine.StateMachineTypes)
local MultiplierService = require(ReplicatedStorage.Shared.Services.MultiplierService.MultiplierService)
local CharacterCreator	= require(Dependencies.Factory)

local Types				= require(Shared.Types)
local Network			= require(Shared.BaseNetwork)
local ServerTypes		= require(Server.Types)
local Characters		= require(Server.Characters.CharacterRegistry)
local CharacterConfig	= require(Server.Characters.Config)
local CharacterSystemsManager = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.CharacterSystemsManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local DamageService = require(ServerScriptService.Server.ServerSystems.DamageService.DamageService)
local CharacterService_ServerDefaultStates = require(Dependencies.ServerDefaultStates)

---TODO:local EffectService		= require(Server.ServerSystems.StatusEffectService.EffectService)
---local Bytenet			= require(Packages["ByteNet-Max"].Bytenet)
---local Utilities			= require(Utilities.Utilities)

---Constants
const BLACKLISTED_CHARACTERS = CharacterConfig.BLACKLISTED_CHARACTERS
const INITIAL_STATE  = `Idle`

const CHARACTER_WORLD = CharacterManager.GetWorld()

local CharacterService = {}

CharacterService.__index = CharacterService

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
	
	local ActorClass = Characters[CharacterName] :: ServerTypes.DefaultCharacter
	
	local Data : ServerTypes.DefaultCharacterData = ActorClass.Data or (ActorClass.GetData and ActorClass.GetData()) -- gonna eventually replace this with just ActorClass.GetData()
	assert(Data, `No data field for the actor {CharacterName}`)
	
	local oldCharObj = CharacterManager._activeCharacterInstances[Player.UserId]
	if oldCharObj then
		if oldCharObj.Initializing then
			warn("Cannot create new player until the old one stopped initializing (don't immediately call .new after .new)")
			return nil
		end
		oldCharObj:Destroy()
	end

	local CharacterInstance: ServerTypes.RuntimeCharacterObject = {} :: ServerTypes.RuntimeCharacterObject
	CharacterManager._activeCharacterInstances[Player.UserId] = CharacterInstance

	CharacterInstance.Initializing = true

	--Data:Init
	---Now, lets link the characters
	local newCharacter = CharacterCreator.SetCharacter(Player, Data)
	newCharacter:SetAttribute("Character", CharacterName)
	newCharacter:SetAttribute("Type", Data.Type)

	newCharacter:WaitForChild("HumanoidRootPart", 6) -- Wait for hrp to load
	newCharacter.PrimaryPart = newCharacter:FindFirstChild("HumanoidRootPart") :: BasePart

	-- Construct Janitor
	local Janitor = Janitor.new()

	-- Add chrono player entity
	newCharacter.Archivable = true
	local chronoPlayerEntity = Entity.new("PLAYER", newCharacter, nil, newCharacter:GetPivot())
	Entity.SetNetworkOwner(chronoPlayerEntity, Player)
	
	-- Add the player's damagable component and hurtbox (to be used for lag comepensation)
	local damagableComponent, hurtboxId = DamageService.CreatePlayerDamagableObject(Data.MaxHealth or 100, newCharacter, chronoPlayerEntity)
	local humanoid = newCharacter:FindFirstChild("Humanoid") :: Humanoid

	damagableComponent.OnDamageTaken:Connect(function(damageTaken: number)
		humanoid:TakeDamage(damageTaken)
	end)

	Janitor:Add(damagableComponent)

	-- Add the player's damage source component
	local damageSource = DamageService.CreateDamageSource("CharacterObject", CharacterInstance)
	Janitor:Add(damageSource)

	-- Set some stuff
	CharacterInstance.Player    = Player
	CharacterInstance.Character = newCharacter
	CharacterInstance.CharacterName = CharacterName
	CharacterInstance.Type = Data.Type
	CharacterInstance.Janitor = Janitor
	CharacterInstance.DamagableComponent = damagableComponent
	CharacterInstance.DamageSourceComponent = damageSource

	CharacterInstance._chronoPlayerEntity = chronoPlayerEntity
	CharacterInstance._hurtboxId = hurtboxId

	-- Initialize the actor
	assert(ActorClass, `Actor with the type {Data.Type} and name {CharacterName} does not exist`)
	

	-- initialize the state machine
	local statemachine: StateMachineTypes.StateMachine = StateMachine.new()

	if ActorClass.GetStates then 
		statemachine:CreateStates(ActorClass.GetStates(), INITIAL_STATE)
	else 
		statemachine:CreateStates(CharacterService_ServerDefaultStates.GetStates(statemachine, newCharacter) , INITIAL_STATE)
	end;

	CharacterInstance.StateMachine = statemachine
	
	-- Initialize cooldown table (AbilityName -> Time when ability can be reused)
	local Cooldowns: {[string]: number} = {}

	CharacterInstance.Cooldowns = Cooldowns
	
	-- Initialize actor ecs entity
	local actorEntity
	if ActorClass.InitActor then
		actorEntity = ActorClass.InitActor(CHARACTER_WORLD) :: jecs.Entity

		CHARACTER_WORLD:set(actorEntity, ServerComponents.CharacterObject, CharacterInstance) -- Add extra component for all actors

		CharacterSystemsManager.InitSystems(actorEntity)
	else
		warn(`No actor constructor (.InitActor) exists for {CharacterName}`)
	end

	-- Set the actor ecs entity
	CharacterInstance.ActorEntity = actorEntity

	-- Initialize abilities
	if ActorClass.GetAbilityModules then
		local modules = ActorClass.GetAbilityModules()
		for _, v in modules do
			if not v:IsA("ModuleScript") then continue end;
			print(v)
			local abilityModule = require(v) :: {InitAbility: (ServerTypes.RuntimeCharacterObject) -> ()}
			if typeof(abilityModule) ~= "table" then continue end;
			print(abilityModule)
			
			if abilityModule.InitAbility then
				abilityModule.InitAbility(CharacterInstance)
			else
				warn(`No ability constructor (.InitAbility) exists for {v.Name}`)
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
	
	local Hum : Humanoid = newCharacter:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	
	local Config = require((SharedCharacters :: any)[`{Data.Type}s`][CharacterName].Dependencies[`{CharacterName}.Config`]) :: Types.CharacterConfig
	
	Hum.JumpPower = Config.JUMP_POWER or 70
	Hum:SetAttribute("BaseJump", Config.JUMP_POWER)
	Hum:SetAttribute("BaseSpeed", Config.WALK_SPEED)
	
	-- Start the main loop
	local conn = RunService.Heartbeat:Connect(function(dt: number)
		StateMachine.Update(statemachine)
	end)
	Janitor:Add(conn)

	local self = setmetatable(CharacterInstance, CharacterService) :: (ServerTypes.RuntimeCharacterObject)

	Janitor:Add(Player.CharacterRemoving:Once(function()
		self:Destroy()
	end))

	CharacterInstance.Initializing = false
	return self
end;

--[[
	Destroys the character.
	@within CharacterService
]]
function CharacterService.Destroy(self: ServerTypes.RuntimeCharacterObject)
	if self.Initializing then
		warn("Player cannot be destroyed as they're still being initialized (don't call destroy immediately after new)")
		return
	end
	
	if self._isDestroyed then
		warn(debug.traceback(`Tried to destroy twice`))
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
	
	CharacterManager._activeCharacterInstances[self.Player.UserId] = nil

	if self.Player then
		Network.Character.packets.DestroyClientCharacter.sendTo(nil, self.Player)
	end
end

function CharacterService.SetNetworkOwner(self: ServerTypes.RuntimeCharacterObject, Player: Player?)
	local chronoEntity = self._chronoPlayerEntity
	Entity.SetNetworkOwner(chronoEntity, Player)
end


--[[
	@within CharacterService
	Applies a status effect to a character instance, the argument can also be a player.
	@param Victim Player | RuntimeCharacterObject The victim to give the effect to.
	@param Effect Types.EffectName The effect to apply.
]]
function CharacterService.ApplyEffect(Victim : Player | ServerTypes.RuntimeCharacterObject, Effect : Types.EffectName)


end;

return CharacterService