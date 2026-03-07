--!strict

local HitboxUtils = {}

local ParamHandler = {
	["OverlapParams"] = OverlapParams,
	["RaycastParams"] = RaycastParams
	
} :: {["OverlapParams" | "RaycastParams"] : OverlapParams | RaycastParams}

--[[
	Returns overlap/raycast params that ONLY hit exes.
]]
function HitboxUtils.ExeOnlyHitbox(Params : "OverlapParams" | "RaycastParams") : (OverlapParams | RaycastParams)
	if not Params or not ParamHandler[Params] then return OverlapParams.new() end
	
	local ExeOnlyParams : OverlapParams | RaycastParams = ParamHandler[Params].new() :: OverlapParams | RaycastParams
	
		
	ExeOnlyParams.FilterType = Enum.RaycastFilterType.Include	
	ExeOnlyParams.FilterDescendantsInstances = {workspace.Players.Executioners}
	return ExeOnlyParams :: (OverlapParams | RaycastParams);
end;

return HitboxUtils
