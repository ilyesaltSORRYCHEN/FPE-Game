--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DamageTypes = require(script.Parent.DamageTypes)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local MultiplierService = require(ReplicatedStorage.Shared.Services.MultiplierService.MultiplierService)

local DamagableObject = {}
DamagableObject.__index = DamagableObject


function DamagableObject.new(maxHealth: number, id: string?): DamageTypes.DamagableObject
    local self = {
        MaxHealth = maxHealth,
        DamageMultiplier = MultiplierService.new(1),
        OnDamageTaken = Signal.new(),
        Died = Signal.new(),
        Destroyed = Signal.new(),
        CanDamage = nil,
        IsDead = false,
        Id = id,
        _destroyed = false,
        _health = maxHealth
    }
    return setmetatable(self, DamagableObject) :: DamageTypes.DamagableObject
end

function DamagableObject.TakeDamage(self: DamageTypes.DamagableObject, amount: number, damageSource: DamageTypes.DamageSource<any>?)
    if self._destroyed then
        warn(debug.traceback(`Damagable object is already destroyed`))
        return
    end

    if self.CanDamage then
        if not self.CanDamage(amount, damageSource) then
            return
        end
    end

    local fullAmount = amount
    fullAmount *= self.DamageMultiplier:GetValue()
    
    if damageSource then
        fullAmount *= damageSource.DamageMultiplier:GetValue()
    end
    
    local newHealth = math.max(self._health - fullAmount, 0)
    self._health = newHealth
    self.OnDamageTaken:Fire(fullAmount)
    
    if damageSource then
        damageSource.OnDamageDealt:Fire(fullAmount, self.Id)
    end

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
    self.DamageMultiplier:ClearMultipliers()
end

return DamagableObject