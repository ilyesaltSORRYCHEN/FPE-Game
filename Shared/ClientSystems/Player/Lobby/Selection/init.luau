local Selection = {
	["Connections"] = {};
	["Claimed Characters"] = {
		
	}
}

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage.Shared:WaitForChild("Assets")

local Sounds = Assets:FindFirstChild("Sounds")

local SelectionUtils = require(script.SelectionUtility)
local Util = require(ReplicatedStorage.Shared.Utilities.Utilities)
local Types = require(ReplicatedStorage.Shared.SharedTypes)
local ClientActor = require(ReplicatedStorage.Shared.ClientSystems.Player.Actor.ClientActor)

function lerp(a, b, c)
	return a + (b - a) * c
end
Selection.IsActive = false

function Selection.CharacterLocked(PlayerName : string, CharacterName : Types.CharacterName)
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	local SelectionUi = PlayerGui.InRound:FindFirstChild("Selection") :: typeof(script.Selection)
	local SelectionPlayers     = SelectionUi.Frame.Players
--local Characters = PlayerGui	
	local SelectionPlayerBar = SelectionPlayers[ClientActor.GetActorDataFromName(CharacterName, "Type")]
	local NewIcon : Frame = SelectionPlayerBar:FindFirstChild("Template"):Clone()
	NewIcon.Parent 		   = SelectionPlayerBar
	NewIcon.Character.Text = CharacterName
	NewIcon.Player.Text    = PlayerName
	NewIcon.Visible = true
	Selection["Claimed Characters"][CharacterName] = true
end;

---Updates the selection ui's timer.
---@param Time - The time to update it to.
function Selection.UpdateTimer(Time : number)
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	local SelectionUi = PlayerGui.InRound:FindFirstChild("Selection") :: typeof(script.Selection)
	SelectionUi.Frame.Countdown.Text = `Waiting for Others... {Time}`
end;


function Selection.CharacterCycleHandler()
	
end;




function Selection.StartSelection(MapName : string, IsExe : boolean)
	local Player = Players.LocalPlayer
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera
	local MainGui = PlayerGui:WaitForChild("InRound")
	local Looped = false
	
	local Lobby  = PlayerGui.Lobby.Lobby
	local Frame = script.Selection:Clone()
	Frame.Frame.Map.Text = MapName
	Selection.Frame = Frame

	Frame.Parent = MainGui
	Frame.Visible = true
	Frame.Frame.Visible = false

	TweenService:Create(Frame.Frame.Images.Gradients.TopGradient, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true), {
		["ImageTransparency"] = 0.45;
	}):Play()
	TweenService:Create(Frame.Frame.Images.Gradients.BottomGradient, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true), {
		["ImageTransparency"] = 0.15;
	}):Play()
	local TopBar	 = Frame.Frame.CinematicBars:FindFirstChild("Top")
	local BottomBar  = Frame.Frame.CinematicBars:FindFirstChild("Bottom")

	local TopBarOriginalPosition = TopBar.Position
	local BottomBarOriginalPosition = BottomBar.Position

		Sounds.SFX.Woosh2:Play()
		Player:SetAttribute("Selection", true)
		
		Frame.Transitions.Fade.Visible = true
		TweenService:Create(Frame.Transitions.Fade, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			["BackgroundTransparency"] = 0;
		}):Play()

		TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			["Volume"] = 0;
		}):Play()
	Selection.IsActive = true

	local SelectHandler = Frame.Frame.Selected	
	
	SelectionUtils.SetSelectionColors(SelectHandler, IsExe)

	task.delay(3, function() -- Transition In
			Sounds.Music.Lobby.Volume = 0.5
			Sounds.Music.Lobby:Stop()

			Sounds.Music.Selection[`{workspace:GetAttribute("Map") or "Default"}`]:Play()

			Lighting.ClockTime = 16
			Lobby.Visible = false

			Frame.Frame.Map.Size = UDim2.fromScale(0.8, 0.5)
			Frame.Frame.Map.Position = UDim2.fromScale(0.5, -0.5)
			Frame.Transitions.Fade.Visible = false
			Frame.Transitions.Fade.BackgroundTransparency = 1

			Frame.Frame.Selected.Player.Text = Util:FormatUsername(Player)

			TweenService:Create(Frame.Frame.Map, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Position"] = UDim2.fromScale(0.5, 0.3);
			}):Play()

			Frame.Frame.Visible = true

--[[Selection.Connections.Countdown = ReplicatedStorage.Timer.Changed:Connect(function()
				Frame.Frame.Countdown.Text = `Waiting for Others... ({ReplicatedStorage.Timer.Value})`
			end)]]

			Selection.Connections.ConstantMovement = RunService.RenderStepped:Connect(function()
				TopBar.Position -= UDim2.fromScale(-0.001, 0)
				BottomBar.Position += UDim2.fromScale(-0.001, 0)

				if TopBar.Position.X.Scale >= 0.001 and BottomBar.Position.X.Scale <= -0.5 and not Looped then
					TopBar.Position = TopBarOriginalPosition
					BottomBar.Position = BottomBarOriginalPosition
					Looped = true
				else
					Looped = false
				end
			end)

			Selection.Connections.Camera = RunService.RenderStepped:Connect(function(dt: number)
				local sin = math.sin(tick() * 3) * 0.4
				local cos = math.cos(tick() * 2) * 0.2

				workspace.CurrentCamera.CFrame *= CFrame.Angles(math.rad(sin * 0.1), math.rad(cos * 0.07), math.rad(sin * 0.3))

				Camera.FieldOfView = Camera.FieldOfView + (60 - Camera.FieldOfView) * 0.1
				--Camera.CFrame = workspace.CurrentCamera.CFrame
			end)

			task.delay(1, function() -- Transition Out
				Sounds.SFX.Bleep:Play()
				task.delay(1, function()
					Sounds.SFX.Woosh:Play()
					
					TweenService:Create(Frame.Transitions.Slide, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						["Position"] = UDim2.fromScale(0.5, -0.5);
					}):Play()

					TweenService:Create(Frame.Frame.Map, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
						["Position"] = UDim2.fromScale(0.5, 0.06);
						["Size"] = UDim2.fromScale(0.355, 0.1);
					}):Play()
				end)
			end)
		end)
end;

return Selection