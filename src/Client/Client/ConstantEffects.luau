--!strict


--[[
	Module responsible for clientside effects that are constant, such as
	smartbone initialization or the camera following the character's ehad.

]]
local RunService   = game:GetService("RunService")
local Players 	   = game:GetService("Players")
local UserInputServ= game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Smartbone			= require(ReplicatedStorage.Shared.Packages.SmartBone)
Smartbone.Start()

local Player	   = Players.LocalPlayer :: Player

local windowFocused : boolean = true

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

	--Fix the camera freaking out bug when tabbing out.
	UserInputServ.WindowFocusReleased:Connect(function()
		windowFocused = false
	end)


	UserInputServ.WindowFocused:Connect(function()
		windowFocused = true
	end)


	Player.CharacterAdded:Connect(function(Char : Model)
		RunService:UnbindFromRenderStep("FollowHead")
		local RootPart : BasePart = Char:WaitForChild("RootPart", 6) :: BasePart
		local Humanoid : Humanoid = Char:WaitForChild("Humanoid", 6) :: Humanoid
		if not RootPart or not Humanoid then 
			return;
		end;
		
		local head : Bone = (RootPart:FindFirstChild("Head", true) :: Bone or RootPart:FindFirstChild("head", true) :: Bone)



		--Make the camera follow animations.
		RunService:BindToRenderStep("FollowHead", Enum.RenderPriority.Camera.Value + 2, function(DeltaTime: number)
			if not windowFocused or (1 / DeltaTime < 30)  then 
				return;
			end;


			local ObjectSpace = RootPart.CFrame:ToObjectSpace(head.WorldCFrame)
			Humanoid.CameraOffset = Humanoid.CameraOffset:Lerp(ObjectSpace.Position + Vector3.new(0, -4, 0), DeltaTime * 50)
		end)
	end)
end;



return ClientInit
