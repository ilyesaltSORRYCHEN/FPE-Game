local Initializer = {}
Initializer.__index = Initializer

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage   = game:GetService("ReplicatedStorage")
local RunService 		  = game:GetService("RunService")
local Players			  = game:GetService("Players")

local Shared		= ReplicatedStorage.Shared

local IsClient = RunService:IsClient()
local IsServer = RunService:IsServer()

function Initializer.Initalize(_)
	setmetatable({}, Initializer)

	if IsClient then
		local Player = Players.LocalPlayer
		Initializer.Player = Player
		Initializer.Character = Player.Character or Player.CharacterAdded:Wait()
	end

	Initializer.Libraries = {}
	Initializer.PlayerSystems = {}
	Initializer.CharacterSystems = {}
	Initializer.ServerSystems = {}
	Initializer.ActorComponents = {}
	
	local Assets 		= Shared:FindFirstChild("Assets")
	local Libraries	    = Shared:FindFirstChild("Libraries")
	local ClientSystems = Shared:FindFirstChild("ClientSystems")
	
	local Actors 		= Assets:FindFirstChild("Actors")
	
	local PlayerSystems = ClientSystems:FindFirstChild("Player")
	local CharacterSystems = ClientSystems:FindFirstChild("Character")

	local ServerSystems = IsServer and ServerScriptService:FindFirstChild("ServerSystems", true)

	Initializer:Load(Libraries, "Libraries")
	Initializer:Load(Actors.Components, "ActorComponents")
	
	if IsServer then
		Initializer:Load(ServerSystems, "ServerSystems")
	elseif IsClient then
		Initializer:Load(PlayerSystems, "PlayerSystems")
		Initializer:Load(CharacterSystems, "CharacterSystems")

		Initializer.Player.CharacterAdded:Connect(function()
			Initializer.Character = Initializer.Player.Character
			Initializer:Load(CharacterSystems, "CharacterSystems")
		end)
	end
	
	Initializer.Loaded = true
end

function Initializer:Load(Target, Instruction)
	if Initializer[Instruction] then
		for i, GivenInstruction in pairs(Initializer[Instruction]) do
			if GivenInstruction.Destroy then
				Initializer:Debug(("Removing the %*/%* Module..."):format(Instruction, i))
				GivenInstruction:Destroy()
			end
		end
		
		table.clear(Initializer[Instruction])
		
		local function GatherSystems(SystemFolder)
			for _, System in pairs(SystemFolder:GetChildren()) do
				if not System:GetAttribute("Ignore") then
					if System:IsA("Folder") then
						Initializer:Debug(("Loading Modules in %*/%*..."):format(tostring(System.Parent), tostring(System)))
						
						GatherSystems(System)
						
						Initializer:Debug(("Finished Modules in %*/%*!"):format(tostring(System.Parent), tostring(System)))
					else
						Initializer:Debug(("Requiring %*/%*..."):format(tostring(System.Parent), tostring(System)))
						
						local SystemModule = require(System)
						Initializer[Instruction][System.Name] = SystemModule
						
						Initializer:Debug(("%*/%* Acquired!"):format(tostring(System.Parent), tostring(System)))
					end
				end
			end
		end
		
		GatherSystems(Target)
		
		for i, System in pairs(Initializer[Instruction]) do
			if System.Init then
				Initializer:Debug(("Starting %s..."):format(i))
				local _, Results = pcall(function()
					task.spawn(System.Init)
				end, System)
				
				
				if Results then
					Initializer:Warn(("An error occured while starting Module, %*: \n%*"):format(i, debug.traceback(Results, 1)))
				end
				
				Initializer:Debug(("%s Started!"):format(i))
			end
		end
		
		Initializer:Debug(("Completed Modules in %s"):format(Instruction))
	end
end

function Initializer.Warn(_, ...)
	if script:GetAttribute("Warn") then
		warn(...)
	end
end

function Initializer.Debug(_, ...)
	if script:GetAttribute("Debug") then
		warn(...)
	end
end

return Initializer