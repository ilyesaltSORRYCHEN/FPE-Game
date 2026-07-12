local SPHERE = script:WaitForChild("Sphere")
local FLOOR = script:WaitForChild("Floor")
local VFORCE = script:WaitForChild("VectorForce")
local BGYRO = script:WaitForChild("BodyGyro")

local function initObjects(self)
	local hrp = self.HRP
	local humanoid = self.Humanoid
	
	local sphere = SPHERE:Clone()
	sphere.Parent = self.Character
	
	local floor = FLOOR:Clone()
	floor.Parent = self.Character
	
	local isR15 = (humanoid.RigType == Enum.HumanoidRigType.R15)
	local height = isR15 and (humanoid.HipHeight + 0.05) or 2
	
	local weld = Instance.new("Weld")
	weld.C0 = CFrame.new(0, -height, 0.1)
	weld.Part0 = hrp
	weld.Part1 = sphere
	weld.Parent = sphere
	
	local weld2 = Instance.new("Weld")
	weld2.C0 = CFrame.new(0, -(height + 1.5), 0)
	weld2.Part0 = hrp
	weld2.Part1 = floor
	weld2.Parent = floor
	
	local gyro = BGYRO:Clone()
	gyro.CFrame = hrp.CFrame
	gyro.Parent = hrp
	
	local vForce = VFORCE:Clone()
	vForce.Attachment0 = isR15 and hrp:WaitForChild("RootRigAttachment") or hrp:WaitForChild("RootAttachment")
	vForce.Parent = hrp
	
	return sphere, gyro, vForce, floor
end

return initObjects