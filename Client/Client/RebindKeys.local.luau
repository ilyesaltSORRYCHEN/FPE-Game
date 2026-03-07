local Players    		= game:GetService("Players")
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local Shared			= ReplicatedStorage.Shared

local Plr	 = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Mouse  = Plr:GetMouse()
local KEYS = "LeftControl,RightControl"
local mouseLockController = Players.LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("CameraModule"):WaitForChild("MouseLockController")



local obj = mouseLockController:FindFirstChild("BoundKeys")

if obj then
	obj.Value = KEYS
else
	obj = Instance.new("StringValue")
	obj.Name = "BoundKeys"
	obj.Value = KEYS
	obj.Parent = mouseLockController
end

