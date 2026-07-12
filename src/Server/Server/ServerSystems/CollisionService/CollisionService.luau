--!strict
local PhysicsService = game:GetService('PhysicsService')

local Dependencies	 = script.Parent
local Config		 = require(Dependencies.Config)

local function forEach<K, V>(hashTable : {[K] : V}, forEachHandler : forEachHandler<K, V>) : ()
	assert(forEachHandler and hashTable, `Invalid args;`)
	
	for key : K, value : V in hashTable do
		forEachHandler(value, key);
	end;
end;


local CollisionService = {
	
	Groups = {
		[Config.EXE_COLLISIONGROUP_NAME] = {
			Folder 		= workspace.Players.Executioners;
			CantCollide = "Survivor"
		};
		[Config.SURVIVOR_COLLISIONGROUP_NAME] = {
			Folder 		= workspace.Players.Survivors;
			CantCollide = "Executioner"
		};
	} :: {[CharacterType] : CollisionGroupInfo};
	
};

--[[
	Initializes CollisionService.
]]
function CollisionService:Init()
	forEach(Config :: any, function(groupName : CharacterType)
		local GroupInfo 			  = CollisionService.Groups[groupName]
		local CollisionGroupBlacklist = GroupInfo and GroupInfo.CantCollide
		PhysicsService:RegisterCollisionGroup(groupName)
		
		if GroupInfo then 
			PhysicsService:CollisionGroupSetCollidable(groupName, GroupInfo.CantCollide, false)
			
			---Setting all the parts in the group object's folder's collision groups to the 
			---group object's name
			for _, Part : BasePart in GroupInfo.Folder:GetDescendants() do 
				if Part:IsA("BasePart") then 
					Part.CollisionGroup = groupName :: string
				end;
			end;
		end;
	end)
end;

type CollisionGroupInfo		= {CantCollide : CharacterType,
	Folder : Folder
}
type CharacterType 			= "Survivor" | "Exe"
type forEachHandler<K, V>   = (V, K) -> ()

return CollisionService
