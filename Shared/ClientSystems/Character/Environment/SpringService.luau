--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService	    = game:GetService('RunService')

local Utilities 	    = require(ReplicatedStorage.Shared.Utilities.Utilities)
local SoundUtils 	    = require(ReplicatedStorage.Shared.Utilities.SoundUtilities)

local ObstacleService = {}



local SPRING_FADE_OBJECT = {
	["Tween"] = {
		["FadeTime"] = 3,
		["Delay"] 	 = 0

	},
	["Color"] = {
		["Fill"] = Color3.new(1, 1, 1),
		["Outline"] = Color3.new(1, 1, 1)
	},
	["Transparency"] = {
		["Fill"] = 1,
		["Outline"] = 0
	}
};
local function __index(self : SpringObject, index : string) : (any?)
	if not rawget(self, index)  then
		return self.spring[index] :: (any?)
	else 
		return self[index] :: (any?)
	end;
end;


--Construct a new spring object.
local function _constructspringobject(Spring : UnionOperation) : (SpringObject)
	return setmetatable({
		spring  = Spring;
		enabled = true
	}, {__index = __index});
end;

--[[
	Initializes the games' map obstacles.
	Such as springs, void, etc..
]]
function ObstacleService.Refresh(Hum : Humanoid)
	local Connections : {RBXScriptConnection} = {}
	local SavedJumpPower : number = Hum.JumpPower
	
	local params = RaycastParams.new() params.FilterType = Enum.RaycastFilterType.Include params.FilterDescendantsInstances = {Hum.Parent :: Model}

	

	for _, spring : any in workspace:GetDescendants() do 
		if spring.Name ~= "Pad" or not spring:IsA("BasePart") then continue end 
		local SpringObject : SpringObject = _constructspringobject(spring :: UnionOperation)
		
		table.insert(Connections, RunService.RenderStepped:Connect(function()
			local ray : RaycastResult? = workspace:Raycast(spring.Position, Vector3.new(0, 5, 0), params)
			if ray then 
				
				if not SpringObject.enabled then 
					return;
				end;
				--Flash the spring and play the sound.
				Utilities:Flash(spring 		:: Model, SPRING_FADE_OBJECT)
				SoundUtils.PlaySound(spring :: BasePart, ReplicatedStorage.Shared.Assets.Sounds.SFX.Spring, true)
				
				--Force the humanoid to jump
				Hum.JumpPower = spring:GetAttribute("SpringStrength") or 140
				Hum:ChangeState(Enum.HumanoidStateType.Jumping)
				
				--Disable the spring, and then re-enable it 2 seconds later.
				SpringObject.enabled = false
				task.delay(0.2, function()
					Hum.JumpPower = SavedJumpPower
				end)
				
				task.delay(2, function()
					SpringObject.enabled = true
				end)
				
			end
		end))

	end
	
	Hum.Destroying:Once(function()
		Utilities.DisconnectConnections(Connections)
	end)
	
end;

type SpringObject = {
	enabled : boolean,
	spring  : UnionOperation	
}

return ObstacleService



