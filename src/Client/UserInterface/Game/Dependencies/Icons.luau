--!strict

local Icons = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local UtilFolder = Shared.Utilities
local Packages = Shared.Packages

local Utilities = require(UtilFolder.Utilities)
local Janitor = require(Packages.Janitor)

local MainFolder = script.Parent.Parent.Parent
local UIHandler = require(MainFolder.UIHandler)

local Connections = {
	_ancestry = {};
	_health = {};
	_childremoved = {};
}


local function AddConnection(Type : ConnectionType, PlayerName : string, ...)
	Connections[`_{string.lower(Type)}`][PlayerName] = ...
end


local function GetConnection(Type : ConnectionType, PlayerName : string) : {RBXScriptConnection}
	return Connections[`_{string.lower(Type)}`][PlayerName]
end

local function RemoveConnection(Type : ConnectionType, PlayerName : string)
	Connections[`_{string.lower(Type)}`][PlayerName]:Disconnect()
	Connections[`_{string.lower(Type)}`][PlayerName] = nil
end

function Icons:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	local GameUI = PlayerGui:WaitForChild("GameUI", 20) :: typeof(PlayerGui.GameUI)
	
	local Survivors = workspace.Players.Survivors
	local Corpses = workspace.Map.Game.Corpses
	
	Survivors.ChildAdded:Connect(function(NewSurvivor)
		repeat task.wait() until NewSurvivor:FindFirstChild("Humanoid")
		
		local Humanoid = NewSurvivor:FindFirstChild("Humanoid") :: Humanoid
		
		local GameFrame = GameUI:WaitForChild("Game", 15) :: typeof(GameUI.Game)
		local newIcon = script:FindFirstChildOfClass("Frame"):Clone()
		local frame = newIcon.Frame
		
		local SurvivorName = NewSurvivor:GetAttribute("Player") or NewSurvivor.Name
		
		newIcon.Name = SurvivorName
		newIcon.Parent = GameFrame.Players
		
		frame.Player.Text = SurvivorName
		
		local healthBar = frame.Healthbar
		
		AddConnection("Ancestry", NewSurvivor.Name, NewSurvivor.AncestryChanged:Connect(function(affectedSurvivor, newParent)
			if affectedSurvivor == NewSurvivor and newParent ~= Corpses then
				newIcon:Destroy()
			end
		end))
		
		AddConnection("ChildRemoved", NewSurvivor.Name, NewSurvivor.ChildRemoved:Connect(function(removedChild)
			if removedChild == NewSurvivor.PrimaryPart or removedChild.Name == "HumanoidRootPart" then
				newIcon:Destroy()
			end
		end))
		
		AddConnection("Health", NewSurvivor.Name, Humanoid.HealthChanged:Connect(function(updatedHealth)
			local estimatedHealth = math.floor(100 / (Humanoid.MaxHealth / updatedHealth))
			healthBar.Amount.Text = `{estimatedHealth}x`
			healthBar.Bar.BackgroundColor3 = UIHandler.healthColors.Low:Lerp(UIHandler.healthColors.Full, estimatedHealth / 100)
			Utilities:TweenBar(healthBar.Bar, {
				Min = updatedHealth;
				Max = Humanoid.MaxHealth;
			})
			
			if updatedHealth <= 0 then
				healthBar.Amount.Text = `0x`
				healthBar.Bar.Size = UDim2.fromScale(0, 1)
				if GetConnection("Health", NewSurvivor.Name) then
					Connections._health[NewSurvivor.Name]:Disconnect()
				end
			end
		end))
	end)
	
	Players.PlayerRemoving:Connect(function(LeavingPlayer)
		for _, ConnectionType : {RBXScriptConnection} in Connections do
			for PlayerName : string, Connection in ConnectionType do
				if LeavingPlayer.Name == PlayerName then
					Connection:Disconnect()
				end
			end
		end
	end)
end


type ConnectionType = "Ancestry" | "Health" | "ChildRemoved"
type IconTemplate = typeof(script.PlayerIcon)


return Icons