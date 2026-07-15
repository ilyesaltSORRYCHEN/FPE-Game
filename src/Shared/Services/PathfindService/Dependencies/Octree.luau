--!strict
--!optimize 2
--!native

const DEBUG = true

-- TODO: add a neighbors field
export type Octree = {
	Id: number,
	Pos: Vector3,
	Size: number, -- Side length (since it's a cube)
	Resolution: number,
	Depth: number,
	Part: BasePart?,
	Children: {Octree}?,
	Octant: number, -- Specifies which octant it is in according to the parent (default -1 when no parent)
	Parent: Octree?,
	Neighbors: {Octree}?
}

local NodeId = 0

-- This constructor kinda acts more like a node than a full octree
local function newOctree(centerPos: Vector3, size: number, resolution: number, depth: number?, octant: number?, parent: Octree?): Octree
	local currentId = NodeId -- We could make it just a UUID but for now that's fine
	NodeId += 1

	return {
		Id = currentId,
		Pos = centerPos,
		Size = size,
		Resolution = resolution,
		Depth = depth or 0,
		Part = nil,
		Children = nil,
		Octant = octant or -1,
		Parent = parent,
		Neighbors = nil
	}
end

local function getMinSideLength(size: Vector3)
	return math.min(size.X, math.min(size.Y, size.Z))
end

local function isPointInCubeBoundary(point: Vector3, pos: Vector3, size: number): boolean
	local halfSize = Vector3.new(size, size, size)/2

	local corner1 = pos - halfSize
	local corner2 = pos + halfSize

	local pX = point.X
	local pY = point.Y
	local pZ = point.Z

	return pX >= corner1.X and pY >= corner1.Y and pZ >= corner1.Z and pX <= corner2.X and pY <= corner2.Y and pZ <= corner2.Z
end

local function insertPart(octree: Octree, part: BasePart): boolean -- Returns true if successfully inserted

	local boundayPos = octree.Pos
	local boundarySize = octree.Size
	local halfSize = boundarySize/2
	local quarterSize = boundarySize/4
	local resolution = octree.Resolution

	local op = OverlapParams.new()
	op.FilterDescendantsInstances = {part}
	op.FilterType = Enum.RaycastFilterType.Include

	local query = workspace:GetPartBoundsInBox(CFrame.new(boundayPos), Vector3.new(boundarySize, boundarySize, boundarySize), op)
	if #query == 0 then
		return false -- If the part is out of bounds, then this isn't the proper octree node to insert it in
	end

	if octree.Children == nil then -- (if this is a leaf octree node)
		if boundarySize <= resolution or boundarySize <= getMinSideLength(part.Size) * .5 then
			octree.Part = part
			return true
		end

		-- SUB-DIVIDING LOGIC
		local children: {Octree} = {}
		for i = 0, 7 do
			local x = bit32.band(i, 1) == 1 and 1 or -1
			local y = bit32.band(i, 2) == 2 and 1 or -1
			local z = bit32.band(i, 4) == 4 and 1 or -1 
			local newChild = newOctree(boundayPos + quarterSize * Vector3.new(x, y, z), halfSize, resolution, octree.Depth + 1, i, octree)

			table.insert(children, newChild)
		end

		-- Copy the parent's party array and put them in the proper children (only if the part is bounded by the child)
		octree.Children = children
		if octree.Part then
			for i = 1, 8 do
				insertPart(children[i], octree.Part)
			end
		end
		

		octree.Part = nil
	end

	-- Recursively call until we reach the leaf nodes (if we ever reach the recursion limit, we could find a way to manually simulate recursion)
	-- If the program reaches here, octree.Children must exist because the `subdivide` function populates the octree's children, hence the cast
	local insertionDone = false
	for _, childOctreeNode in octree.Children :: {Octree} do
		if insertPart(childOctreeNode, part) then -- One of the children should return true (which means the point was successfully inserted)
			insertionDone = true
		end
	end

	if DEBUG and not insertionDone then
		print(part)
		error(`Failed to insert part.`)
	end
	return insertionDone -- Should never happen if the program we got is correct
end

local function insertParts(octree: Octree, parts: {BasePart})
	local restTime = 0
	for _, part in parts do
		insertPart(octree, part)
		if restTime == 30 then
			restTime = 0
			task.wait()
		end
		restTime += 1
	end
end

local function getOctreeLeafNodeAt(graph: Octree, point: Vector3): Octree?
	local graphPos = graph.Pos
	local graphSize = graph.Size
	local children = graph.Children

	if children == nil then
		local isPointBounded = isPointInCubeBoundary(point, graphPos, graphSize)
		return isPointBounded and graph or nil
	end

	for i = 1, 8 do
		local child = children[i]
		if isPointInCubeBoundary(point, child.Pos, child.Size) then
			return getOctreeLeafNodeAt(child, point)
		end
	end

	return nil
end

local function populateEmptyLeafNodes(list: {Octree}, graph: Octree)
	if graph.Children == nil then
		if graph.Part == nil then
			table.insert(list, graph)
		end
		return
	end

	for i = 1, 8 do
		local child = graph.Children[i]
		populateEmptyLeafNodes(list, child)
	end
end

-- To get the unoccupied leaf nodes
local function getEmptyLeafNodes(graph: Octree): {Octree}
	local list: {Octree} = {}
	populateEmptyLeafNodes(list, graph)
	return list
end

-- X field corresponds to axis, Y field corresponds to sign
local DirInfo = {
	Vector3.new(0, 1),  -- Positive X
	Vector3.new(0, -1), -- Negative X
	Vector3.new(1, 1),  -- Positive Y
	Vector3.new(1, -1), -- Negative Y
	Vector3.new(2, 1),  -- Positive Z
	Vector3.new(2, -1)  -- Negative Z
}

local function getNeighborBiggerThanOrEqualto(node: Octree, dir: number): Octree?
	local parentNode = node.Parent
	if not parentNode then return nil end

	local octant = node.Octant

	local info = DirInfo[dir]

	local axis = info.X
	local sign = info.Y

	local bit = bit32.band(bit32.rshift(octant, axis), 1) -- Fancy bit manipulation stuff idk

	-- Does the node stay in parent even after moving in the direction?
	local staysInParent: boolean = if sign > 0 then bit == 0 else bit == 1

	if staysInParent then
		local neighborOctantIndex = bit32.bxor(octant, bit32.lshift(1, axis)) + 1
		local neigborOctant = (parentNode.Children :: {Octree})[neighborOctantIndex]
		return neigborOctant
	end

	-- We must find the parent neighbor node first then descend
	local parentNeighborNode = getNeighborBiggerThanOrEqualto(parentNode, dir)
	if parentNeighborNode == nil or parentNeighborNode.Children == nil then -- parentNeighborNode.Children == nil checks if it's a leaf node btw
		return parentNeighborNode -- This can be either nil (when we can't find the parent node) or a neighbor leaf node
	end
	local neighborOctantIndex = bit32.bxor(octant, bit32.lshift(1, axis)) + 1
	return (parentNeighborNode.Children :: {Octree})[neighborOctantIndex]
end

local function collectFaceLeaves(node: Octree, dir: number, neighborsList: {Octree})
	if node == nil then return end
	if node.Children == nil then
		table.insert(neighborsList, node)
		return
	end

	local info = DirInfo[dir]

	local bit = info.Y > 0 and 0 or 1
	for i = 1, 8 do
		if bit32.band(bit32.rshift(i - 1, info.X), 1) == bit then
			collectFaceLeaves(node.Children[i], dir, neighborsList)
		end
	end
	
end

local function getFaceNeighbors(node: Octree, dir: number): {Octree}
	local result: {Octree} = {}
	local neighbor = getNeighborBiggerThanOrEqualto(node, dir)
	if neighbor == nil then return result end

	if neighbor.Children == nil then
		table.insert(result, neighbor)
	else
		collectFaceLeaves(neighbor, dir, result)
	end

	return result
end

local restTime1 = 0
local function assignNodeNeighbors(nodesList: {Octree})
	for _, node in nodesList do
		local neighbors = {}
		for dir = 1, 6 do
			for _, neighbor in getFaceNeighbors(node, dir) do
				if neighbor.Part ~= nil then continue end
				table.insert(neighbors, neighbor)
			end
		end
		if restTime1 == 10000 then
			restTime1 = 0
			task.wait()
		end
		restTime1 += 1
		node.Neighbors = neighbors
	end
end

local restTime2 = 0
local function visualizeOctree(octree: Octree)
	if octree.Children == nil then
		local pos = octree.Pos
		local size = octree.Size
		local halfSize = size/2

		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Transparency = 1
		if octree.Part then
			part.Transparency = 0
			part.Color = Color3.new(1, 0, 0)
		end
		part.Position = pos
		part.Size = Vector3.new(size, size, size)
		part.Parent = workspace

		-- thanks claude
		local corners = {
			Vector3.new(-halfSize, -halfSize, -halfSize), -- 1: left  bottom back
			Vector3.new( halfSize, -halfSize, -halfSize), -- 2: right bottom back
			Vector3.new( halfSize, -halfSize,  halfSize), -- 3: right bottom front
			Vector3.new(-halfSize, -halfSize,  halfSize), -- 4: left  bottom front
			Vector3.new(-halfSize,  halfSize, -halfSize), -- 5: left  top back
			Vector3.new( halfSize,  halfSize, -halfSize), -- 6: right top back
			Vector3.new( halfSize,  halfSize,  halfSize), -- 7: right top front
			Vector3.new(-halfSize,  halfSize,  halfSize), -- 8: left  top front
		}
		local edges = {
			-- bottom face
			corners[1], corners[2],
			corners[2], corners[3],
			corners[3], corners[4],
			corners[4], corners[1],

			-- top face
			corners[5], corners[6],
			corners[6], corners[7],
			corners[7], corners[8],
			corners[8], corners[5],

			-- verticals connecting top and bottom
			corners[1], corners[5],
			corners[2], corners[6],
			corners[3], corners[7],
			corners[4], corners[8],
		}

		local wireframe = Instance.new("WireframeHandleAdornment")
		wireframe.Adornee = part
		wireframe.Color3 = Color3.new(1, 0, 0)
		wireframe:AddLines(edges)
		wireframe.Parent = part
		wireframe.Color3 = Color3.new(0, 0, 1)
		if octree.Neighbors then
			for _, v in octree.Neighbors :: {Octree} do
				wireframe:AddLine(Vector3.new(0, 0, 0), v.Pos - pos)
			end
		end
		

		restTime2 += 1
		if restTime2 == 100 then
			task.wait()
			restTime2 = 0
		end
		return
	end

	for _, child in octree.Children do
		visualizeOctree(child)
	end
end

return {
	new = newOctree,
	InsertPart = insertPart,
	InsertParts = insertParts,
	GetOctreeLeafNodeAt = getOctreeLeafNodeAt,
	GetEmptyLeafNodes = getEmptyLeafNodes,
	AssignNodeNeighbors = assignNodeNeighbors,
	VisualizeOctree = visualizeOctree
}