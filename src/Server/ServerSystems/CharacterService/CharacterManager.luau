local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local CharacterSystemsManager = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.CharacterSystemsManager)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local ServerTypes = require(ServerScriptService.Server.Types)

const CHARACTER_WORLD = jecs.world()

local activeCharacterInstances = {} :: {[number]: ServerTypes.RuntimeCharacterObject}

local CharacterManager = {
    _activeCharacterInstances = activeCharacterInstances
}

--[[
	Returns the character ecs world
	@return jecs.Worl	
]]
function CharacterManager.GetWorld(): jecs.World
	return CHARACTER_WORLD
end

--[[
	Returns the players' character instance.
	@param Player Player The player.
	@return RuntimeCharacterObject	
]]
function CharacterManager.GetCharacterFromPlayer(Player: Player) : (ServerTypes.RuntimeCharacterObject?)
	return activeCharacterInstances[Player.UserId] :: (ServerTypes.RuntimeCharacterObject?);
end;

--[[
	Returns the character model's character instance.
	@param Player Player The player.
	@return RuntimeCharacterObject	
]]
function CharacterManager.GetCharacterFromCharacterModel(CharacterModel: Model) : (ServerTypes.RuntimeCharacterObject?)
	local plr = Players:GetPlayerFromCharacter(CharacterModel)
	if not plr then return nil end
	return activeCharacterInstances[plr.UserId] :: (ServerTypes.RuntimeCharacterObject?);
end;

function CharacterManager:Init()
	RunService.Heartbeat:Connect(function(dt: number)
		CharacterSystemsManager.Update(CHARACTER_WORLD, dt)
	end)
end

return CharacterManager