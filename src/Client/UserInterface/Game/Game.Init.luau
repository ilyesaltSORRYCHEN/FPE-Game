--!strict

local InGame = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds

local Types = require(Shared.Types)
local Utilities = require(Shared.Utilities.Utilities)

local Characters = Shared.Characters

local MainFolder = script.Parent.Parent
local UIHandler = require(MainFolder.UIHandler)

local Dependencies = script.Parent.Dependencies
local Viewport = require(Dependencies.Viewport)
local Abilities = require(Dependencies.Abilities)

local Connections = {}

function InGame:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse = Player:GetMouse() :: Mouse
	local PlayerGui = Player.PlayerGui

	local Camera = workspace.Camera :: Camera

	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)

	local Frame = GameUI.Game
	Frame.Visible = false
	
	local Main = Frame.Main
	local Escape = Frame.Escape
	local Info = Frame.Info
	
	
	InGame.Frame = Frame
	
	
	workspace:GetAttributeChangedSignal("Time"):Connect(function()
		Main.Timer.Text = Utilities:FormatTime(workspace:GetAttribute("Time"))
		--[[if workspace:GetAttribute("Time") <= 80 then
			Main.Visible = false
			Escape.Visible = true
		else
			Main.Visible = true
			Escape.Visible = false
		end]]
	end)
end



function InGame.Update(newAbilities : {}, CharacterType : Types.CharacterType, clientCharacter : Types.ClientCharacterObject<any, Types.DefaultStates, Types.DefaultStateData>)
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	
	local MainUI = PlayerGui:WaitForChild("MainUI", 15) :: typeof(PlayerGui.MainUI)
	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)
	
	local frame = InGame.Frame
	local health = frame.Info.Health
	
	local isSurvivor = CharacterType == "Survivor"
	local enabled = newAbilities and CharacterType and clientCharacter and true or false
	
	GameUI.Character:ClearAllChildren()
	
	MainUI.Enabled = not enabled
	GameUI.Enabled = enabled
	frame.Visible = enabled
	frame.Info.Health.Visible = isSurvivor and true or false
	frame.Info.Viewport.UICorner.BottomRightRadius = isSurvivor and UDim.new(0, 0) or UDim.new(1, 0)
	
	table.clear(Connections)
	
	if enabled then
		local humanoid = clientCharacter.Humanoid :: Humanoid
		
		table.insert(Connections, humanoid.HealthChanged:Connect(function(updatedHealth)
			local estimatedHealth = math.floor(100 / (clientCharacter.Humanoid.MaxHealth / clientCharacter.Humanoid.Health))
			health.CurrentHealth.Text = `{estimatedHealth}x`
			health.HealthBar.Bar.BackgroundColor3 = UIHandler.healthColors.Low:Lerp(Color3.fromRGB(85, 170, 255), estimatedHealth / 100)
			
			health.HealthBar.Bar.Size = UDim2.fromScale(1 / (clientCharacter.Humanoid.MaxHealth / clientCharacter.Humanoid.Health), 1)
			Utilities:TweenBar(health.HealthBar.UnderBar, {
				Min = updatedHealth;
				Max = humanoid.MaxHealth;
			})
		end))
		
		Viewport.New(frame)
		Abilities.Update(frame.Hotbar.Container, newAbilities, CharacterType)
	end
end



return InGame