local ServerScriptService = game:GetService('ServerScriptService')
local ReplicatedStorage	  = game:GetService('ReplicatedStorage') :: any
local Players			  = game:GetService("Players")
local PhysicsServ		  = game:GetService('PhysicsService')

local Server	   = ServerScriptService.Server :: any

local HitboxModule = require(Server.Modules.HitboxModule.HitboxService)
local MapHandler   = require(Server.ServerSystems.InGame.Dependencies.MapHandler)
local Ragdoll      = require(ReplicatedStorage.Shared.Services.Ragdoll.Ragdoll)

Ragdoll:Start()
require(script.Parent.ServerAbilities.ServerAbilities)

PhysicsServ:RegisterCollisionGroup("Exe")
PhysicsServ:RegisterCollisionGroup("Survivor")
PhysicsServ:CollisionGroupSetCollidable("Exe", "Survivor", false)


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
	SetCollisionGroup(Surv, "Survivor")
end)


--NOT PERFECT TESTING.

MapHandler.SetLighting("Not Perfect")
MapHandler.SetOst("Not Perfect")

local Spawns = workspace.MAP["Not Perfect Spawns"]
local SpawnArray = Spawns:GetChildren()
local function GetRandomSpawn() : (CFrame)
	return SpawnArray[math.random(1, #SpawnArray)].CFrame :: (CFrame);
end;

Players.PlayerAdded:Connect(function(Plr : Player)
	Plr.CharacterAdded:Connect(function(Char)
		local Root  = Char:WaitForChild("HumanoidRootPart") :: BasePart
		Root.CFrame = GetRandomSpawn() * CFrame.new(0, 6, 0)
		
		for _ , Basepart : BasePart in Char:GetDescendants() do 
			if not Basepart:IsA("BasePart") then continue end
			if Basepart.Name == "Handle" then 
				Basepart.CanQuery = false
			end
		end
	end)
end)

--Ragdoll.Enable(Ragdoll, workspace["Shadow"])