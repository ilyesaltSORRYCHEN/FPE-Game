--!optimize 2
--!strict

--[[
	Standard Hitbox Class implementation. 
	Nothing too fancy.
	
	Author: bread
]]



--Dependencies

local Dependencies		  = script.Parent.HitboxDependencies
local Signal			  = require(game.ReplicatedStorage.Shared.Packages.Signal)
local Types			 	  = require(Dependencies.Types)
local HitboxUtils 		  = require(Dependencies["HitboxService.Utilities"])
const Config			  = require(Dependencies["HitboxService.Config"])


local HitboxModule 	 = {}


--Metamethods/private functions

HitboxModule.__index = function(self, index : any) : (any)
	if index == 'new' then 
		print(`ClassInstance.new.new.(...) loops not allowed.`)
		return;
	end;

	if rawget(self, index) then 
		return self[index];
	end;
	return nil
end;
HitboxModule.__tostring = function(self : Types.HitboxModuleInstance)
	return self.Name :: string;
end;



--Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService 	 = game:GetService("RunService")
local bool = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet.dataTypes.bool)


local VelocityPredictionConstant : number = Config.VELOCITY_PREDICTION
local CFrameNew		 = CFrame.new

--[[
	Constructs a new HitboxHandler/HitboxModuleInstance.
]]
function HitboxModule.New(HitboxData : Types.HitboxData, MaxHitCount : number, Target: "Living" | "Objects", Name : string, Delay : number, Mode : "Box" | "Raycast" | "Shapecast", VisualizeHitbox : boolean) : (HitboxModuleInstance)
	local self  = {
	VisualizeHitbox = VisualizeHitbox or false;
	MaxHitCount	 = MaxHitCount;

	---Signal creation
	OnHitboxBegan 	 = Signal.new();
	OnHitboxEnded 	 = Signal.new();
	OnTriggered 	 = Signal.new();

	---More values
	HitboxData   = HitboxData;
	HitboxMode	 = Mode or "Box";
	Tagged	     = {};
	Target		 = Target;
	Delay 		 = Delay;	
	Name 		 = Name;

	---PRIVATE:
	_connections = {};
	}	
	
	return setmetatable(self, HitboxModule) :: (HitboxModuleInstance);
end;



--[[
	Starts a new hitbox.
]]
@native function HitboxModule.Start(
	self		: HitboxModuleInstance,
	Origin  	: BasePart,
	Duration	: number, 
	ForceParams : OverlapParams | RaycastParams) : (HitboxId)
	

	local Params : OverlapParams | RaycastParams =  ForceParams or self.HitboxData.Params 
	local FinalizedHBData : Types.HitboxData 	 =  self.HitboxData
	local now : number 							 = workspace:GetServerTimeNow();
	

	---Main hitbox logic connection.
	local _conn	    : RBXScriptConnection

	---Hitbox variables
	const HITBOX_ID  = HitboxUtils.GenerateHitboxID()
	local Hits		: {[Instance] : boolean}	= {}
	local HitCount 		=  0
	
	
	local	Hum  :Humanoid?				
	local	Char :Model 	= (Origin :: any) :: Model
	local	Root :BasePart?
	
	if Origin then 
		Hum 	= HitboxUtils.ReturnIsLiving(Origin);
		Char	= (Hum  and Hum.Parent :: any) :: Model;
		Root 	= (Hum  and Char.PrimaryPart :: any);
	end;
	
	
	task.delay(self.Delay or 0, function()
		self.Tagged[HITBOX_ID] = {}
		self.OnHitboxBegan:Fire(Char)		
		_conn = RunService.Heartbeat:Connect(function(dt : number)
			
			if  HitCount >= (self.MaxHitCount or HitCount)  then 
				self.OnHitboxEnded:Fire()
				HitboxUtils.Disconnect(_conn)
				return;
			end;
			
			if  workspace:GetServerTimeNow() - now > Duration then 
				self.OnHitboxEnded:Fire()
				HitboxUtils.Disconnect(_conn)
				return;
			end;
			local HitboxCFrame : CFrame
			local velocity : Vector3? = Root and Root.AssemblyLinearVelocity

			if Hum and velocity then
				local Root_Cf:CFrame = Root.CFrame;
				local ObjectSpaceVelocity = Root.CFrame.VectorToObjectSpace
				local VelocityVector =  FinalizedHBData.HitboxCFrame *
				 CFrameNew(ObjectSpaceVelocity(Root_Cf, velocity) / Vector3.new(9999, 9999, self.VelocityPrediction or VelocityPredictionConstant))  or FinalizedHBData.HitboxCFrame
				
				HitboxCFrame = Origin and Origin.CFrame * VelocityVector
			else 
				HitboxCFrame = Origin and Origin.CFrame * FinalizedHBData.HitboxCFrame  or FinalizedHBData.HitboxCFrame
			end;
			
			if self.VisualizeHitbox then 
				local VisualizerPart = HitboxUtils.CreateVisualizerPart(self, HitboxCFrame)
				
				task.delay(1, VisualizerPart.Destroy, VisualizerPart)
			end;
			
			
			local SpatialQueryResult: {BasePart}  = HitboxModule.QueryMethods[self.HitboxMode or "Box"](HitboxCFrame, FinalizedHBData.HitboxSize, Params)
			local HasHitSomething:boolean	  = ((typeof(Hits) == "RaycastResult" and true) or (typeof(Hits) == "table" and #Hits > 0) or false)
			if HasHitSomething then
				if self.Target == "Living" then 
					
					for _, TaggedPart : BasePart in SpatialQueryResult do 
						local VictimChar = TaggedPart:FindFirstAncestorOfClass("Model") :: Model
						if not VictimChar or VictimChar == workspace then 
							return;
						end;
						local Hum : Humanoid = VictimChar:FindFirstChildWhichIsA("Humanoid") :: Humanoid

						if Hum and not Hits[VictimChar]  then 
							if  HitCount >= (self.MaxHitCount or HitCount)   then 
								self.OnHitboxEnded:Fire()
								HitboxUtils.Disconnect(_conn)
								return;
							end;

							HitCount += 1;
							Hits[VictimChar] = true
							---self.Tagged[HitboxID][TaggedPart.Name] = HitboxUtils.NewHitboxTagObj(self, TaggedPart)
							self.OnTriggered:Fire(Char, VictimChar)
						end
					end
					
				else
					
					for _, TaggedPart : BasePart in SpatialQueryResult do 
						if not Hits[TaggedPart] then 
							HitCount += 1;
							Hits[TaggedPart] = true
							---self.Tagged[HitboxID][TaggedPart.Name] = HitboxUtils.NewHitboxTagObj(self, TaggedPart)
							self.OnTriggered:Fire(Char, TaggedPart)
						end;
					end;
				end;
			end;
		end)
		
		--TODO:
		self._connections[HITBOX_ID] = _conn
		------------------------------------------------------^
	end)
	
	
	return HITBOX_ID :: (HitboxId);
end;

type HitboxId = string


--[[[
	Stop a hitbox.
	@param HitboxID - The id of the hitbox.
]]
function HitboxModule.Stop(
	self	:HitboxModuleInstance,
	HitboxID:string
	) : ()
	if not self._connections[HitboxID] then 
		return;
	end;
	
	local _conn : Signal.Connection = self._connections[HitboxID] :: Signal.Connection
	
	_conn:Disconnect()
	self.OnHitboxEnded:Fire()
	
	if self._connections[HitboxID] then 
		self._connections[HitboxID] = nil 
	end;
end;

--[[
	Returns whether a given object is a HitboxModuleInstance.
]]
function HitboxModule.IsA(Obj : HitboxModuleInstance) : (boolean)
	return (typeof(Obj) == "table" and getmetatable(Obj) == HitboxModule) :: (boolean);
end;


--Store variables that hold the methods, performs better in a loop.
local PartsBoundInBox = workspace.GetPartBoundsInBox
local Raycast 		  = workspace.Raycast



--[[
	Hash table of spatial query methods/raycasts.
]]
HitboxModule.QueryMethods = {
	["Box"] = function(HitboxCFrame : CFrame, HitboxSize : Vector3, Params : OverlapParams) : ({BasePart})
		return PartsBoundInBox(workspace, HitboxCFrame,HitboxSize, Params)  :: ({BasePart})
	end,
	["Raycast"] = function(HitboxCFrame : Vector3, HitboxSize : Vector3, Params : RaycastParams) : ({BasePart})
		return Raycast(workspace, HitboxCFrame, HitboxSize, Params)  :: ({BasePart})
	end,
};

type HitboxModuleInstance = Types.HitboxModuleInstance


return HitboxModule
