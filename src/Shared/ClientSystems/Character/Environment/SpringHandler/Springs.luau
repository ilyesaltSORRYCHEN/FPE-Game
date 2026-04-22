--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService	    = game:GetService('RunService')

local Utilities 	    = require(ReplicatedStorage.Shared.Utilities.Utilities)
local SoundUtils 	    = require(ReplicatedStorage.Shared.Utilities.SoundUtilities)
local CONFIG			= require(script.Parent.Config.Config)


local ObstacleService = {}


--Construct a new spring object.
local function _constructspringobject(Spring : UnionOperation) : (SpringObject)
	return setmetatable({
		spring  = Spring;
		enabled = true
	}, {__index = Spring}) :: (SpringObject); 
end;

--[[
	Initializes the games' map obstacles.
	Such as springs, void, etc..
]]
function ObstacleService:Init(Hum : Humanoid)
	local Connections : {RBXScriptConnection} = {}
	local SavedJumpPower : number = Hum.JumpPower
	
	local params = RaycastParams.new() params.FilterType = Enum.RaycastFilterType.Include params.FilterDescendantsInstances = {Hum.Parent :: Model}
	
	
	workspace.DescendantAdded:Connect(function(spring : any)
		if spring.Name ~= "Pad" or not spring:IsA("BasePart") then
			return;
		end;
		
		local SpringObject : SpringObject = _constructspringobject(spring :: UnionOperation)

		table.insert(Connections, RunService.RenderStepped:Connect(function()
			if not SpringObject.enabled then 
				return;
			end;
			
			local ray : RaycastResult? = workspace:Raycast(spring.Position, Vector3.new(0, 5, 0), params)
			if ray then 
				
				--Flash the spring and play the sound.
				Utilities:Flash((spring :: any) 		:: Model, CONFIG.SPRING_FADE_OBJECT)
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
			end;
		end))


	end)
end;

type SpringObject = setmetatable<{
	enabled : boolean,
	spring  : UnionOperation
}, {__index : UnionOperation}>

return ObstacleService



