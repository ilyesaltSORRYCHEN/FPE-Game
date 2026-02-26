--!strict
local RunService   = game:GetService("RunService")
local Players 	   = game:GetService("Players")
local uis		   = game:GetService('UserInputService')
local Player	   = game.Players.LocalPlayer :: Player

local windowfocused : boolean = true

local camera	: Camera = workspace.CurrentCamera

local ClientInit = {}



--[[
	Initializes camera effects, such as the camera following the characters' animations slightly.
]]
function ClientInit.Initialize()
	
	--Offset and zoom limits.
	Player.CameraMinZoomDistance = 8
	Player.CameraMaxZoomDistance = 20

	local OFFSET = Vector3.new(2, 1, 0)


	RunService.RenderStepped:Connect(function()
		camera.CFrame = camera.CFrame:Lerp(
			camera.CFrame * CFrame.new(OFFSET),
			1
		)
	end)
	
	
	--Fix the camera freaking out bug when tabbing out.
	uis.WindowFocusReleased:Connect(function()
		windowfocused = false
	end)


	uis.WindowFocused:Connect(function()
		windowfocused = true
	end)



	--Make the camera follow animations.
	RunService:BindToRenderStep("FollowHead", Enum.RenderPriority.Camera.Value + 2, function(DeltaTime: number)
		if not windowfocused then return end
		if not Player.Character then
			return
		end

		local Head : Bone = Player.Character:FindFirstChild("RootPart") :: Bone
		if not Head then return end
		local RootPart = Player.Character.RootPart
		if not RootPart then return end
		local Humanoid : Humanoid = Player.Character:FindFirstChildWhichIsA("Humanoid", true) :: Humanoid
		if Head then Head = Head:FindFirstChild("Head", true) or Head:FindFirstChild("head", true) :: Bone end
		if not Head or not RootPart then return end
		local ObjectSpace = RootPart.CFrame:ToObjectSpace(Head.WorldCFrame)
		Humanoid.CameraOffset = Humanoid.CameraOffset:Lerp(ObjectSpace.Position + Vector3.new(0, 2, 0), DeltaTime * 50)
	end)
	
	
end



return ClientInit
