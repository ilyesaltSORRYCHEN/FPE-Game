--!strict

local Selection = {}

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared


const Assets = Shared.Assets
const Actors = Shared.Characters
const UtilFolder = Shared.Utilities

const Network = require(Shared.BaseNetwork)

const Sounds = Assets.Sounds
const MapAudio = Sounds.Music.Maps
const DefaultMap = MapAudio.Default

const Utilities = require(UtilFolder.Utilities)

const PlayerSelection = require(script.Parent.Dependencies.Players)

local DelayDuration = 1


Selection.Connections = {}


function Selection:Init()
	local Player = Players.LocalPlayer :: Player
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera :: Camera
	local MainUI = PlayerGui:WaitForChild("MainUI", 15) :: typeof(PlayerGui.MainUI)

	local Looped = false

	local Frame = MainUI.Selection :: typeof(MainUI.Selection)
	Selection.Frame = Frame

	Frame.Parent = MainUI
	Frame.Visible = false

	local Transitions = Frame.Transitions
	local Gradients = Frame.Images.Gradients
	local CinematicBars = Frame.CinematicBars
	
	local Fade = Transitions.Fade

	TweenService:Create(Gradients.TopGradient, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true), {
		["ImageTransparency"] = 0.45;
	}):Play()
	TweenService:Create(Gradients.BottomGradient, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true), {
		["ImageTransparency"] = 0.15;
	}):Play()


	local TopBar = CinematicBars.Top
	local BottomBar = CinematicBars.Bottom

	local TopBarOriginalPosition = TopBar.Position
	local BottomBarOriginalPosition = BottomBar.Position
	
	PlayerSelection.Start(Frame)
	
	Network.Selection.packets.Screen.listen(function(_)
		task.spawn(function()
			local NextMap = workspace:GetAttribute("NextMap")

			Sounds.SFX.Woosh2:Play()
			Frame.Visible = true
			Transitions.Fade.Visible = true

			Frame.Map.Text = NextMap
			Frame.Gamemode.Text = `- {workspace:GetAttribute("NextGamemode")} -`

			TweenService:Create(Fade, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				["BackgroundTransparency"] = 0;
			}):Play()

			TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				["Volume"] = 0;
			}):Play()

			task.delay(3, function() -- Transition In
				local SelectedMapFolder = MapAudio:FindFirstChild(NextMap) or DefaultMap
				local SelectionMapMusic : Sound = SelectedMapFolder:FindFirstChild("Selection") or DefaultMap:FindFirstChild("Selection") :: Sound

				Sounds.Music.Lobby:Stop()
				Sounds.Music.Lobby.Volume = Sounds.Music.Lobby:GetAttribute("Volume")
				SelectionMapMusic:Play()

				Frame.Map.Size = UDim2.fromScale(0.8, 0.5)
				Frame.Map.Position = UDim2.fromScale(0.5, -0.5)

				Fade.Visible = false
				Fade.BackgroundTransparency = 1
				
				Camera.CameraType = Enum.CameraType.Scriptable
				
				TweenService:Create(Frame.Map, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = UDim2.fromScale(0.5, 0.3);
				}):Play()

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

				Selection.Connections.Camera = RunService.RenderStepped:Connect(function(Elapsed : number)
					local SelectionCamera = workspace.Map.Cameras:FindFirstChild("Selection")
					if Camera.CameraType == Enum.CameraType.Scriptable and SelectionCamera and SelectionCamera.CFrame then
						local sin = math.sin(tick() * 3) * 0.2
						local cos = math.cos(tick() * 2) * 0.1

						SelectionCamera.CFrame *= CFrame.Angles(math.rad(sin * 0.1), math.rad(cos * 0.07), math.rad(sin * 0.3))
					end
				end)

				task.delay(DelayDuration, function()
					Sounds.SFX.Woosh:Play()

					TweenService:Create(Transitions.Slide, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						["Position"] = UDim2.fromScale(0.5, -0.5);
					}):Play()

					TweenService:Create(Frame.Map, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
						["Position"] = UDim2.fromScale(0.5, 0.06);
						["Size"] = UDim2.fromScale(0.355, 0.1);
					}):Play()
				end)

				repeat
					task.wait()
				until workspace:GetAttribute("Time") <= 0 -- Transition Out
				
				for _, SelectionSong : Sound in SelectedMapFolder:GetChildren() do
					SelectionSong:Stop()
				end
				
				task.delay(DelayDuration, function()
					Camera.CameraType = Enum.CameraType.Custom
					Utilities.DisconnectConnections(Selection.Connections)
					Frame.Visible = false
				end)
			end)
		end)
	end)

	workspace:GetAttributeChangedSignal("Time"):Connect(function()
		Frame.Countdown.Text = `Waiting for Others... ({workspace:GetAttribute("Time")})`
	end)
end

return Selection