local HitboxServiceUtils = {}
local HttpService		 = game:GetService("HttpService")
local Types				 = require(script.Parent.Types)

local CF_ZERO:CFrame = CFrame.new(vector.zero)


function HitboxServiceUtils.GenerateHitboxID(): string
	return (HttpService:GenerateGUID()):gsub('-', '') :: string;
end;



--Discconect a given connection.
function HitboxServiceUtils.Disconnect(Connection:Types.Signal): ()
	if Connection and Connection.Connected then Connection:Disconnect() end;
end;


--Safely fire a signal.
function HitboxServiceUtils.Fire<Args...>(Signal:Types.Signal, ...: Args...): ()
	if Signal::boolean then Signal:Fire(...)  end
end;


--Create a new Hitbox Tag object.
function HitboxServiceUtils.NewHitboxTagObj(Hitbox : Types.HitboxModuleInstance, BasePart: BasePart): Types.TaggedObject
	return {TaggedAt = BasePart.Position, TaggedPart = BasePart, TaggedBy = Hitbox} :: Types.TaggedObject;
end;




--Returns whether a given part  is a part of a living entity.
function HitboxServiceUtils.ReturnIsLiving(Obj : BasePart?):boolean
	
	if Obj:IsA("Model") then 
		return Obj:FindFirstChildWhichIsA("Humanoid") ~= nil 
	end
	return Obj:FindFirstAncestorOfClass("Model"):FindFirstChildWhichIsA("Humanoid") :: boolean;
end;



return HitboxServiceUtils
