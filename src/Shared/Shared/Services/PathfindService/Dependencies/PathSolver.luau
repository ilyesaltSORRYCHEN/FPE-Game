--!native
--!optimize 2
--!strict
local Octree = require(script.Parent.Octree)

--[[
    Pathfinding Module used to extend PathfindingService to support 3-dimensional pathfinding (such as flying npcs)

    The A* algorithm is used. https://www.datacamp.com/tutorial/a-star-algorithm

    author: memes2
]]

local Solver = {}

const DEBUG = true

local function manhattanDist(v1: Vector3, v2: Vector3): number
	return math.abs(v1.X - v2.X) + math.abs(v1.Y - v2.Y) + math.abs(v1.Z - v2.Z)
end

-- Heuristic function for A*
local function heuristic(nodePos: Vector3, endPos: Vector3)
	return manhattanDist(nodePos, endPos) * 2 -- Weighted A*, this makes the algorithm run much faster for the cost of likely more suboptimal paths
end

-- Used to divide the world into grids
local function getGridPosition(pos: Vector3, resolution: number): Vector3
	return Vector3.new(math.ceil(pos.X/resolution), math.ceil(pos.Y/resolution), math.ceil(pos.Z/resolution))
end

-- Constructing a path in reverse order
local function constructPath(previousMap: {[number]: number}, idToPos: {[number]: Vector3}, finalId: number, nodeSize: number, originalFinalPos: Vector3): {Vector3}

	local path = {} :: {Vector3}
	table.insert(path, originalFinalPos) -- insert the original final position to the path

	local latestId = previousMap[finalId] -- Get the position before the final position

	while true do
		local current = latestId
		latestId = previousMap[current]
		if latestId == nil then break end -- If the previous path of the current one doesn't exist, it means this is the starting point. So we gotta break the loop. I decided to not include the starting position in the path
		table.insert(path, idToPos[latestId] * nodeSize)
	end


	return path
end

local Neighbors = {
	Vector3.new(1, 0, 0),
	Vector3.new(-1, 0, 0),
	Vector3.new(0, 1, 0),
	Vector3.new(0, -1, 0),
	Vector3.new(0, 0, 1),
	Vector3.new(0, 0, -1)
}

local function traversable(nodePos: Vector3, nodeSize: number)
	local query = workspace:GetPartBoundsInRadius(nodePos * nodeSize, nodeSize)
	return #query == 0
end

-- Look up a binary heap to understand
-- Pushes the given node id and node cost to 2 binary heaps which are the id list and cost list with time complexity O(logn)
local function pushNode<T>(idList: {number}, costList: {number}, id: number, cost: number)
	table.insert(idList, id)
	table.insert(costList, cost)
	local i = #costList

	while i ~= 1 do
		local parent = i // 2

		local c1 = costList[i]
		local c2 = costList[parent]

		if c1 < c2 then
			costList[i], costList[parent] = c2, c1
			idList[i], idList[parent] = idList[parent], idList[i]
			i = parent
		else
			break
		end
	end

end

-- Pops and returns the id with the minimum cost with time complexity O(logn)
local function popNode(idList: {number}, costList: {number}): number? -- rn only returns the node id
	if #costList == 0 then return nil end
	local size = #costList

	local top = idList[1]

	costList[1] = costList[size]
	idList[1] = idList[size]

	table.remove(costList, size)
	table.remove(idList, size)
	size -= 1

	local i = 1
	while true do
		local left = i * 2
		local right = left + 1
		local best = i

		if left <= size and costList[left] < costList[best] then
			best = left
		end
		if right <= size and costList[right] < costList[best] then
			best = right
		end
		if best == i then break end

		-- Swap
		costList[i], costList[best] = costList[best], costList[i]
		idList[i], idList[best] = idList[best], idList[i]

		i = best
	end

	return top
end

function Solver.CreateGraph(mapContainer: Instance, graphCenterPos: Vector3, graphSize: Vector3, resolution: number)
	-- graphCenterPos = Vector3.new(math.round(graphCenterPos.X), math.round(graphCenterPos.Y), math.round(graphCenterPos.Z))
	-- graphSize = Vector3.new(math.round(graphSize.X), math.round(graphSize.Y), math.round(graphSize.Z))
	local mapOctree = Octree.new(graphCenterPos, graphSize)
	Octree.InsertParts(mapOctree, mapContainer:QueryDescendants("BasePart") :: {BasePart})
	Octree.VisualizeOctree(mapOctree)
end

-- type Graph = {
--     Size: Vector3,
--     Resolution: number,
--     SpecialNodes: {[number]: number} -- for occupied nodes that can't be traversed and may have other functions eventually
-- }

-- function Solver.CreateGraph(mapContainer: Instance, graphCenterPos: Vector3, graphSize: Vector3, resolution: number): Graph
-- 	graphSize = Vector3.new(math.round(graphSize.X), math.round(graphSize.Y), math.round(graphSize.Z))

-- 	local graphHalfSize = graphSize/2
--     local graphCorner1 = graphCenterPos - graphHalfSize
--     local graphCorner2 = graphCenterPos + graphHalfSize
	
-- 	local specialNodes: {[number]: number} = {}
	
-- 	local nodeFolder = Instance.new("Folder", workspace)

-- 	local nodeParams = OverlapParams.new()
-- 	nodeParams.FilterType = Enum.RaycastFilterType.Include
-- 	nodeParams.FilterDescendantsInstances = {nodeFolder}

-- 	local nodeReference = Instance.new("Part")
-- 	nodeReference.Anchored = true
-- 	nodeReference.CanQuery = false
-- 	nodeReference.Size = Vector3.new(resolution, resolution, resolution)
-- 	nodeReference.Transparency = 1

-- 	local poolId = ObjectPoolService.CreatePool(nodeReference, 100, nil, nodeFolder)

-- 	for _, part: BasePart in mapContainer:QueryDescendants("BasePart") do
-- 		if not part.CanCollide then continue end
-- 		local partPos = part.Position
-- 		local partSize = part.Size
-- 		local partHalfSize = partSize/2

-- 		-- Eventually will be extended to support all common shape types
-- 		if part:IsA("Part") and part.Shape == Enum.PartType.Block then
			
-- 		end

-- 		local partCorner1 = getGridPosition(partPos - partHalfSize, resolution)
-- 		local partCorner2 = getGridPosition(partPos + partHalfSize, resolution)
-- 		for x = partCorner1.X, partCorner2.X do
-- 			for y = partCorner1.Y, partCorner2.Y do
-- 				for z = partCorner1.Z, partCorner2.Z do
-- 					local nodePart = ObjectPoolService.GetObjectFromPool(poolId) :: BasePart
-- 					local nodeGridPos = Vector3.new(x, y, z)
-- 					if DEBUG then
-- 						assertWithinBounds(graphCorner1, graphCorner2, nodeGridPos)
-- 					end
-- 					nodePart.Position = nodeGridPos * resolution
-- 				end
-- 			end
-- 		end
-- 		local query = workspace:GetPartBoundsInBox(part.CFrame, partSize, nodeParams)
-- 		for _, node in query do
-- 			local nodeGridPos = node.Position / resolution - graphCorner1
-- 			local nodeId = nodeGridPos.Z + nodeGridPos.Y * graphSize.Z + nodeGridPos.X * graphSize.Y * graphSize.Z + 1
-- 			specialNodes[nodeId] = -1
-- 		end
-- 		ObjectPoolService.ReturnAllObjectsToPool(poolId)
-- 		task.wait()
-- 	end
-- 	ObjectPoolService.DestroyPool(poolId)
--     return {
--         Size = graphSize,
--         Resolution = resolution,
--         SpecialNodes = specialNodes
--     }
-- end

--[[
	Starts a hitbox once and only detects parts in that single instant
	@method Solve
	@within PathSolver

	@param startPos Vector3 -- The starting position
	@param endPos Vector3 -- The end position
    @param nodeSize number -- This determines the size of the grid. Make sure it closely matches the agent's size

    @returns {Vector3}? -- Will return nil if no path is found. If a path is found, it will return the path in order from last position to the start position, so please iterate in the opposite way.
]]
function Solver.Solve(startPos: Vector3, endPos: Vector3, nodeSize: number): {Vector3}?
	local NodeId = 1 -- unique number identifier for every node

	local originEndPos = endPos -- for a small usecase
	local startId = NodeId
	NodeId += 1
	-- Translate startPos to grind position
	startPos = getGridPosition(startPos, nodeSize)

	-- Translate endPos to grid position
	endPos = getGridPosition(endPos, nodeSize)

	-- Initialize the position to id map
	local posToId: {[Vector3]: number} = {}
	posToId[startPos] = startId

	-- Initialize the id to position map (whenever you assign something to one of the maps, you must assign to the other). It also acts as the openset
	local idToPos: {[number]: Vector3} = {}
	idToPos[startId] = startPos

	local startCost = heuristic(startPos, endPos)

	-- Initialize the position to G cost map, it also acts as the "open set"
	local idToG: {[number]: number} = {}
	idToG[startId] = 0

	-- Initialized the previous Node map (so nodes can point to their origin)
	local previousNode: {[number]: number} = {}

	-- Initialize the closedSet, which contains the nodes where their paths have been fully explored now
	local closedSet: {[number]: boolean} = {}

	local idList: {number} = {startId}
	local costList: {number} = {startCost}

	while idList[1] ~= nil do

		-- Calculate the node with the lowest cost
		local lowestCostNodeId = popNode(idList, costList) :: number

		local lowestGCost = idToG[lowestCostNodeId]
		local lowestCostNodePos = idToPos[lowestCostNodeId]

		-- If this node is our endPos, return the path
		if lowestCostNodePos == endPos then
			return constructPath(previousNode, idToPos, lowestCostNodeId, nodeSize, originEndPos)
		end

		idToG[lowestCostNodeId] = nil
		closedSet[lowestCostNodeId] = true


		for i = 1, 6 do
			local neighborPos = lowestCostNodePos + Neighbors[i]
			local neighborId = posToId[neighborPos]
			if not neighborId then
				neighborId = NodeId
				posToId[neighborPos] = neighborId
				idToPos[neighborId] = neighborPos
				NodeId += 1
			end

			if closedSet[neighborId] then continue end
			if not traversable(neighborPos, nodeSize) then continue end

			local tentativeScore = lowestGCost + manhattanDist(lowestCostNodePos, neighborPos)

			if idToG[neighborId] and tentativeScore >= manhattanDist(startPos, neighborPos) then
				continue
			end

			previousNode[neighborId] = lowestCostNodeId

			local hCost = heuristic(neighborPos, endPos)


			idToG[neighborId] = tentativeScore
			pushNode(idList, costList, neighborId, tentativeScore + hCost)
		end

	end

	return nil
end

return Solver