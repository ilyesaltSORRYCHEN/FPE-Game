local HitboxEnum = require(script.Parent.HitboxEnum)
local Types = require(script.Parent.Types)

local HurtboxFolder = workspace:WaitForChild("HurtboxFolder")

local defaultParams = OverlapParams.new()
defaultParams.FilterDescendantsInstances = {HurtboxFolder}
defaultParams.FilterType = Enum.RaycastFilterType.Include

local Config = {}

local default: Types.HitboxParams<HitboxEnum.Sphere, HitboxEnum.Object> = {
    Mode = HitboxEnum.Modes.Sphere,
    Target = HitboxEnum.Targets.Object,

    VisualizeHitbox = false,
    OriginPart = nil,
    OverlapParams = defaultParams,

    SearchFunction = function(basePart: BasePart): Model?
        return basePart:FindFirstAncestorOfClass("Model")
    end
}


Config.DefaultParams = default        -- The default params used if any of the arguments are not provided
Config.VelocityPredictionConstant = 6 -- How much the velocity affects the predicted position, the higher the number the lesser the effect

table.freeze(default)
table.freeze(Config)

return Config