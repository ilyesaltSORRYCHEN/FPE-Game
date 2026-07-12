--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local MultiplierTypes = require(ReplicatedStorage.Shared.Services.MultiplierService.Dependencies.MultiplierTypes)

const IS_CLIENT = RunService:IsClient()

local Multiplier = {}
Multiplier.__index = Multiplier

function Multiplier.new(defaultValue: number, updateCallback: (newValue: number) -> ()?): MultiplierTypes.Multiplier
    local self = {
        _defaultValue = defaultValue,
        _newValue = defaultValue,
        _multipliers = {},
        _multiplierTweenConns = {},
        _updateCallback = updateCallback or function() end
    }

    return setmetatable(self, Multiplier) :: MultiplierTypes.Multiplier
end

@native
local function _recalculateValue(self: MultiplierTypes.Multiplier)
    local newValue = self._defaultValue
    for _, value in self._multipliers do
        newValue *= value
    end

    return newValue
end

function Multiplier.AddMultiplier(self: MultiplierTypes.Multiplier, name: string, mulValue: number, duration: number?)
    if self._multipliers[name] then
        warn(`Tried to add multiplier {name} that already exists`)
        return
    end

    self._multipliers[name] = mulValue

    local newValue = self._newValue * mulValue

    self._newValue = newValue
    self._updateCallback(newValue)

    if duration then
        task.delay(duration, Multiplier.RemoveMultiplier, self, name, true)
    end
end

@native
function Multiplier.ModifyMultiplier(self: MultiplierTypes.Multiplier, name: string, mulValue: number)
    if not self._multipliers[name] then
        warn(`Tried to modify multiplier {name} that doesn't exist`)
    end
    local oldMulValue = self._multipliers[name]
    if oldMulValue == mulValue then return end
    self._multipliers[name] = mulValue

    local newValue
    if oldMulValue == 0 then
        newValue = _recalculateValue(self)
    else
        newValue = self._newValue / oldMulValue * mulValue
    end

    self._newValue = newValue
    self._updateCallback(newValue)
end

function Multiplier.RemoveMultiplier(self: MultiplierTypes.Multiplier, name: string, isSafe: boolean?)
    if not self._multipliers[name] then
        if not isSafe then
            warn(`Tried to remove multiplier {name} that doesn't exist`)
        end
        return
    end
    Multiplier.StopTween(self, name)

    local oldMulValue = self._multipliers[name]
    self._multipliers[name] = nil

    local newValue
    if oldMulValue == 0 then
        newValue = _recalculateValue(self)
    else
        newValue = self._newValue / oldMulValue
    end

    self._newValue = newValue
    self._updateCallback(newValue)
end

function Multiplier.ForceRecalculate(self: MultiplierTypes.Multiplier)
    local newValue = _recalculateValue(self)
    if self._newValue == newValue then
        return
    end
    self._newValue = newValue
    self._updateCallback(newValue)
end

function Multiplier.ClearMultipliers(self: MultiplierTypes.Multiplier)
    table.clear(self._multipliers)
    self._newValue = self._defaultValue
    self._updateCallback(self._defaultValue)
end

function Multiplier.GetValue(self: MultiplierTypes.Multiplier, isRecalculate: boolean?): number
    if isRecalculate then
        _recalculateValue(self)
    end

    return self._newValue
end

@native
function Multiplier.TweenMultiplier(self: MultiplierTypes.Multiplier, name: string, target: number, time: number, easingStyle: Enum.EasingStyle?, easingDirection: Enum.EasingDirection?, overridePreviousTween: boolean?, forceRecalculate: boolean?)
    local multiplier = self._multipliers[name]
    if not multiplier then
        warn(`Tried to tween multiplier {name} that doesn't exist`)
        return
    end
    local startingValue = multiplier
    if startingValue == target then
        return
    end
    if self._multiplierTweenConns[name] and not overridePreviousTween then
        print(`Tween for {name} failed as there is an ongoing previous tween`)
        return
    end

    -- Stop the previous tween
    if self._multiplierTweenConns[name] then
        self._multiplierTweenConns[name]:Disconnect()
        self._multiplierTweenConns[name] = nil
    end

    local totalTime = time
    local loop = IS_CLIENT and RunService.RenderStepped or RunService.Heartbeat

    local currentTime = 0
    local conn: RBXScriptConnection
    conn = loop:Connect(function(dt: number)
        if currentTime > totalTime then
            self:ModifyMultiplier(name, target)
            if forceRecalculate then
                self:ForceRecalculate()
            end
            conn:Disconnect()
            return
        end
        currentTime += dt
        local alpha = TweenService:GetValue(currentTime/totalTime, easingStyle or Enum.EasingStyle.Linear, easingDirection or Enum.EasingDirection.In)
        local newVal = math.lerp(startingValue, target, alpha)
        Multiplier.ModifyMultiplier(self, name, newVal)

        if alpha == 1 then
            if forceRecalculate then
                self:ForceRecalculate()
            end
            conn:Disconnect()
        end
    end)
    self._multiplierTweenConns[name] = conn
end

function Multiplier.IsTweenPlaying(self: MultiplierTypes.Multiplier, name: string): boolean
    if self._multiplierTweenConns[name] then
        return self._multiplierTweenConns[name].Connected
    end
    return false
end

function Multiplier.StopTween(self: MultiplierTypes.Multiplier, name: string)
    if self._multiplierTweenConns[name] then
        self._multiplierTweenConns[name]:Disconnect()
        self._multiplierTweenConns[name] = nil
    end
end

return Multiplier