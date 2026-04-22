--!strict
--[[
	Severed fates' npcs system.
	
	author: bread
	creation date: 3/28/2026
		
	
	TODO:TBR=TO_BE_REMOVED

]]


local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService		= game:GetService('TweenService')

local Dependencies		= script.Parent.Dependencies

local Jecs				= require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local Pathfinder		= require(Dependencies.AStarPathfinding)

local MainWorld			= Jecs.World.new()

const PATHFIND_FOLDER_NAME = `PATHFIND_NODES`


local NPCService = {
	
	---PRIVATE:
	_pathfindnodefolder = ... :: Folder	
	
}


const COMPONENTS = {
	["Aggressive"] = MainWorld:component();
	["Pathfinding"] = MainWorld:component()
	
};


type NPCService = typeof(NPCService)

--[[
	Initializes NPCService.
	@param self NPCService
	@param ... NPCInstanceComponents varargs of components to permanently blacklist from being added to any NPC instances.
]]
function NPCService.Init(self : NPCService, ...: NPCInstanceComponents)
	local NodeFolder = workspace:FindFirstChild(PATHFIND_FOLDER_NAME)	
	if not NodeFolder then 
		NodeFolder		  = Instance.new("Folder")
		NodeFolder.Name   = PATHFIND_FOLDER_NAME
		NodeFolder.Parent = workspace
	end;
	NPCService._pathfindnodefolder = NodeFolder :: Folder
	
end;



function NPCService.construct(livingEntity : Model , ... : NPCInstanceComponents) : (NPCInstance)
	local NPCInstance = {
		Entity = MainWorld:entity()
		
	}
	local Root : BasePart     = livingEntity:FindFirstChild("HumanoidRootPart") :: BasePart
	local Animator : Animator = livingEntity:FindFirstChildWhichIsA("Animator", true) :: Animator
	local Idle				  = ReplicatedStorage.Shared.Characters.Executioner.Kolossos.Animations.Movement.Idle
	Animator:LoadAnimation(Idle):Play()
	
	local now = workspace:GetServerTimeNow()
	local Path				  =  Pathfinder.FindPath(Root.Position, Vector3.new(0, 5, 0), livingEntity) :: {Vector3}
	
	---TODO: PATHFIND TRACE TEST, TBR.
	for Key : number, Point : Vector3 in Path do 
		local part = Instance.new("Part")
		part.Name 		  = `PATHFIND_NODE_{livingEntity.Name}_{Key}`
		part.Size		  = Vector3.new(1, 1, 1)
		part.CanCollide   = false
		part.CanQuery     = false
		part.Transparency = 1
		part.Color		  = Color3.new(1, 0, 0)
		part.Position 	  = Point
		part.Anchored 	  = true
		TweenService:Create(part, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Transparency = 0.3}):Play()
		part.Parent 	  = NPCService._pathfindnodefolder
	end;
	
	TweenService:Create(Root, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {CFrame = CFrame.lookAt(Root.Position, Path[#Path])}):Play()
	
	return NPCInstance :: (NPCInstance);
end;


type NPCInstance = {}
type NPCInstanceComponents = "Pathfinding" | "LookAtPlayers" | "Aggressive"



return NPCService
