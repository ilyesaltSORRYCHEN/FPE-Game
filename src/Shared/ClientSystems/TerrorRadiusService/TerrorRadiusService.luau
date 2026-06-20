--!strict

--[[
    Service to handle the terror radius of the player
    
    Author: logic
]]

local TerrorRadiusService = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage.Shared
local Sounds = Shared.Assets.Sounds

local TerrorMusic : Sound? = nil
local ChaseMusic : Sound? = nil
local Connection : RBXScriptConnection? = nil

local TERROR_ENTER_DISTANCE = 100
local TERROR_EXIT_DISTANCE = 120
local CHASE_ENTER_DISTANCE = 50
local CHASE_EXIT_DISTANCE = 70
local FADE_SPEED = 2
local CurrentState = "None"

local function moveTowards(current: number, target: number, speed: number, delta: number): number
	if current < target then
		return math.min(current + speed * delta, target)
	else
		return math.max(current - speed * delta, target)
	end
end

function TerrorRadiusService:GetNearestExecutionerDistance()
	local Character = LocalPlayer.Character
	if not Character then
		return nil
	end

	local Root = Character:FindFirstChild("HumanoidRootPart")
	if not Root then
		return nil
	end

	local ClosestDistance = math.huge

	for _, Executioner in workspace.Players.Executioners:GetChildren() do
		local ExeRoot = Executioner:FindFirstChild("HumanoidRootPart")

		if not ExeRoot then
			continue
		end

		local Distance = (Root.Position - ExeRoot.Position).Magnitude
		ClosestDistance = math.min(ClosestDistance, Distance)
	end

	if ClosestDistance == math.huge then
		return nil
	end

	return ClosestDistance
end

function TerrorRadiusService:SetExecutioner(Name : string)
	if TerrorMusic then
		TerrorMusic:Destroy()
	end

	if ChaseMusic then
		ChaseMusic:Destroy()
	end

	local Folder = Sounds.Music.ChaseThemes:FindFirstChild(Name)

	if not Folder then
		return
	end

	TerrorMusic = Folder.FirstLife.TerrorRadius:Clone()
	TerrorMusic.Parent = SoundService
	TerrorMusic.Looped = true
	TerrorMusic.Volume = 0

	ChaseMusic = Folder.FirstLife.Chase:Clone()
	ChaseMusic.Parent = SoundService
	ChaseMusic.Looped = true
	ChaseMusic.Volume = 0
end

function TerrorRadiusService:Start()
	if Connection then
		return
	end

	Connection = RunService.RenderStepped:Connect(function(deltaTime)
		if not TerrorMusic or not ChaseMusic then
			return
		end

		local Distance = self:GetNearestExecutionerDistance()

		if not Distance then
			CurrentState = "None"
		else
			if CurrentState == "Chase" then
				if Distance > CHASE_EXIT_DISTANCE then
					CurrentState = "Terror"
				end

			elseif CurrentState == "Terror" then
				if Distance <= CHASE_ENTER_DISTANCE then
					CurrentState = "Chase"

				elseif Distance > TERROR_EXIT_DISTANCE then
					CurrentState = "None"
				end

			else
				if Distance <= CHASE_ENTER_DISTANCE then
					CurrentState = "Chase"

				elseif Distance <= TERROR_ENTER_DISTANCE then
					CurrentState = "Terror"
				end
			end
		end

		local targetTerror = 0
		local targetChase = 0

		if CurrentState == "Terror" and Distance then
			targetTerror = 1 - math.clamp(
				(Distance - CHASE_EXIT_DISTANCE)
					/
					(TERROR_ENTER_DISTANCE - CHASE_EXIT_DISTANCE),
				0,
				1
			)

		elseif CurrentState == "Chase" and Distance then
			targetChase = 1 - math.clamp(
				(Distance - CHASE_ENTER_DISTANCE)
					/
					CHASE_ENTER_DISTANCE,
				0,
				1
			)
		end

		TerrorMusic.Volume = moveTowards(
			TerrorMusic.Volume,
			targetTerror,
			FADE_SPEED,
			deltaTime
		)

		ChaseMusic.Volume = moveTowards(
			ChaseMusic.Volume,
			targetChase,
			FADE_SPEED,
			deltaTime
		)

		if TerrorMusic.Volume > 0.01 then
			if not TerrorMusic.IsPlaying then
				TerrorMusic:Play()
			end
		else
			TerrorMusic:Pause()
		end

		if ChaseMusic.Volume > 0.01 then
			if not ChaseMusic.IsPlaying then
				ChaseMusic:Play()
			end
		else
			ChaseMusic:Pause()
		end
	end)
end

function TerrorRadiusService:Stop()
	if Connection then
		Connection:Disconnect()
		Connection = nil
	end

	if TerrorMusic or ChaseMusic then
		TerrorMusic:Pause()
		ChaseMusic:Pause()
	end
end

return TerrorRadiusService