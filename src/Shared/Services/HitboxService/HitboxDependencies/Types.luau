local Types = {}
local Signal	= require(game.ReplicatedStorage.Shared.Packages.Signal)

--temporary signal to get type
type TaggedName		= string
export type Signal  = Signal.Signal<>
export type HitboxData     = {HitboxCFrame:CFrame, HitboxSize:Vector3 | number, Params:OverlapParams | RaycastParams}





export type TaggedObject   = {TaggedAt:Vector3?, TaggedPart: BasePart?}


export type Tagged 		= {[TaggedName]: TaggedObject}




export type HitboxModuleInstance = {
	Stop			 : Stop,
	Delay			 : number,
	HitboxData		 : HitboxData,
	Target			 : "Living" | "Objects", 
	Start			 : Start, 
	VisualizeHitbox  : boolean,
	Tick		 	 : number, 
	OnTriggered 	 : Signal.Signal<Model, BasePart | Model>, 
	OnHitboxBegan	 : Signal.Signal<Model>, 
	OnHitboxEnded	 : Signal.Signal<>,
	Tagged			 : Tagged,
	Name 			 : string;
	MaxHitCount 	 : number,
	VelocityPrediction : number,
	HitboxMode : "Raycast" | "Box",
	---PRIVATE:

	_connections	 : {[string] : RBXScriptConnection},
}

export type Start  		 = (self:HitboxModuleInstance, Origin:BasePart, Duration:number, HitboxData:HitboxData?, ForceParams:OverlapParams?) -> string
export type Stop 		 = (self:HitboxModuleInstance, HitboxID:string) -> ()


return Types
