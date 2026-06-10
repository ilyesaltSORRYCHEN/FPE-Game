--!strict

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamDependencies = CreamFolder.Dependencies
local CreamModels = CreamFolder.Models

local Network = require(CreamDependencies["Cream.Network"])

-- Network.packets.cheese_init.listen(function(_, Player)
-- 	local CheeseConnection : RBXScriptConnection
-- 	local Character = Player.Character

-- 	if not Character then
-- 		warn("[CREAM] couldn't load Character Model")
-- 		return
-- 	end

-- 	local CheeseModel = CreamModels.Cheese:FindFirstChildOfClass("Model"):Clone() :: Model

-- 	if not CheeseModel then
-- 		return
-- 	end

-- 	local Target = Character.PrimaryPart :: BasePart

-- 	if not Target then
-- 		warn("[CREAM] Cheese target couldn't be initialized")
-- 		return
-- 	end

-- 	CheeseModel.Parent = workspace.Map.Game.Objects
-- 	CheeseModel:PivotTo(Target.CFrame)

-- 	local Offset = CFrame.new(-2, 2, 2)
-- 	local CheesePosition = Target.CFrame * Offset

-- 	--Data.construct(Target, animationTracks) commented

-- 	CheeseConnection = RunService.Heartbeat:Connect(function(Elapsed)
-- 		if not CheeseModel or not Character then
-- 			CheeseConnection:Disconnect()
-- 			return
-- 		end
		
-- 		if not Target then
-- 			warn("[Cream] Can't find cheese target")
-- 		else
-- 			local TargetPosition = Target.CFrame * Offset
-- 			CheesePosition, _ = TweenService:SmoothDamp(CheesePosition, TargetPosition, Vector3.zero, 0.05, nil, Elapsed)
-- 			CheeseModel:PivotTo(CheesePosition)
-- 		end
-- 	end)
-- end)

return 0