local HitboxServiceUtils = {}
local HttpService		 = game:GetService("HttpService")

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
function HitboxServiceUtils.Fire<Args...>(Signal : RBXScriptConnection, ...: Args...): ()
	if Signal then 
		Signal:Fire(...); 
	end;
end;

---Create a new hitbox visualizer part.
function HitboxServiceUtils.CreateVisualizerPart(self : Types.HitboxModuleInstance, HITBOX_CFRAME : CFrame) : (BasePart)
	local VisualizerPart = Instance.new("Part")
	VisualizerPart.CanQuery 	= false 
	VisualizerPart.Anchored 	= true 
	VisualizerPart.CFrame	    = HITBOX_CFRAME
	VisualizerPart.Size 		= self.HitboxData.HitboxSize 
	VisualizerPart.Transparency = 0.8 
	VisualizerPart.CanCollide   = false 
	VisualizerPart.Material	    = Enum.Material.Neon 
	VisualizerPart.Color 		= Color3.new(1, 0, 0)
	VisualizerPart.Parent 		= workspace
	 
	return VisualizerPart :: (BasePart);
end;


---Returns whether a given part is part of a living entity.
function HitboxServiceUtils.ReturnIsLiving(Obj : BasePart?) : (Humanoid?)
	
	if Obj:IsA("Model") then 
		return Obj:FindFirstChildWhichIsA("Humanoid") :: (Humanoid?)
	end;

	return Obj:FindFirstAncestorOfClass("Model"):FindFirstChildWhichIsA("Humanoid") :: (Humanoid?);
end;



return HitboxServiceUtils
