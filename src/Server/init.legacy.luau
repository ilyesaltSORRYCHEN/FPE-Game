local Players = game:GetService('Players')
local CollectionService = game:GetService('CollectionService')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local ModuleLoader		= require(ReplicatedStorage.Shared.ModuleLoader)

task.spawn(ModuleLoader.Load, script)

Players.PlayerAdded:Connect(function(NewPlayer)
	local Leaderstats = Instance.new('Folder')
	Leaderstats.Name = 'leaderstats'
	Leaderstats.Parent = NewPlayer
	
	local Chance = Instance.new('IntValue')
	Chance.Name = 'Chance'
	Chance.Parent = Leaderstats
	Chance.Value = 1
end)

for _, Asset : BasePart in CollectionService:GetTagged("Transparent") do
	if Asset:IsA("BasePart") then
		Asset.Transparency = 1
		Asset.CastShadow = false -- I know it's already transparent, but just for good measure
		Asset.CanCollide = false
		Asset.Anchored = true
		Asset:ClearAllChildren()
	end
end