--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TypeDefinitions = require(ReplicatedStorage.Shared.Packages.FastCast2.TypeDefinitions)
local FastCastTypeDefinitions = require(ReplicatedStorage.Shared.Packages.FastCast2.TypeDefinitions)
local _Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local _Signal	= require(game.ReplicatedStorage.Shared.Packages.Signal)
local _CastEnum = require(script.Parent.CastEnum)

export type CastMode = _CastEnum.CastMode
export type CastTarget = _CastEnum.CastTarget

export type Raycast = _CastEnum.Raycast
export type Spherecast = _CastEnum.Spherecast
export type Blockcast = _CastEnum.Blockcast

export type Caster<Mode, Target> = {
    OnHit: OnHitSignal<Mode,Target>,
    CastBehavior: FastCastTypeDefinitions.FastCastBehavior,
    
    _isDestroyed: boolean,
    _caster: FastCastTypeDefinitions.Caster,
    _conns: {RBXScriptConnection},
    _janitor: _Janitor.Janitor,
    _castMode: Mode,
    _castTarget: CastTarget,

    Cast: (Caster<Mode,Target>, CastData<Mode>, ExtraData: any) -> (),
    Destroy: (Caster<Mode,Target>) -> ()
}

export type FastCastBehavior = FastCastTypeDefinitions.FastCastBehavior
type Vector3 = typeof(Vector3.new())

export type function CastData(t: type)
    local tab = types.newtable()
    tab:setproperty(types.singleton("Origin"), Vector3)
    tab:setproperty(types.singleton("Direction"), Vector3)
    tab:setproperty(types.singleton("Speed"), types.number)

    if t == types.singleton("Raycast") then
        return tab
    end
    if t == types.singleton("Blockcast") then
        tab:setproperty(types.singleton("Size"), Vector3)
        return tab
    end
    if t == types.singleton("Spherecast") then
        tab:setproperty(types.singleton("Radius"), types.number)
        return tab
    end
    error(`Cast mode must either be Raycast, Blockcast, or Spherecast`)
    return types.never
end


type ActiveRayCastData = TypeDefinitions.ActiveCastData
type ActiveBlockcastData = TypeDefinitions.ActiveBlockcastData
type ActiveSpherecastData = TypeDefinitions.ActiveSpherecastData


export type function ActiveCastData(t: type)
    if t == types.singleton("Raycast") then
        return ActiveRayCastData
    end
    if t == types.singleton("Blockcast") then
        return ActiveBlockcastData
    end
    if t == types.singleton("Spherecast") then
        return ActiveSpherecastData
    end
    error(`Cast mode must either be Raycast, Blockcast, or Spherecast`)
    return types.never
end

type LivingOnHitSignal<T> =  _Signal.Signal<Humanoid, ActiveCastData<T>, RaycastResult, Vector3>
type ObjectHitSignal<T>   =  _Signal.Signal<ActiveCastData<T>, RaycastResult, Vector3>

export type function OnHitSignal(mode: type, target: type)
    if target == types.singleton("Living") then
        return LivingOnHitSignal(mode)
    end

    if target == types.singleton("Object") then
        return ObjectHitSignal(mode)
    end

    error("Cast target must either be Living or Objects")
    return types.never
end

export type CanPierceFunc<T>   =  (ActiveCastData<T>, RaycastResult, Vector3) -> (true)

return 0