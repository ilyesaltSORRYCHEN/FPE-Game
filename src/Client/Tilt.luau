local Tilt = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

function Tilt:Init()
	local Rot = CFrame.new()
	
	Player.CharacterAdded:Connect(function(Character : Model)
		RunService:UnbindFromRenderStep("CameraTilt")
		
		local function GetRollAngle()
			if not Character then
				return
			end
			
			if not Camera then
				return
			end
			
			if not Character:FindFirstChildOfClass("Humanoid") then
				return
			end
			
			local Humanoid = Character:FindFirstChildOfClass("Humanoid")

			if Camera and Humanoid then
				return -Camera.CFrame.RightVector:Dot(Humanoid.MoveDirection)
			end
		end
		
		RunService:BindToRenderStep("CameraTilt", Enum.RenderPriority.Camera.Value + 3, function(DeltaTime: number)
			if Camera.CameraType == Enum.CameraType.Custom then
				pcall(function()
					local Roll = GetRollAngle() * 2.5

					Rot = Rot:Lerp(CFrame.Angles(0, 0, math.rad(Roll)), 0.075)
					Camera.CFrame *= Rot
				end)
			end
		end)
	end)
end

return Tilt