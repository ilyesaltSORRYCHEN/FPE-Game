local AdminServer = {}

--Services
local Players 			 = game:GetService("Players")
local HttpService 		 = game:GetService("HttpService")
local RunService		 = game:GetService("RunService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")


--Paths to instances.
local Libraries = ReplicatedStorage.Shared:FindFirstChild("Libraries")
local Remotes 	= ReplicatedStorage.Shared:FindFirstChild("Remotes")


--Paths to modules.
local Commands = Libraries:FindFirstChild("Commands")

function AdminServer.Init()
	Remotes.Command.OnServerEvent:Connect(function(_, ModuleName, Player, ...)
		local Command = require(Commands:FindFirstChild(ModuleName))
		if Command.Activate then
			Command:Activate(Players:FindFirstChild(Player), ...)
		end
	end)
end

return AdminServer