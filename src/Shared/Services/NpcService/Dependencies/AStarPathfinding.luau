--!strict
local RunService = game:GetService('RunService')
local AStar = {}



local HasInitialized = false

---CONSTANTS
const SIZE 		 = 5
const DIRECTIONS = {
	Vector3.xAxis;
	Vector3.zAxis;

	Vector3.xAxis * -1;
	Vector3.zAxis * -1;

	Vector3.zAxis + Vector3.xAxis;

	Vector3.xAxis * -1 + Vector3.zAxis;

	Vector3.xAxis + Vector3.zAxis * -1;
	--Vector3.xAxis + Vector3.zAxis * 1;
	
};


for i, dir in DIRECTIONS do
	DIRECTIONS[i] = dir * SIZE ---Scale the directions w the grid size
end;



---Returns heuristic value of two vectors.
@native local function HeuristicFunction(a : Vector3, b : Vector3) : (number)
	return (math.abs(a.X - b.X) + math.abs(a.Y - b.Y) + math.abs(a.Z - b.Z)) :: (number);
end;

--[[
	Creates a new PFS node.
]]
@native local function createNode(a : Vector3, b : Vector3, gc : number) : (PathfindServiceNode)
	local hc : number = HeuristicFunction(a, b)
	return {
		Position = a;
		Costs = {
			G = gc;
			H = hc; -- placeholder heuristic
			F = gc + hc;
		};
	}
end;

--[[
	Returns whether a given point is traversable.
]]
@native local function NodeIsTraversable(point: Vector3, params : OverlapParams?) : (boolean)
	local collisions = workspace:GetPartBoundsInBox(CFrame.new(point), Vector3.new(SIZE, 0, SIZE), params)

	if collisions[1] then
		return false;
	end;
	return true;
end;


--[[
	Rounds a vector based on a given SIZE constant.
]]
@native local function RoundToNearest(v : Vector3) : (Vector3)
	return Vector3.new(
		math.round(v.X / SIZE) * SIZE,
		math.round(v.Y / SIZE) * SIZE,
		math.round(v.Z / SIZE) * SIZE
	) :: (Vector3);
end;


--[[
	The main Pathfinder function.
	
]]
@native function AStar.FindPath(start : Vector3, target : Vector3, originmodel : Model?) : ({Vector3} | boolean)
	start  = RoundToNearest(start);
	target = RoundToNearest(target);
	
	local	OpenSet   : {PathfindServiceNode} = {createNode(start, target, 0)};
	local	ClosedSet : {[Vector3]  : boolean} = {}
	local   Parents   : {[Vector3] : Vector3} = {}
	local 	Path 	  : {Vector3} | boolean 
	local   Params 	  : OverlapParams? 
	
	if originmodel then 
		Params = OverlapParams.new()
		Params.FilterDescendantsInstances = {originmodel}
	end;
	
	local function RetracePath() : ({Vector3})
		local Path = {}

		local CurrentNode = target

		while CurrentNode ~= start do
			table.insert(Path, 1, CurrentNode)
			CurrentNode = Parents[CurrentNode]
		end;

		return Path;
	end;
	
	---A function to find a node in the open set since we use arrays
	@native local function FindNodeInOpenSet(point: Vector3) : (PathfindServiceNode?)
		for _, node in OpenSet do
			if node.Position == point then
				return node :: PathfindServiceNode;
			end;
		end;
		return nil;
	end;
	local _pathlogicconnection : RBXScriptConnection
	
	_pathlogicconnection = RunService.Heartbeat:ConnectParallel(function()
		if Path ~= nil then 
			return;
		end;
		
		if OpenSet[1] then 

			
			table.sort(OpenSet :: {any}, function(a : any, b : any)
				return (a.Costs.F <= b.Costs.F and a.Costs.H < b.Costs.H)
			end)

			local Node : PathfindServiceNode = table.remove(OpenSet, 1) :: PathfindServiceNode


			for _, direction in DIRECTIONS do
				local Neighbor = Node.Position + direction

				local IsTraversable = NodeIsTraversable(Neighbor, Params)

				if not IsTraversable or ClosedSet[Neighbor] then
					continue;
				end;

				local Distance 		 = (Node.Position - Neighbor).Magnitude
				local CostToNeighbor = Node.Costs.G + Distance
				local NeighborNode	 = FindNodeInOpenSet(Neighbor)

				local NeighborGCost = NeighborNode and NeighborNode.Costs.G or 0 

				if CostToNeighbor < NeighborGCost or not NeighborNode then
					table.insert(OpenSet, createNode(Neighbor, target, CostToNeighbor))
					Parents[Neighbor] = Node.Position
				end;
			end;

			if Node.Position == target then
				Path = RetracePath() :: ({Vector3});
				return;
			end;

			ClosedSet[Node.Position] = true
		else 
			Path = false
			print(`Couldn't find a path to {tostring(target)}.`)
		end;
	end)
	
	repeat task.wait() until Path ~= nil
	return Path;
end;


type AStarPathfinder = {
	---PRIVATE:
	_openSet   : {Vector3};
	_closedSet : {}
	
};

type PathfindServiceNode = {
	Position : Vector3;
	Costs : {
		G : number;
		H : number;
		F : number
	}
	
}




return AStar
