local ServerScriptService = game:GetService('ServerScriptService')
local ReplicatedStorage	  = game:GetService('ReplicatedStorage')
local Players			  = game:GetService("Players")
local PhysicsServ		  = game:GetService('PhysicsService')



local PingRemote   = ReplicatedStorage.Shared.Remotes["demo._ping"]
local Server	   = ServerScriptService.Server
local Shared	   = ReplicatedStorage.Shared

local HitboxModule    = require(Shared.Services.HitboxService.HitboxService)
local Ragdoll      	  = require(Shared.Services.Ragdoll.Ragdoll)
local RoundCycle	  = require(ServerScriptService.Server.ServerSystems.RoundCycleService.Init)
RoundCycle.Init(10)
Ragdoll:Start()
require(script.Parent.ServerAbilities.ServerAbilities)

PhysicsServ:RegisterCollisionGroup("Exe")
PhysicsServ:RegisterCollisionGroup("Survivor")



PingRemote.OnServerEvent:Connect(function(Plr : Player)
	PingRemote:FireClient(Plr)
end)

local function SetCollisionGroup(Entity : Model, Group : string)
	for _, Part : BasePart in Entity:GetDescendants() do 
		if Part:IsA("BasePart") then 
			Part.CollisionGroup = Group
		end
	end
end

for _, Model in workspace.Players.Survivors:GetChildren() do 
	if Model:IsA("Model") then 
		SetCollisionGroup(Model, "Survivor")
	end
end

workspace.Players.Executioners.ChildAdded:Connect(function(Exe : Model)
	SetCollisionGroup(Exe, "Exe")
end)

workspace.Players.Survivors.ChildAdded:Connect(function(Surv : Model)
	local Hum : Humanoid = Surv:FindFirstChildWhichIsA("Humanoid")
	if Hum then 
		Hum.BreakJointsOnDeath = false
		Hum.Died:Once(function()
			Ragdoll:Enable(Surv)
		end)
	end;
	SetCollisionGroup(Surv, "Survivor")
end)
PhysicsServ:CollisionGroupSetCollidable("Exe", "Survivor", false)



Players.PlayerAdded:Connect(function(Plr : Player)
	Plr.CharacterAdded:Connect(function(Char)
		
		
		for _ , Basepart : BasePart in Char:GetDescendants() do 
			if not Basepart:IsA("BasePart") then continue end
			if Basepart.Name == "Handle" then 
				Basepart.CanQuery = false
			end
		end
	end)
end)

--Ragdoll.Enable(Ragdoll, workspace["Shadow"])