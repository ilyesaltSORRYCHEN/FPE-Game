local Command = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Actors = Assets:FindFirstChild("Actors")
local MainModule = script:FindFirstAncestorOfClass("ModuleScript")
local Templates = MainModule:FindFirstChild("Templates")

function Command.Setup(_, ClientBind : BindableEvent, Frame : Frame)
	Command.Buttons = {}
	
	local OptionsFrame = Templates.DefaultOptions:Clone()
	OptionsFrame.Parent = Frame.Frame.Container
	
	local TeleportMeButton = Templates.TabButton:Clone()
	TeleportMeButton.Parent = OptionsFrame
	
	local TeleportToButton = Templates.TabButton:Clone()
	TeleportToButton.Parent = OptionsFrame
	
	TeleportMeButton.MouseButton1Click:Connect(function()
		ClientBind:Fire(script.Name, "Me")
	end)
	
	TeleportToButton.MouseButton1Click:Connect(function()
		ClientBind:Fire(script.Name, "To")
	end)
	
	local function UpdateSelected()
		TeleportMeButton.Text = `Teleport Me to {MainModule:GetAttribute("SelectedPlayer")}`
		TeleportToButton.Text = `Teleport {MainModule:GetAttribute("SelectedPlayer")} to Me`
	end
	
	UpdateSelected()
	Frame.SelectedPlayer.Player.Changed:Connect(UpdateSelected)
	return OptionsFrame
end

return Command
