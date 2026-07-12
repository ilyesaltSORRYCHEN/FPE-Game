--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared

local PlayersFolder = workspace.Players
local SurvivorsFolder = PlayersFolder.Survivors

local CrimsonXFolder = Shared.Characters.Executioners.CrimsonX
local UtilFolder = Shared.Utilities
const Services = Shared.Services

local CrimsonX_Network = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Network"])
local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)
local AbilityPacketsHandlerServer = require(ServerScriptService.Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local ServerTypes = require(ServerScriptService.Server.Types)
local Utilities = require(UtilFolder.Utilities)

local VFX = CrimsonXFolder.VFX
local Sounds = CrimsonXFolder.Sounds
local Dependencies = CrimsonXFolder.Dependencies

local Voicelines	  = Sounds.Voicelines


local Network = require(Dependencies["CrimsonX.Network"])


local ChaseThemeDistances = {
	Min = 0.5;
	Max = 1.25;
}

local Seek = {}

local AbilityConfig: ServerTypes.AbilityConfig = {
	AbilityName = "Beacons",
	Cooldown = 10,
	Duration = 1
}

function Seek.InitAbility(characterObject: ServerTypes.RuntimeCharacterObject)
	local char = characterObject.Character
	local plr = characterObject.Player

	local function AbilityStart(playerName: string)
		GeneralFx.Sound.PlayFx(char, {
			Sound = Voicelines.MyHands
		}, plr, true)

	end
	
	local function AbilityValidate(playerName: string): boolean
		local target = SurvivorsFolder:FindFirstChild(playerName)
		if not target then return false end
		if not target.PrimaryPart then return false end
		return true
	end

	AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, CrimsonX_Network.packets.AbilityPacket_Seek, AbilityConfig)(AbilityStart, nil, AbilityValidate)
end

-- Network.packets.Seek.listen(function(Speed, Player)
-- 	local Character = Player.Character
	
-- 	if not Character then
-- 		return
-- 	end
	
-- 	local RootPart = Character:FindFirstChild("HumanoidRootPart") :: BasePart
-- 	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	
	
-- 	local ChaseTheme = Sounds.Moveset.Seek.Chase
-- 	ChaseTheme.PlaybackSpeed = 0.5
-- 	ChaseTheme:Play()
	
-- 	local Chaseconnection : RBXScriptConnection
	
	
-- 	local RandomVictim = Utilities:Randomize(workspace.Players.Survivors:GetChildren())
-- 	local VictimRoot = RandomVictim:FindFirstChild("HumanoidRootPart") :: BasePart

-- 	local Config = AI.GetConfig(Character)
-- 	Config.NPC = Character
-- 	Config.AgentInfo.AgentRadius = math.huge
-- 	Config.RestoreDefaults(Config)

-- 	Config.Visualization.Enabled = false
-- 	Config.Visualization.PathColor = Color3.fromRGB(255, 0, 85)
	
-- 	AI.SmartPathfind(Character, RandomVictim, true, "DefaultStart")
	
-- 	Config.Hooks.PathfindingLinkReached = function(GivenCharacter : Instance, Waypoint : PathWaypoint)
-- 		if Waypoint.Label == "Jump" then
-- 			Humanoid.Jump = true
-- 		end
		
-- 		return true
-- 	end;

-- 	task.delay(1, function()
-- 		Config.Tracking.Enabled = true
-- 		Config.Tracking.PredictionMagnitude = 50
-- 		Config.Tracking.DistanceMovedThreshold = 10
-- 	end)
	
-- 	task.delay(12, function()
-- 		ChaseTheme:Stop()
-- 		Chaseconnection:Disconnect()
-- 		Config.Tracking.Enabled = false
-- 		Config.Visualization.Enabled = false
-- 		AI.Stop(Character, false, "DefaultStop")
-- 	end)
	
-- 	Chaseconnection = RunService.Heartbeat:Connect(function()
-- 		local Distance = (RootPart.Position - VictimRoot.Position).Magnitude
-- 		if Distance <= 100 then
-- 			ChaseTheme.PlaybackSpeed = math.clamp(Distance, ChaseThemeDistances.Min, ChaseThemeDistances.Max)
-- 		end
-- 	end)
-- end)

return Seek