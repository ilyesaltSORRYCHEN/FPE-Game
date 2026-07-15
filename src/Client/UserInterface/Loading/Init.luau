--!strict

local Loading = {}

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadingFolder = script.Parent

local Shared = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Utilities = Shared.Utilities
local Packages	= Shared.Packages

local Sounds = Assets.Sounds

local Network = require(Shared.BaseNetwork)
local Bytenet = require(Packages["ByteNet-Max"].Bytenet)
local Util = require(Utilities.Utilities)

local Config = require(LoadingFolder.Config)
local Tips = require(LoadingFolder.Dependencies.Tips)
local LoadingCharacter = require(LoadingFolder.Dependencies.Character)


Loading.ScreenDuration = 3
Loading.Tips = {} :: {string}
Loading.TipsDuration = 3.5
Loading.ShowTips = false


local function UpdateTips()
	table.clear(Loading.Tips)
	for _, Tip : string in Tips.Gameplay do
		table.insert(Loading.Tips, Tip)
	end
end

function Loading:Init()
	local Player			    = Players.LocalPlayer :: Player
	local PlayerGui             = Player.PlayerGui

	local Frame                = script.Loading:Clone()

	local Preload               = Frame.Pre
	local Postload              = Frame.Post


	Loading.Frame = Frame
	Frame.Parent = PlayerGui
	

	Preload.Visible = false
	Postload.Visible = false


	Preload.Viewport.ImageTransparency = 1


	for _, TextLabel : TextLabel in Preload:GetDescendants() do
		if TextLabel:IsA("TextLabel") then
			TextLabel.TextTransparency = 1
		end
	end

	for _, LoadingObject : GuiObject in Postload:GetChildren() do
		if LoadingObject:IsA("GuiObject") then
			Config.OriginalPositions[LoadingObject.Name] = LoadingObject.Position
		end
	end


	local function ChangeTip(Instant : boolean, Duration : number?)
		local FinalDuration = Duration or 0.25

		local function ChangeTipInstant()
			if #Loading.Tips <= 0 then
				UpdateTips()
			end

			Preload.Tips.Text = Util:Randomize(Loading.Tips)
			table.remove(Loading.Tips, table.find(Loading.Tips, Preload.Tips.Text))
		end

		if not Instant then
			TweenService:Create(Preload.Tips, TweenInfo.new(FinalDuration), {
				["TextTransparency"] = 1;
			}):Play()

			task.delay(FinalDuration, function()
				ChangeTipInstant()

				TweenService:Create(Preload.Tips, TweenInfo.new(FinalDuration), {
					["TextTransparency"] = 0;
				}):Play()
			end)
		else
			ChangeTipInstant()
		end
	end


	local function PreTween(Goal : number)
		for _, TextLabel : TextLabel in Preload:GetDescendants() do
			if TextLabel:IsA("TextLabel") then
				TweenService:Create(TextLabel, TweenInfo.new(1), {
					["TextTransparency"] = Goal;
				}):Play()
			end
		end

		TweenService:Create(Preload.Viewport, TweenInfo.new(1), {
			["ImageTransparency"] = Goal;
		}):Play()
	end


	local function TweenIn(Duration : number)
		Postload.Visible = true


		TweenService:Create(Preload, TweenInfo.new(1), {
			["BackgroundTransparency"] = 1;
		}):Play()


		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if Config.StartPositions[LoadingObject.Name] then
				LoadingObject.Position = Config.StartPositions[LoadingObject.Name]
			end
		end


		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if Config.OriginalPositions[LoadingObject.Name] then
				TweenService:Create(LoadingObject, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = Config.OriginalPositions[LoadingObject.Name];
				}):Play()
			end
		end


		for _, Layout : string in {"Column", "Row"} do
			for _, CharacterIcon : Frame in Postload[`Icons{Layout}`]:GetChildren() do
				if CharacterIcon:IsA("Frame") then
					CharacterIcon.Icon.Position = Layout == "Column" and UDim2.fromScale(-2, 0) or UDim2.fromScale(0, 2)
				end
			end
		end


		task.delay(0.1, function()
			for _, CharacterIcon : Frame in Postload.IconsColumn:GetChildren() do
				if CharacterIcon:IsA("Frame") then
					TweenService:Create(CharacterIcon.Icon, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Position"] = UDim2.fromScale(0, 0);
					}):Play()
				end
				task.wait(0.1)
			end
		end)


		for _, CharacterIcon : Frame in Postload.IconsRow:GetChildren() do
			if CharacterIcon:IsA("Frame") then
				TweenService:Create(CharacterIcon.Icon, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = UDim2.fromScale(0, 0);
				}):Play()
			end
		end
	end


	local function TweenOut(Duration : number)
		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if Config.OriginalPositions[LoadingObject.Name] then
				LoadingObject.Position = Config.OriginalPositions[LoadingObject.Name]
			end
		end

		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if Config.NewPositions[LoadingObject.Name] then
				TweenService:Create(LoadingObject, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					["Position"] = Config.NewPositions[LoadingObject.Name];
				}):Play()
			end
		end

		task.delay(Duration, function()
			Postload.Visible = false
		end)
	end
	
	Network.UI.packets.Loading.listen(function(MapData)
		Postload.MapCard.Title.Text = MapData.Info.DISPLAY_NAME or "???"
		Postload.MapCard.Act.Text = MapData.Info.SUB_NAME or "Act 1"
		Postload.MapCard.Gamemode.Text = `- {workspace:GetAttribute("NextGamemode")} -`

		TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			["Volume"] = 0;
		}):Play()

		Preload.BackgroundTransparency = 1
		Preload.Visible = true
		TweenService:Create(Preload, TweenInfo.new(1), {
			["BackgroundTransparency"] = 0;
		}):Play()

		ChangeTip(true)
		LoadingCharacter.Update(Preload.Viewport, Player.Character)

		task.delay(3, function()
			Loading.ShowTips = true
			PreTween(0)

			TweenService:Create(Preload, TweenInfo.new(1), {
				["BackgroundTransparency"] = 0;
			}):Play()

			task.delay(MapData.LoadDuration, function()
				Loading.ShowTips = false
				PreTween(1)

				task.wait(2)
				TweenIn(0.75)

				task.wait(Loading.ScreenDuration)
				Sounds.SFX.Woosh:Play()
				TweenOut(0.75)
			end)
		end)
	end)


	task.delay(5, function()
		local DurationBetween = 2.3

		for i, Dot : TextLabel in pairs(Preload.Dots:GetChildren()) do
			local OriginalXPosition = Dot.Position.X.Scale

			local FallTween = TweenService:Create(Dot, TweenInfo.new(1), {
				["Position"] = UDim2.fromScale(OriginalXPosition, 0.94);
			})

			local JumpTween = TweenService:Create(Dot, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Position"] = UDim2.fromScale(OriginalXPosition, 0.92);
			})

			task.delay(DurationBetween, function()
				FallTween:Play()
				FallTween.Completed:Connect(function()
					JumpTween:Play()
					task.wait(0.25)
					FallTween:Play()
				end)
			end)
			DurationBetween += 2.3
		end
	end)


	task.spawn(function()
		while task.wait() do
			if Loading.ShowTips then
				ChangeTip(false)
				task.wait(Loading.TipsDuration)
			end
		end
	end)

end

return Loading