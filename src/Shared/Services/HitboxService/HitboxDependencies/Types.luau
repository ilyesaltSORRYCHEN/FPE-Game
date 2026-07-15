--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Packages = Shared.Packages


local HitboxTypes = 0
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local Signal	= require(Packages.Signal)

export type TaggedObject   = {TaggedAt:Vector3?, TaggedPart: BasePart?}

export type HitboxParams<Mode, Target, SearchResult = any> = {
    Mode: Mode,                              -- The hitbox mode, determining the shape of the spatial query (Box, Sphere)
    Target: Target,                          -- The hitbox target, (Living which only accepts character models with humanoids, or Object which accepts any basepart ) 
    
    OverlapParams: OverlapParams?,           -- The overlap params, it defaults to the HurtboxFolder

    OriginPart: BasePart?,                   -- The origin part, which is used for velocity prediction and can be offset with CFrameOffset. If not set, then the origin would be (0, 0, 0) and there would be no velocity prediction, meaning CFrameOffset is just the CFrame

    VisualizeHitbox: boolean?,               -- Visualize Hitbox, to render the shape of the hitbox for debugging purposes

    SearchFunction: ((BasePart) -> (SearchResult?)) | nil -- The function used to return the character model from the part queried, used only when the mode is Living

}

export type HitboxModuleInstance<Mode, Target, SearchResult = any> = {
	Start			 : (self:HitboxModuleInstance<Mode,Target, SearchResult>, HitboxData:HitboxData<Mode>, Duration: number?, MaxHitCount: number?, Debounce: number?) -> (), 
	Stop			 : (self:HitboxModuleInstance<Mode,Target, SearchResult>) -> (),

    Destroy          : (self:HitboxModuleInstance<Mode,Target, SearchResult>) -> (),

    Started          : boolean,
	
    HitboxParams     : HitboxParams<Mode, Target, SearchResult>,

	OnHit 	         : OnHitSignal<Mode, Target, SearchResult>, 
	OnHitboxBegan	 : Signal.Signal<>, 
	OnHitboxEnded	 : Signal.Signal<>,
    DisableVelocityPrediction : boolean?,
	

	---PRIVATE:
	_hitConn	     : RBXScriptConnection?,
    _janitor         : Janitor.Janitor
}


type EntityOnHitSignal<V> =  Signal.Signal<V>
type ObjectHitSignal   =  Signal.Signal<BasePart>

export type function OnHitSignal(mode: type, target: type, searchResult: type)
    if target == types.singleton("Entity") then
        if searchResult:is("nil") then
            error("Search result can't be nil")
        end
        return EntityOnHitSignal(searchResult)
    end

    if target == types.singleton("Object") then
        return ObjectHitSignal
    end

    error("Cast target must either be Living or Objects")
    return types.never
end

type Params = typeof(OverlapParams.new())
type CFrame = typeof(CFrame.new())
type Vector3 = typeof(Vector3.new())

export type function HitboxData(t: type)
    local tab = types.newtable()

    if t == types.singleton("Box") then
		tab:setproperty(types.singleton("CFrameOffset"), CFrame)
		tab:setproperty(types.singleton("Size"), Vector3)
        return tab
    end
    if t == types.singleton("Sphere") then
		tab:setproperty(types.singleton("PositionOffset"), Vector3)
        tab:setproperty(types.singleton("Radius"), types.number)
        return tab
    end
    error(`Cast mode must either be Raycast, Blockcast, or Spherecast`)
    return types.never
end

return HitboxTypes
