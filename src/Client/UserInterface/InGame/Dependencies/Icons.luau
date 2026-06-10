--!strict

local Icons = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local UtilFolder = Shared.Utilities
local Packages = Shared.Packages

local Utilities = require(UtilFolder.Utilities)
local Janitor = require(Packages.Janitor)


local Connections = {
	Ancestry = {} :: {IconTemplate};
	Health = {} :: {IconTemplate};
}


local function AddConnection(Type : "Ancestry" | "Health", PlayerName : string, ...)
	Connections[Type][PlayerName] = ...
end

function Icons:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	local GameUI = PlayerGui:WaitForChild("GameUI", 20) :: typeof(PlayerGui.GameUI)
	
	local Survivors = workspace.Players.Survivors
	local Corpses = workspace.Map.Game.Corpses
	
	Survivors.ChildAdded:Connect(function(NewSurvivor)
		repeat task.wait()until NewSurvivor:FindFirstChild("Humanoid")
		local Humanoid = NewSurvivor:FindFirstChild("Humanoid") :: Humanoid
		
		local GameFrame = GameUI:WaitForChild("Game", 15) :: typeof(script.Parent.Parent.Init.Game)
		local NewIcon = script:FindFirstChildOfClass("Frame"):Clone()
		local Frame = NewIcon.Frame
		
		local SurvivorName = NewSurvivor:GetAttribute("Player") or NewSurvivor.Name
		
		NewIcon.Name = SurvivorName
		NewIcon.Parent = GameFrame.Players
		
		Frame.Player.Text = SurvivorName
		
		local HealthBar = Frame.Healthbar
		
		AddConnection("Ancestry", NewSurvivor.Name, NewSurvivor.AncestryChanged:Connect(function(MovingSurvivor, NewAncestor)
			if MovingSurvivor == NewSurvivor and NewAncestor ~= Corpses then
				NewIcon:Destroy()
			end
		end))
		
		AddConnection("Health", NewSurvivor.Name, Humanoid.HealthChanged:Connect(function(NewHealth)
			HealthBar.Amount.Text = `{math.floor(100 / (Humanoid.MaxHealth / NewHealth))}x`
			Utilities:TweenBar(HealthBar.Bar, {
				["Min"] = NewHealth;
				["Max"] = Humanoid.MaxHealth;
			})
			
			if NewHealth <= 0 then
				HealthBar.Amount.Text = `0x`
				HealthBar.Bar.Size = UDim2.fromScale(0, 1)
				Connections.Health[NewSurvivor.Name]:Disconnect()
			end
		end))
	end)
	
	Players.PlayerRemoving:Connect(function(LeavingPlayer)
		for _, ConnectionType in Connections do
			for PlayerName, Connection in ConnectionType do
				if LeavingPlayer.Name == PlayerName then
					Connection:Disconnect()
				end
			end
		end
	end)
end


type IconTemplate = typeof(script.PlayerIcon)


return Icons