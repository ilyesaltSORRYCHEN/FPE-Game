--!optimize 2
--!nocheck
--!native


local HitboxModule 	 = {}
local HttpService	 = game:GetService("HttpService")


local function IsAHitboxInstance(Obj:HitboxModuleInstance)
	return typeof(Obj) == "table" and getmetatable(Obj) == HitboxModule
end

--Dependencies


local Dependencies		  = script.Parent.HitboxDependencies
local HitboxUtils 		  = require(Dependencies.UtilFuncs)
local Signal			  = require(Dependencies.Signal)
local Types			 	  = require(Dependencies.Types)
type HitboxModuleInstance = Types.HitboxModuleInstance

--Metamethods/private functions

HitboxModule.__index = HitboxModule

HitboxModule.__tostring = function(self : string)
	return self.Name :: string
end



--Services

local RunService 	 = game:GetService("RunService")
local Players		 = game:GetService("Players")

local VelocityPredictionConstant : number = Dependencies.Settings.VelocityPrediction.Value
local CF_NEW		 = CFrame.new

--Constructor

--[[@param HitboxData Hitbox info such as size, offset, params, can be overwritten when starting a hitbox.
@param VisualizeHitbox Shows the hitbox.
@param Target Target all living entities or objects.
@param Delay Delay before spawning the hitbox connection thread.
@param Mode Hitbox mode, Box or Radius 
@return HitboxModuleInstance.]]
function HitboxModule.New(HitboxData: HitboxData, VisualizeHitbox : boolean, MaxHitCount : number, Target: "Living" | "Objects", Delay : number, HitboxMode : "Box" | "Raycast" | "Shapecast") : HitboxModuleInstance
	local HCObject: HitboxModuleInstance = {HitboxData = HitboxData, Target = Target}
	
	--HitboxMode
	HCObject.MaxHitCount			 = MaxHitCount	   :: Types.HitboxMode
	
	--Tagged entities/object instances
	HCObject.Tagged			 = {}
	
	--The delay for a hitbox to be created, basically just passed into task.delay
	HCObject.Delay 			 = Delay	:: number
	
	--Creating signals
	HCObject.OnHitboxBegan 	 = Signal.new() :: Signal; 
	HCObject.OnHitboxEnded 	 = Signal.new() :: Signal; 
	HCObject.OnTriggered 	 = Signal.new() :: Signal; 
	
	
	--Tracking Runservice Connections, will be used to disconnect active hitboxes
	HCObject.Connections 	 = {};
	HCObject.VisualizeHitbox = VisualizeHitbox or false
	
	--Hitbox Method
	HCObject.HitboxMode		 = HitboxMode or "Box"
	
	return setmetatable(HCObject, HitboxModule) :: HitboxModuleInstance
end


--[[@Param TagID Pull a specific tagobject using a given TagID]]
function HitboxModule.GetTagged(self:HitboxModuleInstance, TagID: string): Types.Tagged
	local TaggedObject:Types.Tagged = if TagID then self.Tagged[TagID] else self.Tagged
	
	return TaggedObject:: Types.Tagged
end

--[[@Param Origin Optional originating basepart.
	@Param Duration Duration of the hitbox.
	@Param HitboxData Optional prioritized hitbox information.
	@Param ForceParams Force certain raycastparams
]]
function HitboxModule.Start(
	self: HitboxModuleInstance,
	Origin :BasePart,
	Duration: number, ForceParams): string
	

	local Params:OverlapParams | RaycastParams	     =  ForceParams or self.HitboxData.Params 
	local FinalizedHBData:HitboxData 				 =  self.HitboxData
	local now:number 								 = workspace:GetServerTimeNow();
	

	local Connection:RBXScriptConnection
	local HitboxID:string
	local HITS								 = {}
	local HIT_COUNT 						 =  0
	
	
	local	Hum:Humanoid 					
	local	Char:Types.LivingEntity	| BasePart		= Origin
	local	Root:BasePart				 
	
	if Origin then 
		Hum  = HitboxUtils.ReturnIsLiving(Origin); Char	= Hum ~= nil and Hum.Parent; Root = Hum ~= nil and Origin.Parent.PrimaryPart
	end
	
	
	task.delay(self.Delay or 0, function()
		HitboxID = HitboxUtils.GenerateHitboxID()
		self.Tagged[HitboxID] = {}
		HitboxUtils.Fire(self.OnHitboxBegan, Char)
		
		
		Connection = RunService.Heartbeat:Connect(function(dt : number)
			
			if  HIT_COUNT >= (self.MaxHitCount or (HIT_COUNT >= 1))  then 
				HitboxUtils.Fire(self.OnHitboxEnded)
				HitboxUtils.Disconnect(Connection)
				return
			end
			
			if  workspace:GetServerTimeNow() - now > Duration then 
				HitboxUtils.Fire(self.OnHitboxEnded)
				HitboxUtils.Disconnect(Connection)
				return
			end
			local HITBOX_CFRAME:CFrame
			local velocity:Vector3 = Root and Root.AssemblyLinearVelocity or nil

			if Hum and velocity then
				local Root_Cf:CFrame = Root.CFrame;
				local ObjectSpaceVelocity = Root.CFrame.VectorToObjectSpace
				local VelocityVector =  FinalizedHBData.HitboxCFrame * CF_NEW(ObjectSpaceVelocity(Root_Cf, velocity) / Vector3.new(9999, 9999, self.VelocityPrediction or VelocityPredictionConstant))  or FinalizedHBData.HitboxCFrame
				
				HITBOX_CFRAME = Origin and Origin.CFrame * VelocityVector
			else 
				HITBOX_CFRAME = Origin and Origin.CFrame * FinalizedHBData.HitboxCFrame  or FinalizedHBData.HitboxCFrame
			end
			
			if self.VisualizeHitbox then local VisualizerPart = Instance.new("Part") VisualizerPart.CanQuery = false VisualizerPart.Anchored = true VisualizerPart.CFrame = HITBOX_CFRAME VisualizerPart.Size = self.HitboxData.HitboxSize VisualizerPart.Transparency = 0.8 VisualizerPart.CanCollide = false  VisualizerPart.Material = Enum.Material.Neon VisualizerPart.Color = Color3.new(1, 0, 0) VisualizerPart.Parent = workspace task.delay(1, VisualizerPart.Destroy, VisualizerPart) end
			
			
			local Hits: {Types.LivingEntity}  = HitboxModule.QueryMethods[self.HitboxMode or "Box"](HITBOX_CFRAME, FinalizedHBData.HitboxSize, Params)
			local HasHitSomething:boolean	  = ((typeof(Hits) == "RaycastResult" and true) or (typeof(Hits) == "table" and #Hits > 0) or false)
			if HasHitSomething then
				if self.Target == "Living" then 
					
					for _, TaggedPart:BasePart in Hits do 
						local VictimChar = TaggedPart:FindFirstAncestorOfClass("Model")
						if not VictimChar or VictimChar == workspace then return end
						local Hum:Humanoid = VictimChar:FindFirstChildWhichIsA("Humanoid")
						if Hum and not table.find(HITS, VictimChar)  then 
							if  HIT_COUNT >= (self.MaxHitCount or (HIT_COUNT >= 1))  then 
								HitboxUtils.Fire(self.OnHitboxEnded)
								HitboxUtils.Disconnect(Connection)
								return;
							end;
							HIT_COUNT += 1;
							table.insert(HITS,VictimChar)
							self.Tagged[HitboxID][TaggedPart.Name] = HitboxUtils.NewHitboxTagObj(self, TaggedPart)
							HitboxUtils.Fire(self.OnTriggered, Char, VictimChar)
						end
					end
					
				else
					
					for _, TaggedPart:BasePart in Hits do 
						if not table.find(HITS,  TaggedPart) then 
							HIT_COUNT += 1;
							table.insert(HITS,  TaggedPart)
							self.Tagged[HitboxID][TaggedPart.Name] = HitboxUtils.NewHitboxTagObj(self, TaggedPart)
							HitboxUtils.Fire(self.OnTriggered, Char, TaggedPart)
						end
					end
					
				end

			end
		end)
		
		--TODO:
		self.Connections[HitboxID] = Connection
		------------------------------------------------------^
	end)
	
	--TODO : why tf does this yield that severely
	repeat task.wait() until HitboxID
	
	return HitboxID::string;
end;



--[[[
	Stop a hitbox.
	@param HitboxID - The id of the hitbox.
]]
function HitboxModule.Stop(
	self:HitboxModuleInstance,
	HitboxID:string): (HitboxModuleInstance?)
	if not self.Connections[HitboxID] then return end
	
	local connection:Signal.Connection = self.Connections[HitboxID]
	
	HitboxUtils.Disconnect(connection)
	HitboxUtils.Fire(self.OnHitboxEnded)
	
	if self.Connections[HitboxID] then self.Connections[HitboxID] = nil end
	
	return self :: HitboxModuleInstance;
end;


--Store variables that hold the methods, performs better in a loop.
local PartsBoundInBox = workspace.GetPartBoundsInBox
local Raycast 		  = workspace.Raycast



--[[
	Hash table of spatial query methods/raycasts.
]]
HitboxModule.QueryMethods = {
	["Box"] = function(HitboxCFrame : CFrame, HitboxSize : Vector3, Params : OverlapParams) : ({Types.LivingEntity})
		return PartsBoundInBox(workspace, HitboxCFrame,HitboxSize, Params)  :: ({Types.LivingEntity})
	end,
	["Raycast"] = function(HitboxCFrame : CFrame, HitboxSize : Vector3, Params : OverlapParams) : ({Types.LivingEntity})
		return Raycast(workspace, HitboxCFrame, HitboxSize, Params)  :: ({Types.LivingEntity})
	end,
	
}


return HitboxModule
