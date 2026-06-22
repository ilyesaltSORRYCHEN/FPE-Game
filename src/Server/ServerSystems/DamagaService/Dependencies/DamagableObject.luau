--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DamageTypes = require(script.Parent.DamageTypes)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local DamagableObject = {}
DamagableObject.__index = DamagableObject

function DamagableObject.new(maxHealth: number): DamageTypes.DamagableObject
    local self = {
        MaxHealth = maxHealth,
        OnDamageTaken = Signal.new(),
        Died = Signal.new(),
        Destroyed = Signal.new(),
        IsDead = false,
        _destroyed = false,
        _health = maxHealth
    }
    return setmetatable(self, DamagableObject) :: DamageTypes.DamagableObject
end

function DamagableObject.TakeDamage(self: DamageTypes.DamagableObject, amount: number)
    if self._destroyed then
        warn(debug.traceback(`Damagable object is already destroyed`))
        return
    end

    local newHealth = math.max(self._health - amount, 0)
    self._health = newHealth
    self.OnDamageTaken:Fire(amount)

    if newHealth == 0 then
        self.IsDead = true
        self.Died:Fire()
        self:Destroy()
    end
end

function DamagableObject.GetHealth(self: DamageTypes.DamagableObject)
    return self._health
end

function DamagableObject.Destroy(self: DamageTypes.DamagableObject)
    if self._destroyed then
        return
    end
    --print(debug.traceback("Destroyed damagable object"))
    self._destroyed = true
    self.OnDamageTaken:Destroy()
    self.Died:Destroy()
    self.Destroyed:Fire()
    self.Destroyed:Destroy()
end

return DamagableObject