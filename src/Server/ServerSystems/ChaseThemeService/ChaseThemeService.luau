--!strict

local ChaseService = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Network = require(Shared.BaseNetwork)

local ServiceFolder = script.Parent
local CONFIG = require(ServiceFolder.Config)

local ChaseStates : {[Player] : boolean} = {}

function ChaseService:IsSurvivorChased(SurvivorModel : Model) : boolean
	local SurvivorRoot = SurvivorModel:FindFirstChild("HumanoidRootPart")

	if not SurvivorRoot then
		return false
	end

	for _, Executioner in workspace.Players.Executioners:GetChildren() do
		local ExecutionerRoot = Executioner:FindFirstChild("HumanoidRootPart")

		if not ExecutionerRoot then
			continue
		end

		local Distance =(SurvivorRoot.Position - ExecutionerRoot.Position).Magnitude

		if Distance <= CONFIG.CHASE_DISTANCE then
			return true
		end
	end

	return false
end

function ChaseService:Update()
	for _, Survivor in workspace.Players.Survivors:GetChildren() do

		local Player = Players:GetPlayerFromCharacter(Survivor)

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

return ChaseService