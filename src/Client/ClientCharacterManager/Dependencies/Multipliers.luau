local Multipliers = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

-- function Multipliers.Start(MultipliersFolder : Folder)
-- 	local Player = Players.LocalPlayer
-- 	local Character = Player.Character
-- 	local Humanoid = Character and Character:FindFirstChild("Humanoid")
-- 	local Camera = workspace.CurrentCamera
	
-- 	local ExistingMultipliers = {}

-- 	local CurrentMultipliers = {
-- 		-- Speed = {
-- 		-- 	Default = function()
-- 		-- 		return Character and Humanoid and Humanoid:GetAttribute("BaseSpeed") or StarterPlayer.CharacterWalkSpeed
-- 		-- 	end;

-- 		-- 	Set = function(Value)
-- 		-- 		if Humanoid and Humanoid.WalkSpeed ~= Value then
-- 		-- 			Humanoid.WalkSpeed = Value
-- 		-- 		end
-- 		-- 	end;
-- 		-- }, 
-- 		FieldOfView = {
-- 			Default = function()
-- 				return Camera:GetAttribute("BaseFOV") or 70
-- 			end;

-- 			Set = function(Value)
-- 				if Camera.FieldOfView ~= Value then
-- 					Camera.FieldOfView = Value
-- 				end
-- 			end;
-- 		}
-- 	} :: Table

-- 	for Multiplier : Type, _ in CurrentMultipliers do
-- 		local NewMultiplier = Character and MultipliersFolder and MultipliersFolder:WaitForChild(Multiplier, 20)

-- 		if NewMultiplier then
-- 			ExistingMultipliers[Multiplier] = NewMultiplier
-- 		end
-- 	end

-- 	return RunService.RenderStepped:Connect(function()
-- 		for i : Type, CurrentMultiplier : Folder in ExistingMultipliers do
-- 			local MultiplierFunction = CurrentMultipliers[i] :: Contents
-- 			local CurrentValue = MultiplierFunction.Default()

-- 			if CurrentValue then
-- 				local Value = CurrentValue

-- 				for _, SelectedMultiplier : NumberValue in CurrentMultiplier:GetChildren() do
-- 					Value *= SelectedMultiplier.Value
-- 				end

-- 				MultiplierFunction.Set(Value)
-- 			end
-- 		end
-- 	end)
-- end

type Type = "Speed" | "FieldOfView"

type Contents = {
	Default : () -> number;
	Set : (Value : number) -> ();
}

type Table = {
	[Type] : Contents;
}

return Multipliers