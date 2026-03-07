local Spawner = {}

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Libraries = ReplicatedStorage:FindFirstChild("Libraries")

local Debounce = false

function Spawner.Init(_)
	if RunService:IsServer() then
		local NewMachine = script:FindFirstChild("Machine"):Clone()
		local SpawnButton = NewMachine:FindFirstChild("SpawnButton")
		local SizeButton = NewMachine:FindFirstChild("SizeButton")

		NewMachine.Parent = workspace

		SpawnButton.ProximityPrompt.MaxIndicatorDistance = SpawnButton.ProximityPrompt.MaxActivationDistance / 2
		SpawnButton.ProximityPrompt.Triggered:Connect(function()
			if not Debounce then
				Debounce = true

				for _, Sound: Sound in NewMachine.SpawnAttachment:GetChildren() do
					if Sound:IsA("Sound") then
						Sound:Play()
					end
				end

				local NewDummy = script.Dummy:Clone() :: Model
				
				NewDummy.Parent = workspace.Players.Survivors

				task.delay(0.8, function()
					Debounce = false
				end)

				NewDummy.Humanoid.Died:Connect(function()
					NewDummy.Parent = workspace.Map.Corpses
					task.delay(5, function()
						NewDummy:Destroy()
					end)
				end)
			end
		end)
	end
end

return Spawner
