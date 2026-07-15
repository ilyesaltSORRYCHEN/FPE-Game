--!strict


--[[
	Module responsible for clientside effects that are constant, such as
	smartbone initialization or the camera following the character's ehad.

]]
local RunService   = game:GetService("RunService")
local Players 	   = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Smartbone			= require(ReplicatedStorage.Shared.Packages.SmartBone)
Smartbone.Start()

local Player	   = Players.LocalPlayer :: Player

local windowFocused : boolean = true

--[[
	Some effects that are constant across all characters,
	also handles rebinding the shiftlock key to ctrls.
]]
local ClientInit = {}


--[[
	Initializes camera effects, such as the camera following the characters' animations slightly.
]]
function ClientInit.Init()
	local Camera = workspace.CurrentCamera :: Camera

	--Offset and zoom limits.
	Player.CameraMinZoomDistance = 8
	Player.CameraMaxZoomDistance = 30

	--Fix the camera freaking out bug when tabbing out.
	UserInputService.WindowFocusReleased:Connect(function()
		windowFocused = false
	end)


	UserInputService.WindowFocused:Connect(function()
		windowFocused = true
	end)


	Player.CharacterAdded:Connect(function(Char : Model)
		RunService:UnbindFromRenderStep("FollowHead")
		local rootPart  = Char:WaitForChild("RootPart", 6) :: BasePart
		local humanoid  = Char:WaitForChild("Humanoid", 6) :: Humanoid
		if not rootPart or not humanoid then 
			return;
		end;
		
		local head : Bone
		
		for _, Bone in rootPart:GetDescendants() do
			if Bone:IsA("Bone") then
				if Bone:GetAttribute("Custom") and Bone:GetAttribute("Custom") == "Head" then
					head = Bone
				else
					head = (rootPart:FindFirstChild("Head", true) :: Bone or rootPart:FindFirstChild("head", true) :: Bone)
				end
			end
		end

		--Make the camera follow animations.
		RunService:BindToRenderStep("FollowHead", Enum.RenderPriority.Camera.Value + 2, function(DeltaTime: number)
			if not windowFocused or (1 / DeltaTime < 30)  then 
				return;
			end;
			
			local objectSpace = rootPart.CFrame:ToObjectSpace(head.WorldCFrame)
			humanoid.CameraOffset = humanoid.CameraOffset:Lerp(objectSpace.Position + Vector3.new(2, -4, 0), DeltaTime * 50)
			--Camera.CFrame = Camera.CFrame:Lerp(Camera.CFrame * CFrame.new(Vector3.new(2, -4, 0)), DeltaTime--[[ * 50]])
		end)
	end)
end;



return ClientInit
