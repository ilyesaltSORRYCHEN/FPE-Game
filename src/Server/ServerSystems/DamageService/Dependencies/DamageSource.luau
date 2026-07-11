--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local MultiplierService = require(ReplicatedStorage.Shared.Services.MultiplierService.MultiplierService)
local ServerTypes = require(ServerScriptService.Server.Types)
local DamageTypes = require(script.Parent.DamageTypes)

local DamageSource = {}
DamageSource.__index = DamageSource

function DamageSource.new<T>(type: ServerTypes.DamageSourceTypes, source: T): DamageTypes.DamageSource<T>
    local self = {
        DamageMultiplier = MultiplierService.new(1),
        SourceType = type,
        get = function()
            return source
        end,
        OnDamageDealt = Signal.new()
    }
    return setmetatable(self, DamageSource) :: DamageTypes.DamageSource<T>
end

function DamageSource.Destroy<T>(self: DamageTypes.DamageSource<T>)
    self.OnDamageDealt:Destroy()
end

return DamageSource