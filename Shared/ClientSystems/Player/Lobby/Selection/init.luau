local Selection = {
	["Connections"] = {};
	
	["Claimed Characters"] = {
		
	}
}

local Players 		= game:GetService("Players")
local Lighting 		= game:GetService("Lighting")
local RunService    = game:GetService("RunService")
local TweenService  = game:GetService("TweenService")
local SoundService  = game:GetService("SoundService")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage.Shared.Assets
local CharacterSelectionRemote = ReplicatedStorage.Shared.Remotes.CharacterSelect
local Sounds = Assets.Sounds

local SelectionUtils = require(script.SelectionUtility)
local SelectionFX    = require(script.SelectionEffects)
local SelectionConfig = require(script.SelectionConfig)
local Util 			 = require(ReplicatedStorage.Shared.Utilities.Utilities)
local Types			 = require(ReplicatedStorage.Shared.SharedTypes)
local ClientActor 	 = require(ReplicatedStorage.Shared.ClientSystems.Player.Actor.ClientActor)

local Player	= Players.LocalPlayer
local PlayerGui = Player.PlayerGui
local Camera 	= workspace.CurrentCamera
local Lobby  = PlayerGui.Lobby.Lobby


Selection["Server Function Requests"] = {
	["Failed To Lock"] = function()
		Sounds.SFX.RecordScratch:Play()
	end,
	["Locked"] = function(PlayerName, CharName : Types.CharacterName)
		Selection.CharacterLocked(PlayerName, CharName)
	end,

};



function Selection.CharacterLocked(PlayerName : string, CharacterName : Types.CharacterName)
	local SelectionUi = PlayerGui.InRound:FindFirstChild("Selection") :: typeof(script.Selection)
	local SelectionPlayers     = SelectionUi.Frame.Players
--local Characters = PlayerGui	
	local ActorType = ClientActor.GetActorDataFromName(CharacterName, "Type")
	local SelectionPlayerBar = SelectionPlayers[ActorType]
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


local function updateCurrentChar(SelectedFrame  : typeof(script.Selection.Frame.Selected), currentindex : number, Characters : {[number] : string})
	SelectedFrame.Character.Text = Characters[currentindex]
	for CharName in Selection["Claimed Characters"] do 
		if CharName == Characters[currentindex] then
			print('someone is already on this')
		end;
	end;
end;


function Selection.CharacterCycleHandler(SelectedFrame : typeof(script.Selection.Frame.Selected), Characters : {[number] : string})
	local CurrIndex : number = 1
	SelectedFrame.Character.Text = Characters[CurrIndex]
	
	Selection.Connections["Character Cycling"] = UserInputService.InputBegan:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.Left then 
			if CurrIndex == 1 then 
				CurrIndex = #Characters
			else 
				CurrIndex -= 1
			end;
			SelectedFrame.Character.Text = Characters[CurrIndex]
			updateCurrentChar(SelectedFrame, CurrIndex, Characters)
		elseif inp.KeyCode == Enum.KeyCode.Right then
			if CurrIndex == #Characters then 
				CurrIndex = 1
			else 
				CurrIndex += 1
			end;
			SelectedFrame.Character.Text = Characters[CurrIndex]
			updateCurrentChar(SelectedFrame, CurrIndex, Characters)
		elseif inp.KeyCode == Enum.KeyCode.Space and not Selection["Claimed Characters"][Characters[CurrIndex]] then 
			CharacterSelectionRemote:FireServer(Characters[CurrIndex])
		end;
		
	end)
	
	
end;




function Selection.StartSelection(MapName : string, IsExe : boolean, Characters)
	local MainGui = PlayerGui:WaitForChild("InRound")
	local Looped = false
	local FXConnections = Selection.Connections
	
	local Frame = script.Selection:Clone()
	local Images		 = Frame.Frame.Images
	local Gradients		 = Images.Gradients
	local TopGradient    = Gradients.TopGradient
	local BottomGradient = Gradients.TopGradient

	Frame.Frame.Map.Text = MapName
	Selection.Frame = Frame

	Frame.Parent = MainGui
	Frame.Visible = true
	Frame.Frame.Visible = false


	SelectionFX.Gradient(TopGradient, BottomGradient)
	

	CharacterSelectionRemote.OnClientEvent:Connect(function(Event : "Locked" | "Failed To Lock", LockedCharacter : Types.CharacterName?, PlayerName : string)
			Selection["Server Function Requests"][Event](PlayerName, LockedCharacter)
	end)
	
	local TopBar	 = Frame.Frame.CinematicBars:FindFirstChild("Top")
	local BottomBar  = Frame.Frame.CinematicBars:FindFirstChild("Bottom")

	local TopBarOriginalPosition = TopBar.Position
	local BottomBarOriginalPosition = BottomBar.Position

		Sounds.SFX.Woosh2:Play()
		Player:SetAttribute("Selection", true)
		
		Frame.Transitions.Fade.Visible = true
		SelectionFX.FadeInBlack(Frame.Transitions.Fade)

		TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			["Volume"] = 0;
		}):Play()
	Selection.IsActive = true

	local SelectHandler = Frame.Frame.Selected	
	
	Selection.CharacterCycleHandler(SelectHandler, Characters)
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

			SelectionFX.ConstantMoving(FXConnections, TopBar, BottomBar, TopBarOriginalPosition, BottomBarOriginalPosition)
			SelectionFX.CameraSwaying(FXConnections)

			task.delay(1, function() -- Transition Out
				Sounds.SFX.Bleep:Play()
				task.delay(1, function()
					Sounds.SFX.Woosh:Play()
					
					SelectionFX.Transition(Frame)
				end)
			end)
		end)
end;


function Selection.EndSelection()
	local SelectionUi = PlayerGui.InRound:FindFirstChild("Selection") :: typeof(script.Selection)
	SelectionUi:Destroy()
	for key in Selection["Claimed Characters"] do 
		Selection["Claimed Characters"][key] = nil
	end;
	Util.DisconnectConnections(Selection.Connections)
end;

return Selection