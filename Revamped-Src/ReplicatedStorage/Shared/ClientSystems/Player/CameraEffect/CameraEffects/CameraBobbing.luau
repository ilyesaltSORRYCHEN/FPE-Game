type EffectNames	   = "Movement Bobbing"

return function(_activeeffects : {[EffectNames] : boolean}, lerp)
	local Players             = game:GetService('Players')
	local RunService 	      = game:GetService('RunService')
	local UserInputService    = game:GetService('UserInputService')
	
	local Connection : RBXScriptConnection
	local Player			 = Players.LocalPlayer
	local Character  		 = Player.Character or Player.CharacterAdded:Wait()
	local HumanoidRootPart   = Character.PrimaryPart or Character:WaitForChild("HumanoidRootPart") :: BasePart
	local Hum				 = Character:WaitForChild("Humanoid") :: Humanoid
	local Head  			 = Character:WaitForChild("Head") :: BasePart

	Player.CharacterAdded:Connect(function(newchar : {HumanoidRootPart : BasePart, Humanoid : Humanoid})
		Hum = newchar:WaitForChild("Humanoid")
		HumanoidRootPart = newchar:WaitForChild("HumanoidRootPart")
		Head = newchar:WaitForChild("Head")
	end)
	local CurrentCamera      = workspace.CurrentCamera
	local Turn = 0

	Connection = RunService.RenderStepped:Connect(function()
		
	end)

	
	_activeeffects["Movement Bobbing"] = true
	
	return Connection
end
