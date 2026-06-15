--!strict

local ChaseService = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Network = require(Shared.BaseNetwork)

local ServiceFolder = script.Parent
local CONFIG = require(ServiceFolder.Config)

local PlayersFolder = workspace.Players

local ChaseStates : PlayerChaseState = {}

function ChaseService:IsSurvivorChased(SurvivorModel : Model) : boolean
	local SurvivorRoot = SurvivorModel:FindFirstChild("HumanoidRootPart") :: BasePart

	if not SurvivorRoot then
		return false
	end

	for _, Executioner in PlayersFolder.Executioners:GetChildren() do
		local ExecutionerRoot = Executioner:FindFirstChild("HumanoidRootPart") :: BasePart

		if not ExecutionerRoot then
			continue
		end

		local Distance = (SurvivorRoot.Position - ExecutionerRoot.Position).Magnitude

		if Distance <= CONFIG.CHASE_DISTANCE then
			return true
		end
	end

	return false
end

function ChaseService:Update()
	for _, Survivor : Model in PlayersFolder.Survivors:GetChildren() do
		local Player = Players:GetPlayerFromCharacter(Survivor) :: Player

		if not Player then
			continue
		end

		local IsChased = self:IsSurvivorChased(Survivor)
		local PreviousState = ChaseStates[Player]

		if PreviousState == IsChased then
			continue
		end

		ChaseStates[Player] = IsChased

		Network.Chase.packets.State.sendTo(IsChased, Player)
	end
end

function ChaseService:Init()
	task.spawn(function()
		while true do
			self:Update()
			task.wait(CONFIG.CHECK_INTERVAL)
		end
	end)
end


type PlayerChaseState = {
	[Player] : boolean
}


return ChaseService