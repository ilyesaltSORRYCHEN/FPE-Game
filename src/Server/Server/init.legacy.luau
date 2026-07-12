local Players = game:GetService('Players')
local CollectionService = game:GetService('CollectionService')
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local ModuleLoader		= require(ReplicatedStorage.Shared.ModuleLoader)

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
		for _, v in Asset:GetChildren() do
			if v:IsA("Attachment") or v:IsA("Bone") or v:IsA("PathfindingLink") then continue end
			v:Destroy()
		end
	end
end

ModuleLoader.Load(script)