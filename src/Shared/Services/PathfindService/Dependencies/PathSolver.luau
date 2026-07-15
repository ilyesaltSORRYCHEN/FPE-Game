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
local function constructPath(previousMap: {[number]: number}, idToNode: {[number]: Octree.Octree}, finalId: number, originalFinalPos: Vector3): {Vector3}

	local path = {} :: {Vector3}
	table.insert(path, originalFinalPos) -- insert the original final position to the path

	local latestId = previousMap[finalId] -- Get the position before the final position

	while true do
		local current = latestId
		latestId = previousMap[current]
		if latestId == nil then break end -- If the previous path of the current one doesn't exist, it means this is the starting point. So we gotta break the loop. I decided to not include the starting position in the path
		table.insert(path, idToNode[latestId].Pos)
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


function Solver.CreateGraph(mapContainer: Instance, graphCenterPos: Vector3, graphSideLength: number, resolution: number): Octree.Octree
	local mapOctree = Octree.new(graphCenterPos, graphSideLength, resolution)
	Octree.InsertParts(mapOctree, mapContainer:QueryDescendants("BasePart") :: {BasePart})
	local nodesList = Octree.GetEmptyLeafNodes(mapOctree)
	Octree.AssignNodeNeighbors(nodesList)
	return mapOctree
end


--[[
	Starts a hitbox once and only detects parts in that single instant
	@method Solve
	@within PathSolver

	@param graph Octree -- The graph of the map used to identify occupied spaces
	@param startPos Vector3 -- The starting position
	@param endPos Vector3 -- The end position

    @returns {Vector3}? -- Will return nil if no path is found. If a path is found, it will return the path in order from last position to the start position, so please iterate in the opposite way.
]]
function Solver.Solve(mapGraph: Octree.Octree, startPos: Vector3, endPos: Vector3): {Vector3}?

	local originEndPos = endPos -- for a small usecase

	local startNode = Octree.GetOctreeLeafNodeAt(mapGraph, startPos) :: Octree.Octree
	if DEBUG then
		if not startNode then
			warn(`Starting position outside graph`)
			return nil
		end
	end

	local startId = startNode.Id

	local endNode = Octree.GetOctreeLeafNodeAt(mapGraph, endPos) :: Octree.Octree

	if DEBUG then
		if not endNode then
			warn(`Starting position outside graph`)
			return nil
		end
	end

	-- Initialize the id to position map (whenever you assign something to one of the maps, you must assign to the other). It also acts as the openset
	local idToNode: {[number]: Octree.Octree} = {}
	idToNode[startId] = startNode

	local startCost = heuristic(startPos, endPos)

	-- Initialize the position to G cost map, it also acts as the "open set"
	local idToG: {[number]: number} = {}
	idToG[startId] = 0

	-- Initialized the previous Node map (so nodes can point to their origin)
	local previousNode: {[number]: number} = {}

	-- Initialize the closedSet, which contains the nodes where their paths have been fully explored now
	local closedSet: {[number]: boolean} = {}
	
	-- Initialize the open set, which contains the nodes where their paths are yet to be explored
	local openSet: {[number]: boolean} = {}
	
	local idList: {number} = {startId}
	local costList: {number} = {startCost}

	while idList[1] ~= nil do

		-- Calculate the node with the lowest cost
		local lowestCostNodeId = popNode(idList, costList) :: number
		
		local lowestCostNode = idToNode[lowestCostNodeId]

		local lowestGCost = idToG[lowestCostNodeId]
		local lowestCostNodePos = lowestCostNode.Pos

		-- If this node is our endPos, return the path
		if lowestCostNodeId == endNode.Id then
			return constructPath(previousNode, idToNode, lowestCostNodeId, originEndPos)
		end

		openSet[lowestCostNodeId] = nil
		closedSet[lowestCostNodeId] = true

		-- lowestCostNode is a leaf node so it must have a neighbor assigned if Solver.CreateGraph was the function used to create the graph
		for _, neighborNode in lowestCostNode.Neighbors :: {Octree.Octree} do -- Iterate the unoccupied neighbors
			local neighborId = neighborNode.Id
			if closedSet[neighborId] then continue end

			local neighborPos = neighborNode.Pos

			local tentativeScore = lowestGCost + manhattanDist(lowestCostNodePos, neighborPos)
			
			if not openSet[neighborId] then
				openSet[neighborId] = true
			elseif tentativeScore >= manhattanDist(startPos, neighborPos) then
				continue
			end

			previousNode[neighborId] = lowestCostNodeId

			local hCost = heuristic(neighborPos, endPos)


			idToG[neighborId] = tentativeScore
			idToNode[neighborId] = neighborNode
			pushNode(idList, costList, neighborId, tentativeScore + hCost)
		end

	end

	return nil
end

return Solver