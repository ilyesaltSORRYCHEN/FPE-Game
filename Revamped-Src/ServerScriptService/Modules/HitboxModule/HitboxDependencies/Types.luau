local Types = {}
local Signal	= require(script.Parent.Parent.HitboxDependencies.Signal)

--temporary signal to get type
local x = Signal.new()
type Params 		 = {["Living"]: (OverlapParams | RaycastParams), ["Objects"]: (OverlapParams | RaycastParams)}
type TaggedName		= string
export type HitboxData     = {HitboxCFrame:CFrame, HitboxSize:Vector3 | number, Params:OverlapParams | RaycastParams}



export type Signal 		= typeof(x)


export type TaggedObject   = {TaggedAt:Vector3, TaggedPart: BasePart}


export type Tagged 		= {[TaggedName]: TaggedObject}



export type HitboxModuleInstance = {
	Stop			 : Stop,
	Delay			 : number,
	HitboxData		 : HitboxData,
	Target			 : keyof<Params>, 
	Connections		 : {RBXScriptConnection},
	Start			 : Start, 
	VisualizeHitbox  : boolean,
	Tick		 	 : number, 
	OnTriggered 	 : Signal, 
	OnHitboxBegan	 : Signal, 
	OnHitboxEnded	 : Signal,
	Tagged			 : Tagged,
	MaxHitCount 	 : number,
	VelocityPrediction : number,
	HitboxMode : "Raycast" | "Box"
}

export type Start  		 = (self:HitboxModuleInstance, Origin:BasePart, Duration:number, HitboxData:HitboxData, ForceParams:OverlapParams) -> string
export type Stop 		 = (self:HitboxModuleInstance, HitboxID:string) -> ()
export type LivingEntity = Model & {Humanoid:Humanoid, Head:BasePart, HumanoidRootPart:BasePart, Torso:BasePart}


return Types
