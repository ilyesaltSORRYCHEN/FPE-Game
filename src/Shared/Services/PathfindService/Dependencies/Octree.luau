--!strict
--!optimize 2
--!native

local Octree = {}

const DEBUG = true

type BoundaryBox = {
	Pos: Vector3,
	Size: Vector3
}

export type Octree = {
	Pos: Vector3,
	Size: number, -- Side length (since it's a cube)
	Resolution: number,
	Depth: number,
	Part: BasePart?,
	Children: {Octree}?
}

local function newOctree(centerPos: Vector3, size: number, resolution: number, depth: number?): Octree
	depth = depth or 0

	return {
		Pos = centerPos,
		Size = size,
		Resolution = resolution,
		Depth = depth,
		Part = nil,
		Children = nil,
	}
end

local Offsets: {Vector3} = {
	Vector3.new(1, 1, 1),
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(-1, 1, 1),
	Vector3.new(-1, -1, 1),
	Vector3.new(-1, 1, -1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, -1, -1)
}

local function getMinSideLength(size: Vector3)
	return math.min(size.X, math.min(size.Y, size.Z))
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

	local query = workspace:GetPartBoundsInBox(CFrame.new(boundayPos), Vector3.new(octree.Size, octree.Size, octree.Size), op)
	if #query == 0 then
		return false -- If the part is out of bounds, then this isn't the proper octree node to insert it in
	end

	if octree.Children == nil then -- (if this is a leaf octree node)
		if not octree.Part or boundarySize <= resolution or boundarySize <= getMinSideLength(part.Size) then
			octree.Part = part
			return true
		end

		-- SUB-DIVIDING LOGIC
		local children: {Octree} = {}
		for i = 1, 8 do
			local offset = Offsets[i]
			local newChild = newOctree(boundayPos + quarterSize * offset, halfSize, resolution, octree.Depth + 1)

			table.insert(children, newChild)
		end

		-- Copy the parent's party array and put them in the proper children (only if the part is bounded by the child)
		octree.Children = children
		for i = 1, 8 do
			if insertPart(children[i], part) then
				break
			end
		end

		octree.Part = nil
	end

	-- Recursively call until we reach the leaf nodes (if we ever reach the recursion limit, we could find a way to manually simulate recursion)
	-- If the program reaches here, octree.Children must exist because the `subdivide` function populates the octree's children, hence the cast
	for _, childOctreeNode in octree.Children :: {Octree} do
		if insertPart(childOctreeNode, part) then -- One of the children should return true (which means the point was successfully inserted)
			return true
		end
	end

	if DEBUG then
		error(`Failed to insert point.`)
	end
	return false -- Should never happen if the program we got is correct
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

local visualColors = {
    Color3.new(1, 0, 0),
    Color3.new(0, 1, 0),
    Color3.new(0, 0, 1),
    Color3.new(1, 1, 0),
    Color3.new(0, 1, 1),
    Color3.new(1, 0.501961, 0.843137),
    Color3.new(1,1,1)
}

local function visualizeOctree(octree: Octree)
	if octree.Children == nil then
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Color = visualColors[octree.Depth % 7 + 1]
		part.Transparency = .5
		part.Position = octree.Pos
		part.Size = Vector3.new(octree.Size, octree.Size, octree.Size)
		part.Parent = workspace
		task.wait()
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
	VisualizeOctree = visualizeOctree
}