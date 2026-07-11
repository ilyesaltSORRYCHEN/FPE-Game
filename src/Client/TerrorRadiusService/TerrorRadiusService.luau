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

local LocalPlayer = Players.LocalPlayer :: Player
local Shared = ReplicatedStorage.Shared
local Sounds = Shared.Assets.Sounds

local TerrorMusic: Sound 
local ChaseMusic : Sound ---unfortunately we have to annotate these as Sound even if they can be Sound | nil 
---its better than adding more guard-clauses at lines in the program where the sound WILL exist
local Connection : RBXScriptConnection? = nil

local TERROR_ENTER_DISTANCE = 100
local TERROR_EXIT_DISTANCE = 120
local CHASE_ENTER_DISTANCE = 50
local CHASE_EXIT_DISTANCE = 70
local FADE_SPEED = 2
local CurrentState = "None"

local function moveTowards(current: number, target: number, speed: number, delta: number): (number)
	if current < target then
		return math.min(current + speed * delta, target)
	else
		return math.max(current - speed * delta, target)
	end
end

function TerrorRadiusService:GetNearestExecutionerDistance() : (number?)
	local character = LocalPlayer.Character :: Model
	if not character then
		return nil
	end

	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	if not root then
		return nil
	end

	local closestDistance = math.huge

	for _, executioner in workspace.Players.Executioners:GetChildren() do
		local exeRoot = executioner:FindFirstChild("HumanoidRootPart") :: BasePart

		if not exeRoot then
			continue
		end

		local distance = (root.Position - exeRoot.Position).Magnitude
		closestDistance = math.min(closestDistance, distance)
	end

	if closestDistance == math.huge then
		return nil
	end

	return closestDistance
end

function TerrorRadiusService:SetExecutioner(Name : string)
	if TerrorMusic then
		TerrorMusic:Destroy()
	end;

	if ChaseMusic then
		ChaseMusic:Destroy()
	end;

	local folder = Sounds.Music.ChaseThemes:FindFirstChild(Name) :: Folder
	if not folder then
		return;
	end;
	local firstLife = folder:FindFirstChild("FirstLife") :: Folder
	local terrorRadius = firstLife:FindFirstChild("TerrorRadius") :: Sound
	local chase 	   = firstLife:FindFirstChild("Chase") :: Sound

	TerrorMusic = terrorRadius:Clone()
	TerrorMusic.Parent = SoundService
	TerrorMusic.Looped = true
	TerrorMusic.Volume = 0

	ChaseMusic = chase:Clone()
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
		
		for Music, isTerror in {[TerrorMusic] = true, [ChaseMusic] = false} do
			Music.Volume = moveTowards(
				Music.Volume,
				isTerror and targetTerror or targetChase,
				FADE_SPEED,
				deltaTime
			)
			
			if Music.Volume > 0.01 then
				if not Music.IsPlaying then
					Music:Play()
				end
			else
				Music:Pause()
			end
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