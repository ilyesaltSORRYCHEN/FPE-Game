--!strict
local HitboxServiceUtils = {}
local HttpService		 = game:GetService("HttpService")

local HitboxEnum = require(script.Parent.HitboxEnum)
local Types				 = require(script.Parent.Types)

function HitboxServiceUtils.GenerateHitboxID() : (string)
	return (HttpService:GenerateGUID()):gsub('-', '') :: (string);
end;



---Discconect a given connection.
function HitboxServiceUtils.Disconnect(Connection : RBXScriptConnection): ()
	if Connection and Connection.Connected then
		Connection:Disconnect();
	end;
end;


---Safely fire a signal.
function HitboxServiceUtils.Fire<Args...>(Signal : RBXScriptSignal?, ...: Args...): ()
	if Signal then 
		Signal:Fire(...); 
	end;
end;

local ModeToPartType = {
	["Box"] = Enum.PartType.Block,
	["Sphere"] = Enum.PartType.Ball
}

---Create a new hitbox visualizer part. Turned off type checking for HitboxParams and HitboxData because the stupid type-solver said it's too complex to type check
function HitboxServiceUtils.VisualizeHitbox(Origin: CFrame, HitboxParams: any, HitboxData: any) : (BasePart)
	local cframe
	local size
	if HitboxParams.Mode == HitboxEnum.Modes.Box then
		cframe = Origin * (HitboxData :: Types.HitboxData<HitboxEnum.Box>).CFrameOffset
		size = (HitboxData :: Types.HitboxData<HitboxEnum.Box>).Size
		
	elseif HitboxParams.Mode == HitboxEnum.Modes.Sphere then
		local posOffset = (HitboxData :: Types.HitboxData<HitboxEnum.Sphere>).PositionOffset
		local radius = (HitboxData :: Types.HitboxData<HitboxEnum.Sphere>).Radius

		cframe = Origin + posOffset
		size = Vector3.new(radius, radius, radius)
	end


	local VisualizerPart = Instance.new("Part")
	VisualizerPart.CanCollide   = false 
	VisualizerPart.CanQuery 	= false 
	VisualizerPart.Anchored 	= true 
	VisualizerPart.CFrame	    = cframe :: CFrame
	VisualizerPart.Size 		= size :: Vector3
	VisualizerPart.Shape        = ModeToPartType[HitboxParams.Mode]
	VisualizerPart.Transparency = 0.8 
	VisualizerPart.Color 		= Color3.new(1, 0, 0)
	VisualizerPart.Parent 		= workspace
	VisualizerPart:AddTag("CantTouch")
	task.delay(1, VisualizerPart.Destroy, VisualizerPart)

	return VisualizerPart :: (BasePart);
end;



return HitboxServiceUtils
