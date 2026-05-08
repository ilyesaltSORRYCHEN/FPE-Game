local Panel = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:FindFirstChild("Assets")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Libraries = ReplicatedStorage:WaitForChild("Libraries")

local Sounds = Assets:FindFirstChild("Sounds")

local Icon = require(Libraries.Icon)
local Util = require(Libraries.Utilities)

local function ChangeMenu()
	Sounds.SFX.UI.Toggle:Play()
	Panel.Frame.Frame.Container.Position = UDim2.fromScale(0.075, Panel.Frame.Frame.Container.Position.Y.Scale)
	TweenService:Create(Panel.Frame.Frame.Container, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		["Position"] = UDim2.fromScale(0.055, Panel.Frame.Frame.Container.Position.Y.Scale);
	}):Play()
end

function Panel.Init()
	local Player = Players.LocalPlayer

	local PlayerGui = Player.PlayerGui

	local PanelOpened = false
	local NewBind = Remotes:FindFirstChild("ClientCommand")

	local Templates = script:FindFirstChild("Templates")
	local Frame = script:FindFirstChildOfClass("Frame"):Clone()
	Panel.Frame = Frame

	Frame.Position = UDim2.fromScale(1.2, 0.2)
	Frame.Visible = true
	Frame.Parent = PlayerGui:WaitForChild("MainUI")

	local SelectedPlayer = Player.Name
	script:SetAttribute("SelectedPlayer", SelectedPlayer)
	Frame.SelectedPlayer.Player.Text = `Selected: {Util:FormatUsername(Player)}`

	local function UpdateCurrentPlayers()
		for _, OldButton in Frame.SelectedPlayer.Container:GetChildren() do
			if not OldButton:IsA("UIListLayout") then
				OldButton:Destroy()
			end
		end

		if SelectedPlayer ~= Player.Name and not Players:FindFirstChild(SelectedPlayer) then
			Frame.SelectedPlayer.Player.Text = `Selected: {Util:FormatUsername(Player)}`
		end

		for _, UpdatedPlayer in pairs(Players:GetPlayers()) do
			local FormattedSelectedUser = Util:FormatUsername(UpdatedPlayer)
			local NewCharacterButton = Templates.Player:Clone()
			NewCharacterButton.Player.Text = FormattedSelectedUser
			NewCharacterButton.Render.Image = Players:GetUserThumbnailAsync(UpdatedPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size180x180)
			NewCharacterButton.Parent = Frame.SelectedPlayer.Container

			NewCharacterButton.MouseButton1Click:Connect(function()
				SelectedPlayer = UpdatedPlayer.Name
				script:SetAttribute("SelectedPlayer", UpdatedPlayer.Name)
				Frame.SelectedPlayer.Player.Text = `Selected: {FormattedSelectedUser}`
				Frame.SelectedPlayer.Player.TextColor3 = Color3.new(1, 0.95, 0.2)
				TweenService:Create(Frame.SelectedPlayer.Player, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					["TextColor3"] = Color3.new(1, 1, 1);
				}):Play()
			end)

			NewCharacterButton.MouseEnter:Connect(function()
				TweenService:Create(NewCharacterButton, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					["BackgroundTransparency"] = 0.45;
				}):Play()
			end)

			NewCharacterButton.MouseLeave:Connect(function()
				TweenService:Create(NewCharacterButton, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					["BackgroundTransparency"] = 1;
				}):Play()
			end)
		end
	end

	local function TogglePanel()
		if PanelOpened then
			TweenService:Create(Frame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				["Position"] = UDim2.fromScale(1.2, 0.2);
			}):Play()
			PanelOpened = false
		else
			TweenService:Create(Frame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				["Position"] = UDim2.fromScale(0.725, 0.2);
			}):Play()
			PanelOpened = true
		end
		Sounds.SFX.UI.Woosh:Play()
	end

	local function Return()
		for _, OptionsFrame in Frame.Frame.Container:GetChildren() do
			if OptionsFrame:IsA("Frame") then
				OptionsFrame.Visible = OptionsFrame:GetAttribute("MainOptions") or false
			end
		end
		Frame.Frame.Return.Visible = false
	end

	for _, Command in pairs(Libraries.Commands:GetChildren()) do
		local Color = Command:GetAttribute("Color") or Color3.new(1, 1, 1)
		local Order = Command:GetAttribute("Order") or 0

		local NewTabButton = Templates.TabButton:Clone()
		NewTabButton.Name = Command.Name
		NewTabButton.Text = Command.Name
		NewTabButton.TextColor3 = Color
		NewTabButton.UIStroke.Color = Color
		NewTabButton.LayoutOrder = Order
		NewTabButton.Parent = Frame.Frame.Container.TabOptions

		NewTabButton.MouseButton1Click:Connect(function()
			for _, OptionsFrame in Frame.Frame.Container:GetChildren() do
				if OptionsFrame:IsA("Frame") then
					OptionsFrame.Visible = false
				end
			end
			
			Frame.Frame.Return.Visible = true
			Frame.Frame.Container:FindFirstChild(Command.Name).Visible = true
			
			Sounds.SFX.UI.Toggle:Play()
			Panel.Frame.Frame.Container.Position = UDim2.fromScale(0.075, Panel.Frame.Frame.Container.Position.Y.Scale)
			TweenService:Create(Panel.Frame.Frame.Container, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Position"] = UDim2.fromScale(0.055, Panel.Frame.Frame.Container.Position.Y.Scale);
			}):Play()
		end)

		local ClientCommand = nil
		
		if script.ClientCommands:FindFirstChild(Command.Name) then
			ClientCommand = require(script.ClientCommands:FindFirstChild(Command.Name))
		end

		local OptionsFrame = ClientCommand and ClientCommand:Setup(NewBind, Frame) or Templates:FindFirstChild("DefaultOptions"):Clone()
		OptionsFrame.Name = Command.Name
		OptionsFrame.Visible = false
		OptionsFrame.Parent = Frame.Frame.Container
	end

	local AdminButton = Icon.new()
	AdminButton:setOrder(1)
	AdminButton:setLabel("Admin")
	AdminButton:setTextColor(Color3.new(0.85, 0.3, 0.3))
	AdminButton:oneClick(true)
	AdminButton:bindEvent("deselected", TogglePanel)

	Frame.Frame.Return.MouseButton1Click:Connect(function()
		for _, OptionsFrame in Frame.Frame.Container:GetChildren() do
			if OptionsFrame:IsA("Frame") then
				OptionsFrame.Visible = OptionsFrame:GetAttribute("MainOptions") or false
			end
		end
		Frame.Frame.Return.Visible = false
	end)
	
	UpdateCurrentPlayers()
	Players.PlayerAdded:Connect(UpdateCurrentPlayers)
	Players.PlayerRemoving:Connect(UpdateCurrentPlayers)
	
	NewBind.Event:Connect(function(Command, ...)
		Remotes.Command:FireServer(Command, SelectedPlayer, ...)
	end)
end

return Panel