--!optimize 2
--!strict

--[[
	Standard Hitbox Class implementation. 
	Nothing too fancy.
	
	Author: bread (ft. memes2)
]]


local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService 	 = game:GetService("RunService")


local Shared = ReplicatedStorage.Shared


--Dependencies

local Dependencies		  = script.Parent.HitboxDependencies
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local HitboxConfigs = require(ReplicatedStorage.Shared.Services.HitboxService.HitboxDependencies.HitboxConfigs)
local Signal			  = require(Shared.Packages.Signal)
local Types			 	  = require(Dependencies.Types)
local HitboxUtils 		  = require(Dependencies["HitboxService.Utilities"])

type HitboxId = string

local HitboxModule 	 = {}

HitboxModule.__index = HitboxModule


local HitboxEnum = require(Shared.Services.HitboxService.HitboxDependencies.HitboxEnum)

local function ReconcileParams<T,U>(HitboxParams: Types.HitboxParams<T,U>?)
	local defaultParams = HitboxConfigs.DefaultParams :: {[any]: any}
	local params = HitboxParams :: {[any]: any}

	for i, v in defaultParams do
		if params[i] == nil then
			if defaultParams[i] == nil then
				warn("Reconcilation failed for field ", i)
				continue
			end
			params[i] = defaultParams[i]
		end
	end
end

--[[
	Constructs a new hitbox object.
	@method new
	@within HitboxService

	@param HitboxParams Types.HitboxParams<T,U> -- The parameters for the hitbox. E.g. Mode, Target, OriginPart, VisualizeHitbox. See the Types module in the HitboxService folder for extra info.
]]
function HitboxModule.new<T, U>(HitboxParams: Types.HitboxParams<T,U>) : (Types.HitboxModuleInstance<T,U>)
	HitboxParams = HitboxParams or {} :: any

	ReconcileParams(HitboxParams)

	local Janitor = Janitor.new()

	local onHitboxBegan = Signal.new()
	local onHitboxEnded = Signal.new()
	local onHit         = Signal.new()
	
	Janitor:Add(onHitboxBegan)
	Janitor:Add(onHitboxEnded)
	Janitor:Add(onHit)

	local self  = {	
		Started = false,

		---Signal creation
		OnHitboxBegan 	 = onHitboxBegan;
		OnHitboxEnded 	 = onHitboxEnded;
		OnHit 	         = onHit;

		HitboxParams = HitboxParams,
		
		---PRIVATE:
		_janitor     = Janitor
	}	
	
	return setmetatable(self, HitboxModule) :: any
end;

function HitboxModule.Destroy<T,U>(self: Types.HitboxModuleInstance<T,U>)
	self:Stop()
	self._janitor:Destroy()
end

local VELO_PREDICTION_CONSTANT = HitboxConfigs.VelocityPredictionConstant

--[[
	Starts a hitbox. Make sure to connect some signals in order to actually deal with the objects collided.
	@method Start
	@within HitboxService

	@param HitboxData -- Types.HitboxData<T> -- Data related to the hitbox such as Params
	@param Duration number? -- How long the hitbox will last before stopping
	@param MaxHitCount number? -- The maximum whole number of hits the hitbox can do before stopping
	@param Debounce number? -- The intervals at which where a hitbox is queries (change this if you don't want to query every heartbeat)
]]
function HitboxModule.Start<T,U>(
	self		: Types.HitboxModuleInstance<T,U>,
	HitboxData  : Types.HitboxData<T>,
	Duration	: number?,
	MaxHitCount : number?,
	Debounce    : number?
)
	if self.Started then
		warn("Tried to start hitbox again when hitbox already started")
		print(debug.traceback())
		return
	end
	MaxHitCount = MaxHitCount or math.huge
	Debounce = Debounce or 0
	Duration = Duration or math.huge
	
	self.Started = true
	---Main hitbox logic connection.
	local _conn	    : RBXScriptConnection

	---Hitbox variables
	local Hits		: {[Instance] : boolean}	= {}
	local HitboxParams = self.HitboxParams

	local now: number = workspace:GetServerTimeNow()
	local t = 0

	self.OnHitboxBegan:Fire()	
	local HitCount = 0

	

	_conn = RunService.Heartbeat:Connect(function(dt : number)
			
		-- if  HitCount >= MaxHitCount  then 
		-- 	self.OnHitboxEnded:Fire()
		-- 	HitboxUtils.Disconnect(_conn)
		-- 	return;
		-- end;
		local currentTime = workspace:GetServerTimeNow()

		if currentTime - now >= Duration :: number then 
			self.OnHitboxEnded:Fire()
			HitboxUtils.Disconnect(_conn)
			return;
		end;
		
		if currentTime - t < Debounce :: number then
			return
		end
		t = currentTime

		local origin: CFrame = CFrame.new()

		local originPart = HitboxParams.OriginPart
		if originPart then
			origin = originPart.CFrame + originPart.AssemblyLinearVelocity/Vector3.new(VELO_PREDICTION_CONSTANT, 9999, VELO_PREDICTION_CONSTANT)
		end
		if HitboxParams.VisualizeHitbox then
			HitboxUtils.VisualizeHitbox(origin, HitboxParams, HitboxData)
		end;
		
		local SpatialQueryResult: {BasePart}  = HitboxModule.QueryMethods[HitboxParams.Mode](HitboxData, HitboxParams.OverlapParams, origin)
		if #SpatialQueryResult == 0 then return end
		
		if HitboxParams.Target == "Living" then
			local searchFunc = HitboxParams.SearchFunction :: (BasePart) -> Model
			for _, part in SpatialQueryResult do
				local model = searchFunc(part)
				if not model then continue end
				if Hits[model] then continue end
				local hum = model:FindFirstChildOfClass("Humanoid")
				if not hum then continue end

				HitCount += 1
				Hits[model] = true
				(self.OnHit :: Types.OnHitSignal<HitboxEnum.Box, HitboxEnum.Living>):Fire(hum)
				if HitCount >= MaxHitCount :: number then
					self.OnHitboxEnded:Fire()
					HitboxUtils.Disconnect(_conn)
					return;
				end
			end

		elseif HitboxParams.Target == "Object" then

			for _, part in SpatialQueryResult do
				if Hits[part] then continue end

				HitCount += 1
				Hits[part] = true
				(self.OnHit :: Types.OnHitSignal<HitboxEnum.Box, HitboxEnum.Object>):Fire(part)
				if HitCount >= MaxHitCount :: number then
					self.OnHitboxEnded:Fire()
					HitboxUtils.Disconnect(_conn)
					return;
				end
			end

		end
		
	end)
		
	self._hitConn = _conn
end;

--TODO use a function to get rid of the repeated code with .Start and .StartOnce

--[[
	Starts a hitbox once and only detects parts in that single instant
	@method Start
	@within HitboxService

	@param HitboxData -- Types.HitboxData<T> -- Data related to the hitbox such as Params
	@param MaxHitCount number? -- The maximum whole number of hits the hitbox can do before stopping
]]
function HitboxModule.StartOnce<T,U>(
	self: Types.HitboxModuleInstance<T,U>,
	HitboxData  : Types.HitboxData<T>,
	MaxHitCount    : number
)
	local _conn	    : RBXScriptConnection

	---Hitbox variables
	local Hits		: {[Instance] : boolean}	= {}
	local HitboxParams = self.HitboxParams
	
	local HitCount = 0

	local origin: CFrame = CFrame.new()

	local originPart = HitboxParams.OriginPart
	if originPart then
		origin = originPart.CFrame + originPart.AssemblyLinearVelocity/Vector3.new(VELO_PREDICTION_CONSTANT, 9999, VELO_PREDICTION_CONSTANT)
	end

	if HitboxParams.VisualizeHitbox then
		HitboxUtils.VisualizeHitbox(origin, HitboxParams, HitboxData)
	end;
		
	local SpatialQueryResult: {BasePart}?  = HitboxModule.QueryMethods[HitboxParams.Mode](HitboxData, HitboxParams.OverlapParams, origin)
	if not SpatialQueryResult then return end
		
	if HitboxParams.Target == "Living" then
		local searchFunc = HitboxParams.SearchFunction :: (BasePart) -> Model
		for _, part in SpatialQueryResult do
			local model = searchFunc(part)
			if not model then continue end
				if Hits[model] then continue end
				local hum = model:FindFirstChildOfClass("Humanoid")
				if not hum then continue end

				HitCount += 1
				Hits[model] = true
				(self.OnHit :: Types.OnHitSignal<HitboxEnum.Box, HitboxEnum.Living>):Fire(hum)
				if HitCount >= MaxHitCount :: number then
					return;
				end
			end

		elseif HitboxParams.Target == "Object" then

		for _, part in SpatialQueryResult do
			if Hits[part] then continue end

			HitCount += 1
			Hits[part] = true
			(self.OnHit :: Types.OnHitSignal<HitboxEnum.Box, HitboxEnum.Object>):Fire(part)
			if HitCount >= MaxHitCount :: number then
				return;
			end
		end

	end
end

--[[[
	Stop a hitbox.
]]
function HitboxModule.Stop<T,U>(self : Types.HitboxModuleInstance<T,U>)
	if not self.Started then
		return
	end
	self.Started = false

	if not self._hitConn then 
		return;
	end;
	
	local _conn : Signal.Connection = self._hitConn :: Signal.Connection
	
	_conn:Disconnect()
	self.OnHitboxEnded:Fire()
	
	self._hitConn = nil 
end;

--Store variables that hold the methods, performs better in a loop.
local PartsBoundInBox             = workspace.GetPartBoundsInBox
local PartsBoundInRadius 		  = workspace.GetPartBoundsInRadius

--[[
	Hash table of spatial query methods/raycasts.
]]
HitboxModule.QueryMethods = {
	["Box"] = function(HitboxData: Types.HitboxData<HitboxEnum.Box>, Params: OverlapParams, OriginCFrame: CFrame?) : ({BasePart})
		OriginCFrame = OriginCFrame or CFrame.new() 
		return PartsBoundInBox(workspace, OriginCFrame * HitboxData.CFrameOffset, HitboxData.Size, Params)  :: ({BasePart})
	end,
	["Sphere"] = function(HitboxData: Types.HitboxData<HitboxEnum.Sphere>, Params: OverlapParams, OriginCFrame: CFrame?) : ({BasePart})
		OriginCFrame = OriginCFrame or CFrame.new()
		return PartsBoundInRadius(workspace, OriginCFrame.Position + HitboxData.PositionOffset, HitboxData.Radius, Params)  :: ({BasePart})
	end,
};

return HitboxModule
