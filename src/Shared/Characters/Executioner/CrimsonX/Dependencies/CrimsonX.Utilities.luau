local Utilities = {}

local PathfindingService = game:GetService("PathfindingService")
local sonic = script.Parent
local humanoid = sonic:GetHumanoid()
local target = workspace.Tails.HumanoidRootPart

function Utilities.moveToTarget()
	local path = PathfindingService:CreatePath()
	path:ComputeAsync(sonic.HumanoidRootPart.Position, target.Position)

	local waypoints = path:GetWaypoints()
	for _, waypoint in pairs(waypoints) do
		humanoid:MoveTo(waypoint.Position)
		humanoid.MoveToFinished:Wait()
	end
end

return Utilities
