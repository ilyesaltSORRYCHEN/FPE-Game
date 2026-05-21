--!strict
--!optimize 2

--[[
    A simple to use typed wrapper around the library FastCast2 https://devforum.roblox.com/t/fastcast2-an-improved-version-of-fastcast-with-parallel-scripting-more-extensions-and-statically-typed-a-powerful-modern-projectile-library/4093890
    
    Author: memes2
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FastCast2 = require(ReplicatedStorage.Shared.Packages.FastCast2)
local Signal = require(ReplicatedStorage.Shared.Packages.FastCast2.Signal)
local TypeDefinitions = require(ReplicatedStorage.Shared.Packages.FastCast2.TypeDefinitions)
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local Config = require(ReplicatedStorage.Shared.Services.CastService.Dependencies.Config)
local CastEnum = require(ReplicatedStorage.Shared.Services.CastService.Dependencies.CastEnum)
local Types = require(ReplicatedStorage.Shared.Services.CastService.Dependencies.Types)

local CastService = {}
CastService.__index = CastService

local NextCasterId = 0

-- Standard callbacks for the event module
local WHITELISTED_CALLBACKS = {
    "CanPierce",
    "Pierced",
    "CastTerminating",
    "UseLengthChanged"
}

local function getHumanoid(instance: Instance): Humanoid?
    local char = instance:FindFirstAncestorOfClass("Model")
    if not char then return nil end
    local hum: Humanoid = char:FindFirstChild("Humanoid") :: Humanoid
    if not hum then return nil end
    return hum
end

--[[
	Creates a new caster object. A single shooter should have a respective single caster. Do not unnecessarily create too much caster objects.
	@method new
	@within CastService

	@param Mode CastMode -- The cast mode (Raycast, Blockcast, Spherecast) from CastEnum. Used to determine which query method is to be used.
	@param Target CastTarget -- The cast target (Living, Objects) from CastEnum. Used to determine for what instances the "OnHit" event is fired for.
    @param RaycastParams RaycastParams? -- Roblox's raycast parameters.
    @param CosmeticBulletTemplate Instance? -- The model of the bullet (purely visual).
    @param EventModule ModuleScript? -- The event module containg the callbacks for events such as CanPierce
]]
function CastService.new<Mode, Target>(
    Mode: Mode, 
    Target: Target, 
    RaycastParams: RaycastParams?, 
    CosmeticBulletTemplate: Instance?, 
    EventModule: ModuleScript?
) : Types.Caster<Mode, Target>
    local Janitor = Janitor.new()

    local caster = FastCast2.new()

    caster:Init(Config.numWorkers, Config.VMFolder, Config.VMName, Config.ContainerParent, Config.VMContainerName, Config.VMWorkerName, Config.useBulkTo, Config.FastCastEventsModule, Config.useObjectCache, Config.Template, Config.CacheSize, Config.CacheHolder)
    Janitor:Add(caster, "Destroy")

    local FastCastBehavior = FastCast2.newBehavior()

    if CosmeticBulletTemplate then
        local projectilesFolder = Instance.new("Folder")
        projectilesFolder.Name = CosmeticBulletTemplate.Name .. " Folder"
        projectilesFolder.Parent = workspace
        Janitor:Add(projectilesFolder, "Destroy")
        
        FastCastBehavior.CosmeticBulletContainer = projectilesFolder
        FastCastBehavior.CosmeticBulletTemplate = CosmeticBulletTemplate
    end
    FastCastBehavior.MaxDistance = 1000
    FastCastBehavior.RaycastParams = RaycastParams
    FastCastBehavior.UserData = {}

    NextCasterId += 1
    FastCastBehavior.UserData.CasterId = NextCasterId
    FastCastBehavior.UserData.ExtraData = nil

    FastCastBehavior.FastCastEventsConfig.UseHit = true

    local fastCastOnHit = caster.Hit :: Signal.Signal<Types.ActiveCastData<Mode>, RaycastResult, Vector3, Instance?>
    
    local onHit: Types.OnHitSignal<Mode,Target> = Signal.new() :: Types.OnHitSignal<Mode,Target>
    
    Janitor:Add(onHit, "DisconnectAll")
    
    fastCastOnHit:Connect(function(data: Types.ActiveCastData<Mode>, rayResult: RaycastResult, segVelo: Vector3)
        if Target == CastEnum.Targets.Living then
            local hum = getHumanoid(rayResult.Instance)
            if not hum then return end
            (onHit :: Types.OnHitSignal<CastEnum.Raycast,CastEnum.Living>):Fire(hum, data, rayResult, segVelo) -- Casting to get rid of the annoying type error, doesn't matter whether you use CastEnum.Raycast, Spherecast, or Blockcast since they all have the same number of :Fire parameters.
        elseif Target == CastEnum.Targets.Object then
            (onHit :: Types.OnHitSignal<CastEnum.Raycast,CastEnum.Object>):Fire(data, rayResult, segVelo)      -- Same reason for what was said above.
        end
    end)
    
    if EventModule then
        local events = require(EventModule) :: any
        for funcName, func in events do 
            if type(func) ~= "function" then continue end

            if table.find(WHITELISTED_CALLBACKS, funcName) == nil then
                warn(`The callback {funcName} in the events folder {EventModule.Name} is non-standard`)
            end

            local key = "Use" .. funcName
            local value = (FastCastBehavior.FastCastEventsModuleConfig :: any)[key] :: any
            if value == nil then
                warn(`Invalid event named {funcName}. Please check if the name is correct.`)
                continue
            end
            (FastCastBehavior.FastCastEventsModuleConfig :: any)[key] = true
        end
        caster:SetFastCastEventsModule(EventModule)
    end

    local self = {
        OnHit = onHit,
        CastBehavior = FastCastBehavior,
        
        -- Private fields
        _isDestroyed = false,
        _caster = caster,
        _janitor = Janitor,
        _castMode = Mode,
        _castTarget = Target
    }

    return setmetatable(self, CastService) :: any
end

--[[
	Shoots a cast with the given cast data.
	@method Cast
	@within CastService

	@param CastData CastData<Mode> -- The cast data for where the cast object's position, direction, and speed
    @param ExtraData any -- Extra data assigned to the cast object
]]
function CastService.Cast<T, U>(self: Types.Caster<T, U>, CastData: Types.CastData<T>, ExtraData: any)
    self.CastBehavior.UserData.ExtraData = ExtraData
    CastService.QueryMethods[self._castMode](self._caster, CastData, self.CastBehavior)
end

--[[
	Destroys the caster object and frees up all relevant data.
	@method Destroy
	@within CastService
]]
function CastService.Destroy<T, U>(self: Types.Caster<T, U>)
    if self._isDestroyed then
        warn("Cannot destroy caster twice")
        return
    end
    self._janitor:Destroy()
    self._isDestroyed = true
end

CastService.QueryMethods = {
    [CastEnum.Modes.Raycast] = function(Caster: TypeDefinitions.Caster, CastData: Types.CastData<Types.Raycast>, Behavior: TypeDefinitions.FastCastBehavior)
        Caster:RaycastFire(CastData.Origin, CastData.Direction, CastData.Speed, Behavior)
    end,
    [CastEnum.Modes.Spherecast] = function(Caster: TypeDefinitions.Caster, CastData: Types.CastData<Types.Spherecast>, Behavior: TypeDefinitions.FastCastBehavior)
        Caster:SpherecastFire(CastData.Origin, CastData.Radius, CastData.Direction, CastData.Speed, Behavior)
    end,
    [CastEnum.Modes.Blockcast] = function(Caster: TypeDefinitions.Caster, CastData: Types.CastData<Types.Blockcast>, Behavior: TypeDefinitions.FastCastBehavior)
        Caster:BlockcastFire(CastData.Origin, CastData.Size, CastData.Direction, CastData.Speed, Behavior)
    end
}

return CastService