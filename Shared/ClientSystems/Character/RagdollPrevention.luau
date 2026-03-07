local BugFixes = {}

local Players = game:GetService("Players")

function BugFixes.Start(_)
	local Player = Players.LocalPlayer
	local Character = Player.Character
	local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid
	
	if Humanoid then
		local function Fix()
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
		end;
		
		Fix()
		Humanoid.StateChanged:Connect(Fix)
	end;
end;

return BugFixes