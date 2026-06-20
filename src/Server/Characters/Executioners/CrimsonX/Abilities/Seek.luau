--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local CrimsonXFolder = Shared.Characters.Executioners.CrimsonX
local UtilFolder = Shared.Utilities
const Services = Shared.Services

local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)

local VFX = CrimsonXFolder.VFX
local Sounds = CrimsonXFolder.Sounds
local Dependencies = CrimsonXFolder.Dependencies

local AI = require(Services.PathfindingService.AI)

local Network = require(Dependencies["CrimsonX.Network"])


local PathfindingLinks = {}
local ChaseThemeDistances = {
	Min = 0.5;
	Max = 1.25;
}


Network.packets.Seek.listen(function(Speed, Player)
	local Character = Player.Character
	
	if not Character then
		return
	end
	
	local RootPart = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	--local SeekMultiplier = Utilities:NewMultiplier(Character, "Speed", "Seek", 0)
	
	-- TweenService:Create(SeekMultiplier, TweenInfo.new(12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
	-- 	["Value"] = Speed;
	-- }):Play() -- memes tagged
	
	
	local ChaseTheme = Sounds.Moveset.Seek.Chase
	ChaseTheme.PlaybackSpeed = 0.5
	ChaseTheme:Play()
	
	local Chaseconnection : RBXScriptConnection
	
	
	local RandomVictim = Utilities:Randomize(workspace.Players.Survivors:GetChildren())
	local VictimRoot = RandomVictim:FindFirstChild("HumanoidRootPart") :: BasePart

	local Config = AI.GetConfig(Character)
	Config.NPC = Character
	Config.AgentInfo.AgentRadius = math.huge
	Config.RestoreDefaults(Config)

	Config.Visualization.Enabled = false
	Config.Visualization.PathColor = Color3.fromRGB(255, 0, 85)
	
	AI.SmartPathfind(Character, RandomVictim, true, "DefaultStart")
	
	Config.Hooks.PathfindingLinkReached = function(GivenCharacter : Instance, Waypoint : PathWaypoint)
		if Waypoint.Label == "Jump" then
			Humanoid.Jump = true
		end
		
		return true
	end;

	task.delay(1, function()
		Config.Tracking.Enabled = true
		Config.Tracking.PredictionMagnitude = 50
		Config.Tracking.DistanceMovedThreshold = 10
	end)
	
	task.delay(12, function()
		ChaseTheme:Stop()
		SeekMultiplier:Destroy()
		Chaseconnection:Disconnect()
		Config.Tracking.Enabled = false
		Config.Visualization.Enabled = false
		AI.Stop(Character, false, "DefaultStop")
	end)
	
	Chaseconnection = RunService.Heartbeat:Connect(function()
		local Distance = (RootPart.Position - VictimRoot.Position).Magnitude
		if Distance <= 100 then
			ChaseTheme.PlaybackSpeed = math.clamp(Distance, ChaseThemeDistances.Min, ChaseThemeDistances.Max)
		end
	end)
end)




return 0