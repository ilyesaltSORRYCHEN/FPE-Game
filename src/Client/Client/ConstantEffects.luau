--!strict
local RunService   = game:GetService("RunService")
local Players 	   = game:GetService("Players")
local UserInputServ= game:GetService("UserInputService")


local Player	   = Players.LocalPlayer :: Player

local windowfocused : boolean = true

const KEYS   			 = "LeftControl,RightControl"
local mouseLockController = Player.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("CameraModule"):WaitForChild("MouseLockController")


--[[
	Some effects that are constant across all characters,
	also handles rebinding the shiftlock key to ctrls.
	TODO: This is pretty bad though, just in general :p
]]
local ClientInit = {}






local obj : StringValue? = mouseLockController:FindFirstChild("BoundKeys") :: StringValue?

if obj then
	obj.Value = KEYS
else
	obj = Instance.new("StringValue")
	obj.Name = "BoundKeys"
	obj.Value = KEYS
	obj.Parent = mouseLockController
end;




--[[
	Initializes camera effects, such as the camera following the characters' animations slightly.
]]
function ClientInit.Init()
	
	--Offset and zoom limits.
	Player.CameraMinZoomDistance = 8
	Player.CameraMaxZoomDistance = 30

	local Char   = Player.Character or Player.CharacterAdded:Wait()

	
	
	--Fix the camera freaking out bug when tabbing out.
	UserInputServ.WindowFocusReleased:Connect(function()
		windowfocused = false
	end)


	UserInputServ.WindowFocused:Connect(function()
		windowfocused = true
	end)


	Player.CharacterAdded:Connect(function(Char : Model)
		RunService:UnbindFromRenderStep("FollowHead")
		local RootPart : BasePart = Char:WaitForChild("RootPart", 6) :: BasePart
		local Humanoid : Humanoid = Char:WaitForChild("Humanoid", 6) :: Humanoid
		if not RootPart or not Humanoid then 
			return;
		end;
		local Head : Bone = (RootPart:FindFirstChild("Head", true) :: Bone or RootPart:FindFirstChild("head", true) :: Bone)

		
		
		--Make the camera follow animations.
		RunService:BindToRenderStep("FollowHead", Enum.RenderPriority.Camera.Value + 2, function(DeltaTime: number)
			if not windowfocused or (1 / DeltaTime < 30)  then 
				return;
			end;


			local ObjectSpace = RootPart.CFrame:ToObjectSpace(Head.WorldCFrame)
			Humanoid.CameraOffset = Humanoid.CameraOffset:Lerp(ObjectSpace.Position + Vector3.new(0, -4, 0), DeltaTime * 50)
		end)
	end)
end;



return ClientInit
