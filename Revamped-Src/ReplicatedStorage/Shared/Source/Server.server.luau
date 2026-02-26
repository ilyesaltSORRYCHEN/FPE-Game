local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Libraries = ReplicatedStorage:FindFirstChild("Libraries")

local Initializer = require(script.Parent.Initializer)

Initializer:Initalize()

while not Initializer.Loaded do
	task.wait()
	if Initializer.Loaded then break end
end

workspace:SetAttribute("ServerLoaded", true)